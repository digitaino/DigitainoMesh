# MeshCore One User Guide

MeshCore One is a messaging app designed for off-grid communication using MeshCore-compatible mesh networking radios.

## 1. Getting Started

### Prerequisites

- A **MeshCore-compatible BLE radio** (e.g., a companion radio or repeater).
- An iPhone running **iOS 18.0 or later**.

### Onboarding

1. **Welcome**: Launch the app and tap "Get Started".
2. **Permissions**: Grant permissions for **Notifications** and **Location**. Location is needed for sharing your position with other mesh users.
3. **Discovery**: The app will scan for nearby MeshCore devices using AccessorySetupKit. Select your device from the list.
4. **Pairing**: Follow the on-screen instructions to pair your device. Bluetooth permission is requested automatically by AccessorySetupKit during device discovery. You may be prompted to enter a device PIN (device-specific).
5. **Region**: Choose your region (detected from your location when available, or selected manually). This narrows the radio presets shown to ones that work in your area.
6. **Radio Preset**: Choose a starter radio preset to configure frequency, power, and bandwidth quickly.

---

## 2. Messaging

### Direct Messages

- Go to **Chats** tab.
- Tap to **square.and.pencil** menu button and select **New Chat**, or select an existing contact.
- Type your message and tap **Send**.
- **Delivery Status** (shown as text labels below outgoing messages):
  - **"Sending..."**: Message is pending or being transmitted to your radio.
  - **"Sent"**: Your radio has accepted the message and queued it for transmission.
  - **"Delivered"**: The recipient's radio has confirmed receipt of message.
  - **"Retrying..."**: The app is attempting to resend (first via direct routing, then falling back to flood routing once the direct attempts are exhausted), shown with a spinner indicator.
  - **"Failed"**: The message could not be delivered after multiple attempts (red bubble background with exclamation icon).

### @Mentions

Mention other contacts in group chats to get their attention:

1. Type **@** in the message input field while composing.
2. A dropdown will appear with matching contacts from your contacts list.
3. Select a contact to insert their name as a mention.
4. The mentioned contact will be notified of the message.
5. Mentions are highlighted in the message for easy identification.

**Tips**:
- Mentions work in all message types: direct messages, channels, and rooms.
- The dropdown shows contact names and node names.
- Filter suggestions by typing after **@**.

### Link Previews

MeshCore One automatically generates rich previews for URLs shared in messages:

1. Paste a URL into the message input (e.g., `https://example.com`).
2. The app will fetch metadata (title, description, image) when the message is sent.
3. Recipients see a preview card instead of just the raw URL.
4. Tap the preview card to open the link in Safari.
5. Toggle link previews on/off in **Settings** > **Chats**.

**Link Preview Settings** (Settings > Chats):
- **Link Previews**: Turn automatic preview generation on/off.
- **Show in Direct Messages**: Fetch and show previews in direct messages.
- **Show in Channels**: Fetch and show previews in channels.
- Preview cards are fetched on-demand when messages are loaded.

### Reactions

React to messages with emoji in direct chats and channels:

1. Long-press a message and pick a reaction, or use the emoji row when available.
2. Reactions appear as badges below the message bubble.
3. Tap a badge to see who reacted and the full reaction list.

### Message Details

Long-press a message to view more context without leaving the sheet:

1. Tap **Repeat Details** to expand repeat info inline.
2. Tap **View Path** to expand hop/path details inline.
3. Expanding a detail section automatically grows the sheet for readability.

### Muting Conversations

Mute notifications for individual conversations to reduce distractions:

1. In the **Chats** list, long-press the conversation you want to mute to open its context menu.
2. Tap **Mute**.
3. The conversation will show a **muted bell icon** to indicate it's muted.
4. You'll still receive messages, but no notifications will appear.
5. Long-press the conversation again and tap **Unmute** to re-enable notifications.

**Note**: Muted conversations still display unread message badges in the app, just not push notifications.

### Blocking Contacts

Block unwanted contacts to prevent receiving messages from them:

1. In the **Nodes** list, long-press the contact you want to block to open its context menu.
2. Tap **Block**.
3. The contact will be moved to **Blocked Contacts** section.
4. Blocked contacts cannot send you messages.
5. You can view and manage blocked contacts from the **Nodes** tab.
6. Long-press a blocked contact and tap **Unblock** to allow messages again.

