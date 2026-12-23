# Upstream sync: MeshCore One 1.7.1 → 1.9.0 (tag v1.9.0, afbd9d9a)

Checked 2026-12-22; owner decisions made the same day (§6). Plan and trial-merge findings;
nothing merged yet. Earlier records: docs/UPSTREAM_SYNC.md (1.5), docs/UPSTREAM_SYNC_1.6.md
and docs/UPSTREAM_SYNC_1.7.md. Their §3 and §5 rules, and the 1.7 "As built" notes, still
apply.

Findings marked **[read]** were confirmed in the code; **[inferred]** ones need a test.
Nothing has been compiled or run.

## 1. Where we are

- The fork took **v1.7.1** (5e980a53) on 2026-11-24; it is in `main`.
- Upstream has since tagged **1.8.0** (11-30) and **1.9.0** (12-13). `upstream/dev`
  (ddcfdfb3) has the same tree as v1.9.0, so nothing newer is waiting there.
- **202 commits, 1,475 files, +129.7k / −28.7k**, against 86 commits for 1.7.
- `feature/los-coverage` is one commit ahead of `main` (b86523dd, Line of Sight). It is not
  pushed. Its code merges without conflicts; only the generated `L10n.swift` overlaps.

Trial merge of v1.9.0 into b86523dd (tree 955f34b8): **134 conflicted files, 213 hunks**
(1.7 was 76 files). 73 app and service sources, 35 string files, 20 tests, 6 others
(`L10n.swift`, two Info.plists, `project.yml`, `.gitignore`, `docs/Reactions.md`). 14 are
modify/delete. The count is the same from `main`.

Stopping at 1.8.0 would be 59 files, but 1.9 then rewrites several of the same chat and map
files. Go straight to 1.9.0.

Not in this sync: `upstream/feature/message-retention` (3 commits), and
`upstream/swift-meshcore-license` (relicenses the MeshCore package from MIT to GPL v3).

## 2. What upstream added

**Remote requests.** Login, status, telemetry, binary, region and path-discovery requests
go through one `MeshRequestGate`, because the radio tracks a single pending reply.
Interactive requests pre-empt background ones. Login waits scale with hops, up to 40 s.
Traces and node discovery are not gated.

**Nodes.** Watchlist: battery and firmware of chosen repeaters, refreshed by hand. Contact
photos are stored by public key and shared across radios. Stale-node cleanup runs only in
the foreground, 20 or 50 nodes at a time, oldest first, with a 15-minute back-off.

**Tools and maps.** Live Map (packets moving across the map, with sounds). Maidenhead grid.
Far-away outlier pins are left out of map fits. RX Log: search, type filters, path view.
Idle maps drop to 1 frame per second. MapLibre 6.28 → 7.1.

**Chats.** Search inside a conversation and across all of them, rooms included. Quick
replies and message templates. Redesigned message actions sheet. MCOimg pictures (channel
datagram type 0x0120) and MeshSeq tunes (0x0180). Mentions Only in the channel menu.

**Settings.** Telemetry sharing per audience and per contact, replacing the Trusted Contacts
picker. Low-battery alert. Spruce theme. Key import and regeneration go through
`ConnectionManager`, with recovery when interrupted.

**Launch and battery.** A background launch no longer builds the UI. Location, MapLibre,
TipKit and StoreKit start on first use or first foreground. Chat lists refresh on return to
the foreground instead of in the background. Fixes the iOS 18 launch abort.

**Protocol.** Radio CLI matches firmware 1.19. Fractional time zones. Secrets are redacted
from CLI logs. No new companion command codes; the fork's sync IDs 1–4 are clear.

**Data model.** One new table (`ContactAvatarRecord`), Contact Watchlist and firmware
columns, and an index on `Contact.publicKey`. `Contact.avatarImageData` stays as a legacy
column that is copied to the new table and then cleared. Additive and lightweight,
**provided the schema list is the union of both sides** (§3 D).

