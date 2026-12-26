# Weather tool UI — rework spec (v2)

Status: v2, 2026-09-14, after three adversarial reviews (first-time user and wording; severe
weather and data honesty; SwiftUI feasibility and state completeness). Replaces the first-cut
screen shipped in `5244d996`. §3 records every review finding that changed the design, and the
ones that were rejected, with the reason. Revised 2026-09-15 after three reviews of the built
screen (first-time user; honesty and airtime; SwiftUI engineering); §3.1 records those, and the
changes made the same day to match the bot's spec revisions 2 and 3 (R-1 to R-14). Alert
notifications were added on 2026-09-16 (§16), to Rafael's decisions (§3.1 N-1 to N-8). The screen
was **reshaped on 2026-09-16** to Rafael's answers to fourteen questions about its shape: §3.2
records every answer and what it overturned, and §4, §5 and §7 to §12 are written to it. That
build was then driven against Rafael's own restored data and he rejected it — *"it's atrocious"*;
§3.1.1 records the defects that drive and a second one found (U-1 to U-29) and what changed, and §4, §10,
§11 and §12 are written to those too.

## 1. Why the first cut failed

Rafael opened it on his phone (iPhone 15 Pro Max, live WX-AUS on the air) and asked why there
was a long list of observations already, why he had to scroll to find anything, what the
CT NJ NY TX tab bar was, and where the stations and the warnings came from. The phone's own
state file (`devicectl` copy, 23:25) answers each one:

| What he saw | Cause in the data | Cause in the UI |
|---|---|---|
| A long list of observations | The bot broadcasts its whole coverage batch hourly: 14 central-Texas stations | Every station a four-line row, no primary reading, no ranking that meant anything |
| Scrolling for everything | — | Seven sections at one level: warnings, 14 stations, three forecasts × 7 rows, a product panel |
| CT NJ NY TX tabs | Someone else on the mesh asked for Central Park NY and San Juan forecasts; answers are broadcast, so the phone kept them | The text section took its office from the newest forecast held (New York, OKX) and offered OKX's states plus the stations' Texas |
| "Where do the stations come from?" | Observation messages, type 4 | Nothing on screen named the source, the area or the time |
| "What would the warnings be from?" | Warning and digest messages for the bot's coverage; the phone had **no digest yet** | "No active warnings" shown while the app did not know |

Further defects in the same data:

- **The live bot's forecasts are daily, not 12-hour periods.** All three held forecasts start
  at period 0 with seven entries, each carrying a high and a low (Austin Camp Mabry: 102/77,
  100/78, 98/75, 97/73, 98/74, 99/76, 96/81). Spec §7 describes alternating day/night periods,
  one temperature each. The first cut labelled them Today / Tonight / Tomorrow night and
  showed only the high: "Tonight High 100°".
- **Placing the phone outside coverage ranked nonsense as "now".** In the simulator (location
  in California) the nearest of the 14 stations was Llano, the westernmost.
- WX-AUS's advert carries no position (0,0).
- *(Corrected after review.)* The radio's channel table does carry `#meshwx`, at slot 31 of 32,
  beside the legacy `#meshwx-discover` and `#aus-meshwx-v4`. An earlier draft said it was
  missing; that came from a query whose output was cut off.

## 2. Principles

1. **One place drives the screen**: where you are, or a town you searched. Alerts, current
   conditions and the forecast all answer for it, and the screen says which place it is.
2. **Silence is not calm.** *Narrowed by §3.2 Q13:* the green check is gone, and a place page
   says nothing at all on a quiet day. What the phone does not know is still said — in the radio
   row, which turns orange when the alert list is old or messages were missed (§10), on the radio
   page (§12), and by the out-of-area line (§8). The rule is unchanged; only where it is written
   has moved, and nothing anywhere reads as reassurance.
3. **Every number names its source and its age**, measured on the bot's clock (`now`, `ts`,
   `issued`), never on when the phone happened to read it out of the radio's queue.
4. **An answer on the channel is everyone's.** Other people's answers are kept and labelled
   as theirs; this phone's own requests are said to be public before they are sent.
5. **Asking costs everyone airtime**: one deliberate tap, a button that says what it asks,
   progress where you can see it, nothing automatic (picking a town is the tap for its forecast,
   §3.1 O-1), and no second request for anything the
   channel delivered in the last five minutes.
6. **Details one tap away, not one scroll away.** *Narrowed by §3.2 Q1 and Q3:* a place page is
   one list, top to bottom, answering "what's the weather here" — conditions first, alerts a
   banner when there are any. There are four drill-ins and no cards that open pages.

## 3. Review decisions

| # | Finding | Decision |
|---|---|---|
| A1 | A green check could sit beside a tornado warning one county over | **Adopted.** Alerts near the place (≤ 50 km) are rows in the card with distance and direction; the green check appears only when nothing is active anywhere in the bot's area |
| A2 | Ask buttons stay live when the answer cannot arrive (old firmware, no channel) | **Adopted.** Buttons are replaced by the blocking reason |
| A3 | The coverage centroid names "Brushy Creek" and a Georgetown forecast | **Adopted.** No centroid place; with no location the card asks "Where do you want weather for?" |
| A4 | A searched town sticks and answers tomorrow's "anything dangerous?" | **Adopted.** Searched places last for the visit; the header offers "Back to my location" |
| A5, M7 | "updated 2 min ago" reads as "everything is current" | **Adopted.** "WX-AUS heard 2 min ago"; time words cut to *as of*, *issued*, *heard* |
| A6 | Unknown state jargon; the button does not help when the feed is stale | **Adopted.** Plain reasons, button only where it can help (§7.4) |
| A7, M5 | Button feedback vanishes or never appears | **Adopted.** Status keyed by request, persists until the next tap, names the time |
| A8 | Asking is public and nothing says so; New York looks like a bug | **Adopted.** Footer under ask buttons; "Asked for by others nearby" section, 24 h expiry |
| A9, B5c | Outside coverage "none nearby" reads as calm | **Adopted.** "WX-AUS doesn't report on Dallas, so alerts there are unknown" |
| A10, M13 | Three answers do not fit above the fold on a storm night | **Adopted.** Promise alerts + Now only; cap alert rows at 2 + "N more" (storm warnings and unfinished upgrades never fold, §7.3) |
| A11 | Source of stations and warnings still not on screen | **Adopted.** Source lines on both cards and screens |
| A12 | Raw names ("Draughon-Miller Cntrl Tx Rgnl Arpt") | **Adopted.** Abbreviation expansion and suffix stripping |
| A13 | Seven verbs for one action | **Adopted.** Every radio request starts with "Ask" |
| A15 | METAR/TAF unreadable in "Reports" | **Adopted.** Moved into the station screen as "Pilot report (coded)" |
| B1 | Freshness by receipt time; clock skew ends warnings early | **Adopted** bot-clock ages. **Rejected** the clock-offset estimator for this cut: a covering alert that passed its expiry in the last 15 min stays as "Expired · no update received", which absorbs realistic skew without guessing an offset |
| B2 | Gap, missing identity or unfinished upgrade does not block the check | **Adopted** in the reducer (gap tracking, upgrade markers) and in §7.4 |
| B3 | A cached or older digest deletes newer warnings | **Adopted** in the reducer: a digest never removes or shortens a warning received after it was built (10 min margin, 2 min since the bot was found to keep no cache, R-3); an older digest is ignored. **Rejected** exact-length decoding: the reference codec accepts trailing bytes; the slot filter (M3) is the protection instead |
| B4 | One bot's data drives the card | **Adopted.** Alerts are the union across bots, deduplicated by identity |
| B5 | "Coverage" invented; the check claims more than was tested | **Adopted**: station footprint from multi-station batches in the last 24 h; the check requires the place inside it. **Adopted in part**: office coverage is only claimed *against* ("may not carry alerts for Bell County") when the bot has shown the offices it carries |
| B6 | Point test without uncertainty; old fixes; saved place far away | **Adopted.** Uncertainty radius, "near" rows, last-known location never earns a check |
| B7 | The design invites a request storm | **Adopted**: overheard answers satisfy the five-minute rule; no retry once the bot has been heard. **Rejected** random send jitter: overheard answers already collapse a storm to the first answer (the bot has no cache of its own, R-3), and jitter delays the one tap that matters. **Changed**: a bot not heard for 90 min gets a caption, not a block |
| M1 | Stale readings beat fresh ones; "59%" unlabelled | **Adopted** |
| M2, m1 | Forecast labels wrong after midnight; grouping hides storms | **Adopted.** Rows relative to now; merged flags; shape read from the data |
| M3 | Weather data accepted from any channel slot | **Adopted.** Only the slot holding the `#meshwx` secret |
| M4, M6 | Text shown under the wrong label; someone else's forecast settles yours | **Adopted.** Replies record the request that produced them; forecasts always asked by point index; "Home forecast" removed |
| M5 | Tornado warning folded behind shorter-lived warnings | **Adopted.** Fixed event priority (§7.2) |
| C-B1 | Pushing a screen detaches the model | **Adopted.** The model lives as long as the tool |
| C-B3 | Confirmation dialogs become popovers anchored to vanishing banners on iPad | **Adopted.** `.alert` only |
| C-M3 | Offline, every bot looks heard-only | **Adopted.** Bots read from the offline data store |
| C-M7 | ScrollView cards invisible on the default theme | **Changed.** The screen is an inset-grouped `List` whose sections read as cards; theming comes free |
| C-M8, M9 | Tables and geometry on the main actor; recomputation unspecified | **Adopted.** One snapshot built off the main actor on defined triggers |
| C-M11 | Value-based navigation links do not push in the compact stack | **Adopted.** Destination-closure links |
| — | Radio's configured position as a place source | **Rejected.** Often a home address or deliberately offset; an unlabelled hand-typed coordinate is exactly the false-calm path B6 describes |
| — | Tapping a station makes it primary | **Rejected.** Details only |
| — | Local notification for a new covering warning | **Adopted 2026-09-16**, opt-in and per place (§16, §3.1 N-1 to N-8). Warnings are broadcast on `#meshwx` as they happen, so filtering them on the phone costs the mesh nothing |
| — | A map of everywhere in the country under an alert | **Adopted 2026-09-20** as the Area sweep (spec §12, §17), reached from the alerts list. **Airtime is the constraint the owner set**: a sweep is up to eight packets broadcast to the whole channel, so the screen asks on a tap and on nothing else — not on appear, not on a pull, not on a timer, and never from Update — and the button says what the tap costs before it is spent. **Rejected** a stations map's treatment of a rate limit as an error: reason 4 on a sweep means another radio has just spent those packets and this phone is about to be handed the same map, so it is worded as that and never as a failure. A cut or partial sweep is still drawn, labelled, and forbidden from claiming the country is clear |

### 3.1 Implementation review decisions (2026-09-15)