**Note**: The Block option appears only for chat-type contacts; repeaters and room servers cannot be blocked (the option is hidden for these contact types).

### Retrying Failed Messages

If a message fails to deliver:

1. Tap the **Retry** button that appears below the failed message.
2. The app re-attempts direct routing first, then falls back to flood routing (broadcast to all nearby nodes) only after the direct attempts are exhausted (by default, 3 direct attempts followed by 1 flood attempt).
3. You'll see which of the four sends is going out: "2/4", "3/4", then "4/4" for the flood send.

### Group Channels

- MeshCore One supports up to the device's channel limit (commonly 8 slots).
- **Slot 0 (Public)**: A default public channel for open communication.
- **Private Channels**: Configure a channel with a name and a passphrase to create a private group. Others must use the same name and passphrase to join.

---

## 3. Room Conversations

Rooms are group conversations hosted on a Room Server node.

### Joining a Room

1. Go to **Nodes** tab.
2. Find a contact with the **Room** type (orange marker on map).
3. Tap to open the room conversation.
4. If the room requires authentication, you'll be prompted to enter credentials.

### Room Authentication

When connecting to a room that requires authentication:

1. An authentication sheet will appear automatically.
2. Enter the required credentials (username/password or authentication code).
3. If the room is already in your chat list but disconnected, tap it to show the authentication sheet and reconnect.
4. Once authenticated, you can send and receive messages.

### Room Features

- Messages are relayed through the room server.
- All participants can see messages from other members.
- Room servers can be public or require authentication.
- **Read-only** guests can view but not send messages.
- **Read/Write** guests can participate fully.
- To leave a room, long-press the room conversation in the Chats list to open its context menu and select **Delete**. This will remove the room, delete all messages, and remove the associated contact.

---

## 4. Contact Management

### Discovering Contacts

- Contacts are discovered when they "advertise" their presence on the mesh network.
- You can manually send an advertisement from the **Nodes** tab by going to the **ellipsis menu** (top right) > **Discover**.

### QR Code Sharing

Share your contact info or a channel via QR code:

#### Sharing Your Contact

1. Go to **Nodes** tab.
2. Tap the **ellipsis menu** (top right).
3. Select **Share My Contact**.
4. Show the QR code to another MeshCore One user.
5. They scan it to add you as a contact.

#### Sharing a Channel

1. Go to **Chats** tab.
2. Open the channel conversation you want to share.
3. Tap the **info button** (top right).
4. The QR code is displayed automatically in the channel info sheet.
5. The QR code contains the channel name and passphrase.
6. Others scan it to join the same channel.

#### Scanning a QR Code

1. Go to **Nodes** tab.
2. Tap the **ellipsis menu** (top right).
3. Select **Add Contact**.
4. Tap **Scan QR Code**.
5. Point your camera at a MeshCore One QR code.
6. The contact or channel is automatically added.

### Map View

- The **Map** tab shows the real-time location of your contacts (if they have chosen to share it).
- Markers are color-coded by node type:
  - **Coral**: Users/Chat nodes.
  - **Cyan**: Repeaters.
  - **Orange**: Room Servers.

#### Map Filters

Tap the **Filter** button on the map toolbar to choose which nodes appear:

- **Favorites**: Show only favorite contacts.
- **Discovered**: Also show discovered nodes that are not in your contact list.
- **Contacts**, **Repeaters**, **Rooms**: Show or hide each node type.

Choose **More Filters…** to open **Advanced Filters**:

- **Last Heard**: Show nodes by how long ago you last heard from them (adverts, messages, or pings). Pick a preset such as **2h**, or enter a **Minimum** and **Maximum** in minutes, hours, or days. For example, set only a maximum of 2 hours to see repeaters heard recently, or only a minimum of 1 day to find nodes that have gone quiet. The window rolls forward, so pins drop off the map as they age.
- **Hops**: Show nodes by how many repeaters sit between you and them. **Direct** shows nodes heard without a repeater (0 hops). Set a **Minimum** and **Maximum** (0–63) for a range such as 6–10 hops.

All filters combine, including with Favorites. While a Last Heard or Hops filter is on, nodes with no heard time or an unknown hop count are hidden. Each active advanced filter appears as a chip at the top of the map. Tap a chip to edit it, or tap its **✕** to clear it.