**Build.** Version 1.9.0. New background mode `fetch` and a `battery-refresh` background
task. MessagingUI moved to the MeshCore-One organisation (same revision). `swift-crypto`
added to MeshCore for non-Apple platforms only. `MeshCoreTestSupport` linked into `MC1Tests`.

**Already fine (checked):** MeshWX uses datagram type 0xFF10, and upstream's new receive path
drops types it does not know without consuming the event that `WeatherService` reads; the
signal bars, mapper and benchmark engines use only traces and discovery, so the request gate
does not hold them; the sent-echo code, including the fork's content-hash stamp, merges
intact and also serves picture and tune echoes.

## 3. Must fix in the merge

"Silent" means git reports no conflict, or the obvious resolution is wrong.

**A. Critical — `prepareConnection`: keep the fork's radio-swap logic [read].**
`ConnectionManager+Preparation` conflicts in the block that decides sibling, ghost and
adopted rows. Taking upstream's side brings back the takeover that 1.7 §3 A removed. Keep
the fork's block and add upstream's three changes inside it:
- Ask for the auto-add config only when `supportsAutoAddConfig`.
- When the key changed, `disconnectAllRemoteNodeSessions` for the row's final radioID.
- Reset `membershipBatch` when the key changed. `previousPublicKey` comes from
  `canonicalExisting` or the adopted row, **never from a sibling**.

**B. Critical — scoped radio erase must come first [read].** `completeRadioErase` conflicts
exactly at the fork's `isScopedToDevice` early return. Without it, erasing one radio wipes
the history its sibling still uses (1.7 decision 2). Keep the early return, then
`commitDeferredWrites()` and `ensureLegacyContactAvatarsMigrated()`. The scoped path must
not touch avatars.

**C. High — channel slot changes now reset more [read].** `applyRadioChannelInfo` clears
notification level, pin, flood scope and the enabled flag when a slot's secret changes. Put
all of it, and the Recently Blocked cleanup, inside the fork's `!keepingHistory` test.
Otherwise a radio swap wipes channel pins and mute settings. `batchSaveChannels`' new cleanup
for unconfigured slots must also respect the held-history arguments (1.6 §3 C). Test: a swap
with a different channel layout keeps pins, levels and scopes.

**D. High — schema list [read].** `PersistenceStore.swift`: the fork's list plus
`ContactAvatarRecord`. Taking upstream's side drops `MapperCellObservation`,
`IdentityDeletion`, `SurveySession`, `SignalSurveyPoint` and their rows. In the history
comment, upstream's v11→v12 and v12→v13 become the fork's v14→v15 and v15→v16.

**E. High, silent — channel reactions would change wire format [read].** The fork sends
emoji first (`👍@[Name]`), the only form every stock release shows (docs/Reactions.md,
decided 2026-10-04). Upstream's send queue now calls a new
`buildReactionText(emoji:target:)`, which writes mention first. That call merges cleanly.
Make the new function emit emoji-first from `target.senderName` and `target.messageHash`,
and point the older overload at it. Picture and tune reactions use the same function. Test
the exact bytes for text, picture and tune targets.

**F. High — reactions hidden by Text Rules again [read].** 1.7 decision 5 lives in code that
upstream replaced with a shared `receiveChannelMessage`. Its hunk looks like leftover
duplicate code; deleting it loses the rule. Put the `isReactionText` exemption before
`shouldSuppressChannelMessage` in the new function. `admitDirectMessage` keeps its own
exemption in the trial merge.

**G. High — key import and regeneration [read].** Upstream's `importIdentity` rebuilds the
connection itself and does **not** run `prepareConnection`.
- Ghost and sibling joins are covered: `importConnectionIdentity` does both and arms the
  swap guard.
- A **brand-new key** is not. Today the fork's reconnect notices the changed key and arms
  the guard; upstream's path updates the row first, so nothing notices later. Arm it in
  `importConnectionIdentity` when the key changed and neither join applied.
- Then drop `reconnectAfterIdentityChange()` from the two sheets, or the radio reconnects
  twice.
- `setUpConnectedRadio` can keep `settingsService.importPrivateKey` plus the reconnect; both
  still exist. Do not mix the two paths in one flow.
