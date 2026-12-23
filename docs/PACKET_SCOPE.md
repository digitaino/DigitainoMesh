# Packet Scope — per-message observer coverage

Branch: `feature/packet-scope` (off `v2`). Status: v1 data layer + on-demand UI, 2026-08-31; coverage map with route draw-in, 2026-09-01.

The chat can ask a [CoreScope](https://github.com/Kpa-clawbot/CoreScope) observer
network (default: the AUS instance at `scope.digitaino.com`) what the mesh saw of a
message's packet: which observers heard it, at what SNR/RSSI, via which repeaters.
That is ground truth no phone or radio can see alone — the "did it actually get
out, and how far" answer.

## The join key, and why it is not `packetHash`

CoreScope groups observations under the **firmware content hash**:

```
SHA256( payloadTypeNibble ‖ [rawPathLenByte, 0x00 if TRACE] ‖ payload-after-path )[:8] → 16 lowercase hex
```

Route bits, version bits, transport code and path are all excluded, so every node
and observer that hears one transmission — through any path — derives the same
value (CoreScope `cmd/server/decoder.go ComputeContentHash`, which follows the
firmware; their issue #786 is why the full header byte is *not* hashed).

**Exception: TRACE.** Its raw path-length byte *is* folded in (as LE16, matching
firmware), and that byte changes at every hop — so TRACE packets are deliberately
**not** hop-invariant. Harmless here, since a TRACE never becomes a chat message,
but the "same value everywhere" rule above does not cover it.

The app's pre-existing `ParsedRxLogData.packetHash` is `SHA256(payload)[:8]` — no
type nibble — so it **never matches** observer-side hashes. It stays as the local
heard-repeats correlation key. The mesh-wide key is the new
`ParsedRxLogData.contentHash` / `RxLogEntryDTO.contentHash`.

Verified against live captures: `MeshCoreTests/ContentHashTests.swift` pins eight
real packets to the hashes the AUS observers computed for them — covering all four
route types (both transport-code routes, whose 4-byte code must be skipped), one
packet heard via two different paths, and a TRACE with a **non-zero** path-length
byte. The non-zero TRACE matters: with a zero byte, the implemented `[plb, 0x00]`
is indistinguishable from `[0x00, plb]`, a constant `[0x00, 0x00]`, or folding the
*decoded* hop count, so the original zero-byte fixture pinned nothing.

Beyond the fixtures, the formula was replayed against **3000 consecutive live
packets** spanning every route and payload type on the mesh: 3000 matches, 0
mismatches (2026-09-01).

## Where the hash lives

`Message.packetContentHash` (+ DTO, backup wire format — additive, legacy
envelopes decode to nil). It is copied out of the RxLog correlation **at ingest**
because RxLog entries are pruned (keepCount 1000) — within hours on a busy mesh.

- **Incoming (DM + channel):** `SyncCoordinator.lookupRxLogEntry` already
  correlated the message to its RxLog entry and threw the hash away; it now rides
  `RxLogLookupResult.contentHash` onto the row — **from the exact-timestamp match
  only.**
- **Not from the DM sender-prefix fallback.** That branch matches on a one-byte
  sender prefix inside a 30-second window and never checks the recipient, so it can
  land on a DM between two other people this radio merely overheard, or on an
  unrelated sender colliding 1-in-256. Every other field it fills is cosmetic and
  stays local if wrong; the content hash is the one value that *leaves the device*,
  and stamping a stranger's packet identity would both misreport coverage and POST
  a third party's packet to the observer network. It returns nil instead: a DM
  whose exact correlation missed simply gets no Network View.
- **Never from an ambiguous legacy row.** `payloadTypeBits` postdates the RxLog
  table and lightweight migration defaults old rows to 0, which is
  indistinguishable from a real REQUEST. `RxLogEntryDTO.contentHash` returns nil
  rather than minting a confidently wrong hash into a column that lives for years
  with no repair path.
- **Outgoing channel:** the phone never sees its own on-air bytes (the radio
  encrypts and assembles), so there is nothing to hash at send. But a repeater
  echo is byte-identical after path stripping — `HeardRepeatsService` stamps the
  echo's hash onto the sent message, first writer wins
  (`setMessagePacketContentHashIfMissing`).
- **Outgoing DM:** no echo correlation exists today → no hash, no Network View
  row. Candidate v2: hash the *expected ACK packet*
  (`SHA256(ackNibble ‖ expectedAck CRC)[:8]`) to watch the delivery confirmation
  propagate — needs a fixture test against a real ACK before promising it.

**Retries stamp one attempt, not all of them.** A retried message puts N distinct
packets on the air with N hashes, and `findSentChannelMessage` matches every
attempt's echo to the same row. First-writer-wins therefore records whichever
attempt's echo *arrived* first, which need not be attempt 1. Rather than pretend
otherwise, the view says so: when `sendCount > 1` the footer notes that each
attempt is a separate packet and this is the one an observer heard first.

## The API (verified live, 2026-09-01)

Public read, no auth, passes Cloudflare from URLSession. The client uses two
endpoints. `POST /api/packets/observations` with `{"hashes":[...]}` →
`{"results": {hash: [observation…]}}` is the lookup. `GET /api/observers` →
`{"observers":[…]}` is the roster — `id`, `name`, `iata`, `lat`/`lon` (null for
most: 7 of 16 AUS observers publish a position), plus telemetry the app ignores.
The roster carries nothing about the user; it is fetched once per open of the
Network View so located observers can be the far end of a route on the map.

Observation rows carry `observer_id`,
`observer_name`, `observer_iata`, `snr`, `rssi`, `path_json`, `resolved_path`,
`timestamp` (ISO 8601 with *and* without fractional seconds — parse both),
`raw_hex`. A hash absent from `results` means no observer heard it.

Sharp edges, all confirmed against the live instance:

- **`resolved_path` elements can be `null`** — ~30% of hop slots, and ~14% of
  observations omit the field entirely. It is positionally aligned with
  `path_json` (0 length mismatches measured). The element type **must** stay
  optional: decoding a null into `[String]` throws, and that failure takes down
  the whole batch response, not one row.
- **Observer ids differ in case between endpoints.** The roster reports them in
  uppercase hex, observation rows in lowercase. `PacketScopeObserver.id` is
  normalised to lowercase and the map lowercases the observation side before
  joining; without that, no observer would ever be placed.
- **`rssi: 0` means "not reported"**, not a 0 dBm reading.
- **One observer appears many times** — it hears the same transmission by
  different routes. Measured: 25 observations from 9 observers for one packet, up
  to 4.4× per observer; across 400 packets, max 40 observations / 10 observers.
- **Server cap is 200 hashes** per batch (401 → HTTP 400). This client caps at 100
  as a runaway guard; nothing caps the *response*, so it truncates at 500 rows.
- **No rate limiting server-side, anywhere.** Pacing is entirely the client's job.
- **`Cache-Control: no-store` on every route**, no ETag — every poll is a full
  transfer. Server-side TTLs still mean a fresh response ≠ fresh data.
- **`X-CoreScope-Load-Status: loading`** means the store is still warming and the
  data is incomplete.
- **No API version exists.** Empirically additive across releases, but there is no
  contract header to pin.

## Privacy stance

A content hash is exactly the "cross-mesh join key" the M3.5 mapper review banned
from the ride log (`docs/ACTIVE_SURVEY_M3_5.md`, enforced by
`MapperRawLogPrivacyInvariantTests`). Chat is a different bargain — the user asks
about *their own* messages — but the rules here are:

- **Opt-in, default off** (`packetScopeEnabled`), link-previews pattern; the
  settings footer says exactly what is sent.
- **The server URL is device-local** — deliberately *not* in `BackupUserDefaults`.
  Restore writes keys the device does not already have, without prompting, so a
  backed-up destination would let a crafted backup silently aim packet hashes at a
  host of its choosing. The toggle round-trips (it is a preference); the
  destination does not, so a restore always lands on the default instance.
- **No cross-host redirects.** A 307/308 preserves method *and body*, so without
  `PacketScopeRedirectGuard` the configured server could bounce the hash payload
  to any other host. Same-host redirects still follow; downgrades to http do not.
- **Enforced in `PacketScopeService`, not the views** — a disabled service throws
  before any request; no future call site can bypass the gate.
- **User-initiated fetches only**: opening the Network View sheet (which then
  live-polls briefly for a fresh message). Rendering a conversation never fires a
  request.
- **Only validated 16-hex hashes** ever reach the wire; HTTPS only; the base URL
  is user-configurable (`packetScopeBaseURL`) since coverage is per-instance.
- The mapper's raw-log ban is untouched and must stay: `MapperRawLog` rows carry
  no packetHash *and* no contentHash, ever.

## UI (rebuilt 2026-12-22)

Network View (`PacketScopeDetailView`) opens from its own row in the message sheet, apart from
Path & Details, when the message has a packet hash. It is a full-screen cover.

**It must never read as something the radio or the mesh told us** (owner, 2026-12-22). It needs
the internet, a CoreScope server and observers. So the row's second line says it is internet
reports, the panel names the server under the headline, and an empty result says that observers
only cover their own area. With the default server it also says that server covers Austin.

**While the feature is off, the row is still there** and opens `PacketScopeIntroView`: where the
information comes from, which server, what is sent, and Turn On. Nothing is sent from it. Being
off used to hide the row, so nobody could find the feature. It asks once, then every 6 seconds while the message is under 3 minutes old, until three
answers in a row bring nothing new.

**What it is for (owner's answers).** Mostly curiosity: did the message get out, and how far. Sent
and received messages matter equally. Observers stand for areas; their names matter less. So the
screen explains and pushes no action.

**Why it was rebuilt.** The first design assumed about nine observers reached by three chains. On
2,141 real channel messages the median was 19 observers, 48 reports and **40 chains, 85% of them
reaching one observer**, so its By path list was a log. In 98% of messages one first repeater
accounted for at least 90% of the observers, and no screen said which.

**Rules** (`PacketScopeReach.swift`, tests in `PacketScopeReachTests`)

- *Certain repeater:* the server's full key, or an ID of two or more bytes that matches one known
  repeater. A one-byte ID is always a guess, shown as "Probably X" with the other matches a tap
  away. There are 256 one-byte IDs and hundreds of repeaters.
- *Reached area:* a town where an observer reported the message, or where a certain repeater with a
  location relayed it. A guess never adds an area. One-byte messages therefore show observers' areas
  only, and the screen says why.
- *Summary:* the number of areas and the farthest one north, west, south and east of the start. The
  start is the sent message's own fix, or the located sender, else the first repeater, else the
  middle of what was reached. Areas within 12 km are not edges.
- *First repeater:* the one the most observers' reports came through first.
- *Main route:* links that at least a quarter of observers' shortest paths use. If that leaves fewer
  than three that can be seen, the most shared ones stand in, never one that a single observer used.
- *Gaps stay gaps.* A line joins only repeaters that follow each other in a path and are both certain.
- *No report:* observers that were online and did not report it, listed last and drawn as empty rings.
  Offline is a `last_seen` more than 10 minutes before the message. An observer the server first saw
  after the message is left out.
- *Signal* appears only where an observer heard the sender's own radio. Through a repeater the figure
  measures that repeater's link. The old map broke this rule; the new one draws no signal.
- Tapping an area shows its shortest path hop by hop, then the other paths to it, with the repeaters
  they share in grey.

**Town names** (`PacketScopeTownNames`) come from Apple's place lookup, which is sent the published
locations of repeaters and observers, never the user's. Each spot of about a kilometre is asked about
once and saved in `packet-scope-towns.json`; the first message took about 9 seconds for 46 spots. The
list waits for the first round, so rows do not merge under a finger. A place without a town stands for
itself.

**Server start-up.** While `X-CoreScope-Load-Status` is `loading`, a hash without reports is left out
of the answer, so "No observer heard this packet" is never shown for a server that has not loaded.

**On real messages (2026-12-22):** one message reached 13 areas and 20 of 21 observers. Another, sent
minutes later from the same place, reached 8, and the rings showed that a whole side of the region had
not reported it.

**Not done:** areas the user defines; comparing one message with an earlier one; a repeater's own page.

## Observer count on sent bubbles (decided 2026-09-03)

Rafael: "a quick way to see if the message a user sent is getting across the mesh without
having to click into the Network View." Decisions:

- Every bubble for a message **this phone sent** gets an eye badge next to the repeats
  counter (`BubbleRepeatFooter`, `repeat` symbol) with the number of **distinct observers**
  that heard the packet. Received bubbles get no eye. A message whose hash is not yet known
  (no echo heard) or not yet looked up shows `👁 …`; tapping the eye opens the Network View.
- **Automatic lookups, sent messages only.** This amends the 2026-09-02 rule that only the
  "Look Up on the Observer Network" button starts a CoreScope request: while a conversation is
  on screen, the app batches the content hashes of the user's own sent messages from the last
  few hours that lack a fresh count into `POST /api/packets/observations` (≤100 per call), and
  re-polls on a tiered cadence. Nothing is fetched from a bubble's `body`; a conversation-scoped
  task owns the polling.
- **A second switch** under Settings → Chats → Network View (called Packet Scope until 1.9.0): "Show observer counts on
  messages", off by default, only enabled when Packet Scope itself is on. The Network View can
  stay on with the counter off.
- Only the 16-hex content hash leaves the phone, as before. Counts are cached on the message
  row (`packetObserverCount`, `packetObserversCheckedAt`, additive columns) so they survive a
  relaunch without refetching.

Shipped 2026-09-03 (uncommitted at the time of writing) with three details worth knowing:
the polling loop wakes on a nudge counter rather than restarting its task, because echoes
arrive in bursts and a restart per echo would cancel every in-flight request; a zero count
inside the hot window stays `👁 …` and is not persisted, since scope ingests with a lag and a
"0" right after a send reads as the message having died; and the eye's hit target is about
34 pt, padded symmetrically so the footer's layout does not move.

**The cadence, revised twice on 2026-09-04 after Rafael watched it in the field.** Both reports
were the same sentence — the count sits still and then jumps — and they had two different causes,
so both fixes were needed.

| Age of the send | Re-poll every |
| --- | --- |
| ≤ 90 s | 4 s |
| ≤ 5 min | 12 s |
| ≤ 30 min | 60 s |
| ≤ 24 h | 1 h |
| beyond | never again |

The first cause was the sleep: the loop waited a flat 20 s whatever the tier said, so 20 s was
the badge's real resolution. It now derives the wait from `delayUntilNextPass`, the same rule
that picks candidates, so the two cannot disagree. The second was the shape: there was no warm
tier, so a message four minutes old went from a 12 s wait to a **one-hour** one in a single
step, and every observer that reported in between was invisible until the hour was up. The
invariant that keeps this honest is tested — inside the window where a count can still move, no
step may slow the badge by more than five-fold. The warm-to-cold step is exempt and is sixty-fold,
because half an hour after a send the figure genuinely does not move again.

The third piece is the **opening sweep**: nothing polls while a conversation is closed, so the
loop's first pass ignores the cadence entirely and re-checks every eligible message on screen.
Without it, opening a chat could show a number last confirmed an hour earlier and then wait out
the rest of the hour. A pass that fails to reach the server does not retire the sweep, so a chat
opened with no signal still gets its refresh once there is one. Two rules protect the display
while a packet is still spreading: a count may only climb inside the warm window, since observers
accumulate on the server and a smaller answer is a partial page rather than observers going away;
and a database write happens only when the number moved, so a four-second cadence is not also a
four-second write loop.

**Third report, 2026-09-05 — the same sentence again, and the cadence was not the cause.** The
live instance was measured that day: for a real group text all ~14 observers are on the server
within 7–17 s of the send (median 3 s), and the batch endpoint the app calls reads a store the
server refreshes every second. The mesh delivers the count in about ten seconds, so anything
slower than that is the phone. Four things on the phone were, each of them a path on which a
pass either did not happen or did not take effect:

- **A reload race.** Each echo fires `.heardRepeatRecorded`, which enqueues a reload — an async
  re-fetch that *replaces* the in-memory DTO with the database row. The pass used to update
  memory first and write the row after, so a reload landing between the two put the older count
  and the older check time straight back on the bubble: the badge reverting, then jumping again
  a cadence later. The pass now persists first, so the worst a reload can fetch is the number
  this pass has just established. Which writes happen is unchanged — only when the count moved,
  or once when the message settles.
- **The opening sweep spent on nothing.** `startObserverCountPolling` runs on `.onAppear`, which
  on a cold conversation open precedes the first page of messages landing in `messages`. The
  sweep pass therefore looked at an empty list, returned `.idle`, and the sweep was gone. Only a
  pass that reached the server (`.completed`) now spends it; `.idle` and `.failed` both keep it.
- **A fresh send waiting twenty seconds for a hash.** The hash is stamped by the first echo and
  reaches `messages` only when the coalesced reload lands, which is normally *after* the nudge
  that same echo fires — so the nudged pass finds no candidate. The `.idle` outcome used to take
  a flat 20 s; it now takes its wait from `delayUntilNextPass` like `.completed`, and that rule
  gained a case: an outgoing **channel** message inside the hot window with no hash yet is due in
  2 s. Nothing goes on the wire until a hash exists, so this costs an in-memory list scan every
  two seconds for at most five minutes after a send. DMs are excluded because no echo ever stamps
  one — nothing repeats a DM — and a chat full of them would otherwise scan for ever.
- **A resend describing the packet it replaced.** `resendChannelMessage` puts a new packet on the
  air with a new timestamp, so a new content hash, and its bookkeeping zeroed `heardRepeats` and
  deleted the repeats — but the hash stamp is first-writer-wins, so `packetContentHash`,
  `packetObserverCount` and `packetObserversCheckedAt` all survived. The eye and the Network View
  went on describing the packet that had been resent (Rafael: "when we resend a message the
  eye/network view does not update"). `clearMessagePacketScope(id:)` on `HeardRepeatPersisting`
  now clears all three in the resend's post-send bookkeeping, so the badge shows `…` until the
  first echo of *this* transmission stamps the new hash and the two-second rule above picks it
  up. The raw-log `sent` row is unaffected: `MapperSentPacketLogger` writes a fresh row per
  transmission and back-fills whichever rows still lack a hash, so the new row gets the new hash
  and the old row keeps the old one.

**Evidence for the next report.** Every pass logs one `.info` line on
`Logger(subsystem: "com.mc1", category: "ObserverCounts")`: whether it was the sweep, the
candidate count, how many hashes went out, `hash previous→reported→written` for each, the
outcome, and the seconds until the next pass. Content hashes go in the clear — 16 hex characters
that were on the air already — and message text never appears. In the app, a message's actions
sheet carries one line under Network View for the user's own sends while the observer-count
switch is on: `Observers: 8 · checked 12 s ago`, or `Observers: not checked yet`, or
`Observers: no packet hash yet`. Those are three different defects with three different fixes,
and the line says which one is on screen.