### Contact Actions

Long-press a node row to open its context menu, where you can perform quick actions:

- **Favorite / Unfavorite**: Mark the contact as a favorite or remove it from favorites.
- **Block / Unblock**: Block or unblock the contact (available only for chat-type contacts).
- **Delete**: Remove the contact.

### Discovery View

The Discovery view shows contacts that have been discovered on the mesh but not yet added to your device (when auto-add contacts is disabled).

1. Go to **Nodes** tab.
2. Tap the **ellipsis menu** (top right).
3. Select **Discover** (this opens the Discovery view).
4. You'll see a list of discovered contacts with an **Add** button next to each.
5. Tap **Add** to add a contact to your device.

From the Discovery view, you can also send an advertisement to let other mesh users discover you.

---

## 5. Repeater Status

Repeaters extend the range of your mesh network. You can view status information for nearby repeaters.

### Viewing Repeater Status

1. Go to **Nodes** tab.
2. Find a contact with the **Repeater** type (cyan marker on map).
3. Tap to open the repeater detail view.
4. Status is automatically requested when the view loads. You can refresh by pulling down or tapping the **refresh button** in the toolbar.

### Status Information

The status section displays:

- **Battery**: Current battery level and voltage.
- **Uptime**: How long the repeater has been running.
- **Clock**: Repeater's current time.
- **Last RSSI**: Received Signal Strength Indicator.
- **Last SNR**: Signal-to-noise ratio of the last communication.
- **Noise Floor**: Background radio noise level.
- **Packets Sent**: Total packets transmitted.
- **Packets Received**: Total packets received.

### Zero-Hop Ping

Use **Zero-Hop Ping** to measure direct-link health:

1. Open the repeater detail view.
2. Tap **Zero-Hop Ping**.
3. A result row shows round-trip time and SNR (if the repeater is directly reachable).

### Viewing Neighbors

1. From the repeater status view, find the **Neighbors** disclosure group.
2. Tap to expand and see all nodes the repeater can communicate with.
3. Neighbors are loaded on-demand when you first expand the section.
4. Each entry shows the public key prefix, last seen time, and SNR (color-coded: green for good, yellow for fair, red for poor signal).

### Viewing Telemetry

1. From the repeater status view, find the **Telemetry** disclosure group.
2. Tap to expand and see sensor data from the repeater.
3. Telemetry data is loaded on-demand when you first expand the section.
4. Available sensors may include temperature, voltage, and other environmental data depending on the repeater's configuration.

---

## 6. Settings

Access Settings from the **Settings** tab.

### Radio Configuration

- **Location** on Settings → Radio filters the preset list to nearby radios. It does not change frequency, bandwidth, spreading factor, or coding rate.
- Presets sit under Location. Repeat Mode stays on the preset section.
- Path Hash Size sits below Radio on firmware v10+. Larger hashes reduce routing collisions but limit hops.
- Advanced holds frequency, bandwidth, spreading factor, coding rate, and TX power. Apply those values together with **Apply Radio Settings**.

### Device Info

- View battery level, firmware version, and manufacturer details for your connected radio.
- The Device Info section is collapsible - tap to expand or collapse.

### Node Settings

- Set your **Node Name** (shown to other mesh users on the mesh network).
- Configure how your device behaves on the mesh.

### Advanced Settings

Advanced settings are available for power users:

1. Go to **Settings** tab.
2. Scroll to the bottom and tap **Advanced Settings**.

Advanced settings include:

- **Nodes Settings**: Configure auto-add behavior and other node management options.
- **Telemetry Settings**: Configure sensor data reporting.
- **Danger Zone**: Reset device, clear data, and other destructive operations.

---

## 7. Network Diagnostics Tools

MeshCore One includes powerful diagnostic tools for optimizing your mesh network performance and troubleshooting connectivity issues.

### Line of Sight Analysis

The Line of Sight (LoS) tool analyzes radio propagation between two points to help you determine if a reliable link is possible.

#### Accessing Line of Sight

1. Go to **Tools** tab.
2. Tap **Line of Sight**.
3. Choose the two points to analyze (your location, a contact, or a repeater).

#### Understanding the Analysis

The tool provides:

- **Terrain Profile**: Visual representation of terrain elevation between you and target
- **Fresnel Zone**: Visualization of the RF signal's optimal path (shown as curved lines)
- **Clearance Status**: Color-coded indicators:
  - **Green**: Clear line of sight, good signal expected
  - **Yellow**: Partial obstruction, signal may be degraded
  - **Red**: Obstructed path, poor signal or no connection likely
- **RF Parameters**: Calculated signal metrics:
  - **Path Loss**: Total path loss (free-space plus diffraction breakdown, in dB)
  - **Distance**: Distance between the two points
  - **First Fresnel Zone**: Worst Fresnel zone clearance percentage
  - **Obstructions**: Number of obstruction points along the path

#### Tips for Better Results

- Elevation data is fetched from Open-Meteo API (may require internet for first use)
- Move to higher ground if analysis shows obstruction
- Consider using repeaters to bypass obstacles
- Analysis assumes ideal conditions - real-world performance may vary

### Trace Path

Discover optimal routing paths through your mesh network with the Trace Path tool.

#### Using Trace Path

1. Go to **Tools** tab.
2. Tap **Trace Path**.
3. The app will discover available routes through repeaters to your target.
4. Review the suggested path with signal quality indicators.
5. Tap **Save Path** to store the route for future use.

#### Path Information

Each path shows:

- **Total Hops**: Number of repeaters in the path
- **Signal Quality**: Average SNR across the path (green/yellow/red)
- **Distance**: Total path length
- **Repeater Details**: For each hop:
  - Repeater name and public key prefix
  - SNR (signal quality)
  - Distance from previous hop

#### Saved Paths

1. Go to **Tools** tab.
2. Tap **Trace Path** > **Saved Paths**.
3. View all saved routing paths with statistics.
4. Tap a saved path to see details:
  - Path visualization on map
  - Signal quality per hop
  - Total distance and hops
5. Edit paths by selecting different repeaters or deleting entries.

### RX Log Viewer

Monitor live RF traffic and packet capture with the RX Log viewer.

#### Accessing RX Log

1. Go to **Tools** tab.
2. Tap **RX Log**.
3. The viewer starts capturing packets automatically.

#### Understanding RX Log

The log shows:

- **Timestamp**: When packet was received
- **Source**: Node ID that sent the packet
- **Destination**: Target node ID
- **Packet Type**: Message, control, telemetry, etc.
- **RSSI**: Signal strength
- **SNR**: Signal-to-noise ratio
- **Payload**: Packet content (if readable)

#### Features

- **Live Capture**: Real-time packet stream
- **Filter**: Filter by route and decryption status
- **Group Duplicates**: Collapse repeated packets into a single entry
- **Copy Payload**: Copy a packet's raw payload hex to the clipboard
- **Clear Log**: Delete the captured logs

#### Tips

- Useful for debugging connectivity issues
- Identify which repeaters are active on your network
- Detect interference or packet loss patterns
- Close viewer when done to save battery

---

### Weather

The Weather tool shows severe weather alerts, current conditions and the forecast for one place, from a MeshWX weather bot on the mesh. A bot is a chat node named `WX-<city>` (WX-AUS in Austin) that puts National Weather Service products on the `#meshwx` channel as compact binary messages; the app decodes them with tables it carries, so the tool works with no internet at all.

**Requirements**

- MeshCore companion firmware 1.15 or newer on the radio. Older firmware never delivers these packets; the tool tells you when that is the case.
- The `#meshwx` channel on the radio. Once your radio's channel list has loaded, the tool offers to add it; nothing is written until you tap **Add channel**, and only into a slot the radio confirms is empty.
- A bot in range. Bots advertise like any node. With more than one, the **Weather radio** page (the last row of **Now**) lists them and offers **Choose automatically**.

**Where it is**

Weather is the card at the top of **Tools**: the temperature where you are, today's high and low, and whether any alert covers you. Tap it and it opens into the full page. With no fresh reading for your location it is a plain **Weather** row.

**The place**

Weather is one page per place: swipe sideways, or tap the place's name at the top. The first page is your location; in the same menu, tap **Add or edit places…** to add a town, a ZIP or an airport code, to remove or reorder them, and to turn on a place's bell. A place under an alert says so in that list. Picking a place sends nothing.

**Now and Map**

The switch at the bottom chooses what you see. The round arrow at the top right asks the bot for what is missing or old on that view, or says that everything is current:

1. **Now** is the weather at the place, top to bottom:
   - a **warning** covering the place comes first, in red (tornado, extreme wind, flash flood, severe thunderstorm) or orange (any other warning), with how long is left; **See details** opens it on the map. Watches and advisories are a quieter row;
   - the temperature, sky, today's high and low and the wind, from the nearest fresh weather station, and under them how old that reading is and where it is from. The lines behind it run the way the wind blows, closer together the harder it does. Tap the temperature for the station, its distance, the time of the report and everything else it reported;
   - one line about alerts: **No alerts here** and as of when, or why the app can't tell, and how many are out nearby or in the wider area. A check mark means the app knows of nothing missed. Without it, and with **Since 8:02 PM, this phone missed something from WX-AUS** underneath, the list from 8:02 PM had no alerts here, but something sent after it never reached your phone, and it could have been an alert. Tap the line for the map, then **Ask for alerts**;
   - **This week**: the highs and lows of the days ahead as one band, colored by temperature. Tap it for each day in words, and for the point the forecast is for;
   - **From the forecaster**: the key points a Weather Service forecaster wrote, word for word, for the whole area their office covers. Tap one for the days it names as dates, a map of the area with any active alert about the same weather drawn on it, and what else the discussion says. They don't refresh by themselves: from six hours old the card says so and offers **Get the latest**;
   - **Radar**: one row, and a map when a recent picture has rain or snow on it. While a warning covers the place, the map comes before the forecast;
   - **Weather Service text reports**: the whole forecast discussion, the hazardous weather outlook, storm reports and rainfall totals for your state (which you can change). Long replies are shortened for radio, and a part that never arrives is marked;
   - the last row says whether the **weather radio** is working, in green, or what is wrong, in orange. Tap it for the page below.
2. **Map** is one map with one list under it. Pull the panel up for more of the list, or down for more of the map:
   - the list has every alert in the states you chose, those covering the place first. Tap one, or its shape on the map, and the map zooms to it while the panel shows how long is left, whether it covers your place, its details, and **Ask for full text**. **✕** goes back to the list;
   - when your phone missed something, a line above the list says what is known, with the button that asks for it. **Some alerts may be missing** means the app can't tell since when. **This phone missed an alert message** means the lost message was about an alert: a new one, a repeat or a cancellation. **WX-AUS lists an alert this phone didn't get** names the alert, and the button asks for that one;
   - an alert that says **Details not received** is known only as an area on the map. **Get the details** asks for the rest;
   - the first button on the map chooses the states, and the map zooms to them. The line under the title says when the map was made, in orange when it is old, and **Get the latest** says how many packets a new one costs;
   - **Alerts** and **Radar** turn each layer on and off. Radar opens a page of its own in the panel;
   - on the **radar** page you move and zoom the map as you like. Gray means no radar picture yet, clear means dry, and color means rain or snow. The blue button, **Get radar here**, gets radar for what is on your screen, for one packet. Pan to the gray edge and tap again to fill it. The button can also say **Get a newer picture** or **Get a sharper picture**. It is off as **Up to date** when there is nothing newer to get, and as **Zoom in to get radar** when the map shows too much ground for one picture;
   - every picture you get stays on the map for two hours and is fainter from half an hour. Where two overlap, the newest is on top. The time in the panel is that of the picture in the middle of the screen. Pictures other people asked for show up too;
   - moving the map sends nothing, and the map doesn't move when a picture arrives. If you move on before it does, a line says when it has, and **Show** goes back there. **Back to Austin**, with the name of your place, takes you home;
   - alerts are gray lines on the radar page and can't be tapped there. **✕** closes radar and takes the rain off the map, which stays where it is. Your pictures are back when you open radar again;
   - the last hour is behind the clock button, or pull the panel up. **Get the last hour of pictures** asks for the earlier ones in the middle of the screen, with the cost beside it. When there is enough to show, **Play** takes the clock's place and runs through the hour everywhere on your screen that has one. Tap or drag along the marks to stop on one; the last mark is the newest. A hollow mark is a time your phone has no picture of. While it plays, faint means the rain there is from another time. Playing sends nothing;
   - **Tell me about warnings here** is the bell for the place you are looking at.

**Is the weather radio working?**