- Tests: regenerate arms the guard; importing a sibling's key joins its history once.

**H. High — per-radio settings (decision 1) [read].** Upstream deleted
`MC1/Models/DevicePreferenceStore.swift`, moved it to MC1Services and keyed GPS settings by
`radioID`. Sibling radios share a radioID, so they would share one GPS source and one
auto-update switch. The one-time migration keeps the first row's value and **deletes the
others**. Take the new location, move the fork's settings there (signal bars, location
prompt, swap offers, set-up, adaptive power), key everything by `deviceID`, and leave the
migration out. Rewrite upstream's callers: `LocationSettingsSection`, `LocationPickerView`,
`AppState+DeviceActions`, config import.

**I. High — notification taps [read].** The notification delegate moved out of
`NotificationService` into the app's `NotificationCenterRouter`. Two weather behaviours are in
the deleted half: silent alerts stay in Notification Center (`.list`), and a tap opens the
Weather tool. Add the first to `NotificationService.shouldPresent` and a weather case to
`parseResponse` and `handleNotificationAction`. The router presents a banner when no radio
is connected, so the silent rule must not depend on `services`. Call
`notificationRouter.adopt` in `adoptRealStore` as well as the two places upstream does.

**J. High — map camera and layers [read].** `MC1MapView` has 11 hunks. Upstream turned camera
requests into a stored `CameraCommand` and moved layer updates into
`syncStyleLayersIfReady`. Take that structure and add the fork's parts to it:
- `cameraBounds` and per-side padding (mapper, traffic map, weather map) on the command.
- The "not while the user is touching the map" gate, which upstream's
  `applyCameraRegionIfNeeded` lacks. The mapper's follow-me needs it. The request must stay
  pending, not be dropped.
- Reduce Motion on camera and cluster moves.
- `overlays` and `labelPlacement` inside `syncStyleLayersIfReady`, each with
  `wakeFrameRate()`. Without the wake, overlays update at 1 frame per second [inferred].
- Badge tap before upstream's new line tap, then the map tap.
- Renames: `cameraBottomSheetFraction` and `cameraEdgePadding` → `fitPadding`;
  `viewportSnapshotProvider`, `onViewportReady`, `onViewportCapture` → `viewportHandoff`;
  `onMapGeometryChange` → `geometryObserver`. A sheet *fraction* becomes points, so
  `SharedRouteMapView` and its three hosts must compute the height.

**K. Medium — location service [read].** `CLLocationManager` is now optional and created on
first use. The fork's continuous stream and full-accuracy request use it directly: call
`activateIfNeeded()` first. `isAuthorized` is false until iOS answers, so starting a mapper
ride or `requestPhoneFixIfStale` right after launch would give up silently. Wait on
`resolveAuthorizationStatus()` in both. `MapperFixCache` and `AppState+SignalBars` read
`isAuthorized` too.

**L. Medium — background refresh [read].** Use `noteContactsChanged()` in place of
`contactsVersion += 1`, but keep the signal-bars directory refresh outside it so it still
runs in the background. In `MC1App.handleScenePhaseChange` keep both
`handleRideScenePhaseChange` and `updateScenePhase`. In `ContentView` take upstream's
`handleBecameActive` and keep only the fork's location `onChange`; the merge otherwise calls
it twice.

**M. Medium — `MC1App` launch [read].** Keep the fork's store-recovery screen and all its
exits; upstream's side calls `fatalError` there. Add the router, the deferred TipKit setup,
the Wi-Fi launch argument and the `.backgroundTask`. Upstream removed the launch-time StoreKit
load; the fork can drop it too.

**N. Medium — keep rules in cleanup [read].** `removeUnfavoritedNodes` must pass
`!isFavorite && !isPinned` through upstream's new batch arguments. Check the fork's
post-sync order still holds now that a cleanup can stop early or resume in the foreground.

**O. Medium — send stamps [read].** `createOutgoingChannelMessage` gained `senderNodeName`
and lost `async`; the fork needs `async` for the send location. Keep both, and await it in the
new picture and tune paths. At transmit, keep the fork's location re-stamp and upstream's
`timestampUpdated`.