| # | Finding | Decision |
|---|---|---|
| I-B1 | With no station batch held, a list from a bot that doesn't cover the place earned the green check | **Adopted.** `coverageUnknown` status (§7.4); empty coverage never reaches "none" or the check |
| I-B2 | A Tornado Warning 8 km away folded behind two Heat Advisories whose outlines were loading | **Adopted.** Order §7.2, fold §7.3 |
| I-B3 | "Ask for alerts" sent `>w` whenever any bot had something outstanding, and could repeat | **Adopted.** Decided from the source bot (`WeatherAlertRequests`): `>d` for a gap, `>w <identity>` for one missing, `>w <county>` for several or an unfinished upgrade. `>w` answers fill a five-minute slot, bypassed while something is still outstanding. **Kept** the 10-min gap margin: a `>d` served from the bot's cache can predate the gap (§14 Q3). *Superseded by R-3 and R-6* |
| I-B4, I-B17 | Messages drained from the radio's queue at connect filled the five-minute slots and counted as hearing the bot | **Adopted.** Backlog is marked while the poller drains; it updates state but fills no slot and is not "heard" (`lastLiveHeardAt`). Slots also skip duplicates and ignored older lists, and carry the content's own time |
| I-B5, I-B10 | Any text reply with the right subject was taken as this phone's, and text had no slot | **Adopted.** Settled and owned only on a content match (§12); a complete owned reply fills a slot |
| I-B7 | Cross-bot dedupe by receipt time could replace an extended copy with an expired one | **Adopted.** Active copy first, then the later expiry |
| I-B11 | "Add #meshwx" could overwrite a user's channel in slot 1 before the channel sync finished | **Adopted.** The banner and the write wait for channel sync; the slot is re-read from the radio before writing |
| I-B14 | A place far from every forecast point got that point's forecast as its own | **Adopted.** 115 km reach (§9) |
| I-B15 | "Asked for by others nearby" has no distance filter | **Rejected.** Retitled "Other people asked WX-AUS about"; no nearness claim is left to filter |
| I-A3 | "Weather radio 041D" shown everywhere | **Rejected.** Simulator artefact (no contacts); the phone names the bot from its contact |
| I-C2 | The 30 s tick ran a full rebuild with database and disk reads | **Adopted in part.** The rebuild stays (expiry on time depends on it) but reads cached inputs; no tick while inactive. Rebuilding only at computed time boundaries **rejected** as fragile |
| I-C5 | The compact/regular shell swap (rotation, Split View) destroyed the model | **Adopted.** The model is held for the tool visit outside the view |
| I-A | First-time user review: on a storm night Now fell below the fold; "none has arrived" read as "no alerts"; "radio" meant two things; rows never said they covered you; a purple crosshair pin; taps with no visible result | **Adopted.** Source footer folded into the status line, one-line header, "Alerts for Austin", "your radio" only for the user's device, answer confirmations with "nothing new", a bottom pending bar, plainer picker, station and detail wording. Drawing the coverage footprint on a map: not in this cut |
| O-1 | Rafael, 2026-09-15: search was hard to find, picking a town fetched nothing, and San Juan showed no current conditions | **Decided by Rafael.** A "Search a town" button under the header's second line. Picking a place asks for its forecast once, from the first build that shows it, when no fresh forecast is held and nothing blocks asking: the only request without its own button, and picking is the tap. With no held reading within 80 km, the Now card names the nearest bundled station within 80 km and offers "Ask for current conditions" (`>o <ICAO>`). The picker also finds stations by airport-code prefix |
| R-1 | With a snapshot and nothing blocking, every request read "No weather radio to ask yet" and nothing was sent, picking a town included | **Adopted.** Only a missing snapshot means no bot |
| R-2 | The bot's `seq` started at random on every restart and a resend lands 8–10 s late, behind newer packets: a restart read as reordering set its warnings aside, and a reused `seq` was dropped as a copy | **Adopted.** Up to 32 behind is out of order; further behind, or the newest `seq` with new content, is a restart that starts a new stream and counts as a gap. Copies match `seq` and a content fingerprint. Out of order, a warning is stored unless held or cancelled in the last hour, a cancel always applies, a digest takes the build-time check. *Changed by M-1 (§3.4): a late packet that fills a missing number ends it; one that fits none still needs a list.* |
| R-3 | Spec revision 2: the bot keeps no answer cache | **Adopted.** Digest margin 10 → 2 min (clock difference only). The five-minute rule stays as airtime etiquette ("already received") but never holds back an alert request while a gap newer than the held answer is outstanding, nor once a list built now could clear a gap the held list could not. *Relaxed by M-1 (§3.4): the answer to this phone's own request needs no margin, nor does a list that carries the alert count, and no alert request is held back while anything is unexplained.* |
| R-4 | A full digest lists the 25 soonest expiries and cuts the rest; the app removed those | **Adopted.** With 25 entries, a held warning expiring at or after the last entry is kept |
| R-5 | `>w <identity>` settled on any warning, `>w <area>` on any warning or on a digest that never follows it, bare `>o` never on a batch of one, `>f <point>` never on a substituted point | **Adopted.** By identity; by the warning's own area list; any batch from the bot asked; the point, or from the bot asked `0xFFFF` or a point within 80 km |
| R-6 | "Missed messages" never cleared: `>w <county>` finds no zone-coded warning, `>w` and `>w <county>` stop at six, and every tap spent airtime | **Adopted.** One `>w <identity>` per tap, most important first (priority, the place's office, identity), named on the button ("Ask for Tornado Warning"); one the bot says it lacks is passed over, then `>d`. An unfinished upgrade keeps `>w <county>`, a plain gap `>d` |
| R-7 | "In coverage" was a batch station within 80 km. Stations reach 96 km but WX-AUS relays zones within 120 km, so places 176 km out could get the green check | **Adopted.** Per bot: inside the convex hull of its stations, or within 20 km of one (§6) |
| R-8 | `feed_health` above 60 said "New alerts may not reach you" on every quiet night; it counts only the home office (spec §5) | **Adopted.** 255 keeps that wording and its place; a quiet office says it is normal on a quiet night but the feed could be down, withholds "none" and the check, and sits below every status that asks for something. National centres (NHC, WNS) and, until the bundle lists them, office-0 convective watches are no evidence of the offices a bot carries |
| R-9 | Silence has three causes the app cannot tell apart: range, the per-sender limit, the hourly packet budget | **Adopted.** "…may be out of range or busy." / "…didn't answer at 11:26 PM. It may be busy." |
| R-10 | Spec revision 3: unknown observation fields sent as unknown, sky 15 for no cloud or weather group, visibility rounded down; forecast `first` from the issue date; `METAR <ICAO>` / `TAF <ICAO>` replies | **Adopted.** Unknown fields hidden, no icon for sky 15, "under 1 mi"; a day missing one temperature at the window's edge is still a day (only an odd `first` or singles in their slots read as periods); text matching already took both openings |
| R-11 | A late copy of a warning was refused whenever its identity was held, so the bot's resend of a missed update was dropped | **Adopted.** Each held copy keeps its `seq`; a late one is refused only when the held copy came in a message up to 32 ahead in the last 10 minutes, or the identity was cancelled in the last hour |
| R-12 | After every missing warning got Not available, the `>d` that ends the per-tap asks waited out the five-minute rule | **Adopted.** `>d` is sent like `>w` while the list names a warning this phone lacks |
| R-13 | The bot cuts a warning's area list to 30, 12 or 6 runs, or drops it, so `>w <county>` could never settle | **Adopted.** From the bot asked, a warning with 0, 6, 12 or 30 runs settles a county request |
| R-14 | Forecast days are dated in the phone's time zone, not the point's (spec §7); a variable wind reads as north (the wire has no unknown direction) | **Open.** Only near midnight across zones; the wind needs a wire change |
| I-B18 | On a real phone the status line read "WX-AUS may not carry alerts for Travis County (NWS Austin/San Antonio)" — the bot's own home county. The two Austin-area advisories had just expired, only a Fort Worth warning was left, and the phone was holding an Austin/San Antonio forecast discussion at the same time. It also fires only for a place that has already passed the coverage test (§6), so the screen contradicted itself | **Adopted.** Nothing produces `.officeMayNotBeCovered`. The offices a bot has *shown* are whichever products happen to be active this hour: that is the weather, not the bot's coverage, and a quiet hour is not evidence against a place. The case, its copy and `showsOffice` stay for the coverage the bot is to advertise (§14 Q2), which is evidence; the §7.4 row is suspended until then. **Un-suspended 2026-09-15**: the bot now states its coverage and its offices (spec §10), so the row is back and is decided from that statement alone — every bot that could answer must have stated its offices, uncut, and none may carry the place's (`WeatherCoverage.uncarriedOffice`) |
| O-2 | A searched place vanished on leaving the tool (§3 A4), so the same town had to be found again on every visit | **Adopted.** Saved places, kept on the phone: newest choice first, one row per place, at most twelve, swipe to remove (§5). A4 still holds for the *screen* — the tool opens on the phone's own location, never on a saved place |
| O-3 | Ten ways to change the place: the header's title chevron, a "Search a town" button, "Back to my location", and a *Use my location* / *Search a town* pair inside both the Now and Forecast cards | **Adopted.** One **Places** control in the header, whose first row is My location; the title is no longer a button and the cards carry no place buttons (§4, §10, §12) |
| O-4 | Updating existed only in the states that happened to show an ask button: each card grew and lost its own by threshold, and picking a town sent a forecast request by itself (O-1) | **Adopted.** One **Update** per screen, always in the same position, planning the minimal request set from what is missing and naming it before it sends (§11.1). **O-1 is overturned**: picking a place sends nothing, because Update is right there. No pull-to-refresh: a button can say what it will ask for, a gesture cannot |
| O-6 | The About sheet answered "what is this?" but nothing about *this* radio or *this* channel: it claimed the bot's area from the stations it happened to report this hour, said nothing about what had been asked or heard, and left the phone's growing pile of other people's answers invisible | **Adopted.** It is replaced by the weather radio's own page (§12): how it works, what the bot *states* it covers, this phone's own requests, and what the channel has carried — with the radios, the channel row and Clear kept as they were. Nothing on it says who asked for anything |
| O-7 | Everything the channel carried was kept and nothing said so, and only readings were ever pruned: texts and forecasts grew without bound | **Adopted.** One disclosed row, "Cached from the channel (37) ›", at the foot of that page and nowhere else, grouped with counts (§12). Retention is real, not implied: texts and forecasts get the age and the ceiling readings already had (48 h, 24 each), and what a screen would still show survives both — the newest reply per subject and per own subject, and the newest forecast this phone asked for |
| O-8 | A freshly opened tool could not tell "outside the area" from "nothing said yet" for up to three hours, and withheld the check and the out-of-area requests all that time | **Adopted.** `>cov` (§11.1), one packet, asked once per visit while the bot has been heard and has stated nothing. Answers §14 Q4 |
| N-1 | Rafael, 2026-09-16: what does a notification subscription attach to — a county, a forecast zone, a place? | **Decided by Rafael.** By place: every saved place in Places gets a bell, and so does My location. There is no county or zone picker to get wrong, and the placement rules the card already uses (§7.1) decide coverage |
| N-2 | Should the first saved place be watched automatically, so the feature is not invisible? | **Decided by Rafael: opt-in only.** Nothing is watched until the user turns on a bell, and no subscription is ever created for them. A warning that arrives because the phone quietly signed itself up is worse than one that never arrives |
| N-3 | Which warnings are worth interrupting for | **Decided by Rafael.** The six storm warnings — ranks 0–5, Tornado through Severe Thunderstorm — **with sound**, and only when the warning covers the watched place (`.here`) |
| N-4 | Everything else that is still a warning (rank 6): flood, winter storm, wind | **Decided by Rafael.** An opt-in toggle, **off by default**, delivered **silently** — Notification Center, no sound, no banner |
| N-5 | Watches, advisories and statements (ranks 7–9) | **Decided by Rafael: never.** They stay on the dashboard, where they can be read rather than reacted to |
| N-6 | A tornado warning that misses you by ten kilometres | **Decided by Rafael.** Ranks 0–1 within 50 km that do not cover the place (`.near`) are a second opt-in toggle, **off by default** |
| N-7 | My location, when the app only has a fix while it is in use | **Decided by Rafael.** Matched against the **last position the app knows**, which can be hours old. Its age is on the watched row always, and nothing is ever worded as following the user (§16.2) |
| N-8 | A warning the user was told was *near* them updates to cover them. The owner's escalation list — tornado tag, catastrophic flood damage, an extension past 20 minutes — does not mention it, and it is the moment the nearby toggle exists for | **Decided by the implementation, for Rafael to confirm.** Near becoming here sounds again. Everything else about a repeat stays silent |
| O-5 | Outside the bot's area every card said so and offered nothing to do about it | **Adopted.** Update also asks by the place's own zone and county — the bot serves place-named requests nationwide — but only on a verdict of `.outside`; a cut zone list, outlines still loading, or a bot that has stated nothing are `.unknown` and send nothing (§6, §11.1) |
| P-1 | Rafael, 2026-09-16: swipe to another location, open the forecast discussion, and it shows the discussion for the other location. The tool is a pager of places, but the model held **one** snapshot and **one** context, and every screen reached from a page read the model rather than the page it was opened from: the text reports picked by subject and ignored the request's own office or state, the state override was visit-wide (pick Texas on one page and every page sent `>storm TX`), the stations list, the station and alert details, the alerts list, the radio page, Cached, Update and the pull all answered for whichever page was built last. A swipe flipped the title synchronously while the build was still the old page's, so Update in that window sent the previous place's requests under the new name; a bell could trim the page you were standing on; and a selection left naming a page that was gone spun every page for ever | **Adopted.** One snapshot **per page**, keyed by a `WeatherPageKey` stamped into the snapshot and the context from the build request, and a `WeatherPageScreen` (that build plus the model) handed down into every drill-in, so a screen answers for the page it was opened from and the compiler says so. The model keeps the page on screen and its two neighbours, pre-built at idle priority — the spinner window mostly disappears — with the place facts kept per page so swiping back is free. Text reports match `assembly.request` (office and state), falling back to subject only for an *overheard* reply, labelled as answered for an unknown area; `>hwo` and `>space` are presented as the bot's products and every screen names the bot an item actually came from (`item.botID`). Update, the pull, `isUpdating` and the status caption are per page, through one tracked run so a pull and a tap cannot overlap; a bell trims nothing; every write to the saved list resolves the selection and writes it back; a tapped notification switches to the place it was raised for, through one enum-driven destination (§13) |

### 3.1.1 Adversarial walkthrough of the built screen, 16 September

Rafael's verdict on the build that came out of §3.2: *"it's still disjointed and weird… it's
atrocious… it's just terrible design."* A walkthrough drove the tool in the simulator against his
own restored data (73 screenshots) and a second drive checked the fixes. Each row is a defect that
walkthrough found and what was changed.

| # | Finding | Decision |
|---|---|---|
| U-1 | Four saved places became one, renamed to an airport's town and moved to its coordinates, after the app was killed mid-swipe | **Adopted.** A save-before-load race: `WeatherToolModel.savedPlaces` is empty until `start` reads the store, and a pick in that window persisted a one-place list over everything saved. Every change is now a `WeatherSavedPlaces.Edit` value applied by `WeatherSavedPlacesStore.apply` **to the list the store holds**; the model never writes a list it did not first load, and a write that would drop a place nobody asked to drop is refused outright. Only `.remove` may take a row out, and only the ceiling may shorten a list that just grew |
| U-2 | A Places row read "86° Partly cloudy · 3 h old" for a place whose own page said "No current conditions" | **Adopted.** One rule for both: `WeatherConditions.isGood(kilometres:isTooOld:)` — within `goodReadingKilometres` and not too old to show, a stale reading shown with its age (U-62; until 2026-10-17 `isStale:`, and stale was not shown) — decides the page's temperature *and* the row's. The row's separate 80 km reach is gone; with no good reading it shows "—". This narrowed §3.2 Q9's "dimmed with 3 h when stale": a row is a hint, but a hint that contradicts the page it opens is worse than no hint. Since U-62 the row is dimmed with its age again up to 12 hours, because the page now shows the same reading with the same age |
| U-2a | 2026-09-18, field report: Wimberley, TX asked for conditions, the batch came back carrying San Marcos (KHYI) at 06:56, and the page still showed no temperature. KHYI is the nearest station there is, **25.5 km** off — half a kilometre past the cliff — so no answer could ever be shown. Worse, the page offered to ask about KHYI while Update, holding a fresh KHYI reading, called everything current: the page and the plan each worked the rule out on their own and had drifted | **Owner decision: label it.** From 25 to **`labelledReadingKilometres` = 40 km** a fresh reading (since U-62, any reading up to 12 hours old, a stale one with its age) is shown, attributed: "Nearest report: San Marcos, 26 km away" above the number, and the foot line keeps only "As of 6:56 AM" (`WeatherConditions.nearby`). 25 km and under is still the weather *here*, shown bare. Beyond 40 km the page says no station is near enough and **asks for nothing**, since an answer from there would be refused again. A Places row follows (`isShowable`), naming the station: "79° Cloudy · San Marcos". `WeatherUpdatePlan` now reads its readings step off `WeatherConditions.make` itself, keeping only its own 70-minute refresh age, so the page and the packet cannot disagree again |
| U-3 | Picking KAUS pushed the station **and** saved a place called "Austin, TX", so a second Austin page appeared; TJSJ made a page called "Eleanor Roosevelt" | **Adopted.** An airport code opens the station screen and nothing else (`WeatherPlacePickerAction.station`). No page, no saved place, no move of the pager. The `WeatherPlace` that used to be built from a station is deleted |
| U-4 | Edit mode offered only drag handles, a swipe on a row opened the place, and picking a place moved it to the front over a manual order | **Adopted.** Swipe-to-delete is a `swipeActions` destructive button on the row itself; drag-to-reorder is `onMove` with no Edit mode; the Edit capsule is gone. `WeatherSavedPlaces.remember` puts a **new** place at the front and leaves a place already on the list exactly where it is — picking is "show me this", not "reorder these". A drag is written back by id, not by index, so it can be applied to a list that has grown since |
| U-5 | Every station screen printed the blocking reason twice, one line apart | **Adopted.** `WeatherUpdateControl.caption` already returns the reason when there is one, so the separate `requestBlocked` view was the same sentence twice. The reason is the caption |
| U-6 | "Pull down to ask WX-AUS for KAQO" while every request was blocked, and a pull that did nothing at all | **Adopted.** With a `requestBlock` the empty state names the station without offering the pull (`Conditions.askBlocked`), and a pull says why it sent nothing — the reason in the bottom bar for four seconds, with a warning haptic (`WeatherToolModel.noteBlockedPull`) |
| U-7 | The radio row sat under the pager's dots and the tab bar and could not be read; the dots were inside the scroll; content ran under the tab bar; and Places and Update shared the title bar with the app's radio status pill | **Adopted, one change.** **Update · the dots · Places** move into a bottom bar of the tool's own (`WeatherBottomBar`), attached as a bottom safe-area inset outside the scroll — Apple Weather's layout (since §3.1.2 V-2, the system's own bottom toolbar, with the tab bar hidden). The list is then inset by exactly that bar plus the tab bar and its last row can be scrolled to; the dots are drawn (`WeatherPageDots`) rather than `TabView`'s, so they are never over a row; and the navigation bar carries nothing of the tool's, so the place's name has the strip to itself |
| U-8 | Places measured from the page behind it ("Llano, TX — 3,559 km" for an Austin user who opened it from the San Juan page); the station screen printed its name and distance three times over | **Adopted.** Places and its search measure **from the user**, falling back to the page only with no fix at all and saying so ("Distances from San Juan"). A station screen measures from the page it was opened from and names it, once: the headline is the station, one line is "under 1 km N from Austin", and `WeatherCopy.stationReport` carries only the message the reading arrived in |
| U-9 | Round Rock and Austin showed the same seven forecast rows with nothing to say they were one Camp Mabry forecast | **Adopted.** `WeatherForecastCard.Summary.kilometres` carries the point's distance from the place, and the header names both: "Forecast · Austin Camp Mabry · 20 km · issued 4:00 AM" — the shape the empty state has always used. The separate "from Austin Camp Mabry, 4 km" row is gone, being the same sentence twice |
| U-10 | The Places sheet's "Cancel" implied a commit step that does not exist, the filled blue "Edit" capsule was the loudest element in the tool, and the sheet repeated the "This phone can't tell who asked" footer | **Adopted.** One **Done**. No Edit. The footer is said once, on the radio page under *How it works* |
| U-11 | The radio row opened a **sheet** while every other row on the same page pushed | **Adopted.** Everything reachable from a place page pushes; Places is the only sheet, because it is the one screen about the tool rather than about a place. `WeatherRadioView` lost its own `NavigationStack` and its Done button |
| U-12 | One tap produced three names for one place: "Austin" in the title, "Austin, TX" in Places, the station's own town in the source line | **Adopted.** `WeatherFormatting.placeName` is the one label function, used everywhere a place is named, and it keeps the state — which is what tells two Austins apart. `shortPlaceName` is gone |
| U-13 | The Llano page was three separate refusals stacked down the screen | **Adopted.** The 25 km rule is unchanged — it is not the complaint. When the page would say no to both the weather and the forecast, `WeatherEmptyPlace` makes it one calm card: what is nearest, and the one thing to do about it (ask, the reason it cannot, or that there is nothing in reach to ask for) |
| U-14 | An answer that came off the channel read exactly like one this phone asked for | **Adopted** for what the phone can actually tell. A forecast carries `requestedHere`, so a forecast this phone never requested says "heard on #meshwx" in its header, and so does an overheard text. Readings carry no such flag on the wire and claim nothing |
| U-15 | An overheard text sat under a blurb naming **this page's** office, and the five products attributed in two different currencies — the discussion named an office, the outlook named the radio | **Adopted.** One rule: a blurb says what the product is and nothing about where a copy came from; the header directly above the text attributes it, read off the reply actually on screen — the area when the request names one, then "heard on #meshwx · area unknown" for one nobody here asked for, then the radio and the receipt time. The "Somebody else on the mesh asked for this" footer went with it, being both a second copy and a claim that somebody asked |
| U-16 | The radio page said the same thing three times: "Heard on #meshwx", "19 weather stations", "Cached from the channel (29)" | **Adopted.** What was heard and what is cached are one pile: *Heard on #meshwx* is now the newest-first view **inside** Cached, chosen with a segmented control. The page reads How it works · What it covers · Your requests · Nearby stations · Alerts in the area · Alert notifications · Cached from the channel · the channel · the radios · Clear |
| U-17 | The alerts map carried a disclosure chevron over its corner, and the "you" marker was the pink dropped pin on a map whose whole subject is red and orange warnings | **Adopted.** The map header is a button with a pushed destination, not a `NavigationLink`, so there is no chevron on something that is not a row; the place is the neutral location-fix dot |
| U-18 | A pushed station or alert was built from `model.screen` — "the page the pager is on" — and a tapped notification selects its page and names its alert in the same turn, so the destination could be built against the page being left | **Adopted.** `WeatherStationTarget` and `WeatherAlertTarget` carry the page id, and the pager's one `navigationDestination` resolves `model.screen(for: push.pageID)`. Every drill-in now answers for the page it was opened from, which is what §3.1 P-1 set out to make true |
| U-19 | On a first open with no location permission, Places auto-presents over a page that says "Choose a place in Places to see weather for it" — the same instruction twice, one of them modal, with a Forecast header over a third copy | **Adopted.** The auto-present stays (§3.2). Under it the page offers the one thing the sheet does not: "See the weather where you are." and the tap that asks for location. The Forecast section is not built at all when there is no place |
| U-20 | Over the DEBUG bridge the tool blocked itself on the **radio's** firmware: with the simulator's mock radio (firmware 8) Update stayed disabled saying "Your radio's firmware can't ask for weather" while the bridge beside it was announcing the bot and answering | **Adopted.** The firmware claim is about the transport the request goes out on, and over a bridge that is not the radio. `WeatherScreenSnapshot.make` sets `firmwareSupportsWeather` with the rest of the link's override, beside `isRadioConnected` and the announced bot. Over a radio the link is nil and old firmware is the block it always was |
| U-21 | Update was a 17 × 20 pt tap target beside a 44 × 44 Places, and the three Places bells were 26 × 31 | **Adopted.** The minimum belongs on the **button's own label**, which is what Places had right and the others had on a container or approximated with padding. `WeatherUpdateControl`'s icon label and the bell image both carry `frame(minWidth: 44, minHeight: 44)` and `contentShape(.rect)`; the frame on the bottom bar's container is gone |
| U-22 | A search for "San Juan" offered "San Juan, PR" twice, indistinguishably, as its first row and its last | **Adopted.** `places.json` holds the municipio and its zona urbana 7 km apart, and spec §16.2 strips "ZONA URBANA" from the second, so both rows read alike. `WeatherPlaceSearch.collapsingDuplicates` keeps the first of any rows that read the same word for word within 15 km, and leaves two towns of one name that are genuinely apart as the two places they are |
| U-23 | With no fix, search rows carried no distance at all and stood in an order — the table's population ranking — that nothing on screen explained | **Adopted.** The anchor falls back past the snapshot to the selected page's saved place, which a page has long before it has a build. With nothing at all to measure from a row says "Distance unknown" rather than dropping the only thing telling two rows apart, and `WeatherPlaceSearch.ordered` puts the list A to Z, which is an order the reader can see |
| U-24 | The blocking sentence three times on one page — the caption, the orange banner and a line inside the empty-place card — and a fourth copy per button on every station screen | **Adopted.** A blocking reason is said **once per screen**. On a place page the banner carries it whenever there is one and the caption stands down (`WeatherPlacePageView.bannerSaysTheBlock`); with no banner — a radio merely offline, a bot with no advert — the caption is the only voice and keeps it. `WeatherCopy.emptyPlaceAction` returns nil while blocked, so the card says what is nearest and stops. `WeatherAskButton.showsBlockReason` is false on the station screen, whose Update control already says it: METAR and TAF stay as the disabled buttons they are, with the reason in their accessibility value |
| U-25 | One weather site read three ways in one drive: "Austin-Camp Mabry" on the honesty line and in Cached, "Austin Camp Mabry" in the forecast header, "Austin Camp Mabry, TX" in Places | **Adopted as far as the bundle allows.** Every name on screen goes through `WeatherNames.displayName`, and a forecast point is shown by `WeatherNames.pointLabel` — the state stays on, as it does for a place (U-12) — so the header, the Places row and the empty card's nearest line are one call and cannot disagree. The station keeps its own spelling: `stations.json` writes "AUSTIN-CAMP MABRY" and `pfm_points.json` "Austin Camp Mabry-Travis TX", and a rule that dropped that hyphen would also give "Austin Bergstrom" and "Draughon Miller". Three spellings down to the two the bundle itself holds; making them one needs an alias in the bundle, not in the app |
| U-26 | "Luis Munoz Marin International Airport-San Juan": a forecast point whose tail is a town, not a county and state, was not normalised at all | **Adopted.** `WeatherNames.withoutQualifier` drops a trailing "-…" once, whatever the tail is, when it is a county and state **or** the head is a name on its own — more than one word. The state is kept when there is one. The old `WeatherFormatting.pointLabel` fallback that read "San Juan · Luis Munoz Marin International Airport" is gone with it: the card above already names the place |
| U-27 | "Nearest station TJIG, 1 km · Nearest forecast point Luis Munoz Marin International Airport-San Juan, 12 km" — one clause for a pilot, the next for a reader | **Adopted.** `WeatherCopy.emptyPlaceNearest` names both, the station from the table. The airport code is on the station's own screen, which this card's Update opens onto |
| U-28 | Searching in Places took **Done** away and left a ⊗ in its place, beside the field's own clear button | **Adopted.** `searchPresentationToolbarBehavior(.avoidHidingContent)`: the one button that closes the sheet stays put while the field is up |
| U-29 | A pushed screen had no bottom inset for the app's floating tab bar: the station screen's "as of 12:55 PM" and its "Airport reports (coded)" header sat under it | **Adopted.** The place pages get their inset from the tool's own bottom bar; every pushed destination — station, station list, alert, alerts list, reports, state picker, radio page, Cached, notifications — took `weatherTabBarInset()`, the tab bar's own height above the home indicator. **Superseded by §3.1.2 V-2**: the tab bar is hidden for the tool, and the inset is gone |
| U-30 | 2026-09-20: "we have no way of deleting or removing locations from the app?" A saved place removed by a swipe and nothing else, after the Edit capsule was dropped in U-10 | **Adopted.** `EditButton` in the sheet's leading slot, plain text rather than the filled capsule, with `onDelete` on the rows so Edit shows the red minus and the drag handles. The swipe still removes with no mode at all; this is the way that can be found by looking |
| U-31 | 2026-09-20: "'from the GOES satellite' — the 'the' is weird" and "'the rest didn't fit on the radio' — what the fuck does that mean?" | **Adopted.** The source line is a path, not a sentence: "Via GOES satellite", "Via internet", "Via GOES and internet". The cut note says what was done to the text rather than narrating the radio: "Shortened for radio" |
| U-32 | 2026-09-20, first look at the national map: "it's way too deep... I see the map but I can't zoom or click on anything to request more details? also there is no list?" It sat three taps down (place page → radio row → alerts list → map), its card was a still whose only content had hit testing off — so the row that opens the full map had no hit area at all — and the screen showed colours with nothing that named them | **Adopted.** The map is a row in the **title menu**, beside the page picker and "Add or edit places", so it is one tap from anywhere in the tool; the radio page's alerts list keeps its row. The card gets a `contentShape` and an explicit "Open the full map ›" line, and the full map zooms, pans and answers a tap on an area. A **"What's in this map"** section lists one row per alert kind with how many areas are under it, opening that kind's areas by name ("Travis County, TX"), each a tap that asks the radio about that area — the same request the map's tap sends |
| U-33 | 2026-09-20: "the app just flashes when I click on a shaded area on the map". The full map carried the tap hint as a **top** safe-area inset and the pending bar as a **bottom** one. A tap swaps them — the hint goes as the bar arrives — so the map view was resized at both edges in the same frame, and a full-bleed MapLibre view relays out its style when it is resized | **Adopted.** Both bars are overlays now, so the map's frame never changes and nothing it has drawn is thrown away. Neither takes touches, so pan, zoom and the tap still reach the map underneath, and the swap is animated rather than instant |
| U-34 | 2026-09-20: a tap on a shaded area put `>w <ugc>` on the air and showed nothing at all. The answer landed in state, the map never mentioned it, and the owner tapped area after area for nothing | **Adopted.** A tap **opens the area's own screen** instead of sending. That screen already knows what the map said about the area — no airtime — and asks only when asked to. A tap on empty land still asks for nothing rather than guessing at a county |

The six rows below are the owner's own asks of 20 September, written after an afternoon on the
phone with the national map. They are one design across the bot, the iOS app and the web client;
the wire half is the bot's spec (`docs/MeshWX_v5_Spec.md` §12.3, §14.5 and §14.2), and these rows
are the screen half.

| # | Finding | Decision |
|---|---|---|
| U-35 | 2026-09-20, looking at a map that read "4 of 7 parts arrived": *should allow me to re-request the missing data.* The only offer beside it was the whole map again — eight packets on a shared channel to fill three holes | **Adopted.** `>part <group> <idx>…` (spec §14.5): the bot resends the bytes it transmitted, so what comes back fills the assembly already on screen. **Offered, never automatic** (`WeatherPartsOffer`): the assembly is incomplete, its newest packet is at least 15 s old (the bot's own echo resend has had its chance) and its first is under 10 minutes old (past that the bot no longer holds the bytes). The button sits under the part it belongs to, on the alert map and above the ordinary ask on a text report, and says its exact cost — "Ask for the 3 missing parts", "3 packets" — because that is what it will send, packet for packet |
| U-36 | 2026-09-20, on the screen a tap on a shaded area opens: *this "on the map" vs "what the phone holds" is weird.* Two cards saying one thing twice — the map's event on top, the alerts this phone holds underneath — and a reader had to work out for themselves that they were the same alert | **Adopted.** **One card** (§17.3), titled with the area's name and carrying its UGC code as the quiet value: the held alerts as ordinary alert rows, then the ask. The map's own event gets a row **only when no held alert of that kind is already above it** — "On the map as of 1:20 PM. Details not received." — which is the one case the two cards were ever telling apart (`WeatherAreaMapCopy.unheldMapWord`). "On the map" and "What this phone holds" are gone as headers |
| U-37 | 2026-09-20: *Can we go from national alert map to just alert map, and have a way for the user to select which areas they want to request the warnings for. One, a few, or all. That way we don't default to sending everything.* Every tap on the map asked for the country, eight packets at a time | **Adopted.** The screen is **"Alert map"** (§17), and under it **Areas to ask for** opens a pushed picker: `.searchable`, "The whole country" first, then the page's own state, then every state, each a row with a checkmark and a count of what is chosen. It is **saved as it changes** (`WeatherAreaSelectionStore`, device-local) and has no Done — there is nothing to commit. The default before anybody chooses is the state of the page's place, because somebody opening the map from their own town wants their own state and one state is usually one packet. More than 15 states cannot be named in a forty-byte request, so the tap asks for the country and the screen says so **before** it, not after. The ask button names the selection ("Ask for Oklahoma and Texas", "Ask for the whole country") and the cost above it is read from the map actually held (`WeatherAreaSweepCost`). A phone can now hold several sweeps at once, so the status card is **one line per part** — what each is the newest word on, its own "as of" and age, its own level, its own cut and its own holes — and with nothing national held it says which states the map covers and that the rest of the country was not asked for: an unshaded state outside the scope is **unknown**, never clear |
| U-38 | 2026-09-20: *Forecast works in chat (`forecast santa fe nm`) but not in the app. I thought we were using the same engine.* `pfm_points.json` version 1 was built from one day's products and has no point at all for nine offices, so the app showed "No forecast point near Albuquerque" and offered nothing while the bot held a forecast fifteen kilometres away | **Adopted.** `>f <lat>,<lon>` (spec §14.2) and a bundle that fills the missing points in. **"No forecast point near X" no longer exists**, and neither does `.noPointNearby`: a place with a coordinate can always be asked about, so the empty card says only that there is no forecast for the place yet and the page's **Update** sends the ask. A forecast the bot picked the point for has no point this bundle can name, so the card says "Forecast point chosen by WX-AUS" rather than leaving the rows unattributed (§9, §3.1 U-9) |
| U-39 | 2026-09-20: *Your requests is way too long of a list.* Forty rows of a ledger in the middle of a page whose other nine sections are one row each, so everything under it was below the fold | **Adopted.** The radio page shows the **newest three** and an "All requests (27)" row that pushes the whole list. The log itself is untouched — still 40 rows and a week, still only what actually went on the air (§12). What was wrong was the page, not the record |
| U-40 | 2026-09-20: *a way to see all the GRP_DATA traffic on a channel like we do a chat.* Nothing in the app showed the wire: "nothing arrived" and "eight packets arrived and every one of them was a copy" looked identical on every screen | **Adopted.** **Channel traffic**, from the `#meshwx` card on the radio page (§12): a chat-style timeline of `WeatherTrafficEntry`, oldest at the top, received bubbles leading under the radio's name and this phone's requests trailing, opened at the newest and following new arrivals unless the reader has scrolled up. Each bubble is the summary's title and then what is known — "159 B · seq 212 · SNR 12 dB · 2 hops · 1:35 PM" — with "from the radio's queue" for a backlog drain and "duplicate" for a copy, which are the two facts no other screen records. A tap pushes the decoded fields and the hex, monospaced and selectable; a datagram the codec cannot read says so and claims nothing else. A confirmed **Clear** empties the log, and the weather the phone has stored is not touched. Nothing on the screen spends airtime |

The seven rows below are radar, from the owner's ask of the evening of 20 September. The wire is
the bot's spec §13, which the bot, this app and the web client are all built to; these rows are
the screen half, and §18 is the screens.

| # | Finding | Decision |
|---|---|---|
| U-41 | 2026-09-20, the owner, after the map work: *can you take a look at what comes down over the GOES satellite that we could use to provide some type of radar coverage on the app?* The dish had been receiving the Weather Service's radar mosaics all along — one national and fourteen regional GIFs, a new one of each every 15 minutes — and the bot opened none of them, because it only opens `.TXT`. Radar had been in the v4 protocol and was cut on 14 September for pulling a 4 MB composite off the internet, about 11 GB a day | **Adopted, and request-only** (the owner, on the findings: *yes, write up revision 11 and build it, request-only to start*). A **Radar section on the place page** after the forecast, and a **radar screen** under it (§18). Nothing asks on its own: no request on appear, none on a pull, none on a timer, and **Update never plans one** (spec §13: request only). The only thing that sends is a tap on a button, the way the alert map has worked since U-37 — the difference being that this button costs one packet and that one costs eight. A scheduled radar broadcast is deliberately not in this cut |
| U-42 | An answer that could be several packets would need `>part`, a progress line, a partial-picture state and a repair button — the whole of §17's machinery for a product a reader glances at | **Adopted: one packet, always.** A tile is a 32 × 32 quadtree of two-bit levels, 131 bytes for Dallas under a squall line and 13 for a clear square. When the fine picture does not fit, the radio sends the **same square at half the detail** (16 × 16, each coarse cell the highest of the four it replaces) rather than a second packet: there is no `>part` for radar and never will be. So the cost line on every radar ask is the constant "1 packet", at every width, held or not — and the screen says the coarse picture is coarse in one quiet line rather than hiding it. *Since 24 December 2026 the bot simplifies such a picture instead, merging squares of cells until it fits, and sends it as an ordinary 32 × 32 tile (spec §13.2).* |
| U-43 | "Rain" was the obvious word for every sentence on the card | **Rejected.** Radar sees **snow**, and sleet, and a January picture captioned "Nearest rain 45 km NW" would be wrong in the one season it matters most. Every sentence says **precipitation**: "Heavy precipitation at Austin.", "Dry at Austin. Nearest precipitation 45 km NW." It is a longer word and it is the true one. The forecast's own rows keep "rain", where the wire does say rain |
| U-44 | The width control wanted a number: 2°, 4°, 8°, or the kilometres a reader would actually recognise | **Adopted: names, not kilometres.** The control reads **Local · Regional · Wide** (zoom 0, 1, 2). A tile is two degrees, which is 222 km tall everywhere and a different width at every latitude — 214 km across at Austin, 125 km at Anchorage — so a number on the segment would be right on one parallel and wrong on all the others. Zoom 3 exists on the wire and is **not offered**: a 16° square drawn 50 km to a cell is a picture of eight states and answers nothing anybody opens a radar screen to ask *Reversed for radar on 24 December 2026, U-64.* |
| U-45 | A radar picture with a time on it is read as *now* far more often than it is read as old, and this one comes over a mesh that can hold a packet in a queue for an hour | **Adopted: two ages, and they say different things.** From **30 minutes** the time line takes the caution tone and adds "Precipitation has moved since." — two mosaics have been made since, so either the radio missed them or the phone did, and the picture is still drawn because where a storm was half an hour ago beats nothing. Past **120 minutes** the tile is not drawn at all (`WeatherRadarPick`): two hours of weather is not this weather. Both are measured from the time **printed on the picture** and never from when the packet arrived — a tile drained out of the radio's queue an hour late is an hour older than it looks *Since 24 December 2026 the sentence is a line of its own, under the picture's time and not part of it.* *Amended on 25 December 2026, U-74: that sentence is gone, and the time in caution says it* |
| U-46 | A partial tile's cells outside the mosaic are level 0 on the wire, which is the same byte as "no echo here" | **Adopted: unknown is drawn, in its own grey.** `WeatherRadarCells.unknownRectangles` is returned separately from the wet runs and never merged into them, the map lays it down in a neutral grey under the line "Part of this area is outside the radar picture.", and the summary says "This picture does not reach Austin." rather than "Dry at Austin." when the place itself falls out there. Left as dry those cells would claim clear weather over ground the mosaic never looked at, which is the one thing a radar screen must not do — the same rule as U-37's unshaded state being unknown and not clear |
| U-47 | The radar screen and the alert map are the same map with two subjects on it, and §17 fills its warning polygons at 30% | **Adopted: over radar, alerts are outlines only.** A filled polygon covers precisely the cells that made the warning issue, so on this screen the alert shapes carry the stroke and no fill, laid down **above** the radar cells through `WeatherMapDrawing.overlays(_:fills:)` — the same gathering the alert map uses, so the two cannot end up drawing different countries. The three radar colours (light green, moderate amber, heavy red, filled at 55%) are their own constants and are **never** an alert tint: a heavy cell in the Tornado Warning red would make every squall line read as a warning polygon. The place page's card draws the picture alone; the page's banner above it is where the alert covering the place is already said *Amended on 25 December 2026, U-74: on the radar page the outlines are gray* *Amended on 25 December 2026, U-75: the radar colors are fainter from half an hour, and the outlines lie over a gray veil* |

U-48 is neither radar nor a visual matter: it is the owner's report of 2026-09-21, recorded here
because it overturns a rule §10 and §11 both stated, and because the fix is one rule read in three
places rather than anything a reader of this section can see. U-49 follows it: the owner's report
of 2026-09-29, a wording fault that took a wire field to fix (the start, spec §3.4).

| # | Finding | Decision |
|---|---|---|
| U-48 | 2026-09-21: the owner's client sat for a night holding weather from a radio it could hear and refusing to ask it anything — "Can't ask until it announces itself" under every button — because no advert of that radio had ever reached the phone. The radio was **itself** named WX-AUS, and a node can never hear itself announce. The rule dated from v4, when a request was a DM and needed the bot's whole public key | **Adopted: heard is enough to ask.** Since spec revision 6 a request is a Request datagram flooded on `#meshwx` that names the bot by the first two bytes of its public key — which every one of the bot's own packets carries in its header (spec §2.2, §11) — so `WeatherScreenSnapshot.Source.requestBot` hands the send a stand-in built from those two bytes (`WeatherBot.heardOnly`) and the block is gone. `source.bot` stays nil, so the bot is still **named** "Weather radio 041D" and the About and radio rows still say it hasn't announced itself: the advert is what a name needs, not what an ask needs. The **DM fallback** is the one path that still needs the whole key, so `WeatherService.send` refuses rather than addressing a DM to half a key, and `botNotAnnounced` survives for the one case that can still reach that fallback — a radio whose firmware claim is unknown |
| U-49 | 2026-09-29, the owner, on a Flood Watch issued Tuesday 09:24 for "Wednesday evening through Friday evening": *in the watch here it starts tomorrow through friday but the wording is weird. we see "until oct 2" but then it says in 81 hours.. it's just weird.* The detail said **until Oct 2 at 19:00 · in 81 h 28 min**. Two faults. **The phone could not know the watch had not started**: the bot had the start (its text replies said "Flood Watch Wed 7PM–Fri 7PM") and v4 carried it, but v5 dropped it, so a watch two days from starting showed as in force. **The countdown knew only hours**, and put "in 81 h 28 min" beside a date that already said when it ends — the same clash as "until 23:41 · in 40 min" reading as two moments | **Adopted, as the start on the wire** (spec §3.4). The bot now sends the start after the issue time when a product takes effect later than it was issued (spec §3, found by length; `MeshWXWarning.beginsBeforeMinutes`), the phone resolves it once like the issue time (`WeatherStoredWarning.beginsAt`), and **everywhere an alert says when it applies** — the banner, the alerts list and the alert map's rows, the detail card, notification bodies — reads `WeatherFormatting.alertWindow`: **not started** "from Wed 19:00 until Fri 19:00", and nothing counts down to an end that has not begun; **in effect, ending within 12 hours** "until 23:41 · 40 min left"; **in effect, ending later** "until Fri 19:00". Notifications never count down ("40 min left" in a notification centre is stale when read). A moment is named by `alertClock`: the time alone today or within 12 hours, the weekday within the six days after today, the date beyond, always on the phone's own 12- or 24-hour clock. No start on the wire means in effect from issuance, which is what a product with no start means. Nothing else moves: order, colours, the map's fills and the banner's choice are as before, because an alert that has not started is still an alert about the place — the words were what said the wrong thing. The detail for that watch now reads "from Wed 19:00 until Fri 19:00 / issued 09:24" on Tuesday morning, "until Fri 19:00" from Wednesday 19:00, and "until 19:00 · 12 h left" from Friday 07:00 |
| U-50 | 2026-10-01, the owner, on Austin with a Flood Watch and a Flood Advisory both covering it: *why do I see "+1 more" but then when I click in to the watch I only see the flood watch?* The strip named the watch (a watch outranks an advisory, §7.2) and counted the advisory, but the whole strip was one link to the watch, so the count opened nothing and the advisory was three taps away on the radio page. Two code comments said "+2 more" opened the list; nothing built it | **Adopted, amending Q7.** With **others covering the place**, a tap on the strip opens the **alerts list** (§12), whose first section, "Here", is exactly the alerts the strip counted, each opening its own detail. With **only one**, a tap still opens that alert. One tap target, no button inside the row: the strip stays one line and one shape whatever the weather, and the list it opens is a screen that already exists. iOS `WeatherWarningBannerSection`, web the same function |
| U-51 | 2026-10-01, the owner: *having to scroll all the way down to request new data and then all the way back up to see it.* Every pushed screen asked from the foot of its own list while its answer landed at the top: the radar's Ask and its width control under the legend, so a width was chosen for a map that had scrolled away; the alert map's Ask fifth of six sections, under every part, kind and swatch; the alerts list's status line and missing-warning ask under every alert, on the night that list is longest. The pending bar never spoke for a screen's own request, so a tap at the foot of the screen showed nothing at all where the reader was | **Adopted.** One grammar for the tool: **the screen's ask is the bottom bar's trailing button**, where Update is on a place page (`weatherAskBar`, `WeatherAskBar.swift`); the bar is free on every pushed screen since V-2. What it is doing is said beside the answer (`WeatherAskStatusRow`), and when the answer's row is off screen a capsule over the bar says it too, with **Show ↑** to scroll back (an overlay, not an inset, for U-33). Controls sit by what they change: the radar's width under its map, the alert map's areas and level under its map, the alerts list's status line before the list. A station's Update moves to the bar; its caption stays where the button was. The radar map is capped at two thirds of the screen's height, so in landscape and on iPad it is no longer a scroll trap that takes every drag *Reversed for radar on 24 December 2026, U-64.* |
| U-52 | Same review: the alerts list, the stations and the notifications were reachable only from the radio page, behind the grey radio row at the foot of every page; the notification switches were three screens from the bells in Places | **Adopted.** The title menu gains **Alerts · Alert map · Weather stations · Alert notifications** after "Add or edit places…" (U-32 put the alert map there first). Places gains an **Alert notifications ›** row under the saved places. The radio page keeps its rows |
| U-53 | Same review: the radio page opened on How it works, What it covers and Your requests, so its alerts, stations and notifications rows were below the fold — the U-39 complaint, one section further down | **Adopted, amending U-16.** Alerts · Weather stations · Alert notifications · What it covers · Weather radios · #meshwx · Your requests · Cached · How it works · Clear. With one radio, its row is a row rather than a disabled button that greyed out the radio's own status |
| U-54 | Same review: two sentences said the opposite of what the tool does. *How it works* said a request goes to the bot "as a private message" — untrue since V-7 made it a flooded datagram; the alert map's hint said a tap would "ask WX-AUS what it is" — untrue since U-34, and it kept people who watch their airtime from tapping at all | **Adopted.** "Your request goes out on #meshwx, addressed to the weather radio." / "Tap a shaded area to see what WX-AUS has said about it." The hint is gone from under the map's ask and from the area list's footer, where there is no shaded area to tap. Every language |
| U-55 | Same review: the alerts list's map preview looked tappable and did nothing (the U-32 `contentShape` fix had not reached it), and the full map it opens ignored a tap on an alert, while the alert map one row below answered a tap; the alert map's full map had no legend and no ask | **Adopted.** The preview opens the full map, and a tap inside an alert there opens that alert — the most important one under the point, by §7.2 order, using the placement test the page itself uses. The alert map's full map gets a **Legend** popover and the same bar ask |
| U-56 | Same review, smaller things: the place page's radar card carried three grey lines round one button; the bell on the notifications screen and the station line under the temperature were under 44 pt; the reports' state picker (50 rows) and the alert map's area list (hundreds of counties under a Heat Advisory) had no search; VoiceOver could not turn the pager from the dots; the notifications screen named places raw (U-12) | **Adopted.** The radar card drops "Pictures are made about every 15 minutes" (the radar screen keeps it); both targets grow to 44 pt without moving the layout; both lists are `searchable`; the dots take the adjustable action; the notifications screen uses `WeatherFormatting.placeName`. **Left for the owner:** the alert map's level resetting on every visit, discussion text in monospaced type |
| U-57 | The rest of the same review, the owner's go-ahead on 1 October. **Said twice:** the area screen's public note above a footer saying the same; Cached's "can't tell who asked" as its first line and again as the newest-first footer; the radar card's public note on the page whose *How it works* says it once; "Watching · radio connected" under every watched place. **Crushed at the accessibility sizes:** the alert strip's "+2 more", forecast temperatures, Places readings, station temperatures and every card label's trailing time, squeezed into columns a few letters wide ("FORE-/CAST"). **Stretched:** an inset-grouped list across an iPad, "Today" a thousand points from "102° / 77°", and the radar card a full-width square in landscape. **Elsewhere:** the alert detail's map resized by the pending bar's inset (the U-33 flash); traffic bubbles fixed at 320 pt whatever the text size; report rows that gave no sign a text was held; the notifications screen's "turn on the bell in Places" with no way there | **Adopted.** One of each sentence (`WeatherAskButton(showsPublicNote:)`; the quiet-radio caption stays, nothing else says it); the delivery state once, under the screen's label. `WeatherValueRow` puts a row's trailing value under its text at the accessibility sizes, for the strip, forecast rows, Places rows, station rows and `WeatherCardLabel`. `weatherReadableWidth()` keeps every list of the tool to 672 pt and makes the rest margin; the radar card is capped at 260 pt in compact height. The alert detail's bar is an overlay (`weatherPendingOverlay`); bubbles scale with `@ScaledMetric`; a report row carries its text's receipt time, chosen exactly as its screen chooses the text; the empty notifications screen, opened from the title menu, offers "Add or edit places…", which closes it and opens Places |

The rows below are radar again: the owner's ask of 3 October, the loop. The wire is the bot's
spec §13.5; these rows are the screen half, and §18 is the screens.

| # | Finding | Decision |
|---|---|---|
| U-58 | 2026-10-03, the owner: *I would like to improve the radar system in a way that the user can request older radar images and the client presents them in a loop.* On the findings: one hour at 15-minute steps, and the loop on its own button. A picture with one time on it says where the line *is* and nothing about where it is going, which is the question a radar screen is opened to answer | **Adopted.** Every width of the radar screen can play **the last hour of its own square** (§18.2): up to five frames, oldest first, 0.8 s each and 2 s on the newest, round and round until paused. **Nothing plays by itself**, and leaving the screen or changing width stops it — a picture moving on its own is a picture nobody can read the time off. Each frame's drawing is made once, when Play is first pressed, and a step only swaps drawings: the camera never moves under a playing loop. While it plays, or rests on an older frame, the time line is that frame's — "6:08 PM · 2 of 5", in the caution tone whenever the frame is half an hour old — and the summary sentences stay the **newest** picture's, because "dry at Austin" said of a frame forty minutes old would be the one wrong sentence on the screen. **Ask for the last hour** sits under the loop, not in the bar: the bar keeps the single picture's one-packet ask, and a five-packet ask beside it is said as its own cost, "Up to 5 packets", with "Pictures this device already has are not sent again." under it. It lists the frames held, newest first and as many as fit the 40-byte request, so the radio leaves them out; a gap of more than 20 minutes between frames reads "Some pictures from this hour are missing." rather than letting a jump in the storm read as its speed. Update still never asks for radar, loop or picture. *Amended on 24 December 2026, U-69: the loop is on the Map's radar page, its cost follows what is held, the note under the ask is gone, and a hollow mark shows what is missing in place of the 20-minute rule* |
| U-59 | Same ask: *we should be able to zoom in further into a specific area and be able to request a more detailed picture of an area.* On the findings: one detail level, Local sent instead where there is no regional picture, and picked by zooming the map and asking for detail at a spot | **Built, then removed the same day (U-61).** It was a one-degree tile at twice Local's detail on a message type of its own, shown under a fourth width, Detail, for a spot picked by a tap on the radar map *Amended on 25 December 2026, U-76: a 1 degree patch is back, in another form* |
| U-60 | A tile has a history now. Revision 11 kept one picture per square and threw the older one away, which is exactly what a loop is made of | **Adopted.** State holds **frames**, one per square and minute, forty at most per radio (eighty since U-70; three hours behind the radio's newest picture, as before). A coarse frame still never replaces a fine one of the same minute. **Cached** keeps one row per square, its newest time, and "5 pictures" when it holds more than one; **Channel traffic** and the radio page's history list every frame as the packet it was, with its own time; a loop logs as "Radar, last hour · 30.267,-97.743". One pairing rule follows: an **older** frame off somebody's loop is not "the newest picture the radio has", so it never counts as an answer for the five-minute rule, and a single-picture ask after it still goes out |
| U-61 | 2026-10-03, the owner, after trying both on the phone: *the loop worked but im not sure I like the detail implementation. let's get rid of that.* | **Removed, before any release**, from the bot and both clients: the Detail width, tap-to-pick and the outlined square, the Local fallback and its line, the `z-1` ask and message type 12, which is free again. The loop stays exactly as U-58 has it, on Local, Regional and Wide. A state saved by the build that had it may hold a zoom −1 tile; such a tile is dropped when the state is read, and every other picture is kept. What was measured for it is in the git history of the app repository (`docs/MESHWX_REV13.md`, deleted 2026-10-19) *Amended on 25 December 2026, U-76: a 1 degree patch is back, without a width, a tap to pick or an outline, on message type 14; type 12 stays free* |

U-62 is conditions again: the rule U-2 and U-2a set, changed by the owner during NOAA's EMWIN
backlog of 16 October.

| # | Finding | Decision |
|---|---|---|
| U-62 | 2026-10-16: NOAA's EMWIN uplink replayed a backlog for hours, and every product reached the bot five to ten hours late, on the dish and over the internet alike. The Austin page said **"No current conditions for Austin, TX. Pull down to ask WX-AUS for KATT."** while the phone held Camp Mabry's reading from a few hours before, and the pull could not help: the bot answered `>o` only with a report under two hours old. The two-hour rule of U-2 hid the only weather anybody had, and the page told the reader less than the phone knew | **Owner decision: show it, with its age.** A reading **2 to 12 hours old** is the weather as last seen. It is shown where a fresh one would be — as the town's within 25 km, under its station to 40 km — and the foot line ends with its age, in the orange the stations list uses for stale: "Camp Mabry · 6 km · as of 2:24 PM · 5 h old" (`WeatherCopy.conditionsSource(isStale:)`). The clock time alone reads as recent at a glance; the age cannot. A Places row follows, dimmed with its age: "86° Cloudy · 5 h old". Past **12 hours** (`MeshWXPresentation.observationShownForMinutes` = 720, `isTooOld`) the page asks, as it used to past two. `WeatherConditions.isGood` and `isShowable` take `isTooOld:` where they took `isStale:`; the 25 and 40 km of U-2 and U-2a are unchanged. `WeatherPrimaryStation.pick` takes a stale reading young enough to show before a nearer one too old to, so a station silent for a day does not hide one a little further off that reported five hours ago. The bot, when nothing within 40 km of the station asked for is under two hours old, now answers `>o <ICAO>` with the newest report up to 12 hours old, dated by the report's own time (meshwx spec §6, 2026-10-17). Forecast staleness, Update's 70-minute refresh, alerts and the radar's 120 minutes (U-45, a different question) are unchanged. Web the same (meshwx `d4a00e4`) |

U-63 is the weather radio again: which one a page asks, and what one radio's word means for
another's, now that other cities run their own `WX-` bots on `#meshwx`.

| # | Finding | Decision |
|---|---|---|
| U-63 | 2026-10-17, review of several bots on one channel: other cities will run their own WX- bots on `#meshwx`, meshes are bridged so a phone hears two bots and then loses one, and people travel; a bot is two self-asserted bytes on the wire until signing (wire revision 14). The source was the user's pick for good and for everywhere, else a covering advertised bot heard most recently — with coverage that never ages and an empty `n` = 0, `k` = 0 statement read as covering every place, so a phone in San Antonio kept asking WX-AUS, and a spoof chattering an empty statement became everyone's source. Names on screen were names alone, and any contact type named WX- counted. A cancel or a list from any one bot took a notification down, and the next copy from a bot whose feed ran hours behind sounded it again. A forged answer under a random id filled the "any bot" answer slots and held off asking the bot in use; random ids made unbounded saved states. The missed-messages line counted any covering bot's gap, including one unheard for days, and named the source. A Request datagram's resend was the same bytes, which repeaters drop by packet hash | **Approved, phase 2 (18 October 2026; meshwx spec §20).** **Which bot**: a pick (`WeatherBotPick`) holds within 75 km of where it was made and lapses after 6 h with its bot unheard; otherwise `WeatherBotChoice` ranks heard live in the last 2 h first (any message, heard-only bots included; not silent since a request went unanswered), then coverage (inside, unknown, outside), then an advert, then recency. A no-filter statement is unknown, never "everywhere". After an unanswered request, the same request goes once to another live bot that covers the place. **Identity**: every bot is named with its key's first two bytes in key order where it is identified — "WX-AUS 1D04" on the Weather radios rows, a notification's source line and an alert's "from"; a heard-only bot is "Weather radio 1D04" (it was the little-endian "041D" before, which no MeshCore app prints). Only a chat advert is a bot. Two radios under one name or one id are flagged ("two radios use WX-AUS"); the app chooses neither and notifies nothing from that id until the user picks one, with a banner when nothing else can be asked. **Warnings across bots** (`WeatherCrossBot`): a Cancel from a bot heard live within 2 h whose complete, filtered Coverage touches the warning ends every bot's copy issued before it — shown as "Cancelled 5 h ago by WX-SAT 2B11", never active, never in the banner, never notifying; the copy shown is in force first, then from a bot heard live in 2 h over a later expiry; a list or a cancel takes a notification down only when no bot holds a copy in force, and the post is kept as withdrawn so no later copy sounds it again except as an escalation. **Cost of an id**: at most 16 bot states, the least recently heard live evicted, never the pick, a page's source or a bot with a warning in force near a watched place; every answer slot is the sending bot's. **Status line**: a gap counts only from a covering bot heard live in the last 3 h, and names that bot; its Ask goes to it. **Retries**: the resend keeps `ts` and text and takes the next `seq` (the bot keys copies on sender, `ts` and text). **Copy**: How it works gains a fifth line, what a request carries — the start of the radio's public key, and for My location the coordinates asked about. Web the same (meshwx web client, the same day). *The Ask in the alert list follows this since §3.4; on the radio page the sentence and the Ask are both the page's own radio. The web client names and asks that bot too, and counts its gap however long ago it was heard.* |

U-64 to U-69 are Rafael's radar answers of 24 December 2026: radar is a page of the one Map (§18, §23).

| # | Decision |
|---|---|
| U-64 | The size of the square follows the person's zoom on the map. **Revised the same day.** The first build had two rows, "See further out" and "See closer"; Rafael on his phone: *"I dont like the 'see further out' and 'see closer' implementation. the system should somehow react to how the user zooms in on the map?"* The rows are gone and the two sentences are VoiceOver actions. Zooming sends nothing and does not move the map. **Reverses U-44 for the radar pages** (the names stay for packets in Channel traffic and Saved weather) **and U-51 for radar** (no control under the picture, no ask in the bottom bar). *Amended on 24 December 2026, U-70: a pan moves the square, and VoiceOver has four moves beside the two sizes* *Amended on 25 December 2026, U-75: there is no square on the screen; the zoom decides how sharp the next picture is, and VoiceOver moves the map itself* |
| U-65 | With nothing held, the first square offered is the closest. *Amended on 24 December 2026, U-73: held means a picture of one of the place's own three squares* |
| U-66 | A thin gray outline marks the square. Gray inside it means no picture, clear means dry. The person does not place it, and a tap on the map picks nothing, so it is not U-61's square. *Amended on 24 December 2026, U-70 and U-72: moving the map places it, its line is black, and gray is only ground the radar did not cover. A tap still picks nothing* *Amended on 25 December 2026, U-75: no outline at all; gray is all ground without a picture* |
| U-67 | Refresh asks for radar while the radar page is open. With the panel folded the first tap only raises it. Refresh on Now never does. *Amended on 24 December 2026, U-70 and U-71: it asks for the box on the map, folded too* |
| U-68 | The map stays where the person left it until something else is opened or VoiceOver changes the size. A round button frames it again. *Amended on 24 December 2026, U-70: on the radar page the button says "Show Austin" and goes back to the place's own square, and a map moved by hand slides with the panel's height so that its middle stays in the middle* *Amended on 25 December 2026, U-74: on the radar page the map goes to the square after every gesture, the button is "Back to Austin" in the row over the map, and nothing slides* *Amended on 25 December 2026, U-75: no gesture is followed by a move of the app's on the radar page either, and the map is not framed again there but for the cases of §18.2* |
| U-69 | The last hour is a strip of five marks in the panel, with Play in the header. Its cost counts what the phone does not hold, as far as the phone can tell. **Amends U-58** on where the loop is, what it costs and when a picture counts as missing. *Amended on 24 December 2026, U-71: it is offered only with the square's own picture drawn* *Amended on 25 December 2026, U-75: two to five marks on one clock for everything on screen; the ask is for the patch in the middle of the screen* |

U-70 to U-73 came later the same day, after Rafael panned the radar map from Austin to Houston and the panel still
talked about Austin (§18.2).

| # | Decision |
|---|---|
| U-70 | **The radar square follows where the map looks.** Rafael: *"it's not too intuitive knowing what to do to get the radar image for a specific location."* Then: *"go ahead yeah. I just think it needs to be way more easy to use and intuitive."* When the person's gesture comes to rest, the square is the one round the middle of the map, in the size that fits the zoom. It stays for small moves, up to 0.35 of its side, and prefers one with a recent picture of its own. The map does not move and nothing is sent. While the map moves nothing can be asked. The title names the ground, "Radar near Houston", and everything on the page is about it. An ask belongs to the square it was made for: from other ground the page says when it arrived, with Show. The Radar button opens radar where a map moved by hand is, and at the place otherwise. Another place picked while the page is open keeps it open. A radio's pictures are kept up to 80, not 40. **Reverses U-66** on "the person does not place it" and **U-64** on a pan changing nothing. *Amended on 25 December 2026, U-74: the map moves until the square fills a frame fixed on the screen, a shorter move changes it, and the name belongs to the square* *Amended on 25 December 2026, U-75: no square follows the map; the page is about what is on screen, and an ask belongs to its ground* |
| U-71 | **The ask is in the panel's header, at every height, and reads "Get radar here"**, or "Get a newer picture" or "Get a sharper picture". It keeps its cost, "1 packet", at the right inside the button, as every ask in the tool does. One line under it says what became of the ask, or what to do. "Ask for the last hour" is "Get the last hour of pictures", offered only with the square's own picture drawn. Now keeps "Ask for a newer picture". **Amends U-67**: refresh asks with the panel folded too, since the ask and its cost are in view, and **U-69**. *Amended on 25 December 2026, U-75: the button is also "Zoom in to get radar" and "Up to date", both off and without a cost* |
| U-72 | **No gray for ground with no picture; the box says it in words**: "No radar picture here", "No precipitation at 3:29 PM" or "Radar may not reach this far". Gray is only ground that the square's own picture did not cover. The square is a black line with a white edge. **Amends U-66.** *Amended on 25 December 2026, U-74: the line is white with a black edge, the ground outside is dimmed, "No precipitation" is said at any age, and a part without a picture has words of its own* *Amended on 25 December 2026, U-75: ground with no picture is gray, and the words over the map are gone* |
| U-73 | **Now's still and the Map's home are the same picture, of the place's own square.** A newer picture of other ground that reaches the place at its edge does not take over the still, and Now's ask is for the place's own square. **Amends U-65.** *Amended on 25 December 2026, U-75: Now keeps this; the Map draws the newest picture of each piece of ground, so the two can differ for some minutes* |

U-74 is Rafael's answer to that build, on his phone, on 25 December 2026.

| # | Decision |
|---|---|
| U-74 | **The radar area is a frame fixed on the screen, and the map settles into it.** Rafael: *"I started moving around and somehow lost the radar rectangle and now I cant get it back."* *"seems like a lot of dead space on the bottom."* *"why does it show radar near perry?"* *"this needs a lot of UX/UI work."* The rectangle could be lost by a tap on an alert, by zooming in past 2 degrees and by ✕ with no picture held; none of them loses it now. The panel rests at the height of its header, about 223 points where it took 440 on his phone, and the rest is pulled up. A square is named after its largest town, so the one in his screenshot is "Radar near Tallahassee". The way home reads "Back to Austin" (§18.2, §18.3, §23). **Amends U-68, U-70 and U-72.** Six choices in it were built as recommended and **await his word**: (1) the map settles on the frame after every move, and a pinch in past 2 degrees springs back; (2) alerts cannot be tapped while the radar page is open; (3) alert outlines are gray there; (4) the color key and the last hour are behind a pull up; (5) the round refresh button stays on that page without a cost beside it; (6) the Weather Map is always north up and flat, also when turning is allowed on the other maps. *Amended on 25 December 2026, U-75: the frame, the settling and the dimmed ground are gone. The panel's height, the gray alerts that cannot be tapped, and the refresh button stay. The map can be turned and tilted again, by the setting for all maps, and the color key is always in the details* |

U-75 is Rafael's answer to that build, on his phone, the same day.

| # | Decision |
|---|---|
| U-75 | **Radar is a layer on a free map.** Rafael: *"it's better but panning and zooming is weird, the different stages and how it snaps to specific locations is weird. also when you request a more detailed image it comes in fine but then if you pan a bit to the side in the map it goes back to the coarse version.... I feel like this needs way more thought into the system"*. **His eight decisions**: (1) the map moves freely; (2) Get is one packet, for the sharpest patch that mostly covers the screen; (3) no outline of what a tap will bring; (4) the app alone changes, not the weather radio or the wire; (5) a gray veil over ground with no picture; (6) the newest picture on top, and of the same time the sharper; (7) one time in the panel, and old pictures fainter; (8) Play animates everything on screen that has a history (§18.2, §18.3, §18.5). **Amends U-47, U-64, U-66 and U-68 to U-74.** Sixteen further choices were built as recommended and **await his word**: (1) closing radar takes the rain off the map; (2) the button is off, "Up to date", while the picture is under 15 minutes old and nothing on screen is gray or old; (3) "Zoom in to get radar" from a view about 580 km wide, so no whole state at once; (4) after a small zoom out Get fills the edges with another sharp picture and not with one wider one; (5) Get fills a gray edge without a pan too; (6) home is about 90 to 115 km across, closer than before; (7) the map can be turned and tilted; (8) the sentence about rain is about the screen; (9) a sharp picture gives way to a coarse one more than 10 minutes newer, also one somebody else asked for; (10) during Play faint means "not from this time"; (11) opening radar with an alert open stays on the alert; (12) the round refresh button stays, with no cost beside it; (13) Now and the Map can show different pictures of the place for some minutes: Now keeps the quarter hours of the bot's spec, the Map its own 10 minutes; (14) on the dark map the names of roads and waters lie under the gray and the rain; (15) a quarter of the screen being old is a reason for a newer picture; (16) the color key has "No picture yet" and "Dry". Settled while building: the opened panel keeps its height on a pan and what is new scrolls; the reading is blank during Play; an ask tapped while the map moves has no name once its town has left the screen; the row of a long outcome stays over any ground while the outcome is said; an answer counts as on the air until its picture is on the map. Not yet seen: the veil's strength outdoors, satellite and topographic maps, and Play during a pinch on a phone with many pictures *Amended on 25 December 2026, U-76: the weather radio and the wire have a fourth size, 1 degree* |

U-76 is what followed the same day.

| # | Decision |
|---|---|
| U-76 | **A 1 degree patch close in.** The owner, on the design: *"Build it"*. Zoomed in to about 0.75 degrees, Get asks for a patch of 1 degree with cells of about 3.5 km, half the size of those of the 2 degree patch, still for one packet. **What came back** of U-59 and U-61: the size, the `z-1` in the request, and that the radio sends the 2 degree patch where it has no picture sharp enough. **What did not**: a fourth width to pick, a tap on the map to pick the spot, an outline, and a sentence about what came instead. The size goes by the zoom like the other three (U-64, U-75), and no word on any screen is new. It is message type 14 (the bot's spec §13.6), and type 12 stays free. The app asks for it only of a weather radio whose Coverage says it can send one. Home and Now stay on the 2 degree patch. Where the radio has no sharper picture the patch is not offered again for 15 minutes. Nothing is pushed in this size, so when the scheduled picture is more than 10 minutes newer it covers the sharp one (U-75, decision 6). **Amends U-59, U-61 and U-75** on decision 4 |

### 3.1.2 Visual pass against the Human Interface Guidelines, 16 September (afternoon)

Rafael, on the build that closed §3.1.1: *"there is a ton of dead black space not being used… the
'toolbar' showing the dots for each page… the titles/headers size/fonts don't make sense… study
Apple design standards and human interface guidelines… the little icon we have to click to get
into the saved locations list or to add a new location… ridiculously badly thought out."* The
screen was captured in dark mode before and after; each row is what was wrong and what the page
does now. The information architecture of §3.2 is untouched — the same things are on the page, in
the same order — this is how they are set.

V-7 is a later row and not a visual one: the owner's decision of 17 September about how a request
travels. It is recorded here because it answers the field record this pass left behind, and
because it changes nothing a reader of this section can see.

| # | Finding | Decision |
|---|---|---|
| V-1 | A third of the screen was empty: a lone grey caption under the title bar, then the temperature in a settings-style card with a 52 pt number beside a word | **Adopted.** The weather is a **hero on the canvas** (`WeatherConditionsSection`): centred, no card, the temperature at 80 pt thin, the condition and today's high and low under it, the details and the station line in footnote, and the Update status last — Apple Weather's own block. A place with no good reading sets the ask as the block's statement, in body type, rather than as a footnote (a "--°" placeholder was tried and, at 80 pt thin, drew as two long dashes and a ring). The first page carries a "MY LOCATION" eyebrow with the arrow the dots use, once it has a place — before that the title already says it |
| V-2 | The tool's glass capsule — ↻, three 7 pt dots, a list glyph — floated above the app's glass tab bar: two bars stacked at the foot of every page | **Adopted.** The tab bar is hidden for every screen of the tool (`weatherToolChrome()`, as Chats does inside a conversation), and the controls are the system's bottom toolbar (`WeatherBottomToolbar`): on iOS 26 two glass buttons and the dots floating bare between them, My location's dot the location arrow. `weatherTabBarInset()` and the 49 pt it reserved (U-29) are gone with the bar they dodged |
| V-3 | Section headers were the list's own title-sized grey text, and the forecast's — point, distance, issue time, "heard on #meshwx" — ran to three lines floating between two cards | **Adopted.** Cards are labelled the way Apple Weather labels them: a small-capitals row **inside** the card (`WeatherCardLabel`) — "FORECAST", with "ISSUED 4:02 PM" at its right — and the point the rows are for is the card's last line, in footnote (U-9 kept). No section headers on the page |
| V-4 | A list glyph in a corner was the only way to the places, and nothing said that it was how a place is added | **Adopted.** The title is a menu: the pages, ticked, then "Add or edit places…". The toolbar buttons are words — **Places** and **Update** — not glyphs. Both open the same one sheet (U-11) |
| V-5 | The refresh caption sat above the weather as if it were the page's first fact | **Adopted.** It is the hero's last line, under the station line, where a status belongs; it still stands down when a banner says the same thing (U-24) and keeps `weather.page.caption` for the tests |
| V-6 | The radio row was a bare sentence | **Adopted.** It leads with the antenna glyph, in the same tint as its text |
| V-7 | *(Rafael, 17 September, on the field record behind V-5's status line: seven of forty requests were lost on the route to a bot that was on the air and answering everyone else, while every answer — a flood — got through.)* **"Send the requests over the channel as flood as well."** | **Adopted, and it is the protocol now** (spec §11, revision 6; docs/MESHWX.md, "Requests"). A request is a **Request datagram flooded on `#meshwx`**, which needs no stored route: one send, the same bytes once more after 10 s, never a third. The DM ladder (spec §14.1, §19.2) survives only as the fallback for a radio that cannot send a datagram at all, and the fallback is silent. Nothing on the screen changes: the same statuses, the same wording, the same one answer for everyone listening |

### 3.2 Owner's answers, 16 September

Rafael was asked fourteen questions about the shape of the screen and answered all of them. This
is the design; §4 to §12 are written to it. The right-hand column records what each answer
overturned — in every case something §3 or §3.1 had adopted after a review, which is why it is
written down rather than argued again.

| # | Question | Rafael's answer | What it overturns |
|---|---|---|---|
| Q1 | What does the first screen answer? | **"What's the weather here."** Conditions and forecast first; alerts are a banner when there are any | §2 principle 6 and §3 A10, which promised *alerts and Now* above the fold and made the alerts card the first thing on the screen |
| Q2 | One place or many? | **Many, like a weather app** | §3 A4 and §3.1 O-2: the tool opened on the phone's location and a saved place was one tap away in a sheet. Places are now the screen itself |
| Q3 | Cards that open pages, or one page? | **One page, top to bottom.** The only drill-ins are detail screens: a station, an alert, a text report, the radio page | §3.1 C-M7's card-shaped sections, and the "details one tap away" reading of §2 principle 6 that made every section a door |
| Q4 | Any way through to the radio's chat? | **Completely separate.** No shortcut, no commands shown | Nothing built; it closes the question for good |
| Q5 | How much does the screen say about where a number came from? | **One line under the temperature**: "Camp Mabry · 6 km · as of 8:24 PM", and tapping it opens the station. The forecast header says "issued 4:02 PM". A warning banner says "until 9:41 PM". Nothing more unless tapped | §3 A11 and §8's source lines on *both* cards, plus the alerts card's own source footer: three sentences about provenance on one screen |
| Q6 | How is it refreshed? | **Pull-to-refresh and an Update button**, the same planner either way. The pull names what it asks for; with nothing needed it sends nothing and says "Everything is current · WX-AUS 4:25 PM" | §3.1 O-4's "No pull-to-refresh: a button can say what it will ask for, a gesture cannot". A caption above the list says it for the gesture |
| Q7 | A severe warning covering the place? | **A banner, always the same size**: one strip naming the warning and its end time, opening the alert (or, with others covering the place, the alerts list: §3.1 U-50). No big card, ever | §7.3's card, §3 A10's two-rows-plus-more fold, and §3.1 I-B2's never-fold rule for storm warnings — the strip is one row whatever the weather |
| Q8 | What else lives on the page? | **Below the forecast, only text reports.** Nearby stations, alerts in the wider area and radio and coverage information move to the radio page | §8's stations footer, §7.3's "N elsewhere" footer, and §10's ⓘ |
| Q9 | What does a Places row show? | **Temperature and condition, greyed when old**: "San Juan · 86° Cloudy", dimmed with "3 h" when stale, "—" when nothing is held (§3.1 U-2 narrowed this to the page's rule; since U-62 a stale reading up to 12 hours old is dimmed with its age, "86° Cloudy · 5 h old"). The bell stays | §3.1 O-2's "88° · 12 min old", which led with an age rather than with the weather |
| Q10 | How is the radio page reached? | **A row at the bottom of the place page**: "WX-AUS · heard 2 min ago · alerts as of 8:02 PM ›", **orange when the alert list is old or messages were missed**. That row is the only place on the page that mentions the alert list | §10's ⓘ, and §7.4's status line, whose eleven cases all lived on the alerts card |
| Q11 | No good reading? | **No temperature at all**, only the ask: "No current conditions for Llano. Pull down to ask WX-AUS for KAQO." Good = the nearest held reading within 25 km and not stale (since §3.1 U-62, not too old to show: up to 12 hours, a stale one with its age) | §8's 80 km primary station and its "stale (3 h old)" small-type row, and §3.1 O-1's 80 km nearest-bundled-station wording |
| Q12 | How are places switched? | **Swiping sideways with dots.** My location first; the Places list is for adding, removing and reordering | §3.1 O-3's single Places control as the *only* way to change the place, and §5's "newest choice first" ordering, which would move pages under a swiping finger |
| Q13 | What is said on a quiet day? | **Nothing.** No green check, no "no alerts" line, no status line | §3 A1's green check, §7.4's `.clear` and `.noneHere` rows, and part of §2 principle 2 — the honesty is now in Q10's row and on the radio page, not on the page |
| Q14 | Outside the push area? | **The page looks the same.** Refreshing also pulls alerts by zone and county; a warning that comes back is the same banner; and one quiet line under the temperature reads "Warnings aren't pushed here — pull to check." The app never says "no alerts for <place>" | §3 A9's "WX-AUS doesn't report on Dallas, so alerts there are unknown" as a *status line*, and §3.1 O-5's per-card version of it |
| — | First open, before location permission | **Opens the Places list.** No prompt until the user taps My location or adds a place | §5's "Locating…" on arrival as the first thing a new user sees |

### 3.3 The overhaul, 23 December 2026

A review on live data (WX-AUS over the debug bridge, sample warnings fed locally) found the tool
arranged by how the radio works rather than by what a person asks. Rafael's answer: *the whole
weather UI/UX needs an overhaul … it feels disjointed with a bunch of different features and buttons
thrown around*, and to the three-view layout: **start stage 1**. Where this section and an older one
disagree, this one is right.

| What | Decision | What it overturns |
|---|---|---|
| Shape | **Three views, one switch: Now · Map · Alerts** (at the bottom since §21; **two since §23**, Now · Map) (`WeatherToolSection`). The alert map and the alerts leave the title menu | §3.2 Q8, §3.1 U-32 and U-52's title-menu rows |
| A warning over the place | **First on the page, white on red** (ranks 0–5) **or burnt orange** (rank 6). Watches and advisories keep the quiet row, also first | §3.2 Q1 (weather first) and Q7 (always the same size), for warnings |
| A quiet day | **It says so**: "No alerts here as of 8:02 PM", or what is wrong with the list, and how many alerts are out in the wider area. With a check mark only on a status that can carry the claim (`WeatherCopy.alertsLine`); while something is unexplained, without it and with a caution (§3.4 M-2) | §3.2 Q13 |
| The forecast discussion | Its key messages are **"What to know"** on the page (§19) | §3.2 Q8's five report rows |
| Radar | A row under the key points, and a map only with rain on it (§21). It stood above the forecast for one build | §18.1's place |
| The rest of the app | **A warning covering the user shows on every screen** (§20) | — |
| A warning tapped while something is over Weather | It opens in front, always. Places closes first (`alertAfterPlaces`); a sheet on another tab is taken down (`WeatherAlertNotificationRouting`); and with a detail screen pushed over the pager, `ToolsView` takes Weather off its stack and puts it back. In all three the alert used to open where nobody could see it, or not at all | — |
| Distances | Miles where the region's roads are in miles | — |

**Still to come.** Stage 2, one map with alerts and radar as layers and the bell beside them, is built
(§23), framed on the chosen states and not on the lower 48. Stage 3, built (§24):
a Weather Radio page in plain words with the channel, cache, requests, coverage and space weather
under Advanced. The look of Now and the weather card in Tools are built (§21).

### 3.4 Missed messages, 24 December 2026

The line "This phone missed messages from WX-AUS. Some alerts may be missing." stayed after a tap on
*Ask for alerts*, and came up for any lost packet. Rafael approved four changes, in
six steps. Steps 1 to 5 are built. Step 6, reading a phone's debug log to see how often each case
happens, is open.

| # | Question | Rafael's answer | What it changes | Built |
|---|---|---|---|---|
| M-1 | May the line clear more easily? | **Yes.** A list you asked for clears what was noticed missing before you tapped; a late message that fills a hole clears that hole; once the bot counts its alerts, any list that arrives in order clears what came before it | R-3 (a list must be 2 minutes newer than the gap) and R-2 (every out-of-order message counts as a gap). The 2 minutes stay for scheduled lists without a count and other phones' answers, and for which held alerts have ended | Yes |
| M-2 | May "No alerts here as of 8:02 PM" show while something is unexplained? | **Yes**, always with the time and the caution, never with the check mark | §3.3, "A quiet day", which allowed it only on a status that can carry the claim | Yes |
| M-3 | May the bot send its alert list by itself 5 minutes after an alert? | **Yes**, at most once every 15 minutes | The list came every 3 hours, or a minute after a cancel | On the bot |
| M-4 | May a one-byte count of the warnings and cancels sent be added at the tail of Digest and Observations? | **Yes** | The published format, by addition; old apps ignore it | Yes, on the bot and in both apps |

**Step 1**, app and web, no new words and no bot change. The live answer to this phone's own `>d` or
bare `>w` clears every gap noticed before the request was first sent. A gap noticed later stays, and
so does one the answer itself reveals: the next tap clears either, or the list's own count does (step 5).
A gap also stays when the answer leaves out a warning heard just before it, and a tap a few minutes later
clears that one. A list of 24 or more entries may have been cut and clears no gap. *Ask for alerts* asks
the radio its sentence names. An alert request is never answered with "already received" while a gap is
outstanding. A warning the list named stops counting as missing once the radio is heard after that
warning's own end time. The Update caption names the warning, the county or the list it will ask for.
Every break in the numbering, and what cleared it, is in the debug log.

**Step 2**, bot only. The bot sends its alert list five minutes after it broadcasts a warning or a
cancel, counted from the first one no list has followed, at most once every 15 minutes, besides the list
every 3 hours. Both go out when the bot's hourly ceiling is spent, and one the radio does not take is
tried again after five minutes. Every list, a requested one too, is built as it is transmitted, so it
names every alert active in the bot's area at that moment, unless the list is cut.

**Step 3**, app and web: the phone keeps which numbers are missing from each radio (`WeatherNumbering`),
where it kept one flag. What the rules rest on is in meshwx spec §17.2 and §17.4.

- A missing number ends when its own message arrives late: heard live, within 2 minutes of the last
  message heard from that radio.
- One missing number inside a text report or an alert map ends when a later piece of the same answer
  arrives. Two missing before the same piece do not.
- What cannot be counted is one "unknown before this", and only a list ends it: a restart, a long silence,
  a late message that fits no hole, a number more than 128 back, and the flag saved by an older build.
- The caution has a time only when everything unexplained came after the list the phone holds.
- The check mark goes at once. The caution waits 30 seconds for a message that is only late, and only
  where the line shown meanwhile is still true. The last row on Now is orange from the first second.

**Step 4**, the count. The last byte of a Digest and of Observations says how many warnings and cancels
the bot has sent (meshwx spec §5). A bot with no saved count leaves it off for its first 7 hours of
running.

**Step 5**, app and web: both apps use the count (meshwx spec §17.8). They compare two messages that carry
it, by position, within six hours and never across a restart.

- Every warning and cancel sent between the two arrived: the numbers missing between them are explained,
  with no tap. With an updated radio that is usually the next hourly station report.
- More were sent than arrived: an alert message was lost, and the line says so.
- A list that carries the count and arrives in order explains everything before it, whoever asked,
  unless it has 24 or more entries, leaves out a warning heard just before it, or came out of the radio's
  queue too old to place.
- Anything else leaves the numbers unexplained.

**The four sentences** (Rafael, 24 December 2026). The first two replace existing ones.

| Sentence | Means |
|---|---|
| "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert." | Something was lost after the list the phone holds, and nobody knows what |
| "It could also have been a reading or a radar picture. The full alert list will tell. It comes every 3 hours, or ask for it now." | The same, on the radio's page |
| "WX-AUS lists an alert this phone didn't get: Tornado Warning. It may cover this place." | The list names an alert that never arrived. The most dangerous one is named |
| "This phone missed an alert message from WX-AUS." | The count shows a warning or a cancel was lost. It may have been a repeat |

Every other case uses a sentence the tool already had: "No alerts here as of 8:02 PM", "Some alerts may be
missing", "Last alert list as of 8:02 PM". Where each one shows is in §7.4 and §24.

**On the web** the first, third and fourth are in the status card of the alerts list, and the radio row
turns orange. There is no alerts row, map title or status on the radio's page, so the second is not used.

## 4. Information architecture

A weather app: one page per place, swiped sideways with dots, My location first (§3.2 Q2, Q12).
Each page is one scrolling list, top to bottom — no cards that open pages. The only drill-ins are
detail screens, and there are four of them: a station, an alert, a text report, the radio page
(Q3). **All four push.** Places is the only sheet in the tool, because it is the one screen that is
about the tool rather than about a place (§3.1 U-11).

**The chrome is the system's** (§3.1.2 V-2, V-4). The place's name is the title, and the title is
a menu (`toolbarTitleMenu`): tapping it lists the pages, the one on screen ticked, and ends in
"Add or edit places…", which opens Places — the answer to "how do I change the place" that a bare
list glyph in a corner never was. **Places · the page dots · Update** live in a bottom toolbar of
the system's own (`WeatherBottomToolbar`), in the same three positions on every page — Apple
Weather's bottom edge: on iOS 26 two glass buttons with the dots floating bare between them, and
My location's dot is the location arrow, as it is there. Both buttons are words. The app's tab bar
is off the screen for every screen of the tool (`weatherToolChrome()`), the way it is inside a
conversation and during a mapper ride: a glass capsule of the tool's own floating above the app's
glass tab bar was two bars stacked at the foot of every page. The list is inset by exactly the
system bar, the dots can never sit on top of a row, and the navigation bar carries nothing else
of the tool's, leaving the title the strip it shares with the app's radio status pill.

```
Llano ⌄  ‹ the title is the place, and a menu of the pages ›          (radio status pill)
├── MY LOCATION                                            ← the first page only
│        86°                                               ← the ask, as a sentence, when none is good (§8)
│     ☁︎ Cloudy · High 92° · Low 71°                        ← on the canvas, not in a card
│   Camp Mabry · 6 km · as of 8:24 PM ›  ────────────────── Station
│   Warnings aren't pushed here — pull to check.           ← only outside the radio's area (§6)
│   Everything is current · WX-AUS 4:25 PM                 ← what a pull would ask for (§11)
├── ⚠︎ Tornado Warning · until 9:41 PM        +2 more ──── Alerts list (alone: Alert detail)
├── FORECAST · ISSUED 4:02 PM                              ← a label inside the card (§9)
│   Today 102° / 77°   …
│   Austin Camp Mabry · 6 km                               ← the point it is for, always
├── WEATHER SERVICE TEXT REPORTS
│   Forecast discussion ─────────────────────────────────── Text
│   Hazardous weather outlook · Storm reports · Rainfall totals · Space weather
└── ⌁ WX-AUS · heard 2 min ago · alerts as of 8:02 PM ───── The radio page (pushed)
                                                            ├── Alerts in WX-AUS's area (map + list)
                                                            ├── Weather stations
                                                            ├── Alert notifications (§16)
                                                            ├── What it covers
                                                            ├── Weather radios · #meshwx
                                                            ├── Your requests
                                                            ├── Cached from the channel (37)
                                                            │     ├ By kind
                                                            │     └ Newest first ‹ what was heard ›
                                                            ├── How it works
                                                            └── Clear received weather   (§3.1 U-53)
[Places]            ➤ ○ ○ ○            [Update]            ← the system's bottom toolbar; no tab bar

Title menu: the pages · Add or edit places… · Alerts · Alert map · Weather stations ·
            Alert notifications                                              (§3.1 U-52)

Places (sheet, from the bar or the title menu) My location · the saved places, each with its reading, its
                                     bell, a swipe to remove and a drag to reorder · Alert
                                     notifications › · search (town, ZIP, airport code) · Heard on
                                     #meshwx.  One **Done**.
                                     → an airport code opens that station's screen and saves
                                       nothing at all (§3.1 U-3)
```

Every section is on every page. Nothing appears or vanishes with a threshold or with the coverage
verdict, with exactly two exceptions: the banner, which is there only when an alert covers the
place, and the out-of-area line, which is there only on a verdict of `.outside`. The page's shape
can therefore be learned, which is the whole of Q3 and Q7.

**Code**: `WeatherToolView` is the pager (`TabView`, `.page` style, index dots) and the toolbar;
`WeatherPlacePageView` is one page; `WeatherConditionsSection` the temperature block;
`WeatherForecastSection` the forecast; `WeatherPlacePickerView` the Places sheet;
`WeatherRadioView` the radio page. `WeatherPages` decides the pages and their order,
`WeatherConditions` what the page leads with, `WeatherWarningBanner` which alert the strip names,
`WeatherRadioRow` what the last row says and whether it is orange — all four in MC1Services and
tested on macOS (§13).

## 5. The place

`WeatherPlace` = kind (`current`, `lastKnown`, `searched`), coordinate, label, uncertainty
radius r (km). One page answers for one place.

- **Current location** (the first page, always): the phone fix. Resolved once per appearance, with
  up to 5 s "Locating…" if no fix yet; a late fix replaces the place only if the user has not
  swiped away. r = max(accuracy, 0.5 km) + min(1 km per minute of age beyond 5 min, 25 km).
- **Last known**: a phone fix older than 60 min. Never earns a claim about alerts.
- **Searched**: a town from `places.json`, a US ZIP from `zips.json` (the ZIP's own point, labelled
  as the bot labels it: "Austin, TX 78701"; docs/MESHWX.md), or a weather station found by its
  airport code and named by its town, r = 5 km. Picking one **sends nothing**.
- **None** (location undetermined, denied, or never fixed): the My location page reads "Choose a
  place in Places to see weather for it." with one **Use my location** button. Denied reads
  "Location is off · Settings".

**First open, before permission**: the tool opens the **Places list** (§3.2). Nothing prompts for
location until the user taps *My location* there or on the page, or adds a place — swiping to the
My location page never prompts. It is the one moment a location prompt can happen, as turning on a
bell is the one moment a notification prompt can happen (§16.6).

**Saved places** (`WeatherSavedPlace`, `WeatherSavedPlaces`, `WeatherSavedPlacesStore`). Every pick
is kept on the phone and becomes a page, at most twelve.

**Nothing ever writes a list it did not first load** (§3.1 U-1). Every change is a
`WeatherSavedPlaces.Edit` value — remember, remove, reorder, watch — handed to
`WeatherSavedPlacesStore.apply`, which reads the stored list, applies the edit to *that*, and
writes it back. The model's own copy is empty until `start` has read the store, and a pick in that
window used to persist a one-place list over everything saved: on a real phone four places became
one, renamed to an airport's town and moved to its coordinates. `apply` also refuses any write that
would drop a place nobody asked to drop — only `.remove` may take a row out, and only the ceiling
may shorten a list that has just grown.
 Identity is what the place *is* — the ZIP,
the station's wire index, or the coordinate to about 100 m — so a town found by search and the same
town offered by the channel are one row and one page.

**The list's order is the pager's order.** A place the list does not yet hold goes to the front; a
place it already holds **stays exactly where it is** when it is picked again (§3.1 U-4) — tapping a
row to look at it is not a request to reorder the pager, and sliding it to the front rewrote an
order the user had dragged into place and renumbered every dot. A drag in Places rewrites the
order and nothing else moves on its own (`WeatherSavedPlaces.moving`), and the drag is written back
**by id**, so it can be applied to a list that grew while the sheet was open. This
replaces the "newest choice first" sort of the 15 September cut: re-sorting on every pick would
shuffle the pages under a swiping finger, which is the one thing a pager must never do. A watched
place still never falls off the end of the twelve.

The visit's page is kept on the model (`WeatherToolModel.selectedPageID`), so a pushed detail
screen, a rotation and the compact/regular shell swap all come back to the place the user was
looking at. Only the page the snapshot was built for shows its weather; a page being swiped past
shows its name and what the phone already holds for it (`WeatherPlaceRowReading`), and fills in
when the swipe settles.

Label: nearest place of ≥ 1,000 people within 25 km, title-cased with its state; else the
nearest station's city; else "this location".

## 6. Coverage

**The bot's own statement decides** (Coverage, spec §10): its circle and the zones it lists. That
is the only message that describes coverage, and the reason it exists — inferring it from the
hourly stations and from the offices of whatever warnings happened to be active told a real phone
that WX-AUS "may not carry alerts for Travis County", the bot's own home county (§3.1 I-B18).
A place is **inside** on the stated circle, on a stated run, or on a statement with no area filter
at all.

Failing a statement, the **footprint** the bot has demonstrated, which is the fallback for a bot
that has stated nothing: the stations it reported in multi-station batches received in the last
24 h (a batch of one is somebody's single-station request and says nothing about coverage). A
place is in that footprint when it lies inside the convex hull of the bot's stations, or within
20 km of one of them, which also covers a bot with one or two stations. The bot relays alerts for
zones within about 120 km of its home, but its batch is the ≤ 14 nearest reporting stations,
the farthest about 96 km out for WX-AUS: the hull stays inside the alert area, so a place
between the two is called out of coverage rather than calm (§3.1 R-7). Out of coverage, every
card says so rather than answering from far away.

**"Outside" needs evidence** (`WeatherCoverageVerdict`). A statement whose zone list the bot had
to cut says "not listed", never "not covered"; outlines that have not loaded place nothing; and a
bot that has said nothing and reported nothing knows nothing. All three are `.unknown`, and
`.unknown` is never read as outside — not by the status line (§7.4) and not by Update, whose
zone-and-county requests go out only on `.outside` (§11.1).

## 7. Alerts

### 7.1 Placement

Alerts are the union of all bots' held warnings, deduplicated by identity: an active copy
beats an expired one, then the later expiry wins. Each is placed relative to the place:

| Placement | Rule |
|---|---|
| **here** | Its polygon contains the place or passes within r; or one of its areas (county or zone) contains the place or passes within r |
| **near** | Its outline is within 50 km; carries distance and compass direction |
| **checking** | It names areas and the outlines are still loading |
| **unplaced** | No polygon and no outline for any of its areas — never "not here" |
| **elsewhere** | Everything else in the bot's area |

Upgrade markers (spec §4 flag 2) are placed by the upgraded warning's geometry and shown as
"Upgraded — replacement not received", only when no bot still holds a copy of the warning. A *here*
alert that expired less than 15 min ago stays as "Expired 3 min ago · no update received".

### 7.2 Order

Tornado Warning, Extreme Wind Warning, Flash Flood Warning with catastrophic damage tag,
Severe Thunderstorm Warning with a tornado tag, Flash Flood Warning, Severe Thunderstorm
Warning, then other warnings, watches, advisories, statements.

On the alerts list, rows sort *here* first; then by that rank across every other placement, so a
Tornado Warning 8 km away sits above a Heat Advisory whose outlines are still loading; then
*checking* and *unplaced* before *near*; then soonest expiry. Recently expired rows sort last.

### 7.3 The banner

**One strip, always the same height** (§3.2 Q7). It is above the weather, below the refresh
caption, and it is the only thing about alerts on the page.

- Only `.here` earns it: an alert whose outline has not loaded, or one that names no area at all,
  is never read as covering the place. Those are on the alerts list, where they can be read rather
  than reacted to.
- The one it names is the most important covering the place: live before recently expired, then
  the §7.2 rank, then the soonest expiry (`WeatherWarningBanner`).
- It carries the event's colour and icon, its name, and when it applies (§3.1 U-49): "until
  9:41 PM · 40 min left" ending within 12 hours, "until Fri 7:00 PM" ending later, "from Wed
  7:00 PM until Fri 7:00 PM" not started yet — or, for an upgrade whose replacement never came or
  one that has just expired, what became of it instead.
- Any others covering the place are "+2 more" at the trailing edge, on the same line.
- Tapping it opens the alert's detail when it is the only one covering the place, and the alerts
  list (§12) when there are others: its first section, "Here", is exactly the alerts the strip
  counted (§3.1 U-50).

There is no card, no fold and no row cap: the strip is one line whatever the weather. The card of
the 14 September cut grew with the storm and moved everything under it, which is what Q7 refused.

### 7.4 The status line

**On Now and on Map** (§3.3, §23). Now shows the line in its alerts row when no alert covers the place;
under an alert that does, only the lines named below the table stay. Map shows the line above the list,
with the action beside it. `WeatherCopy.alertStatus` returns nothing for `.clear` and `.noneHere`: on those two Now
says "No alerts here as of 8:02 PM" with the check mark and Map's title says "No alerts in Austin". The
radio page has its own sentence, about its own radio (§24).

Evaluated in this order; the first that applies wins.

| Condition | Line | Action |
|---|---|---|
| No place | "Choose a place to see which alerts cover it" | — |
| Place out of coverage | "Dallas is outside WX-AUS's area, so alerts there are unknown." | — |
| No digest from any covering bot | "This phone hasn't received WX-AUS's alert list yet, so it can't tell whether any alerts are active. The list comes every 3 hours." | Ask for alerts |
| Feed never received (`feed_health` 255) | "WX-AUS hasn't received anything from the Weather Service. New alerts may not reach you." | — |
| Your radio not connected | "Your radio isn't connected. Last alert list as of 11:02 PM." | Connect caption |
| Listed alert that never arrived and still counts, on a covering bot | "WX-AUS lists an alert this phone didn't get: Tornado Warning. It may cover this place." | Ask for that alert |
| The count shows a lost alert, on a covering bot | "This phone missed an alert message from WX-AUS." | Ask for alerts |
| Digest built more than 3 h 15 min ago, or before this radio session started | "Last alert list as of 8:02 PM." | Ask for alerts |
| Something else missed on a covering bot; every loss came after its list, the list is current, no alert is here or still being placed, and no caution below would show | "No alerts here as of 8:02 PM", and small under it "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert." | Ask, from the state of the bot the line names, and to that bot |
| The same, but a caution below would show, an alert is here or still being placed, or that list is old while another radio's is current | "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert." | The same |
| The same, but a loss may be older than the list; or an unfinished upgrade; or a listed alert only another radio delivered | "Some alerts may be missing" | The same |
| Last-known location | "Your location is 3 h old." | Update location |
| No multi-station batch from any bot in 24 h | "WX-AUS hasn't sent its station report yet, so the area it covers isn't known. It comes about every hour." | — |
| Every bot that could answer has stated its offices, none cut, none carrying the place's | "WX-AUS may not carry alerts for Bell County (NWS Fort Worth)." | — |
| Alerts here/near/checking/unplaced | (rows speak) | — |
| Home office quiet (`feed_health` above 60) | "WX-AUS hasn't had anything from its home Weather Service office for 5 h. That's normal on a quiet night, but its feed could also be down." | — |
| Alerts only elsewhere, or nothing anywhere | (nothing) | — |

**The first 30 seconds** of a loss after a current list show "No alerts here as of 8:02 PM" alone, without
the check mark and with no action. Where a caution below would show, or an alert is here or still being
placed, that shows instead. Where neither would be true the caution shows at once, and an "unknown before
this" (§3.4) never waits.

**Under an alert that covers the place** Now keeps the listed-alert and the lost-alert lines. Something
else missed is left to the last row, unless the line names another radio than the page's: that row speaks
only for its own, so the line shows too.

**The shield** on Now has a check mark for `.clear`, for `.noneHere`, and for `.rowsSpeak` when the only
alerts are near the place or elsewhere. Every other line has an exclamation mark. A tap on the row opens
Map and sends nothing.

**Which radio.** Only a covering bot counts, or every bot when none is known to cover the place. It must
have been heard live in the last 3 hours, or be the one whose current list the page rests on. The line
names it, takes its time from that bot's list, and asks it; "Some alerts may be missing" has no room for a
name. One radio never vouches for another.

A listed warning counts until the radio is heard after its end time. What ends a loss is in §3.4.

The **radio row** (§10) carries the caution on every place page, whatever the line says: an old or
missing alert list, or anything missed and unexplained, turns that row orange, from the first second.

## 8. The temperature block

A temperature on the page is a claim about the weather *here*, so it is shown only for a reading
good enough to make it. **Good** is:

> the nearest reading the phone holds is within **`WeatherConditions.goodReadingKilometres`
> = 25 km** of the place, and is not too old to show: no more than
> **`MeshWXPresentation.observationShownForMinutes` = 12 hours**.

A reading over two hours old is **stale** and is still shown, with its age (§3.1 U-62, owner
decision 2026-10-16): "No current conditions" while the phone held a reading from five hours ago
told the reader less than the phone knew. Past 12 hours it is too old (`isTooOld`) and the page
asks instead. The reading weighed is `WeatherPrimaryStation.pick`'s, which takes a fresh one
first and then a stale one young enough to show before a nearer one too old to, so a station
silent for a day does not hide one a little further off that reported five hours ago.

From 25 km out to **`WeatherConditions.labelledReadingKilometres` = 40 km** a reading no more
than 12 hours old is still shown, **attributed to its station** — "Nearest report: San Marcos,
26 km away" above the number — and never as the town's own (§3.1 U-2a). Past 40 km nothing is
shown and nothing asked.

**This is the tunable** (§3.2 Q11). Readings still reach 80 km
(`WeatherPrimaryStation.maxDistanceKilometres`) for the **stations list**. Twenty-five kilometres
is the distance at which the app is willing to print one number and call it the temperature here.
Lowering it shows the ask more often; raising it back to 80 puts the 14 September screen's
"Nearest report · 40 km NW" behaviour back.

**A Places row obeys the same rule** (`WeatherConditions.isShowable(kilometres:isTooOld:)`, §3.1
U-2, U-2a and U-62), and names the station when the page does: "79° Cloudy · San Marcos".
The row used to reach 80 km and show whatever it found, stale or not, so Places read "86° Partly
cloudy · 3 h old" beside a page that said "No current conditions" — the list and the page
contradicting each other about the same town, one tap apart. A row with no good reading shows "—".
This narrowed §3.2 Q9's "dimmed with 3 h when stale": a row is a hint, but a hint that contradicts
the page it opens is worse than no hint. Since U-62 a stale reading up to 12 hours old is shown on
both, the row dimmed with its age ("86° Cloudy · 5 h old") and the page with its age on the foot
line, so the two agree again; past 12 hours both give it up together.

`WeatherConditions.make` decides, from the primary station and the nearest bundled station:

| Case | The page |
|---|---|
| A good reading | A hero on the canvas, centred, no card (§3.1.2 V-1): the temperature at 80 pt thin, then the sky icon (night variant after sunset hours) and condition word, then today's "High 92° · Low 71°" from the forecast held, then "Feels like 91° · Wind SSE 12 · Humidity 59%" in footnote. All observation fields from that one station. A stale reading (2 to 12 hours old) is the same hero, its foot line ending with its age in orange (§3.1 U-62) |
| 25 to 40 km, no more than 12 hours old | The same hero, led by "Nearest report: San Marcos, 26 km away" in subheadline above the number; the foot line says "As of 6:56 AM ›" only, or "As of 6:56 AM · 5 h old ›" in orange when stale. When a nearer bundled station exists, Update asks for it by code while the page keeps what it holds |
| Held, but over 12 hours old, or beyond 40 km with a nearer station to ask | **No temperature at all**: the block is the statement "No current conditions for Llano. Pull down to ask WX-AUS for KAQO." |
| Nothing in reach, a bundled station within 40 km | The same ask, naming that station |
| Nothing within 40 km worth asking | "No weather station near Dallas. Nearest: Temple, 190 km." Update asks for no reading |
| Nothing ever received | "No current conditions yet. WX-AUS broadcasts them every hour." |

The station the ask names is **the station Update would send for**, always: near-but-too-old asks
about that same station, too-far asks about the nearest bundled one — and `WeatherUpdatePlan`
makes the same choice (§11.1), so the sentence on the page and the packet on the air can never
name different stations. With a `requestBlock` the sentence **stops offering the pull** and names
the station only (§3.1 U-6): telling someone to pull while a disconnected radio makes the gesture
inert is the app describing a screen it does not have.

**A page that would say no to everything says it once** (`WeatherEmptyPlace`, §3.1 U-13). When
there is no good reading *and* no forecast for the place's point, the temperature block and the
forecast are replaced by one card: "No weather for Llano yet.", what is nearest ("Nearest station
KAQO, 18 km · nearest forecast point Burnet Airport, 43 km"), and the one thing to do about it —
pull or Update, the reason nothing can be asked, or that there is nothing in reach to ask for. The
25 km rule that produces all three refusals is unchanged; this is how it reads, not what it
decides.

**The one line under it** (§3.2 Q5): "Camp Mabry · 6 km · as of 8:24 PM" — the station, how far it
is, the reading's own time on the bot's clock. Tapping it opens the station's screen. Since the
bot's revision 5 each reading carries when *that station* reported (the batch's `ts` less the
station's age), so "as of" is per station and true of the number above it. A stale reading's line
ends with its age, in the orange the stations list uses for stale: "Camp Mabry · 6 km · as of
2:24 PM · 5 h old" (§3.1 U-62). The clock time alone reads as recent at a glance; the age cannot.
A stale answer to `>o` from the bot is a batch of one dated by the report's own time, so its age
is exact. Nothing else about provenance is on the page: which radio carried it is said once, by
the radio row.

**The out-of-area line** (§3.2 Q14): on a verdict of `.outside` (§6), one quiet line under the
block — "Warnings aren't pushed here — pull to check." The app never says "no alerts for Dallas",
which it cannot know; it says what is not pushed, and what to do about it.

## 9. Forecast

- Point: the nearest bundled forecast point to the place, within 115 km. That reach is the 99th
  percentile of every bundled place's distance to its nearest point (median 23 km, p95 68 km);
  about 1% of places lie beyond it, mostly in New Mexico, Utah, Idaho and western Alaska. A held
  forecast for a different point within 10 km of the place is used instead, and says so ("from
  Austin Camp Mabry, 4 km").
- **The bundle is not the authority on what the bot holds** (spec §14.2, `>f <lat>,<lon>`; §3.1 U-38).
  A place with no bundled point in reach is asked about **by coordinate**, `>f <lat>,<lon>`, and
  the answer comes back for the nearest point the *bot* holds a forecast for. A held answer whose
  asked coordinate is within 25 km of the place is that place's forecast, and the card labels it
  "Forecast point chosen by WX-AUS" — the point has no index this bundle can name, which is the
  whole reason the ask exists.
- Shape from the data (`MeshWXForecastLayout`): **days** (what the bot sends, spec §7 revision 3:
  even `first`, entry `i` dated the issue date plus `first / 2 + i`, and a day missing one
  temperature at the window's edge is still a day) → one row per day with high/low;
  **periods** → day and night paired into one row, flags merged (thunder, wintry, windy, fog
  from either half), the higher rain chance with its half ("70% tonight"); **mixed** → one row
  per entry, labelled by its period id, every temperature shown.
- Rows are labelled against *now* (Today, Tonight, Tomorrow, weekday); rows that have ended
  are dropped.
- **Label "FORECAST · ISSUED 4:02 PM" inside the card, and its last line "Austin Camp Mabry · 6 km"** (§3.1.2 V-3) — the point it is a forecast
  *for*, how far that point is from the place, and its age (§3.2 Q5, §3.1 U-9). A forecast is for a
  point, and two towns twenty kilometres apart share one: Round Rock and Austin showed the same
  seven rows with nothing on either page to say they were one Camp Mabry forecast rather than two
  that happened to agree. The empty state has always named the point it would ask for; the filled
  one names the point it got. The place itself is named by the title bar, not repeated here; a
  forecast older than 12 h reads "issued 14 h ago", which is what a pull plans for. A forecast this
  phone never asked for adds "· heard on #meshwx" (§3.1 U-14) — the wire does not say who asked,
  but the phone knows what *it* asked, on that last line.
- Nothing held for the place's point: "No forecast for Austin yet."; when the point is more than
  10 km away, "The nearest forecast point is Midland, 60 km." **There is no "No forecast point
  near X" state**, and no state with nothing to ask for: a place with a coordinate can always be
  asked about, so a card with no bundled point to name says only that there is no forecast yet and
  the page's Update sends the ask (§3.1 U-38). The card carries no button of its own — Update is
  right there, and a second ask beside it is the pattern O-4 took out.

## 10. The radio row, and banners

> The row now says whether the weather radio is working (§24), and orange means what the page it opens
> says is wrong. The banners below are unchanged.

The **last row on every page**, and the way to the radio page (§3.2 Q10):

```
WX-AUS · heard 2 min ago · alerts as of 8:02 PM                                    ›
```

- "Heard" counts live traffic only; with nothing heard live this session it reads "not heard yet".
- The alert list's own build time, on the bot's clock; with none held, "no alert list yet". The
  row never leaves the list out — it is the only thing on the page that mentions it, so saying
  nothing would be saying nothing at all.
- **Orange** when the list is old (past its 3 h 15 min cadence) or missing, or when this phone
  missed something from the radio: a number missing and unexplained, an alert lost by the count, a
  warning the list named that never arrived (until the radio is heard after its end time), or an
  unfinished upgrade (`WeatherRadioRow.needsAttention`). It turns orange at once, without the 30
  seconds of §7.4, and stays orange when an alert already covers the place.
  Nothing else on the page changes colour with the data, so orange here reads as the one thing
  worth opening.

There is no ⓘ, no place control and no header: the title bar names the place, Places and Update
are in the tool's bottom bar (§4), and this row is the way to everything about the radio. **It
pushes**, like every other row on the page (§3.1 U-11); it used to present a sheet, so one list of
rows had two navigation grammars and two ways back.

Banners, at most one, above the weather, for the cases where the radio itself blocks everything:

| Condition | Banner |
|---|---|
| Firmware below v1.15 | "Your radio has firmware 1.14. Weather needs MeshCore 1.15 or newer." |
| Channel sync finished, no slot holds the `#meshwx` secret, and no weather datagram this session | "#meshwx isn't set up on your radio." + Add channel (`.alert` confirmation; after dismissal the chosen slot is read back from the radio and written only if empty) |
| No weather bot known and nothing heard | "No weather radio heard yet. They appear as nodes named like WX-AUS." |

Your radio not being connected is said in place of the Update button and by the alerts list's
status line, never by a banner. A bot heard on the channel without an advert is named "Weather
radio 041D" — the name is in the advert, and nothing else carries it — and **can** be asked: a
request is a datagram that names the bot by the two bytes every one of its own packets carries
(spec §11, §3.1 U-48). Only the DM fallback needs the whole key an advert brings, so "Can't ask
until it announces itself" is said just when this radio's ability to send a datagram is still
unknown, and the About and radio rows go on saying the bot has not announced itself.

## 11. Requests

### 11.1 Update, and the pull

**Two gestures, one planner** (§3.2 Q6). Pulling the list down and tapping **Update** in the
tool's bottom bar (§4) run the same `WeatherUpdatePlan` and send the same packets;
`WeatherToolModel.refresh()` is the awaited version of `update(_:)`, so the pull's own spinner
lasts exactly as long as the run.

**Every request is flooded on the channel** (§3.1.2 V-7, spec §11, docs/MESHWX.md "Requests").
What the planner decides to ask for goes out as a Request datagram on `#meshwx`, which needs no
stored route to the bot: one send, the same bytes once more if nothing has answered in 10
seconds, and never a third. A radio too old for that — or one with no `#meshwx` slot — sends the
DM of spec §14.1 instead, with its three-send ladder; the fallback is silent and nothing on the screen
says which path a request took. Either way the answer comes back on the channel, to everyone.

The plan is named before it is sent, in the status line under the weather (§3.1.2 V-5), and
the button's `accessibilityValue` repeats it: "Asking WX-AUS for: alert list,
readings". When the alerts step asks for one warning or for an area, the caption names that in place
of the list: "Tornado Warning", "Alerts for Travis County". The 15 September cut refused a gesture on
the grounds that "a button can say what it will ask for, a gesture cannot" (§3.1 O-4); the caption is
how the gesture says it.

`WeatherUpdatePlan` reads the plan off the state the phone holds:

| Item | Asked for when | What is sent |
|---|---|---|
| alerts | no list is held; the list was built more than 3 h 15 min ago; or a number is missing and unexplained, the count shows a lost alert, a warning the list named never arrived (until the radio is heard after its end time), or an upgrade is unfinished; from the first second | `>d`, or the missed-messages request of §7.4 (`>w <identity>` by priority, `>w <county>` under an upgrade) |
| alerts outside the bot's area | the evidence puts the place **outside** — a complete statement, or a footprint from a bot that has stated none (§6). `.unknown` never fires it | `>w <zone>` then `>w <county>` for the place's own codes — the bot serves place-named requests nationwide |
| readings | read off `WeatherConditions` (§8, §3.1 U-2a): a nearer station than the one shown or held, within 40 km; or the reading was read more than 70 minutes ago (an hourly batch plus ten); or none is held. Nothing when no station within 40 km could answer with something the page would show | `>o <ICAO>` for the station the page named — and since spec revision 8, when that station has nothing fresh, the bot answers with the nearest one within 40 km that does, which settles the request (Dayton: Wright-Patterson never reports, Dayton International does), and since 2026-10-17, with nothing fresh within 40 km, the newest report up to 12 hours old, which the page shows with its age (§3.1 U-62); bare `>o` when a stale station is in the bot's **newest** batch; bare `>o` when nothing at all is held, which brings the whole batch for one packet |
| forecast | none is held for the place's point, or it was issued more than 12 h ago | `>f <point>` |
| what it covers | the bot has been heard, has stated no coverage, and has not been asked on this visit | `>cov`, sent last |

**A pull that can send nothing says so** (§3.1 U-6). With a `requestBlock` the gesture cannot
reach the radio, and a gesture that silently does nothing reads as a broken screen: the reason
appears in a capsule over the foot of the page for four seconds with a warning haptic, and the empty state above stops
offering the pull.

Nothing is planned for anything the channel delivered in the last five minutes; that reads
"WX-AUS answered in the last 5 minutes", which is not a claim that it is current. An alert
request is never held back by that rule while anything is unexplained (§3.1 R-3). With nothing to ask
for, the button is disabled and the caption says "Everything is current · WX-AUS 4:25 PM" — the time is
the **oldest** of the things checked, so the sentence is true as of it, and the pull sends nothing. The steps go out five seconds apart,
the spacing the service enforces; a step refused inside the window waits it out once rather than
being dropped. Progress shows in the caption, and in the bottom bar on a screen whose control does
not speak for it.

**Every pushed screen asks from the bottom bar** (§3.1 U-51), in Update's trailing slot: the alert map and its full map ("Ask for the map"), the
alerts list (the status line's ask, else the next missing warning's), an alert ("Ask
for full text"), a product screen ("Ask for latest"), and a station, whose Update moved there from
the list. What the tap is doing is said **beside the answer**, in `WeatherAskStatusRow`: the
status while it is on the air and for five minutes after, the blocking reason
when nothing can be asked. When the answer's row is scrolled out of view, a capsule over the bar
carries the same status with **Show ↑**, which scrolls back to it; it steps down once the answer
has been seen or eight seconds after it arrived. Inline buttons are left only for the second ask
on a screen — missing parts, METAR and TAF, an area's own ask — and for the radar card on a place
page, whose bar is the page's own. The Map's panel asks inline as well; the radar's ask is in the
panel's header (§18.2, U-71).

**"Everyone listening on #meshwx gets the answer"** is said once, on the radio page, in
*How it works* — where the whole of how asking works is explained. It also sits beside each
screen's ask, in its status row, because that is where airtime is actually spent.
It is no longer repeated per card on the place page, which had three copies of it.

### 11.2 Status

- Labels: "Update", "Ask for latest", "Ask for full text", "Ask for METAR (conditions)",
  "Ask for TAF (forecast)", and "Ask for Tornado Warning" for one warning by identity.
- Status is keyed by the request, so any button for it shows it, and a bar at the bottom of the
  screen shows it when the sender is not on screen. A request's path — flooded datagram or the
  DM fallback (§11.1) — is never named: the user asked a bot a question, and how it went out is
  not their problem. Only the shape differs underneath, two sends over 20 s against three over
  45 s; the copy is one line either way and is settled separately from this document:
  - pending: "Asking WX-AUS…"; the one resend: "Asking again…"; on the DM ladder,
    the flood after the route is forgotten (docs/MESHWX.md, "Requests"): "Asking again by flood…"
  - answered: "WX-AUS answered at 1:32 AM", with "· nothing new" when nothing it carried changed;
    a forecast or readings answer with nothing newer than what is shown: "No newer forecast from
    WX-AUS" / "No newer readings from WX-AUS". A complete text reply this phone owns, under 5 min
    old, replaces its button with "WX-AUS answered at 1:32 AM".
  - already received live in the last 5 min: "Received 40 s ago · list as of 3:02 PM". Airtime
    etiquette only: the bot keeps no cache and would rebuild the answer. A slot is filled only by
    a message the reducer applied and that was heard live (not drained from the radio's queue).
  - timed out, bot silent: "No answer at 11:26 PM. WX-AUS may be out of range or busy."
  - timed out, bot heard: "WX-AUS was heard but didn't answer at 11:26 PM. It may be busy."
  - timed out, the radio confirmed the bot's radio received the request: "WX-AUS received the
    request, but no answer reached this phone by 11:26 PM. It may be busy, or its answer was lost."
    Only ever a DM: a datagram has no acknowledgement — the answer is the acknowledgement — so a
    flooded request times out as "silent" or "heard", never as "received".
  - not available: "WX-AUS has no data for that yet" / "…didn't recognise that place" /
    "…can't do that" / "…had an error" / "…is busy, try again in a few minutes"
  - your radio refused the send: "Your radio couldn't send this at 11:26 PM."
  - rate limited: "Wait a few seconds between requests"
  - Outcomes persist until the next tap on that button or 5 minutes.
- Other buttons while a request is pending: disabled, "Waiting for another answer…".
- Offline: "Connect your radio to ask WX-AUS" in place of the button.
- Bot not heard live for 90 min: caption "WX-AUS not heard since 8:02 PM — it may not answer".

## 12. The other screens

Four drill-ins from a place page, and what the radio page holds (§3.2 Q3, Q8).

- **Alert detail** (from the banner, from the alerts list, or from a tapped notification): map
  (location layer only when authorized; beside the details only when the column is at least 700 pt
  wide; the place is a neutral location-fix dot, never the pink dropped pin — on a map whose whole
  subject is warning polygons in red and orange, a hot-pink marker for *you* reads as one more
  warning, §3.1 U-17), "Covers Austin" / "Doesn't cover Austin (25 km N)" / "Not sure it covers Austin", the
  until-time, then **"issued 1:29 PM"** — when NWS issued the product, which the wire has carried
  since the bot's revision 5, so a radio out of range for three hours still says when the warning
  was issued rather than when this phone happened to hear it. "received 1:28 AM" is the fallback,
  for a bot older than revision 5 and for an issue time the wire had to saturate, which is a
  ceiling rather than a time (spec §3). Then the office, "Ask for full text" above Details (tags)
  and Areas ("County" / "Forecast zone"). An alert no longer held reads "No longer held by this
  phone", with no reason claimed; the narrative shows only when it answered this phone's request
  for this identity.
- **Station** (from the line under the temperature, or from a Places search by airport code): the
  station's own name as the headline, its code and state, then **one** distance line — its true
  distance **from the page this screen was opened on**, named: "under 1 km N from Austin, TX"
  (§3.1 U-8) — and which message the reading arrived in, "in WX-AUS's 9:40 AM report". Each fact
  once: the name and the distance used to be printed three times between the headline, the source
  line and that line. Then **Update** in the same position as the bar's, the readings the report carried under "as of 1:13 AM" — that station's own report
  time, not the batch's — and "Airport reports (coded)" with "Ask for METAR (conditions)" and
  "Ask for TAF (forecast)"; a report shows "received 11:02 PM". A station the bot's hourly batch
  does not carry says why it is old: "Answered on request, not in the hourly batch". A station
  nothing has ever arrived for still has a screen, reading "No reading from this station yet."
- **Weather Service text reports**: five rows on the place page, each opening its product
  directly — Forecast discussion, Hazardous weather outlook, Storm reports, Rainfall totals, Space
  weather. **One attribution rule for all five** (§3.1 U-15): the blurb says what the product *is*
  and nothing about where a copy came from, and the header directly above the text attributes it,
  read off the reply actually on screen — the area when the request names one ("NWS San Juan",
  "Texas"), then "heard on #meshwx · area unknown" for one nobody here asked for, then the radio
  that sent it and when it arrived. The blurbs used to attribute in two different currencies on
  adjacent rows — the discussion named a Weather Service office, the outlook named the radio — and
  the discussion's office was **the page's**, so a Fort Worth discussion overheard on an Austin
  page sat under "NWS Austin/San Antonio". A blurb cannot describe a text it has not seen. Each
  product screen shows the latest text that answered this phone's request, or labels one nobody
  here asked for;
  missing-part markers; Ask for latest; texts show "received 11:02 PM", never "as of". Storm
  reports and rainfall are asked for by state, so the state row is on their own screens — the index
  screen that used to hold it was a card that opened a page of cards.
- **Places** (the tool's only sheet, from the bottom bar; `.searchable`, prompt "Town, ZIP or
  airport code"). **One button, "Done"** (§3.1 U-10): "Cancel" implied a commit step that does not
  exist — every change here is already saved — and the filled blue "Edit" capsule beside it was the
  loudest element in the whole tool, for a mode that is no longer needed. In order: *My location*,
  with its label and the reading the phone holds for it; *Saved places*, each with its distance,
  its **reading** — "86° Mostly cloudy" by the page's own rule, "—" when nothing good is held
  (§3.2 Q9 as narrowed by §3.1 U-2) — a **bell** (§16), a **swipe to Remove** and a **drag to
  reorder**, both with no mode to enter; then the search's results — town rows with state and
  distance; a 5-digit ZIP or ZIP+4 instead shows one row, "Austin, TX 78701" with its distance, or
  "ZIP code 20500 isn't known"; a search that matches nothing reads "No matching place", the field
  taking three kinds of thing; weather stations whose airport code starts with a three- or
  four-character query (up to five, nearest first), and **picking one opens that station's screen
  and nothing else** — no page, no saved place, no move of the pager (§3.1 U-3). Last, quietly,
  *Heard on #meshwx*: forecast points held that this phone did not request, received in the last
  24 h. "This phone can't tell who asked" is **not** repeated here; it is said once, on the radio
  page under *How it works*.

  **Distances are the user's own** (§3.1 U-8): the list and its search measure from the phone's
  fix, whatever page the pager is on. Opening Places from the San Juan page used to measure from
  San Juan, so an Austin user reading a list of Texas towns was told Llano was 3,559 km away. Only
  with no fix at all do they fall back to the page on screen, and then the section says so —
  "Distances from San Juan".

  Picking anything sends nothing. Picking a place the list already holds shows its page and leaves
  it exactly where it is in the order (§3.1 U-4).
- **The radio page** (replaced by §24; what follows is where its parts came from) (**pushed** from the radio row; `WeatherRadioView`): one screen for the radio
  and the channel, titled with the radio's own name, holding everything the place page gave up
  (Q8). In order (§3.1 U-16): *How it works* · *What it covers* · *Your requests* · *Weather
  stations* · *Alerts in its area* · *Alert notifications* · *Cached from the channel* · the
  channel · the radios · *Clear*.
  - **How it works** in four plain lines — your request goes out as a private message to the
    weather radio, its answer is broadcast on `#meshwx`, every phone listening keeps it, asking
    costs airtime everyone shares. This is where "answers are public" is said (§11.1).
  - **Alerts in WX-AUS's area**, with a count, opening the alerts list: a non-interactive map
    header that opens the full map on tap; sections Here, Can't place yet, Near, Elsewhere; the
    §7.4 status line; and "Missing from this phone" with "Listed, not received" rows for the source
    bot's missing warnings and one button naming the one it asks for. A row the bot said it lacks
    reads "Listed, but WX-AUS didn't have it when asked" and is passed over.
  - **Weather stations**, naming every row it will show ("19 weather stations, 14 in WX-AUS's
    area"): the station the page is showing first, then by distance from the place, in two sections
    named for where the reading came from — "From the hourly report" and "From answers on the
    channel" — never for who asked, which the phone does not record. Each row carries that
    station's own "as of".
  - **Alert notifications** (§16.6), with how many places are watched.
  - **What it covers**, from the bot's own statement and nothing weaker (spec §10): the stated
    circle, how many forecast zones, the Weather Service offices, the hourly station cap — a list
    the bot had to cut reads "and more it didn't list", never a denial — with the receipt time,
    since the statement carries none of its own. Having said nothing is not having said "nothing":
    "WX-AUS hasn't said what it covers yet." with **Ask what it covers**.
  - **Your requests**: this phone's own, newest first, each with when it went out and how it
    ended. Persisted, at most 40 rows and a week, and only what actually went on the air. The page
    lists the **newest three** and an "All requests (27) ›" row that pushes the rest (§3.1 U-39):
    forty rows of a ledger in the middle of a page of one-row sections put everything under it
    below the fold. A scoped alert map names its states in the row ("Alert map · Oklahoma and
    Texas"), a `>part` names what it is filling in ("Missing parts of Alert map") and a `>f
    <lat>,<lon>` names the coordinate that was asked about, because the log is where somebody
    works out what those packets were spent on.
  - **Weather radios** as inline rows with checkmarks, "Choose automatically" only with two or
    more; `#meshwx` slot, last weather message and **Channel traffic ›**; **Cached from the
    channel (37) ›**; "Clear received weather".
- **Channel traffic** (`WeatherTrafficView`), from the `#meshwx` card and nowhere else (§3.1
  U-40). The owner's sixth ask: *a way to see all the GRP_DATA traffic on a channel like we do a
  chat.* So it is the **wire, not the model**: every datagram that reached the weather slot is
  there — decodable or not, duplicate or not, live or drained from the radio's queue — and so is
  every Request datagram this phone put on the air. A ring of 300, persisted beside the weather
  state (`WeatherTrafficLog`), which is a window on the channel and deliberately not a record of
  one.
  - A chat timeline, oldest at the top: received bubbles leading under the radio's name, this
    phone's requests trailing, the sender's name shown only when it changes. It opens scrolled to
    the newest and follows new arrivals **unless the reader has scrolled up**.
  - Each bubble is the summary's title and then the facts the packet actually carries —
    "Observations · 13 stations", "Alert map · part 3 of 7 · 38 areas · the whole country",
    "Request from 0A1B2C · `>o KAUS`", "Not available · f · unknown location" — over "159 B · seq
    212 · SNR 12 dB · 2 hops · 1:35 PM", with "from the radio's queue" when it was a backlog drain
    and "duplicate" when the reducer took it for a copy. Those last two are the reason the screen
    exists: everywhere else in the app, "nothing arrived" and "eight packets arrived and every one
    of them was a copy" look exactly the same.
  - A tap pushes one datagram: its own facts as rows (time, sender, size, sequence, signal, hops,
    channel slot, message type, data type), what the decoded message says, and the payload as hex
    in a monospaced, selectable, wrapping block. The summary is **decoded again from the stored
    bytes** rather than read off the entry's header fields, so a row can only ever say what is in
    the packet; bytes this build cannot read say exactly that and claim nothing else.
  - **Clear** (confirmed) empties the log. Nothing else depends on it and the weather the phone
    has stored is not touched. Nothing on this screen spends airtime: there is no ask on it at all.
- **Cached from the channel** (`WeatherCachedView`), from the radio page and nowhere else: what the
  phone is holding from the channel, in two views of one pile chosen with a segmented control
  (§3.1 U-16).
  - **By kind**: grouped with counts — station readings, forecasts, airport reports, warning
    narratives, and warnings for places elsewhere. Each row names the thing, its content time and
    when it arrived, and opens the screen that shows it in full where there is one.
  - **Newest first**: what *Heard on #meshwx* used to be, as a section of the radio page above two
    other counts of the same pile. What the channel carried in the last 24 h, at most 30 rows,
    scheduled broadcasts and answers in one list and not told apart. An hourly batch is one row
    however many different times its stations reported, keyed by the batch's own time
    (`WeatherChannelHistory`): per-station times would otherwise turn one message into fourteen
    rows. Each row carries the content's own time where the message has one and the receipt time
    always, under "This phone can't tell who asked."


### 12.1 Where the data came from, and a reply cut for the air

Since revision 7 every message that carries weather says where the bot got it (spec §2.2, the
flags nibble's bits 3-2): off its own GOES dish, from NOAA over the internet, or both. The app
says it in one quiet line in the footnote voice — "Via GOES satellite", "Via internet",
"Via GOES and internet" — never a badge and never a colour, because it is provenance and not
a warning. It sits under the text on a **product screen**, under the point line on the
**forecast** card, and under the issuing office on **alert detail**.

A radio that has not said shows **nothing at all**. There is no fourth phrase for "didn't say", so
a page fed by a bot older than revision 7 reads exactly as it did. A Cancel never carries it — the
whole of that message's nibble is the reason the warning ended (spec §4) — so nothing is ever
inferred from one.

A text reply the bot had to cut adds a second clause on the same line, joined with a middot: "The
for radio." That is a different claim from the missing-part marker in the body.
A marker is a chunk the air ate and Ask for latest may fill it; this is the whole reply that radio
will ever send for that request, and the bot now cuts at a sentence boundary rather than mid-word,
so the text ends where a sentence does.

## 13. Engineering

- **Strings**: every new key goes into `Weather.strings` for all 11 locales; regenerate
  `L10n.swift`; the web client converts with `tools/strings-to-json.mjs`. English is
  matter-of-fact, with no em dashes and no exclamation marks, and both clients use the same words.
  Ages, packet costs, distances and compass points reuse the existing keys and formatters. Counts
  take `%lld` in the iOS table.
- **Lifetime**: the model is held for the tool visit outside the view, so it survives pushes and
  the compact/regular shell swap, and is not detached on `onDisappear`. The page the pager is on
  is held there too (`selectedPageID`), so the visit comes back to the place it was looking at;
  `attach` is idempotent under `.task(id: servicesVersion)`; its tasks live in a holder that
  cancels them on deinit.
- **Snapshot, per page**: a page's views read one `WeatherScreenSnapshot`, rebuilt off the main
  actor on a service event, place change, bot change, location sample change, geometry load, or
  scene activation. A 30 s tick rebuilds with a fresh clock from cached inputs (contacts,
  channels, offline state, place facts), and does not run while the scene is inactive.

  The tool is a pager of places, so **one snapshot is not enough**: with one of them, every
  screen reached from a page shows whichever page was built last (§3.1 P-1). A build is asked for
  a page and belongs to it for good — `WeatherBuildRequest.pageID` goes in, and a
  `WeatherPageKey { pageID, place }` is stamped into both the `WeatherScreenSnapshot` and the
  `WeatherScreenContext` that come out. Truth travels with the value; there is no separate "which
  page is this" flag to read at the wrong moment.

  The model keeps a `[pageID: WeatherPageBuild]` cache — the page on screen and the two a swipe
  can reach, evicted beyond that — and builds the neighbours at idle priority, refreshing one
  older than 15 s, so a swipe lands on a page rather than on a spinner. `WeatherPlaceFacts` are
  cached per page and kept for every page: they are the 35,000-place label lookup, the area codes,
  the nearest station and the state code, and they are what makes swiping back free.

- **`WeatherPageScreen`**: the build for one page plus the model, and what every drill-in takes
  instead of the model — `WeatherReportProductView(screen:product:)`,
  `WeatherStationsView(screen:)`, `WeatherStationDetailView(screen:index:)`,
  `WeatherAlertDetailView(screen:identity:)`, `WeatherAlertsListView(screen:)`,
  `WeatherRadioView(screen:)`, `WeatherCachedView(screen:)`, `WeatherAskButton(screen:…)`,
  `WeatherUpdateControl(screen:plan:)`. It reads the page's build back by id while the model
  holds it, so an answer arriving with a detail screen open shows on it, and falls back to the
  build it was opened with once that page has been evicted from under it. `model.snapshot` and
  `model.context` remain, defined as *the page the pager is on*, for the screens that are about
  the visit rather than about a place: Places, the notifications screen, the pending bar.

- **Per page, not per visit**: Update and the pull plan from `model.plan(for: pageID)` (empty, so
  disabled, until that page has a build); `WeatherUpdateRuns` keys the spinner and the status
  caption to the page that started the run and allows one run at a time, so a pull and a tap can
  never overlap and the loser's cleanup cannot put the winner's spinner out. The storm-reports
  and rainfall state is `reportState(for: pageID)`. Text reports are chosen by
  `WeatherReportSelection`, which matches the reply's own `assembly.request` — office and state —
  and only ever falls back to the subject for a reply nobody here asked for, labelled as answered
  for an unknown area.

- **A push carries its page**: `WeatherStationTarget` and `WeatherAlertTarget` name the page a
  station or an alert was asked for from, the pager's one `navigationDestination` builds the
  destination from `model.screen(for: push.pageID)`, and nothing reads "the page the pager is on"
  to decide what a pushed screen is about (§3.1 U-18). A tapped notification selects its page and
  names its alert in the same turn, so a destination that asked the pager could be built against
  the page being left, and "Covers Austin" would then be about Round Rock.
- **A page can never vanish under the pager**: every write to the saved list goes through one
  place that resolves `selectedPageID` through `WeatherPages.selection` and **writes it back**;
  `WeatherSavedPlaces.setting(watched:)` trims nothing, because a bell adds no row. A tapped
  notification's `placeID` selects that place's page before the alert is pushed
  (`WeatherPages.pageID(forWatchedPlaceID:)`), and the pager has one enum-driven
  `navigationDestination(item:)` rather than two `isPresented` destinations that could both be
  true.
- **Tables and geometry**: warmed off the main actor; GeoJSON loaded only when an area-based
  alert is held, once, shared.
- **Location**: a value struct projected from `LocationService`; `onChange` on it, never on a
  `CLLocation`; the map's location layer gated on authorization; no automatic permission prompt.
- **Presentation**: `.alert` for confirmations; sheets for picker and About; destination-closure
  navigation links; no menus that tear down their host.
- **Accessibility**: sections `.contain` with a summary element; request status in
  `accessibilityValue` plus an announcement when it settles; scaled temperature; tags as one
  truncating `Text`.
- **Pure types** (MC1Services, `Services/Weather/Screen/`, macOS-testable): `WeatherPlace`,
  `WeatherLocationSample`, `WeatherCoverage`, `WeatherAlertPlacement`, `WeatherAlertStatus`,
  `WeatherAlertPriority`, `WeatherAlertFolding`, `WeatherAlertRequests`, `WeatherPrimaryStation`,
  `WeatherForecastRows`, `WeatherForecastCard`, `WeatherNames`, `WeatherRequestStatus`,
  `WeatherScreenSnapshot`, `WeatherUpdatePlan` (§11.1), `WeatherSavedPlace` / `WeatherSavedPlaces`
  (§5), `WeatherPage` / `WeatherPages` (§4), `WeatherConditions` / `WeatherNearbyStation` /
  `WeatherPlaceRowReading` (§8, §12), `WeatherWarningBanner` (§7.3), `WeatherRadioRow` (§10), `WeatherAlertSubscriptions` / `WeatherAlertWatch` / `WeatherAlertGate` and
  `WeatherAlertNotificationRules` (§16); `WeatherTextMatch` and `WeatherNumbering` (§3.4) beside the service. The saved list is
  one JSON blob under one defaults key (`WeatherSavedPlacesStore`), and it moved into the service
  layer when the alert notifier started reading it: a watched place is a saved place with its
  bell on, and there is one of it. Tested against the phone's real state and the kit vectors.

## 14. Questions for Rafael

1. **Forecast shape**: WX-AUS sends seven daily entries with both temperatures and
   `first_period` 0. Is that the intended v5 shape (then spec §7 needs updating, and what does
   `first_period` mean for days), or a bot bug? *Answered by spec revisions 2 and 3: whole days,
   `first` counted from the issue date at the point.*
2. **Alert coverage**: what decides which alerts WX-AUS relays — its NWS offices, a radius, a
   county list? The app currently infers coverage from the stations it reports. Advertising the
   offices in the protocol would let the app say "No alerts" with confidence. *Answered: zones
   within 120 km of home, and storm warnings whose polygon touches that circle; the stations
   reach about 96 km (§3.1 R-7). Advertising the area was the open half, and spec §10 answers it:
   the bot states its circle, its zones and its offices every 3 h, and the app reads that
   statement before any inference (§6).*
3. **Cached digests**: spec §14's five-minute answer cache can re-send an alert list that a
   newer warning has already overtaken. The app now protects itself; should the bot also drop
   its cached `>d` answer whenever its warnings change? It would also let the app clear "missed
   messages" with the first `>d` answer instead of waiting for a list built 10 min after the gap.
   *Answered by spec revision 2: the bot has no cache; the margin is 2 min (§3.1 R-3).*
   *Since §3.4 the answer to this phone's own request needs no margin.*
4. **Should Update be able to ask for coverage?** *Answered: yes, and built (§3.1 O-8).* `>cov`
   is a case in `WeatherRequest` with an answer slot of its own, and a fourth item in the plan
   (§11.1). The staleness half of the sketch was **rejected**: a statement describes the bot, not
   an hour, and never goes stale (§6), so it is asked for only while none is held — once per visit,
   so a bot that does not answer is not asked on every tap.
5. **Notifications**: should a new warning covering your location notify you when the screen is
   closed (opt-in)? It needs a severity threshold decision. *Answered 2026-09-16 and built (§16):
   opt-in per place, storm warnings with sound, other warnings a silent toggle, watches and
   advisories never. §3.1 N-1 to N-8 record every answer; N-8 is the one thing the
   implementation decided and wants confirming.*
5. **Text replies don't say what they answer.** A chunk carries only its subject, so another
   phone's `>storm OK` looks like this phone's `>storm TX`. The app guesses from the words, and
   state codes such as IN, OR, OK and ME are ordinary words in upper-case NWS text; the forecast
   discussion has no key at all, and a `>wt` narrative carries no office or tracking number.
   Could the bot echo the request's argument in the first chunk (`STORM TX`, `AFD EWX`,
   `SV.W.EWX.42`)? *In part: since revision 3 `>metar` and `>taf` replies open `METAR <ICAO>` /
   `TAF <ICAO>` and never carry another station's report. Since 24 December 2026 every chunk of a
   Packed text carries a tag that names the Request it answers (spec §8.1, §19.3), and the app
   matches on that. Plain Text, from an older bot or in answer to a DM, is still matched by its
   words.*

## 15. Not in this cut

A stations map; request jitter; a phone-to-bot clock-offset estimator; forecast points' own time
zones (day labels use the phone's); widgets. Radar: a loop longer than an hour or more than five
frames, and difference frames. A bot can broadcast its area's tile while there is precipitation
(bot spec §15); the app files it like an answer and asks nothing because of it. Alert
notifications were on this list until 2026-09-16 (§16).

## 16. Alert notifications

Warnings are **broadcast** on `#meshwx` as they happen, with no request behind them, so every
phone on the channel already has them. Filtering them against a place and raising a local
notification costs the mesh no airtime at all — which is why this exists at all, and why it asks
the radio for nothing.

### 16.1 What it can honestly promise

The app declares only `bluetooth-central` background mode and restores its central, so while the
radio is connected and in range, datagrams keep arriving and being ingested with the app
backgrounded or the phone locked, and a notification can be raised from there. **Nothing arrives
if the app is force-quit, or if the radio is off, disconnected or out of range.** There is no
critical-alert and no time-sensitive entitlement, so the loudest a warning can be is a normal
notification with a sound. Whether iOS relaunches the app into the background after terminating
it is **unverified** and is the on-device test. The screen's footer says exactly this, and it is
deliberately conservative until that test:

> Alerts arrive only while your radio is connected and in range, and while DigitainoMesh is
> running. This is not a substitute for a NOAA weather radio or your phone's emergency alerts.

### 16.2 Subscriptions

One bell per place, and nothing else: every saved place in Places has one, and so does *My
location* (§3.1 N-1). **Nothing is watched until a bell is turned on** (N-2) — saving a place
does not watch it, and no subscription is ever created for the user.

A watch is the saved place's own row (`WeatherSavedPlace.isWatched`), so there is one list and
not two: removing the place removes the watch, picking it again from a search keeps the bell, and
a watched place never falls off the end of the twelve (`WeatherSavedPlaces.ordered`) — the
ceiling is there so the sheet stays a list of places, not a way to lose a warning. The two
toggles and whether My location is watched are `WeatherAlertSubscriptions`, one JSON blob under
one defaults key.

**My location** is matched against the **last position the app knows** (`WeatherLastPosition`),
which can be hours old, because the app only has location while it is in use. `LocationService`
records each fix — but only while that bell is on, and at most one a minute; turning the bell off
deletes the stored position. The place is built through `WeatherPlace.location`, so an old fix
carries the uncertainty its age has earned (a kilometre a minute, capped at 25 km) and a
three-hour-old position matches generously rather than pretending to be current. Every row that
shows it shows its age, and nothing anywhere says the phone is being followed (N-7).

### 16.3 What notifies

| Rank (`WeatherAlertPriority.rank`) | Covering the place (`.here`) | Within 50 km (`.near`) |
|---|---|---|
| 0–5 Tornado, Extreme Wind, catastrophic Flash Flood, tornado-tagged Severe Thunderstorm, Flash Flood, Severe Thunderstorm | **Sound** (N-3) | ranks 0–1 only, with the *Tornado warnings nearby* toggle, off by default (N-6) |
| 6 every other warning | **Silent**, with the *Other warnings* toggle, off by default (N-4) | — |
| 7–9 watches, advisories, statements | **Never** (N-5) | never |

`.checking` and `.unplaced` notify nothing: a warning the phone cannot place is never read as
"here". A warning only *listed* in a digest and never received has no geometry and never
notifies — it stays the dashboard's "Listed, not received" row.

### 16.4 One notification per warning per place

The request identifier is `wx-<botID>-<event>.<office>.<etn>@<placeID>`
(`wx-4C7A-TO.W.EWX.42@zip:78701`), threaded per place. The bot in it is the one that delivered
the copy first, so two bots holding the same warning update one notification instead of posting
two.

- A **repeat or update replaces** it, silently: no sound, `.passive`, which keeps it out of the
  banner in the foreground too. One the user has already dismissed or opened is not put back.
- It **sounds again only on a real escalation**: the tornado tag rises, flood damage reaches
  catastrophic, the warning grows to cover a place it was only near (N-8), or the expiry is
  extended and the user was last told more than 20 minutes ago — measured against the expiry they
  were told, not against the last silent replacement.
- A **cancellation or a removal by a list removes** the notification. There is never an
  all-clear: "the warning ended" and "the weather is fine" are different sentences and the phone
  only knows the first.
- An update that **no longer covers** the place removes it too — a shrinking polygon is a
  cancellation for that place.
- **Nothing is ever scheduled for a future expiry.** An expired warning never notifies, and one
  already posted stays as it is: it names its own end time.
- A warning **drained from the radio's queue at connect** (`MessagePollingService.isDrainingBacklog`,
  the same mark the five-minute rule reads) notifies only while it is still active and only for
  ranks 0–5, and says so: "Received late — sent while your radio was out of range." An expired
  one notifies nothing.

What has been posted is remembered across launches (`WeatherAlertPost`, one defaults blob,
pruned six hours after a warning expires), because the phone can be relaunched between a warning
and its repeat.

### 16.5 Wording

Title the event ("Tornado Warning"); subtitle the source ("National Weather Service via WX-AUS");
body the place, the end time and the one tag the warning is being called for — "Austin · until
9:41 PM · radar indicated", or "25 km N of Round Rock · until 9:41 PM · tornado observed" for a
nearby one. A late one adds its line underneath. The words come from the app's own tables through
`WeatherAlertNotificationCopy`; `WeatherAlertDefaultCopy` in MC1Services is the English of the
same entries and stands in for a background launch with no scene, the way
`NotificationStringProvider` has an English fallback for every chat notification.

### 16.6 The screen

**Alert notifications**, reached from the radio page (§12). The Alerts card that used to carry
the other way in is gone (§3.2 Q8, Q13); a place's bell is in Places, beside the place:

- the watched places, each with what can reach it now — "Watching · radio connected", or "Not
  watching — radio disconnected since 8:42 PM" when this visit saw the radio go, and without a
  time when it did not — and, for My location, the age of the position it is matched against;
- **Also notify me about**, with the two toggles and the line that says what always notifies and
  what never does;
- the footer of §16.1.

Turning a bell on is done in **Places**, beside the place. **Permission is asked for at that
moment and at no other** — never when the tool opens. Denied, no bell is turned on: the sheet
says notifications are off for the app and offers Settings.

**Tapping** a notification leaves what it named in `WeatherAlertNotificationTap`, opens the Tools
tab and names Weather as the open tool; the tool takes it when it next appears and pushes that
alert's detail. On iPad that lands on the alert, because the Tools columns render from
`NavigationCoordinator.selectedTool`. On iPhone the compact `ToolsView` seeds its stack from that
selection once and is deliberately one-way afterwards, so the tap lands on the Tools list and the
alert opens as soon as Weather is opened. A route that pushed it would need a `pendingTool` on
`NavigationCoordinator`, the way `pendingChatContact` works, and one `onChange` in `ToolsView` to
append it to the path.

### 16.7 Where it runs

`WeatherAlertNotifier` is an actor in `ServiceContainer`, beside `WeatherService`, started and
stopped with its event monitoring. It cannot live on `WeatherToolModel`: that exists for one
visit to the tool, and the whole point is a notification with the tool closed. It subscribes to
the service's events, reads the watched places from the same store the Places sheet writes, and
reads state back from the service — the reducer has already applied the warning by the time the
event arrives. A warning with no polygon needs the bundled outlines, which are 15 MB loaded on
demand: it is parked, the outlines are loaded once, and it is judged again.

The common case is two lines: nothing in the message touched a warning, or nothing is watched, and
the evaluator reads no state at all.
## 17. The alert map

> Its screens are gone: the sweep is now half of the list on the one map (§23). What this section says
> about what a sweep is, what it costs and what it must admit to is still how it works.

One request answered with a compact sweep of every area under an alert, shaded on the app's own
zone and county outlines (spec §12, message type 10). It answers the one question the place pages
cannot: *where is anything happening at all?*

It was the **national** alert map until revision 10. The owner, 20 September: *Can we go from
national alert map to just alert map, and have a way for the user to select which areas they want
to request the warnings for. One, a few, or all. That way we don't default to sending everything.*
So a sweep can now cover the country or up to fifteen states (spec §12.3), a phone can
hold several at once, and the screen's job is to say which part of what you are looking at came
from where (§3.1 U-37).

It is a row in the **title menu**, one tap from anywhere in the tool, and a row under the map on
the radio page's alerts list, with when the newest sweep was built or "Not asked for yet" — which
is what that row says almost always, because nothing in the app asks for a sweep without a tap.

### 17.1 Airtime is the constraint

A sweep of the country is up to **eight packets**, broadcast to everyone listening on `#meshwx`.
That is the most expensive answer in the protocol, and it is the whole design of this screen:

- **Nothing asks on its own.** No request on appear, none on a pull to refresh, none on a timer,
  and Update never plans one. The only thing that sends is a tap on a button.
- **The tap says what it costs before it is spent** — "About 7 packets on the shared channel." —
  above the button, not under it, because a reader who has already tapped does not need telling
  afterwards. The estimate is read from the map actually held (`WeatherAreaSweepCost`): the last
  national sweep's own packet count for the country, and for a scope, the runs this phone believes
  are active in those states plus one scope entry each, over the 36 entries a bot puts in a
  packet since 1 October 2026 (38 before). With nothing held at all it is four states to a
  packet, and five packets for the country (eight with advisories): the 148 and 263 runs the bot
  measurably sent on 2026-09-20, at 36 to a packet.
- **Asking for less is the cheap path, and it is the default.** The selection starts as the state
  of the page's own place, or the whole country when the page has no place, because somebody
  opening the map from their own town wants their own state and one state is usually one packet.
  It is saved per device under `weather.areaSelection`.
- **The answer is public**, and the button carries the same footnote every other ask button does:
  "Everyone listening on #meshwx gets the answer."
- **Two levels.** Warnings and watches is the default and sends `>wmap`; "Also advisories" is the
  wider one and sends `>wmap all`. The five-minute rule is **per state** (spec §12.4):
  a request is refused only when every state it asks for was covered that recently at the same or
  a higher level.

A rate-limited refusal (Not available, reason 4) is **not an error and not the radio being busy**.
Somebody else has just spent those packets, so this phone is about to be handed the same map:
"Another radio asked WX-AUS for the map recently — try again in a few minutes." Every other
request keeps the §11.2 wording it had. The refusal **keeps what is held on screen**: a map that
arrived four minutes ago is the map.

### 17.2 What the screen says

The map itself, then the status card, then the legend and the ask.

**The map frames what was chosen** (`WeatherMapBounds.make(selection:)`): the states picked under *Areas to
ask for*, or the lower 48 for the whole country. It used to frame whatever was shaded, so with Alaska
under an alert a map asked for Texas showed the hemisphere.

The status card is **one line per part** (`WeatherAlertMapPicture.Part`), newest first. A part is
one sweep, and what it is the newest word on:

- **What it covers.** "Oklahoma and Texas" for a scoped part, named by the states it *asked for*;
  "The whole country" for a national part, or "The rest of the country" once something scoped and
  newer has taken states off it. A scoped part whose first packet never arrived cannot say what it
  covers at all, and says so: "Part of the country, states not known". Past three states the names
  are a wall and the count is the fact ("6 states").
- **When it was built**, on the radio's clock, and how old that makes it: "as of 1:40 PM · 2 min
  old". Never when the packets arrived (§10.5).
- **Which level arrived** — read off the sweep's own flag, not off the button that asked for it: a
  radio may answer the wider request with the narrower sweep.
- **Its holes**, both orange, because a gap in a cut or partial sweep is not calm weather: "Cut to
  fit — an area not shaded here may still be under an alert" and "4 of 7 parts arrived". Under the
  second, while it is offered, **Ask for the 3 missing parts** and its exact cost, "3 packets"
  (§3.1 U-35).
- **That a newer part has replaced it**: "A newer part above covers these states." — the part
  asked for them and no longer speaks for any of them, which is why it is still named for them.

Then, for the map as a whole:

- **What it covers, when no part of it is national**: "This map covers Oklahoma and Texas." and
  "The rest of the country was not asked for. A state outside this map is unknown, not clear." An
  unshaded state outside every scope is the one thing this screen can be read wrongly about.
- **How many areas are under an alert**, or, for a map that speaks for the whole country with no
  hole in any part and found none, that the country is clear. A part that was cut or is missing
  packets silences that sentence, and so does a map with no national part: neither says anything
  about the areas it never named.
- **Areas the app cannot draw.** The bundle is a cut in time and the UGC tables grow, so a code
  with no outline is a normal outcome (§9). Those areas are counted and said out loud rather than
  swallowed, so nobody reads the missing shape as clear weather.

One rule decides what is drawn: **for each state the newest sweep whose scope includes it wins,
and only that sweep's entries for that state are drawn.** Merging two sweeps' entries for one
state would draw this hour's tornado warning beside last hour's expired one. The exception is a
scoped sweep whose scope has not arrived: it wins no state, but its entries are still drawn — a
shaded area is evidence and an unshaded one never is.

A **partial sweep is still drawn**. Six packets of eight is most of a country, and a map with two
states missing, labelled as such, is worth more than an empty screen.

Under the map: **Areas to ask for**, which pushes the state picker and shows what is chosen beside
it; the level picker; the cost; and the ask button, whose title names the selection — "Ask for
Oklahoma and Texas", "Ask for the whole country". More than fifteen states cannot be named in a
forty-byte request, so the tap asks for the country and the screen says so **before** it: "More
than 15 states asks for the whole country."

The **legend** lists the events actually on the map, most severe first, each beside the colour it
is drawn in — not the colour names, which mean nothing on their own. The shading is the same
lookup an alert's own map does: `MeshWXGeometry.rings(for:)` for the outline, `MeshWXEventTint`
for the colour, laid down through `WeatherMapDrawing.overlays`, so the two maps cannot drift
apart. Areas are deduplicated, first entry wins — entries arrive most severe first, so a county
under both a Tornado Warning and a Flood Advisory draws red, once.

**The state picker** (pushed): `.searchable` by code or by name, "The whole country" first, then
the page's own state, then every state, each a row with a checkmark, and a count of what is
chosen. Picking a state turns the whole country off — the two are one answer to one question. It
is **saved as it changes** (`WeatherAreaSelectionStore`, one device-local defaults key) and has no
Done: there is nothing to commit, and the back chevron is the only way out this tool offers from a
pushed screen (§3.1 U-11).

### 17.3 Tapping an area

On the full map, a tap on a shaded area opens **that area's own screen** rather than putting
anything on the air (§3.1 U-34). A tap on empty land opens nothing rather than guessing at a
county. The hint above the map says what a tap does, and disappears while a request is pending or
while everything is blocked, so the page never tells someone to tap while nothing would go out
(§3.1 U-24). Both the hint and the pending bar are **overlays**, never safe-area insets: swapping
an inset resizes a full-bleed MapLibre view and throws away its style, which is the flash the
owner saw on every tap (§3.1 U-33).

That screen is **one card** (§3.1 U-36), titled with the area's name and carrying its UGC code as
the quiet value:

- the alerts this device holds that touch the area, as ordinary alert rows, each opening the
  alert's own screen;
- then, **only when the map's event for the area is not among them**, one row for it: the event
  name and "On the map as of 1:20 PM. Details not received." The "as of" is the build time of the
  part that shaded it, on the radio's clock;
- then the ask — "Ask about this area" / "Ask again" — which is one `>w <area>` packet, not a
  sweep.

There is no "On the map" card and no "What this phone holds" card. For the ordinary case they said
one thing twice, and a reader had to work out for themselves that the coloured word on top and the
warning underneath were the same alert.

### 17.4 State

**Several sweeps per bot** (`WeatherBotState.areaSweeps`, newest first, at most 8). Packets
assemble by `group` the way Text chunks do (spec §8), and a sweep is never merged into another one:
two sweeps are two pictures, and merging them draws this hour's Texas beside last hour's Montana.
Retention is applied by the reducer on every store — a **national** sweep drops every sweep older
than it, and a **scoped** sweep drops older scoped sweeps whose scope it fully contains — so the
pile stays the smallest set that still covers what the phone has been told.

`WeatherAreaSweepAssembly.isScoped` and `.scope` carry what the wire says: `[]` national, the
state indices when scoped and packet 0 is held, **nil** when scoped and packet 0 is missing. The
scoped flag rides on `total` bit 7 of **every** packet (spec §12.3), so a phone that
lost packet 0 still knows it is not looking at the country — getting that backwards paints half
the country clear on the strength of a question nobody asked.

Decoding a file written before revision 10 lifts its single `areaSweep` into the array, and both
scope fields read as absent-means-national: a sweep saved before them was a national one, because
there was no other kind, and a held map must not stop speaking for the country on upgrade.

## 18. Radar

One request answered with one packet: a square of the earth, 32 × 32 cells, each cell the
strongest echo the Weather Service's mosaic saw in it. It answers the question the forecast and
the alerts both talk around — *is it raining on me, and is that line going to get here* — and it
costs the channel less than a forecast does.

The owner's ask, 20 September: *can you take a look at what comes down over the GOES satellite
that we could use to provide some type of radar coverage on the app?* The dish had been receiving
the mosaics all along and the bot opened none of them. The wire and the lattice are the
bot's spec §13; this section is the screens, and §3.1 rows U-41 to U-47 and U-64 to U-76 are the
decisions behind them.

**Request-only, and never part of Update.** Nothing on any screen asks by itself: not on
appear, not on a pull, not on a timer. On the Map's radar page two buttons send, the Get button and "Get the
last hour of pictures", and the round refresh button, which does the same as the Get button (U-67, U-71). On
Now it is "Ask for a newer picture". Moving or zooming the map, opening and closing radar, opening and folding the
panel, the last-hour button, Show, "Back to Austin", Play, the strip and every VoiceOver action on the title send
nothing. Update plans alerts, readings, the forecast and coverage,
and it will not plan a radar tile — a picture that arrived because somebody pulled to refresh is a
packet nobody asked for. Every ask says its cost first: **1 packet** for a picture at any width,
and **up to 5 packets** for the last hour (§18.5). The round refresh button alone shows none beside it; VoiceOver
reads it.

**A request names the middle of the square**, in whole degrees: `>radar 30,-98`, with ` z1` or ` z2` for a
wider one (`WeatherRadarSquare.middle`). The middle of a 1 degree patch can be on a half degree, and is written with
one decimal: `>radar 30.5,-97.5 z-1`. The bot's lattice turns the middle back into the same square, and
the channel does not hear where in it the place is.

**Tiles are shared.** The lattice is fixed, so a tile somebody three kilometres away asked for is this place's
tile too, and the phone draws it rather than spending a packet on the same square. Every radio's tiles go into
one list for that reason (`WeatherRadarCard.tiles(in:)`). The Map merges them (§18.2). On Now the picker that chooses
the place's square orders them by what the picture *is* — newest quarter hour, then the narrowest square, then the finer grid —
and never by who sent it.

### 18.1 The Radar section of a place page

After the forecast. Three states and no fourth:

- **Nothing held** that covers the place's own square, or nothing under half an hour old: one row, "No recent
  radar", with the last picture's time when there is one. A recent dry picture is a row too, "Nothing on
  radar" with its time. The row opens the Map's radar page and sends nothing (§21).
- **A picture** worth drawing: a still map of the square, the cells in three colors over the map's own
  state and county lines, a thin gray outline where the picture ends, and the place's dot. Under it the
  summary in words and the time line: "Picture from 6:38 PM · 12 min old". The still opens the Map's radar
  page on the home view (§18.2). Under it "Ask for a newer picture", with "1 packet" at the right of its line:
  it asks for **the place's own square**, in the size of the best picture held of it, else the closest.
- **A place with no coordinate**: no section at all. A tile is decided by a coordinate and by
  nothing else, so there is nothing to draw and nothing to ask for.

**The picture is of the place's own square** (U-73), or one that covers all of it, and it has to reach the place. A
newer picture of other ground with the place at its edge does not take the still over. Now never reads where the Map
has been moved to. The Map chooses piece by piece (§18.2), so the two can show different pictures of the place for
some minutes.

The card's map is a **still**: the row opens the Map, and a card that both panned and opened would be
the dead zone §3.1 U-32 went looking for. It draws the picture alone: the alert covering the place
is already on the page, in the banner above (§7.3).

The section is **not** inside the empty-place rule (§3.1 U-13) the forecast is. Radar is the one
product that always has something to say about a coordinate — the square is two degrees and no
bundle has to hold a point or a station inside it — so a place with nothing else on its page is
exactly the place where the offer is worth making. It adds no refusal to that card: it is one line
and a button, or a picture.

The heading is "Radar" and nothing else, whatever the size of the square: the outline shows how far the
picture reaches.

### 18.2 The radar page

The Map's radar page (`WeatherRadarPanel`, `WeatherRadarPage`) is where radar is read. Radar is a layer on an ordinary
map (U-75):

1. Move and zoom the map as you like.
2. Gray means no radar picture yet, clear means dry, color means rain or snow.
3. The blue button gets radar for what is on screen, for one packet.
4. Every picture that arrives stays on the map for two hours, and is fainter from half an hour.
5. "Back to Austin" goes home.

The radio's lattice never shows in how the map or the page behaves. A square of the lattice is called a patch here and
in the code, and nothing on the page names one.

**The view** (`WeatherRadarGround`) is the part of the map the person sees over the *resting* panel, from the safe
area down and the full width; beside the panel when that is at the side. The buttons lie over it. Opened details do
not change it. The page is about the view, and the time in the header about the picture in its middle.

**The map is free.** There is no frame, no snapping and no zoom limit of the radar's. After a gesture only the map's
own momentum moves it. Turning goes by the setting for all maps, and the map can be tilted.

**The app moves the map** only in these cases, and never sends by it (`WeatherMapTrip`, `WeatherMapCamera`):

| Case | Where to |
|---|---|
| Radar opened from Now | the home view |
| The Radar button, on a map that stands where the app put it, with no alert open | the home view |
| "Back to Austin", or the place on screen picked again | the home view |
| Another place picked with radar open | its home view, once its page is built, unless the map was moved meanwhile |
| Show | where the map was when Get was tapped; for an ask made on Now the home view of the place it was for, whatever place is selected |
| A VoiceOver move | half a view on, or twice as close or far (§18.3) |
| Back from Now with radar still open | the view that was left |
| The phone turned or the window resized, on a map the app has placed | the same target in the new size |

In every other case it stays: a gesture has ended, a picture arrived or got old, the panel changed height, My location
moved, a screen pushed over the map or another tab of the app was closed again. From the tap to the arrival the words,
and a tap on Get, are about the destination. A trip asked for while the map drifts starts when the drift ends. A turned or tilted map is first laid north up
and flat, in 0.25 s, and then travels. A touch before it sets out drops the trip.

**The home view** has the place exactly in the middle, 0.9 of the widest view that lies whole in the place's own 2
degree patch. At Austin that is 1.17 degrees of longitude, 113 km. One tap clears the whole screen, with a little to
spare at the edge. Which pictures are held plays no part. **"Back to Austin"**, at the right end of the row of
buttons, is there while the place is outside the view, or the view is more than 3 times wider than the home view. It
folds the details.

**One picture for each piece of ground** (`WeatherRadarMosaic`). The pictures held are one set for all places
(`WeatherToolModel.heldRadar`), so picking another place takes none off the map. All that are at most two hours old,
of every size and from every radio, are merged before anything is drawn. For each piece of ground:

1. the pictures that cover it count, and of each patch only the newest;
2. of those the newest time counts, with everything up to 10 minutes older as the same time;
3. of those the smallest patch is drawn, then the finer grid, then the newest.

So the newest is on top, and of the same time the sharper. What is drawn there is that picture's cell, dry or wet, and
nothing of any other. The map, the time in the header, the button and the sentences all ask this one value. The
10 minutes are the app's own. The bot's spec advises quarter hours, which Now keeps.

**How it looks** (`WeatherRadarPalette`):

- Light, moderate and heavy at 0.55, and at 0.28 from a picture 30 minutes old. Dry ground has nothing on it.
- **The veil** is one gray over all ground without a picture, over the whole world, with no line at its edge. White
  0.45 at 0.30 on the light and topographic maps, 0.75 at 0.22 on the dark one, 0.85 at 0.35 on satellite, by the
  maps' own look and not the app's. Ground a partial picture did not cover is under the veil too.
- On the light and dark maps both lie over ground, water, buildings, roads and borders, and under the names of
  places. On the dark map the names of roads and waters are under them too, because that map draws them there. On
  satellite and topographic maps they lie over the image.
- The chosen states are not shaded here, since that is a gray too.
- Alerts are gray lines, 1 point wide, over the veil and the rain, fainter when an alert map three hours old shaded
  them. Color means precipitation only. The Alerts button turns them off. A tap on the map does nothing, on an alert
  or not.

A picture is on the map as soon as it arrives, also under a finger, in one change and without animation. That holds
for pictures somebody else asked for.

**The layer** (`WeatherRadarMapLayer`) is the tool's own, six sources and six fills in the map's style. The shared
overlays wait for the map to rest, lie over the names and draw a line wherever two cells meet.
`WeatherRadarMapLayer.way` changes to them; that way has been tested only as data and never been on a screen. The
mosaic is made in the background, and only when something in it changes.

**What a tap on Get brings** (`WeatherRadarAim`). It is always one packet and one patch, of 1, 2, 4 or 8 degrees. The
size goes by the scale and the latitude: the smallest whose span is at least 1.25 times the side of a square as large
as the view (`reach`, 0.8). On a phone at 30° N:

| View, wide | Patch | Its cells |
|---|---|---|
| up to 0.75° | 1° | 3.5 km, when the weather radio offers it |
| up to 1.5° | 2° | 7 km |
| up to 3.0° | 4° | 14 km |
| up to 6.0°, about 580 km | 8° | 28 km |

**1 degree** has three more conditions, else the size is 2 degrees:

- The radio the page asks has said in its Coverage that it can send the patch (`WeatherBotState.offersFineRadar`).
  When it refuses one as something it does not know (reason 1), that is forgotten until its next Coverage. The line and
  VoiceOver say nothing of it, and the next tap asks for 2 degrees.
- The longer side of the view is at most 0.88 degrees (`fineLongest`). The home view's is never under 0.89, so home
  stays on the 2 degree patch.
- The picture in the middle is not a 2 degree one that the radio cut from its Alaska picture, nor one under 30
  minutes old cut from the national picture. From those a sharper patch cannot be cut.

Without the first two, or with a view too large for it, no tap asks for a 1 degree patch or for its last hour, also
where one is on the map.

**The radio sends the 2 degree patch in its place** when it has no picture sharp enough (the bot's spec §13.6). That
is an answer like any other: it is drawn, and the line says only what it says of any picture. The 1 degree patch and
its last hour are then not offered for 15 minutes. They are not either when the radio refuses because it sent that 2
degree patch a few minutes ago, which the app tells by holding it: received from that radio in the 6 minutes before,
and partial or cut from the national or the Alaska picture. When the 1 degree patch comes after all, it is offered as
before.

**A second weather radio** (§3.1 U-63) gets the same ask when it has announced the 1 degree patch, else the ask for
the 2 degree patch in its place. A last hour of a 1 degree patch is not passed on to a radio that has not.

The button is the first of these that holds:

| What is on screen | Button | It brings |
|---|---|---|
| Wider than that | **Zoom in to get radar**, off | – |
| The middle is gray | **Get radar here** | the patch round the middle |
| The middle's picture is of a larger patch than the scale asks for | **Get a sharper picture** | the patch round the middle |
| The middle's picture is 30 minutes old | **Get a newer picture** | the patch round the middle |
| 2 % of the view or more is gray | **Get radar here** | the patch that fills most of the gray |
| A quarter of the view or more is from old pictures | **Get a newer picture** | the patch that renews most of it |
| The middle's picture is 15 to 29 minutes old | **Get a newer picture** | the patch round the middle |
| None of these | **Up to date**, off | – |

- *A tap does not take detail away.* A newer picture is asked for in the smaller size that is drawn in the middle, if
  that patch covers 75 % of the view. Gray and old ground is filled in the smallest size with a recent picture on
  screen, if that leaves at most a quarter of the view gray, or gray or old.
- *Left out* of the sharper, gray and old rows are a patch whose own picture is under 15 minutes old, one being asked
  for, and one the radio said within 15 minutes that it has no picture of, by a refusal or by the 2 degree patch in
  place of the 1 degree one.
- *Over an old national picture* the 1 degree patch is asked for as a newer picture and not as a sharper one: the
  radio may have nothing sharper there.
- *Out of reach.* Gray inside the patch of a recent partial picture of this size is not offered again: the radar does
  not reach it. Close in a partial 2 degree picture counts too, because no 1 degree patch is ever partial.
- *Filled or plain.* The button is filled over a gray middle, for a sharper picture, from a quarter gray and from a
  quarter old. With less gray it is plain. For a newer picture of the middle it is filled once the one there arrived
  15 minutes ago. It is plain when the radio answered or refused an ask for that very patch within 5 minutes,
  or, where the ask is for the 2 degree patch in place of a 1 degree one, when it said within 5 minutes that it has
  no picture of that one. A plain button works.
- The patch always lies whole within ±180 and ±90 degrees. With the middle past 85 degrees north or south the button
  is off and says "Zoom in to get radar".

The app never asks for 16 degrees. Every phone on the channel stores every picture, and older builds put a newer one
of that size in place of a sharp one.

**At the tap** the same rule runs on the map as it is then, also in the middle of a drag, and on the destination
while the app is moving the map. That result is sent; if there is nothing to get, nothing is. "1 packet" is at the
right of the button whenever a tap can send. Otherwise it is off only when the line under it says why. A drag that
begins on it does not ask, in any layout or text size, and neither does one on the ask for the last hour
(`WeatherRadarTouchWatch`). The round refresh button does the same as Get. It is off where Get has nothing to get,
and off and spinning while any radar ask of this phone is on the air.

**When the words change.** While the map moves, the panel stands as it was, at full strength. Title, lines, button
and details change together 0.3 s after the map has come to rest (`radarWordsWait`). When the app sets out on a trip
they are at once about its destination. Two things go on during a gesture: Play, with its time and marks, and what
became of a tap made during it.

**The line under the button** (`WeatherRadarAskLine`) is the only place that says what became of an ask. It is the
first of these that holds:

1. an ask for ground on screen is on the air, "Asking WX-AUS…", or its last hour is arriving, "Getting the last hour
   of pictures…";
2. why nothing can be asked, "Connect your radio to ask WX-AUS";
3. radar for other ground is on the air, "Still getting radar near Houston…", or anything else is, "Waiting for
   another answer…";
4. a tap within five seconds of the last, "Wait a few seconds between requests";
5. an outcome under five minutes old, the newest one that has something to say here. On its own ground a new picture
   needs no words. "This is the newest picture WX-AUS has." when it was 10 minutes old as it came; "WX-AUS sent an
   older picture than the one shown." when less than half of its ground on screen is drawn from it; else the
   request's own sentence. From other ground "Radar near Houston arrived" or "No radar came for Houston", with
   **Show**;
6. "A newer, wider picture arrived.", for five minutes after a picture somebody else asked for took the middle from a
   sharper one, and only where that very picture is in the middle;
7. "WX-AUS not heard since 8:02 PM — it may not answer", in caution;
8. "Radar, last hour", while Play runs or is stopped on an older time;
9. over a gray middle, "Tap to ask WX-AUS. The answer can take a minute.";
10. with the details folded, "Some of this radar is over 30 minutes old." when the middle's picture is not old and a
    quarter of the view is from old ones, else what the pictures say (§18.3). With the details shown, "Pictures are
    made about every 15 minutes."

An answer is said to be on the air until its picture is on the map (`WeatherToolModel.radarAwaited`), which is a moment
later, so one answer changes the words once and a second tap in between sends nothing. When no picture comes within
five seconds, "WX-AUS answered at 10:52 PM" is said; "· nothing new" follows when it was the one the phone had.

**An ask belongs to its ground.** Moving on does not cancel, move or repeat it, and its answer does not move the
map. Its ground counts as on screen when the patch holds the middle, fills a quarter of the view, or is itself half
in the view, so a small move while waiting changes nothing. Its name is the title when it was tapped. An ask made
during a drag, after the town in the title has left the screen, has no name; it and one whose name is in the title
now are "The radar you asked for arrived" or "The radar you asked for did not come". An ask made on Now is told of
here in the same way, by the place's name. While a second weather radio is being asked (§3.1 U-63) the ask is still
on the air. A picture that comes after a time-out, a refusal or a failure of its ask turns that outcome into an
answer, on Now too.

**Opening and closing.** The veil and the pictures are on the map exactly while the page is open. Opening draws them
on the map as it stands, and moves it only as above: on a map moved by hand, or with an alert open, it stays. ✕ and
the Radar button take them off, leave the map where it is, and bring back the states' shading and the colored
alerts. The pictures are kept. One that arrives while the page is closed gives no sign on the map or the button.

A busy picture is simplified by the weather radio until it fits one packet, still at 32 × 32, and nothing on
the wire says so. A radio from before 24 December 2026 sends it at 16 × 16 instead; it is drawn as it is.

### 18.3 The radar page's panel, and the sentences

**Two heights** (`WeatherRadarPanelHeights`). Resting, the panel is its header over the Now / Map switch, about 223
points at the default text size, 155 of them the header. Open, it is the header and the details and no higher than
those, and it leaves the map 200 points; longer details scroll. It is dragged by its header or stepped by its handle.
A drag that the system takes away leaves it at the height it had. The page always opens resting. The details stay open
until they are folded, the page is left, "Back to Austin" is tapped or another place is picked.

No pan or zoom changes the height. The resting header keeps its rows, and in the opened details what a move adds
scrolls (`WeatherRadarHeight`). An answer can make either one taller. The details do not get shorter while
the page is open, and what a move added counts the next time they are pulled up.

**The header**, the same rows in every state:

- *Title* (`WeatherRadarSpot`): "Radar" alone when the view is too wide to ask for. "Radar near Austin" when the
  selected place is in the middle half of the view. Else the name shown stays while its town is on screen, outside a
  strip of 5 % along the edges, and the scale is within a factor of 2 of when it was chosen. Else it is the town
  with the most people in the view less that strip, from 1,000 up; a view under one degree is searched as one
  degree. Else "Radar for this area". A town of at least half the size within 20 km, whose name is part of the
  winner's, stands in for it: "Memphis" for New South Memphis. Three towns whose entries carry another place's
  population are left out by name. The names come from the phone's own list; the coordinate is not sent to a
  geocoder.
- *Beside it*, before ✕: Play, when there is an hour to play (§18.5). Else, when one can be asked for, the last-hour
  button, a clock, which opens and folds the details and sends nothing. Else nothing.
- *The one time*: "Picture from 3:29 PM · 13 min old", of the picture in the middle, in caution from half an hour;
  "6:08 PM · 2 of 5" during Play; "Radar may not reach this far" where a recent partial picture ends short of the
  middle; "Gray means no radar picture yet." over gray.
- *The Get button and its line* (§18.2). The line always keeps the rows that "Tap to ask WX-AUS…" takes at this width
  and text size, so the button stays where it is when tapped. What became of an ask, or why nothing can be asked, may
  add a row, about 16 points. That row stays over any ground for as long as the outcome is said, so a pan away and back
  moves nothing (`WeatherPageScreen.radarLineRoom`). Words that a move of the map brings may not add one; a long one
  shrinks.

While the page of a place just picked is being built, the panel says only "Radar" and keeps the room of the rest. The
map keeps the veil and the pictures.

**The details**, in this order:

- a warning in force, "Tornado Warning covers Austin", only while the place is on screen. It opens in the same panel;
- the strip of the last hour (§18.5), with Play or during it;
- "Get the last hour of pictures", with its cost, and under it "For the middle of the screen." (§18.5). What became
  of it is said under the Get button;
- what the pictures say, below, with the heavy core that the line under Get leaves out, and "Some of this radar is
  over 30 minutes old." when that is a quarter of the ground with a picture. During Play the row is blank and keeps
  its room, because it is about the newest pictures;
- the color key, always: light, moderate, heavy, "No picture yet" in the veil's gray, and "Dry", an empty box;
- "Pictures are made about every 15 minutes.", unless the line under Get says it, and where the picture in the
  middle came from: "Cut from the Southern Plains mosaic. · Via GOES satellite" (§12.1).

**At the side.** On a screen 700 points wide or more the panel is a card at the side of the map, 380 wide. It is
there too when the screen is wider than high and the resting radar panel would leave the map under 200 points: a
small phone on its side, where the card takes at most 45 % of the width. A keyboard does not make a screen wider
than high. This holds for every page of the Map (`WeatherMapLayout`). On the radar page the card is as tall as what
it holds, always open, with no handle and no last-hour button. It grows with what it holds, also after a pan, and
does not shrink while the page is open.

**At the accessibility text sizes** the order is title, Get button, the time, the line about the ask. The header and
the details scroll as one under the handle, and only the handle drags the panel. Resting, it is as high as the
header, but no higher than leaves the map 200 points, or than half of the height if that is more. The view goes by
the tallest header since the page was opened, so an ask and its answer do not change what is on screen. Pulled up,
the details can cover the map.

**VoiceOver** reads the title, the time and what the pictures say as one element: "Radar near Tallahassee. Picture
from 12:28 AM, 26 minutes old. A little precipitation in this area." When 1 % of the view or more is gray it adds
"Part of this area has no radar picture.", and over a gray middle the time is "No radar picture here." Its actions
are Move north, south, east and west, by half a view, and "See closer" and "See further out", by a factor of 2. Each
moves the map, sends nothing and then says the element again with the button's title. None is offered past 85
degrees, 60 degrees of width or 0.05. The Get button reads "Get radar here, 1 packet", with the line under it as its
value, and the round refresh button reads the same. An answer is announced once: the time and the reading of the
picture that came, or the line when that has words for it. During Play only the time is read, also after a move, and an answer
that comes then is not announced. Neither the steps of Play nor a map moved by touch is announced. The layer is no element.

**The colors** are the picture's own and never an alert tint, in either theme and in either client.

**What the picture says of the place.** On Now it is one to three of these:

```
Heavy precipitation at Austin, TX.
Dry at Austin, TX.  Nearest precipitation 45 km NW.
Light precipitation at Austin, TX.  Heavy precipitation 80 km NW.
No precipitation on this picture.
```

"Nearest precipitation" appears only when nothing is falling on the place: standing in the rain,
the nearest *other* wet cell is seven kilometres away and means nothing. A separate heavy core is
named either way, and the screen rules have already dropped it when it is the cell just named or
when the reader is standing in it.

**On the radar page** (`WeatherRadarPage.reading`, `WeatherCopy.radarReading`) it is about what is drawn in the
view. Gray is left out, and shares are of ground and not of cells. The first of these holds:

| Case | Sentence |
|---|---|
| No picture in the view | none |
| The title is the selected place, and a picture is drawn there | the sentences above, counting only what is in the view. "Nearest precipitation" is left out when over a quarter of the view is gray, and the separate heavy core under the Get button. With nothing wet in the view "Dry at Austin.", then "No precipitation in this area." if under 1 % is gray |
| Dry, no US place in the view | "Radar may not reach this far" |
| Dry, 1 % of the view or more gray | "No precipitation where there is a picture." |
| Dry | "No precipitation in this area." |
| Heavy on 5 % of the ground with a picture, or more | "Heavy precipitation in this area." |
| Heavy on less | "Heavy precipitation in a small part of this area." |
| Precipitation on under 5 % | "A little precipitation in this area." |
| Moderate on at least a tenth of the wet ground | "Moderate precipitation in this area." |
| Otherwise | "Light precipitation in this area." |

Away from the place it names no town and no distance: the picture shows where. A view too wide to ask for is not
searched for US places, so dry ground there is never "may not reach". On a turned map the upright box round the view
is what counts.

**Refusals** land in the ask's own status line, on the radar page the one under the Get button, and radar is
the request where the refusal carries most of the information — three of the four ask the reader to do
entirely different things:

- reason 0, "WX-AUS has no recent radar picture for this area." — nothing newer than an hour
  covers the square, or it lies outside every mosaic, or the region is not calibrated;
- reason 2, "WX-AUS does not receive radar pictures." — that radio has no dish. Nothing to retry,
  at that radio or at any time;
- reason 4, "WX-AUS sent this picture a few minutes ago and has nothing newer yet." — waiting is
  the answer, and it is not the radio being busy. With no picture of the square on the phone it is "WX-AUS
  sent this recently, but it did not arrive here. Try again in 5 minutes.";
- reason 1 is the forecast's sentence, because it is the same fact. To an ask for a 1 degree patch it means that the
  radio does not know the size, and nothing is said (§18.2).

The refusal comes back under the letter **`x`** and not `r`: `r` is `>rain`, and a refusal that
could mean either is a refusal nobody can act on.

### 18.4 Elsewhere in the tool

- **Cached from the channel** grows a "Radar pictures" group, one row per square held: the width,
  the square's centre, and the picture's own time beside its arrival — "Radar picture · Local ·
  30.000,-98.000". A square of earth has no name, and nothing on the wire says who asked for it.
- **Channel traffic** reads "Radar picture · Local · 214 cells with precipitation". The wet-cell
  count is the one measure of a tile that means the same thing at both grid sizes, so a coarse
  packet's number is comparable with a fine one's.
- A 1 degree patch has no size name in either list. Its middle stands alone: "30.500,-97.500".
- **Your requests** logs the ask as "Radar picture · 30,-98": the middle of the square, which is what
  the request carries, and never a place name the radio would have resolved for itself. A loop reads
  "Radar, last hour · 30,-98".
- A square can be held as several **frames**. Cached keeps one row per square,
  its newest time, and "5 pictures" when it holds more than one; Channel traffic lists every frame
  as the packet it was, with its own time.

### 18.5 Loops

The owner's ask, 3 October: *request older radar images and the client presents them in a
loop.* The wire is the bot's spec §13.5; §3.1 rows U-58 to U-61 are the
decisions. A detail level was built beside the loop the same day and removed after the owner
tried it (U-61); type 12 is free again. The 1 degree patch of U-76 is another message.

**An hour** is one patch's own pictures held from every radio, within the hour before the newest
and at most two hours old, five at most, the newest kept; two radios' copies of one minute are one picture,
the finer. That is what the ask below fetches and counts.

**Play** animates everything on screen that has an hour (`WeatherRadarRun`). It is offered when a tenth of the view
or more has a history: two pictures of one patch, at least 8 minutes apart, both within 67 minutes before that
patch's newest. A run begins with a tap on Play or a touch on the strip, and is fixed until it ends:

- *One clock.* The last mark is the newest time among the patches with a history in the view. The others go back
  from it in steps of 15 minutes, at most five in all, beginning with the first that has a picture within 7 minutes.
  That gives two to five marks.
- *One patch for each piece of ground*, for the whole run: the one with pictures for the most marks, then the smaller.
  A single 1 degree picture loses to a 2 degree patch with an hour of pictures, so Play has the larger cells there
  until the last hour of the 1 degree patch is on the phone.
- *At a mark* the ground shows that patch's newest picture taken up to 7 minutes after the mark, and before its
  first one, the first.
- *Faint* means "not from this time": more than 7 minutes after the mark, or 30 minutes or more before it. The
  picture's age does not count. Ground that shows the same picture at every mark is faint throughout.
- *The veil* is the same at every mark.

**Play and Pause** are in the panel's header, at every height. A mark shows for 0.8 s and the last for 2 s,
repeating until paused; the first comes about 0.4 s after the tap, once the map has the marks. From a pause it goes
on where it paused. The panel keeps its height. Nothing plays by itself, nothing here sends, and the map does not
move. Moving the map stops nothing and changes no mark: Play goes on during a drag, and ground that comes into view
plays along.

**The strip** (`WeatherRadarStripView`) draws exactly the run's marks, or those Play would show. A mark is hollow
where none of those patches has a picture, and then "Some pictures from this hour are missing." is under the strip
in caution. The two end times stand under the ends. Tapping or dragging shows a mark and pauses, a hollow one too.
The swipe back that iOS 26 takes anywhere on the screen waits for a drag on the strip; the one from the edge does
not. For VoiceOver it is one control, "Radar, last hour", moved up and down.

**A run ends** when it is paused on the last mark or that is chosen, with Get, the ask for the last hour, Show,
"Back to Austin", another place and closing radar, and when its last mark is over two hours old. The map then goes
back to the newest pictures (§18.2) in one change. A picture that arrives during a run is kept and shown when it
ends. Leaving the Map or the app pauses. Now always shows the newest picture.

**Get the last hour of pictures** is in the details while the picture in the middle of the view is of 8 degrees or
less, its patch covers half of the view, and fewer than five of its hour are held. It is for that patch. Where that is
a 1 degree patch and one cannot be asked for (§18.2), it is for the 2 degree patch round the middle, at that patch's
cost. It sends
`>radar … loop` and lists the pictures held, newest first, as many as fit the 40-byte request: four for the closest
square, three for the others, and two or three for a 1 degree patch. The radio leaves those out. The cost beside it, "Up to 4 packets" or "1 packet", is
five less the pictures the radio is expected to leave out (`WeatherRadarLoop.packetCost`). A held picture counts
only when it is under an hour old, listed in the request, sent by the radio being asked and cut from the same mosaic
as that radio's newest. When two held pictures are less than 14 minutes apart none counts, because the radio may
then choose others. The figure is an estimate from what the phone knows, and more can come. At the tap patch and
cost are worked out again from the map as it is. If the patch is another or the cost is higher, nothing is sent and
the row changes. The arrival does not start Play.

**While it arrives.** The first picture settles the request, and up to four are still to come. Until all five are
held, until 15 seconds after the last one that came, or for a minute after the ask, whichever is first, the button
stays busy, and every other radar ask waits, the one on Now and the refresh button on the radar page included
(`WeatherRadarLoopAsk`). An ask from Now in that minute would bring the newest picture twice. A refusal, or no
answer, ends it at once. So does a 2 degree picture in place of the hour of a 1 degree patch, because the radio then
sends that one and no more. When a second radio is asked after the first did not answer (§3.1 U-63), the minute starts
again.

## 19. Reading a report

The bot joins every line of a product with single spaces and cuts it to what the reply can hold:
about 2,000 characters in four packets as Packed text, which is what this app asks for, or about
1,190 in eight as plain Text, from an older bot or when the request goes by DM. The app showed that
run of text in typewriter type: on 23 December the line "Hard and light freezes are in store for
Thursday and Friday mornings" was in the middle of 1,133 characters of grey. The office's own marks
survive the joining, and `WeatherReportReading` reads them back:

- `.SHORT TERM...` opens a section, `&&` and `$$` close one, "(Tonight through Thursday night)" is
  its period and "Issued at 1055 PM CST …" when it was written, in the office's zone;
- a dash or a star before a capital is a bullet, in the key messages and in a section that opens with
  one; so is `1)`, or `1.` after the end of a sentence, in the key messages, counted in turn (§22);
- `...New AVIATION...` before the first section is a note to other offices and is dropped. Nothing
  else is: a mark that is not recognised stays in the text it was found in.

**From the forecaster** (`WeatherKeyPoints`; "What to know" until §22) is the key-messages section of the discussion on a place page:

- only from a reply to **this page's** request. An overheard discussion does not say which office
  wrote it, so it is readable under the reports and never a claim about here;
- never read past a chunk that did not arrive, and a last bullet the reply stopped inside is dropped;
- for 24 hours from when the office wrote it.

With none held it is one line that asks for them, with its cost ("Up to 8 packets"). An office that
writes no key messages gets no section once its discussion is in hand.

Storm reports and rainfall show on the page for twelve hours when this phone asked for them. Every
product is on one screen behind **Weather Service text reports** (`WeatherReportsListView`).

## 20. The warning on every screen

A tornado warning covering the phone changed nothing in Chats, the Map or Tools. `WeatherWarningMonitor`
now puts a strip above the tab shell (`weatherWarningStrip()`, in `MainTabView`):

- **Which**: a warning (ranks 0–6) in force that covers the phone's position or a place with its bell
  on (`WeatherAppWarning`). Never a watch, an advisory or something it cannot place. The most
  dangerous leads, with "+2 more".
- **The phone's position needs no bell**: this is the app in the user's hand, not a notification. A
  fix is asked for only while a warning is in force somewhere, never prompts, and is ignored past
  12 hours.
- **It sends nothing**, and reads the state the notifier reads. Ids two radios answer to are left
  out until the user picks one (`WeatherBot.suspendedIDs`).
- **A tap** goes the way a notification's does (`WeatherAlertNotificationTap`). **✕** hides that
  warning until it gets worse (its rank changes) or the app is relaunched.
- It is a row above the tabs, not an overlay, so it covers no title and no message. It stands down
  on the Weather page that already leads with the same warning. It stays over the Map's radar page, which names a
  warning only in its details.

## 21. The look, and the card in Tools

Rafael on the first build of §3.3: *the radar is in the way of the forecast, and the overall look is
still the old one*. Of the looks drawn, a sky was refused (*a knockoff default iOS weather app*) and
one with wind lines and wide numerals was liked but was *too jarring to go into from the rest of the
app*. What was approved leads into it: **the page is the app's own, except its top, and the card in
Tools is a small piece of that top**. Where this section and an older one disagree, this one is right.

**Only the top is special** (`WeatherHero.swift`). A deep ground with lines (`WeatherWindLines`) that
run the way the wind blows, closer together the harder it does; none when it is calm, unreported or
over two hours old. It is still: a reading, not an animation. The temperature is the system face at
its widest. The ground scrolls up with the page and fades into the app's background, and everything
under it is the app's own cards, lettering and accent. The ground is the icon's navy in the default
theme, a pale blue in light, and in every other theme that theme's canvas with some of its accent.
The colors of a temperature (`WeatherTemperatureScale`) are the same in all of them.

**The page, top to bottom**: a warning card · the weather · the alerts line · **This week** · What to
know · radar · text reports · the radio row.

- **The warning card** (`WeatherWarningCard`): what, how long is left in the largest type, until when,
  "Covers you" and the tags, then *See details*, which opens it on the map (§23). Watches and
  advisories keep the row.
- **The weather**: the whole block opens the station. Under it, always, how old the reading is and where
  it is from: "6 min ago · Austin-Camp Mabry · 4 mi", ending in the arrow every row that opens something
  carries. Without the arrow nothing showed that the block can be tapped, and Rafael asked for it to be
  "a bit more obvious" (24 December 2026). Humidity, dew point, pressure and visibility are on the
  station's screen, one tap in. The first build said that only when it changed what
  the number means, and Rafael missed it at once: *we lost the ability to tell how old the weather data
  is*. For the same reason the alerts line says "as of" and the week says when it was issued.
- **This week** (`WeatherWeekBand`): highs and lows as one band. Drawn only from whole days; tonight on
  its own is left to the headline, and half a day missing anywhere else, fewer than three days, or an
  accessibility text size gets the rows. The rows, with the forecast's point and source, are one tap in.
- **Radar** is a row. It is a map only for a picture under half an hour old with precipitation on it, or
  any such picture while a warning covers the place, and only then does it stand above the week.

**The chrome**: the place's name and the pager's dots are the title, and a menu; one refresh button is
at the top right; the switch is at the bottom, where the tab bar was. Refresh always answers: with
nothing to ask, or no way to ask, it says so for four seconds. What it *would* ask is its
accessibility value, not a line of print. The map's refresh is the same button. The radio status pill
sits beside it, as in every other tool: it was left out of the first build, and asked for.

**The card in Tools** (`WeatherToolsCard.swift`) shows My location, from what the phone already holds: it
asks the radio for nothing and never prompts for location. Only a fresh reading from here makes a card;
otherwise it is a row like the others. It says "No alerts here" only when the page would say it with the
check mark.

**The zoom**: the card grows into the page. Two things it needed:

- The page opens on the card's own build (`WeatherModelStore.openingBuild`). It used to grow empty, with
  a spinner, and fill in after.
- SwiftUI's zoom closes the page on any drag down or to the right, which here are the pull that
  refreshes and the previous place. `WeatherCardZoom` replaces the transition, once the page is up, with
  the same zoom that only a swipe from the left edge can close.

**Margins**: `weatherReadableWidth()` set the lists' side margins to zero on every phone, so all the
tool's cards ran edge to edge while the rest of the app's did not. It now leaves them alone below its
maximum width.

## 22. A key point, opened

Rafael, on "What to know": *is it accurate? how is that being compiled?*, and then: *is there a way we
can click on them so we get more details, like where exactly it applies and when*. The words were
checked against weather.gov and are the forecaster's own. What was around them was not good enough:

- New York's two points were missing: that office writes `1) … 2) …`. Of 20 offices read on 23 December,
  19 write a key list, in five styles (`-`, `*`, `1)`, `1.`, `- 1)`). Seattle writes a synopsis instead.
- San Juan's and Boulder's last point ran on into the forecast that follows, because their next heading
  is not all capitals. `&&` ends a section, whatever comes after it. All 19 lists now match their
  originals exactly.
- The card read as if it were about the town. It is titled **From the forecaster** and says whose area
  it is for and when it was written, or received when the office does not say.
- A point stays in the list after its time has passed, because the office leaves it there.
- Update does not ask for the discussion, which is up to four packets, or eight from a bot that answers
  in plain Text. From **six hours** (`WeatherKeyPoints.olderFrom`) the time turns orange and **Get the
  latest** is offered under the points.

Each point opens `WeatherKeyPointView`. It reads the forecaster's words and never adds to them
(`WeatherKeyPointDetail`):

- **When**: each day the point names, as a date on the office's clock, over the words it came from. "Already
  past" is about those words (a morning ends at noon) and never about the weather: "from Wednesday
  morning" can go on. A point that names no day says so. No point is hidden or greyed for being past.
- **Where**: every zone the office forecasts for, shaded, and darker for a county or a zone the point names.
  "Rio Grande Plains" is neither, so nothing is claimed. A county name two states share is settled by the
  outlines. The caption says the point may be about only part of the area.
- **Alerts about this**: active alerts for the same kind of weather (`WeatherHazard`, off the words and the
  alert's code) from the same office or over the place, and **their outlines on the map**. An alert is the
  only thing that carries exact counties and an exact end, and with none held the section says that.
- **More in the discussion**: the office's own section for the point where it writes one (New York,
  Washington), else up to six sentences elsewhere that name the same kind of weather. The radio sends only
  the start of a long discussion, so often there is nothing more, and it says so.

## 23. One map, one list

Rafael: *when do we fix the alerts and map? that is currently a disjointed system with many different
pages. also when we select a state the map should be zoomed in to the selected areas only*. Counted, it
was ten screens with four maps between them: the alerts list, its map, the area map, its state picker,
its list and its area details, an alert's details, the alert's own map, the notifications screen and the
radar. Two of them listed alerts, from two sources, and did not agree.

The switch is now **Now | Map**, and Map is one screen (`WeatherMapView`): a map that fills it and a panel
over its foot. **This replaces the three views of §3.3, the screens around an alert's details in
§12, and the screens of §17.** What those sections say about airtime, parts, holes and honesty still holds.

**One list** (`WeatherMapList`). The alerts this phone holds in full, over the place first; then each kind
of alert that only the area map shades, as one row saying how many areas and that its details never
arrived. An area an alert already covers is not listed twice. Two rules keep an old map from making
things up:

- From three hours old the map's age is orange, and the list says some of it may be over.
- A short-lived warning is dropped from an old map: a tornado, severe thunderstorm or similar warning
  after three hours, a flash flood warning after six. They have ended, and the map cannot say so.

The title answers first ("No alerts in Austin", "Tornado Warning covers Austin"), then the count for the
chosen states and the map's own time. "No alerts" is said only when Now's alerts line would say it with
the check mark; while something is unexplained and no alert covers the place, the title is "Alerts".

**The panel is one place that changes** (`WeatherMapFocus`): the list, an alert, a kind known only from the
map, the states, the radar. Each has the same ✕ back to the list. It folds to its title, stands at half
and pulls up to full, by its header only, because the list under it scrolls. The radar page has two heights
of its own, its header and its header with the details (§18.3); the other pages come back at the height they were
left at. On a wide screen, and on a small phone on its side, it stands at the side and does not fold.

**The map frames what the panel is about**, in the part the panel leaves free: the chosen states, the alert, the
place on the radar page's home view (§18.2). It frames once more after its size settles, or a warning opened from
another tab comes up on a map of the world. A tap on a shaded area opens it; on bare ground, it goes back to the
list. On the radar page a tap does nothing, on an alert either.

**Turning** goes by the setting for all maps, and the map can be tilted, on every page of it.

**A map moved by hand stays where it was put** (`WeatherMapCamera`, U-68) until the panel turns to something else,
other states are chosen or a warning is opened, the same one again included. An answer, a new panel height, or
Alerts on or off does not move it. While it is held, a round button over the panel brings back what the panel is
about; VoiceOver names it, "Show Texas". The radar page has "Back to Austin" in its place, and frames nothing that
is drawn (§18.2). Opening and closing details there does not move the map. Closing that page leaves the map where it
is, with the round button to bring back the chosen states.

**Another place** picked from the title's menu or Places sends the panel back to the list, except from the radar
page, which stays open and goes to the new place's home view. Until that place's page is built the map stays where
it is, and a move by hand meanwhile keeps it there; a place with no coordinate then turns the panel to the list.
Picking the place that is already selected does what "Back to Austin" does. Moving the map never changes the place,
Now or the alert list.

**Shaded areas are closed rings** (`MapOverlay.closedRing`). MapLibre cuts a fill at every map tile it crosses,
and cuts an open ring wrong: a sample tornado warning had a wedge unshaded over the middle of Austin while
its outline was whole. A warning's polygon arrives open, so the map closes it, for every tool.

**Three buttons on the map**: Alerts, Radar, the states, in that order on every page. The first two are layers. On
the radar page "Back to Austin" stands at the right end in place of the states, while there is a way to go. In a
narrow row its symbol goes first, then the word Alerts, then the word Radar, and then the town's name is cut.
Turning Radar on also opens its page (§18.2), and with the page open it turns radar off, as ✕ does. Radar is on the
map only while its page is open; the button is lit just then, and always reads "Radar". On that page every alert is
a gray line, and the chosen states are not shaded.

**States** are chosen in the panel, and the map follows each tap. My location's choice is remembered. A
saved place starts with its own state, and a change there lasts until the app closes.

**The bell** for the page's place is in the list, with the way to *Alert notifications*.

**Every way in leads here**: Now's alerts line, *See details* on a warning, the strip over the app (§20), a
notification, and the alerts row of the radio's page. The strip stands down while the panel is on its
list or on that warning, and not on the radar page.

**Asking** is unchanged: one tap, one request, its cost beside the button. Nothing is asked by opening or moving
the map, choosing a state or tapping an area. Refresh asks for the map of the chosen states, or for what is
wrong with the alert list; on the radar page it is that page's own ask, at every height of the panel (U-67,
U-71), and it is off where that has nothing to get.

Old and incomplete things are said in one color, `Color.weatherCaution`. The system orange is too faint
to read on white, so light mode has a darker one.

## 24. The weather radio, in plain words

The radio page was nine sections, and none of them said whether the thing was working. "36 zones", "up to
12", "Slot 5" and "Cached from the channel (23)" were on it, and the answer to *why is this old?* was not.
Rafael had asked for the whole tool to stop reading like the radio's insides; the page was drawn, and
approved as drawn. **This replaces the radio row of §10, the radio page of §12 and U-16, U-39 and U-53.**

**One answer** (`WeatherRadioStatus`), said by the last row on Now and by the top of the page, so the two
cannot disagree. Green is a promise that alerts are arriving, so it takes all of: heard live within 90
minutes, a Weather Service feed, an alert list held and current, and nothing missed or unexplained.
Everything short of that has its own words:

| Status | Says | When |
|---|---|---|
| `working` | "WX-AUS is working" | All of the above. A Weather Service office silent for over four hours is said in the line under it, and is not an alarm (§7.4) |
| `notHeard` | "Not hearing WX-AUS" | Nothing live for 90 minutes: stations are hourly, so at least one report was missed. Adds *What to check* |
| `mayMiss` | "Some alerts may be missing" | Something missed and unexplained, a list older than 3 h 15 min, or none at all. The line under it says which, below. Carries the ask, to the page's radio |
| `noFeed` | "WX-AUS isn't getting weather data" | It has never had a product to pass on |
| `offline` | "Your radio isn't connected" | The user's own radio, before anything about the other one |
| `noRadio`, `blocked` | "No weather radio heard yet", "Weather can't reach this phone" | None known; or the firmware, the channel, or two radios under one name |

**What `mayMiss` says under it**, on the page only. The first that holds, about the page's own radio, and
with none of the 30 seconds of §7.4:

| When | Under "Some alerts may be missing" | Asks for |
|---|---|---|
| No list held | That the list has not come yet | The list |
| A listed alert never arrived | "WX-AUS lists an alert this phone didn't get: Tornado Warning. It may cover this place." | That alert |
| The count shows a lost alert | "This phone missed an alert message from WX-AUS." | The list |
| The list is old | "The last full alert list is from 2:02 AM. A new one comes every 3 hours." | The list |
| Something else missed, all of it after the list | "Since 8:02 PM, this phone missed something from WX-AUS. It could have been an alert.", then on a new line "It could also have been a reading or a radar picture. The full alert list will tell. It comes every 3 hours, or ask for it now." | What §7.4 asks for |
| Something else missed, its time not known | The second of those sentences alone | The same |
| An unfinished upgrade, or a listed alert only another radio delivered | The line of an old list, with its time | The same |

**What comes, and how old it is.** Two lists, because this is the thing nobody could guess: *Comes by
itself* (alerts as they happen, the full list every 3 hours, stations every hour) and *Only when someone
asks* (forecast, the forecaster's points, radar, the alert map). Each row has its own time, orange past the
same age the rest of the tool uses. Under the second: who hears the answer, and what a request gives away
about the person asking. That was five lines of *How it works* at the foot of the page.

**What it covers** is the radio's stated circle on a map, and whether the place is in it. "Outside" is said
only on the evidence §6 asks for; short of that it says it is not certain.

**Weather radios** appears only with two or more, each saying when it was heard and whether it covers the
place. It moves up to second while the one in use is no good.

**Advanced** (`WeatherRadioAdvancedView`) has the rest: the channel and its slot, everything heard on it,
what this phone asked for, what it is holding, the radio's id, zones, offices and station cap, space weather
(from the text reports: it is about the sun and the radio, not the weather here), and *Delete saved weather*.

**What left**: alerts are on Map, and *Alert notifications* is in the menu under the place's name and under
the list on Map.

**The card and the page start from one position** (`WeatherToolModel.openingSample`). With no fix yet the
card in Tools fell back to where the phone last was and the page did not, so the card said "Austin" and
opened on "Choose a place".