The last row of **Now** opens the **Weather radio** page. The top says whether the bot is working, or what is wrong: it hasn't been heard for a while, your phone missed something, its alert list is old, or your own radio isn't connected.

**Some alerts may be missing**, in orange, means your phone missed something the bot sent, or the full alert list is old or hasn't come yet. The line under it says which. What was missed may only have been a reading or a radar picture. Tap the button under it to ask for the full alert list, or for the one alert that is missing; the answer usually settles it. You can also wait: the list comes every 3 hours, and with an up-to-date bot the hourly station report often settles it sooner.

Under that:

- **Comes by itself**: alerts as they happen, the full alert list every 3 hours, and weather stations every hour. Each shows when the last one came, in orange when it is old;
- **Only when someone asks**: the forecast, the forecaster's notes, radar and the alert map;
- **What it covers**: a map of its area, and whether your place is inside;
- **Weather radios**, when there is more than one to choose from;
- **Advanced**: the channel and everything heard on it, what this phone asked for and has saved, the bot's technical details, space weather, and **Delete saved weather**.

**Warnings on every screen**

While a warning covers where you are, or a place with its bell on, a red or orange strip stays at the top of every screen in the app. Tap it to open the warning, or **✕** to hide it; it comes back if the warning gets worse. To be told while the app is in the background, turn on the bell beside a place in **Places**, or under the list on **Map**. Warnings arrive only while your radio is connected and in range, so this is not a substitute for a NOAA weather radio or your phone's emergency alerts.

**How asking works**

Asking is public: a request goes out on `#meshwx`, and the answer comes back on `#meshwx` for every phone listening. The tool says so under the first ask button, labels answers somebody else asked for as theirs, and doesn't ask for anything the channel delivered in the last five minutes. It never asks on its own: one request per tap, five seconds apart, and one retry only if the bot has gone silent, after which it says the bot may be out of range. The bot's own broadcasts (warnings as they change, the alert list every three hours, station readings every hour) are kept whether or not the tool is open, and the last picture is shown with its age even with no radio connected. **Delete saved weather**, on the weather radio's page under **Advanced**, removes everything received from a bot.

## 8. iPad Experience

MeshCore One provides an optimized experience on iPad with split-view navigation and enhanced layouts.

### Split-View Navigation

On iPad, the app uses a split-view layout:

- **Left Panel**: List view (chats, nodes, tools, etc.)
- **Right Panel**: Detail view (conversation, contact details, map, etc.)
- **Independent Navigation**: Each panel has its own navigation stack
- **Responsive**: Automatically adjusts when rotating device or resizing window

#### Navigation Behavior

- Tapping an item in left panel opens it in right panel
- Right panel navigation doesn't affect left panel state
- Close right panel by tapping back button or swiping
- Both panels update independently when data changes

#### Tab Navigation

- Chats, Nodes, Tools, and Settings use split-view
- Map uses a single-pane layout with a full-screen map
- Chat conversation opens in right panel while chat list remains visible

### iPad-Specific Features

- **Enhanced Map**: Larger map view with more visible markers
- **Side-by-Side Chat**: View conversation list and chat simultaneously
- **Expanded Settings**: More space for configuration options
- **Keyboard Support**: Full keyboard shortcuts for common actions

### Orientation Support

- **Portrait / narrow widths**: The split view collapses to a single column (showing the list, with the sidebar overlaid or pushed in)
- **Landscape**: Side-by-side panels (list on left, detail on right)
- **Resize**: Drag divider to adjust panel sizes (when supported by iOS)

---

## 9. Troubleshooting

### Connection Issues

- Ensure your radio is powered on and within Bluetooth range of your iPhone.
- If the app loses connection, it will attempt to reconnect automatically.
- If you cannot pair, try "forgetting" the device in the app and in the iOS Bluetooth settings.

### Message Delivery Failures

- Mesh networking depends on line-of-sight and signal strength.
- If a message fails, try moving to a higher location or closer to a repeater.
- You can tap the **Retry** button on a failed message to resend using flood mode.

### Sync Issues

- If contacts or channels seem out of date, pull down on the list to refresh.
- The app shows a "Syncing..." indicator when synchronizing with your radio.

### Battery Drain

- Reduce transmit power if you don't need maximum range.
- Disable location sharing if you don't need others to see your position.
- The app uses Bluetooth Low Energy, which is designed for efficiency.