**P. Low.**
- `HeardRepeatsService` now remembers recent message keys. "Copy to This Radio" moves
  messages between slots and rewrites those keys, so repeats of a just-moved message are
  missed until the next connect. Call `configure(radioID:)` again after `vacateSlot`.
- `DeduplicationKey.movingChannel` handles picture and tune keys as they are (same slot
  prefix). Add a test.
- Every `ContactDTO(from:)` in the store must become `makeContactDTO(s)`, or the photo is
  missing. Check fork-only fetches.
- Telemetry permissions are written to the connected radio only. A sibling keeps its own, as
  the Trusted Contacts picker did.
- Keep the fork's batched dedup-key backfill in `performRadioIDMigration`; take upstream's
  key name. Both use `hasPopulatedRadioIDs`, so it does not run again on the phone.

## 4. Compile breaks after resolution

- `commitPendingRxLogEntries()` → `commitDeferredWrites()` in `vacateChannelSlot`,
  `reconcileGhostIdentity` and the radio erase. `flushPendingRxLogEntries` still exists.
- `SettingsSubpage`: `.trustedContacts` and its view are gone; use `.telemetry` and
  `.telemetrySharing`. Keep `.deviceNotificationRules` and `.copyToRadio` in every switch.
- The four map argument renames (§3 J): `HeardRepeatsMapView`, `MessagePathDetailView`,
  `PacketScopeDetailView`, `SharedRouteMapView`, `SignalMapperCoverageView`,
  `TrafficHeatmapView`, `WeatherAlertMap`, plus map tests.
- `locatedSender(for:)` takes a `MessagePathSender`; the fork's static version is used by
  `PacketScopeCoverageMap` and `SharedRouteMapView`.
- Message fragments gain `.mcoImage` and `.meshSeq`; the fork's `.sharedRoute` must stay in
  each switch (`FragmentLayout`, `UnifiedMessageBubble`).
- `loadOlder()` returns `[MessageDTO]` upstream and `OlderPage` in the fork (decision 2).
- `MeshCoreOpenReactionParser.parseV1` and its two handlers are gone (decision 5), and
  `handleChannelReaction` lost `receiveTime`.
- `.statusResolved` carries `timestampUpdated`.
- Upstream's new `MessagePathPreviewRow` and `MessagePathMapPreviews` use
  `MessagePathMapView`, `MessagePathPreviewMap` and `MessagePathPreviewSnapshot`, which the
  fork deleted (decision 3).
- Deleted action-sheet pieces: `ActionInfoRow`, `ActionsPreviewHeader`,
  `ActionsEmojiSection`, `ActionsButtonsSection`.
- `ChannelService.init` needs the fork's three store protocols plus
  `retryFailedChannelsDelay`.
- `L10n.swift` is generated: `swiftgen config run --config swiftgen.yml`, never hand-merged.

This list comes from reading. Expect more from the first build.

## 5. Conflict resolution notes by area

**Connection and persistence.** §3 A–D, G, N. `ConnectionManager+Lifecycle`: upstream's
call with `defaults:`, keep the fork's log line, skip the GPS key migration.
`BLEStateMachine`: keep `releaseCentralManagerForAccessoryPicker()`, take the `.utility`
queue.

**Messaging.** `MessageService`, `ServiceContainer`: both sides' parameters
(`phoneLocationProvider`, `heardRepeatsService`, `datagramPathHarvest`).
`ChatSendQueueService+ChannelDrain`: upstream's `target`, wrapped in the fork's
`indexesAsReactionTarget`. `HeardRepeatsService`: keep `repeatDetail` and add upstream's new
helper; the two are interleaved in one hunk. `MessageBuildInputs`, `DeduplicationKey`,
`AppStorageKey`: both sides.

**Chats.** `ChatCellContentFactory`, `ChatConversationMessagesContent`: both sides.
`UnifiedMessageBubble` spoken text: upstream's three branches, then the fork's duplicate
count after all of them. `ChatMessageBakeState+ItemBuild`: the fork's duplicate plan and
upstream's `style`. `ChatViewModel+MessageActions`: `messagePreparedForResend` first, then
`noteResendRequested`. `ChatViewModel+ConversationList`: keep `pushNotifSyncToFirmware`, add
`toggleMentionsOnly`; it goes through `setNotificationLevel`, which pushes the radio's rules.
`RoomConversationView`: the fork's room dependencies and upstream's search setup.
`ContactDetailState`: keep `offlineDataStore`. Search, actions sheet and path screens:
decisions 2 and 3.

**App.** `AppState` disconnect: the fork's teardown calls plus upstream's prewarm cancel and
`clearNavigationLinks` test. `NavigationCoordinator`: upstream's `nodesSelection` version
with `signalMapperRideActive` on all three clears. `ToolSelection`, `ToolDestinationView`: the
fork's three tools plus `.liveMap`.

**Settings, theme, support.** `NotificationSettingsView`: upstream's permission handling plus
the fork's Device Rules row. `DeviceIdentitySection`: both. `AppearanceView`: upstream's
layout without the store button. `SupportDevelopmentView`, `StoreCatalog`,
`FeedbackView`, `AboutSection`: the fork's. Re-delete `ContributionRow`, `ThemeBundleCard`,
`ThemesPurchaseSection` and `BLEStatusIndicatorView`. Check the new
`SupportSettingsSection` and support cards for purchase links; they merge in without a
conflict.

**Project files.** `project.yml` and both plists: the fork's names and strings, upstream's
versions, `fetch` and the task identifier. `.gitignore`: both. Leave out `CLA.md` and
`.github/workflows/cla.yml`, which cover contributions to upstream. `ForkCredit` and the git
remote still use the old `Avi0n` address; upstream is now `MeshCore-One/MeshCoreOne`.
`ci/include-maplibre-dsym.sh` reads the version from `project.yml`; check that 7.1.0
publishes a dSYM.

**Strings (35 files).** Keep both sides' keys in `Chats`, `Settings` and `WhatsNew`, then
search for new "MeshCore One" and "MC1" text and `meshcoreone.com` links.

**Tests upstream deleted and the fork changed.** `CanonicalIdentityConsumerTests`,
`ChannelResendPreparationTests`, `StoreCatalogTests`, `EventFilterFactoryTests`: move the
fork's cases to a surviving suite before deleting, above all the "contact with messages is
kept" rule.

## 6. Owner decisions (1–5 decided 2026-12-22; 6–8 assumed)

1. **GPS settings: per radio.** Upstream shares them between radios with one identity.
   Whether to use the radio's own GPS depends on that radio's hardware, and per radio is how
   the fork works today (§3 H).
2. **Message search: upstream's.** It also searches rooms, and jumps straight to an old
   message where ours pages back for up to 10 seconds. Two things stay from ours: opening a
   collapsed duplicate, and revealing search by scrolling up a little from the newest
   message, because the radio pill has the toolbar slot upstream uses for its button. The
   rest of the fork's search code goes, and `loadOlder()` takes upstream's return type.
3. **Message actions: upstream's new sheet with the fork's rows added** (Network View,
   repeats map, observer count), opening the fork's path, repeats and Network View screens.
   Upstream's preview files come back only as far as its RX Log and details views need them.
4. **Overlapping tools: keep all four.** Live Map beside our Traffic Map, Watchlist beside our
   Repeater Watch. They do different jobs: live packets or accumulated traffic; saved battery
   and firmware or a live range test.
5. **Old meshcore-open reactions (v1): follow upstream** and stop reading them. A reaction
   from a very old meshcore-open build will show as text. Update docs/Reactions.md.

**Assumed (stated to the owner, no objection):**

6. **Base:** a new `upstream-sync-1.9` from `feature/los-coverage`, so Line of Sight ships in
   the same build. If that work is not ready, cut it from `main`; the conflicts are the same.
7. **Version and What's New:** 1.9.0 everywhere including `MC1UITests` (new App Store Connect
   version, Beta App Review). Sheet: Watchlist, Live Map, message search, quick replies,
   pictures. Leave out Spruce. Credit link "1.7" → "1.9".
8. **Spruce theme:** treated like the other paid themes, listed only for people who own it.
9. **Already decided, unchanged:** emoji-first reactions (2026-10-04), Text Rules never hide
   reactions, and the 1.6 and 1.7 decisions on siblings, erase and favourites.

## 7. Order of work

1. Commit this plan with the decisions recorded.
2. Back up the phone store to `phone-backups/`.
3. Create the branch. `git merge v1.9.0`, rerere on. Resolve persistence and schema first,
   then MeshCore, connection, messaging, map, chats, settings, strings, project files.
4. §3 A–D with tests before anything builds on them. They protect stored history.
5. §3 E–P, then §4 until both packages, the app and the test targets build. Run
   `xcodegen generate` and SwiftGen.
6. Tests: MeshCore; MC1ServicesTests in chunks of 20 suites; MC1Tests without the StoreKit
   suites. Compare failures with a pristine v1.9.0 worktree before calling any "known". Run
   the fork suites listed in 1.6 §7, plus new tests for §3 C, E, F, G, H and I.
7. Open a copy of the phone's store under the merged build. Compare counts of devices,
   contacts, channels, messages, repeats, reactions, pins **and contact photos**, since the
   photo move clears the old column. An older build will not show photos afterwards.
8. Simulator: every map screen (MapLibre 7.1), an iPad pass, search, the actions sheet.
9. Phone: upgrade in place; switch between two radios with one identity and check channel
   pins, levels and GPS settings; regenerate and import a key; a mapper ride with the screen
   locked; a weather alert tap with the app closed; a reaction seen from a stock app;
   Bluetooth ↔ Wi-Fi.
10. Write "As built" and the beta notes. Merge to `main` on the owner's word.

**Risk, highest first:** stored history on a radio swap or erase (§3 A–D), then maps (§3 J),
then chats (decisions 2 and 3).

## 8. As built (2026-12-22)

Merged on `upstream-sync-1.9`. The five decisions in §6 were followed. What differs from the plan, or is easy to undo by mistake at the next sync:

- **Chat search reveal.** Scrolling up shows a small pill, not the find bar. Upstream's find bar replaces the composer, so opening it on a scroll would take the text field away from someone who is only reading back. The pill, Command-F and a VoiceOver action open it. The toolbar slot stays with the radio pill.
- **One path row (owner, 2026-12-22).** The first 1.9.0 build showed upstream's Path & Details and
  our View Path side by side. View Path is gone: Path & Details has Reply with Route, and its map
  preview opens our full map (`MessagePathDetailView`) on the same arrival. Preview, hop names and
  full map all use the message's own receive-time fix. `MessageRouteInfo` builds the "RX via" text
  for both. Network View keeps its own row.
  Sent messages got the same: the map of every echo is a button inside Repeat Details.
- **Slot changes during a radio swap.** `applyRadioChannelInfo(_:to:keepingHistory:)` holds back every reset upstream added (pin, level, region, messages) while the channel guard is armed.
- **Key import.** `importConnectionIdentity` rebuilds the connection without `prepareConnection`, so it arms the swap guard itself when the key is new and no other radio has it.
- **Moved channel history.** `ChannelService.onChannelHistoryMoved` makes `HeardRepeatsService` reload its keys after a duplicate slot is emptied. `DeduplicationKey.movingChannel` covers picture and tune keys.
- **Reactions.** `ReactionService.buildReactionText(emoji:target:)` is the one place the send queue builds a channel reaction, and it is emoji-first. meshcore-open v1 is no longer read. **Upstream's docs/Reactions.md says a later release will stop accepting emoji-first.** Read that file first at every sync: the day it ships, our reactions show as chat text on stock apps.
- **GPS settings** are keyed by `Device.id`. `DevicePreferenceStore` now lives in MC1Services.
- **Contact deleted by the radio.** The fork keeps a contact that has messages. `CanonicalIdentitySettlementTests` was changed to match.
- **Weather alerts** go through upstream's `NotificationCenterRouter` as `NotificationUserAction.weatherAlertTap`; a silent alert is listed without a banner.
- **Store.** History v15 is upstream's schema with the fork's fields, v16 adds `ContactAvatarRecord`. See "Migration" below.
- **Purchases.** Upstream's purchase screens and their tests are removed. Spruce is in the catalog and shows only for owners. About keeps its Support row.
- **SurveyKit** accepts swift-crypto 3.x to 5.x, because MeshCore now pins 5.0.0 and the survey server is still on 3.x.
- **MapLibre symbols.** 7.x no longer publishes a separate dSYM, so `ci/include-maplibre-dsym.sh` gets a 404 and only warns. The dSYM is inside the 7.1.0 xcframework, which Xcode should copy into archives by itself. Look for `MapLibre*.dSYM` in the first 1.9.0 archive; if it is there, remove the script and its build phase.
- `CanonicalIdentityConsumerTests` and `ChannelResendPreparationTests` were removed; upstream's settlement and resend suites cover the same behaviour.

### Checks

- MeshCore 499 tests, MC1Services 4,343, SurveyKit 31: all pass. MC1Services has to run with
  Swift Testing's parallelization width at 1; wider runs give false failures.
- App tests: about 4,670 in eight groups, without the StoreKit suites. Left failing, none from
  this merge: `NeighborSNRMapBuilder` "ambiguous fallback neighbor" (the fork fixture conflict
  recorded for 1.6), `SettingsTabNavigation` on Appearance and `NodeAuthenticationViewModel`
  "failed flood fallback" (both fail the same way on v1.9.0).
- `InlineImageRedirect` "malware-blocked hosts" fails once the app has downloaded a newer block
  list: the test takes its host from the bundled list. It passes on a fresh install.
- `MC1UITests` compiles; it was not run.
- App tests need `defaults write com.apple.Accessibility AccessibilityEnabled -bool true` in
  the simulator, `-collect-test-diagnostics never`, and one simulator at a time on this Mac.
  Without the first, every test that reads the accessibility tree fails.

**Migration.** Today's phone store (456,164 rows) opened in the 1.9.0 app in the simulator:
integrity ok; every row count, per-channel message group, pin, favourite and channel setting
identical. The only change is the new, empty `ContactAvatarRecord` table (no contact has a photo).

**Installed on the phone 2026-12-22 10:23** (Debug, 1.9.0 over 1.7.1, built from this tree
before the commit). Backups: `phone-backups/2026-12-22-1012-before-upstream-sync-1.9-install/`
(store, settings, external data, mapper log) and `…-just-before-1.9-install/` (store). After the
first launch: integrity ok, devices 6, contacts 660, channels 89, messages 145,602, repeats and
reactions unchanged; no message group smaller, no channel name or pin changed.

**Still open (needs the phone or the owner):**
- Everything in §7 step 9: two radios on one identity, key regenerate and import, a mapper ride
  with the screen locked, a weather alert tap with the app closed, a reaction seen from a stock
  app, Bluetooth ↔ Wi-Fi.
- Map screens under MapLibre 7.1, the search pill and the message sheet by eye; an iPad pass.
- "What to Test", the tester groups and Apple's beta review, in App Store Connect.

**Changed from upstream's message sheet (2026-12-22):** the SNR is the last hop's, so it is no longer
beside the hop count in the sheet's row or on the arrival capsules. The details call it "Last hop to
you", name the repeater, and say that earlier hops are unknown; for a sent message, that the echo's
signal doesn't show how well the repeater heard you (`MessageSignalSource`). Only a message heard
with no repeater in between keeps it in the row. Expect conflicts here on the next sync.

**Merged into `main` and pushed 2026-12-22**, on the owner's word, with the changes made after the
install: one details row per message, Path & Details at full height, and the rebuilt Network View
(docs/PACKET_SCOPE.md).

**Uploaded to TestFlight 2026-12-23** as 1.9.0 (1), with `xcodebuild archive` and `-exportArchive`.
`fastlane beta` is upstream's: it signs and uploads `io.pocketmesh.app`, not this app.
