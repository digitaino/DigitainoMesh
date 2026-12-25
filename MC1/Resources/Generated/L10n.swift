// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum L10n {
  public enum Chats {
    public enum Chats {
      /// Location: ChatsView.swift - Navigation title for main chat list
      public static let title = L10n.tr("Chats", "chats.title", fallback: "Chats")
      public enum Accessibility {
        /// Location: ChatsView.swift - VoiceOver announcement when viewing cached data offline
        public static let offlineAnnouncement = L10n.tr("Chats", "chats.accessibility.offlineAnnouncement", fallback: "Viewing cached data. Connect to device for updates.")
      }
      public enum Action {
        /// Location: ConversationContextMenuModifier.swift - Context-menu action to delete
        public static let delete = L10n.tr("Chats", "chats.action.delete", fallback: "Delete")
        /// Context-menu action to mark a conversation as unread
        public static let markAsUnread = L10n.tr("Chats", "chats.action.markAsUnread", fallback: "Unread")
        /// Location: ConversationContextMenuModifier.swift - Context-menu action to mute
        public static let mute = L10n.tr("Chats", "chats.action.mute", fallback: "Mute")
        /// Location: ConversationRowActions.swift - Context-menu action to pin a chat
        public static let pin = L10n.tr("Chats", "chats.action.pin", fallback: "Pin")
        /// Location: ConversationContextMenuModifier.swift - Context-menu action to unmute
        public static let unmute = L10n.tr("Chats", "chats.action.unmute", fallback: "Unmute")
        /// Location: ConversationRowActions.swift - Context-menu action to unpin a chat
        public static let unpin = L10n.tr("Chats", "chats.action.unpin", fallback: "Unpin")
      }
      public enum Alert {
        public enum LeaveRoom {
          /// Location: ChatsView.swift - Button to confirm leaving a room
          public static let confirm = L10n.tr("Chats", "chats.alert.leaveRoom.confirm", fallback: "Leave")
          /// Location: ChatsView.swift - Alert message explaining what leaving a room does
          public static let message = L10n.tr("Chats", "chats.alert.leaveRoom.message", fallback: "This will remove the room from your chat list, delete all room messages, and remove the associated contact.")
          /// Location: ChatsView.swift - Alert title for leaving a room
          public static let title = L10n.tr("Chats", "chats.alert.leaveRoom.title", fallback: "Leave Room")
        }
        public enum UnableToSend {
          /// Location: ChatConversationView.swift - Alert message when message send fails
          public static let message = L10n.tr("Chats", "chats.alert.unableToSend.message", fallback: "Please ensure your device is connected and try again.")
          /// Location: ChatConversationView.swift - Alert title when message send fails
          public static let title = L10n.tr("Chats", "chats.alert.unableToSend.title", fallback: "Unable to Send")
        }
      }
      public enum BlockSender {
        /// Location: BlockSenderSheet.swift - Purpose: Destructive block button
        public static let blockAnyway = L10n.tr("Chats", "chats.blockSender.blockAnyway", fallback: "Block")
        /// Location: BlockSenderSheet.swift - Purpose: Cancel button
        public static let cancel = L10n.tr("Chats", "chats.blockSender.cancel", fallback: "Cancel")
        /// Location: BlockSenderSheet.swift - Purpose: Explanation of name-based blocking limitation
        public static let limitation = L10n.tr("Chats", "chats.blockSender.limitation", fallback: "Channel messages don't include sender identity. This block matches by name only — the sender could change their name to bypass it.")
        /// Location: BlockSenderSheet.swift - Purpose: Section header when matching contacts found
        public static let matchingContacts = L10n.tr("Chats", "chats.blockSender.matchingContacts", fallback: "The following contacts share this name. Select any you also want to block:")
        /// Location: BlockSenderSheet.swift - Purpose: Sheet title with sender name
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.blockSender.title", String(describing: p1), fallback: "Block \"%@\"")
        }
      }
      public enum Channel {
        /// Location: ChatConversationView.swift - Fallback channel name format - %d is channel index
        public static func defaultName(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.channel.defaultName", p1, fallback: "Channel %d")
        }
        /// Location: ChatConversationType.swift - Channel header subtitle when a flood region is active - %@ is the region name
        public static func headerRegion(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.channel.headerRegion", String(describing: p1), fallback: "Region: %@")
        }
        /// Location: ChatConversationView.swift - Header subtitle for private channels
        public static let typePrivate = L10n.tr("Chats", "chats.channel.typePrivate", fallback: "Private Channel")
        /// Location: ChatConversationView.swift - Header subtitle for public channels
        public static let typePublic = L10n.tr("Chats", "chats.channel.typePublic", fallback: "Public Channel")
        public enum EmptyState {
          /// Location: ChatConversationView.swift - Empty state message
          public static let noMessages = L10n.tr("Chats", "chats.channel.emptyState.noMessages", fallback: "No messages yet")
          /// Location: ChatConversationView.swift - Empty state description for private channel
          public static let privateDescription = L10n.tr("Chats", "chats.channel.emptyState.privateDescription", fallback: "This is a private channel")
          /// Location: ChatConversationView.swift - Empty state description for public channel
          public static let publicDescription = L10n.tr("Chats", "chats.channel.emptyState.publicDescription", fallback: "This is a public broadcast channel")
        }
      }
      public enum ChannelInfo {
        /// Location: ChannelInfoSheet.swift - Clear messages button
        public static let clearMessagesButton = L10n.tr("Chats", "chats.channelInfo.clearMessagesButton", fallback: "Clear Messages")
        /// Location: ChannelInfoSheet.swift - Button to copy secret key
        public static let copy = L10n.tr("Chats", "chats.channelInfo.copy", fallback: "Copy")
        /// Location: ChannelInfoSheet.swift - Delete channel button
        public static let deleteButton = L10n.tr("Chats", "chats.channelInfo.deleteButton", fallback: "Delete Channel")
        /// Location: ChannelInfoSheet.swift - Footer explaining delete action
        public static let deleteFooter = L10n.tr("Chats", "chats.channelInfo.deleteFooter", fallback: "Deleting removes this channel from your device. You can rejoin later if you have the secret key.")
        /// Location: ChannelInfoSheet.swift - Section header for manual sharing
        public static let manualSharing = L10n.tr("Chats", "chats.channelInfo.manualSharing", fallback: "Manual Sharing")
        /// Location: ChannelInfoSheet.swift - Footer explaining manual sharing
        public static let manualSharingFooter = L10n.tr("Chats", "chats.channelInfo.manualSharingFooter", fallback: "Share the channel name and this secret key for others to join manually.")
        /// Location: ChannelInfoSheet.swift - Purpose: Region row label
        public static let region = L10n.tr("Chats", "chats.channelInfo.region", fallback: "Region")
        /// Location: ChannelInfoSheet.swift - QR code instruction text
        public static let scanToJoin = L10n.tr("Chats", "chats.channelInfo.scanToJoin", fallback: "Scan to join this channel")
        /// Location: ChannelInfoSheet.swift - Label for secret key
        public static let secretKey = L10n.tr("Chats", "chats.channelInfo.secretKey", fallback: "Secret Key")
        /// Location: ChannelInfoSheet.swift - Section header for QR sharing
        public static let shareChannel = L10n.tr("Chats", "chats.channelInfo.shareChannel", fallback: "Share Channel")
        public enum ChannelType {
          /// Location: ChannelInfoSheet.swift - Channel type label for hashtag channel
          public static let hashtag = L10n.tr("Chats", "chats.channelInfo.channelType.hashtag", fallback: "Hashtag Channel")
          /// Location: ChannelInfoSheet.swift - Channel type label for private channel
          public static let `private` = L10n.tr("Chats", "chats.channelInfo.channelType.private", fallback: "Private Channel")
          /// Location: ChannelInfoSheet.swift - Channel type label for public channel
          public static let `public` = L10n.tr("Chats", "chats.channelInfo.channelType.public", fallback: "Public Channel")
        }
        public enum ClearMessagesConfirm {
          /// Location: ChannelInfoSheet.swift - Clear messages confirmation dialog message
          public static let message = L10n.tr("Chats", "chats.channelInfo.clearMessagesConfirm.message", fallback: "All messages in this channel will be permanently deleted. The channel will remain active.")
          /// Location: ChannelInfoSheet.swift - Clear messages confirmation dialog title
          public static let title = L10n.tr("Chats", "chats.channelInfo.clearMessagesConfirm.title", fallback: "Clear Messages?")
        }
        public enum DeleteConfirm {
          /// Location: ChannelInfoSheet.swift - Confirmation dialog message
          public static let message = L10n.tr("Chats", "chats.channelInfo.deleteConfirm.message", fallback: "This will remove the channel from your device and delete all local messages. This action cannot be undone.")
          /// Location: ChannelInfoSheet.swift - Confirmation dialog title
          public static let title = L10n.tr("Chats", "chats.channelInfo.deleteConfirm.title", fallback: "Delete Channel")
        }
        public enum DeleteFailed {
          /// Location: ChatsView.swift - Alert title when channel deletion fails
          public static let title = L10n.tr("Chats", "chats.channelInfo.deleteFailed.title", fallback: "Channel Deletion Failed")
        }
        public enum Region {
          /// Location: RegionManagementView.swift - Purpose: Add manually button
          public static let addManually = L10n.tr("Chats", "chats.channelInfo.region.addManually", fallback: "Add Manually")
          /// Location: AddRegionView.swift - Purpose: Text field placeholder
          public static let addRegionPlaceholder = L10n.tr("Chats", "chats.channelInfo.region.addRegionPlaceholder", fallback: "Region name")
          /// Location: AddRegionView.swift - Purpose: Navigation title
          public static let addRegionTitle = L10n.tr("Chats", "chats.channelInfo.region.addRegionTitle", fallback: "Add Region")
          /// Location: RegionDiscoveryResultsView.swift - Purpose: Add selected regions button
          public static let addSelected = L10n.tr("Chats", "chats.channelInfo.region.addSelected", fallback: "Add")
          /// Location: ChannelInfoSheet.swift - Purpose: Region value when no scope set
          public static let allRegions = L10n.tr("Chats", "chats.channelInfo.region.allRegions", fallback: "Unscoped")
          /// Location: ChannelInfoSheet.swift - Purpose: Discover button
          public static let discover = L10n.tr("Chats", "chats.channelInfo.region.discover", fallback: "Discover Nearby Regions")
          /// Location: ChannelInfoSheet.swift - Purpose: Discover button loading state
          public static let discovering = L10n.tr("Chats", "chats.channelInfo.region.discovering", fallback: "Discovering…")
          /// Location: AddRegionView.swift - Purpose: Duplicate error
          public static let duplicate = L10n.tr("Chats", "chats.channelInfo.region.duplicate", fallback: "This region is already in your list.")
          /// Location: ChannelInfoSheet.swift - Purpose: Couldn't load nearby repeater list
          public static let errLoadingRepeaters = L10n.tr("Chats", "chats.channelInfo.region.errLoadingRepeaters", fallback: "Couldn't load nearby repeaters")
          /// Location: ChannelInfoSheet.swift - Purpose: Some queries failed because radio contact list is full
          public static let errRadioContactsFull = L10n.tr("Chats", "chats.channelInfo.region.errRadioContactsFull", fallback: "Radio contact list is full — some repeaters could not be queried")
          /// Location: ChannelInfoSheet.swift - Purpose: Explanation shown when no regions exist
          public static let explanation = L10n.tr("Chats", "chats.channelInfo.region.explanation", fallback: "Limit messages to a geographic area")
          /// Location: AddRegionView.swift - Purpose: Validation error
          public static let invalidName = L10n.tr("Chats", "chats.channelInfo.region.invalidName", fallback: "Region names can only contain letters, numbers, and hyphens.")
          /// Location: RegionManagementView.swift - Purpose: Navigation title
          public static let manage = L10n.tr("Chats", "chats.channelInfo.region.manage", fallback: "Regions")
          /// Location: RegionManagementView.swift - Purpose: Manage regions link
          public static let manageRegions = L10n.tr("Chats", "chats.channelInfo.region.manageRegions", fallback: "Manage Regions")
          /// Location: RegionManagementView.swift - Purpose: Validation error when a region name exceeds the firmware byte cap
          public static func nameTooLong(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.channelInfo.region.nameTooLong", p1, fallback: "Region names are limited to %d bytes.")
          }
          /// Location: RegionDiscoveryResultsView.swift - Purpose: No new regions found
          public static let noNewRegions = L10n.tr("Chats", "chats.channelInfo.region.noNewRegions", fallback: "No new regions found")
          /// Location: RegionManagementView.swift - Purpose: Empty state title
          public static let noRegions = L10n.tr("Chats", "chats.channelInfo.region.noRegions", fallback: "No regions added")
          /// Location: RegionManagementView.swift - Purpose: Empty state description
          public static let noRegionsDescription = L10n.tr("Chats", "chats.channelInfo.region.noRegionsDescription", fallback: "Discover regions from nearby repeaters or add them manually.")
          /// Location: RegionDiscoveryResultsView.swift - Purpose: No repeaters responded
          public static let noRepeatersResponded = L10n.tr("Chats", "chats.channelInfo.region.noRepeatersResponded", fallback: "No repeaters responded")
          /// Location: ChannelInfoSheet.swift - Purpose: Region value when no regions configured
          public static let notConfigured = L10n.tr("Chats", "chats.channelInfo.region.notConfigured", fallback: "Not configured")
          /// Location: ChannelInfoSheet.swift - Purpose: Private region label
          public static let `private` = L10n.tr("Chats", "chats.channelInfo.region.private", fallback: "Private")
          /// Location: ChatConversationType.swift - Purpose: Subtitle suffix when channel region matches the device default flood scope
          public static func scopedDefault(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.channelInfo.region.scopedDefault", String(describing: p1), fallback: "%@ (default)")
          }
          /// Location: ChannelInfoSheet.swift - Purpose: Picker row and summary when channel inherits the device default flood scope
          public static func useDefaultFormat(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.channelInfo.region.useDefaultFormat", String(describing: p1), fallback: "%@ (default)")
          }
        }
      }
      public enum ChannelOptions {
        /// Location: ChannelOptionsSheet.swift - Loading indicator text
        public static let loading = L10n.tr("Chats", "chats.channelOptions.loading", fallback: "Loading channels...")
        /// Location: ChannelOptionsSheet.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.channelOptions.title", fallback: "New Channel")
        public enum CreatePrivate {
          /// Location: ChannelOptionsSheet.swift - Create private channel option description
          public static let description = L10n.tr("Chats", "chats.channelOptions.createPrivate.description", fallback: "Generate a secret key and QR code to share")
          /// Location: ChannelOptionsSheet.swift - Create private channel option title
          public static let title = L10n.tr("Chats", "chats.channelOptions.createPrivate.title", fallback: "Create a Private Channel")
        }
        public enum Footer {
          /// Location: ChannelOptionsSheet.swift - Footer when public channel already exists
          public static let hasPublic = L10n.tr("Chats", "chats.channelOptions.footer.hasPublic", fallback: "The public channel is already configured on slot 0.")
          /// Location: ChannelOptionsSheet.swift - Footer when all slots are in use
          public static let noSlots = L10n.tr("Chats", "chats.channelOptions.footer.noSlots", fallback: "All channel slots are in use. Delete an existing channel to add a new one.")
        }
        public enum JoinHashtag {
          /// Location: ChannelOptionsSheet.swift - Join hashtag channel option description
          public static let description = L10n.tr("Chats", "chats.channelOptions.joinHashtag.description", fallback: "Public channel anyone can join by name")
          /// Location: ChannelOptionsSheet.swift - Join hashtag channel option title
          public static let title = L10n.tr("Chats", "chats.channelOptions.joinHashtag.title", fallback: "Join a Hashtag Channel")
        }
        public enum JoinPrivate {
          /// Location: ChannelOptionsSheet.swift - Join private channel option description
          public static let description = L10n.tr("Chats", "chats.channelOptions.joinPrivate.description", fallback: "Enter channel name and secret key")
          /// Location: ChannelOptionsSheet.swift - Join private channel option title
          public static let title = L10n.tr("Chats", "chats.channelOptions.joinPrivate.title", fallback: "Join a Private Channel")
        }
        public enum JoinPublic {
          /// Location: ChannelOptionsSheet.swift - Join public channel option description
          public static let description = L10n.tr("Chats", "chats.channelOptions.joinPublic.description", fallback: "The default public channel")
          /// Location: ChannelOptionsSheet.swift - Join public channel option title
          public static let title = L10n.tr("Chats", "chats.channelOptions.joinPublic.title", fallback: "Join the Public Channel")
        }
        public enum ScanQR {
          /// Location: ChannelOptionsSheet.swift - Scan QR code option description
          public static let description = L10n.tr("Chats", "chats.channelOptions.scanQR.description", fallback: "Join a channel by scanning its QR code")
          /// Location: ChannelOptionsSheet.swift - Scan QR code option title
          public static let title = L10n.tr("Chats", "chats.channelOptions.scanQR.title", fallback: "Scan a QR Code")
        }
        public enum Section {
          /// Location: ChannelOptionsSheet.swift - Section header for private channels
          public static let `private` = L10n.tr("Chats", "chats.channelOptions.section.private", fallback: "Private Channels")
          /// Location: ChannelOptionsSheet.swift - Section header for public channels
          public static let `public` = L10n.tr("Chats", "chats.channelOptions.section.public", fallback: "Public Channels")
        }
      }
      public enum Common {
        /// Location: Various - Cancel button (use L10n.Localizable.Common.cancel)
        public static let cancel = L10n.tr("Chats", "chats.common.cancel", fallback: "Cancel")
        /// Location: Various - Done button (use L10n.Localizable.Common.done)
        public static let done = L10n.tr("Chats", "chats.common.done", fallback: "Done")
        /// Location: ChatConversationView.swift - Conversation toolbar Info button
        public static let info = L10n.tr("Chats", "chats.common.info", fallback: "Info")
        /// Location: Various - OK button (use L10n.Localizable.Common.ok)
        public static let ok = L10n.tr("Chats", "chats.common.ok", fallback: "OK")
      }
      public enum Compose {
        /// Location: ChatsView.swift - Button to create or join a channel
        public static let newChannel = L10n.tr("Chats", "chats.compose.newChannel", fallback: "New Channel")
        /// Location: ChatsView.swift - Button to start a new direct chat
        public static let newChat = L10n.tr("Chats", "chats.compose.newChat", fallback: "New Chat")
        /// Location: ChatsView.swift - Menu label for new message options
        public static let newMessage = L10n.tr("Chats", "chats.compose.newMessage", fallback: "New Message")
      }
      public enum ConnectionStatus {
        /// Location: ChatConversationView.swift - Connection status format for direct path - %d is hop count
        public static func direct(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.connectionStatus.direct", p1, fallback: "Direct • %d hops")
        }
        /// Location: ChatConversationView.swift - Connection status for flood routed contacts
        public static let floodRouting = L10n.tr("Chats", "chats.connectionStatus.floodRouting", fallback: "Flood routing")
      }
      public enum ContactInfo {
        /// Location: ChatConversationView.swift - Label showing contact has location
        public static let hasLocation = L10n.tr("Chats", "chats.contactInfo.hasLocation", fallback: "Has location")
      }
      public enum ContactMatch {
        /// Location: ContactMatchRow.swift - Purpose: Public key label
        public static func key(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.contactMatch.key", String(describing: p1), fallback: "Key: %@")
        }
        public enum Accessibility {
          /// Location: ContactMatchRow.swift - Purpose: Accessibility value when contact is not selected
          public static let notSelected = L10n.tr("Chats", "chats.contactMatch.accessibility.notSelected", fallback: "Not selected")
          /// Location: ContactMatchRow.swift - Purpose: Accessibility value when contact is selected
          public static let selected = L10n.tr("Chats", "chats.contactMatch.accessibility.selected", fallback: "Selected")
        }
      }
      public enum ContactPicker {
        /// Location: ShareContactPickerSheet.swift - Empty state when no contacts are available to share
        public static let emptyState = L10n.tr("Chats", "chats.contactPicker.emptyState", fallback: "No contacts to share")
        /// Location: ShareContactPickerSheet.swift - Navigation title for the share-contact picker
        public static let title = L10n.tr("Chats", "chats.contactPicker.title", fallback: "Share Contact")
        public enum Search {
          /// Location: ShareContactPickerSheet.swift - Search placeholder for the contact picker
          public static let placeholder = L10n.tr("Chats", "chats.contactPicker.search.placeholder", fallback: "Search contacts")
        }
      }
      public enum CreatePrivate {
        /// Location: CreatePrivateChannelView.swift - Text field placeholder for channel name
        public static let channelName = L10n.tr("Chats", "chats.createPrivate.channelName", fallback: "Channel Name")
        /// Location: CreatePrivateChannelView.swift - Button to create channel
        public static let createButton = L10n.tr("Chats", "chats.createPrivate.createButton", fallback: "Create Channel")
        /// Location: CreatePrivateChannelView.swift - Footer explaining generated secret
        public static let secretFooter = L10n.tr("Chats", "chats.createPrivate.secretFooter", fallback: "A random secret key has been generated. You'll be able to share it via QR code after creating the channel.")
        /// Location: CreatePrivateChannelView.swift - Footer explaining manual sharing
        public static let shareManuallyFooter = L10n.tr("Chats", "chats.createPrivate.shareManuallyFooter", fallback: "Share the channel name and this secret key with others. They'll need both to join.")
        /// Location: CreatePrivateChannelView.swift - Title when creating channel
        public static let titleCreate = L10n.tr("Chats", "chats.createPrivate.titleCreate", fallback: "Create Private Channel")
        /// Location: CreatePrivateChannelView.swift - Title when sharing created channel
        public static let titleShare = L10n.tr("Chats", "chats.createPrivate.titleShare", fallback: "Share Private Channel")
        public enum Section {
          /// Location: CreatePrivateChannelView.swift - Section header for channel details
          public static let details = L10n.tr("Chats", "chats.createPrivate.section.details", fallback: "Channel Details")
          /// Location: CreatePrivateChannelView.swift - Section header for generated secret
          public static let secret = L10n.tr("Chats", "chats.createPrivate.section.secret", fallback: "Generated Secret")
          /// Location: CreatePrivateChannelView.swift - Section header for manual sharing
          public static let shareManually = L10n.tr("Chats", "chats.createPrivate.section.shareManually", fallback: "Share Manually")
        }
      }
      public enum Divider {
        /// Location: NewMessagesDividerView.swift - Label for new messages divider
        public static let newMessages = L10n.tr("Chats", "chats.divider.newMessages", fallback: "New Messages")
        /// Location: NewMessagesDividerView.swift - VoiceOver label for new messages divider
        public static let newMessagesAccessibility = L10n.tr("Chats", "chats.divider.newMessagesAccessibility", fallback: "New messages divider")
      }
      public enum EmptyState {
        /// Location: ChatsView.swift - Split view placeholder when no conversation selected
        public static let selectConversation = L10n.tr("Chats", "chats.emptyState.selectConversation", fallback: "Select a conversation")
        /// Location: ChatConversationView.swift - Empty state text prompting user to start chatting
        public static let startConversation = L10n.tr("Chats", "chats.emptyState.startConversation", fallback: "Start a conversation")
        public enum NoChannels {
          /// Location: ChatsView.swift - Description when no channels
          public static let description = L10n.tr("Chats", "chats.emptyState.noChannels.description", fallback: "Join or create a channel")
          /// Location: ChatsView.swift - Title when no channels
          public static let title = L10n.tr("Chats", "chats.emptyState.noChannels.title", fallback: "No Channels")
        }
        public enum NoConversations {
          /// Location: ChatsView.swift - Description when no conversations exist
          public static let description = L10n.tr("Chats", "chats.emptyState.noConversations.description", fallback: "Start a conversation from the Nodes tab")
          /// Location: ChatsView.swift - Title when no conversations exist
          public static let title = L10n.tr("Chats", "chats.emptyState.noConversations.title", fallback: "No Conversations")
        }
        public enum NoDirectMessages {
          /// Location: ChatsView.swift - Description when no direct messages
          public static let description = L10n.tr("Chats", "chats.emptyState.noDirectMessages.description", fallback: "Start a chat from the Nodes tab")
          /// Location: ChatsView.swift - Title when no direct messages
          public static let title = L10n.tr("Chats", "chats.emptyState.noDirectMessages.title", fallback: "No Direct Messages")
        }
        public enum NoRooms {
          /// Location: ChatsView.swift - Description when no rooms exist
          public static let description = L10n.tr("Chats", "chats.emptyState.noRooms.description", fallback: "Join a room from the Nodes tab")
          /// Location: ChatsView.swift - Title when no rooms exist
          public static let title = L10n.tr("Chats", "chats.emptyState.noRooms.title", fallback: "No Rooms")
        }
        public enum NoUnread {
          /// Location: ChatsView.swift - Description when no unread messages
          public static let description = L10n.tr("Chats", "chats.emptyState.noUnread.description", fallback: "You're all caught up")
          /// Location: ChatsView.swift - Title when no unread messages
          public static let title = L10n.tr("Chats", "chats.emptyState.noUnread.title", fallback: "No Unread Messages")
        }
      }
      public enum Error {
        /// Location: ChatViewModel+Messages.swift - Error banner when fetching the conversation list fails
        public static let loadConversationsFailed = L10n.tr("Chats", "chats.error.loadConversationsFailed", fallback: "Couldn't load conversations.")
        /// Location: ChatConversationView.swift - Error when loading older messages fails
        public static let loadOlderMessagesFailed = L10n.tr("Chats", "chats.error.loadOlderMessagesFailed", fallback: "Failed to load older messages")
        /// Location: ChannelInfoSheet.swift - Error when device not connected
        public static let noDeviceConnected = L10n.tr("Chats", "chats.error.noDeviceConnected", fallback: "No device connected")
        /// Location: ConversationActionError.swift - Error when the radio is disconnected and a conversation delete is attempted
        public static let notConnectedToDelete = L10n.tr("Chats", "chats.error.notConnectedToDelete", fallback: "Connect to your radio to delete this conversation.")
        /// Location: ChatViewModel - Error when saving a chat pin fails
        public static let pinSaveFailed = L10n.tr("Chats", "chats.error.pinSaveFailed", fallback: "Couldn't save the pin. Try again.")
        /// Error when saving a conversation's read state fails
        public static let readStateSaveFailed = L10n.tr("Chats", "chats.error.readStateSaveFailed", fallback: "Couldn't save the read state. Try again.")
        /// Location: ChatViewModel - Error when persisting a queued send fails (SwiftData write error)
        public static let sendQueuePersistFailed = L10n.tr("Chats", "chats.error.sendQueuePersistFailed", fallback: "Couldn't queue your message. Try again.")
        /// Location: ChannelInfoSheet.swift - Error when services unavailable
        public static let servicesUnavailable = L10n.tr("Chats", "chats.error.servicesUnavailable", fallback: "Services not available")
        public enum Banner {
          /// Location: ErrorBannerModifier.swift - Accessibility hint announcing that tapping the banner dismisses it
          public static let dismissAccessibilityHint = L10n.tr("Chats", "chats.error.banner.dismissAccessibilityHint", fallback: "Tap to dismiss")
        }
      }
      public enum Filter {
        /// Location: ChatsView.swift - Filter option for all conversations
        public static let all = L10n.tr("Chats", "chats.filter.all", fallback: "All")
        /// Location: ChatsView.swift - Filter option for channels
        public static let channels = L10n.tr("Chats", "chats.filter.channels", fallback: "Channels")
        /// Location: ChatsView.swift - Button to clear active filter
        public static let clear = L10n.tr("Chats", "chats.filter.clear", fallback: "Clear Filter")
        /// Location: ChatsView.swift - Filter option for direct messages
        public static let directMessages = L10n.tr("Chats", "chats.filter.directMessages", fallback: "DMs")
        /// Location: ChatsView.swift - Filter option for rooms
        public static let rooms = L10n.tr("Chats", "chats.filter.rooms", fallback: "Rooms")
        /// Location: ChatsView.swift - Filter menu title
        public static let title = L10n.tr("Chats", "chats.filter.title", fallback: "Filter")
        /// Location: ChatsView.swift - Filter option for unread conversations
        public static let unread = L10n.tr("Chats", "chats.filter.unread", fallback: "Unread")
      }
      public enum ImageViewer {
        /// Location: FullScreenImageViewer.swift - Close button label
        public static let close = L10n.tr("Chats", "chats.imageViewer.close", fallback: "Close")
        /// Location: FullScreenImageViewer.swift - Share button label
        public static let share = L10n.tr("Chats", "chats.imageViewer.share", fallback: "Image")
      }
      public enum InlineImage {
        /// Location: InlineImageView.swift - Accessibility label for animated image
        public static let animatedAccessibility = L10n.tr("Chats", "chats.inlineImage.animatedAccessibility", fallback: "Animated image")
        /// Location: InlineImageFragmentView.swift - VoiceOver identity for a failed inline image
        public static let failedLabel = L10n.tr("Chats", "chats.inlineImage.failedLabel", fallback: "Image failed to load")
        /// Location: InlineImageView.swift - Accessibility label for static image
        public static let imageAccessibility = L10n.tr("Chats", "chats.inlineImage.imageAccessibility", fallback: "Image")
        /// Location: UnifiedMessageBubble.swift - Accessibility hint for retry button
        public static let retryHint = L10n.tr("Chats", "chats.inlineImage.retryHint", fallback: "Double tap to retry loading image")
        /// Location: InlineImageView.swift - Accessibility hint for tap to view full screen
        public static let tapHint = L10n.tr("Chats", "chats.inlineImage.tapHint", fallback: "Double tap to view full screen")
        /// Location: UnifiedMessageBubble.swift - Tap to retry loading failed image
        public static let tapToRetry = L10n.tr("Chats", "chats.inlineImage.tapToRetry", fallback: "Tap to retry")
      }
      public enum Input {
        /// Location: ChatInputBar.swift - Accessibility hint for text input
        public static let accessibilityHint = L10n.tr("Chats", "chats.input.accessibilityHint", fallback: "Type your message here")
        /// Location: ChatInputBar.swift - Accessibility label for text input
        public static let accessibilityLabel = L10n.tr("Chats", "chats.input.accessibilityLabel", fallback: "Message input")
        /// Location: ChatInputBar.swift - Accessibility label for character count - %d is current, %d is max
        public static func characterCount(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.input.characterCount", p1, p2, fallback: "%d of %d characters")
        }
        /// Location: ChatInputBar.swift - Accessibility label for encrypted indicator
        public static let encrypted = L10n.tr("Chats", "chats.input.encrypted", fallback: "Encrypted")
        /// Location: ChatInputBar.swift - Accessibility label for not encrypted indicator
        public static let notEncrypted = L10n.tr("Chats", "chats.input.notEncrypted", fallback: "Not encrypted")
        /// Location: ChatInputBar.swift - Accessibility hint when over character limit - %d is characters to remove
        public static func removeCharacters(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.input.removeCharacters", p1, fallback: "Remove %d characters to send")
        }
        /// Location: ChatInputBar.swift - Accessibility hint when not connected
        public static let requiresConnection = L10n.tr("Chats", "chats.input.requiresConnection", fallback: "Requires radio connection")
        /// Location: ChatInputBar.swift - Accessibility label for send button
        public static let sendMessage = L10n.tr("Chats", "chats.input.sendMessage", fallback: "Send message")
        /// Location: ChatInputBar.swift - Accessibility hint when ready to send
        public static let tapToSend = L10n.tr("Chats", "chats.input.tapToSend", fallback: "Tap to send your message")
        /// Location: ChatInputBar.swift - Accessibility label when message too long
        public static let tooLong = L10n.tr("Chats", "chats.input.tooLong", fallback: "Message too long")
        /// Location: ChatInputBar.swift - Accessibility hint when message is empty
        public static let typeFirst = L10n.tr("Chats", "chats.input.typeFirst", fallback: "Type a message first")
        public enum Placeholder {
          /// Location: ChatConversationView.swift - Input bar placeholder for direct messages
          public static let directMessage = L10n.tr("Chats", "chats.input.placeholder.directMessage", fallback: "Direct Message")
        }
        public enum ShareButton {
          /// Location: ChatShareMenu.swift - Accessibility label for the share (plus) button
          public static let accessibilityLabel = L10n.tr("Chats", "chats.input.shareButton.accessibilityLabel", fallback: "Share")
        }
      }
      public enum JoinFromMessage {
        /// Location: JoinHashtagFromMessageView.swift - Description of hashtag channels
        public static let description = L10n.tr("Chats", "chats.joinFromMessage.description", fallback: "Hashtag channels are public. Anyone can join by entering the same name.")
        /// Location: JoinChannelConfirmationSheet.swift - Soft warning when hashtag-shaped name uses a non-public secret
        public static let hashtagSecretMismatch = L10n.tr("Chats", "chats.joinFromMessage.hashtagSecretMismatch", fallback: "This secret does not match the public hashtag key. You will join a private channel that uses this name.")
        /// Location: JoinHashtagFromMessageView.swift - Button to join channel - %@ is channel name
        public static func joinButton(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.joinFromMessage.joinButton", String(describing: p1), fallback: "Join %@")
        }
        /// Location: JoinHashtagFromMessageView.swift - Loading text
        public static let loading = L10n.tr("Chats", "chats.joinFromMessage.loading", fallback: "Loading...")
        /// Location: JoinChannelConfirmationSheet.swift - Region scope shown before join - %@ is region name
        public static func regionScope(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.joinFromMessage.regionScope", String(describing: p1), fallback: "Region: %@")
        }
        /// Location: JoinHashtagFromMessageView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.joinFromMessage.title", fallback: "Join Channel")
        public enum Error {
          /// Location: JoinHashtagFromMessageView.swift - Error for invalid channel name
          public static let invalidName = L10n.tr("Chats", "chats.joinFromMessage.error.invalidName", fallback: "Invalid channel name format.")
          /// Location: JoinHashtagFromMessageView.swift - Error when channel created but couldn't be loaded
          public static let loadFailed = L10n.tr("Chats", "chats.joinFromMessage.error.loadFailed", fallback: "Channel created but could not be loaded.")
          /// Location: JoinHashtagFromMessageView.swift - Error for no available slots
          public static let noSlots = L10n.tr("Chats", "chats.joinFromMessage.error.noSlots", fallback: "No available slots.")
        }
        public enum NoDevice {
          /// Location: JoinHashtagFromMessageView.swift - No device connected description - %@ is channel name
          public static func description(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.joinFromMessage.noDevice.description", String(describing: p1), fallback: "Connect a device to join %@.")
          }
          /// Location: JoinHashtagFromMessageView.swift - No device connected title
          public static let title = L10n.tr("Chats", "chats.joinFromMessage.noDevice.title", fallback: "No Device Connected")
        }
        public enum NoSlots {
          /// Location: JoinHashtagFromMessageView.swift - No slots available description - %@ is channel name
          public static func description(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.joinFromMessage.noSlots.description", String(describing: p1), fallback: "All channel slots are full. Remove an existing channel to join %@.")
          }
          /// Location: JoinHashtagFromMessageView.swift - No slots available title
          public static let title = L10n.tr("Chats", "chats.joinFromMessage.noSlots.title", fallback: "No Slots Available")
        }
      }
      public enum JoinHashtag {
        /// Location: JoinHashtagChannelView.swift - Footer label when channel already joined
        public static let alreadyJoined = L10n.tr("Chats", "chats.joinHashtag.alreadyJoined", fallback: "Already joined")
        /// Location: JoinHashtagChannelView.swift - Accessibility label for already joined
        public static let alreadyJoinedAccessibility = L10n.tr("Chats", "chats.joinHashtag.alreadyJoinedAccessibility", fallback: "Channel already joined")
        /// Location: JoinHashtagChannelView.swift - Description about encryption
        public static let encryptionDescription = L10n.tr("Chats", "chats.joinHashtag.encryptionDescription", fallback: "The channel name is used to generate the encryption key. Anyone with the same name can read messages.")
        /// Location: JoinHashtagChannelView.swift - Accessibility hint for existing channel
        public static let existingHint = L10n.tr("Chats", "chats.joinHashtag.existingHint", fallback: "Opens the channel you've already joined")
        /// Location: JoinHashtagChannelView.swift - Footer explaining hashtag channels
        public static let footer = L10n.tr("Chats", "chats.joinHashtag.footer", fallback: "Hashtag channels are public. Anyone can join by entering the same name. Only lowercase letters, numbers, and hyphens are allowed.")
        /// Location: JoinHashtagChannelView.swift - Button format for existing channel - %@ is channel name
        public static func goToButton(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.joinHashtag.goToButton", String(describing: p1), fallback: "Go to #%@")
        }
        /// Location: JoinHashtagChannelView.swift - Button format for new channel - %@ is channel name
        public static func joinButton(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.joinHashtag.joinButton", String(describing: p1), fallback: "Join #%@")
        }
        /// Location: JoinHashtagChannelView.swift - Accessibility hint for new channel
        public static let newHint = L10n.tr("Chats", "chats.joinHashtag.newHint", fallback: "Creates and joins this hashtag channel")
        /// Location: JoinHashtagChannelView.swift - Text field placeholder
        public static let placeholder = L10n.tr("Chats", "chats.joinHashtag.placeholder", fallback: "channel-name")
        /// Location: JoinHashtagChannelView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.joinHashtag.title", fallback: "Join Hashtag Channel")
        public enum Section {
          /// Location: JoinHashtagChannelView.swift - Section header
          public static let header = L10n.tr("Chats", "chats.joinHashtag.section.header", fallback: "Hashtag Channel")
        }
      }
      public enum JoinPrivate {
        /// Location: JoinPrivateChannelView.swift - Footer explaining how to join
        public static let footer = L10n.tr("Chats", "chats.joinPrivate.footer", fallback: "Enter the channel name and secret key shared by the channel creator.")
        /// Location: JoinPrivateChannelView.swift - Button to join channel
        public static let joinButton = L10n.tr("Chats", "chats.joinPrivate.joinButton", fallback: "Join Channel")
        /// Location: JoinPrivateChannelView.swift - Text field placeholder for secret key
        public static let secretKeyPlaceholder = L10n.tr("Chats", "chats.joinPrivate.secretKeyPlaceholder", fallback: "Secret Key (32 hex characters)")
        /// Location: JoinPrivateChannelView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.joinPrivate.title", fallback: "Join Private Channel")
        public enum Error {
          /// Location: JoinPrivateChannelView.swift - Error for invalid secret key format
          public static let invalidFormat = L10n.tr("Chats", "chats.joinPrivate.error.invalidFormat", fallback: "Invalid secret key format")
          /// Location: JoinPrivateChannelView.swift - Validation error for invalid secret
          public static let invalidSecret = L10n.tr("Chats", "chats.joinPrivate.error.invalidSecret", fallback: "Secret key must be exactly 32 hexadecimal characters (0-9, A-F)")
        }
      }
      public enum JoinPublic {
        /// Location: JoinPublicChannelView.swift - Button to add public channel
        public static let addButton = L10n.tr("Chats", "chats.joinPublic.addButton", fallback: "Add Public Channel")
        /// Location: JoinPublicChannelView.swift - Channel name displayed
        public static let channelName = L10n.tr("Chats", "chats.joinPublic.channelName", fallback: "Public Channel")
        /// Location: JoinPublicChannelView.swift - Description of public channel
        public static let description = L10n.tr("Chats", "chats.joinPublic.description", fallback: "The public channel is an open broadcast channel on slot 0. All devices on the mesh network can send and receive messages on this channel.")
        /// Location: JoinPublicChannelView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.joinPublic.title", fallback: "Join Public Channel")
      }
      public enum LinkPreview {
        public enum Accessibility {
          /// Location: LinkPreviewCard.swift - Accessibility hint for link preview
          public static let hint = L10n.tr("Chats", "chats.linkPreview.accessibility.hint", fallback: "Opens in browser")
          /// Location: LinkPreviewCard.swift - Accessibility label for link preview - %1$@ is title, %2$@ is domain
          public static func label(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.linkPreview.accessibility.label", String(describing: p1), String(describing: p2), fallback: "%1$@, from %2$@, link")
          }
        }
      }
      public enum MalwareWarning {
        /// Location: MalwareWarningCard.swift - Accessibility label - %@ is domain
        public static func accessibility(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.malwareWarning.accessibility", String(describing: p1), fallback: "Warning: link to %@ flagged as suspicious")
        }
        /// Location: MalwareWarningCard.swift - Warning title for flagged domains
        public static let title = L10n.tr("Chats", "chats.malwareWarning.title", fallback: "Link flagged as suspicious")
      }
      public enum Mcoimg {
        /// VoiceOver label for the drawing size gauge; arguments are the encoded size and the conversation's limit
        public static func budget(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.mcoimg.budget", p1, p2, fallback: "Drawing size %1$d of %2$d bytes")
        }
        /// VoiceOver name for the pixel drawing canvas
        public static let canvas = L10n.tr("Chats", "chats.mcoimg.canvas", fallback: "Pixel canvas")
        /// VoiceOver hint for the pixel canvas
        public static let canvasHint = L10n.tr("Chats", "chats.mcoimg.canvasHint", fallback: "Swipe up or down to move. Double-tap to paint.")
        /// Erases every pixel in the editor
        public static let clear = L10n.tr("Chats", "chats.mcoimg.clear", fallback: "Clear Drawing")
        /// Accessibility label for the button that clears an MCOimg from the channel composer
        public static let clearComposer = L10n.tr("Chats", "chats.mcoimg.clearComposer", fallback: "Clear image")
        /// VoiceOver label for the channel composer image size preview; arguments are byte count and byte limit
        public static func composerBudget(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.mcoimg.composerBudget", p1, p2, fallback: "Image size %1$d of %2$d bytes")
        }
        /// Title shown in the channel composer preview strip for an MCOimg
        public static let composerTitle = L10n.tr("Chats", "chats.mcoimg.composerTitle", fallback: "Image")
        /// VoiceOver value for the canvas cursor; arguments are 1-based column, 1-based row, and the colour name
        public static func cursorPosition(_ p1: Int, _ p2: Int, _ p3: Any) -> String {
          return L10n.tr("Chats", "chats.mcoimg.cursorPosition", p1, p2, String(describing: p3), fallback: "Column %1$d, row %2$d, %3$@")
        }
        /// Placeholder when an MCOimg payload cannot be decoded
        public static let damaged = L10n.tr("Chats", "chats.mcoimg.damaged", fallback: "Damaged image")
        /// Destructive button that throws the pixel drawing away
        public static let discard = L10n.tr("Chats", "chats.mcoimg.discard", fallback: "Discard Drawing")
        /// Title of the confirmation shown when cancelling a pixel drawing that is not blank
        public static let discardTitle = L10n.tr("Chats", "chats.mcoimg.discardTitle", fallback: "Discard Drawing?")
        /// Progress label while a pixel drawing is encoded
        public static let encoding = L10n.tr("Chats", "chats.mcoimg.encoding", fallback: "Encoding drawing")
        /// Error when a pixel drawing cannot be encoded
        public static let encodingFailed = L10n.tr("Chats", "chats.mcoimg.encodingFailed", fallback: "Unable to encode the drawing.")
        /// Alert title when a pixel drawing cannot be encoded
        public static let encodingFailedTitle = L10n.tr("Chats", "chats.mcoimg.encodingFailedTitle", fallback: "Unable to Encode")
        /// Name for an MCOimg in VoiceOver, notifications, and the chat list
        public static let image = L10n.tr("Chats", "chats.mcoimg.image", fallback: "Pixel drawing")
        /// VoiceOver action that moves the canvas cursor down one cell
        public static let moveDown = L10n.tr("Chats", "chats.mcoimg.moveDown", fallback: "Move down")
        /// VoiceOver action that moves the canvas cursor left one cell
        public static let moveLeft = L10n.tr("Chats", "chats.mcoimg.moveLeft", fallback: "Move left")
        /// VoiceOver action that moves the canvas cursor right one cell
        public static let moveRight = L10n.tr("Chats", "chats.mcoimg.moveRight", fallback: "Move right")
        /// VoiceOver action that moves the canvas cursor up one cell
        public static let moveUp = L10n.tr("Chats", "chats.mcoimg.moveUp", fallback: "Move up")
        /// Reapplies the last undone stroke, fill, or clear
        public static let redo = L10n.tr("Chats", "chats.mcoimg.redo", fallback: "Redo")
        /// Sends the open pixel drawing
        public static let send = L10n.tr("Chats", "chats.mcoimg.send", fallback: "Send")
        /// Progress label once a pixel drawing has been handed to the conversation
        public static let sending = L10n.tr("Chats", "chats.mcoimg.sending", fallback: "Sending drawing")
        /// Toggle that shows or hides the pixel grid lines
        public static let showGrid = L10n.tr("Chats", "chats.mcoimg.showGrid", fallback: "Show Grid")
        /// Editor title and the compose-menu action for a pixel drawing
        public static let title = L10n.tr("Chats", "chats.mcoimg.title", fallback: "Pixel Paint")
        /// Error when a pixel drawing exceeds the conversation limit; arguments are size then limit
        public static func tooLarge(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.mcoimg.tooLarge", p1, p2, fallback: "Drawing is %d bytes; this conversation allows %d. Simplify the drawing and try again.")
        }
        /// Error when a channel pixel drawing exceeds the limit; the size counts the sender node name; arguments are size then limit
        public static func tooLargeChannel(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.mcoimg.tooLargeChannel", p1, p2, fallback: "Drawing is %d bytes, including your node name; this channel allows %d. Simplify the drawing and try again.")
        }
        /// Shown under the canvas when the encoded drawing exceeds the conversation's limit
        public static let tooLargeInline = L10n.tr("Chats", "chats.mcoimg.tooLargeInline", fallback: "Too large to send")
        /// Alert title when a pixel drawing exceeds the conversation limit
        public static let tooLargeTitle = L10n.tr("Chats", "chats.mcoimg.tooLargeTitle", fallback: "Drawing Too Large")
        /// Label for the pixel editor's tool picker
        public static let toolPicker = L10n.tr("Chats", "chats.mcoimg.toolPicker", fallback: "Tool")
        /// Restores the pixel drawing to its state before the last stroke, fill, or clear
        public static let undo = L10n.tr("Chats", "chats.mcoimg.undo", fallback: "Undo")
        /// Placeholder when an MCOimg version cannot be shown
        public static let unsupported = L10n.tr("Chats", "chats.mcoimg.unsupported", fallback: "Unsupported image format")
        public enum ColorName {
          /// VoiceOver name for a Pixel Paint palette color
          public static let black = L10n.tr("Chats", "chats.mcoimg.colorName.black", fallback: "Black")
          /// VoiceOver name for a Pixel Paint palette color
          public static let blue = L10n.tr("Chats", "chats.mcoimg.colorName.blue", fallback: "Blue")
          /// VoiceOver name for a Pixel Paint palette color
          public static let gray = L10n.tr("Chats", "chats.mcoimg.colorName.gray", fallback: "Gray")
          /// VoiceOver name for a Pixel Paint palette color
          public static let green = L10n.tr("Chats", "chats.mcoimg.colorName.green", fallback: "Green")
          /// VoiceOver name for a Pixel Paint palette color
          public static let purple = L10n.tr("Chats", "chats.mcoimg.colorName.purple", fallback: "Purple")
          /// VoiceOver name for a Pixel Paint palette color
          public static let red = L10n.tr("Chats", "chats.mcoimg.colorName.red", fallback: "Red")
          /// VoiceOver name for a Pixel Paint palette color
          public static let white = L10n.tr("Chats", "chats.mcoimg.colorName.white", fallback: "White")
          /// VoiceOver name for a Pixel Paint palette color
          public static let yellow = L10n.tr("Chats", "chats.mcoimg.colorName.yellow", fallback: "Yellow")
        }
        public enum Tool {
          /// Pixel editor tool that paints with the selected colour
          public static let brush = L10n.tr("Chats", "chats.mcoimg.tool.brush", fallback: "Brush")
          /// Pixel editor tool that paints the background colour
          public static let eraser = L10n.tr("Chats", "chats.mcoimg.tool.eraser", fallback: "Eraser")
          /// Pixel editor tool that fills a connected area with the selected colour
          public static let fill = L10n.tr("Chats", "chats.mcoimg.tool.fill", fallback: "Fill")
        }
      }
      public enum Mention {
        public enum Accessibility {
          /// Location: MentionSuggestionRow.swift - Accessibility hint for channel sender mention
          public static let hintChannel = L10n.tr("Chats", "chats.mention.accessibility.hintChannel", fallback: "Channel sender. Double tap to mention")
          /// Location: MentionSuggestionRow.swift - Accessibility hint for saved contact mention
          public static let hintContact = L10n.tr("Chats", "chats.mention.accessibility.hintContact", fallback: "Saved contact. Double tap to mention")
          /// Location: MentionSuggestionRow.swift - Accessibility label for mention row - %@ is contact name
          public static func label(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.mention.accessibility.label", String(describing: p1), fallback: "Mention %@")
          }
        }
        public enum Picker {
          /// Location: ChatConversationView.swift - Mention picker section header above the list of matching contacts
          public static let matchingContacts = L10n.tr("Chats", "chats.mention.picker.matchingContacts", fallback: "Matching contacts")
          /// Location: ChatConversationView.swift - Mention picker description when the tapped name matches no saved contact
          public static func notSavedSubtitle(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.mention.picker.notSavedSubtitle", String(describing: p1), fallback: "@%@ doesn't match any contact on this radio.")
          }
          /// Location: ChatConversationView.swift - Mention picker title when the tapped name matches no saved contact
          public static let notSavedTitle = L10n.tr("Chats", "chats.mention.picker.notSavedTitle", fallback: "Not a saved contact")
          /// Location: ChatConversationView.swift - Mention picker description when the tapped name is the user's own node
          public static func selfSubtitle(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.mention.picker.selfSubtitle", String(describing: p1), fallback: "@%@ is your own node name.")
          }
          /// Location: ChatConversationView.swift - Mention picker title when the tapped name is the user's own node
          public static let selfTitle = L10n.tr("Chats", "chats.mention.picker.selfTitle", fallback: "That's you")
          /// Location: ChatConversationView.swift - Mention picker navigation title shown with the tapped mention name
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.mention.picker.title", String(describing: p1), fallback: "Mention: %@")
          }
        }
      }
      public enum Meshseq {
        /// Duration and tempo metadata shown inside a music sequence bubble; %1$@ is m:ss duration, %2$d is BPM
        public static func bubbleMetadata(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.meshseq.bubbleMetadata", String(describing: p1), p2, fallback: "%1$@ · %2$d BPM")
        }
        /// Accessibility label for the button that clears a MeshSeq sequence from the channel composer
        public static let clearComposer = L10n.tr("Chats", "chats.meshseq.clearComposer", fallback: "Clear sequence")
        /// VoiceOver label for the channel composer sequence size preview; arguments are byte count and byte limit
        public static func composerBudget(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.meshseq.composerBudget", p1, p2, fallback: "Sequence size %1$d of %2$d bytes")
        }
        /// Title shown in the channel composer preview strip for a MeshSeq sequence
        public static let composerTitle = L10n.tr("Chats", "chats.meshseq.composerTitle", fallback: "meshseq tune")
        /// Error shown when a MeshSeq sequence is corrupted or invalid
        public static let damaged = L10n.tr("Chats", "chats.meshseq.damaged", fallback: "Damaged music sequence")
        /// Accessibility value when MeshSeq loop playback is disabled
        public static let loopOff = L10n.tr("Chats", "chats.meshseq.loopOff", fallback: "Looping disabled")
        /// Accessibility value when MeshSeq loop playback is enabled
        public static let loopOn = L10n.tr("Chats", "chats.meshseq.loopOn", fallback: "Looping enabled")
        /// Accessibility label for playing a MeshSeq music sequence
        public static let play = L10n.tr("Chats", "chats.meshseq.play", fallback: "Play sequence")
        /// Error alert shown when audio playback fails to start for a MeshSeq sequence
        public static let playbackFailed = L10n.tr("Chats", "chats.meshseq.playbackFailed", fallback: "Unable to play sequence.")
        /// Fallback notification and label for a MeshSeq music sequence
        public static let sequence = L10n.tr("Chats", "chats.meshseq.sequence", fallback: "Music sequence")
        /// Accessibility label for stopping a MeshSeq music sequence
        public static let stop = L10n.tr("Chats", "chats.meshseq.stop", fallback: "Stop sequence")
        /// Accessibility label for the sequence timeline scrubber
        public static let timelineLabel = L10n.tr("Chats", "chats.meshseq.timelineLabel", fallback: "Sequence timeline")
        /// Accessibility value for the sequence timeline scrubber; arguments are formatted duration and tempo BPM
        public static func timelineValue(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.meshseq.timelineValue", String(describing: p1), p2, fallback: "%1$@, %2$d BPM")
        }
        /// Accessibility label and VoiceOver custom action for toggling loop playback
        public static let toggleLoop = L10n.tr("Chats", "chats.meshseq.toggleLoop", fallback: "Toggle loop")
        /// VoiceOver custom action to toggle playback on a MeshSeq bubble
        public static let togglePlayback = L10n.tr("Chats", "chats.meshseq.togglePlayback", fallback: "Play or stop sequence")
        /// Inline status label when a MeshSeq sequence exceeds the channel byte limit
        public static let tooLargeInline = L10n.tr("Chats", "chats.meshseq.tooLargeInline", fallback: "Too large to send")
        /// Error shown when a MeshSeq sequence uses an unsupported format revision
        public static let unsupported = L10n.tr("Chats", "chats.meshseq.unsupported", fallback: "Unsupported sequence format")
        /// VoiceOver summary for an untitled MeshSeq bubble; arguments are duration and BPM
        public static func voiceOverSummary(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.meshseq.voiceOverSummary", String(describing: p1), p2, fallback: "Music sequence, %1$@, %2$d BPM")
        }
        /// VoiceOver summary for a titled MeshSeq bubble; arguments are title, duration, and BPM
        public static func voiceOverSummaryTitled(_ p1: Any, _ p2: Any, _ p3: Int) -> String {
          return L10n.tr("Chats", "chats.meshseq.voiceOverSummaryTitled", String(describing: p1), String(describing: p2), p3, fallback: "Music sequence %1$@, %2$@, %3$d BPM")
        }
        public enum Detail {
          /// Message details label for MeshSeq sequence duration
          public static let duration = L10n.tr("Chats", "chats.meshseq.detail.duration", fallback: "Duration")
          /// Message details label for MeshSeq active voices and drums
          public static let parts = L10n.tr("Chats", "chats.meshseq.detail.parts", fallback: "Parts")
          /// Message details value when sequence has only voices; argument is active voice count
          public static func partsVoicesOnly(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.meshseq.detail.partsVoicesOnly", p1, fallback: "%1$d voices")
          }
          /// Message details value when sequence has voices and drums; argument is active voice count
          public static func partsWithDrums(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.meshseq.detail.partsWithDrums", p1, fallback: "%1$d voices, drums")
          }
          /// Message details value for binary payload byte count
          public static func payloadBytes(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.meshseq.detail.payloadBytes", p1, fallback: "%d bytes")
          }
          /// Message details label for binary payload size
          public static let payloadSize = L10n.tr("Chats", "chats.meshseq.detail.payloadSize", fallback: "Payload Size")
          /// Message details label for MeshSeq sequence tempo and meter
          public static let tempo = L10n.tr("Chats", "chats.meshseq.detail.tempo", fallback: "Tempo")
          /// Message details value for MeshSeq tempo and time signature; arguments are BPM and meter string
          public static func tempoValue(_ p1: Int, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.meshseq.detail.tempoValue", p1, String(describing: p2), fallback: "%1$d BPM, %2$@")
          }
          /// Message details label for embedded Type 7 sequence title
          public static let titleMessage = L10n.tr("Chats", "chats.meshseq.detail.titleMessage", fallback: "Title")
          /// Message details label for how a MeshSeq sequence was transmitted
          public static let transport = L10n.tr("Chats", "chats.meshseq.detail.transport", fallback: "Transport")
          /// Message details value when a MeshSeq sequence used channel data datagram transport
          public static let transportDatagram = L10n.tr("Chats", "chats.meshseq.detail.transportDatagram", fallback: "Channel data")
          /// Message details value when a MeshSeq sequence was sent as text
          public static let transportText = L10n.tr("Chats", "chats.meshseq.detail.transportText", fallback: "Text message")
          /// Message details summary value for a MeshSeq sequence
          public static let type = L10n.tr("Chats", "chats.meshseq.detail.type", fallback: "Sequence")
        }
      }
      public enum Message {
        /// Location: MECPCatalog - Person count line in an MECP reading
        public static func mecpPersonCount(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.message.mecpPersonCount", p1, fallback: "%lld people")
        }
        /// Location: MessageVisibleBody.swift - VoiceOver prefix when the visible body is an MECP reading - %@ is the reading
        public static func readingAccessibility(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.message.readingAccessibility", String(describing: p1), fallback: "Reading: %@")
        }
        /// Location: UnifiedMessageBubble.swift - VoiceOver prefix when the visible body is a translation - %@ is the translated text
        public static func translatedAccessibility(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.message.translatedAccessibility", String(describing: p1), fallback: "Translated: %@")
        }
        /// Location: ChatConversationView.swift - Placeholder when message data is unavailable
        public static let unavailable = L10n.tr("Chats", "chats.message.unavailable", fallback: "Message unavailable")
        /// Location: ChatConversationView.swift - Accessibility label for unavailable message
        public static let unavailableAccessibility = L10n.tr("Chats", "chats.message.unavailableAccessibility", fallback: "Message could not be loaded")
        public enum Action {
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to add a shared contact, %@ is the contact name
          public static func addContact(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.action.addContact", String(describing: p1), fallback: "Add Contact: %@")
          }
          /// Location: MessageActionsSheet.swift - Purpose: Block sender action
          public static let blockSender = L10n.tr("Chats", "chats.message.action.blockSender", fallback: "Block Sender")
          /// Location: UnifiedMessageBubble.swift - Context menu action to copy
          public static let copy = L10n.tr("Chats", "chats.message.action.copy", fallback: "Copy")
          /// Location: UnifiedMessageBubble.swift - Context menu action to delete
          public static let delete = L10n.tr("Chats", "chats.message.action.delete", fallback: "Delete")
          /// Location: UnifiedMessageBubble.swift - Context menu submenu label
          public static let details = L10n.tr("Chats", "chats.message.action.details", fallback: "Details")
          /// Location: MessageActionsSheet.swift - Context menu action to mention
          public static let mention = L10n.tr("Chats", "chats.message.action.mention", fallback: "Mention")
          /// Location: MessageDetailsSummary.swift - Disclosure row in the message actions sheet for message details
          public static let messageDetails = L10n.tr("Chats", "chats.message.action.messageDetails", fallback: "Message Details")
          /// Location: ActionsDetailsSection.swift - opens the Packet Scope observer view
          public static let networkView = L10n.tr("Chats", "chats.message.action.networkView", fallback: "Network View")
          /// DigitainoMesh: whose signal a reading is, and that Network View is internet data. %@ is a repeater's name or ID
          public static let networkViewSource = L10n.tr("Chats", "chats.message.action.networkViewSource", fallback: "Internet reports, not your radio")
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to open a shared channel link, %@ is the channel name
          public static func openChannel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.action.openChannel", String(describing: p1), fallback: "Open Channel: %@")
          }
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to open a hashtag channel, %@ is the channel name
          public static func openHashtag(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.action.openHashtag", String(describing: p1), fallback: "Open #%@")
          }
          /// Location: UnifiedMessageBubble.swift - VoiceOver action to open the message's link preview URL
          public static let openLink = L10n.tr("Chats", "chats.message.action.openLink", fallback: "Open Link")
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to open a shared map coordinate
          public static let openMapLink = L10n.tr("Chats", "chats.message.action.openMapLink", fallback: "Open Map")
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to open a mention, %@ is the mentioned name
          public static func openMention(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.action.openMention", String(describing: p1), fallback: "Mention: %@")
          }
          /// Location: MessageLinkAccessibility.swift - VoiceOver action to open a web link, %@ is the host
          public static func openWebLink(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.action.openWebLink", String(describing: p1), fallback: "Open Link: %@")
          }
          /// Location: MessageDetailsSummary.swift - Disclosure row in the message actions sheet for path and details
          public static let pathAndDetails = L10n.tr("Chats", "chats.message.action.pathAndDetails", fallback: "Path & Details")
          /// Location: UnifiedMessageBubble.swift - Context menu action to view repeat details
          public static let repeatDetails = L10n.tr("Chats", "chats.message.action.repeatDetails", fallback: "Repeat Details")
          /// Location: UnifiedMessageBubble.swift - Context menu action to reply
          public static let reply = L10n.tr("Chats", "chats.message.action.reply", fallback: "Reply")
          /// Location: UnifiedMessageBubble.swift - VoiceOver action to retry a failed send
          public static let retry = L10n.tr("Chats", "chats.message.action.retry", fallback: "Retry")
          /// Location: UnifiedMessageBubble.swift - VoiceOver action to retry a failed image download
          public static let retryImage = L10n.tr("Chats", "chats.message.action.retryImage", fallback: "Retry Image")
          /// Location: UnifiedMessageBubble.swift - Context menu action to send again
          public static let sendAgain = L10n.tr("Chats", "chats.message.action.sendAgain", fallback: "Send Again")
          /// Location: MessageActionsSheet.swift - Purpose: Action to start a DM with the channel sender
          public static let sendDM = L10n.tr("Chats", "chats.message.action.sendDM", fallback: "Send DM")
          /// Location: BubbleTranslationControl.swift - Restore the stored message body
          public static let showOriginal = L10n.tr("Chats", "chats.message.action.showOriginal", fallback: "Show original")
          /// Location: BubbleTranslationControl.swift - In-bubble Translation offer
          public static let translate = L10n.tr("Chats", "chats.message.action.translate", fallback: "Translate")
          /// Location: BubbleTranslationControl.swift - Translation in progress
          public static let translating = L10n.tr("Chats", "chats.message.action.translating", fallback: "Translating")
          /// Location: UnifiedMessageBubble.swift - VoiceOver action to open an attached image full-screen
          public static let viewImage = L10n.tr("Chats", "chats.message.action.viewImage", fallback: "View Image")
          /// Location: UnifiedMessageBubble.swift - VoiceOver action to open the reactions detail sheet
          public static let viewReactions = L10n.tr("Chats", "chats.message.action.viewReactions", fallback: "View Reactions")
          public enum HeardTimes {
            /// Location: MessagePathDetailBlock.swift - VoiceOver label for extra path count - %d is the count, not drawn
            public static func plural(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.action.heardTimes.plural", p1, fallback: "Heard %d Times")
            }
            /// Location: MessagePathDetailBlock.swift - VoiceOver label for a single extra path, not drawn
            public static let singular = L10n.tr("Chats", "chats.message.action.heardTimes.singular", fallback: "Heard 1 Time")
          }
        }
        public enum Detail {
          public enum Label {
            /// Location: MessageMetadataItem.swift - Detail label for heard repeat count
            public static let heardRepeats = L10n.tr("Chats", "chats.message.detail.label.heardRepeats", fallback: "Heard")
            /// Location: MessageMetadataItem.swift - Detail label for hop count
            public static let hops = L10n.tr("Chats", "chats.message.detail.label.hops", fallback: "Hops")
            /// Location: MessageMetadataItem.swift - Detail label for stored MECP wire text
            public static let mecp = L10n.tr("Chats", "chats.message.detail.label.mecp", fallback: "MECP")
            /// Location: MessageMetadataItem.swift - Detail label for raw uncorrected wire send time
            public static let originalSendTime = L10n.tr("Chats", "chats.message.detail.label.originalSendTime", fallback: "Original Send Time")
            /// Location: MessageMetadataItem.swift - Detail label for path hash byte size
            public static let pathHash = L10n.tr("Chats", "chats.message.detail.label.pathHash", fallback: "Path Hash")
            /// Location: MessageMetadataItem.swift - Detail label for receive timestamp
            public static let received = L10n.tr("Chats", "chats.message.detail.label.received", fallback: "Received")
            /// Location: MessageMetadataItem.swift - Detail label when multiple known regions match the packet transport code
            public static let regionAmbiguous = L10n.tr("Chats", "chats.message.detail.label.regionAmbiguous", fallback: "Region (Ambiguous)")
            /// Location: MessageMetadataItem.swift - Detail label for round-trip latency
            public static let roundTrip = L10n.tr("Chats", "chats.message.detail.label.roundTrip", fallback: "Round Trip")
            /// Location: MessageMetadataItem.swift - Detail label for send timestamp
            public static let sent = L10n.tr("Chats", "chats.message.detail.label.sent", fallback: "Sent")
            /// Signal from sender
            public static let signalFromSender = L10n.tr("Chats", "chats.message.detail.label.signalFromSender", fallback: "Signal from sender")
            /// Last hop to you
            public static let signalLastHop = L10n.tr("Chats", "chats.message.detail.label.signalLastHop", fallback: "Last hop to you")
            /// Location: MessageMetadataItem.swift - Detail label for SNR
            public static let snr = L10n.tr("Chats", "chats.message.detail.label.snr", fallback: "SNR")
            /// Location: MessageMetadataItem.swift - Detail label for delivery status
            public static let status = L10n.tr("Chats", "chats.message.detail.label.status", fallback: "Status")
          }
          public enum SignalNote {
            /// This is how well your radio heard %@ repeat your message. It doesn't show how well that repeater heard you.
            public static func echo(_ p1: Any) -> String {
              return L10n.tr("Chats", "chats.message.detail.signalNote.echo", String(describing: p1), fallback: "This is how well your radio heard %@ repeat your message. It doesn't show how well that repeater heard you.")
            }
            /// A radio measures only what it hears itself, so this is how well yours heard %@, the last hop. The signal on earlier hops isn't known.
            public static func lastHop(_ p1: Any) -> String {
              return L10n.tr("Chats", "chats.message.detail.signalNote.lastHop", String(describing: p1), fallback: "A radio measures only what it hears itself, so this is how well yours heard %@, the last hop. The signal on earlier hops isn't known.")
            }
            /// A radio measures only what it hears itself, so this is only the last hop to you. The signal on earlier hops isn't known.
            public static let lastHopUnknown = L10n.tr("Chats", "chats.message.detail.signalNote.lastHopUnknown", fallback: "A radio measures only what it hears itself, so this is only the last hop to you. The signal on earlier hops isn't known.")
          }
          public enum Summary {
            /// Location: MessageDetailsSummary.swift - Selected non-first arrival in summary subtitle - %d is 1-based arrival number
            public static func arrivalIndex(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.summary.arrivalIndex", p1, fallback: "Arrival %d")
            }
            /// Location: MessageDetailsSummary.swift - Plural arrival count in summary subtitle - %d is arrival count
            public static func arrivalsPlural(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.summary.arrivalsPlural", p1, fallback: "%d arrivals")
            }
            /// Location: MessageDetailsSummary.swift - Plural heard repeat count in summary subtitle - %d is repeat count
            public static func heardRepeatsPlural(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.summary.heardRepeatsPlural", p1, fallback: "%d repeats")
            }
            /// Location: MessageDetailsSummary.swift - Singular heard repeat count in summary subtitle
            public static let heardRepeatsSingular = L10n.tr("Chats", "chats.message.detail.summary.heardRepeatsSingular", fallback: "1 repeat")
            /// Location: MessageDetailsSummary.swift - Plural hop count in summary subtitle - %d is hop count
            public static func hopPlural(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.summary.hopPlural", p1, fallback: "%d hops")
            }
            /// Location: MessageDetailsSummary.swift - Singular hop count in summary subtitle
            public static let hopSingular = L10n.tr("Chats", "chats.message.detail.summary.hopSingular", fallback: "1 hop")
          }
          public enum Value {
            /// Location: MessageMetadataItem.swift - Badge shown when sender timestamp was clock-adjusted
            public static let adjusted = L10n.tr("Chats", "chats.message.detail.value.adjusted", fallback: "Adjusted")
            /// Location: MessageMetadataItem.swift - Detail value showing path hash size in bytes - %d is 1, 2, or 3
            public static func pathHashBytes(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.value.pathHashBytes", p1, fallback: "%d-byte")
            }
            /// Location: MessageMetadataItem.swift - Detail value when region could not be resolved
            public static let regionUnknown = L10n.tr("Chats", "chats.message.detail.value.regionUnknown", fallback: "Unknown")
            /// Location: MessageMetadataItem.swift - Detail value showing round trip time in milliseconds - %d is milliseconds
            public static func roundTripMs(_ p1: Int) -> String {
              return L10n.tr("Chats", "chats.message.detail.value.roundTripMs", p1, fallback: "%d ms")
            }
          }
        }
        public enum Duplicates {
          /// Location: DuplicateCountBadge.swift - VoiceOver label for the duplicate-run badge - %d is the copy count
          public static func accessibilityLabel(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.message.duplicates.accessibilityLabel", p1, fallback: "%d duplicate copies")
          }
          /// Location: DuplicateCountBadge.swift - Badge text on a collapsed run of duplicate copies - %d is the copy count
          public static func badge(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.message.duplicates.badge", p1, fallback: "×%d")
          }
          /// Location: DuplicateCountBadge.swift - VoiceOver action/hint that collapses an expanded duplicate run
          public static let collapse = L10n.tr("Chats", "chats.message.duplicates.collapse", fallback: "Collapse duplicate copies")
          /// Location: DuplicateCountBadge.swift - VoiceOver action/hint that expands a collapsed duplicate run
          public static let expand = L10n.tr("Chats", "chats.message.duplicates.expand", fallback: "Show all copies")
        }
        public enum HopCount {
          /// Location: UnifiedMessageBubble.swift - Accessibility label for hop count display - %d is count
          public static func accessibilityLabel(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.message.hopCount.accessibilityLabel", p1, fallback: "Hop count: %d")
          }
        }
        public enum Hops {
          /// Location: UnifiedMessageBubble.swift - Hop count direct
          public static let direct = L10n.tr("Chats", "chats.message.hops.direct", fallback: "Direct")
        }
        public enum NoRepeats {
          /// Location: NoRepeatsRetryCard.swift - Accessibility label for the no-repeats retry card
          public static let accessibilityLabel = L10n.tr("Chats", "chats.message.noRepeats.accessibilityLabel", fallback: "No repeats heard. Resend options.")
          /// Location: NoRepeatsRetryCard.swift - Button that resends the message at the current TX power
          public static let sendAgain = L10n.tr("Chats", "chats.message.noRepeats.sendAgain", fallback: "Send Again")
          /// Location: NoRepeatsRetryCard.swift - Button that resends one power step higher - %@ is the next power level, e.g. "500mW"
          public static func sendAtPower(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.noRepeats.sendAtPower", String(describing: p1), fallback: "Send at %@")
          }
          /// Location: NoRepeatsRetryCard.swift - Title of the inline card shown when no repeater relayed a sent message
          public static let title = L10n.tr("Chats", "chats.message.noRepeats.title", fallback: "No repeats heard")
        }
        public enum Observers {
          /// Location: ActionsDetailsSection.swift - Diagnostic line under the Network View row - %1$@ is the observer count (or an ellipsis while unknown), %2$@ is how long ago the count was last checked
          public static func diagnostic(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.message.observers.diagnostic", String(describing: p1), String(describing: p2), fallback: "Observers: %1$@ · checked %2$@ ago")
          }
          /// Location: ActionsDetailsSection.swift - Diagnostic line under the Network View row when no echo has stamped the message's packet hash yet
          public static let diagnosticNoHash = L10n.tr("Chats", "chats.message.observers.diagnosticNoHash", fallback: "Observers: no packet hash yet")
          /// Location: ActionsDetailsSection.swift - Diagnostic line under the Network View row when the packet is known but no lookup has run yet
          public static let diagnosticNotChecked = L10n.tr("Chats", "chats.message.observers.diagnosticNotChecked", fallback: "Observers: not checked yet")
          /// Location: BubbleFooterRow.swift - VoiceOver label for the eye badge before the count has been looked up
          public static let pending = L10n.tr("Chats", "chats.message.observers.pending", fallback: "observer count pending")
          /// Location: BubbleFooterRow.swift - Plural form of observers, for the eye badge's VoiceOver label
          public static let plural = L10n.tr("Chats", "chats.message.observers.plural", fallback: "observers")
          /// Location: BubbleFooterRow.swift - Singular form of observer, for the eye badge's VoiceOver label
          public static let singular = L10n.tr("Chats", "chats.message.observers.singular", fallback: "observer")
        }
        public enum Path {
          /// Location: UnifiedMessageBubble.swift - Accessibility label for routing path - %@ is the path
          public static func accessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.path.accessibilityLabel", String(describing: p1), fallback: "Routing path: %@")
          }
          /// Location: UnifiedMessageBubble.swift - Path footer for direct messages (no hops)
          public static let direct = L10n.tr("Chats", "chats.message.path.direct", fallback: "Direct")
          /// Routing strategy where the radio rebroadcasts the message to every neighbor (no specific path). UI displays this as a label in the per-message details sheet. Prefer a localized term over the English loanword if one exists in your locale's networking terminology.
          public static let flood = L10n.tr("Chats", "chats.message.path.flood", fallback: "Flood")
        }
        public enum Region {
          /// Location: UnifiedMessageBubble.swift - Accessibility label for region footer - %@ is region name
          public static func accessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.region.accessibilityLabel", String(describing: p1), fallback: "Region %@")
          }
          /// Location: BubbleFooterRow.swift - VoiceOver when multiple regions match - %@ is localized list of names
          public static func ambiguousAccessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.region.ambiguousAccessibilityLabel", String(describing: p1), fallback: "Region, ambiguous: %@")
          }
          public enum Ambiguous {
            /// Location: FallbackMatchIndicatorView.swift - Popover body; %@ is newline-prefixed list of candidate names
            public static func popoverBody(_ p1: Any) -> String {
              return L10n.tr("Chats", "chats.message.region.ambiguous.popoverBody", String(describing: p1), fallback: "More than one region in your list matches this packet’s transport code. The app cannot tell which one was used.%@")
            }
            /// Location: FallbackMatchIndicatorView.swift - Popover title for region multi-match
            public static let popoverTitle = L10n.tr("Chats", "chats.message.region.ambiguous.popoverTitle", fallback: "Multiple matching regions")
            /// Location: FallbackMatchIndicatorView.swift - Accessibility label for region multi-match
            public static let possibleMatch = L10n.tr("Chats", "chats.message.region.ambiguous.possibleMatch", fallback: "Multiple matching regions")
            /// Location: FallbackMatchIndicatorView.swift - Accessibility hint for region multi-match
            public static let possibleMatchHint = L10n.tr("Chats", "chats.message.region.ambiguous.possibleMatchHint", fallback: "More than one region in your list matches this packet’s transport code. The app cannot tell which one was used.")
          }
        }
        public enum Repeat {
          /// Location: UnifiedMessageBubble.swift - Plural form of repeats
          public static let plural = L10n.tr("Chats", "chats.message.repeat.plural", fallback: "repeats")
          /// Location: UnifiedMessageBubble.swift - Singular form of repeat
          public static let singular = L10n.tr("Chats", "chats.message.repeat.singular", fallback: "repeat")
        }
        public enum SendTime {
          /// Location: BubbleFooterRow.swift - Accessibility label for the raw send time footer - %@ is the time
          public static func accessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.sendTime.accessibilityLabel", String(describing: p1), fallback: "Send time: %@")
          }
          /// Location: BubbleFooterRow.swift - Accessibility label for the send time footer when the sender's clock was corrected - %@ is the time
          public static func correctedAccessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.sendTime.correctedAccessibilityLabel", String(describing: p1), fallback: "Send time: %@, adjusted due to sender clock error")
          }
        }
        public enum Sender {
          /// Location: UnifiedMessageBubble.swift - Accessibility text for sender names resolved from a short prefix
          public static let possibleMatch = L10n.tr("Chats", "chats.message.sender.possibleMatch", fallback: "Possible match, matched by short prefix")
          /// Location: UnifiedMessageBubble.swift - Fallback sender name
          public static let unknown = L10n.tr("Chats", "chats.message.sender.unknown", fallback: "Unknown")
          /// Location: UnifiedMessageBubble.swift - Title for unverified nickname explanation popover
          public static let unverifiedNickname = L10n.tr("Chats", "chats.message.sender.unverifiedNickname", fallback: "Unverified name")
          /// Location: UnifiedMessageBubble.swift - Accessibility label for unverified nickname indicator
          public static let unverifiedNicknameAccessibilityLabel = L10n.tr("Chats", "chats.message.sender.unverifiedNicknameAccessibilityLabel", fallback: "Unverified name match")
          /// Location: UnifiedMessageBubble.swift - Explanation of why the sender name is unverified
          public static let unverifiedNicknameExplanation = L10n.tr("Chats", "chats.message.sender.unverifiedNicknameExplanation", fallback: "Channel message senders cannot be verified. This could be a different person.")
          /// Location: UnifiedMessageBubble.swift - Format string for unverified nickname display - %@ is the nickname
          public static func unverifiedNicknameFormat(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.message.sender.unverifiedNicknameFormat", String(describing: p1), fallback: "(%@)")
          }
        }
        public enum Status {
          /// Location: UnifiedMessageBubble.swift - Message status delivered
          public static let delivered = L10n.tr("Chats", "chats.message.status.delivered", fallback: "Delivered")
          /// Location: UnifiedMessageBubble.swift - Message status failed
          public static let failed = L10n.tr("Chats", "chats.message.status.failed", fallback: "Failed")
          /// Location: UnifiedMessageBubble.swift - Status row retry button
          public static let retry = L10n.tr("Chats", "chats.message.status.retry", fallback: "Retry")
          /// Location: UnifiedMessageBubble.swift - Message status retrying
          public static let retrying = L10n.tr("Chats", "chats.message.status.retrying", fallback: "Retrying...")
          /// Location: UnifiedMessageBubble.swift - Message status retrying with attempt count - %d is current attempt, %d is max attempts
          public static func retryingAttempt(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Chats", "chats.message.status.retryingAttempt", p1, p2, fallback: "Retrying %d/%d")
          }
          /// Location: UnifiedMessageBubble.swift - Message status sending
          public static let sending = L10n.tr("Chats", "chats.message.status.sending", fallback: "Sending...")
          /// Location: UnifiedMessageBubble.swift - Message status sent
          public static let sent = L10n.tr("Chats", "chats.message.status.sent", fallback: "Sent")
          /// Location: UnifiedMessageBubble.swift - Message status sent multiple times - %d is count
          public static func sentMultiple(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.message.status.sentMultiple", p1, fallback: "Sent %d times")
          }
        }
      }
      public enum NewChat {
        /// Location: NewChatView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.newChat.title", fallback: "New Chat")
        public enum ContactType {
          /// Location: NewChatView.swift - Contact type label for direct contacts
          public static let direct = L10n.tr("Chats", "chats.newChat.contactType.direct", fallback: "Direct")
          /// Location: NewChatView.swift - Contact type label for repeaters
          public static let repeater = L10n.tr("Chats", "chats.newChat.contactType.repeater", fallback: "Repeater")
        }
        public enum EmptyState {
          /// Location: NewChatView.swift - Empty state description
          public static let description = L10n.tr("Chats", "chats.newChat.emptyState.description", fallback: "Contacts will appear when discovered")
          /// Location: NewChatView.swift - Empty state title
          public static let title = L10n.tr("Chats", "chats.newChat.emptyState.title", fallback: "No Contacts")
        }
        public enum Search {
          /// Location: NewChatView.swift - Search placeholder
          public static let placeholder = L10n.tr("Chats", "chats.newChat.search.placeholder", fallback: "Search contacts")
        }
      }
      public enum NotificationLevel {
        /// Location: NotificationLevelPicker.swift - All notifications level label
        public static let all = L10n.tr("Chats", "chats.notificationLevel.all", fallback: "All")
        /// Location: NotificationLevelPicker.swift - Accessibility hint for notification level picker
        public static let hint = L10n.tr("Chats", "chats.notificationLevel.hint", fallback: "Choose when to receive notifications")
        /// Location: NotificationLevelPicker.swift - Accessibility label for notification level picker
        public static let label = L10n.tr("Chats", "chats.notificationLevel.label", fallback: "Notification level")
        /// Location: NotificationLevelPicker.swift - Mentions-only level label
        public static let mentions = L10n.tr("Chats", "chats.notificationLevel.mentions", fallback: "Mentions")
        /// Location: NotificationLevelPicker.swift - Muted level label
        public static let muted = L10n.tr("Chats", "chats.notificationLevel.muted", fallback: "Muted")
        public enum Accessibility {
          /// Location: NotificationLevelPicker.swift - Accessibility description for all-notifications level
          public static let all = L10n.tr("Chats", "chats.notificationLevel.accessibility.all", fallback: "All notifications")
          /// Location: NotificationLevelPicker.swift - Accessibility description for mentions-only level
          public static let mentionsOnly = L10n.tr("Chats", "chats.notificationLevel.accessibility.mentionsOnly", fallback: "Mentions only")
          /// Location: NotificationLevelPicker.swift - Accessibility description for muted level
          public static let muted = L10n.tr("Chats", "chats.notificationLevel.accessibility.muted", fallback: "Muted, no notifications")
        }
      }
      public enum Path {
        /// Location: MessagePathMapView.swift - Center on path map control accessibility label
        public static let centerOnPath = L10n.tr("Chats", "chats.path.centerOnPath", fallback: "Center on path")
        /// Location: MessagePathSheet.swift - Accessibility label for copy button
        public static let copyAccessibility = L10n.tr("Chats", "chats.path.copyAccessibility", fallback: "Copy path to clipboard")
        /// Location: MessagePathSheet.swift - Button to copy path
        public static let copyButton = L10n.tr("Chats", "chats.path.copyButton", fallback: "Copy Path")
        /// Location: MessagePathSheet.swift - Accessibility hint for copy button
        public static let copyHint = L10n.tr("Chats", "chats.path.copyHint", fallback: "Copies node IDs as hexadecimal values")
        /// Location: MessageActionsSheet.swift - Alert when extra path fetch fails
        public static let extrasLoadFailed = L10n.tr("Chats", "chats.path.extrasLoadFailed", fallback: "Couldn't load extra paths.")
        /// Location: MessagePathMapView.swift - Path map button and sheet navigation title
        public static let map = L10n.tr("Chats", "chats.path.map", fallback: "Path Map")
        /// Location: MessagePathDetailView.swift - Button that replies with this message's route info
        public static let replyWithRoute = L10n.tr("Chats", "chats.path.replyWithRoute", fallback: "Reply with Route")
        /// Location: MessagePathDetailView.swift - Navigation title for the combined path screen
        public static let title = L10n.tr("Chats", "chats.path.title", fallback: "Path")
        public enum Accessibility {
          /// Location: MessagePathPreviewMap.swift - VoiceOver label for expanding the compact path map
          public static let viewOnMap = L10n.tr("Chats", "chats.path.accessibility.viewOnMap", fallback: "View path on map")
        }
        public enum Arrival {
          /// Location: MessagePathDetailBlock.swift - Capsule subtitle for the first arrival
          public static let first = L10n.tr("Chats", "chats.path.arrival.first", fallback: "First")
          /// Location: MessagePathArrivalCapsules.swift - Later capsule subtitle, %@ is a duration like 3s
          public static func offset(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.path.arrival.offset", String(describing: p1), fallback: "+%@")
          }
          /// Location: MessagePathArrivalCapsules.swift - VoiceOver for a later capsule. First %@ is hops/SNR title, second %@ is duration
          public static func offsetAccessibility(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.path.arrival.offsetAccessibility", String(describing: p1), String(describing: p2), fallback: "%@, %@ after the first arrival")
          }
        }
        public enum Distance {
          /// Location: PathDistanceBanner.swift - VoiceOver label for path distance help
          public static let incomplete = L10n.tr("Chats", "chats.path.distance.incomplete", fallback: "Path distance")
          /// Location: PathDistanceBanner.swift - Explanation that omitted hops can make distance incorrect
          public static let incompleteExplanation = L10n.tr("Chats", "chats.path.distance.incompleteExplanation", fallback: "Distance may be inaccurate. Hops that are unknown, have no location, or match more than one node are not included in the calculation.")
          /// Location: PathDistanceBanner.swift - Title for path distance popover
          public static let incompleteTitle = L10n.tr("Chats", "chats.path.distance.incompleteTitle", fallback: "Path Distance")
        }
        public enum Hop {
          /// Heard from %@
          public static func heardFrom(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.path.hop.heardFrom", String(describing: p1), fallback: "Heard from %@")
          }
          /// Location: PathHopRowView.swift - Accessibility value format for non-last hops - %@ is hex ID
          public static func nodeId(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.path.hop.nodeId", String(describing: p1), fallback: "Node ID: %@")
          }
          /// Location: PathHopRowView.swift - Label for intermediate hops - %d is hop number
          public static func number(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.path.hop.number", p1, fallback: "Hop %d")
          }
          /// Location: PathHopRowView.swift - Accessibility text for path hop names resolved from a short prefix
          public static let possibleMatch = L10n.tr("Chats", "chats.path.hop.possibleMatch", fallback: "Possible match, matched by short prefix")
          /// Location: FallbackMatchIndicatorView.swift - Explanation of what a possible match means
          public static let possibleMatchExplanation = L10n.tr("Chats", "chats.path.hop.possibleMatchExplanation", fallback: "Multiple nodes share this prefix. The displayed name may not be correct.")
          /// Location: FallbackMatchIndicatorView.swift - Title for possible match explanation popover
          public static let possibleMatchTitle = L10n.tr("Chats", "chats.path.hop.possibleMatchTitle", fallback: "Possible Match")
          /// Location: PathHopRowView.swift - RSSI on the receiver row. %d is dBm
          public static func rssi(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.path.hop.rssi", p1, fallback: "RSSI %d dBm")
          }
          /// Location: PathHopRowView.swift - Label for sender (first hop)
          public static let sender = L10n.tr("Chats", "chats.path.hop.sender", fallback: "Sender")
          /// Location: PathHopRowView.swift - Accessibility value format for last hop - %@ is quality, %@ is SNR
          public static func signalQuality(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.path.hop.signalQuality", String(describing: p1), String(describing: p2), fallback: "Signal quality: %@, SNR %@ dB")
          }
          /// Location: PathHopRowView.swift - Unknown signal quality
          public static let signalUnknown = L10n.tr("Chats", "chats.path.hop.signalUnknown", fallback: "Unknown")
          /// Location: PathHopRowView.swift - Unknown node name
          public static let unknown = L10n.tr("Chats", "chats.path.hop.unknown", fallback: "<unknown>")
        }
        public enum Receiver {
          /// Location: PathHopRowView.swift - Label for receiver (your device)
          public static let label = L10n.tr("Chats", "chats.path.receiver.label", fallback: "Receiver")
          /// Location: MessagePathSheet.swift - Fallback name when device name unavailable
          public static let you = L10n.tr("Chats", "chats.path.receiver.you", fallback: "You")
        }
        public enum Unavailable {
          /// Location: MessagePathSheet.swift - Empty state description
          public static let description = L10n.tr("Chats", "chats.path.unavailable.description", fallback: "Path data is not available for this message")
          /// Location: MessagePathSheet.swift - Empty state title
          public static let title = L10n.tr("Chats", "chats.path.unavailable.title", fallback: "Path Unavailable")
        }
        public enum Unplaceable {
          /// Location: MessagePathMapView.swift - Empty state description when hops exist but none can be placed
          public static let description = L10n.tr("Chats", "chats.path.unplaceable.description", fallback: "Hops that are unknown, have no location, or match more than one node aren't placed on the map.")
          /// Location: MessagePathMapView.swift - Empty state title when hops exist but none can be placed
          public static let title = L10n.tr("Chats", "chats.path.unplaceable.title", fallback: "Can't Place Path")
        }
      }
      public enum Preview {
        /// Location: TapToLoadPreview.swift - Loading state text
        public static let loading = L10n.tr("Chats", "chats.preview.loading", fallback: "Loading preview...")
        /// Location: TapToLoadPreview.swift - Loading accessibility label format - %@ is host
        public static func loadingAccessibility(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.preview.loadingAccessibility", String(describing: p1), fallback: "Loading preview for %@")
        }
        /// Location: TapToLoadPreview.swift - Loading accessibility hint
        public static let loadingHint = L10n.tr("Chats", "chats.preview.loadingHint", fallback: "Please wait")
        /// Location: TapToLoadPreview.swift - Idle accessibility label format - %@ is host
        public static func tapAccessibility(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.preview.tapAccessibility", String(describing: p1), fallback: "Load preview for %@")
        }
        /// Location: TapToLoadPreview.swift - Idle accessibility hint
        public static let tapHint = L10n.tr("Chats", "chats.preview.tapHint", fallback: "Fetches title and image from the website")
        /// Location: TapToLoadPreview.swift - Idle state text
        public static let tapToLoad = L10n.tr("Chats", "chats.preview.tapToLoad", fallback: "Tap to load preview")
      }
      public enum QuickReply {
        /// Pill button at the end of the Quick Reply strip opening Quick Replies settings
        public static let customize = L10n.tr("Chats", "chats.quickReply.customize", fallback: "Customize")
        /// Accessibility hint for the customize button at the end of the Quick Reply strip
        public static let customizeAccessibilityHint = L10n.tr("Chats", "chats.quickReply.customizeAccessibilityHint", fallback: "Opens Quick Replies settings")
        /// Accessibility label for the customize button at the end of the Quick Reply strip
        public static let customizeAccessibilityLabel = L10n.tr("Chats", "chats.quickReply.customizeAccessibilityLabel", fallback: "Customize Quick Replies")
        /// Empty-state description explaining which templates appear in Quick Messages
        public static let emptyDescription = L10n.tr("Chats", "chats.quickReply.emptyDescription", fallback: "Create templates for check-ins, test pings, and status updates.")
        /// Empty-state title when no standalone Quick Messages exist
        public static let emptyTitle = L10n.tr("Chats", "chats.quickReply.emptyTitle", fallback: "No Quick Messages")
        /// VoiceOver announcement after tapping a Quick Reply pill
        public static let insertedAnnouncement = L10n.tr("Chats", "chats.quickReply.insertedAnnouncement", fallback: "Inserted quick reply into composer")
        /// Toolbar button in Quick Messages sheet to open Quick Replies settings
        public static let manageAction = L10n.tr("Chats", "chats.quickReply.manageAction", fallback: "Manage")
        /// Empty-state CTA button to create a new standalone Quick Message
        public static let newQuickMessageButton = L10n.tr("Chats", "chats.quickReply.newQuickMessageButton", fallback: "New Quick Message")
        /// Accessibility hint for a Quick Reply pill
        public static let pillAccessibilityHint = L10n.tr("Chats", "chats.quickReply.pillAccessibilityHint", fallback: "Inserts this reply into the message composer")
        /// Accessibility label for a Quick Reply pill; %@ is the resolved reply text
        public static func pillAccessibilityLabel(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.quickReply.pillAccessibilityLabel", String(describing: p1), fallback: "Quick reply: %@")
        }
        /// Leaf action in the chat share menu opening the Quick Messages picker
        public static let quickMessagesMenu = L10n.tr("Chats", "chats.quickReply.quickMessagesMenu", fallback: "Quick Messages")
        /// Navigation title of the Quick Messages picker sheet
        public static let quickMessagesTitle = L10n.tr("Chats", "chats.quickReply.quickMessagesTitle", fallback: "Quick Messages")
        /// Search bar placeholder inside the Quick Messages picker sheet
        public static let searchPrompt = L10n.tr("Chats", "chats.quickReply.searchPrompt", fallback: "Search quick messages")
        /// Caption above Quick Reply pills when a non-first Arrival is selected; %d is the 1-based arrival number
        public static func usingArrival(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.quickReply.usingArrival", p1, fallback: "Using Arrival %d")
        }
        public enum Unavailable {
          /// Subtitle when altitude is unavailable
          public static let altitude = L10n.tr("Chats", "chats.quickReply.unavailable.altitude", fallback: "Altitude unavailable")
          /// Subtitle when radio battery level is unavailable
          public static let battery = L10n.tr("Chats", "chats.quickReply.unavailable.battery", fallback: "Battery level unavailable")
          /// Subtitle when location coordinates are unavailable
          public static let location = L10n.tr("Chats", "chats.quickReply.unavailable.location", fallback: "Location unavailable")
          /// Subtitle when a Quick Message requires a connected radio
          public static let radioNotConnected = L10n.tr("Chats", "chats.quickReply.unavailable.radioNotConnected", fallback: "Connect a radio to use this message")
          /// Subtitle when no active flood region is available
          public static let region = L10n.tr("Chats", "chats.quickReply.unavailable.region", fallback: "No active region")
          /// Subtitle when a message-only variable is used in a Quick Message
          public static let repliesOnly = L10n.tr("Chats", "chats.quickReply.unavailable.repliesOnly", fallback: "Only available when replying to a message")
          /// Subtitle while waiting for an updated location fix
          public static let waitingForLocation = L10n.tr("Chats", "chats.quickReply.unavailable.waitingForLocation", fallback: "Waiting for location…")
        }
      }
      public enum Repeats {
        /// Location: RepeatRowView.swift - Unknown repeater name
        public static let unknownRepeater = L10n.tr("Chats", "chats.repeats.unknownRepeater", fallback: "<unknown repeater>")
        /// Location: ActionsDetailsSection.swift - Opens the heard-repeats map from the Repeat Details section
        public static let viewOnMap = L10n.tr("Chats", "chats.repeats.viewOnMap", fallback: "View on Map")
        public enum EmptyState {
          /// Location: RepeatDetailsSheet.swift - Empty state description
          public static let description = L10n.tr("Chats", "chats.repeats.emptyState.description", fallback: "Repeats will appear here as your message propagates through the mesh")
          /// Location: RepeatDetailsSheet.swift - Empty state title
          public static let title = L10n.tr("Chats", "chats.repeats.emptyState.title", fallback: "No repeats yet")
        }
        public enum Hop {
          /// Location: RepeatRowView.swift - Plural hops label - %d is count
          public static func plural(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.repeats.hop.plural", p1, fallback: "%d Hops")
          }
          /// Location: RepeatRowView.swift - Singular hop label
          public static let singular = L10n.tr("Chats", "chats.repeats.hop.singular", fallback: "1 Hop")
        }
        public enum Row {
          /// Location: RepeatRowView.swift - Accessibility label format - %@ is repeater name
          public static func accessibility(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.repeats.row.accessibility", String(describing: p1), fallback: "Repeat from %@")
          }
          /// Location: RepeatRowView.swift - Accessibility value format - %@ is quality, %@ is SNR, %@ is RSSI
          public static func accessibilityValue(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Chats", "chats.repeats.row.accessibilityValue", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%@ signal, SNR %@, RSSI %@")
          }
        }
      }
      public enum Room {
        /// Location: RoomConversationRow.swift - Status when room is connected
        public static let connected = L10n.tr("Chats", "chats.room.connected", fallback: "Connected")
        /// Location: RoomConversationRow.swift - Prompt to reconnect to room
        public static let tapToReconnect = L10n.tr("Chats", "chats.room.tapToReconnect", fallback: "Tap to reconnect")
      }
      public enum RoomAuth {
        public enum NotFound {
          /// Location: RoomAuthenticationSheet.swift - Error description when room not found
          public static let description = L10n.tr("Chats", "chats.roomAuth.notFound.description", fallback: "Could not find the room contact")
          /// Location: RoomAuthenticationSheet.swift - Error title when room not found
          public static let title = L10n.tr("Chats", "chats.roomAuth.notFound.title", fallback: "Room Not Found")
        }
      }
      public enum Row {
        /// Location: ConversationRow.swift, ChannelConversationRow.swift, RoomConversationRow.swift - Accessibility label for failed-send indicator
        public static let failedSend = L10n.tr("Chats", "chats.row.failedSend", fallback: "Failed to send")
        /// Location: MutedIndicator.swift - Accessibility label for mentions-only indicator
        public static let mentionsOnly = L10n.tr("Chats", "chats.row.mentionsOnly", fallback: "Mentions only")
        /// Location: MutedIndicator.swift - Accessibility label for muted indicator
        public static let muted = L10n.tr("Chats", "chats.row.muted", fallback: "Muted")
        /// Location: ConversationRow.swift, ChannelConversationRow.swift - Default text when no messages exist
        public static let noMessages = L10n.tr("Chats", "chats.row.noMessages", fallback: "No messages yet")
        /// Location: ConversationRow.swift, ChannelConversationRow.swift, RoomConversationRow.swift - Accessibility label for the pin indicator
        public static let pin = L10n.tr("Chats", "chats.row.pin", fallback: "Pinned")
        public enum ActionsMenu {
          /// Location: ConversationListContent.swift - Accessibility label for the row actions menu
          public static let accessibilityLabel = L10n.tr("Chats", "chats.row.actionsMenu.accessibilityLabel", fallback: "Conversation actions")
        }
      }
      public enum ScanQR {
        /// Location: ScanChannelQRView.swift - Instruction to point camera
        public static let instruction = L10n.tr("Chats", "chats.scanQR.instruction", fallback: "Point your camera at a channel QR code")
        /// Location: ScanChannelQRView.swift - Button to open settings
        public static let openSettings = L10n.tr("Chats", "chats.scanQR.openSettings", fallback: "Open Settings")
        /// Location: ScanChannelQRView.swift - Button to scan again
        public static let scanAgain = L10n.tr("Chats", "chats.scanQR.scanAgain", fallback: "Scan Again")
        /// Location: ScanChannelQRView.swift - Navigation title
        public static let title = L10n.tr("Chats", "chats.scanQR.title", fallback: "Scan QR Code")
        public enum Error {
          /// Location: ScanChannelQRView.swift - Error for invalid QR format
          public static let invalidFormat = L10n.tr("Chats", "chats.scanQR.error.invalidFormat", fallback: "Invalid QR code format")
        }
        public enum NotAvailable {
          /// Location: ScanChannelQRView.swift - Error description when scanner not available
          public static let description = L10n.tr("Chats", "chats.scanQR.notAvailable.description", fallback: "QR scanning is not supported on this device")
          /// Location: ScanChannelQRView.swift - Error when scanner not available
          public static let title = L10n.tr("Chats", "chats.scanQR.notAvailable.title", fallback: "Scanner Not Available")
        }
        public enum PermissionDenied {
          /// Location: ScanChannelQRView.swift - Camera permission denied message
          public static let message = L10n.tr("Chats", "chats.scanQR.permissionDenied.message", fallback: "Please enable camera access in Settings to scan QR codes.")
          /// Location: ScanChannelQRView.swift - Camera permission denied title
          public static let title = L10n.tr("Chats", "chats.scanQR.permissionDenied.title", fallback: "Camera Access Required")
        }
      }
      public enum ScrollButton {
        public enum Badge {
          /// Location: ScrollToMentionButton.swift, ScrollToBottomButton.swift - Badge text for 99+ unread
          public static let overflow = L10n.tr("Chats", "chats.scrollButton.badge.overflow", fallback: "99+")
        }
        public enum ScrollToBottom {
          /// Location: ScrollToBottomButton.swift - Accessibility label for scroll to bottom button
          public static let accessibilityLabel = L10n.tr("Chats", "chats.scrollButton.scrollToBottom.accessibilityLabel", fallback: "Scroll to latest message")
          /// Location: ScrollToBottomButton.swift - Accessibility value for unread message count - %d is the number of unread messages
          public static func accessibilityValue(_ p1: Int) -> String {
            return L10n.tr("Chats", "chats.scrollButton.scrollToBottom.accessibilityValue", p1, fallback: "%d unread messages")
          }
        }
      }
      public enum Search {
        /// Location: ChatConversationView.swift - Toolbar search button label
        public static let action = L10n.tr("Chats", "chats.search.action", fallback: "Search")
        /// Location: ChatSearchFindBar.swift - Clear search query button label
        public static let clear = L10n.tr("Chats", "chats.search.clear", fallback: "Clear search")
        /// Location: ChatSearchState.swift - Inline error when conversation search fails
        public static let error = L10n.tr("Chats", "chats.search.error", fallback: "Search failed")
        /// Location: ChatSearchFindBar.swift - Scoped search placeholder - %@ is conversation title
        public static func inConversation(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.search.inConversation", String(describing: p1), fallback: "Search in %@")
        }
        /// Location: ChatSearchFindBar.swift - Match position label - %d is 1-based match index, %d is total matches
        public static func matchPosition(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.search.matchPosition", p1, p2, fallback: "%d of %d")
        }
        /// Location: ChatSearchFindBar.swift - Compact match position label - %d is 1-based match index, %d is total matches
        public static func matchPositionCompact(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Chats", "chats.search.matchPositionCompact", p1, p2, fallback: "%d/%d")
        }
        /// Location: ChatSearchState.swift - Inline error when a matched message cannot be shown
        public static let messageUnavailable = L10n.tr("Chats", "chats.search.messageUnavailable", fallback: "Message is no longer available")
        /// Location: ChatSearchFindBar.swift - Step to newer match button label
        public static let nextMatch = L10n.tr("Chats", "chats.search.nextMatch", fallback: "Newer match")
        /// Location: ChatSearchFindBar.swift - Empty search results counter label
        public static let noMatches = L10n.tr("Chats", "chats.search.noMatches", fallback: "No matches")
        /// Location: ChatsView.swift - Search placeholder
        public static let placeholder = L10n.tr("Chats", "chats.search.placeholder", fallback: "Search conversations")
        /// Location: ChatSearchFindBar.swift - Step to older match button label
        public static let previousMatch = L10n.tr("Chats", "chats.search.previousMatch", fallback: "Older match")
        /// Location: ChatSearchResultsSheet.swift - Title for in-conversation search results sheet
        public static let resultsTitle = L10n.tr("Chats", "chats.search.resultsTitle", fallback: "Search Results")
        /// Location: ChatSearchFindBar.swift - Notice shown when searching a disconnected room
        public static let savedMessagesNotice = L10n.tr("Chats", "chats.search.savedMessagesNotice", fallback: "Searching saved messages")
        /// Location: GlobalSearchResultsView.swift - Button to expand hidden conversation matches - %d is total count
        public static func seeAllConversations(_ p1: Int) -> String {
          return L10n.tr("Chats", "chats.search.seeAllConversations", p1, fallback: "See All (%d)")
        }
        /// Location: GlobalSearchResultsView.swift - Button to collapse expanded conversation matches
        public static let showFewerConversations = L10n.tr("Chats", "chats.search.showFewerConversations", fallback: "Show Fewer")
        /// Location: ChatSearchFindBar.swift - Button to open search results list sheet
        public static let showResultsList = L10n.tr("Chats", "chats.search.showResultsList", fallback: "Show results list")
        public enum Section {
          /// Location: GlobalSearchResultsView.swift - Section header for matching conversations
          public static let conversations = L10n.tr("Chats", "chats.search.section.conversations", fallback: "Conversations")
          /// Location: GlobalSearchResultsView.swift - Section header for matching messages
          public static let messages = L10n.tr("Chats", "chats.search.section.messages", fallback: "Messages")
        }
      }
      public enum SendDM {
        /// Location: SendDMSheet.swift - Purpose: Cancel button
        public static let cancel = L10n.tr("Chats", "chats.sendDM.cancel", fallback: "Cancel")
        /// Location: SendDMSheet.swift - Purpose: Name-based matching limitation warning
        public static let limitation = L10n.tr("Chats", "chats.sendDM.limitation", fallback: "Channel messages don't include sender identity. This match is by name only — the contact could be someone else with the same name.")
        /// Location: SendDMSheet.swift - Purpose: Section header listing matching contacts
        public static let matchingContacts = L10n.tr("Chats", "chats.sendDM.matchingContacts", fallback: "Select a contact to message:")
        /// Location: SendDMSheet.swift - Purpose: Empty-state message when no contact matches
        public static func noMatches(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.sendDM.noMatches", String(describing: p1), fallback: "No contact named \"%@\" was found.")
        }
        /// Location: SendDMSheet.swift - Purpose: Sheet title with sender name
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Chats", "chats.sendDM.title", String(describing: p1), fallback: "Send DM to \"%@\"")
        }
      }
      public enum Share {
        /// Location: ChatShareMenu.swift - Share menu action to share a contact
        public static let contact = L10n.tr("Chats", "chats.share.contact", fallback: "Share Contact")
        /// Location: ChatShareMenu.swift - Share menu action to share the current location
        public static let location = L10n.tr("Chats", "chats.share.location", fallback: "Share Location")
        /// Location: ChatShareMenu.swift - Share menu action to share the user's own node info
        public static let myInfo = L10n.tr("Chats", "chats.share.myInfo", fallback: "Share My Info")
      }
      public enum SharedRoute {
        public enum Card {
          /// Location: SharedRouteCard.swift - Accessibility hint
          public static let accessibilityHint = L10n.tr("Chats", "chats.sharedRoute.card.accessibilityHint", fallback: "Opens a map showing the shared route")
          /// Location: SharedRouteCard.swift - Accessibility label - %@ is the card summary
          public static func accessibilityLabel(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.sharedRoute.card.accessibilityLabel", String(describing: p1), fallback: "Show shared route, %@")
          }
          /// Location: SharedRouteCard.swift - Card summary - %d is hop count, %@ is the hop hex ID list
          public static func summary(_ p1: Int, _ p2: Any) -> String {
            return L10n.tr("Chats", "chats.sharedRoute.card.summary", p1, String(describing: p2), fallback: "%d hops via %@")
          }
          /// Location: SharedRouteCard.swift - Card summary for a single hop - %@ is the hop hex ID list
          public static func summaryOneHop(_ p1: Any) -> String {
            return L10n.tr("Chats", "chats.sharedRoute.card.summaryOneHop", String(describing: p1), fallback: "1 hop via %@")
          }
          /// Location: SharedRouteCard.swift - Title of the card shown under a message containing a shared route
          public static let title = L10n.tr("Chats", "chats.sharedRoute.card.title", fallback: "Shared Route")
        }
        public enum Unavailable {
          /// Location: MessagePathMapView.swift - Empty state when no repeater in a shared route has a known location
          public static let description = L10n.tr("Chats", "chats.sharedRoute.unavailable.description", fallback: "None of this route's repeaters have a known location on this device")
        }
      }
      public enum Signal {
        /// Location: UnifiedMessageBubble.swift - SNR quality excellent
        public static let excellent = L10n.tr("Chats", "chats.signal.excellent", fallback: "Excellent")
        /// Location: UnifiedMessageBubble.swift - SNR quality fair
        public static let fair = L10n.tr("Chats", "chats.signal.fair", fallback: "Fair")
        /// Location: UnifiedMessageBubble.swift - SNR quality good
        public static let good = L10n.tr("Chats", "chats.signal.good", fallback: "Good")
        /// Location: UnifiedMessageBubble.swift - SNR quality poor
        public static let poor = L10n.tr("Chats", "chats.signal.poor", fallback: "Poor")
      }
      public enum Suggestions {
        /// Location: MentionSuggestionView.swift - Accessibility label for mention suggestions popup
        public static let accessibilityLabel = L10n.tr("Chats", "chats.suggestions.accessibilityLabel", fallback: "Mention suggestions")
      }
      public enum Timestamp {
        /// Location: RelativeTimestampText.swift - Timestamp for messages under 1 minute old
        public static let now = L10n.tr("Chats", "chats.timestamp.now", fallback: "Now")
      }
      public enum Tip {
        public enum DeviceMenu {
          /// Location: DeviceMenuTip.swift - Purpose: Tip message explaining device menu features
          public static let message = L10n.tr("Chats", "chats.tip.deviceMenu.message", fallback: "Manage your connection, send advertisements, and check battery. The radio stays connected even after force quit. Tap Disconnect to turn off the link.")
          /// Location: DeviceMenuTip.swift - Purpose: Tip title introducing device menu
          public static let title = L10n.tr("Chats", "chats.tip.deviceMenu.title", fallback: "Your Device Menu")
        }
      }
    }
    public enum Reactions {
      /// Location: ReactionBadgesView.swift - Accessibility label for reaction badge - %@ is emoji, %d is count
      public static func badge(_ p1: Any, _ p2: Int) -> String {
        return L10n.tr("Chats", "reactions.badge", String(describing: p1), p2, fallback: "%@ %d")
      }
      /// Location: ReactionBadgesView.swift - Accessibility hint for reaction badge
      public static let badgeHint = L10n.tr("Chats", "reactions.badge_hint", fallback: "Shows who reacted")
      /// Location: ReactionBadgesView.swift - Accessibility label for overflow badge - %d is count
      public static func moreBadge(_ p1: Int) -> String {
        return L10n.tr("Chats", "reactions.more_badge", p1, fallback: "%d more reaction types")
      }
      /// Location: ReactionBadgesView.swift - Accessibility hint for overflow badge
      public static let moreBadgeHint = L10n.tr("Chats", "reactions.more_badge_hint", fallback: "Shows all reactions")
      /// Location: EmojiPickerRow.swift - Label for more emojis button
      public static let moreEmojis = L10n.tr("Chats", "reactions.more_emojis", fallback: "More emojis")
      /// Location: ReactionDetailsSheet.swift - Navigation title
      public static let title = L10n.tr("Chats", "reactions.title", fallback: "Reactions")
      public enum Emoji {
        /// Location: EmojiPickerSheet.swift - Search placeholder
        public static let searchPlaceholder = L10n.tr("Chats", "reactions.emoji.searchPlaceholder", fallback: "Search emojis")
        public enum Category {
          /// Location: EmojiProvider.swift - Activity category
          public static let activity = L10n.tr("Chats", "reactions.emoji.category.activity", fallback: "Activity")
          /// Location: EmojiProvider.swift - Flags category
          public static let flags = L10n.tr("Chats", "reactions.emoji.category.flags", fallback: "Flags")
          /// Location: EmojiProvider.swift - Foods category
          public static let foods = L10n.tr("Chats", "reactions.emoji.category.foods", fallback: "Food & Drink")
          /// Location: EmojiProvider.swift - Frequently used category
          public static let frequent = L10n.tr("Chats", "reactions.emoji.category.frequent", fallback: "Frequently Used")
          /// Location: EmojiProvider.swift - Nature category
          public static let nature = L10n.tr("Chats", "reactions.emoji.category.nature", fallback: "Animals & Nature")
          /// Location: EmojiProvider.swift - Objects category
          public static let objects = L10n.tr("Chats", "reactions.emoji.category.objects", fallback: "Objects")
          /// Location: EmojiProvider.swift - People category
          public static let people = L10n.tr("Chats", "reactions.emoji.category.people", fallback: "Smileys & People")
          /// Location: EmojiProvider.swift - Places category
          public static let places = L10n.tr("Chats", "reactions.emoji.category.places", fallback: "Travel & Places")
          /// Location: EmojiProvider.swift - Symbols category
          public static let symbols = L10n.tr("Chats", "reactions.emoji.category.symbols", fallback: "Symbols")
        }
      }
      public enum EmptyState {
        /// Location: ReactionDetailsSheet.swift - Empty state description
        public static let description = L10n.tr("Chats", "reactions.emptyState.description", fallback: "No one has reacted to this message yet")
        /// Location: ReactionDetailsSheet.swift - Empty state title
        public static let title = L10n.tr("Chats", "reactions.emptyState.title", fallback: "No Reactions")
      }
    }
  }
  public enum Contacts {
    public enum Contacts {
      public enum Action {
        /// Add a repeater to the Watchlist
        public static let addToWatchlist = L10n.tr("Contacts", "contacts.action.addToWatchlist", fallback: "Add to Watchlist")
        /// Location: ContactContextMenuModifier - Purpose: Block action
        public static let block = L10n.tr("Contacts", "contacts.action.block", fallback: "Block")
        /// Remove a repeater from the Watchlist
        public static let removeFromWatchlist = L10n.tr("Contacts", "contacts.action.removeFromWatchlist", fallback: "Remove from Watchlist")
        /// Location: ContactContextMenuModifier - Purpose: Unblock action
        public static let unblock = L10n.tr("Contacts", "contacts.action.unblock", fallback: "Unblock")
        /// Location: ContactContextMenuModifier - Purpose: Unfavorite action
        public static let unfavorite = L10n.tr("Contacts", "contacts.action.unfavorite", fallback: "Unfavorite")
      }
      public enum Add {
        /// Location: AddContactSheet.swift - Purpose: Add button
        public static let add = L10n.tr("Contacts", "contacts.add.add", fallback: "Add")
        /// Location: ContactAddConfirmationContent.swift - Purpose: Footer when the scanned public key already matches a contact
        public static let alreadyAdded = L10n.tr("Contacts", "contacts.add.alreadyAdded", fallback: "Already added")
        /// Location: AddContactSheet.swift - Purpose: Character count status
        public static func characterCount(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.add.characterCount", p1, p2, fallback: "%d/%d characters")
        }
        /// Location: AddContactSheet.swift - Purpose: Contact name placeholder
        public static let contactName = L10n.tr("Contacts", "contacts.add.contactName", fallback: "Contact Name")
        /// Location: AddContactSheet.swift - Purpose: Public key placeholder
        public static func hexPlaceholder(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.add.hexPlaceholder", p1, fallback: "%d hex characters")
        }
        /// Location: AddContactSheet.swift - Purpose: Name section header
        public static let name = L10n.tr("Contacts", "contacts.add.name", fallback: "Name")
        /// Add Node
        public static let nodeTitle = L10n.tr("Contacts", "contacts.add.nodeTitle", fallback: "Add Node")
        /// Location: AddContactSheet.swift - Purpose: Paste URL button label
        public static let pasteURL = L10n.tr("Contacts", "contacts.add.pasteURL", fallback: "Paste Contact URL")
        /// Location: AddContactSheet.swift - Purpose: Paste URL section footer
        public static let pasteURLFooter = L10n.tr("Contacts", "contacts.add.pasteURLFooter", fallback: "Paste a meshcore:// contact link to auto-fill the fields above")
        /// Location: AddContactSheet.swift - Purpose: Public key section header
        public static let publicKey = L10n.tr("Contacts", "contacts.add.publicKey", fallback: "Public Key")
        /// Location: AddContactSheet.swift - Purpose: Public key footer
        public static func publicKeyFooter(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.add.publicKeyFooter", p1, fallback: "Enter the %d-character hexadecimal public key of the contact")
        }
        /// Location: ContactAddConfirmationContent.swift - Purpose: Caption when the QR name differs from the saved contact; %@ is the QR name
        public static func scannedAs(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.add.scannedAs", String(describing: p1), fallback: "Scanned as %@")
        }
        /// Location: AddContactSheet.swift - Purpose: Scan QR button label
        public static let scanQR = L10n.tr("Contacts", "contacts.add.scanQR", fallback: "Scan QR Code")
        /// Location: AddContactSheet.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.add.title", fallback: "Add Contact")
        /// Location: AddContactSheet.swift - Purpose: Type section header
        public static let type = L10n.tr("Contacts", "contacts.add.type", fallback: "Type")
        /// Location: AddContactSheet.swift - Purpose: Valid key status
        public static let valid = L10n.tr("Contacts", "contacts.add.valid", fallback: "Valid")
        /// Location: ContactAddConfirmationContent.swift - Purpose: Primary button when the scanned contact already exists
        public static let view = L10n.tr("Contacts", "contacts.add.view", fallback: "View")
        /// Location: ContactAddConfirmationContent.swift - Purpose: VoiceOver label for View; %@ is the saved contact name
        public static func viewAccessibility(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.add.viewAccessibility", String(describing: p1), fallback: "View %@")
        }
        public enum Error {
          /// Location: AddContactSheet.swift - Purpose: Invalid public key format error
          public static let invalidFormat = L10n.tr("Contacts", "contacts.add.error.invalidFormat", fallback: "Invalid public key format")
          /// Location: AddContactSheet.swift - Purpose: Invalid public key size error
          public static func invalidSize(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Contacts", "contacts.add.error.invalidSize", p1, p2, fallback: "Public key must be %d bytes (%d hex characters)")
          }
          /// Location: AddContactSheet.swift - Purpose: Invalid paste URL error
          public static let invalidURL = L10n.tr("Contacts", "contacts.add.error.invalidURL", fallback: "Clipboard does not contain a valid contact URL")
          /// Location: AddContactSheet.swift, DiscoveryView.swift - Purpose: Node list full error with max count
          public static func nodeListFull(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.add.error.nodeListFull", p1, fallback: "Node list is full (max %d nodes)")
          }
          /// Location: AddContactSheet.swift, DiscoveryView.swift - Purpose: Node list full error without max count
          public static let nodeListFullSimple = L10n.tr("Contacts", "contacts.add.error.nodeListFullSimple", fallback: "Node list is full")
          /// Location: AddContactSheet.swift - Purpose: Not connected error
          public static let notConnected = L10n.tr("Contacts", "contacts.add.error.notConnected", fallback: "Not connected to device")
        }
      }
      public enum Blocked {
        /// Location: BlockedContactsView.swift - Purpose: Loading progress
        public static let loading = L10n.tr("Contacts", "contacts.blocked.loading", fallback: "Loading...")
        /// Location: BlockedContactsView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.blocked.title", fallback: "Blocked Contacts")
        public enum Empty {
          /// Location: BlockedContactsView.swift - Purpose: Empty state description
          public static let description = L10n.tr("Contacts", "contacts.blocked.empty.description", fallback: "Contacts you block will appear here.")
          /// Location: BlockedContactsView.swift - Purpose: Empty state title
          public static let title = L10n.tr("Contacts", "contacts.blocked.empty.title", fallback: "No Blocked Contacts")
        }
      }
      public enum CodeInput {
        public enum Error {
          /// Location: TracePathViewModel.swift - Purpose: Already in path error
          public static func alreadyInPath(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.codeInput.error.alreadyInPath", String(describing: p1), fallback: "%@ already in path")
          }
          /// Location: TracePathViewModel.swift - Purpose: Invalid format error
          public static func invalidFormat(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.codeInput.error.invalidFormat", String(describing: p1), fallback: "Invalid format: %@")
          }
          /// Location: TracePathViewModel.swift - Purpose: Not found error
          public static func notFound(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.codeInput.error.notFound", String(describing: p1), fallback: "%@ not found")
          }
        }
      }
      public enum Common {
        /// Location: Multiple files - Purpose: Generic Cancel button
        public static let cancel = L10n.tr("Contacts", "contacts.common.cancel", fallback: "Cancel")
        /// Location: Multiple files - Purpose: Generic Delete button
        public static let delete = L10n.tr("Contacts", "contacts.common.delete", fallback: "Delete")
        /// Location: Multiple files - Purpose: Generic Done button
        public static let done = L10n.tr("Contacts", "contacts.common.done", fallback: "Done")
        /// Location: Multiple files - Purpose: Generic Edit button
        public static let edit = L10n.tr("Contacts", "contacts.common.edit", fallback: "Edit")
        /// Location: Multiple files - Purpose: Generic Error alert title
        public static let error = L10n.tr("Contacts", "contacts.common.error", fallback: "Error")
        /// Location: Multiple files - Purpose: Fallback error message
        public static let errorOccurred = L10n.tr("Contacts", "contacts.common.errorOccurred", fallback: "An error occurred")
        /// Location: Multiple files - Purpose: Generic OK button
        public static let ok = L10n.tr("Contacts", "contacts.common.ok", fallback: "OK")
        /// Location: Multiple files - Purpose: Generic Save button
        public static let save = L10n.tr("Contacts", "contacts.common.save", fallback: "Save")
      }
      public enum Detail {
        /// Location: ContactDetailView.swift - Purpose: Add to favorites button
        public static let addToFavorites = L10n.tr("Contacts", "contacts.detail.addToFavorites", fallback: "Add to Favorites")
        /// Location: ContactDetailView.swift - Purpose: Block contact button
        public static let blockContact = L10n.tr("Contacts", "contacts.detail.blockContact", fallback: "Block Contact")
        /// Location: ContactDetailView.swift - Purpose: Blocked status indicator
        public static let blocked = L10n.tr("Contacts", "contacts.detail.blocked", fallback: "Blocked")
        /// Location: ContactDetailView.swift - Purpose: Clear messages button
        public static let clearMessages = L10n.tr("Contacts", "contacts.detail.clearMessages", fallback: "Clear Messages")
        /// Location: ContactDetailView.swift - Purpose: Coordinates label
        public static let coordinates = L10n.tr("Contacts", "contacts.detail.coordinates", fallback: "Coordinates")
        /// Location: ContactDetailView.swift - Purpose: Copy route to clipboard
        public static let copyRoute = L10n.tr("Contacts", "contacts.detail.copyRoute", fallback: "Copy Route")
        /// Location: ContactDetailView.swift - Purpose: Danger zone section header
        public static let dangerZone = L10n.tr("Contacts", "contacts.detail.dangerZone", fallback: "Danger Zone")
        /// Location: ContactDetailView.swift - Purpose: Delete button with type
        public static func deleteType(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.detail.deleteType", String(describing: p1), fallback: "Delete %@")
        }
        /// Location: ContactDetailView.swift - Purpose: Path discovery in progress
        public static let discoveringPath = L10n.tr("Contacts", "contacts.detail.discoveringPath", fallback: "Discovering path...")
        /// Location: ContactDetailView.swift - Purpose: Discover path button
        public static let discoverPath = L10n.tr("Contacts", "contacts.detail.discoverPath", fallback: "Discover Path")
        /// Location: ContactDetailView.swift - Purpose: Edit path button
        public static let editPath = L10n.tr("Contacts", "contacts.detail.editPath", fallback: "Edit Path")
        /// Location: ContactDetailView.swift - Purpose: Favorite status indicator
        public static let favorite = L10n.tr("Contacts", "contacts.detail.favorite", fallback: "Favorite")
        /// Location: ContactDetailView.swift - Purpose: Footer for flood routing
        public static let floodFooter = L10n.tr("Contacts", "contacts.detail.floodFooter", fallback: "Messages are broadcast to all nodes. Discover Path to find an optimal route.")
        /// Location: ContactDetailView.swift - Purpose: Has location status indicator
        public static let hasLocation = L10n.tr("Contacts", "contacts.detail.hasLocation", fallback: "Has Location")
        /// Location: ContactDetailView.swift - Purpose: Hops away label
        public static let hopsAway = L10n.tr("Contacts", "contacts.detail.hopsAway", fallback: "Hops Away")
        /// Location: ContactDetailView.swift - Purpose: Info section header
        public static let info = L10n.tr("Contacts", "contacts.detail.info", fallback: "Info")
        /// Location: ContactDetailView.swift - Purpose: Join room button
        public static let joinRoom = L10n.tr("Contacts", "contacts.detail.joinRoom", fallback: "Join Room")
        /// Location: ContactDetailView.swift - Purpose: Last advert label
        public static let lastAdvert = L10n.tr("Contacts", "contacts.detail.lastAdvert", fallback: "Last Advert")
        /// Location: ContactDetailView.swift - Purpose: Last heard (phone-clock on-air) label
        public static let lastHeard = L10n.tr("Contacts", "contacts.detail.lastHeard", fallback: "Last Heard")
        /// Location: ContactDetailView.swift - Purpose: Location section header
        public static let location = L10n.tr("Contacts", "contacts.detail.location", fallback: "Location")
        /// Location: ContactDetailView.swift - Purpose: Management button
        public static let management = L10n.tr("Contacts", "contacts.detail.management", fallback: "Management")
        /// Location: ContactDetailView.swift - Purpose: Name label
        public static let name = L10n.tr("Contacts", "contacts.detail.name", fallback: "Name")
        /// Location: ContactDetailView.swift - Purpose: Nickname label
        public static let nickname = L10n.tr("Contacts", "contacts.detail.nickname", fallback: "Nickname")
        /// Location: ContactDetailView.swift - Purpose: No nickname placeholder
        public static let nicknameNone = L10n.tr("Contacts", "contacts.detail.nicknameNone", fallback: "None")
        /// Location: ContactDetailView.swift - Purpose: Open in Maps button
        public static let openInMaps = L10n.tr("Contacts", "contacts.detail.openInMaps", fallback: "Open in Maps")
        /// Location: ContactDetailView.swift - Purpose: Outbound path section header
        public static let outboundPath = L10n.tr("Contacts", "contacts.detail.outboundPath", fallback: "Outbound Path")
        /// Location: ContactDetailView.swift - Purpose: Footer for path routing
        public static let pathFooter = L10n.tr("Contacts", "contacts.detail.pathFooter", fallback: "Messages route through the path shown. Reset Path to use flood routing instead.")
        /// Location: ContactDetailView.swift - Purpose: Generalized ping button for non-repeater nodes
        public static let ping = L10n.tr("Contacts", "contacts.detail.ping", fallback: "Zero-Hop Ping")
        /// Location: ContactDetailView.swift - Purpose: Ping failure VoiceOver announcement
        public static let pingFailureAnnouncement = L10n.tr("Contacts", "contacts.detail.pingFailureAnnouncement", fallback: "Ping failed")
        /// Location: ContactDetailView.swift - Purpose: Ping failure accessibility label
        public static func pingFailureLabel(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.detail.pingFailureLabel", String(describing: p1), fallback: "Ping failed: %@")
        }
        /// Location: ContactDetailView.swift - Purpose: Ping no response message
        public static let pingNoResponse = L10n.tr("Contacts", "contacts.detail.pingNoResponse", fallback: "No response")
        /// Location: ContactDetailView.swift - Purpose: Ping success VoiceOver announcement
        public static func pingSuccessAnnouncement(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.detail.pingSuccessAnnouncement", p1, fallback: "Ping successful, %d milliseconds")
        }
        /// Location: ContactDetailView.swift - Purpose: Ping success accessibility label
        public static func pingSuccessLabel(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Contacts", "contacts.detail.pingSuccessLabel", p1, p2, p3, fallback: "Ping successful, %1$d milliseconds, %2$d decibels there, %3$d back")
        }
        /// Location: ContactDetailView.swift - Purpose: Public key label
        public static let publicKey = L10n.tr("Contacts", "contacts.detail.publicKey", fallback: "Public Key")
        /// Location: ContactDetailView.swift - Purpose: Remote CLI button
        public static let remoteCLI = L10n.tr("Contacts", "contacts.detail.remoteCLI", fallback: "Remote CLI")
        /// Location: ContactDetailView.swift - Purpose: Remove from favorites button
        public static let removeFromFavorites = L10n.tr("Contacts", "contacts.detail.removeFromFavorites", fallback: "Remove from Favorites")
        /// Location: ContactDetailView.swift - Purpose: Reset path button
        public static let resetPath = L10n.tr("Contacts", "contacts.detail.resetPath", fallback: "Reset Path")
        /// Location: ContactDetailView.swift - Purpose: Route label
        public static let route = L10n.tr("Contacts", "contacts.detail.route", fallback: "Route")
        /// Location: ContactDetailView.swift - Purpose: Accessibility label for direct route
        public static let routeDirect = L10n.tr("Contacts", "contacts.detail.routeDirect", fallback: "Route: Direct")
        /// Location: ContactDetailView.swift - Purpose: Accessibility label for flood route
        public static let routeFlood = L10n.tr("Contacts", "contacts.detail.routeFlood", fallback: "Route: Flood")
        /// Location: ContactDetailView.swift - Purpose: Accessibility label prefix for route
        public static func routePrefix(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.detail.routePrefix", String(describing: p1), fallback: "Route: %@")
        }
        /// Location: ContactDetailView.swift - Purpose: Saved History button for offline telemetry
        public static let savedHistory = L10n.tr("Contacts", "contacts.detail.savedHistory", fallback: "Telemetry History")
        /// Location: ContactDetailView.swift - Purpose: Discovery countdown
        public static func secondsRemaining(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.detail.secondsRemaining", p1, fallback: "Up to %d seconds remaining")
        }
        /// Location: ContactDetailView.swift - Purpose: Send message button
        public static let sendMessage = L10n.tr("Contacts", "contacts.detail.sendMessage", fallback: "Send Message")
        /// Location: ContactDetailView.swift - Purpose: Share contact button
        public static let shareContact = L10n.tr("Contacts", "contacts.detail.shareContact", fallback: "Share Contact")
        /// Location: ContactDetailView.swift - Purpose: Share contact error when advert is missing or stale
        public static let shareContactUnavailable = L10n.tr("Contacts", "contacts.detail.shareContactUnavailable", fallback: "Unable to share node. The node's advertisement may be missing or too old.")
        /// Location: ContactDetailView.swift - Purpose: Share via advert button
        public static let shareViaAdvert = L10n.tr("Contacts", "contacts.detail.shareViaAdvert", fallback: "Share Contact via Advert")
        /// Location: ContactDetailView.swift - Purpose: Technical section header
        public static let technical = L10n.tr("Contacts", "contacts.detail.technical", fallback: "Technical")
        /// Location: ContactDetailView.swift - Purpose: Telemetry button
        public static let telemetry = L10n.tr("Contacts", "contacts.detail.telemetry", fallback: "Telemetry")
        /// Location: ContactDetailView.swift - Purpose: Telemetry access sheet title
        public static let telemetryAccess = L10n.tr("Contacts", "contacts.detail.telemetryAccess", fallback: "Telemetry Access")
        /// Location: ContactDetailView.swift - Purpose: Type label
        public static let type = L10n.tr("Contacts", "contacts.detail.type", fallback: "Type")
        /// Location: ContactDetailView.swift - Purpose: Unblock contact button
        public static let unblockContact = L10n.tr("Contacts", "contacts.detail.unblockContact", fallback: "Unblock Contact")
        /// Location: ContactDetailView.swift - Purpose: Unread messages label
        public static let unreadMessages = L10n.tr("Contacts", "contacts.detail.unreadMessages", fallback: "Unread Messages")
        public enum Alert {
          /// Location: ContactDetailView.swift - Purpose: Path discovery alert title
          public static let pathDiscovery = L10n.tr("Contacts", "contacts.detail.alert.pathDiscovery", fallback: "Path Discovery")
          /// Location: ContactDetailView.swift - Purpose: Path error alert title
          public static let pathError = L10n.tr("Contacts", "contacts.detail.alert.pathError", fallback: "Path Error")
          public enum Block {
            /// Location: ContactDetailView.swift - Purpose: Block contact alert message
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.detail.alert.block.message", String(describing: p1), fallback: "You won't receive messages from %@. Their conversations will be hidden from your Chats list and new channel messages will be discarded. Unblocking will allow new messages, but discarded messages cannot be recovered.")
            }
            /// Location: ContactDetailView.swift - Purpose: Block contact alert title
            public static let title = L10n.tr("Contacts", "contacts.detail.alert.block.title", fallback: "Block Contact")
          }
          public enum ClearMessages {
            /// Location: ContactDetailView.swift - Purpose: Clear messages alert message
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.detail.alert.clearMessages.message", String(describing: p1), fallback: "All messages with %@ will be permanently deleted.")
            }
            /// Location: ContactDetailView.swift - Purpose: Clear messages alert title
            public static let title = L10n.tr("Contacts", "contacts.detail.alert.clearMessages.title", fallback: "Clear Messages?")
          }
          public enum Delete {
            /// Location: ContactDetailView.swift - Purpose: Delete contact alert message
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.detail.alert.delete.message", String(describing: p1), fallback: "This will remove %@ and delete all associated data. This action cannot be undone.")
            }
            /// Location: ContactDetailView.swift - Purpose: Delete contact alert title
            public static func title(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.detail.alert.delete.title", String(describing: p1), fallback: "Delete %@")
            }
          }
        }
        public enum Avatar {
          /// Location: ContactDetailView.swift - Purpose: Avatar edit menu option to pick an image file
          public static let chooseFile = L10n.tr("Contacts", "contacts.detail.avatar.chooseFile", fallback: "Choose File...")
          /// Location: ContactDetailView.swift - Purpose: Avatar edit menu option to pick a photo from the photo library
          public static let choosePhoto = L10n.tr("Contacts", "contacts.detail.avatar.choosePhoto", fallback: "Choose Photo")
          /// Location: ContactDetailView.swift - Purpose: Avatar edit menu title
          public static let chooseSource = L10n.tr("Contacts", "contacts.detail.avatar.chooseSource", fallback: "Change Profile Picture")
          /// Location: ContactDetailView.swift - Purpose: Error shown when the picked file isn't a valid image
          public static let invalidImage = L10n.tr("Contacts", "contacts.detail.avatar.invalidImage", fallback: "That file couldn't be used as a profile picture.")
          /// Location: ContactDetailView.swift - Purpose: Avatar edit menu option to remove the current photo
          public static let removePhoto = L10n.tr("Contacts", "contacts.detail.avatar.removePhoto", fallback: "Remove Photo")
          /// Location: ContactDetailView.swift - Purpose: VoiceOver suffix announced while a new profile picture is being saved
          public static let savingAnnouncement = L10n.tr("Contacts", "contacts.detail.avatar.savingAnnouncement", fallback: "Saving photo")
          public enum Crop {
            /// Location: AvatarCropView.swift - Purpose: Crop screen confirm button
            public static let choose = L10n.tr("Contacts", "contacts.detail.avatar.crop.choose", fallback: "Choose")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver action that pans the photo down
            public static let moveDown = L10n.tr("Contacts", "contacts.detail.avatar.crop.moveDown", fallback: "Move down")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver action that pans the photo left
            public static let moveLeft = L10n.tr("Contacts", "contacts.detail.avatar.crop.moveLeft", fallback: "Move left")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver action that pans the photo right
            public static let moveRight = L10n.tr("Contacts", "contacts.detail.avatar.crop.moveRight", fallback: "Move right")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver action that pans the photo up
            public static let moveUp = L10n.tr("Contacts", "contacts.detail.avatar.crop.moveUp", fallback: "Move up")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver label for the crop preview
            public static let preview = L10n.tr("Contacts", "contacts.detail.avatar.crop.preview", fallback: "Profile picture crop")
            /// Location: AvatarCropView.swift - Purpose: VoiceOver hint for zoom and move
            public static let previewHint = L10n.tr("Contacts", "contacts.detail.avatar.crop.previewHint", fallback: "Swipe up or down to zoom. Use the actions to move the photo.")
            /// Location: AvatarCropView.swift - Purpose: Crop screen navigation title
            public static let title = L10n.tr("Contacts", "contacts.detail.avatar.crop.title", fallback: "Move and Scale")
          }
        }
        public enum Error {
          /// Location: ContactDetailView.swift - Purpose: Clear messages services-unavailable error
          public static let servicesUnavailable = L10n.tr("Contacts", "contacts.detail.error.servicesUnavailable", fallback: "Services not available")
        }
      }
      public enum Discovery {
        /// Location: DiscoveryView.swift - Purpose: Add button
        public static let add = L10n.tr("Contacts", "contacts.discovery.add", fallback: "Add")
        /// Location: DiscoveryView.swift - Purpose: Button label when node is already added
        public static let added = L10n.tr("Contacts", "contacts.discovery.added", fallback: "Added")
        /// Location: DiscoveryView.swift - Purpose: Accessibility label for added button
        public static let addedAccessibility = L10n.tr("Contacts", "contacts.discovery.addedAccessibility", fallback: "Already added to contacts")
        /// Location: DiscoveryView.swift - Purpose: Clear all menu item
        public static let clear = L10n.tr("Contacts", "contacts.discovery.clear", fallback: "Clear All")
        /// Location: DiscoveryView.swift - Purpose: VoiceOver announcement after clearing
        public static let clearedAllNodes = L10n.tr("Contacts", "contacts.discovery.clearedAllNodes", fallback: "All discovered nodes cleared")
        /// Location: DiscoveryView.swift - Purpose: More menu accessibility label
        public static let menu = L10n.tr("Contacts", "contacts.discovery.menu", fallback: "More")
        /// Location: DiscoveryView.swift - Purpose: Swipe action to remove discovered node
        public static let remove = L10n.tr("Contacts", "contacts.discovery.remove", fallback: "Remove")
        /// Location: DiscoveryView.swift - Purpose: VoiceOver announcement when searching
        public static let searchingAllTypes = L10n.tr("Contacts", "contacts.discovery.searchingAllTypes", fallback: "Searching all types")
        /// Location: DiscoveryView.swift - Purpose: Search prompt
        public static let searchPrompt = L10n.tr("Contacts", "contacts.discovery.searchPrompt", fallback: "Search discovered")
        /// Location: DiscoveryView.swift - Purpose: Sort menu accessibility label
        public static let sortMenu = L10n.tr("Contacts", "contacts.discovery.sortMenu", fallback: "Sort options")
        /// Location: DiscoveryView.swift - Purpose: Sort menu accessibility hint
        public static let sortMenuHint = L10n.tr("Contacts", "contacts.discovery.sortMenuHint", fallback: "Choose how to sort discovered nodes")
        /// Location: DiscoveryView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.discovery.title", fallback: "Discover")
        public enum Clear {
          /// Location: DiscoveryView.swift - Purpose: Clear confirmation button
          public static let confirm = L10n.tr("Contacts", "contacts.discovery.clear.confirm", fallback: "Clear")
          /// Location: DiscoveryView.swift - Purpose: Clear confirmation message
          public static let message = L10n.tr("Contacts", "contacts.discovery.clear.message", fallback: "Discovered nodes will be removed from this list but can be rediscovered on the mesh network.")
          /// Location: DiscoveryView.swift - Purpose: Clear confirmation title
          public static let title = L10n.tr("Contacts", "contacts.discovery.clear.title", fallback: "Clear all discovered nodes?")
        }
        public enum Empty {
          /// Location: DiscoveryView.swift - Purpose: Empty state description
          public static let description = L10n.tr("Contacts", "contacts.discovery.empty.description", fallback: "Nodes will appear here as their advertisements are discovered.")
          /// Location: DiscoveryView.swift - Purpose: Empty state title
          public static let title = L10n.tr("Contacts", "contacts.discovery.empty.title", fallback: "No Discovered Nodes")
          public enum Search {
            /// Location: DiscoveryView.swift - Purpose: Search empty state description
            public static func description(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.discovery.empty.search.description", String(describing: p1), fallback: "No discovered nodes match '%@'")
            }
            /// Location: DiscoveryView.swift - Purpose: Search empty state title
            public static let title = L10n.tr("Contacts", "contacts.discovery.empty.search.title", fallback: "No Results")
          }
        }
        public enum Segment {
          /// Location: DiscoveryView.swift - Purpose: Segment filter: All
          public static let all = L10n.tr("Contacts", "contacts.discovery.segment.all", fallback: "All")
          /// Location: DiscoveryView.swift - Purpose: Segment filter: Contacts
          public static let contacts = L10n.tr("Contacts", "contacts.discovery.segment.contacts", fallback: "Contacts")
          /// Location: DiscoverSegmentPicker.swift - Purpose: VoiceOver label for the Discovery segment filter picker (iOS 18 fallback)
          public static let pickerLabel = L10n.tr("Contacts", "contacts.discovery.segment.pickerLabel", fallback: "Filter discovered nodes")
          /// Location: DiscoveryView.swift - Purpose: Segment filter: Repeaters
          public static let repeaters = L10n.tr("Contacts", "contacts.discovery.segment.repeaters", fallback: "Repeaters")
          /// Location: DiscoveryView.swift - Purpose: Segment filter: Rooms
          public static let rooms = L10n.tr("Contacts", "contacts.discovery.segment.rooms", fallback: "Rooms")
          /// Sensors
          public static let sensors = L10n.tr("Contacts", "contacts.discovery.segment.sensors", fallback: "Sensors")
        }
      }
      public enum List {
        /// Location: ContactsListView.swift - Purpose: Menu item to add contact
        public static let addContact = L10n.tr("Contacts", "contacts.list.addContact", fallback: "Add Contact")
        /// Location: ContactsListView.swift - Purpose: Menu item for blocked contacts
        public static let blockedContacts = L10n.tr("Contacts", "contacts.list.blockedContacts", fallback: "Blocked Contacts")
        /// Location: ContactsListView.swift - Purpose: Refresh alert title
        public static let cannotRefresh = L10n.tr("Contacts", "contacts.list.cannotRefresh", fallback: "Cannot Refresh")
        /// Location: ContactsListView.swift - Purpose: Refresh alert message
        public static let connectToSync = L10n.tr("Contacts", "contacts.list.connectToSync", fallback: "Connect to your device to sync contacts.")
        /// Location: ContactsListView.swift - Purpose: Menu item for discovery
        public static let discover = L10n.tr("Contacts", "contacts.list.discover", fallback: "Discover")
        /// Location: ContactsListView.swift - Purpose: Location alert message
        public static let distanceRequiresLocation = L10n.tr("Contacts", "contacts.list.distanceRequiresLocation", fallback: "Distance sorting requires location access.")
        /// Location: ContactsListView.swift - Purpose: Location alert title
        public static let locationUnavailable = L10n.tr("Contacts", "contacts.list.locationUnavailable", fallback: "Location Unavailable")
        /// Location: ContactsListView.swift - Purpose: VoiceOver offline announcement
        public static let offlineAnnouncement = L10n.tr("Contacts", "contacts.list.offlineAnnouncement", fallback: "Viewing cached contacts. Connect to device for updates.")
        /// Location: ContactsListView.swift - Purpose: Location settings button
        public static let openSettings = L10n.tr("Contacts", "contacts.list.openSettings", fallback: "Open Settings")
        /// Location: ContactsListView.swift - Purpose: Options menu label
        public static let options = L10n.tr("Contacts", "contacts.list.options", fallback: "Options")
        /// Location: ContactsListView.swift - Purpose: Search prompt
        public static let searchPrompt = L10n.tr("Contacts", "contacts.list.searchPrompt", fallback: "Search nodes")
        /// Location: ContactsListView.swift - Purpose: Search prompt with count
        public static func searchPromptWithCount(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.list.searchPromptWithCount", p1, fallback: "Search nodes (%d)")
        }
        /// Location: ContactsListView.swift - Purpose: Empty state for split view
        public static let selectNode = L10n.tr("Contacts", "contacts.list.selectNode", fallback: "Select a node")
        /// Location: ContactsListView.swift - Purpose: Menu item to share own contact
        public static let shareMyContact = L10n.tr("Contacts", "contacts.list.shareMyContact", fallback: "Share My Contact")
        /// Location: ContactsListView.swift - Purpose: Sort menu label
        public static let sort = L10n.tr("Contacts", "contacts.list.sort", fallback: "Sort")
        /// Location: ContactsListView.swift - Purpose: Menu item to sync nodes
        public static let syncNodes = L10n.tr("Contacts", "contacts.list.syncNodes", fallback: "Sync Nodes")
        /// Location: ContactsListView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.list.title", fallback: "Nodes")
        /// Directory button title
        public static let watchlist = L10n.tr("Contacts", "contacts.list.watchlist", fallback: "Watchlist")
        public enum Empty {
          public enum Contacts {
            /// Location: ContactsListView.swift - Purpose: No contacts empty description
            public static let description = L10n.tr("Contacts", "contacts.list.empty.contacts.description", fallback: "Contacts appear when discovered on the mesh network. If auto-add contacts is off, check Discovery in the top right menu.")
            /// Location: ContactsListView.swift - Purpose: No contacts empty title
            public static let title = L10n.tr("Contacts", "contacts.list.empty.contacts.title", fallback: "No Contacts")
          }
          public enum Favorites {
            /// Location: ContactsListView.swift - Purpose: No favorites empty description
            public static let description = L10n.tr("Contacts", "contacts.list.empty.favorites.description", fallback: "Touch and hold any node to add it to your favorites.")
            /// Location: ContactsListView.swift - Purpose: No favorites empty title
            public static let title = L10n.tr("Contacts", "contacts.list.empty.favorites.title", fallback: "No Favorites Yet")
          }
          public enum Repeaters {
            /// Location: ContactsListView.swift - Purpose: No repeaters empty description
            public static let description = L10n.tr("Contacts", "contacts.list.empty.repeaters.description", fallback: "Repeaters extend your mesh range. They'll appear here when discovered.")
            /// Location: ContactsListView.swift - Purpose: No repeaters empty title
            public static let title = L10n.tr("Contacts", "contacts.list.empty.repeaters.title", fallback: "No Repeaters")
          }
          public enum Rooms {
            /// Location: ContactsListView.swift - Purpose: No rooms empty description
            public static let description = L10n.tr("Contacts", "contacts.list.empty.rooms.description", fallback: "Rooms are public chat servers on the mesh. They'll appear here when discovered.")
            /// Location: ContactsListView.swift - Purpose: No rooms empty title
            public static let title = L10n.tr("Contacts", "contacts.list.empty.rooms.title", fallback: "No Rooms")
          }
          public enum Search {
            /// Location: ContactsListView.swift - Purpose: No search results description
            public static func description(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.list.empty.search.description", String(describing: p1), fallback: "No nodes match '%@'")
            }
            /// Location: ContactsListView.swift - Purpose: No search results title
            public static let title = L10n.tr("Contacts", "contacts.list.empty.search.title", fallback: "No Results")
          }
          public enum Sensors {
            /// Sensors appear here when discovered on the mesh.
            public static let description = L10n.tr("Contacts", "contacts.list.empty.sensors.description", fallback: "Sensors appear here when discovered on the mesh.")
            /// No Sensors
            public static let title = L10n.tr("Contacts", "contacts.list.empty.sensors.title", fallback: "No Sensors")
          }
        }
      }
      public enum NodeKind {
        /// Location: Multiple files - Purpose: Chat contact type label
        public static let chat = L10n.tr("Contacts", "contacts.nodeKind.chat", fallback: "Chat")
        /// Location: ContactsListView.swift - Purpose: Contact label in search results
        public static let contact = L10n.tr("Contacts", "contacts.nodeKind.contact", fallback: "Contact")
        /// Location: TracePathListView.swift, PathEditingSheet.swift - Purpose: Badge label for discovered nodes
        public static let discovered = L10n.tr("Contacts", "contacts.nodeKind.discovered", fallback: "Discovered")
        /// Location: Multiple files - Purpose: Repeater contact type label
        public static let repeater = L10n.tr("Contacts", "contacts.nodeKind.repeater", fallback: "Repeater")
        /// Location: Multiple files - Purpose: Room contact type label
        public static let room = L10n.tr("Contacts", "contacts.nodeKind.room", fallback: "Room")
        /// Sensor
        public static let sensor = L10n.tr("Contacts", "contacts.nodeKind.sensor", fallback: "Sensor")
      }
      public enum PathDetail {
        /// Location: SavedPathDetailView.swift - Purpose: Average stat label
        public static let avg = L10n.tr("Contacts", "contacts.pathDetail.avg", fallback: "Avg")
        /// Location: SavedPathDetailView.swift - Purpose: Best stat label
        public static let best = L10n.tr("Contacts", "contacts.pathDetail.best", fallback: "Best")
        /// Location: SavedPathDetailView.swift - Purpose: Date label
        public static let date = L10n.tr("Contacts", "contacts.pathDetail.date", fallback: "Date")
        /// Location: SavedPathDetailView.swift - Purpose: Failed status
        public static let failed = L10n.tr("Contacts", "contacts.pathDetail.failed", fallback: "Failed")
        /// Location: SavedPathDetailView.swift - Purpose: History section header
        public static let history = L10n.tr("Contacts", "contacts.pathDetail.history", fallback: "History")
        /// Location: SavedPathDetailView.swift - Purpose: Hop label
        public static func hop(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.pathDetail.hop", p1, fallback: "Hop %d")
        }
        /// Location: SavedPathDetailView.swift - Purpose: Overview section header
        public static let overview = L10n.tr("Contacts", "contacts.pathDetail.overview", fallback: "Overview")
        /// Location: SavedPathDetailView.swift - Purpose: Path section header
        public static let path = L10n.tr("Contacts", "contacts.pathDetail.path", fallback: "Path")
        /// Location: SavedPathDetailView.swift - Purpose: Performance section header
        public static let performance = L10n.tr("Contacts", "contacts.pathDetail.performance", fallback: "Performance")
        /// Location: SavedPathDetailView.swift - Purpose: Per-hop SNR section header
        public static let perHopSNR = L10n.tr("Contacts", "contacts.pathDetail.perHopSNR", fallback: "Per-Hop SNR")
        /// Location: SavedPathDetailView.swift - Purpose: Round trip label
        public static let roundTrip = L10n.tr("Contacts", "contacts.pathDetail.roundTrip", fallback: "Round Trip")
        /// Location: SavedPathDetailView.swift - Purpose: Chart Y axis label
        public static let roundTripMs = L10n.tr("Contacts", "contacts.pathDetail.roundTripMs", fallback: "Round Trip (ms)")
        /// Location: SavedPathDetailView.swift - Purpose: Run details navigation title
        public static let runDetails = L10n.tr("Contacts", "contacts.pathDetail.runDetails", fallback: "Run Details")
        /// Location: SavedPathDetailView.swift - Purpose: Status label
        public static let status = L10n.tr("Contacts", "contacts.pathDetail.status", fallback: "Status")
        /// Location: SavedPathDetailView.swift - Purpose: Success stat label
        public static let success = L10n.tr("Contacts", "contacts.pathDetail.success", fallback: "Success")
      }
      public enum PathDiscovery {
        /// Location: PathManagementViewModel.swift - Purpose: Direct path result
        public static let direct = L10n.tr("Contacts", "contacts.pathDiscovery.direct", fallback: "Direct")
        /// Location: PathManagementViewModel.swift - Purpose: Failed prefix
        public static func failed(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathDiscovery.failed", String(describing: p1), fallback: "Failed: %@")
        }
        /// Location: PathManagementViewModel.swift - Purpose: No response message
        public static let noResponse = L10n.tr("Contacts", "contacts.pathDiscovery.noResponse", fallback: "Remote node did not respond. Nodes must have telemetry requests enabled to respond to path discovery.")
        public enum Hops {
          /// Location: PathManagementViewModel.swift - Purpose: Hop count result plural
          public static func plural(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.pathDiscovery.hops.plural", p1, fallback: "%d hops")
          }
          /// Location: PathManagementViewModel.swift - Purpose: Hop count result singular
          public static let singular = L10n.tr("Contacts", "contacts.pathDiscovery.hops.singular", fallback: "1 hop")
        }
      }
      public enum PathEdit {
        /// Location: PathEditingSheet.swift - Purpose: Add Hop CTA (primary button when path has >=1 hop)
        public static let addHop = L10n.tr("Contacts", "contacts.pathEdit.addHop", fallback: "Add Hop")
        /// Location: AddHopPickerView.swift - Purpose: Picker row accessibility label, %1$@ is name, %2$d is target hop number
        public static func addToPathAsHop(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.pathEdit.addToPathAsHop", String(describing: p1), p2, fallback: "Add %1$@ to path as hop %2$d")
        }
        /// Location: PathEditingSheet.swift - Purpose: Current path section header
        public static let currentPath = L10n.tr("Contacts", "contacts.pathEdit.currentPath", fallback: "Current Path")
        /// Location: PathEditingSheet.swift - Purpose: Description with contact name
        public static func description(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathEdit.description", String(describing: p1), fallback: "Customize the route messages take to reach %@.")
        }
        /// Location: AddHopSegmentPicker.swift - Purpose: VoiceOver label for the section filter picker
        public static let filterPickerLabel = L10n.tr("Contacts", "contacts.pathEdit.filterPickerLabel", fallback: "Filter hops")
        /// Location: PathEditingSheet.swift - Purpose: VoiceOver hint for a hop row describing swipe + drag actions
        public static let hopHint = L10n.tr("Contacts", "contacts.pathEdit.hopHint", fallback: "Swipe to delete. Drag to reorder.")
        /// Location: PathEditingSheet.swift - Purpose: Hop accessibility with hex
        public static func hopWithHex(_ p1: Int, _ p2: Int, _ p3: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathEdit.hopWithHex", p1, p2, String(describing: p3), fallback: "Hop %d of %d: repeater %@")
        }
        /// Location: PathEditingSheet.swift - Purpose: Hop accessibility with name
        public static func hopWithName(_ p1: Int, _ p2: Int, _ p3: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathEdit.hopWithName", p1, p2, String(describing: p3), fallback: "Hop %d of %d: %@")
        }
        /// Location: AddHopPickerView.swift - Purpose: Paste clipboard text into the hop search field
        public static let paste = L10n.tr("Contacts", "contacts.pathEdit.paste", fallback: "Paste from clipboard")
        /// Location: AddHopPickerView.swift - Purpose: Position banner when appending, %d is target hop number
        public static func positionAppend(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.pathEdit.positionAppend", p1, fallback: "Adding as hop %d")
        }
        /// Location: PathEditingSheet.swift - Purpose: Section footer hint
        public static let reorderHint = L10n.tr("Contacts", "contacts.pathEdit.reorderHint", fallback: "Drag to reorder · Swipe left to remove")
        /// Location: AddHopPickerView.swift - Purpose: Search field placeholder
        public static let searchPrompt = L10n.tr("Contacts", "contacts.pathEdit.searchPrompt", fallback: "A1,2B or name/ID")
        /// Location: PathEditingSheet.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.pathEdit.title", fallback: "Edit Path")
        /// Location: PathEditingSheet.swift - Purpose: Use-direct-routing empty-state button
        public static let useDirectRouting = L10n.tr("Contacts", "contacts.pathEdit.useDirectRouting", fallback: "Use Direct Routing")
        /// Location: PathEditingSheet.swift - Purpose: Use-flood-routing empty-state button
        public static let useFloodRouting = L10n.tr("Contacts", "contacts.pathEdit.useFloodRouting", fallback: "Use Flood Routing")
        public enum BulkAdd {
          /// Location: AddHopPickerView.swift - Purpose: Bulk-add action button, %@ is the comma-joined codes
          public static func action(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.bulkAdd.action", String(describing: p1), fallback: "Add nodes: %@")
          }
          /// Location: AddHopPickerView.swift - Purpose: Bulk-add action button when nothing is addable
          public static let empty = L10n.tr("Contacts", "contacts.pathEdit.bulkAdd.empty", fallback: "No new nodes to add")
          /// Location: AddHopPickerView.swift - Purpose: Bulk-add row, code skipped past the hop cap, %@ is the code
          public static func pathFull(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.bulkAdd.pathFull", String(describing: p1), fallback: "%@ exceeds the hop limit")
          }
          /// Location: AddHopPickerView.swift - Purpose: Bulk-add row, code will be added, %@ is the code
          public static func willAdd(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.bulkAdd.willAdd", String(describing: p1), fallback: "%@ will be added")
          }
        }
        public enum DirectRouting {
          public enum Confirm {
            /// Location: PathEditingSheet.swift - Purpose: Direct-routing confirmation confirm label
            public static let confirm = L10n.tr("Contacts", "contacts.pathEdit.directRouting.confirm.confirm", fallback: "Save as Direct")
            /// Location: PathEditingSheet.swift - Purpose: Direct-routing confirmation alert message, %@ is contact name
            public static func message(_ p1: Any, _ p2: Any) -> String {
              return L10n.tr("Contacts", "contacts.pathEdit.directRouting.confirm.message", String(describing: p1), String(describing: p2), fallback: "Messages to %@ will be sent directly without relaying through any repeater. Use this only if %@ is a direct (0-hop) neighbor.")
            }
            /// Location: PathEditingSheet.swift - Purpose: Direct-routing confirmation alert title
            public static let title = L10n.tr("Contacts", "contacts.pathEdit.directRouting.confirm.title", fallback: "Save as direct routing?")
          }
        }
        public enum Empty {
          /// Location: PathEditingSheet.swift - Purpose: Empty-state description, %@ is contact name
          public static func description(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.empty.description", String(describing: p1), fallback: "Add repeaters to control how messages reach %@, or use flood routing if no path is known.")
          }
          /// Location: PathEditingSheet.swift - Purpose: Empty-state title
          public static let title = L10n.tr("Contacts", "contacts.pathEdit.empty.title", fallback: "No hops yet")
        }
        public enum Filter {
          /// Location: AddHopSegmentPicker.swift - Purpose: All filter
          public static let all = L10n.tr("Contacts", "contacts.pathEdit.filter.all", fallback: "All")
          /// Location: AddHopSegmentPicker.swift - Purpose: Discovered filter
          public static let discovered = L10n.tr("Contacts", "contacts.pathEdit.filter.discovered", fallback: "Discovered")
          /// Location: AddHopSegmentPicker.swift - Purpose: Favorites filter
          public static let favorites = L10n.tr("Contacts", "contacts.pathEdit.filter.favorites", fallback: "Favorites")
          /// Location: AddHopSegmentPicker.swift - Purpose: Recent filter
          public static let recent = L10n.tr("Contacts", "contacts.pathEdit.filter.recent", fallback: "Recent")
        }
        public enum FloodRouting {
          public enum Confirm {
            /// Location: PathEditingSheet.swift - Purpose: Flood-routing confirmation confirm label
            public static let confirm = L10n.tr("Contacts", "contacts.pathEdit.floodRouting.confirm.confirm", fallback: "Use Flood Routing")
            /// Location: PathEditingSheet.swift - Purpose: Flood-routing confirmation alert message, %@ is contact name
            public static func message(_ p1: Any) -> String {
              return L10n.tr("Contacts", "contacts.pathEdit.floodRouting.confirm.message", String(describing: p1), fallback: "Messages to %@ will be sent to every nearby node until a path is found. Use this when no repeater route is known.")
            }
            /// Location: PathEditingSheet.swift - Purpose: Flood-routing confirmation alert title
            public static let title = L10n.tr("Contacts", "contacts.pathEdit.floodRouting.confirm.title", fallback: "Use flood routing?")
          }
        }
        public enum MaxHops {
          /// Location: AddHopPickerView.swift - Purpose: Max-hops reached description, %d is the cap
          public static func description(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.maxHops.description", p1, fallback: "This path has reached the maximum of %d hops for the current hash mode. Remove a hop to add another.")
          }
          /// Location: PathEditingSheet.swift - Purpose: Add Hop CTA footer explaining the hop cap, %d is the cap
          public static func footer(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.pathEdit.maxHops.footer", p1, fallback: "Maximum %d hops reached. Remove a hop to add another.")
          }
          /// Location: PathEditingSheet.swift + AddHopPickerView.swift - Purpose: Max-hops reached title
          public static let reached = L10n.tr("Contacts", "contacts.pathEdit.maxHops.reached", fallback: "Max hops reached")
        }
        public enum NoFavorites {
          /// Location: AddHopPickerView.swift - Purpose: No favorite repeaters empty description
          public static let description = L10n.tr("Contacts", "contacts.pathEdit.noFavorites.description", fallback: "Repeaters you mark as favorites appear here.")
          /// Location: AddHopPickerView.swift - Purpose: No favorite repeaters empty title
          public static let title = L10n.tr("Contacts", "contacts.pathEdit.noFavorites.title", fallback: "No Favorite Repeaters")
        }
        public enum NoRecent {
          /// Location: AddHopPickerView.swift - Purpose: No recent repeaters empty description
          public static let description = L10n.tr("Contacts", "contacts.pathEdit.noRecent.description", fallback: "Repeaters you add to a path appear here.")
          /// Location: AddHopPickerView.swift - Purpose: No recent repeaters empty title
          public static let title = L10n.tr("Contacts", "contacts.pathEdit.noRecent.title", fallback: "No Recent Repeaters")
        }
        public enum NoRepeaters {
          /// Location: AddHopPickerView.swift - Purpose: No repeaters empty description
          public static let description = L10n.tr("Contacts", "contacts.pathEdit.noRepeaters.description", fallback: "Repeaters appear here once they're discovered in your mesh network.")
          /// Location: AddHopPickerView.swift - Purpose: No repeaters empty title
          public static let title = L10n.tr("Contacts", "contacts.pathEdit.noRepeaters.title", fallback: "No Repeaters Available")
        }
        public enum Search {
          public enum NoMatches {
            /// Location: AddHopPickerView.swift - Purpose: No-match search description
            public static let description = L10n.tr("Contacts", "contacts.pathEdit.search.noMatches.description", fallback: "Try a name or hex prefix like 'a3'.")
            /// Location: AddHopPickerView.swift - Purpose: No-match description when a filter other than All is selected and a matching room exists
            public static let descriptionWithRoomsHint = L10n.tr("Contacts", "contacts.pathEdit.search.noMatches.descriptionWithRoomsHint", fallback: "Try a name or hex prefix like 'a3'. Rooms only appear under the All filter.")
          }
        }
        public enum Sections {
          /// Location: AddHopPickerView.swift - Purpose: Contacts section header
          public static let contacts = L10n.tr("Contacts", "contacts.pathEdit.sections.contacts", fallback: "Contacts")
          /// Location: AddHopPickerView.swift - Purpose: Discovered section header
          public static let discovered = L10n.tr("Contacts", "contacts.pathEdit.sections.discovered", fallback: "Discovered")
          /// Location: AddHopPickerView.swift - Purpose: Favorites section header
          public static let favorites = L10n.tr("Contacts", "contacts.pathEdit.sections.favorites", fallback: "Favorites")
          /// Location: AddHopPickerView.swift - Purpose: Recent section header
          public static let recent = L10n.tr("Contacts", "contacts.pathEdit.sections.recent", fallback: "Recent")
          /// Location: AddHopPickerView.swift - Purpose: Rooms section header
          public static let rooms = L10n.tr("Contacts", "contacts.pathEdit.sections.rooms", fallback: "Rooms")
        }
      }
      public enum PathManagement {
        public enum Error {
          /// Location: PathManagementViewModel.swift - Purpose: Shown when a stored path's hop can't be resized to the device's current hash size
          public static let hopResizeRequired = L10n.tr("Contacts", "contacts.pathManagement.error.hopResizeRequired", fallback: "Path Hash Size changed — remove and re-add hops to save.")
          /// Location: PathManagementViewModel.swift - Purpose: Reset path error prefix
          public static func resetFailed(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathManagement.error.resetFailed", String(describing: p1), fallback: "Reset path failed: %@")
          }
          /// Location: PathManagementViewModel.swift - Purpose: Save path error prefix
          public static func saveFailed(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathManagement.error.saveFailed", String(describing: p1), fallback: "Save path failed: %@")
          }
          /// Location: PathManagementViewModel.swift - Purpose: Set path error prefix
          public static func setFailed(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.pathManagement.error.setFailed", String(describing: p1), fallback: "Set path failed: %@")
          }
          /// Location: PathManagementViewModel.swift - Purpose: Shown when the existing path has more hops than the current hash mode supports
          public static func tooManyHops(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.pathManagement.error.tooManyHops", p1, fallback: "Too many hops. Current hash mode supports at most %d.")
          }
        }
      }
      public enum PathName {
        /// Location: TracePathViewModel.swift - Purpose: Path name with multiple endpoints (abbreviated)
        public static func multipleEndpoints(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathName.multipleEndpoints", String(describing: p1), String(describing: p2), fallback: "%@ → ... → %@")
        }
        /// Location: TracePathViewModel.swift - Purpose: Default path name prefix for hash-only paths
        public static func `prefix`(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathName.prefix", String(describing: p1), fallback: "Path %@")
        }
        /// Location: TracePathViewModel.swift - Purpose: Path name with two endpoints
        public static func twoEndpoints(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Contacts", "contacts.pathName.twoEndpoints", String(describing: p1), String(describing: p2), fallback: "%@ → %@")
        }
      }
      public enum Qr {
        /// Location: ContactQRShareSheet.swift - Purpose: Copy button when copied
        public static let copied = L10n.tr("Contacts", "contacts.qr.copied", fallback: "Copied!")
        /// Location: ContactQRShareSheet.swift - Purpose: Copy button when not copied
        public static let copy = L10n.tr("Contacts", "contacts.qr.copy", fallback: "Copy")
        /// Location: ContactQRShareSheet.swift - Purpose: Share button
        public static let share = L10n.tr("Contacts", "contacts.qr.share", fallback: "Share")
        /// Location: ContactQRShareSheet.swift - Purpose: Share subject
        public static let shareSubject = L10n.tr("Contacts", "contacts.qr.shareSubject", fallback: "DigitainoMesh Contact")
        /// Location: ContactQRShareSheet.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.qr.title", fallback: "Share Contact")
      }
      public enum Results {
        /// Location: TraceResultsSheet.swift - Purpose: Average round trip label
        public static let avgRoundTrip = L10n.tr("Contacts", "contacts.results.avgRoundTrip", fallback: "Avg Round Trip")
        /// Location: TraceResultsSheet.swift - Purpose: Average RTT accessibility
        public static func avgRTTLabel(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.avgRTTLabel", p1, p2, p3, fallback: "Average round trip: %d milliseconds, range %d to %d")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Batch complete accessibility
        public static func batchCompleteLabel(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.batchCompleteLabel", p1, p2, p3, fallback: "Batch complete: %d of %d traces successful (%d%%)")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Batch progress
        public static func batchProgress(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.batchProgress", p1, p2, fallback: "Running Trace %d of %d...")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Batch progress accessibility
        public static func batchProgressLabel(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.batchProgressLabel", p1, p2, fallback: "Batch progress: trace %d of %d")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Batch success count
        public static func batchSuccess(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.batchSuccess", p1, p2, p3, fallback: "%d of %d successful (%d%%)")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Comparison text
        public static func comparison(_ p1: Int, _ p2: Any) -> String {
          return L10n.tr("Contacts", "contacts.results.comparison", p1, String(describing: p2), fallback: "vs. %d ms on %@")
        }
        /// Location: TraceResultsSheet.swift - Purpose: Dismiss button
        public static let dismiss = L10n.tr("Contacts", "contacts.results.dismiss", fallback: "Dismiss")
        /// Location: TraceResultsSheet.swift - Purpose: Distance error message
        public static let distanceError = L10n.tr("Contacts", "contacts.results.distanceError", fallback: "Distance cannot be calculated. All repeaters have coordinates but an error occurred.")
        /// Location: TraceResultsSheet.swift - Purpose: Distance info button accessibility
        public static let distanceInfo = L10n.tr("Contacts", "contacts.results.distanceInfo", fallback: "Distance info")
        /// Location: TraceResultsSheet.swift - Purpose: Distance info hint
        public static let distanceInfoHint = L10n.tr("Contacts", "contacts.results.distanceInfoHint", fallback: "Double tap for details about missing locations")
        /// Location: TraceResultsSheet.swift - Purpose: Distance info navigation title (unavailable)
        public static let distanceInfoTitle = L10n.tr("Contacts", "contacts.results.distanceInfoTitle", fallback: "Distance Unavailable")
        /// Location: TraceResultsSheet.swift - Purpose: Distance info navigation title (partial)
        public static let distanceInfoTitlePartial = L10n.tr("Contacts", "contacts.results.distanceInfoTitlePartial", fallback: "Distance Info")
        /// Location: TraceResultsSheet.swift - Purpose: Distance unavailable accessibility
        public static let distanceUnavailableLabel = L10n.tr("Contacts", "contacts.results.distanceUnavailableLabel", fallback: "Distance unavailable")
        /// Location: TraceResultsSheet.swift - Purpose: Full path section header
        public static let fullPathHeader = L10n.tr("Contacts", "contacts.results.fullPathHeader", fallback: "To Include Full Path")
        /// Location: TraceResultsSheet.swift - Purpose: Full path tip
        public static let fullPathTip = L10n.tr("Contacts", "contacts.results.fullPathTip", fallback: "Enable location services or set a location for your device to see the full path distance.")
        /// Location: TraceResultsSheet.swift - Purpose: Distance missing locations message
        public static let missingLocations = L10n.tr("Contacts", "contacts.results.missingLocations", fallback: "Distance cannot be calculated because the following repeaters don't have location coordinates set.")
        /// Location: TraceResultsSheet.swift - Purpose: Distance needs repeaters message
        public static let needsRepeaters = L10n.tr("Contacts", "contacts.results.needsRepeaters", fallback: "Distance calculation requires at least 2 repeaters in the path.")
        /// Location: TraceResultsSheet.swift - Purpose: Partial distance explanation
        public static let partialDistanceExplanation = L10n.tr("Contacts", "contacts.results.partialDistanceExplanation", fallback: "Distance shown is between repeaters only. Your device's distance to the first repeater is not included because device location is unavailable.")
        /// Location: TraceResultsSheet.swift - Purpose: Partial distance section header
        public static let partialDistanceHeader = L10n.tr("Contacts", "contacts.results.partialDistanceHeader", fallback: "Partial Distance")
        /// Location: TraceResultsSheet.swift - Purpose: Partial distance accessibility hint
        public static let partialDistanceHint = L10n.tr("Contacts", "contacts.results.partialDistanceHint", fallback: "Double tap to learn why device location is excluded")
        /// Location: TraceResultsSheet.swift - Purpose: Partial distance accessibility label
        public static let partialDistanceLabel = L10n.tr("Contacts", "contacts.results.partialDistanceLabel", fallback: "Partial distance")
        /// Location: TraceResultsSheet.swift - Purpose: Repeaters without locations section
        public static let repeatersWithoutLocations = L10n.tr("Contacts", "contacts.results.repeatersWithoutLocations", fallback: "Repeaters Without Locations")
        /// Location: TraceResultsSheet.swift - Purpose: Save path button
        public static let savePath = L10n.tr("Contacts", "contacts.results.savePath", fallback: "Save Path")
        /// Location: TraceResultsSheet.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.results.title", fallback: "Trace Results")
        /// Location: TraceResultsSheet.swift - Purpose: Total distance label
        public static let totalDistance = L10n.tr("Contacts", "contacts.results.totalDistance", fallback: "Total Distance")
        /// Location: TraceResultsSheet.swift - Purpose: Distance unavailable
        public static let unavailable = L10n.tr("Contacts", "contacts.results.unavailable", fallback: "Unavailable")
        /// Location: TraceResultsSheet.swift - Purpose: View runs link
        public static func viewRuns(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.results.viewRuns", p1, fallback: "View %d runs")
        }
        public enum Comparison {
          /// Decreased
          public static let decreased = L10n.tr("Contacts", "contacts.results.comparison.decreased", fallback: "Decreased")
          /// Location: ComparisonRowView.swift - Purpose: Accessibility labels for change direction
          public static let increased = L10n.tr("Contacts", "contacts.results.comparison.increased", fallback: "Increased")
        }
        public enum Hop {
          /// Location: TraceResultsSheet.swift - Purpose: Average SNR display
          public static func avgSNR(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Contacts", "contacts.results.hop.avgSNR", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "Avg SNR: %@ dB (%@ – %@)")
          }
          /// Location: TraceResultsSheet.swift - Purpose: Average SNR accessibility
          public static func avgSNRLabel(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Contacts", "contacts.results.hop.avgSNRLabel", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "Average signal to noise ratio: %@ decibels, range %@ to %@")
          }
          /// Location: TraceResultsSheet.swift - Purpose: My Device placeholder
          public static let myDevice = L10n.tr("Contacts", "contacts.results.hop.myDevice", fallback: "My Device")
          /// Location: TraceResultsSheet.swift - Purpose: Received response label
          public static let received = L10n.tr("Contacts", "contacts.results.hop.received", fallback: "Received response")
          /// Location: TraceResultsSheet.swift - Purpose: Repeated label
          public static let repeated = L10n.tr("Contacts", "contacts.results.hop.repeated", fallback: "Repeated")
          /// Location: TraceResultsSheet.swift - Purpose: SNR display
          public static func snr(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.results.hop.snr", String(describing: p1), fallback: "SNR: %@ dB")
          }
          /// Location: TraceResultsSheet.swift - Purpose: Started trace label
          public static let started = L10n.tr("Contacts", "contacts.results.hop.started", fallback: "Started trace")
        }
      }
      public enum Route {
        /// Location: ContactDetailView.swift, ContactRowView.swift - Purpose: Direct routing label
        public static let direct = L10n.tr("Contacts", "contacts.route.direct", fallback: "Direct")
        /// Location: ContactDetailView.swift, ContactRowView.swift - Purpose: Flood routing label
        public static let flood = L10n.tr("Contacts", "contacts.route.flood", fallback: "Flood")
        /// Location: ContactRowView.swift - Purpose: Hops count display
        public static func hops(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.route.hops", p1, fallback: "%d hops")
        }
      }
      public enum Row {
        /// Location: ContactRowView.swift - Purpose: Distance suffix
        public static func away(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.row.away", String(describing: p1), fallback: "%@ away")
        }
        /// Location: ContactRowView.swift - Purpose: Blocked status accessibility label
        public static let blocked = L10n.tr("Contacts", "contacts.row.blocked", fallback: "Blocked")
        /// Location: ContactRowView.swift - Purpose: Favorite status accessibility label
        public static let favorite = L10n.tr("Contacts", "contacts.row.favorite", fallback: "Favorite")
        /// Location: ContactRowView.swift - Purpose: Location indicator accessibility label
        public static let location = L10n.tr("Contacts", "contacts.row.location", fallback: "Location")
      }
      public enum SavedPaths {
        /// Location: SavedPathsSheet.swift - Purpose: Delete dialog message
        public static func deleteMessage(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.savedPaths.deleteMessage", String(describing: p1), fallback: "Delete \"%@\"? This will remove the path and all run history.")
        }
        /// Location: SavedPathsSheet.swift - Purpose: Delete dialog title
        public static let deleteTitle = L10n.tr("Contacts", "contacts.savedPaths.deleteTitle", fallback: "Delete Path")
        /// Location: SavedPathsSheet.swift - Purpose: Health accessibility label
        public static func healthLabel(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.savedPaths.healthLabel", String(describing: p1), p2, fallback: "Path health: %@, %d%% success rate")
        }
        /// Location: SavedPathsSheet.swift - Purpose: Last run label
        public static func lastRun(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.savedPaths.lastRun", String(describing: p1), fallback: "Last: %@")
        }
        /// Location: SavedPathsSheet.swift - Purpose: No response data accessibility
        public static let noResponseData = L10n.tr("Contacts", "contacts.savedPaths.noResponseData", fallback: "No response time data")
        /// Location: SavedPathsSheet.swift - Purpose: Rename context menu
        public static let rename = L10n.tr("Contacts", "contacts.savedPaths.rename", fallback: "Rename")
        /// Location: SavedPathsSheet.swift - Purpose: Rename alert title
        public static let renameTitle = L10n.tr("Contacts", "contacts.savedPaths.renameTitle", fallback: "Rename Path")
        /// Location: SavedPathsSheet.swift - Purpose: Response times accessibility
        public static func responseTimes(_ p1: Int, _ p2: Any) -> String {
          return L10n.tr("Contacts", "contacts.savedPaths.responseTimes", p1, String(describing: p2), fallback: "Response times: average %dms, %@")
        }
        /// Location: SavedPathsSheet.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.savedPaths.title", fallback: "Saved Paths")
        public enum Empty {
          /// Location: SavedPathsSheet.swift - Purpose: Empty state description
          public static let description = L10n.tr("Contacts", "contacts.savedPaths.empty.description", fallback: "Save paths after running traces to quickly re-run them later.")
          /// Location: SavedPathsSheet.swift - Purpose: Empty state title
          public static let title = L10n.tr("Contacts", "contacts.savedPaths.empty.title", fallback: "No Saved Paths")
        }
        public enum Health {
          /// Location: SavedPathsSheet.swift - Purpose: Degraded status accessibility
          public static let degraded = L10n.tr("Contacts", "contacts.savedPaths.health.degraded", fallback: "degraded")
          /// Location: SavedPathsSheet.swift - Purpose: Healthy status accessibility
          public static let healthy = L10n.tr("Contacts", "contacts.savedPaths.health.healthy", fallback: "healthy")
          /// Location: SavedPathsSheet.swift - Purpose: Poor status accessibility
          public static let poor = L10n.tr("Contacts", "contacts.savedPaths.health.poor", fallback: "poor")
        }
        public enum Runs {
          /// Location: SavedPathsSheet.swift - Purpose: Run count plural
          public static func plural(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.savedPaths.runs.plural", p1, fallback: "%d runs")
          }
          /// Location: SavedPathsSheet.swift - Purpose: Run count singular
          public static let singular = L10n.tr("Contacts", "contacts.savedPaths.runs.singular", fallback: "1 run")
        }
        public enum Trend {
          /// Location: SavedPathsSheet.swift - Purpose: Trend decreasing
          public static let decreasing = L10n.tr("Contacts", "contacts.savedPaths.trend.decreasing", fallback: "decreasing")
          /// Location: SavedPathsSheet.swift - Purpose: Trend increasing
          public static let increasing = L10n.tr("Contacts", "contacts.savedPaths.trend.increasing", fallback: "increasing")
          /// Location: SavedPathsSheet.swift - Purpose: Trend stable
          public static let stable = L10n.tr("Contacts", "contacts.savedPaths.trend.stable", fallback: "stable")
        }
      }
      public enum Scan {
        /// Location: ScanContactQRView.swift - Purpose: Importing progress
        public static let importing = L10n.tr("Contacts", "contacts.scan.importing", fallback: "Importing contact...")
        /// Location: ScanContactQRView.swift - Purpose: Scan instruction
        public static let instruction = L10n.tr("Contacts", "contacts.scan.instruction", fallback: "Point your camera at a contact QR code")
        /// Location: ScanContactQRView.swift - Purpose: Scan a different QR code
        public static let scanAgain = L10n.tr("Contacts", "contacts.scan.scanAgain", fallback: "Scan Again")
        /// Location: ScanContactQRView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.scan.title", fallback: "Scan QR Code")
        public enum Accessibility {
          /// Location: ScanContactQRView.swift - Purpose: VoiceOver announcement after a node is added, %@ is the node name
          public static func added(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.scan.accessibility.added", String(describing: p1), fallback: "Added %@")
          }
        }
        public enum Error {
          /// Location: ScanContactQRView.swift - Purpose: Contact import failed, %@ is the error description
          public static func importFailed(_ p1: Any) -> String {
            return L10n.tr("Contacts", "contacts.scan.error.importFailed", String(describing: p1), fallback: "Failed to import contact: %@")
          }
          /// Location: ScanContactQRView.swift - Purpose: Invalid QR format error
          public static let invalidFormat = L10n.tr("Contacts", "contacts.scan.error.invalidFormat", fallback: "Invalid QR code format")
        }
        public enum Permission {
          /// Location: ScanContactQRView.swift - Purpose: Camera permission description
          public static let description = L10n.tr("Contacts", "contacts.scan.permission.description", fallback: "Please enable camera access in Settings to scan QR codes.")
          /// Location: ScanContactQRView.swift - Purpose: Camera permission title
          public static let title = L10n.tr("Contacts", "contacts.scan.permission.title", fallback: "Camera Access Required")
        }
        public enum Unavailable {
          /// Location: ScanContactQRView.swift - Purpose: Scanner not available description
          public static let description = L10n.tr("Contacts", "contacts.scan.unavailable.description", fallback: "QR scanning is not supported on this device")
          /// Location: ScanContactQRView.swift - Purpose: Scanner not available title
          public static let title = L10n.tr("Contacts", "contacts.scan.unavailable.title", fallback: "Scanner Not Available")
        }
      }
      public enum Segment {
        /// Location: ContactsViewModel.swift - Purpose: Contacts segment
        public static let contacts = L10n.tr("Contacts", "contacts.segment.contacts", fallback: "Contacts")
        /// Location: ContactsViewModel.swift - Purpose: Favorites segment
        public static let favorites = L10n.tr("Contacts", "contacts.segment.favorites", fallback: "Favorites")
        /// Location: NodeSegmentPicker.swift - Purpose: VoiceOver label for the Nodes tab segment filter picker (iOS 18 fallback)
        public static let pickerLabel = L10n.tr("Contacts", "contacts.segment.pickerLabel", fallback: "Filter nodes")
        /// Location: ContactsViewModel.swift - Purpose: Repeaters segment
        public static let repeaters = L10n.tr("Contacts", "contacts.segment.repeaters", fallback: "Repeaters")
        /// Location: ContactsViewModel.swift - Purpose: Rooms segment
        public static let rooms = L10n.tr("Contacts", "contacts.segment.rooms", fallback: "Rooms")
        /// Sensors
        public static let sensors = L10n.tr("Contacts", "contacts.segment.sensors", fallback: "Sensors")
      }
      public enum Share {
        /// Location: ContactQRShareSheet.swift - Purpose: Contact label in share text, %@ is contact name
        public static func contactLabel(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.share.contactLabel", String(describing: p1), fallback: "DigitainoMesh Contact: %@")
        }
        /// Location: ContactQRShareSheet.swift - Purpose: Key label in share text, %@ is hex public key
        public static func keyLabel(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.share.keyLabel", String(describing: p1), fallback: "Key: %@")
        }
      }
      public enum Sort {
        /// Location: ContactsViewModel.swift - Purpose: Distance sort option
        public static let distance = L10n.tr("Contacts", "contacts.sort.distance", fallback: "Distance")
        /// Location: ContactsViewModel.swift - Purpose: Hops sort option
        public static let hops = L10n.tr("Contacts", "contacts.sort.hops", fallback: "Hops")
        /// Location: ContactsViewModel.swift - Purpose: Last heard sort option
        public static let lastHeard = L10n.tr("Contacts", "contacts.sort.lastHeard", fallback: "Last Modified")
        /// Location: ContactsViewModel.swift - Purpose: Name sort option
        public static let name = L10n.tr("Contacts", "contacts.sort.name", fallback: "Name")
      }
      public enum Trace {
        /// Location: TracePathView.swift - Purpose: Clear path dialog title
        public static let clearPath = L10n.tr("Contacts", "contacts.trace.clearPath", fallback: "Clear Path")
        /// Location: TracePathView.swift - Purpose: Clear path dialog message
        public static let clearPathMessage = L10n.tr("Contacts", "contacts.trace.clearPathMessage", fallback: "Remove all repeaters from the path?")
        /// Location: TracePathView.swift - Purpose: Trace failed alert title
        public static let failed = L10n.tr("Contacts", "contacts.trace.failed", fallback: "Trace Failed")
        /// Location: TracePathView.swift - Purpose: Jump button accessibility hint
        public static let jumpHint = L10n.tr("Contacts", "contacts.trace.jumpHint", fallback: "Double tap to scroll to the bottom of the path")
        /// Location: TracePathView.swift - Purpose: Jump button accessibility label
        public static let jumpLabel = L10n.tr("Contacts", "contacts.trace.jumpLabel", fallback: "Jump to Run Trace button")
        /// Location: TracePathView.swift - Purpose: Jump button label
        public static let runBelow = L10n.tr("Contacts", "contacts.trace.runBelow", fallback: "Run Below")
        /// Location: TracePathView.swift - Purpose: Saved toolbar button
        public static let saved = L10n.tr("Contacts", "contacts.trace.saved", fallback: "Saved")
        /// Location: TracePathView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Contacts", "contacts.trace.title", fallback: "Trace Path")
        /// Location: TracePathView.swift - Purpose: View mode picker label
        public static let viewMode = L10n.tr("Contacts", "contacts.trace.viewMode", fallback: "View Mode")
        public enum Error {
          /// Location: TracePathViewModel.swift - Purpose: All traces failed error
          public static func allFailed(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.trace.error.allFailed", p1, fallback: "All %d traces failed")
          }
          /// Location: TracePathViewModel.swift - Purpose: No response error
          public static let noResponse = L10n.tr("Contacts", "contacts.trace.error.noResponse", fallback: "No response received")
          /// Location: TracePathViewModel.swift - Purpose: Send failed error
          public static let sendFailed = L10n.tr("Contacts", "contacts.trace.error.sendFailed", fallback: "Failed to send trace packet")
        }
        public enum List {
          /// Location: TracePathListView.swift - Purpose: Auto return toggle label
          public static let autoReturn = L10n.tr("Contacts", "contacts.trace.list.autoReturn", fallback: "Auto Return Path")
          /// Location: TracePathListView.swift - Purpose: Auto return toggle description
          public static let autoReturnDescription = L10n.tr("Contacts", "contacts.trace.list.autoReturnDescription", fallback: "Mirror outbound path for the return journey")
          /// Location: TracePathListView.swift - Purpose: Batch run accessibility hint
          public static func batchHint(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.trace.list.batchHint", p1, fallback: "Double tap to run %d traces")
          }
          /// Location: TracePathListView.swift - Purpose: Batch trace toggle label
          public static let batchTrace = L10n.tr("Contacts", "contacts.trace.list.batchTrace", fallback: "Batch Trace")
          /// Location: TracePathListView.swift - Purpose: Batch trace toggle description
          public static let batchTraceDescription = L10n.tr("Contacts", "contacts.trace.list.batchTraceDescription", fallback: "Run multiple traces and average the results")
          /// Location: TracePathListView.swift - Purpose: Copy path button
          public static let copyPath = L10n.tr("Contacts", "contacts.trace.list.copyPath", fallback: "Copy Path")
          /// Location: TracePathListView.swift - Purpose: Empty path instruction
          public static let emptyPath = L10n.tr("Contacts", "contacts.trace.list.emptyPath", fallback: "Add a hop to start building your path.")
          /// Location: PathActionsSectionView.swift - Purpose: Trace hash size picker label
          public static let hashSize = L10n.tr("Contacts", "contacts.trace.list.hashSize", fallback: "Hash Size")
          /// Location: PathActionsSectionView.swift - Purpose: Caveat shown for multi-byte trace hash sizes
          public static let hashSizeFooter = L10n.tr("Contacts", "contacts.trace.list.hashSizeFooter", fallback: "Repeaters running firmware older than 1.11.0 will not forward traces with a hash size greater than 1 byte.")
          /// Location: PathActionsSectionView.swift - Purpose: Trace hash size option, 1 byte per hop
          public static let hashSizeOneByte = L10n.tr("Contacts", "contacts.trace.list.hashSizeOneByte", fallback: "1 Byte")
          /// Location: PathActionsSectionView.swift - Purpose: Trace hash size option, 3 bytes per hop
          public static let hashSizeThreeBytes = L10n.tr("Contacts", "contacts.trace.list.hashSizeThreeBytes", fallback: "3 Bytes")
          /// Location: PathActionsSectionView.swift - Purpose: Trace hash size option, 2 bytes per hop
          public static let hashSizeTwoBytes = L10n.tr("Contacts", "contacts.trace.list.hashSizeTwoBytes", fallback: "2 Bytes")
          /// Location: TracePathListView.swift - Purpose: Hop row accessibility hint
          public static let hopHint = L10n.tr("Contacts", "contacts.trace.list.hopHint", fallback: "Swipe left to delete, use drag handle to reorder")
          /// Location: TracePathListView.swift - Purpose: Hop row accessibility label
          public static func hopLabel(_ p1: Int, _ p2: Any) -> String {
            return L10n.tr("Contacts", "contacts.trace.list.hopLabel", p1, String(describing: p2), fallback: "Hop %d: %@")
          }
          /// Location: TracePathListView.swift - Purpose: Range warning footer
          public static let rangeWarning = L10n.tr("Contacts", "contacts.trace.list.rangeWarning", fallback: "You must be within range of the last repeater to receive a response.")
          /// Location: TracePathListView.swift - Purpose: Round trip path section header
          public static let roundTripPath = L10n.tr("Contacts", "contacts.trace.list.roundTripPath", fallback: "Round Trip Path")
          /// Location: TracePathListView.swift - Purpose: Running trace with batch count
          public static func runningBatch(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Contacts", "contacts.trace.list.runningBatch", p1, p2, fallback: "Running Trace %d of %d")
          }
          /// Location: TracePathListView.swift - Purpose: Running batch accessibility label
          public static func runningBatchLabel(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Contacts", "contacts.trace.list.runningBatchLabel", p1, p2, fallback: "Running trace %d of %d")
          }
          /// Location: TracePathListView.swift - Accessibility hint when trace is running
          public static let runningHint = L10n.tr("Contacts", "contacts.trace.list.runningHint", fallback: "Trace is in progress")
          /// Location: TracePathListView.swift - Purpose: Running accessibility label
          public static let runningLabel = L10n.tr("Contacts", "contacts.trace.list.runningLabel", fallback: "Running trace, please wait")
          /// Location: TracePathListView.swift - Purpose: Running trace progress
          public static let runningTrace = L10n.tr("Contacts", "contacts.trace.list.runningTrace", fallback: "Running Trace")
          /// Location: TracePathListView.swift - Purpose: Run trace button
          public static let runTrace = L10n.tr("Contacts", "contacts.trace.list.runTrace", fallback: "Run Trace")
          /// Location: TracePathListView.swift - Purpose: Run trace accessibility label
          public static let runTraceLabel = L10n.tr("Contacts", "contacts.trace.list.runTraceLabel", fallback: "Run trace")
          /// Location: TracePathListView.swift - Purpose: Single run accessibility hint
          public static let singleHint = L10n.tr("Contacts", "contacts.trace.list.singleHint", fallback: "Double tap to trace the path")
          /// Location: TracePathListView.swift - Purpose: Traces count label
          public static let traces = L10n.tr("Contacts", "contacts.trace.list.traces", fallback: "Traces:")
        }
        public enum Map {
          /// Location: TracePathMapView.swift - Purpose: Center on path accessibility
          public static let centerOnPath = L10n.tr("Contacts", "contacts.trace.map.centerOnPath", fallback: "Center on path")
          /// Location: TracePathMapView.swift - Purpose: Clear button
          public static let clear = L10n.tr("Contacts", "contacts.trace.map.clear", fallback: "Clear")
          /// Location: TracePathMapViewModel.swift - Purpose: Default path name fallback
          public static let defaultPathName = L10n.tr("Contacts", "contacts.trace.map.defaultPathName", fallback: "Path")
          /// Location: TracePathMapView.swift - Purpose: Hops count in results banner
          public static func hops(_ p1: Int) -> String {
            return L10n.tr("Contacts", "contacts.trace.map.hops", p1, fallback: "%d hops")
          }
          /// Location: TracePathMapView.swift - Purpose: Path name placeholder
          public static let pathName = L10n.tr("Contacts", "contacts.trace.map.pathName", fallback: "Path name")
          /// Location: TracePathMapView.swift - Purpose: Path saved alert message
          public static let savedMessage = L10n.tr("Contacts", "contacts.trace.map.savedMessage", fallback: "The path has been saved successfully.")
          /// Location: TracePathMapView.swift - Purpose: Path saved alert title
          public static let savedTitle = L10n.tr("Contacts", "contacts.trace.map.savedTitle", fallback: "Path Saved")
          /// Location: TracePathMapView.swift - Purpose: Save failed alert message
          public static let saveFailedMessage = L10n.tr("Contacts", "contacts.trace.map.saveFailedMessage", fallback: "Failed to save the path. Please try again.")
          /// Location: TracePathMapView.swift - Purpose: Save failed alert title
          public static let saveFailedTitle = L10n.tr("Contacts", "contacts.trace.map.saveFailedTitle", fallback: "Save Failed")
          /// Location: TracePathMapView.swift - Purpose: Save path alert message
          public static let saveMessage = L10n.tr("Contacts", "contacts.trace.map.saveMessage", fallback: "Enter a name for this path")
          /// Location: TracePathMapView.swift - Purpose: Save path alert title
          public static let saveTitle = L10n.tr("Contacts", "contacts.trace.map.saveTitle", fallback: "Save Path")
          /// Location: TracePathMapView.swift - Purpose: View results button
          public static let viewResults = L10n.tr("Contacts", "contacts.trace.map.viewResults", fallback: "Results")
        }
        public enum Mode {
          /// Location: TracePathView.swift - Purpose: List view mode
          public static let list = L10n.tr("Contacts", "contacts.trace.mode.list", fallback: "List")
          /// Location: TracePathView.swift - Purpose: Map view mode
          public static let map = L10n.tr("Contacts", "contacts.trace.mode.map", fallback: "Map")
        }
      }
      public enum ViewModel {
        /// Location: ContactsViewModel.swift - Purpose: Delete requires connection error
        public static let connectToDelete = L10n.tr("Contacts", "contacts.viewModel.connectToDelete", fallback: "Connect to a radio to delete nodes")
        /// Location: ContactsViewModel.swift - Purpose: Delete radio command timed out error
        public static let removeTimedOut = L10n.tr("Contacts", "contacts.viewModel.removeTimedOut", fallback: "Deleting the node timed out. Try again.")
      }
      public enum Watchlist {
        /// Footer explaining that adding to the Watchlist also sets Favorite
        public static let addMarksFavorite = L10n.tr("Contacts", "contacts.watchlist.addMarksFavorite", fallback: "Adding to your Watchlist also makes this node a Favorite, so your radio keeps it when its node list is full.")
        /// Card footnote for when the battery was last checked; the argument is a relative time
        public static func checked(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.checked", String(describing: p1), fallback: "Checked %@")
        }
        /// Row warning when a Watchlist refresh fetched firmware but could not fetch battery status
        public static let couldNotFetchBattery = L10n.tr("Contacts", "contacts.watchlist.couldNotFetchBattery", fallback: "Couldn't fetch battery")
        /// Row warning when a Watchlist refresh fetched battery status but could not fetch firmware version
        public static let couldNotFetchFirmware = L10n.tr("Contacts", "contacts.watchlist.couldNotFetchFirmware", fallback: "Couldn't fetch firmware")
        /// Row failure after a refresh request
        public static let couldNotRefresh = L10n.tr("Contacts", "contacts.watchlist.couldNotRefresh", fallback: "Couldn't refresh")
        /// Joins two card detail segments, such as firmware and last heard
        public static func detailSeparator(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.detailSeparator", String(describing: p1), String(describing: p2), fallback: "%@ · %@")
        }
        /// Empty board
        public static let empty = L10n.tr("Contacts", "contacts.watchlist.empty", fallback: "No nodes on your Watchlist")
        /// Empty board guidance
        public static let emptyDescription = L10n.tr("Contacts", "contacts.watchlist.emptyDescription", fallback: "Open a node and choose Add to Watchlist.")
        /// Card detail segment showing the repeater's firmware version
        public static func firmwareVersion(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.firmwareVersion", String(describing: p1), fallback: "Firmware %@")
        }
        /// Card detail segment; the argument is a relative time such as 3m ago
        public static func heard(_ p1: Any) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.heard", String(describing: p1), fallback: "Heard %@")
        }
        /// Login recovery after the status request times out
        public static let logInAndRetry = L10n.tr("Contacts", "contacts.watchlist.logInAndRetry", fallback: "Log In")
        /// Row note when the repeater did not answer
        public static let noReply = L10n.tr("Contacts", "contacts.watchlist.noReply", fallback: "No reply")
        /// Reading that has not been checked
        public static let notChecked = L10n.tr("Contacts", "contacts.watchlist.notChecked", fallback: "Not checked")
        /// Repeater with no last-heard time
        public static let notHeard = L10n.tr("Contacts", "contacts.watchlist.notHeard", fallback: "Not heard")
        /// Active Watchlist row status while probing status on an existing session
        public static let phaseCheckingStatus = L10n.tr("Contacts", "contacts.watchlist.phaseCheckingStatus", fallback: "Checking status…")
        /// Active Watchlist row status while requesting firmware version
        public static let phaseFetchingFirmware = L10n.tr("Contacts", "contacts.watchlist.phaseFetchingFirmware", fallback: "Fetching firmware…")
        /// Active Watchlist row status while requesting status after logging in
        public static let phaseFetchingStatus = L10n.tr("Contacts", "contacts.watchlist.phaseFetchingStatus", fallback: "Fetching status…")
        /// Active Watchlist row status while requesting telemetry
        public static let phaseFetchingTelemetry = L10n.tr("Contacts", "contacts.watchlist.phaseFetchingTelemetry", fallback: "Fetching telemetry…")
        /// Active Watchlist row status while logging in over the saved direct path
        public static let phaseLoggingInDirect = L10n.tr("Contacts", "contacts.watchlist.phaseLoggingInDirect", fallback: "Logging in via saved path…")
        /// Active Watchlist row status while logging in over flood routing
        public static let phaseLoggingInFlood = L10n.tr("Contacts", "contacts.watchlist.phaseLoggingInFlood", fallback: "Logging in via flood…")
        /// Active Watchlist row status when retrying login over flood after a direct-path timeout
        public static let phaseRetryingViaFlood = L10n.tr("Contacts", "contacts.watchlist.phaseRetryingViaFlood", fallback: "No reply on path — retrying via flood…")
        /// Refresh progress; first number is the repeater being checked, second is the total
        public static func progress(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.progress", p1, p2, fallback: "Refreshing %d of %d")
        }
        /// Refresh button
        public static let refresh = L10n.tr("Contacts", "contacts.watchlist.refresh", fallback: "Refresh")
        /// Toolbar menu action to refresh Watchlist repeaters that have not failed previously; argument is the repeater count
        public static func refreshActive(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.refreshActive", p1, fallback: "Refresh Active (%d)")
        }
        /// Toolbar menu action to refresh every repeater on the Watchlist, including failed ones; argument is the total count
        public static func refreshAll(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.refreshAll", p1, fallback: "Refresh All (%d)")
        }
        /// Toolbar menu action to retry only previously failed Watchlist repeaters; argument is the repeater count
        public static func retryFailed(_ p1: Int) -> String {
          return L10n.tr("Contacts", "contacts.watchlist.retryFailed", p1, fallback: "Retry Failed (%d)")
        }
      }
    }
  }
  public enum Localizable {
    /// Title of the radio-status Control Center control that opens the app; resolved in the app process
    public static let openDigitainoMesh = L10n.tr("Localizable", "Open DigitainoMesh", fallback: "Open DigitainoMesh")
    public enum Accessibility {
      /// Accessibility value for toggle in Off state
      public static let off = L10n.tr("Localizable", "accessibility.off", fallback: "Off")
      /// Accessibility value for toggle in On state
      public static let on = L10n.tr("Localizable", "accessibility.on", fallback: "On")
      /// Location: View+RadioDisabled.swift - VoiceOver hint when a control is disabled because the radio is not connected
      public static let requiresRadioConnection = L10n.tr("Localizable", "accessibility.requiresRadioConnection", fallback: "Requires radio connection")
      public enum Alert {
        public enum ConnectionFailed {
          /// VoiceOver label for the destructive Remove and Try Again button — clarifies that "remove" means removing the device pairing
          public static let removeAndRetry = L10n.tr("Localizable", "accessibility.alert.connectionFailed.removeAndRetry", fallback: "Remove device pairing and try again")
        }
      }
      public enum Connection {
        /// VoiceOver announcement when device connection is lost
        public static let deviceConnectionLost = L10n.tr("Localizable", "accessibility.connection.deviceConnectionLost", fallback: "Device connection lost")
        /// VoiceOver announcement when device reconnects
        public static let deviceReconnected = L10n.tr("Localizable", "accessibility.connection.deviceReconnected", fallback: "Device reconnected")
        /// VoiceOver announcement when sync fails and device is disconnecting
        public static let syncFailedDisconnecting = L10n.tr("Localizable", "accessibility.connection.syncFailedDisconnecting", fallback: "Sync failed. Disconnecting.")
      }
      public enum SignalStrength {
        /// Medium signal
        public static let medium = L10n.tr("Localizable", "accessibility.signalStrength.medium", fallback: "Medium signal")
        /// Strong signal
        public static let strong = L10n.tr("Localizable", "accessibility.signalStrength.strong", fallback: "Strong signal")
        /// VoiceOver signal-strength descriptors for the device picker signal bars
        public static let `weak` = L10n.tr("Localizable", "accessibility.signalStrength.weak", fallback: "Weak signal")
      }
    }
    public enum Alert {
      public enum ConnectionFailed {
        /// Default message when device connection fails
        public static let defaultMessage = L10n.tr("Localizable", "alert.connectionFailed.defaultMessage", fallback: "Unable to connect to device.")
        /// Button to remove failed pairing and retry connection
        public static let removeAndRetry = L10n.tr("Localizable", "alert.connectionFailed.removeAndRetry", fallback: "Remove and Try Again")
        /// Alert title when device connection fails
        public static let title = L10n.tr("Localizable", "alert.connectionFailed.title", fallback: "Connection Failed")
      }
      public enum CouldNotConnect {
        /// Message suggesting another app may be connected to the device
        public static let otherAppMessage = L10n.tr("Localizable", "alert.couldNotConnect.otherAppMessage", fallback: "Ensure no other app is connected to the device, then try again.")
        /// Alert title when connection cannot be established
        public static let title = L10n.tr("Localizable", "alert.couldNotConnect.title", fallback: "Could Not Connect")
      }
      public enum NodeLocationStale {
        /// Alert body for the stale node-location prompt - %@ is the localized distance between the radio's configured location and the phone, e.g. "1,400 mi"
        public static func message(_ p1: Any) -> String {
          return L10n.tr("Localizable", "alert.nodeLocationStale.message", String(describing: p1), fallback: "Your radio still reports a location about %@ away, and that's what everyone on the mesh sees. Set it to where you are now?")
        }
        /// Button that dismisses the stale node-location prompt (snoozed for a week)
        public static let notNow = L10n.tr("Localizable", "alert.nodeLocationStale.notNow", fallback: "Not Now")
        /// Alert title offering to move the radio's configured advert location to the phone's current position
        public static let title = L10n.tr("Localizable", "alert.nodeLocationStale.title", fallback: "Update node location?")
        /// Button that writes the phone's current coordinates to the radio
        public static let update = L10n.tr("Localizable", "alert.nodeLocationStale.update", fallback: "Update")
      }
      public enum PairingFailed {
        /// Alert title when device pairing fails (e.g., wrong PIN)
        public static let title = L10n.tr("Localizable", "alert.pairingFailed.title", fallback: "Couldn't Pair")
      }
    }
    public enum Common {
      /// Standard cancel button for dialogs and sheets
      public static let cancel = L10n.tr("Localizable", "common.cancel", fallback: "Cancel")
      /// Standard delete button for removing items
      public static let delete = L10n.tr("Localizable", "common.delete", fallback: "Delete")
      /// Standard done button for completing an action
      public static let done = L10n.tr("Localizable", "common.done", fallback: "Done")
      /// Standard edit button for entering edit mode
      public static let edit = L10n.tr("Localizable", "common.edit", fallback: "Edit")
      /// Standard confirmation button for dialogs
      public static let ok = L10n.tr("Localizable", "common.ok", fallback: "OK")
      /// Standard save button for persisting changes
      public static let save = L10n.tr("Localizable", "common.save", fallback: "Save")
      /// Button to retry a failed operation
      public static let tryAgain = L10n.tr("Localizable", "common.tryAgain", fallback: "Try Again")
      public enum Accessibility {
        /// Location: SyncingPillView.swift - Accessibility hint for disconnected state
        public static let connectHint = L10n.tr("Localizable", "common.accessibility.connectHint", fallback: "Double tap to connect device")
      }
      public enum Error {
        /// API error with message - %@ is the error message
        public static func apiError(_ p1: Any) -> String {
          return L10n.tr("Localizable", "common.error.apiError", String(describing: p1), fallback: "API error: %@")
        }
        /// Error label when content fails to load
        public static let failedToLoad = L10n.tr("Localizable", "common.error.failedToLoad", fallback: "Failed to load")
        /// Invalid response from API
        public static let invalidResponse = L10n.tr("Localizable", "common.error.invalidResponse", fallback: "Invalid response from elevation API")
        /// Network error with underlying error description - %@ is the error description
        public static func networkError(_ p1: Any) -> String {
          return L10n.tr("Localizable", "common.error.networkError", String(describing: p1), fallback: "Network error: %@")
        }
        /// No data returned from API
        public static let noElevationData = L10n.tr("Localizable", "common.error.noElevationData", fallback: "No elevation data returned")
        /// Rate limited by elevation API
        public static let rateLimited = L10n.tr("Localizable", "common.error.rateLimited", fallback: "Too many requests. Please try again shortly.")
      }
      public enum Status {
        /// Location: SyncingPillView.swift - Status shown when connecting to device
        public static let connecting = L10n.tr("Localizable", "common.status.connecting", fallback: "Connecting")
        /// Location: SyncingPillView.swift - Status shown when device is disconnected
        public static let disconnected = L10n.tr("Localizable", "common.status.disconnected", fallback: "Disconnected")
        /// Location: SyncingPillView.swift - Status shown when device is ready
        public static let ready = L10n.tr("Localizable", "common.status.ready", fallback: "Ready")
        /// Location: SyncingPillView.swift - Status shown when syncing data
        public static let syncing = L10n.tr("Localizable", "common.status.syncing", fallback: "Syncing")
        /// Status shown during initial message catch-up
        public static let syncingMessages = L10n.tr("Localizable", "common.status.syncingMessages", fallback: "Syncing messages")
      }
    }
    public enum Error {
      public enum AccessorySetup {
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Connection to picked accessory failed
        public static let connectionFailed = L10n.tr("Localizable", "error.accessorySetup.connectionFailed", fallback: "Could not connect to the device. Please try again.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Accessory discovery timed out
        public static let discoveryTimeout = L10n.tr("Localizable", "error.accessorySetup.discoveryTimeout", fallback: "No devices found. Make sure your device is powered on and nearby.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Picked accessory lacks a Bluetooth identifier
        public static let noBluetoothIdentifier = L10n.tr("Localizable", "error.accessorySetup.noBluetoothIdentifier", fallback: "Selected device does not support Bluetooth connection.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Accessory pairing failed - %@ is the failure reason
        public static func pairingFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.accessorySetup.pairingFailed", String(describing: p1), fallback: "Pairing failed: %@")
        }
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Accessory picker already on screen
        public static let pickerAlreadyActive = L10n.tr("Localizable", "error.accessorySetup.pickerAlreadyActive", fallback: "Device picker is already showing.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - User dismissed the accessory picker
        public static let pickerDismissed = L10n.tr("Localizable", "error.accessorySetup.pickerDismissed", fallback: "Device selection was cancelled.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - Accessory picker could not be shown
        public static let pickerRestricted = L10n.tr("Localizable", "error.accessorySetup.pickerRestricted", fallback: "Cannot show device picker. Please check that Bluetooth is enabled, wait a moment, and try again.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - AccessorySetupKit session invalidated
        public static let sessionInvalidated = L10n.tr("Localizable", "error.accessorySetup.sessionInvalidated", fallback: "Bluetooth session ended unexpectedly. Please restart the app.")
        /// Location: AccessorySetupKitError+UserFacingMessage.swift - AccessorySetupKit session not active
        public static let sessionNotActive = L10n.tr("Localizable", "error.accessorySetup.sessionNotActive", fallback: "Bluetooth is not ready. Please ensure Bluetooth is enabled and try again.")
      }
      public enum Advertisement {
        /// Location: AdvertisementError+UserFacingMessage.swift - Malformed device response to an advertisement command
        public static let invalidResponse = L10n.tr("Localizable", "error.advertisement.invalidResponse", fallback: "Invalid response from device.")
        /// Location: AdvertisementError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.advertisement.notConnected", fallback: "Not connected to device.")
        /// Location: AdvertisementError+UserFacingMessage.swift - Self-advertisement broadcast failed
        public static let sendFailed = L10n.tr("Localizable", "error.advertisement.sendFailed", fallback: "Failed to send advertisement.")
      }
      public enum BinaryProtocol {
        /// Location: BinaryProtocolError+UserFacingMessage.swift - Malformed device response to a binary request
        public static let invalidResponse = L10n.tr("Localizable", "error.binaryProtocol.invalidResponse", fallback: "Invalid response from device.")
        /// Location: BinaryProtocolError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.binaryProtocol.notConnected", fallback: "Not connected to device.")
        /// Location: BinaryProtocolError+UserFacingMessage.swift - Binary request failed to send
        public static let sendFailed = L10n.tr("Localizable", "error.binaryProtocol.sendFailed", fallback: "Failed to send request.")
        /// Location: BinaryProtocolError+UserFacingMessage.swift - Binary request timed out
        public static let timeout = L10n.tr("Localizable", "error.binaryProtocol.timeout", fallback: "Request timed out.")
      }
      public enum Ble {
        /// Location: BLEError+UserFacingMessage.swift - BLE PIN authentication failed
        public static let authenticationFailed = L10n.tr("Localizable", "error.ble.authenticationFailed", fallback: "Authentication failed. Please check your device's PIN.")
        /// Location: BLEError+UserFacingMessage.swift - Bluetooth radio is off
        public static let bluetoothPoweredOff = L10n.tr("Localizable", "error.ble.bluetoothPoweredOff", fallback: "Bluetooth is turned off. Please enable Bluetooth to connect.")
        /// Location: BLEError+UserFacingMessage.swift - Bluetooth permission denied
        public static let bluetoothUnauthorized = L10n.tr("Localizable", "error.ble.bluetoothUnauthorized", fallback: "Bluetooth permission is required. Please enable it in Settings.")
        /// Location: BLEError+UserFacingMessage.swift - Bluetooth hardware unavailable
        public static let bluetoothUnavailable = L10n.tr("Localizable", "error.ble.bluetoothUnavailable", fallback: "Bluetooth is not available on this device.")
        /// Location: BLEError+UserFacingMessage.swift - Required BLE characteristic missing
        public static let characteristicNotFound = L10n.tr("Localizable", "error.ble.characteristicNotFound", fallback: "Unable to communicate with device. Please try reconnecting.")
        /// Location: BLEError+UserFacingMessage.swift - BLE connection failed - %@ is the failure detail
        public static func connectionFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.ble.connectionFailed", String(describing: p1), fallback: "Connection failed: %@")
        }
        /// Location: BLEError+UserFacingMessage.swift - BLE connection attempt timed out
        public static let connectionTimeout = L10n.tr("Localizable", "error.ble.connectionTimeout", fallback: "Connection timed out. Please try again.")
        /// Location: BLEError+UserFacingMessage.swift - Radio already in use by another app
        public static let deviceConnectedToOtherApp = L10n.tr("Localizable", "error.ble.deviceConnectedToOtherApp", fallback: "This device is connected to another app. Only one app can use a mesh radio at a time to prevent communication issues.")
        /// Location: BLEError+UserFacingMessage.swift - Scanned device could not be found
        public static let deviceNotFound = L10n.tr("Localizable", "error.ble.deviceNotFound", fallback: "Device not found. Please make sure it's powered on and nearby.")
        /// Location: BLEError+UserFacingMessage.swift - Malformed BLE response
        public static let invalidResponse = L10n.tr("Localizable", "error.ble.invalidResponse", fallback: "Invalid response from device. Please try again.")
        /// Location: BLEError+UserFacingMessage.swift - No BLE device connected
        public static let notConnected = L10n.tr("Localizable", "error.ble.notConnected", fallback: "Not connected to a device.")
        /// Location: BLEError+UserFacingMessage.swift - BLE operation timed out
        public static let operationTimeout = L10n.tr("Localizable", "error.ble.operationTimeout", fallback: "Operation timed out. Please try again.")
        /// Location: BLEError+UserFacingMessage.swift - Bluetooth pairing failed - %@ is the failure reason
        public static func pairingFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.ble.pairingFailed", String(describing: p1), fallback: "Bluetooth pairing failed: %@")
        }
        /// Location: BLEError+UserFacingMessage.swift - BLE write failed - %@ is the failure detail
        public static func writeError(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.ble.writeError", String(describing: p1), fallback: "Failed to send data: %@")
        }
      }
      public enum ChannelService {
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel missing from the database
        public static let channelNotFound = L10n.tr("Localizable", "error.channelService.channelNotFound", fallback: "Channel not found.")
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel sync suspended - %lld is the consecutive failure count
        public static func circuitBreakerOpen(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.channelService.circuitBreakerOpen", p1, fallback: "Channel sync suspended after %lld consecutive failures.")
        }
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel slot index out of range
        public static let invalidChannelIndex = L10n.tr("Localizable", "error.channelService.invalidChannelIndex", fallback: "Invalid channel index.")
        /// Location: ChannelServiceError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.channelService.notConnected", fallback: "Not connected to device.")
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel save failed - %@ is the failure reason
        public static func saveFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.channelService.saveFailed", String(describing: p1), fallback: "Failed to save channel: %@")
        }
        /// Location: ChannelServiceError+UserFacingMessage.swift - Hashing the channel secret key failed
        public static let secretHashingFailed = L10n.tr("Localizable", "error.channelService.secretHashingFailed", fallback: "Failed to hash channel secret.")
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel message send failed - %@ is the failure reason
        public static func sendFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.channelService.sendFailed", String(describing: p1), fallback: "Send failed: %@")
        }
        /// Location: ChannelServiceError+UserFacingMessage.swift - Channel sync already running
        public static let syncAlreadyInProgress = L10n.tr("Localizable", "error.channelService.syncAlreadyInProgress", fallback: "Channel sync is already in progress.")
      }
      public enum ChatSendQueue {
        /// Location: ChatSendQueueServiceError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.chatSendQueue.notConnected", fallback: "Not connected to device.")
        /// Location: ChatSendQueueServiceError+UserFacingMessage.swift - Queueing a message for send failed - %@ is the underlying error message
        public static func persistFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.chatSendQueue.persistFailed", String(describing: p1), fallback: "Failed to queue message for sending: %@")
        }
      }
      public enum Connection {
        /// Location: ConnectionError+UserFacingMessage.swift - Connection failed - %@ is the failure reason
        public static func connectionFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.connection.connectionFailed", String(describing: p1), fallback: "Connection failed: %@")
        }
        /// Location: ConnectionError+UserFacingMessage.swift - Device to connect to was not found
        public static let deviceNotFound = L10n.tr("Localizable", "error.connection.deviceNotFound", fallback: "Device not found")
        /// Location: ConnectionError+UserFacingMessage.swift - Post-connect device initialization failed - %@ is the failure reason
        public static func initializationFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.connection.initializationFailed", String(describing: p1), fallback: "Device initialization failed: %@")
        }
        /// Location: ConnectionError+UserFacingMessage.swift - No active device connection
        public static let notConnected = L10n.tr("Localizable", "error.connection.notConnected", fallback: "Not connected to device")
      }
      public enum ContactService {
        /// Location: ContactServiceError+UserFacingMessage.swift - Contact missing from the radio
        public static let contactNotFound = L10n.tr("Localizable", "error.contactService.contactNotFound", fallback: "Contact not found on device")
        /// Location: ContactServiceError+UserFacingMessage.swift - Radio node list has no free slots
        public static let contactTableFull = L10n.tr("Localizable", "error.contactService.contactTableFull", fallback: "Device node list is full")
        /// Location: ContactServiceError+UserFacingMessage.swift - Malformed device response during a contact operation
        public static let invalidResponse = L10n.tr("Localizable", "error.contactService.invalidResponse", fallback: "Invalid response from device")
        /// Location: ContactServiceError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.contactService.notConnected", fallback: "Not connected to radio")
        /// Marked repeater must leave the Watchlist before Favorite is turned off
        public static let removeFromWatchlistBeforeUnfavorite = L10n.tr("Localizable", "error.contactService.removeFromWatchlistBeforeUnfavorite", fallback: "Remove from your Watchlist before turning off Favorite.")
        /// Location: ContactServiceError+UserFacingMessage.swift - Contact operation message failed to send
        public static let sendFailed = L10n.tr("Localizable", "error.contactService.sendFailed", fallback: "Failed to send message")
        /// Location: ContactServiceError+UserFacingMessage.swift - Node advertisement missing or stale, so the node cannot be shared
        public static let shareContactUnavailable = L10n.tr("Localizable", "error.contactService.shareContactUnavailable", fallback: "Unable to share node. The node's advertisement may be missing or too old.")
        /// Location: ContactServiceError+UserFacingMessage.swift - Contact sync stopped before finishing
        public static let syncInterrupted = L10n.tr("Localizable", "error.contactService.syncInterrupted", fallback: "Sync was interrupted")
      }
      public enum Device {
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: file system error
        public static let fileSystem = L10n.tr("Localizable", "error.device.fileSystem", fallback: "Device file system error.")
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: invalid parameter
        public static let invalidParameter = L10n.tr("Localizable", "error.device.invalidParameter", fallback: "Invalid parameter sent to device.")
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: invalid state
        public static let invalidState = L10n.tr("Localizable", "error.device.invalidState", fallback: "Device is in an invalid state for this operation.")
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: item not found
        public static let notFound = L10n.tr("Localizable", "error.device.notFound", fallback: "Item not found on device.")
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: storage full
        public static let storageFull = L10n.tr("Localizable", "error.device.storageFull", fallback: "Device storage is full.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Firmware error code outside the known range - %lld is the raw code
        public static func unknown(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.device.unknown", p1, fallback: "Device error (code %lld).")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift, ProtocolError+UserFacingMessage.swift - Firmware error code: command unsupported
        public static let unsupportedCommand = L10n.tr("Localizable", "error.device.unsupportedCommand", fallback: "Command not supported by device firmware.")
      }
      public enum DeviceService {
        /// Location: DeviceServiceError+UserFacingMessage.swift - Device row missing from the database
        public static let deviceNotFound = L10n.tr("Localizable", "error.deviceService.deviceNotFound", fallback: "Device not found")
        /// Location: DeviceServiceError+UserFacingMessage.swift - Saving device settings failed - %@ is the failure reason
        public static func persistenceFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.deviceService.persistenceFailed", String(describing: p1), fallback: "Failed to save device settings: %@")
        }
      }
      public enum Intent {
        /// Location: IntentError.swift - No single valid recipient was chosen (none, both, or a recipient that cannot receive messages)
        public static let invalidRecipient = L10n.tr("Localizable", "error.intent.invalidRecipient", fallback: "Choose one recipient, either a contact or a channel that can receive messages.")
        /// Location: IntentError.swift - The message text exceeds the maximum length the radio can send
        public static let messageTooLong = L10n.tr("Localizable", "error.intent.messageTooLong", fallback: "The message is too long to send.")
        /// Location: IntentError.swift - No radio is connected, so retrying alone will not help until one is connected
        public static let notConnected = L10n.tr("Localizable", "error.intent.notConnected", fallback: "No radio is connected. Connect a radio in DigitainoMesh, then try again.")
        /// Location: IntentError.swift - Persisting the message to the send queue failed, so it was never queued
        public static let sendFailed = L10n.tr("Localizable", "error.intent.sendFailed", fallback: "The message couldn't be queued to send. Try again.")
      }
      public enum KeyGeneration {
        /// Location: KeyGenerationError+UserFacingMessage.swift - Key data is not a valid Ed25519 expanded private key
        public static let invalidKey = L10n.tr("Localizable", "error.keyGeneration.invalidKey", fallback: "The key is not a valid Ed25519 private key.")
        /// Location: KeyGenerationError+UserFacingMessage.swift - Vanity prefix search exhausted its attempt budget
        public static let maxAttemptsExceeded = L10n.tr("Localizable", "error.keyGeneration.maxAttemptsExceeded", fallback: "Could not generate a key with that prefix. Try a different one.")
        /// Location: KeyGenerationError+UserFacingMessage.swift - System random number generator failed
        public static let randomGenerationFailed = L10n.tr("Localizable", "error.keyGeneration.randomGenerationFailed", fallback: "Secure random number generation failed. Please try again.")
        /// Location: KeyGenerationError+UserFacingMessage.swift - Requested prefix byte is reserved by firmware
        public static let reservedPrefix = L10n.tr("Localizable", "error.keyGeneration.reservedPrefix", fallback: "That prefix is reserved and cannot be used.")
      }
      public enum Keychain {
        /// Location: KeychainError+UserFacingMessage.swift - Keychain delete failed - %lld is the OSStatus code
        public static func deletionFailed(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.keychain.deletionFailed", p1, fallback: "Failed to delete password (error %lld)")
        }
        /// Location: KeychainError+UserFacingMessage.swift - Encoding a password for keychain storage failed
        public static let encodingFailed = L10n.tr("Localizable", "error.keychain.encodingFailed", fallback: "Failed to encode password")
        /// Location: KeychainError+UserFacingMessage.swift - Keychain read failed - %lld is the OSStatus code
        public static func retrievalFailed(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.keychain.retrievalFailed", p1, fallback: "Failed to retrieve password (error %lld)")
        }
        /// Location: KeychainError+UserFacingMessage.swift - Keychain write failed - %lld is the OSStatus code
        public static func storageFailed(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.keychain.storageFailed", p1, fallback: "Failed to store password (error %lld)")
        }
      }
      public enum MeshCore {
        /// Location: MeshCoreError+UserFacingMessage.swift - Bluetooth radio is off
        public static let bluetoothPoweredOff = L10n.tr("Localizable", "error.meshCore.bluetoothPoweredOff", fallback: "Bluetooth is turned off. Please enable Bluetooth to connect.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Bluetooth permission denied
        public static let bluetoothUnauthorized = L10n.tr("Localizable", "error.meshCore.bluetoothUnauthorized", fallback: "Bluetooth permission is required. Please enable it in Settings.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Bluetooth hardware unavailable
        public static let bluetoothUnavailable = L10n.tr("Localizable", "error.meshCore.bluetoothUnavailable", fallback: "Bluetooth is not available on this device.")
        /// Location: MeshCoreError+UserFacingMessage.swift - A command failed on the device - %@ is the failure reason
        public static func commandFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.commandFailed", String(describing: p1), fallback: "Command failed: %@")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Connection lost with detail - %@ is the underlying error message
        public static func connectionLost(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.connectionLost", String(describing: p1), fallback: "Connection to device was lost: %@")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Connection lost without further detail
        public static let connectionLostNoDetail = L10n.tr("Localizable", "error.meshCore.connectionLostNoDetail", fallback: "Connection to device was lost.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Contact missing from the radio
        public static let contactNotFound = L10n.tr("Localizable", "error.meshCore.contactNotFound", fallback: "Contact not found on device.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Payload exceeds device limit - %1$lld is the actual size in bytes, %2$lld is the maximum
        public static func dataTooLarge(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Localizable", "error.meshCore.dataTooLarge", p1, p2, fallback: "Data too large (%1$lld bytes, maximum is %2$lld).")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Feature disabled in device firmware
        public static let featureDisabled = L10n.tr("Localizable", "error.meshCore.featureDisabled", fallback: "This feature is disabled on the device.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Invalid input - %@ is the validation detail
        public static func invalidInput(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.invalidInput", String(describing: p1), fallback: "Invalid input: %@")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Unexpected device response - %1$@ is the expected response, %2$@ is the received response
        public static func invalidResponse(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.invalidResponse", String(describing: p1), String(describing: p2), fallback: "Unexpected response from device (expected %1$@, got %2$@).")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.meshCore.notConnected", fallback: "Not connected to device.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Device response could not be parsed - %@ is the parse failure detail
        public static func parseError(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.parseError", String(describing: p1), fallback: "Failed to parse device response: %@")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Background request yielded to a higher-priority operation
        public static let preempted = L10n.tr("Localizable", "error.meshCore.preempted", fallback: "The background request was preempted by a higher-priority operation.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Session not started
        public static let sessionNotStarted = L10n.tr("Localizable", "error.meshCore.sessionNotStarted", fallback: "Session has not been started.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Cryptographic signing failed - %@ is the failure reason
        public static func signingFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.signingFailed", String(describing: p1), fallback: "Signing failed: %@")
        }
        /// Location: MeshCoreError+UserFacingMessage.swift - Session operation timed out
        public static let timeout = L10n.tr("Localizable", "error.meshCore.timeout", fallback: "The operation timed out. Please try again.")
        /// Location: MeshCoreError+UserFacingMessage.swift - Unknown error - %@ is the error detail
        public static func unknown(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.meshCore.unknown", String(describing: p1), fallback: "An unknown error occurred: %@")
        }
      }
      public enum MessagePolling {
        /// Location: MessagePollingError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.messagePolling.notConnected", fallback: "Not connected to device.")
        /// Location: MessagePollingError+UserFacingMessage.swift - Fetching queued messages from the radio failed
        public static let pollingFailed = L10n.tr("Localizable", "error.messagePolling.pollingFailed", fallback: "Message polling failed.")
      }
      public enum MessageService {
        /// Location: MessageServiceError+UserFacingMessage.swift - Channel datagram image sent on firmware without group data support
        public static let channelDataUnsupported = L10n.tr("Localizable", "error.messageService.channelDataUnsupported", fallback: "This image needs radio firmware 1.15 or later.")
        /// Location: MessageServiceError+UserFacingMessage.swift - Target channel missing from the database
        public static let channelNotFound = L10n.tr("Localizable", "error.messageService.channelNotFound", fallback: "Channel not found.")
        /// Location: MessageServiceError+UserFacingMessage.swift - Recipient contact missing from the database
        public static let contactNotFound = L10n.tr("Localizable", "error.messageService.contactNotFound", fallback: "Contact not found.")
        /// Location: MessageServiceError+UserFacingMessage.swift - Recipient cannot receive direct messages
        public static let invalidRecipient = L10n.tr("Localizable", "error.messageService.invalidRecipient", fallback: "Cannot send messages to this recipient.")
        /// Location: MessageServiceError+UserFacingMessage.swift - Message text exceeds the maximum length
        public static let messageTooLong = L10n.tr("Localizable", "error.messageService.messageTooLong", fallback: "Message exceeds the maximum allowed length.")
        /// Location: MessageServiceError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.messageService.notConnected", fallback: "Not connected to device.")
        /// Location: MessageServiceError+UserFacingMessage.swift - Message send failed
        public static let sendFailed = L10n.tr("Localizable", "error.messageService.sendFailed", fallback: "Send failed.")
      }
      public enum Persistence {
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Channel row missing from the database
        public static let channelNotFound = L10n.tr("Localizable", "error.persistence.channelNotFound", fallback: "Channel not found.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Contact row missing from the database
        public static let contactNotFound = L10n.tr("Localizable", "error.persistence.contactNotFound", fallback: "Contact not found.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Device row missing from the database
        public static let deviceNotFound = L10n.tr("Localizable", "error.persistence.deviceNotFound", fallback: "Device not found.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Database fetch failed - %@ is the failure reason
        public static func fetchFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.persistence.fetchFailed", String(describing: p1), fallback: "Failed to fetch: %@")
        }
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Stored data is malformed
        public static let invalidData = L10n.tr("Localizable", "error.persistence.invalidData", fallback: "Invalid data.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Message row missing from the database
        public static let messageNotFound = L10n.tr("Localizable", "error.persistence.messageNotFound", fallback: "Message not found.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Remote node session row missing from the database
        public static let remoteNodeSessionNotFound = L10n.tr("Localizable", "error.persistence.remoteNodeSessionNotFound", fallback: "Remote node session not found.")
        /// Location: PersistenceStoreError+UserFacingMessage.swift - Database save failed - %@ is the failure reason
        public static func saveFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.persistence.saveFailed", String(describing: p1), fallback: "Failed to save: %@")
        }
      }
      public enum RemoteNode {
        /// Location: RemoteNodeError+UserFacingMessage.swift - Login attempt cancelled by a duplicate attempt or shutdown
        public static let cancelled = L10n.tr("Localizable", "error.remoteNode.cancelled", fallback: "Login cancelled")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Remote node contact missing from the database
        public static let contactNotFound = L10n.tr("Localizable", "error.remoteNode.contactNotFound", fallback: "Contact not found in database")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Keep-alive needs a direct path but the route is flood-routed
        public static let floodRouted = L10n.tr("Localizable", "error.remoteNode.floodRouted", fallback: "Keep-alive requires direct routing path")
        /// Passwords must use no more than %d UTF-8 bytes.
        public static func invalidPasswordLength(_ p1: Int) -> String {
          return L10n.tr("Localizable", "error.remoteNode.invalidPasswordLength", p1, fallback: "Passwords must use no more than %d UTF-8 bytes.")
        }
        /// Location: RemoteNodeError+UserFacingMessage.swift - Malformed response from the remote node
        public static let invalidResponse = L10n.tr("Localizable", "error.remoteNode.invalidResponse", fallback: "Invalid response from remote node")
        /// Use a nonempty key and value without whitespace. The complete command must fit within 160 UTF-8 bytes.
        public static let invalidSensorSetting = L10n.tr("Localizable", "error.remoteNode.invalidSensorSetting", fallback: "Use a nonempty key and value without whitespace. The complete command must fit within 160 UTF-8 bytes.")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Remote node login failed
        public static let loginFailed = L10n.tr("Localizable", "error.remoteNode.loginFailed", fallback: "Login failed.")
        /// Location: RemoteNodeError+UserFacingMessage.swift - No active connection to the mesh radio
        public static let notConnected = L10n.tr("Localizable", "error.remoteNode.notConnected", fallback: "Not connected to mesh device")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Saved password missing from the keychain
        public static let passwordNotFound = L10n.tr("Localizable", "error.remoteNode.passwordNotFound", fallback: "Password not found in keychain")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Establishing a direct path to the node failed
        public static let pathDiscoveryFailed = L10n.tr("Localizable", "error.remoteNode.pathDiscoveryFailed", fallback: "Failed to establish direct path")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Remote node rejected the operation
        public static let permissionDenied = L10n.tr("Localizable", "error.remoteNode.permissionDenied", fallback: "Permission denied")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Radio contact table full; cannot auto-add the node during login
        public static let radioContactsFull = L10n.tr("Localizable", "error.remoteNode.radioContactsFull", fallback: "Your radio is out of contact slots. Remove a contact you no longer need, then retry sign-in.")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Sending to the remote node failed
        public static let sendFailed = L10n.tr("Localizable", "error.remoteNode.sendFailed", fallback: "Failed to send.")
        /// The change could not be verified. Reload settings before saving again.
        public static let sensorOutcomeUnknown = L10n.tr("Localizable", "error.remoteNode.sensorOutcomeUnknown", fallback: "The change could not be verified. Reload settings before saving again.")
        /// The sensor rejected this setting.
        public static let sensorSettingRejected = L10n.tr("Localizable", "error.remoteNode.sensorSettingRejected", fallback: "The sensor rejected this setting.")
        /// Location: RemoteNodeError+UserFacingMessage.swift - No stored session for the remote node
        public static let sessionNotFound = L10n.tr("Localizable", "error.remoteNode.sessionNotFound", fallback: "Remote node session not found")
        /// Location: RemoteNodeError+UserFacingMessage.swift - Remote node request timed out
        public static let timeout = L10n.tr("Localizable", "error.remoteNode.timeout", fallback: "Request timed out")
      }
      public enum RoomServer {
        /// Location: RoomServerError+UserFacingMessage.swift - Malformed device response during a room operation
        public static let invalidResponse = L10n.tr("Localizable", "error.roomServer.invalidResponse", fallback: "Invalid response from device.")
        /// Location: RoomServerError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.roomServer.notConnected", fallback: "Not connected to device.")
        /// Location: RoomServerError+UserFacingMessage.swift - Room server rejected the operation
        public static let permissionDenied = L10n.tr("Localizable", "error.roomServer.permissionDenied", fallback: "Permission denied.")
        /// Location: RoomServerError+UserFacingMessage.swift - Room message send failed
        public static let sendFailed = L10n.tr("Localizable", "error.roomServer.sendFailed", fallback: "Send failed.")
        /// Location: RoomServerError+UserFacingMessage.swift - No stored session for the room server
        public static let sessionNotFound = L10n.tr("Localizable", "error.roomServer.sessionNotFound", fallback: "Room session not found.")
      }
      public enum Settings {
        /// Location: SettingsServiceError+UserFacingMessage.swift - GPS write-back mismatch when GPS should be off
        public static let gpsNotSavedExpectedOff = L10n.tr("Localizable", "error.settings.gpsNotSavedExpectedOff", fallback: "Device GPS setting was not saved. Expected 'Off' but device reports 'On'.")
        /// Location: SettingsServiceError+UserFacingMessage.swift - GPS write-back mismatch when GPS should be on
        public static let gpsNotSavedExpectedOn = L10n.tr("Localizable", "error.settings.gpsNotSavedExpectedOn", fallback: "Device GPS setting was not saved. Expected 'On' but device reports 'Off'.")
        /// Location: SettingsServiceError+UserFacingMessage.swift - Malformed device response to a settings command
        public static let invalidResponse = L10n.tr("Localizable", "error.settings.invalidResponse", fallback: "Invalid response from device")
        /// Location: SettingsServiceError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.settings.notConnected", fallback: "Device not connected")
        /// Location: SettingsServiceError+UserFacingMessage.swift - The radio cannot turn itself off
        public static let powerOffUnsupported = L10n.tr("Localizable", "error.settings.powerOffUnsupported", fallback: "This radio can't turn itself off. It is still on and connected.")
        /// Location: SettingsServiceError+UserFacingMessage.swift - Radio CLI command was rejected
        public static func radioCLIRejected(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.settings.radioCLIRejected", String(describing: p1), fallback: "The radio returned an error: %@")
        }
        /// Location: SettingsServiceError+UserFacingMessage.swift - Sending a settings command failed
        public static let sendFailed = L10n.tr("Localizable", "error.settings.sendFailed", fallback: "Failed to send command")
        /// Location: SettingsServiceError+UserFacingMessage.swift - Setting write-back mismatch - %1$@ is the expected value, %2$@ is the value the device reports
        public static func verificationFailed(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "error.settings.verificationFailed", String(describing: p1), String(describing: p2), fallback: "Setting was not saved. Expected '%1$@' but device reports '%2$@'.")
        }
      }
      public enum SyncCoordinator {
        /// Location: SyncCoordinatorError+UserFacingMessage.swift - A sync is already running
        public static let alreadySyncing = L10n.tr("Localizable", "error.syncCoordinator.alreadySyncing", fallback: "A sync is already in progress.")
        /// Location: SyncCoordinatorError+UserFacingMessage.swift - No active connection to the radio
        public static let notConnected = L10n.tr("Localizable", "error.syncCoordinator.notConnected", fallback: "Not connected to device.")
        /// Location: SyncCoordinatorError+UserFacingMessage.swift - Full sync failed - %@ is the failure reason
        public static func syncFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.syncCoordinator.syncFailed", String(describing: p1), fallback: "Sync failed: %@")
        }
      }
      public enum Timeout {
        /// Location: TimeoutError+UserFacingMessage.swift - Generic timeout for async operations
        public static let operationTimedOut = L10n.tr("Localizable", "error.timeout.operationTimedOut", fallback: "The operation timed out. Please try again.")
      }
      public enum Wifi {
        /// Location: WiFiTransportError+UserFacingMessage.swift - WiFi connection failed - %@ is the failure reason
        public static func connectionFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.wifi.connectionFailed", String(describing: p1), fallback: "Connection failed: %@")
        }
        /// Location: WiFiTransportError+UserFacingMessage.swift - WiFi connection attempt timed out
        public static let connectionTimeout = L10n.tr("Localizable", "error.wifi.connectionTimeout", fallback: "Connection timed out. Check the hostname or IP address and ensure the device is reachable.")
        /// Location: WiFiTransportError+UserFacingMessage.swift - Configured hostname or IP address is invalid
        public static let invalidHost = L10n.tr("Localizable", "error.wifi.invalidHost", fallback: "Invalid hostname or IP address.")
        /// Location: WiFiTransportError+UserFacingMessage.swift - Configured port number is invalid
        public static let invalidPort = L10n.tr("Localizable", "error.wifi.invalidPort", fallback: "Invalid port number.")
        /// Location: WiFiTransportError+UserFacingMessage.swift - WiFi connection info missing
        public static let notConfigured = L10n.tr("Localizable", "error.wifi.notConfigured", fallback: "Connection not configured.")
        /// Location: WiFiTransportError+UserFacingMessage.swift - No active WiFi connection
        public static let notConnected = L10n.tr("Localizable", "error.wifi.notConnected", fallback: "Not connected to device.")
        /// Location: WiFiTransportError+UserFacingMessage.swift - WiFi send failed - %@ is the failure reason
        public static func sendFailed(_ p1: Any) -> String {
          return L10n.tr("Localizable", "error.wifi.sendFailed", String(describing: p1), fallback: "Failed to send data: %@")
        }
        /// Location: WiFiTransportError+UserFacingMessage.swift - WiFi send timed out
        public static let sendTimeout = L10n.tr("Localizable", "error.wifi.sendTimeout", fallback: "Send operation timed out.")
      }
    }
    public enum Notifications {
      public enum Action {
        /// Notification action button to mark a message as read
        public static let markAsRead = L10n.tr("Localizable", "notifications.action.markAsRead", fallback: "Mark as Read")
        /// Notification action placeholder for quick reply text input
        public static let messagePlaceholder = L10n.tr("Localizable", "notifications.action.messagePlaceholder", fallback: "Message...")
        /// Notification action button to reply to a message
        public static let reply = L10n.tr("Localizable", "notifications.action.reply", fallback: "Reply")
        /// Notification action button to send a quick reply
        public static let send = L10n.tr("Localizable", "notifications.action.send", fallback: "Send")
      }
      public enum Discovery {
        /// Notification title when a new contact is discovered on the mesh network
        public static let contact = L10n.tr("Localizable", "notifications.discovery.contact", fallback: "New Contact Discovered")
        /// Notification title when a new repeater node is discovered on the mesh network
        public static let repeater = L10n.tr("Localizable", "notifications.discovery.repeater", fallback: "New Repeater Discovered")
        /// Notification title when a new room is discovered on the mesh network
        public static let room = L10n.tr("Localizable", "notifications.discovery.room", fallback: "New Room Discovered")
        /// New Sensor Discovered
        public static let sensor = L10n.tr("Localizable", "notifications.discovery.sensor", fallback: "New Sensor Discovered")
        /// Fallback display name for a discovered contact with no advertised name
        public static let unknownContact = L10n.tr("Localizable", "notifications.discovery.unknownContact", fallback: "Unknown Contact")
      }
      public enum LowBattery {
        /// Notification body for low battery warning - %1$@ is device name, %2$d is battery percentage
        public static func body(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "notifications.lowBattery.body", String(describing: p1), p2, fallback: "%1$@ battery is at %2$d%%")
        }
        /// Notification title for low battery warning
        public static let title = L10n.tr("Localizable", "notifications.lowBattery.title", fallback: "Low Battery")
      }
      public enum QuickReplyFailed {
        /// Notification body when a quick reply fails - %@ is the contact or channel name
        public static func body(_ p1: Any) -> String {
          return L10n.tr("Localizable", "notifications.quickReplyFailed.body", String(describing: p1), fallback: "Your reply to %@ couldn't be sent.")
        }
        /// Notification title when a quick reply fails to send
        public static let title = L10n.tr("Localizable", "notifications.quickReplyFailed.title", fallback: "Message Not Sent")
      }
      public enum Reaction {
        /// Notification body when someone reacts to your message - %1$@ is the emoji, %2$@ is the message preview
        public static func body(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Localizable", "notifications.reaction.body", String(describing: p1), String(describing: p2), fallback: "Reacted %1$@ to your message: \"%2$@\"")
        }
      }
    }
    public enum PacketScope {
      /// All areas
      public static let allAreas = L10n.tr("Localizable", "packetScope.allAreas", fallback: "All areas")
      /// Copy summary
      public static let copySummary = L10n.tr("Localizable", "packetScope.copySummary", fallback: "Copy summary")
      /// This comes over the internet from observers reporting to %@, not from your radio or the mesh. The message may also have reached places without an observer.
      public static func coverageFooter(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.coverageFooter", String(describing: p1), fallback: "This comes over the internet from observers reporting to %@, not from your radio or the mesh. The message may also have reached places without an observer.")
      }
      /// This is the app's own server, and it covers the Austin, Texas area. If you're somewhere else, enter a CoreScope server for your area in Settings > Chats.
      public static let defaultServerArea = L10n.tr("Localizable", "packetScope.defaultServerArea", fallback: "This is the app's own server, and it covers the Austin, Texas area. If you're somewhere else, enter a CoreScope server for your area in Settings > Chats.")
      /// Location: PacketScopeDetailView.swift - propagation summary and per-observer detail
      public static let direct = L10n.tr("Localizable", "packetScope.direct", fallback: "Direct, no repeaters")
      /// east to %@
      public static func east(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.east", String(describing: p1), fallback: "east to %@")
      }
      /// Farthest %@
      public static func farthestDistance(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.farthestDistance", String(describing: p1), fallback: "Farthest %@")
      }
      /// Looking up town names: %1$d of %2$d
      public static func findingTowns(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "packetScope.findingTowns", p1, p2, fallback: "Looking up town names: %1$d of %2$d")
      }
      /// First repeater
      public static let firstRepeater = L10n.tr("Localizable", "packetScope.firstRepeater", fallback: "First repeater")
      /// Many repeaters can share the ID %@. This is the only one this phone knows.
      public static func guessOnlyMatch(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.guessOnlyMatch", String(describing: p1), fallback: "Many repeaters can share the ID %@. This is the only one this phone knows.")
      }
      /// The ID %1$@ also matches %2$@.
      public static func guessOthers(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "packetScope.guessOthers", String(describing: p1), String(describing: p2), fallback: "The ID %1$@ also matches %2$@.")
      }
      /// Heard by
      public static let heardAt = L10n.tr("Localizable", "packetScope.heardAt", fallback: "Heard by")
      /// Heard without a repeater by %@
      public static func heardDirectlyBy(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.heardDirectlyBy", String(describing: p1), fallback: "Heard without a repeater by %@")
      }
      /// Packet Scope: focus (route / observer selection on the map)
      public static let hintRoute = L10n.tr("Localizable", "packetScope.hintRoute", fallback: "Shows this route on the map")
      /// %d hops
      public static func hopCount(_ p1: Int) -> String {
        return L10n.tr("Localizable", "packetScope.hopCount", p1, fallback: "%d hops")
      }
      /// Not on the map
      public static let hopNotOnMap = L10n.tr("Localizable", "packetScope.hopNotOnMap", fallback: "Not on the map")
      /// 1 hop
      public static let hopOne = L10n.tr("Localizable", "packetScope.hopOne", fallback: "1 hop")
      /// How it got there
      public static let howItGotThere = L10n.tr("Localizable", "packetScope.howItGotThere", fallback: "How it got there")
      /// In %1$d of %2$d reports
      public static func inReports(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "packetScope.inReports", p1, p2, fallback: "In %1$d of %2$d reports")
      }
      /// Last seen %@
      public static func lastSeen(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.lastSeen", String(describing: p1), fallback: "Last seen %@")
      }
      /// Checking observers…
      public static let loading = L10n.tr("Localizable", "packetScope.loading", fallback: "Checking observers…")
      /// Reported, but publishes no location
      public static let noLocationSection = L10n.tr("Localizable", "packetScope.noLocationSection", fallback: "Reported, but publishes no location")
      /// No report
      public static let noReport = L10n.tr("Localizable", "packetScope.noReport", fallback: "No report")
      /// These observers were online but didn’t report it. It may still have arrived there.
      public static let noReportFooter = L10n.tr("Localizable", "packetScope.noReportFooter", fallback: "These observers were online but didn’t report it. It may still have arrived there.")
      /// north to %@
      public static func north(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.north", String(describing: p1), fallback: "north to %@")
      }
      /// No observer heard this packet
      public static let notObserved = L10n.tr("Localizable", "packetScope.notObserved", fallback: "No observer heard this packet")
      /// No observer reporting to %@ heard this message. It may still have arrived: observers only cover their own area.
      public static func notObservedFooter(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.notObservedFooter", String(describing: p1), fallback: "No observer reporting to %@ heard this message. It may still have arrived: observers only cover their own area.")
      }
      /// Offline
      public static let offline = L10n.tr("Localizable", "packetScope.offline", fallback: "Offline")
      /// Other paths (%d)
      public static func otherPaths(_ p1: Int) -> String {
        return L10n.tr("Localizable", "packetScope.otherPaths", p1, fallback: "Other paths (%d)")
      }
      /// Probably %@
      public static func probably(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.probably", String(describing: p1), fallback: "Probably %@")
      }
      /// Reached %1$d areas: %2$@
      public static func reachedAreas(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Localizable", "packetScope.reachedAreas", p1, String(describing: p2), fallback: "Reached %1$d areas: %2$@")
      }
      /// Reached %@
      public static func reachedList(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.reachedList", String(describing: p1), fallback: "Reached %@")
      }
      /// Refresh
      public static let refresh = L10n.tr("Localizable", "packetScope.refresh", fallback: "Refresh")
      /// Relayed by
      public static let relayedBy = L10n.tr("Localizable", "packetScope.relayedBy", fallback: "Relayed by")
      /// Reported by %1$d of %2$d online observers
      public static func reportedBy(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "packetScope.reportedBy", p1, p2, fallback: "Reported by %1$d of %2$d online observers")
      }
      /// Reported by %d observers
      public static func reportedByCount(_ p1: Int) -> String {
        return L10n.tr("Localizable", "packetScope.reportedByCount", p1, fallback: "Reported by %d observers")
      }
      /// Sent %d times; each attempt is a separate packet. This shows the one an observer heard first.
      public static func retriedFooter(_ p1: Int) -> String {
        return L10n.tr("Localizable", "packetScope.retriedFooter", p1, fallback: "Sent %d times; each attempt is a separate packet. This shows the one an observer heard first.")
      }
      /// Sent by
      public static let sentBy = L10n.tr("Localizable", "packetScope.sentBy", fallback: "Sent by")
      /// This message used short repeater IDs. Its repeaters are guesses, so they don’t add areas.
      public static let shortIDs = L10n.tr("Localizable", "packetScope.shortIDs", fallback: "This message used short repeater IDs. Its repeaters are guesses, so they don’t add areas.")
      /// Show all
      public static let showAll = L10n.tr("Localizable", "packetScope.showAll", fallback: "Show all")
      /// DigitainoMesh: where Network View's information comes from, and turning it on. %@ is the server's address
      public static func source(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.source", String(describing: p1), fallback: "From the internet, not the mesh: observers reporting to %@")
      }
      /// south to %@
      public static func south(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.south", String(describing: p1), fallback: "south to %@")
      }
      /// Location: PacketScopeDetailView.swift - redesigned observer panel: headline, live state, sort menu, route ladder
      public static let stillArriving = L10n.tr("Localizable", "packetScope.stillArriving", fallback: "still arriving")
      /// Location: PacketScopeDetailView.swift - observer coverage for one message
      public static let title = L10n.tr("Localizable", "packetScope.title", fallback: "Network View")
      /// Unknown, ID %@
      public static func unknownRepeater(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.unknownRepeater", String(describing: p1), fallback: "Unknown, ID %@")
      }
      /// The sender’s location isn’t known, so distances aren’t shown.
      public static let unknownStart = L10n.tr("Localizable", "packetScope.unknownStart", fallback: "The sender’s location isn’t known, so distances aren’t shown.")
      /// west to %@
      public static func west(_ p1: Any) -> String {
        return L10n.tr("Localizable", "packetScope.west", String(describing: p1), fallback: "west to %@")
      }
      public enum Error {
        /// Packet Scope is turned off in Settings.
        public static let disabled = L10n.tr("Localizable", "packetScope.error.disabled", fallback: "Packet Scope is turned off in Settings.")
        /// The server address is not a valid HTTPS URL. Change it in Settings > Chats.
        public static let invalidBaseUrl = L10n.tr("Localizable", "packetScope.error.invalidBaseUrl", fallback: "The server address is not a valid HTTPS URL. Change it in Settings > Chats.")
        /// Location: PacketScopeService.swift - error shown when the observer server returns a response the app cannot decode
        public static let invalidResponse = L10n.tr("Localizable", "packetScope.error.invalidResponse", fallback: "The observer server sent a response the app couldn’t read.")
        /// Location: PacketScopeDetailView.swift - where a message got to, told in areas
        public static let serverStarting = L10n.tr("Localizable", "packetScope.error.serverStarting", fallback: "The observer server has only just started and hasn’t loaded its packets yet. Try again in a minute.")
        /// Location: PacketScopeDetailView.swift - rejected hash and retried-message caveat
        public static let unreadableHash = L10n.tr("Localizable", "packetScope.error.unreadableHash", fallback: "This message's packet identifier is unreadable, so nothing was looked up.")
      }
      public enum Intro {
        /// You chose this server in Settings > Chats.
        public static let customServer = L10n.tr("Localizable", "packetScope.intro.customServer", fallback: "You chose this server in Settings > Chats.")
        /// See where your message got to
        public static let headline = L10n.tr("Localizable", "packetScope.intro.headline", fallback: "See where your message got to")
        /// Your radio can't tell where a message went after it was sent. Network View looks that up over your phone's internet connection.
        public static let internetBody = L10n.tr("Localizable", "packetScope.intro.internetBody", fallback: "Your radio can't tell where a message went after it was sent. Network View looks that up over your phone's internet connection.")
        /// From the internet, not the mesh
        public static let internetTitle = L10n.tr("Localizable", "packetScope.intro.internetTitle", fallback: "From the internet, not the mesh")
        /// Observers are radios connected to the internet that report the messages they hear to a CoreScope server. Without observers in an area, Network View can't tell whether a message got there.
        public static let observersBody = L10n.tr("Localizable", "packetScope.intro.observersBody", fallback: "Observers are radios connected to the internet that report the messages they hear to a CoreScope server. Without observers in an area, Network View can't tell whether a message got there.")
        /// Reported by observers
        public static let observersTitle = L10n.tr("Localizable", "packetScope.intro.observersTitle", fallback: "Reported by observers")
        /// The message's packet ID, never its text, goes to this server. Apple gets the published locations of repeaters and observers to look up town names, never yours.
        public static let privacyBody = L10n.tr("Localizable", "packetScope.intro.privacyBody", fallback: "The message's packet ID, never its text, goes to this server. Apple gets the published locations of repeaters and observers to look up town names, never yours.")
        /// What your phone sends
        public static let privacyTitle = L10n.tr("Localizable", "packetScope.intro.privacyTitle", fallback: "What your phone sends")
        /// You can turn it off in Settings > Chats.
        public static let turnOffNote = L10n.tr("Localizable", "packetScope.intro.turnOffNote", fallback: "You can turn it off in Settings > Chats.")
        /// Turn On
        public static let turnOn = L10n.tr("Localizable", "packetScope.intro.turnOn", fallback: "Turn On")
      }
    }
    public enum SignalBars {
      /// Location: RepeaterSignalPopover.swift - Button that hides every stale row
      public static let clearStale = L10n.tr("Localizable", "signalBars.clearStale", fallback: "Clear stale repeaters")
      /// Location: RepeaterSignalToolbarItem.swift - Toolbar value when no repeater has been heard
      public static let noRepeaters = L10n.tr("Localizable", "signalBars.noRepeaters", fallback: "No repeaters heard")
      /// Location: RepeaterSignalPopover.swift - Row action that measures one repeater now
      public static let pingNow = L10n.tr("Localizable", "signalBars.pingNow", fallback: "Ping Now")
      /// Location: RepeaterSignalPopover.swift - Row action that hides a repeater until it is heard again
      public static let removeFromList = L10n.tr("Localizable", "signalBars.removeFromList", fallback: "Remove from List")
      /// Location: RepeaterSignalPopover.swift - Menu action returning transmit power to the base step
      public static let resetPower = L10n.tr("Localizable", "signalBars.resetPower", fallback: "Reset to Base")
      /// Location: RepeaterSignalRow.swift - Compact round-trip time readout - %lld is the value in milliseconds
      public static func rttValue(_ p1: Int) -> String {
        return L10n.tr("Localizable", "signalBars.rttValue", p1, fallback: "%lldms")
      }
      /// Location: RepeaterSignalPopover.swift - Button that re-scans for repeaters
      public static let scan = L10n.tr("Localizable", "signalBars.scan", fallback: "Scan for repeaters")
      /// Location: RepeaterSignalPopover.swift - Placeholder while the table is still empty
      public static let scanning = L10n.tr("Localizable", "signalBars.scanning", fallback: "Looking for repeaters…")
      /// Location: RepeaterSignalGlyph.swift - Compact signal-to-noise readout - %lld is the value in dB
      public static func snrValue(_ p1: Int) -> String {
        return L10n.tr("Localizable", "signalBars.snrValue", p1, fallback: "%llddB")
      }
      /// Location: RepeaterSignalPopover.swift - Source label when the app measures the table itself
      public static let sourceApp = L10n.tr("Localizable", "signalBars.sourceApp", fallback: "Measured on this iPhone")
      /// Location: RepeaterSignalPopover.swift - Source label when the radio owns the table
      public static let sourceRadio = L10n.tr("Localizable", "signalBars.sourceRadio", fallback: "Synced with radio")
      /// Location: RepeaterSignalPopover.swift - Row action that stops watching a repeater
      public static let stopWatching = L10n.tr("Localizable", "signalBars.stopWatching", fallback: "Stop Watching")
      /// Location: RepeaterSignalPopover.swift - Title of the repeater signal table
      public static let title = L10n.tr("Localizable", "signalBars.title", fallback: "Repeaters")
      /// Location: RepeaterSignalPopover.swift - Label of the transmit power control
      public static let txPower = L10n.tr("Localizable", "signalBars.txPower", fallback: "TX Power")
      /// Location: RepeaterSignalPopover.swift - Row action that starts watching a repeater
      public static let watch = L10n.tr("Localizable", "signalBars.watch", fallback: "Watch Repeater")
      public enum Accessibility {
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description of the receive leg - %1$@ is a quality word, %2$lld is the SNR in dB
        public static func rxLeg(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "signalBars.accessibility.rxLeg", String(describing: p1), p2, fallback: "we hear it %1$@ at %2$lld decibels")
        }
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description when the receive leg has no measurement
        public static let rxUnknown = L10n.tr("Localizable", "signalBars.accessibility.rxUnknown", fallback: "not yet heard")
        /// Location: RepeaterSignalToolbarItem.swift - VoiceOver hint for the signal bars toolbar button
        public static let toolbarHint = L10n.tr("Localizable", "signalBars.accessibility.toolbarHint", fallback: "Shows every reachable repeater and its signal")
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description when the transmit probe got no answer
        public static let txFailed = L10n.tr("Localizable", "signalBars.accessibility.txFailed", fallback: "it did not answer our probe")
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description of the transmit leg - %1$@ is a quality word, %2$lld is the SNR in dB
        public static func txLeg(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "signalBars.accessibility.txLeg", String(describing: p1), p2, fallback: "it hears us %1$@ at %2$lld decibels")
        }
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description while a transmit probe is in flight
        public static let txMeasuring = L10n.tr("Localizable", "signalBars.accessibility.txMeasuring", fallback: "measuring whether it hears us")
        /// Location: RepeaterSignalGlyph.swift - VoiceOver description when the transmit leg has never been probed
        public static let txUnknown = L10n.tr("Localizable", "signalBars.accessibility.txUnknown", fallback: "unknown whether it hears us")
        /// Location: RepeaterSignalRow.swift - VoiceOver suffix marking the watched repeater
        public static let watched = L10n.tr("Localizable", "signalBars.accessibility.watched", fallback: "watched")
      }
      public enum Column {
        /// Location: RepeaterSignalPopover.swift - Column header for how long ago the repeater was heard
        public static let age = L10n.tr("Localizable", "signalBars.column.age", fallback: "Age")
        /// Location: RepeaterSignalPopover.swift - Column header for the repeater identifier
        public static let id = L10n.tr("Localizable", "signalBars.column.id", fallback: "ID")
        /// Location: RepeaterSignalPopover.swift - Column header for how well we hear the repeater
        public static let rx = L10n.tr("Localizable", "signalBars.column.rx", fallback: "RX")
        /// Location: RepeaterSignalPopover.swift - Column header for how well the repeater hears us
        public static let tx = L10n.tr("Localizable", "signalBars.column.tx", fallback: "TX")
      }
      public enum Watch {
        /// Location: RepeaterWatchView.swift - VoiceOver summary of the live readout; %1$@ is the repeater name, %2$lld the times heard
        public static func accessibilitySummary(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Localizable", "signalBars.watch.accessibilitySummary", String(describing: p1), p2, fallback: "Watching %1$@, heard %2$lld times")
        }
        /// Location: RepeaterWatchView.swift - Section header for the audible alert settings
        public static let alerts = L10n.tr("Localizable", "signalBars.watch.alerts", fallback: "Alerts")
        /// Location: RepeaterWatchView.swift - Section footer explaining silent-switch behavior
        public static let alertsFooter = L10n.tr("Localizable", "signalBars.watch.alertsFooter", fallback: "The tone plays through headphones or the speaker even when the phone is on silent, and mixes with whatever else is playing.")
        /// Location: RepeaterWatchView.swift - Toggle enabling a sound on every sighting
        public static let alertTone = L10n.tr("Localizable", "signalBars.watch.alertTone", fallback: "Play a Tone When Heard")
        /// Location: RepeaterWatchView.swift - Button that switches to a different repeater
        public static let change = L10n.tr("Localizable", "signalBars.watch.change", fallback: "Change Repeater")
        /// Location: RepeaterWatchView.swift - Button and title for choosing which repeater to watch
        public static let choose = L10n.tr("Localizable", "signalBars.watch.choose", fallback: "Choose Repeater")
        /// Location: RepeaterWatchView.swift - Signal value; %@ is the already-formatted decibel number
        public static func decibels(_ p1: Any) -> String {
          return L10n.tr("Localizable", "signalBars.watch.decibels", String(describing: p1), fallback: "%@ dB")
        }
        /// Location: RepeaterWatchView.swift - Empty state description
        public static let emptyDescription = L10n.tr("Localizable", "signalBars.watch.emptyDescription", fallback: "Watch a repeater to see how often it is heard while you move — useful for finding the edge of its range.")
        /// Location: RepeaterWatchView.swift - Empty state title when nothing is being watched
        public static let emptyTitle = L10n.tr("Localizable", "signalBars.watch.emptyTitle", fallback: "Nothing Watched")
        /// Location: RepeaterWatchView.swift - Label under the count of times the repeater has been heard
        public static let heardCountLabel = L10n.tr("Localizable", "signalBars.watch.heardCountLabel", fallback: "times heard")
        /// Location: RepeaterWatchView.swift - Prefix before the relative time of the last sighting
        public static let lastHeard = L10n.tr("Localizable", "signalBars.watch.lastHeard", fallback: "Last heard")
        /// Location: RepeaterWatchView.swift - Shown when the watch has started but nothing has arrived yet
        public static let notYetHeard = L10n.tr("Localizable", "signalBars.watch.notYetHeard", fallback: "Not heard yet")
        /// Location: RepeaterSignalPopover.swift - VoiceOver label for the row that opens the watch screen; %@ is the repeater name
        public static func openAccessibility(_ p1: Any) -> String {
          return L10n.tr("Localizable", "signalBars.watch.openAccessibility", String(describing: p1), fallback: "Open Repeater Watch for %@")
        }
        /// Location: RepeaterWatchView.swift - Button that plays the selected tone once
        public static let preview = L10n.tr("Localizable", "signalBars.watch.preview", fallback: "Play Preview")
        /// Location: RepeaterWatchView.swift - Navigation title of the range-testing screen
        public static let title = L10n.tr("Localizable", "signalBars.watch.title", fallback: "Repeater Watch")
        /// Location: RepeaterWatchView.swift - Picker label for which tone to play
        public static let tone = L10n.tr("Localizable", "signalBars.watch.tone", fallback: "Tone")
        public enum Tones {
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let bell = L10n.tr("Localizable", "signalBars.watch.tones.bell", fallback: "Bell")
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let chime = L10n.tr("Localizable", "signalBars.watch.tones.chime", fallback: "Chime")
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let note = L10n.tr("Localizable", "signalBars.watch.tones.note", fallback: "Note")
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let tink = L10n.tr("Localizable", "signalBars.watch.tones.tink", fallback: "Tink")
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let tock = L10n.tr("Localizable", "signalBars.watch.tones.tock", fallback: "Tock")
          /// Location: RepeaterWatchTone.swift - Alert tone name
          public static let tweet = L10n.tr("Localizable", "signalBars.watch.tones.tweet", fallback: "Tweet")
        }
      }
    }
    public enum StatusPill {
      /// Status pill message when sync has failed
      public static let syncFailed = L10n.tr("Localizable", "statusPill.syncFailed", fallback: "Sync failed")
    }
    public enum StoreRecovery {
      /// Location: StoreRecoveryView.swift - Button that moves the current database aside and starts fresh
      public static let backUpAndReset = L10n.tr("Localizable", "storeRecovery.backUpAndReset", fallback: "Back Up & Reset")
      /// Location: StoreRecoveryView.swift - Expandable section holding the underlying error text
      public static let details = L10n.tr("Localizable", "storeRecovery.details", fallback: "Technical Details")
      /// Location: StoreRecoveryView.swift - Reassurance shown under the title
      public static let message = L10n.tr("Localizable", "storeRecovery.message", fallback: "DigitainoMesh couldn't open its database. Nothing has been deleted — your messages and contacts are still on this device.")
      /// Location: StoreRecoveryView.swift - Title of the screen shown when the app's database cannot be opened
      public static let title = L10n.tr("Localizable", "storeRecovery.title", fallback: "Can't Open Your Data")
      /// Location: StoreRecoveryView.swift - Shown while a recovery attempt is running
      public static let working = L10n.tr("Localizable", "storeRecovery.working", fallback: "Working…")
      public enum BackUpAndReset {
        /// Location: StoreRecoveryView.swift - Explains what Back Up & Reset does
        public static let footnote = L10n.tr("Localizable", "storeRecovery.backUpAndReset.footnote", fallback: "Moves your current data into a dated backup folder in the app's storage and starts with an empty database. Nothing is deleted.")
      }
      public enum Confirm {
        /// Location: StoreRecoveryView.swift - Confirmation dialog message before resetting
        public static let message = L10n.tr("Localizable", "storeRecovery.confirm.message", fallback: "Your current data is moved into a dated backup folder and the app starts with an empty database. The backup stays on this device, but the app won't show it.")
        /// Location: StoreRecoveryView.swift - Confirmation dialog title before resetting
        public static let title = L10n.tr("Localizable", "storeRecovery.confirm.title", fallback: "Back Up & Reset?")
      }
    }
    public enum Tabs {
      /// Tab bar title for the messaging/conversations screen
      public static let chats = L10n.tr("Localizable", "tabs.chats", fallback: "Chats")
      /// VoiceOver value announcing the unread message count on the Chats sidebar icon. %d is the count.
      public static func chatsUnreadAccessibilityValue(_ p1: Int) -> String {
        return L10n.tr("Localizable", "tabs.chatsUnreadAccessibilityValue", p1, fallback: "%d unread")
      }
      /// Tab bar title for the map screen showing node locations
      public static let map = L10n.tr("Localizable", "tabs.map", fallback: "Map")
      /// Tab bar title for the nodes/contacts list screen
      public static let nodes = L10n.tr("Localizable", "tabs.nodes", fallback: "Nodes")
      /// Tab bar title for the app settings screen
      public static let settings = L10n.tr("Localizable", "tabs.settings", fallback: "Settings")
      /// Tab bar title for the tools/utilities screen
      public static let tools = L10n.tr("Localizable", "tabs.tools", fallback: "Tools")
    }
  }
  public enum Map {
    public enum Map {
      public enum Callout {
        /// Location: DiscoveredNodeCalloutContent.swift - Purpose: Add discovered node from callout
        public static let add = L10n.tr("Map", "map.callout.add", fallback: "Add")
        /// Location: ContactCalloutContent.swift - Purpose: Button to view contact details
        public static let details = L10n.tr("Map", "map.callout.details", fallback: "Details")
        /// Location: DiscoveredNodeCalloutContent.swift - Purpose: Label that the pin is discovered, not on the node list
        public static let discovered = L10n.tr("Map", "map.callout.discovered", fallback: "Discovered")
        /// Location: ContactCalloutContent.swift - Purpose: Button to send message from callout
        public static let message = L10n.tr("Map", "map.callout.message", fallback: "Message")
        public enum NodeKind {
          /// Location: ContactCalloutContent.swift - Purpose: Display name for contact in callout
          public static let contact = L10n.tr("Map", "map.callout.nodeKind.contact", fallback: "Contact")
          /// Location: ContactCalloutContent.swift - Purpose: Display name for repeater in callout
          public static let repeater = L10n.tr("Map", "map.callout.nodeKind.repeater", fallback: "Repeater")
          /// Location: ContactCalloutContent.swift - Purpose: Display name for room in callout
          public static let room = L10n.tr("Map", "map.callout.nodeKind.room", fallback: "Room")
          /// Sensor
          public static let sensor = L10n.tr("Map", "map.callout.nodeKind.sensor", fallback: "Sensor")
        }
      }
      public enum Common {
        /// Location: MapView.swift - Purpose: Done button for sheets
        public static let done = L10n.tr("Map", "map.common.done", fallback: "Done")
      }
      public enum Controls {
        /// Location: MapView.swift - Purpose: Accessibility label for center on all contacts button
        public static let centerAll = L10n.tr("Map", "map.controls.centerAll", fallback: "Center on all contacts")
        /// Location: TracePathMapToolbarView.swift, LineOfSightMapView.swift - Purpose: Accessibility label for center on all repeaters button
        public static let centerAllRepeaters = L10n.tr("Map", "map.controls.centerAllRepeaters", fallback: "Center on all repeaters")
        /// Location: MapControlsToolbar.swift - Purpose: Accessibility label for user location button
        public static let centerOnMyLocation = L10n.tr("Map", "map.controls.centerOnMyLocation", fallback: "Center on my location")
        /// Location: MapControlsToolbar.swift - Purpose: Map options menu toggle that clusters nearby pins
        public static let clusterNodes = L10n.tr("Map", "map.controls.clusterNodes", fallback: "Cluster nodes")
        /// Contacts & Sensors
        public static let contactsAndSensors = L10n.tr("Map", "map.controls.contactsAndSensors", fallback: "Contacts & Sensors")
        /// Location: MapControlsToolbar.swift - Purpose: Accessibility label for map filter control
        public static let filter = L10n.tr("Map", "map.controls.filter", fallback: "Filter")
        /// Location: MapControlsToolbar.swift - Purpose: Accessibility value when filter differs from host defaults
        public static let filterActive = L10n.tr("Map", "map.controls.filterActive", fallback: "Filters active")
        /// Location: MapControlsToolbar.swift - Purpose: Map options menu toggle that draws Maidenhead grid squares
        public static let grid = L10n.tr("Map", "map.controls.grid", fallback: "Maidenhead grid")
        /// Location: MapControlsToolbar.swift - Purpose: Map options menu toggle that locks the map bearing to north
        public static let lockNorth = L10n.tr("Map", "map.controls.lockNorth", fallback: "North up")
        /// Location: MapControlsToolbar.swift - Purpose: Accessibility label for map options menu button
        public static let mapOptions = L10n.tr("Map", "map.controls.mapOptions", fallback: "Map options")
        /// Location: MapControlsToolbar.swift - Purpose: Filter menu item that opens the Advanced Filters sheet
        public static let moreFilters = L10n.tr("Map", "map.controls.moreFilters", fallback: "More Filters…")
        /// Location: MapView.swift - Purpose: Accessibility label for refresh button
        public static let refresh = L10n.tr("Map", "map.controls.refresh", fallback: "Refresh contacts")
        /// Location: MapView.swift - Purpose: Accessibility label when labels are hidden
        public static let showLabels = L10n.tr("Map", "map.controls.showLabels", fallback: "Show labels")
      }
      public enum Detail {
        /// Location: MapView.swift ContactDetailSheet - Purpose: Value showing contact is favorited
        public static let favorite = L10n.tr("Map", "map.detail.favorite", fallback: "Favorite")
        /// Location: MaidenheadGridSquareRow.swift - Purpose: Six-character Maidenhead grid square beside coordinates
        public static let gridSquare = L10n.tr("Map", "map.detail.gridSquare", fallback: "Grid square")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Path length value with hop count
        public static func hops(_ p1: Int) -> String {
          return L10n.tr("Map", "map.detail.hops", p1, fallback: "%d hops")
        }
        /// Location: MapView.swift ContactDetailSheet - Purpose: Path length value for single hop
        public static let hopSingular = L10n.tr("Map", "map.detail.hopSingular", fallback: "1 hop")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for last advertisement timestamp
        public static let lastAdvert = L10n.tr("Map", "map.detail.lastAdvert", fallback: "Last Advert")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Last heard (phone-clock on-air) label
        public static let lastHeard = L10n.tr("Map", "map.detail.lastHeard", fallback: "Last Heard")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for latitude coordinate
        public static let latitude = L10n.tr("Map", "map.detail.latitude", fallback: "Latitude")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for longitude coordinate
        public static let longitude = L10n.tr("Map", "map.detail.longitude", fallback: "Longitude")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for contact name
        public static let name = L10n.tr("Map", "map.detail.name", fallback: "Name")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for path length
        public static let pathLength = L10n.tr("Map", "map.detail.pathLength", fallback: "Path Length")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for full public key identifier
        public static let publicKey = L10n.tr("Map", "map.detail.publicKey", fallback: "Public Key")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for routing type
        public static let routing = L10n.tr("Map", "map.detail.routing", fallback: "Routing")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Flood routing type value
        public static let routingFlood = L10n.tr("Map", "map.detail.routingFlood", fallback: "Flood")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for favorite status
        public static let status = L10n.tr("Map", "map.detail.status", fallback: "Status")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Label for contact type
        public static let type = L10n.tr("Map", "map.detail.type", fallback: "Type")
        public enum Action {
          /// Location: MapView.swift ContactDetailSheet - Purpose: Button to join a room
          public static let joinRoom = L10n.tr("Map", "map.detail.action.joinRoom", fallback: "Join Room")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Button to manage repeater
          public static let management = L10n.tr("Map", "map.detail.action.management", fallback: "Management")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Button to send a message
          public static let sendMessage = L10n.tr("Map", "map.detail.action.sendMessage", fallback: "Send Message")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Button to view repeater telemetry
          public static let telemetry = L10n.tr("Map", "map.detail.action.telemetry", fallback: "Telemetry")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Sheet title for telemetry authentication
          public static let telemetryAccessTitle = L10n.tr("Map", "map.detail.action.telemetryAccessTitle", fallback: "Telemetry Access")
        }
        public enum Section {
          /// Location: MapView.swift ContactDetailSheet - Purpose: Section header for contact information
          public static let contactInfo = L10n.tr("Map", "map.detail.section.contactInfo", fallback: "Contact Info")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Section header for location coordinates
          public static let location = L10n.tr("Map", "map.detail.section.location", fallback: "Location")
          /// Location: MapView.swift ContactDetailSheet - Purpose: Section header for outbound path info
          public static let outboundPath = L10n.tr("Map", "map.detail.section.outboundPath", fallback: "Outbound Path")
        }
      }
      public enum DiscoveredDetail {
        /// Location: DiscoveredNodeDetailSheet.swift - Purpose: Primary action to add discovered node to the radio table
        public static let add = L10n.tr("Map", "map.discoveredDetail.add", fallback: "Add to Nodes")
        /// Location: DiscoveredNodeDetailSheet.swift - Purpose: Navigation title for discovered node detail
        public static let title = L10n.tr("Map", "map.discoveredDetail.title", fallback: "Discovered Node")
      }
      public enum Filters {
        /// Location: MapActiveFiltersBar.swift - Purpose: Accessibility hint for tapping an active filter chip
        public static let editHint = L10n.tr("Map", "map.filters.editHint", fallback: "Opens Advanced Filters")
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Row label for the upper bound of a range
        public static let maximum = L10n.tr("Map", "map.filters.maximum", fallback: "Maximum")
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Row label for the lower bound of a range
        public static let minimum = L10n.tr("Map", "map.filters.minimum", fallback: "Minimum")
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Placeholder for an empty range bound
        public static let noLimit = L10n.tr("Map", "map.filters.noLimit", fallback: "No limit")
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Accessibility label for the preset buttons row
        public static let presets = L10n.tr("Map", "map.filters.presets", fallback: "Presets")
        /// Location: MapActiveFiltersBar.swift - Purpose: Accessibility label for the button removing one filter. %@ is the filter summary, e.g. "Heard ≤ 2h"
        public static func remove(_ p1: Any) -> String {
          return L10n.tr("Map", "map.filters.remove", String(describing: p1), fallback: "Remove filter: %@")
        }
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Toolbar button that clears all advanced filters
        public static let reset = L10n.tr("Map", "map.filters.reset", fallback: "Reset")
        /// Location: MapAdvancedFiltersSheet.swift - Purpose: Sheet title
        public static let title = L10n.tr("Map", "map.filters.title", fallback: "Advanced Filters")
        public enum Hops {
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Preset that disables the hop filter
          public static let any = L10n.tr("Map", "map.filters.hops.any", fallback: "Any")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Preset showing only nodes heard without a repeater
          public static let direct = L10n.tr("Map", "map.filters.hops.direct", fallback: "Direct")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer explaining hop counts
          public static let explanation = L10n.tr("Map", "map.filters.hops.explanation", fallback: "Hops are the repeaters between you and the node; 0 means heard directly. Nodes with an unknown hop count are hidden while this filter is on.")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Section header for the hop-count range
          public static let header = L10n.tr("Map", "map.filters.hops.header", fallback: "Hops")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Preset for an upper hop bound. %d is the hop count
          public static func upTo(_ p1: Int) -> String {
            return L10n.tr("Map", "map.filters.hops.upTo", p1, fallback: "≤ %d")
          }
          public enum Chip {
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a lower bound only. %d is the hop count
            public static func atLeast(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.chip.atLeast", p1, fallback: "Hops ≥ %d")
            }
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for an upper bound only. %d is the hop count
            public static func atMost(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.chip.atMost", p1, fallback: "Hops ≤ %d")
            }
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a bounded range. %1$d is the minimum, %2$d the maximum
            public static func between(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.chip.between", p1, p2, fallback: "Hops %1$d–%2$d")
            }
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for the direct-only range
            public static let direct = L10n.tr("Map", "map.filters.hops.chip.direct", fallback: "Direct only")
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a single hop count. %d is the hop count
            public static func exactly(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.chip.exactly", p1, fallback: "Hops = %d")
            }
          }
          public enum Summary {
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer when no hop filter is set
            public static let any = L10n.tr("Map", "map.filters.hops.summary.any", fallback: "Showing nodes at any hop count.")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a lower bound only. %d is the hop count
            public static func atLeast(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.summary.atLeast", p1, fallback: "Showing nodes with a hop count of at least %d.")
            }
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for an upper bound only. %d is the hop count
            public static func atMost(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.summary.atMost", p1, fallback: "Showing nodes with a hop count of at most %d.")
            }
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a bounded range. %1$d is the minimum, %2$d the maximum
            public static func between(_ p1: Int, _ p2: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.summary.between", p1, p2, fallback: "Showing nodes with a hop count from %1$d to %2$d.")
            }
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for the direct-only range
            public static let direct = L10n.tr("Map", "map.filters.hops.summary.direct", fallback: "Showing only nodes heard directly, without a repeater.")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a single hop count. %d is the hop count
            public static func exactly(_ p1: Int) -> String {
              return L10n.tr("Map", "map.filters.hops.summary.exactly", p1, fallback: "Showing nodes with a hop count of exactly %d.")
            }
          }
        }
        public enum LastHeard {
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Preset that disables the last-heard filter
          public static let anyTime = L10n.tr("Map", "map.filters.lastHeard.anyTime", fallback: "Any Time")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer explaining where last-heard time comes from
          public static let explanation = L10n.tr("Map", "map.filters.lastHeard.explanation", fallback: "Based on adverts, messages, and pings received from each node. Nodes never heard are hidden while this filter is on.")
          /// Location: MapAdvancedFiltersSheet.swift - Purpose: Section header for the last-heard time range
          public static let header = L10n.tr("Map", "map.filters.lastHeard.header", fallback: "Last Heard")
          public enum Chip {
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a bounded range. First %@ is the minimum age, second the maximum age
            public static func between(_ p1: Any, _ p2: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.chip.between", String(describing: p1), String(describing: p2), fallback: "Heard %1$@–%2$@ ago")
            }
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a minimum-age-only range. %@ is a duration
            public static func olderThan(_ p1: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.chip.olderThan", String(describing: p1), fallback: "Heard ≥ %@ ago")
            }
            /// Location: MapActiveFiltersBar.swift - Purpose: Chip for a maximum-age-only range. %@ is a duration, e.g. "2h"
            public static func within(_ p1: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.chip.within", String(describing: p1), fallback: "Heard ≤ %@ ago")
            }
          }
          public enum Summary {
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer when no last-heard filter is set
            public static let any = L10n.tr("Map", "map.filters.lastHeard.summary.any", fallback: "Showing nodes no matter when they were last heard.")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a bounded range. First %@ is the minimum age, second the maximum age
            public static func between(_ p1: Any, _ p2: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.summary.between", String(describing: p1), String(describing: p2), fallback: "Showing nodes last heard between %1$@ and %2$@ ago.")
            }
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a minimum-age-only range. %@ is a duration
            public static func olderThan(_ p1: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.summary.olderThan", String(describing: p1), fallback: "Showing nodes last heard at least %@ ago.")
            }
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Footer for a maximum-age-only range. %@ is a duration, e.g. "2h"
            public static func within(_ p1: Any) -> String {
              return L10n.tr("Map", "map.filters.lastHeard.summary.within", String(describing: p1), fallback: "Showing nodes last heard within the last %@.")
            }
          }
          public enum Unit {
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Unit menu option
            public static let days = L10n.tr("Map", "map.filters.lastHeard.unit.days", fallback: "Days")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Unit menu option
            public static let hours = L10n.tr("Map", "map.filters.lastHeard.unit.hours", fallback: "Hours")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Accessibility label for a unit menu
            public static let label = L10n.tr("Map", "map.filters.lastHeard.unit.label", fallback: "Unit")
            /// Location: MapAdvancedFiltersSheet.swift - Purpose: Unit menu option
            public static let minutes = L10n.tr("Map", "map.filters.lastHeard.unit.minutes", fallback: "Minutes")
          }
        }
      }
      public enum NodeKind {
        /// Location: MapView.swift ContactDetailSheet - Purpose: Display name for chat contact type
        public static let chatContact = L10n.tr("Map", "map.nodeKind.chatContact", fallback: "Chat Contact")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Display name for repeater type
        public static let repeater = L10n.tr("Map", "map.nodeKind.repeater", fallback: "Repeater")
        /// Location: MapView.swift ContactDetailSheet - Purpose: Display name for room type
        public static let room = L10n.tr("Map", "map.nodeKind.room", fallback: "Room")
        /// Sensor
        public static let sensor = L10n.tr("Map", "map.nodeKind.sensor", fallback: "Sensor")
      }
      public enum OfflineBadge {
        /// Label shown on map when device has no internet connection
        public static let label = L10n.tr("Map", "map.offlineBadge.label", fallback: "Offline")
      }
      public enum Outlier {
        /// Location: MapOutlierExclusionPill.swift - Purpose: Accessibility label for dismissing the outlier exclusion pill
        public static let dismiss = L10n.tr("Map", "map.outlier.dismiss", fallback: "Dismiss")
        /// Location: MapOutlierExclusionPill.swift - Purpose: Count of distant pins excluded from auto-zoom (pluralized via Map.stringsdict)
        public static func excluded(_ p1: Int) -> String {
          return L10n.tr("Map", "map.outlier.excluded", p1, fallback: "%d distant pins excluded")
        }
        /// Location: MapOutlierExclusionPill.swift - Purpose: Action label to expand map bounds to include excluded pins
        public static let showAll = L10n.tr("Map", "map.outlier.showAll", fallback: "Show All")
        /// Location: MapOutlierExclusionPill.swift - Purpose: Accessibility hint for the Show All action
        public static let showAllHint = L10n.tr("Map", "map.outlier.showAllHint", fallback: "Zooms out to include all pins")
      }
      public enum Pin {
        public enum Accessibility {
          /// Location: DiscoveredNodeCalloutContent.swift - Purpose: Accessibility label for discovered pins
          public static let discovered = L10n.tr("Map", "map.pin.accessibility.discovered", fallback: "Discovered, not on node list")
        }
      }
      public enum Preview {
        /// Location: MapPreviewFragmentView.swift - Purpose: Accessibility hint for tapping the chat map-location thumbnail
        public static let accessibilityHint = L10n.tr("Map", "map.preview.accessibilityHint", fallback: "Opens this location on the map")
        /// Location: MapPreviewFragmentView.swift - Purpose: Accessibility label for the chat map-location thumbnail
        public static let accessibilityLabel = L10n.tr("Map", "map.preview.accessibilityLabel", fallback: "Map location preview")
        public enum RetryButton {
          /// Location: MapPreviewFragmentView.swift - Purpose: Accessibility label for the retry control shown on the failed-thumbnail fallback
          public static let accessibilityLabel = L10n.tr("Map", "map.preview.retryButton.accessibilityLabel", fallback: "Retry loading map thumbnail")
        }
      }
      public enum Style {
        /// Location: LayersMenu.swift - Purpose: Accessibility label for map style menu
        public static let accessibilityLabel = L10n.tr("Map", "map.style.accessibilityLabel", fallback: "Map style")
        /// Location: LayersMenu.swift - Purpose: Hint when no offline pack covers viewport
        public static let noOfflineCoverage = L10n.tr("Map", "map.style.noOfflineCoverage", fallback: "No offline map covers this area")
        /// Location: LayersMenu.swift - Purpose: Hint when style requires network
        public static let requiresNetwork = L10n.tr("Map", "map.style.requiresNetwork", fallback: "Requires network connection")
        /// Location: MapStyleSelection.swift - Purpose: Satellite map style option
        public static let satellite = L10n.tr("Map", "map.style.satellite", fallback: "Satellite")
        /// Location: MapStyleSelection.swift - Purpose: Standard map style option
        public static let standard = L10n.tr("Map", "map.style.standard", fallback: "Standard")
        /// Location: MapStyleSelection.swift - Purpose: Topo map style option
        public static let topo = L10n.tr("Map", "map.style.topo", fallback: "Topography")
      }
    }
  }
  public enum Onboarding {
    /// Location: RegionStepView.swift and PresetStepView.swift - Finishes onboarding without saving a place or writing the radio
    public static let skipForNow = L10n.tr("Onboarding", "skipForNow", fallback: "Skip for now")
    public enum DeviceScan {
      /// Location: DeviceScanView.swift - Button to add a new device
      public static let addDevice = L10n.tr("Onboarding", "deviceScan.addDevice", fallback: "Add Device")
      /// Location: DeviceScanView.swift - Message shown when device is already paired
      public static let alreadyPaired = L10n.tr("Onboarding", "deviceScan.alreadyPaired", fallback: "Your device is already paired")
      /// Location: DeviceScanView.swift - Button to connect simulator (debug)
      public static let connectSimulator = L10n.tr("Onboarding", "deviceScan.connectSimulator", fallback: "Connect Simulator")
      /// Location: DeviceScanView.swift - Button to connect via WiFi
      public static let connectViaWifi = L10n.tr("Onboarding", "deviceScan.connectViaWifi", fallback: "Connect via WiFi")
      /// Location: DeviceScanView.swift - Button to continue after pairing
      public static let `continue` = L10n.tr("Onboarding", "deviceScan.continue", fallback: "Continue")
      /// Location: DeviceScanView.swift - Button to continue in demo mode
      public static let continueDemo = L10n.tr("Onboarding", "deviceScan.continueDemo", fallback: "Continue in Demo Mode")
      /// Location: DeviceScanView.swift - Button for troubleshooting
      public static let deviceNotAppearing = L10n.tr("Onboarding", "deviceScan.deviceNotAppearing", fallback: "Help")
      /// Location: DeviceScanView.swift - "I don't have a device yet" tertiary
      public static let noDeviceYet = L10n.tr("Onboarding", "deviceScan.noDeviceYet", fallback: "I don't have a device yet")
      /// Location: DeviceScanView.swift - Subtitle while bond-loss recovery is re-pairing
      public static let rePairingSubtitle = L10n.tr("Onboarding", "deviceScan.rePairingSubtitle", fallback: "Power your radio on and disconnect it from all other apps and devices.")
      /// Location: DeviceScanView.swift - Button to retry connection after other-app conflict
      public static let retryConnection = L10n.tr("Onboarding", "deviceScan.retryConnection", fallback: "Retry Connection")
      /// Location: DeviceScanView.swift - Subtitle with pairing instructions
      public static let subtitle = L10n.tr("Onboarding", "deviceScan.subtitle", fallback: "Power your radio on, disconnect it from all other apps and devices, then tap Add Device.")
      /// Location: DeviceScanView.swift - Screen title for device pairing
      public static let title = L10n.tr("Onboarding", "deviceScan.title", fallback: "Pair your device")
      public enum DemoModeAlert {
        /// Location: DeviceScanView.swift - Alert message for demo mode
        public static let message = L10n.tr("Onboarding", "deviceScan.demoModeAlert.message", fallback: "You can now continue without a device. Toggle demo mode in Settings anytime.")
        /// Location: DeviceScanView.swift - Alert title when demo mode is unlocked
        public static let title = L10n.tr("Onboarding", "deviceScan.demoModeAlert.title", fallback: "Demo Mode Unlocked")
      }
      public enum Error {
        /// Location: ConnectionUIState.presentPairingFailure(_:) - Pairing failure alert messages
        public static let authenticationFailed = L10n.tr("Onboarding", "deviceScan.error.authenticationFailed", fallback: "The saved pairing with this radio stopped working. Tap Remove and Try Again to re-pair in the app; the radio may show a new pairing code. If this keeps happening, do a full erase and reflash the firmware on a computer at https://flasher.meshcore.io. Corrupted flash on the radio can cause this.")
        /// Location: ConnectionUIState.presentPairingFailure(_:) - macOS copy; app cannot forget the OS Bluetooth bond
        public static let authenticationFailedMac = L10n.tr("Onboarding", "deviceScan.error.authenticationFailedMac", fallback: "The saved pairing with this radio stopped working. In System Settings, forget this radio under Bluetooth, then tap Remove and Try Again. If this keeps happening, do a full erase and reflash the firmware on a computer at https://flasher.meshcore.io. Corrupted flash on the radio can cause this.")
        /// Couldn't connect to the device. Try again, or remove it if the problem continues.
        public static let connectionFailed = L10n.tr("Onboarding", "deviceScan.error.connectionFailed", fallback: "Couldn't connect to the device. Try again, or remove it if the problem continues.")
        /// The PIN wasn't accepted. Check the PIN shown on your device, then try again. iOS will ask you to confirm removing the failed pairing first.
        public static let pinRejected = L10n.tr("Onboarding", "deviceScan.error.pinRejected", fallback: "The PIN wasn't accepted. Check the PIN shown on your device, then try again. iOS will ask you to confirm removing the failed pairing first.")
        /// Location: ConnectionUIState.presentFreshPairingFailure(_:) - macOS copy; app cannot forget the OS Bluetooth bond
        public static let pinRejectedMac = L10n.tr("Onboarding", "deviceScan.error.pinRejectedMac", fallback: "The PIN wasn't accepted. In System Settings, forget this radio under Bluetooth, then try again.")
      }
    }
    public enum DeviceScanner {
      /// Location: DeviceScannerSheet.swift - Empty state shown while scanning for devices
      public static let scanning = L10n.tr("Onboarding", "deviceScanner.scanning", fallback: "Scanning for devices…")
      /// Location: DeviceScannerSheet.swift - Navigation title for the macOS BLE scanner
      public static let title = L10n.tr("Onboarding", "deviceScanner.title", fallback: "Select Device")
      /// Location: DeviceScannerSheet.swift - Placeholder name for peripherals with no advertised name
      public static let unknownDevice = L10n.tr("Onboarding", "deviceScanner.unknownDevice", fallback: "Unknown Device")
      public enum BluetoothOff {
        /// Location: DeviceScannerSheet.swift - Guidance shown when Bluetooth is powered off on the macOS scanner
        public static let message = L10n.tr("Onboarding", "deviceScanner.bluetoothOff.message", fallback: "Turn on Bluetooth to scan for nearby devices.")
        /// Location: DeviceScannerSheet.swift - Title shown when Bluetooth is powered off on the macOS scanner
        public static let title = L10n.tr("Onboarding", "deviceScanner.bluetoothOff.title", fallback: "Bluetooth Is Off")
      }
      public enum BluetoothUnauthorized {
        /// Location: DeviceScannerSheet.swift - Guidance shown when the app is not authorized to use Bluetooth
        public static let message = L10n.tr("Onboarding", "deviceScanner.bluetoothUnauthorized.message", fallback: "Allow Bluetooth access in Settings to scan for nearby devices.")
        /// Location: DeviceScannerSheet.swift - Title shown when the app is not authorized to use Bluetooth
        public static let title = L10n.tr("Onboarding", "deviceScanner.bluetoothUnauthorized.title", fallback: "Bluetooth Access Needed")
      }
    }
    public enum MeshAnimation {
      /// Location: MeshAnimationView.swift - Accessibility label for mesh visualization
      public static let accessibilityLabel = L10n.tr("Onboarding", "meshAnimation.accessibilityLabel", fallback: "Mesh network visualization")
    }
    public enum NoDevice {
      public enum Sheet {
        /// Location: NoDeviceSheet.swift - Sheet body
        public static let body = L10n.tr("Onboarding", "noDevice.sheet.body", fallback: "You'll need a paired radio to send and receive messages. Explore the app for now and pair anytime from Settings.")
        /// Location: NoDeviceSheet.swift - Secondary CTA
        public static let cancel = L10n.tr("Onboarding", "noDevice.sheet.cancel", fallback: "Cancel")
        /// Location: NoDeviceSheet.swift - Primary CTA
        public static let confirm = L10n.tr("Onboarding", "noDevice.sheet.confirm", fallback: "Continue")
        /// Location: NoDeviceSheet.swift - Sheet title
        public static let title = L10n.tr("Onboarding", "noDevice.sheet.title", fallback: "Take a look around")
      }
    }
    public enum Permissions {
      /// Location: PermissionsView.swift - Button to proceed to next step
      public static let `continue` = L10n.tr("Onboarding", "permissions.continue", fallback: "Continue")
      /// Location: PermissionsView.swift - Button to open system settings
      public static let openSettings = L10n.tr("Onboarding", "permissions.openSettings", fallback: "Settings")
      /// Location: PermissionsView.swift - Badge shown for optional permissions
      public static let `optional` = L10n.tr("Onboarding", "permissions.optional", fallback: "Optional")
      /// Location: PermissionsView.swift - Button to begin a permission request
      public static let request = L10n.tr("Onboarding", "permissions.request", fallback: "Continue")
      /// Location: PermissionsView.swift - Subtitle encouraging notification permission
      public static let subtitle = L10n.tr("Onboarding", "permissions.subtitle", fallback: "Both optional. You can change your mind in Settings anytime.")
      /// Location: PermissionsView.swift - Screen title for permissions
      public static let title = L10n.tr("Onboarding", "permissions.title", fallback: "A couple of permissions")
      public enum Location {
        /// Location: PermissionsView.swift - Permission card description for location
        public static let description = L10n.tr("Onboarding", "permissions.location.description", fallback: "Suggest local radio presets, show your position on the map, and sort contacts by distance.")
        /// Location: PermissionsView.swift - Permission card title for location
        public static let title = L10n.tr("Onboarding", "permissions.location.title", fallback: "Location")
      }
      public enum LocationAlert {
        /// Location: PermissionsView.swift - Alert message explaining denied location permission
        public static let message = L10n.tr("Onboarding", "permissions.locationAlert.message", fallback: "Location permission was previously denied. Please enable it in Settings to share your location with mesh contacts.")
        /// Location: PermissionsView.swift - Alert button to open settings
        public static let openSettings = L10n.tr("Onboarding", "permissions.locationAlert.openSettings", fallback: "Open Settings")
        /// Location: PermissionsView.swift - Alert title for location permission
        public static let title = L10n.tr("Onboarding", "permissions.locationAlert.title", fallback: "Location Permission")
      }
      public enum Notifications {
        /// Location: PermissionsView.swift - Permission card description for notifications
        public static let description = L10n.tr("Onboarding", "permissions.notifications.description", fallback: "Get alerts for new messages and low battery, even when the app is closed.")
        /// Location: PermissionsView.swift - Permission card title for notifications
        public static let title = L10n.tr("Onboarding", "permissions.notifications.title", fallback: "Notifications")
      }
    }
    public enum Preset {
      /// Location: PresetStepView.swift - Generic Continue label used when no preset is selected
      public static let `continue` = L10n.tr("Onboarding", "preset.continue", fallback: "Continue")
      /// Location: PresetStepView.swift - Footer help line pointing users to the MeshCore Discord
      public static let discordHelp = L10n.tr("Onboarding", "preset.discordHelp", fallback: "Not sure which preset to pick? Join the official MeshCore Discord and ask! [https://meshcore.gg](https://meshcore.gg)")
      /// Location: PresetStepView.swift - Title
      public static let title = L10n.tr("Onboarding", "preset.title", fallback: "Pick a preset")
      /// Location: PresetStepView.swift - Apply CTA "Use %@"
      public static func use(_ p1: Any) -> String {
        return L10n.tr("Onboarding", "preset.use", String(describing: p1), fallback: "Use %@")
      }
      public enum Error {
        /// Location: PresetStepView.apply(id:) - Error shown when user taps Apply before services finished wiring
        public static let notConnected = L10n.tr("Onboarding", "preset.error.notConnected", fallback: "Connect to your device to apply this preset.")
      }
      public enum Row {
        /// Location: PresetStepView.swift - VoiceOver hint for tapping a preset card
        public static let accessibilityHint = L10n.tr("Onboarding", "preset.row.accessibilityHint", fallback: "Selects this preset.")
      }
      public enum Subtitle {
        /// Location: PresetStepView.swift - Subtitle for empty-region fallback
        public static let locale = L10n.tr("Onboarding", "preset.subtitle.locale", fallback: "Pick a preset for your radio.")
        /// Location: PresetStepView.swift - Subtitle listing presets for the selected place
        public static func recommended(_ p1: Any) -> String {
          return L10n.tr("Onboarding", "preset.subtitle.recommended", String(describing: p1), fallback: "Presets for %@")
        }
      }
    }
    public enum Region {
      /// Location: RegionStepView.swift - "Choose another" link
      public static let chooseAnother = L10n.tr("Onboarding", "region.chooseAnother", fallback: "Choose another")
      /// Location: RegionPickerView.swift - Continue CTA in manual picker
      public static let `continue` = L10n.tr("Onboarding", "region.continue", fallback: "Continue")
      /// Location: RegionPickerView.swift - Country picker label
      public static let country = L10n.tr("Onboarding", "region.country", fallback: "Country")
      /// Location: RegionPickerView.swift - Province picker label (Canada)
      public static let province = L10n.tr("Onboarding", "region.province", fallback: "Province")
      /// Location: RegionStepView.swift - "Finding your region…"
      public static let resolving = L10n.tr("Onboarding", "region.resolving", fallback: "Finding your region…")
      /// Location: RegionPickerView.swift - State picker label (US, AU)
      public static let state = L10n.tr("Onboarding", "region.state", fallback: "State")
      /// Location: RegionStepView.swift - Subtitle for the region step
      public static let subtitle = L10n.tr("Onboarding", "region.subtitle", fallback: "We'll show presets that work in your area.")
      /// Location: RegionStepView.swift - Title (both states)
      public static let title = L10n.tr("Onboarding", "region.title", fallback: "Choose your region")
      /// Location: RegionStepView.swift - "Use my location" link in manual state
      public static let useMyLocation = L10n.tr("Onboarding", "region.useMyLocation", fallback: "Use my location")
      /// Location: RegionStepView.swift - Primary CTA in detected state
      public static let useThisRegion = L10n.tr("Onboarding", "region.useThisRegion", fallback: "Use this region")
      public enum Detected {
        /// Location: RegionStepView.swift - Caption "From your location"
        public static let source = L10n.tr("Onboarding", "region.detected.source", fallback: "From your location")
        /// Location: RegionStepView.swift - "Detected" tag
        public static let tag = L10n.tr("Onboarding", "region.detected.tag", fallback: "Detected")
      }
      public enum UseMyLocation {
        /// Location: RegionStepView.swift - Error shown when user-initiated retry of "Use my location" cannot resolve a region
        public static let failure = L10n.tr("Onboarding", "region.useMyLocation.failure", fallback: "Location lookup didn't return a region. Pick manually below.")
      }
    }
    public enum Troubleshooting {
      /// Location: DeviceScanView.swift - Navigation title for troubleshooting sheet
      public static let title = L10n.tr("Onboarding", "troubleshooting.title", fallback: "Troubleshooting")
      public enum BasicChecks {
        /// Location: DeviceScanView.swift - Section header for basic checks
        public static let header = L10n.tr("Onboarding", "troubleshooting.basicChecks.header", fallback: "Basic Checks")
        /// Location: DeviceScanView.swift - Check to move device closer
        public static let moveCloser = L10n.tr("Onboarding", "troubleshooting.basicChecks.moveCloser", fallback: "Move the device closer to your phone")
        /// Location: TroubleshootingSheet.swift - Check that radio isn't connected elsewhere
        public static let notConnectedElsewhere = L10n.tr("Onboarding", "troubleshooting.basicChecks.notConnectedElsewhere", fallback: "Make sure your radio isn't connected to another phone or app")
        /// Location: DeviceScanView.swift - Check to ensure device is powered on
        public static let powerOn = L10n.tr("Onboarding", "troubleshooting.basicChecks.powerOn", fallback: "Make sure your device is powered on")
        /// Location: DeviceScanView.swift - Check to restart the device
        public static let restart = L10n.tr("Onboarding", "troubleshooting.basicChecks.restart", fallback: "Restart the MeshCore device")
      }
      public enum FactoryReset {
        /// Location: DeviceScanView.swift - Button to clear previous pairing
        public static let clearPairing = L10n.tr("Onboarding", "troubleshooting.factoryReset.clearPairing", fallback: "Clear Previous Pairing")
        /// Location: DeviceScanView.swift - Additional explanation about removal confirmation
        public static let confirmationNote = L10n.tr("Onboarding", "troubleshooting.factoryReset.confirmationNote", fallback: "Tapping below will ask you to confirm removing the old pairing. This is normal — it allows your reset device to appear again.")
        /// Location: DeviceScanView.swift - Explanation about stale pairings
        public static let explanation = L10n.tr("Onboarding", "troubleshooting.factoryReset.explanation", fallback: "If you factory-reset your MeshCore device, iOS may still have the old pairing stored. Clearing this in system Settings allows the device to appear again.")
        /// Location: DeviceScanView.swift - Section header for factory reset help
        public static let header = L10n.tr("Onboarding", "troubleshooting.factoryReset.header", fallback: "Factory Reset Device?")
        /// Location: DeviceScanView.swift - Footer when no pairings found
        public static let noPairings = L10n.tr("Onboarding", "troubleshooting.factoryReset.noPairings", fallback: "No previous pairings found.")
        /// Location: DeviceScanView.swift - Footer showing pairing count - uses stringsdict
        public static func pairingsFound(_ p1: Int) -> String {
          return L10n.tr("Onboarding", "troubleshooting.factoryReset.pairingsFound", p1, fallback: "Found %d previous pairing(s).")
        }
      }
      public enum StillNotAppearing {
        /// Location: TroubleshootingSheet.swift - Body text explaining backup and reflash steps
        public static let body = L10n.tr("Onboarding", "troubleshooting.stillNotAppearing.body", fallback: "If you've tried everything above, back up your radio's configuration in Liam Cottle's MeshCore app, then erase and reflash it on your computer at https://flasher.meshcore.io")
        /// Location: TroubleshootingSheet.swift - Section header for last-resort flashing steps
        public static let header = L10n.tr("Onboarding", "troubleshooting.stillNotAppearing.header", fallback: "Still Not Appearing?")
      }
      public enum SystemSettings {
        /// Location: DeviceScanView.swift - Section header for system settings info
        public static let header = L10n.tr("Onboarding", "troubleshooting.systemSettings.header", fallback: "System Settings")
        /// Location: DeviceScanView.swift - Info about managing accessories
        public static let manageAccessories = L10n.tr("Onboarding", "troubleshooting.systemSettings.manageAccessories", fallback: "You can also manage Bluetooth accessories in:")
        /// Location: TroubleshootingSheet.swift - Button that opens iOS Settings
        public static let openSettings = L10n.tr("Onboarding", "troubleshooting.systemSettings.openSettings", fallback: "Open Settings")
        /// Location: DeviceScanView.swift - Path to accessories in settings
        public static let path = L10n.tr("Onboarding", "troubleshooting.systemSettings.path", fallback: "Settings → Privacy & Security → Accessories")
      }
    }
    public enum Welcome {
      /// Location: WelcomeView.swift - Button to proceed to next onboarding step
      public static let getStarted = L10n.tr("Onboarding", "welcome.getStarted", fallback: "Get Started")
      /// Location: WelcomeView.swift - Subtitle describing the app
      public static let subtitle = L10n.tr("Onboarding", "welcome.subtitle", fallback: "Send messages through a community built network, even without internet.")
      /// Location: WelcomeView.swift - App title displayed on welcome screen
      public static let title = L10n.tr("Onboarding", "welcome.title", fallback: "DigitainoMesh")
      public enum Fork {
        /// Location: WelcomeView.swift - Attribution line naming the upstream project
        public static let attribution = L10n.tr("Onboarding", "welcome.fork.attribution", fallback: "An unofficial fork of MeshCore One by Avi0n")
        /// Location: WelcomeView.swift - Feedback hint shown outside TestFlight
        public static let feedbackEmail = L10n.tr("Onboarding", "welcome.fork.feedbackEmail", fallback: "Feedback: mesh@digitaino.com")
        /// Location: WelcomeView.swift - Feedback hint shown in TestFlight beta builds
        public static let feedbackTestFlight = L10n.tr("Onboarding", "welcome.fork.feedbackTestFlight", fallback: "Send feedback via TestFlight or email mesh@digitaino.com")
        /// Location: WelcomeView.swift - Link label for the fork's GitHub repository
        public static let github = L10n.tr("Onboarding", "welcome.fork.github", fallback: "GitHub")
      }
    }
    public enum WifiConnection {
      /// Location: WiFiConnectionSheet.swift - Button to initiate connection
      public static let connect = L10n.tr("Onboarding", "wifiConnection.connect", fallback: "Connect")
      /// Location: WiFiConnectionSheet.swift - Button label while connecting
      public static let connecting = L10n.tr("Onboarding", "wifiConnection.connecting", fallback: "Connecting...")
      /// Location: WiFiConnectionSheet.swift - Navigation title
      public static let title = L10n.tr("Onboarding", "wifiConnection.title", fallback: "Connect via WiFi")
      public enum ConnectionDetails {
        /// Location: WiFiConnectionSheet.swift - Footer explaining connection details
        public static let footer = L10n.tr("Onboarding", "wifiConnection.connectionDetails.footer", fallback: "Enter your MeshCore device's hostname or IP address. The default port is 5000.")
        /// Location: WiFiConnectionSheet.swift - Section header for connection details
        public static let header = L10n.tr("Onboarding", "wifiConnection.connectionDetails.header", fallback: "Connection Details")
      }
      public enum Error {
        /// Location: WiFiConnectionSheet.swift - Error message for invalid port
        public static let invalidPort = L10n.tr("Onboarding", "wifiConnection.error.invalidPort", fallback: "Invalid port number")
      }
      public enum IpAddress {
        /// Location: WiFiConnectionSheet.swift - Accessibility label for clear hostname or IP button
        public static let clearAccessibility = L10n.tr("Onboarding", "wifiConnection.ipAddress.clearAccessibility", fallback: "Clear hostname or IP")
        /// Location: WiFiConnectionSheet.swift - Placeholder for hostname or IP address field
        public static let placeholder = L10n.tr("Onboarding", "wifiConnection.ipAddress.placeholder", fallback: "Hostname or IP")
      }
      public enum Port {
        /// Location: WiFiConnectionSheet.swift - Accessibility label for clear port button
        public static let clearAccessibility = L10n.tr("Onboarding", "wifiConnection.port.clearAccessibility", fallback: "Clear port")
        /// Location: WiFiConnectionSheet.swift - Placeholder for port field
        public static let placeholder = L10n.tr("Onboarding", "wifiConnection.port.placeholder", fallback: "Port")
      }
    }
  }
  public enum RemoteNodes {
    public enum RemoteNodes {
      /// Location: Multiple files - Cancel button
      public static let cancel = L10n.tr("RemoteNodes", "remoteNodes.cancel", fallback: "Cancel")
      /// Location: Multiple files - Done button
      public static let done = L10n.tr("RemoteNodes", "remoteNodes.done", fallback: "Done")
      /// Location: Multiple files - Name label
      public static let name = L10n.tr("RemoteNodes", "remoteNodes.name", fallback: "Name")
      public enum Auth {
        /// Location: NodeAuthenticationSheet.swift - Authentication section header
        public static let authentication = L10n.tr("RemoteNodes", "remoteNodes.auth.authentication", fallback: "Authentication")
        /// Location: NodeAuthenticationSheet.swift - Cancel button
        public static let cancel = L10n.tr("RemoteNodes", "remoteNodes.auth.cancel", fallback: "Cancel")
        /// Location: NodeAuthenticationSheet.swift - Connect button
        public static let connect = L10n.tr("RemoteNodes", "remoteNodes.auth.connect", fallback: "Connect")
        /// Location: NodeAuthenticationSheet.swift - Error accessibility label prefix
        public static func errorPrefix(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.auth.errorPrefix", String(describing: p1), fallback: "Error: %@")
        }
        /// Footer when this sign-in will clear the saved route and use flood
        public static let floodFooter = L10n.tr("RemoteNodes", "remoteNodes.auth.floodFooter", fallback: "This sign-in clears the saved route and uses flood. Flood routing is slower and uses more network airtime. A new route is learned if sign-in succeeds.")
        /// Footer after this sign-in has cleared the saved route
        public static let floodFooterCleared = L10n.tr("RemoteNodes", "remoteNodes.auth.floodFooterCleared", fallback: "The saved route is cleared. Sign-in is using flood. A new route is learned if sign-in succeeds.")
        /// No reply over the known route. Retrying with flood routing.
        public static let floodRetryStatus = L10n.tr("RemoteNodes", "remoteNodes.auth.floodRetryStatus", fallback: "No reply over the known route. Retrying with flood routing.")
        /// Location: NodeAuthenticationSheet.swift - Flood routing toggle
        public static let floodRouting = L10n.tr("RemoteNodes", "remoteNodes.auth.floodRouting", fallback: "Flood Routing")
        /// Location: NodeAuthenticationSheet.swift - Navigation title for room authentication
        public static let joinRoom = L10n.tr("RemoteNodes", "remoteNodes.auth.joinRoom", fallback: "Join Room")
        /// Location: NodeAuthenticationSheet.swift - Navigation title for repeater management
        public static let management = L10n.tr("RemoteNodes", "remoteNodes.auth.management", fallback: "Management")
        /// Location: NodeAuthenticationSheet.swift - Name label
        public static let name = L10n.tr("RemoteNodes", "remoteNodes.auth.name", fallback: "Name")
        /// Location: NodeAuthenticationSheet.swift - Node details section header
        public static let nodeDetails = L10n.tr("RemoteNodes", "remoteNodes.auth.nodeDetails", fallback: "Node Details")
        /// Location: NodeAuthenticationSheet.swift - Error shown when authentication times out without a reply
        public static let noReply = L10n.tr("RemoteNodes", "remoteNodes.auth.noReply", fallback: "No reply. Check the password, or the node may be out of range.")
        /// Location: NodeAuthenticationSheet.swift - Path section footer when no route is set
        public static let noRouteFooter = L10n.tr("RemoteNodes", "remoteNodes.auth.noRouteFooter", fallback: "No known route to this node. The network will find a path automatically.")
        /// Location: NodeAuthenticationSheet.swift - Label when no route is set
        public static let noRouteSet = L10n.tr("RemoteNodes", "remoteNodes.auth.noRouteSet", fallback: "No route set")
        /// Location: NodeAuthenticationSheet.swift - Password field placeholder
        public static let password = L10n.tr("RemoteNodes", "remoteNodes.auth.password", fallback: "Password")
        /// Location: NodeAuthenticationSheet.swift - Password too long warning for repeaters
        public static func passwordTooLongRepeaters(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.auth.passwordTooLongRepeaters", p1, fallback: "MeshCore repeaters only accept passwords up to %d characters. Extra characters will be ignored.")
        }
        /// Location: NodeAuthenticationSheet.swift - Password too long warning for rooms
        public static func passwordTooLongRooms(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.auth.passwordTooLongRooms", p1, fallback: "MeshCore rooms only accept passwords up to %d characters. Extra characters will be ignored.")
        }
        /// Location: NodeAuthenticationSheet.swift - Path section header
        public static let path = L10n.tr("RemoteNodes", "remoteNodes.auth.path", fallback: "Path")
        /// Footer when a timeout clears the route and retries by flood
        public static let pathFooter = L10n.tr("RemoteNodes", "remoteNodes.auth.pathFooter", fallback: "If there is no reply, the route is cleared and sign-in tries once by flood.")
        /// Footer when a timeout stops and leaves the route
        public static let pathFooterKept = L10n.tr("RemoteNodes", "remoteNodes.auth.pathFooterKept", fallback: "If there is no reply, sign-in stops and the route stays.")
        /// Location: NodeAuthenticationSheet.swift - Path hop whose repeater is not known
        public static let pathHopUnknown = L10n.tr("RemoteNodes", "remoteNodes.auth.pathHopUnknown", fallback: "<unknown>")
        /// Location: NodeAuthenticationSheet.swift - Remember password toggle
        public static let rememberPassword = L10n.tr("RemoteNodes", "remoteNodes.auth.rememberPassword", fallback: "Remember Password")
        /// Location: NodeAuthenticationSheet.swift - Countdown text showing seconds remaining
        public static func secondsRemaining(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.auth.secondsRemaining", p1, fallback: "Up to %d seconds remaining")
        }
        /// Location: NodeAuthenticationSheet.swift - Accessibility announcement for countdown
        public static func secondsRemainingAnnouncement(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.auth.secondsRemainingAnnouncement", p1, fallback: "%d seconds remaining")
        }
        /// Location: NodeAuthenticationSheet.swift - Type label
        public static let type = L10n.tr("RemoteNodes", "remoteNodes.auth.type", fallback: "Type")
        /// Location: NodeAuthenticationSheet.swift - Repeater type value
        public static let typeRepeater = L10n.tr("RemoteNodes", "remoteNodes.auth.typeRepeater", fallback: "Repeater")
        /// Location: NodeAuthenticationSheet.swift - Room type value
        public static let typeRoom = L10n.tr("RemoteNodes", "remoteNodes.auth.typeRoom", fallback: "Room")
        /// Sensor
        public static let typeSensor = L10n.tr("RemoteNodes", "remoteNodes.auth.typeSensor", fallback: "Sensor")
        /// Location: NodeAuthenticationSheet.swift - Status shown while waiting for the radio to accept a login request
        public static let waitingForRadio = L10n.tr("RemoteNodes", "remoteNodes.auth.waitingForRadio", fallback: "Waiting for the radio…")
      }
      public enum History {
        /// Location: NodeStatusHistoryView.swift - Time range picker
        public static let all = L10n.tr("RemoteNodes", "remoteNodes.history.all", fallback: "All")
        /// Location: NodeStatusHistoryView.swift - Battery chart title
        public static let battery = L10n.tr("RemoteNodes", "remoteNodes.history.battery", fallback: "Battery")
        /// Location: NodeStatusHistoryView.swift - Empty state message
        public static let checkBack = L10n.tr("RemoteNodes", "remoteNodes.history.checkBack", fallback: "A snapshot is recorded at most every 15 minutes. Check back after your next visit to see trends.")
        /// Location: RadioMetricCharts.swift - Direct packet series legend
        public static let direct = L10n.tr("RemoteNodes", "remoteNodes.history.direct", fallback: "Direct")
        /// Location: RadioMetricCharts.swift - Duplicates chart title, under the Packets group header
        public static let duplicates = L10n.tr("RemoteNodes", "remoteNodes.history.duplicates", fallback: "Duplicates")
        /// Location: RadioMetricCharts.swift - Flood packet series legend
        public static let flood = L10n.tr("RemoteNodes", "remoteNodes.history.flood", fallback: "Flood")
        /// Location: LocationHistorySection.swift - Purpose: Header for the location report list beneath the map preview
        public static let locationReportsHeader = L10n.tr("RemoteNodes", "remoteNodes.history.locationReportsHeader", fallback: "Location History")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Location section header
        public static let locationSection = L10n.tr("RemoteNodes", "remoteNodes.history.locationSection", fallback: "Location")
        /// Location: NodeStatusHistoryView.swift - Time range picker
        public static let month = L10n.tr("RemoteNodes", "remoteNodes.history.month", fallback: "1M")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Neighbors section header
        public static let neighborsSection = L10n.tr("RemoteNodes", "remoteNodes.history.neighborsSection", fallback: "Neighbors")
        /// Location: NeighborRow - New neighbor badge
        public static let new = L10n.tr("RemoteNodes", "remoteNodes.history.new", fallback: "New")
        /// Location: NodeStatusHistoryView.swift - Noise floor chart title
        public static let noiseFloor = L10n.tr("RemoteNodes", "remoteNodes.history.noiseFloor", fallback: "Noise Floor")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Empty state when no snapshots exist
        public static let noSnapshotsMessage = L10n.tr("RemoteNodes", "remoteNodes.history.noSnapshotsMessage", fallback: "Connect to this node at least once to see history.")
        /// Location: NeighborRow - Not seen status
        public static let notSeen = L10n.tr("RemoteNodes", "remoteNodes.history.notSeen", fallback: "Not seen")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Navigation title
        public static let overviewTitle = L10n.tr("RemoteNodes", "remoteNodes.history.overviewTitle", fallback: "Telemetry History")
        /// Location: RadioMetricCharts.swift - Section header grouping the packet-count charts
        public static let packets = L10n.tr("RemoteNodes", "remoteNodes.history.packets", fallback: "Packets")
        /// Location: RadioMetricCharts.swift - Received packets chart title, under the Packets group header
        public static let packetsReceived = L10n.tr("RemoteNodes", "remoteNodes.history.packetsReceived", fallback: "Received")
        /// Location: RadioMetricCharts.swift - Sent packets chart title, under the Packets group header
        public static let packetsSent = L10n.tr("RemoteNodes", "remoteNodes.history.packetsSent", fallback: "Sent")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Radio section header
        public static let radioSection = L10n.tr("RemoteNodes", "remoteNodes.history.radioSection", fallback: "Radio")
        /// Location: RadioMetricCharts.swift - Receive errors chart title, under the Packets group header
        public static let receiveErrors = L10n.tr("RemoteNodes", "remoteNodes.history.receiveErrors", fallback: "Errors")
        /// Location: NodeStatusHistoryView.swift - Footer about data retention
        public static let retentionNotice = L10n.tr("RemoteNodes", "remoteNodes.history.retentionNotice", fallback: "History data older than one year is automatically removed.")
        /// Location: NodeStatusHistoryView.swift - RSSI chart title
        public static let rssi = L10n.tr("RemoteNodes", "remoteNodes.history.rssi", fallback: "RSSI")
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Empty state when section data not captured
        public static func sectionNotCaptured(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.history.sectionNotCaptured", String(describing: p1), fallback: "This data is captured when you view the %@ section during a live telemetry session.")
        }
        /// Location: TelemetryHistoryOverviewView.swift - Purpose: Sensors section header
        public static let sensorsSection = L10n.tr("RemoteNodes", "remoteNodes.history.sensorsSection", fallback: "Sensors")
        /// Location: NodeStatusHistoryView.swift - SNR chart title
        public static let snr = L10n.tr("RemoteNodes", "remoteNodes.history.snr", fallback: "SNR")
        /// Location: NodeStatusHistoryView.swift - Time range picker
        public static let threeMonths = L10n.tr("RemoteNodes", "remoteNodes.history.threeMonths", fallback: "3M")
        /// Location: HistoryTimeRangePicker.swift - Accessibility label for time range picker
        public static let timeRange = L10n.tr("RemoteNodes", "remoteNodes.history.timeRange", fallback: "Time Range")
        /// Location: NodeStatusHistoryView.swift - History navigation title
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.history.title", fallback: "History")
        /// Location: RepeaterStatusViewModel.swift - Delta timestamp (date)
        public static func vsDate(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.history.vsDate", String(describing: p1), fallback: "Since %@")
        }
        /// Location: RepeaterStatusViewModel.swift - Delta timestamp (hours ago)
        public static func vsHoursAgo(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.history.vsHoursAgo", p1, fallback: "Since last visit (%dh ago)")
        }
        /// Location: RepeaterStatusViewModel.swift - Delta timestamp (minutes ago)
        public static func vsMinutesAgo(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.history.vsMinutesAgo", p1, fallback: "Since last visit (%dm ago)")
        }
        /// Location: NodeStatusHistoryView.swift - Time range picker
        public static let week = L10n.tr("RemoteNodes", "remoteNodes.history.week", fallback: "1W")
        public enum A11y {
          /// Location: StatusDeltaView.swift - Accessibility: metric decreased
          public static let decreased = L10n.tr("RemoteNodes", "remoteNodes.history.a11y.decreased", fallback: "decreased")
          /// Location: StatusDeltaView.swift - Accessibility: metric degraded
          public static let degraded = L10n.tr("RemoteNodes", "remoteNodes.history.a11y.degraded", fallback: "degraded")
          /// Location: StatusDeltaView.swift - Accessibility: delta description format (quality, direction, value, unit)
          public static func deltaDescription(_ p1: Any, _ p2: Any, _ p3: Any, _ p4: Any) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.history.a11y.deltaDescription", String(describing: p1), String(describing: p2), String(describing: p3), String(describing: p4), fallback: "%1$@, %2$@ by %3$@%4$@")
          }
          /// Location: StatusDeltaView.swift - Accessibility: metric improved
          public static let improved = L10n.tr("RemoteNodes", "remoteNodes.history.a11y.improved", fallback: "improved")
          /// Location: StatusDeltaView.swift - Accessibility: metric increased
          public static let increased = L10n.tr("RemoteNodes", "remoteNodes.history.a11y.increased", fallback: "increased")
        }
      }
      public enum NodeCli {
        /// Location: NodeCliView.swift - Banner shown when connected to a node - %@ is node name
        public static func bannerConnected(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.nodeCli.bannerConnected", String(describing: p1), fallback: "Connected to %@")
        }
        /// Location: NodeCliView.swift - Hint shown below connected banner
        public static let bannerHint = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.bannerHint", fallback: "Type 'help' for available commands.")
        /// Location: NodeCliViewModel.swift - Toast after command is cancelled
        public static let cancelled = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.cancelled", fallback: "Command cancelled")
        /// Location: NodeCliViewModel.swift - Help entry for 'clear' command
        public static let helpClear = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpClear", fallback: "  clear\n    Clear the terminal")
        /// Location: NodeCliViewModel.swift - Help entry for 'clear stats' command
        public static let helpClearStats = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpClearStats", fallback: "  clear stats\n    Reset node statistics")
        /// Location: NodeCliViewModel.swift - Header line in help output
        public static let helpHeader = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpHeader", fallback: "Available commands:")
        /// Location: NodeCliViewModel.swift - Help entry for 'help' command
        public static let helpHelp = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpHelp", fallback: "  help\n    Show this help")
        /// Location: NodeCliViewModel.swift - Passthrough note at end of help output
        public static let helpPassthrough = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpPassthrough", fallback: "Any other input is sent to the node.")
        /// Location: NodeCliViewModel.swift - Help entry for 'reboot' command
        public static let helpReboot = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.helpReboot", fallback: "  reboot\n    Restart this node")
        /// Location: NodeCliViewModel.swift - Toast after poweroff or shutdown is treated as sent
        public static let powerOffSent = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.powerOffSent", fallback: "Power off command sent")
        /// Location: NodeCliViewModel.swift - Banner for commands sent to a contact's radio - %@ is the contact name
        public static func radioBanner(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.nodeCli.radioBanner", String(describing: p1), fallback: "Commands go to %@'s radio. Without Remote CLI access you get no reply, and they receive each command as a message.")
        }
        /// Location: NodeCliViewModel.swift - Shown when a contact's radio does not reply - %@ is the contact name
        public static func radioNoReply(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.nodeCli.radioNoReply", String(describing: p1), fallback: "No reply from %@. They may not have allowed you Remote CLI access, or their node was unreachable.")
        }
        /// Location: NodeCliViewModel.swift - Toast after reboot command succeeds
        public static let rebootSent = L10n.tr("RemoteNodes", "remoteNodes.nodeCli.rebootSent", fallback: "Reboot command sent")
      }
      public enum Permission {
        /// Location: RoomInfoSheet.swift, RoomConversationView.swift - Admin permission level
        public static let admin = L10n.tr("RemoteNodes", "remoteNodes.permission.admin", fallback: "Admin")
        /// Location: RoomInfoSheet.swift, RoomConversationView.swift - Guest permission level
        public static let guest = L10n.tr("RemoteNodes", "remoteNodes.permission.guest", fallback: "Guest")
        /// Location: RoomInfoSheet.swift, RoomConversationView.swift - Member (read-write) permission level
        public static let member = L10n.tr("RemoteNodes", "remoteNodes.permission.member", fallback: "Member")
      }
      public enum Room {
        /// Location: RoomConversationView.swift - Activity section header
        public static let activity = L10n.tr("RemoteNodes", "remoteNodes.room.activity", fallback: "Activity")
        /// Location: RoomConversationView.swift - Empty state hint
        public static let beFirstToPost = L10n.tr("RemoteNodes", "remoteNodes.room.beFirstToPost", fallback: "Be the first to post")
        /// Location: RoomConversationView.swift - Connected status
        public static let connected = L10n.tr("RemoteNodes", "remoteNodes.room.connected", fallback: "Connected")
        /// Location: RoomConversationView.swift - Details section header
        public static let details = L10n.tr("RemoteNodes", "remoteNodes.room.details", fallback: "Details")
        /// Location: RoomConversationView.swift - Disconnected status
        public static let disconnected = L10n.tr("RemoteNodes", "remoteNodes.room.disconnected", fallback: "Disconnected")
        /// Location: RoomConversationView.swift - Disconnected banner text
        public static let disconnectedBanner = L10n.tr("RemoteNodes", "remoteNodes.room.disconnectedBanner", fallback: "Disconnected")
        /// Location: RoomConversationView.swift - Accessibility hint for disconnected banner
        public static let disconnectedHint = L10n.tr("RemoteNodes", "remoteNodes.room.disconnectedHint", fallback: "Tap to reconnect")
        /// Location: RoomConversationView.swift - Identification section header
        public static let identification = L10n.tr("RemoteNodes", "remoteNodes.room.identification", fallback: "Identification")
        /// Location: RoomConversationView.swift - Room info sheet title
        public static let infoTitle = L10n.tr("RemoteNodes", "remoteNodes.room.infoTitle", fallback: "Room Info")
        /// Location: RoomConversationView.swift - Last connected label
        public static let lastConnected = L10n.tr("RemoteNodes", "remoteNodes.room.lastConnected", fallback: "Last Connected")
        /// Location: RoomConversationView.swift - Empty state title
        public static let noMessagesYet = L10n.tr("RemoteNodes", "remoteNodes.room.noMessagesYet", fallback: "No public messages yet")
        /// Location: RoomConversationView.swift - Permission label
        public static let permission = L10n.tr("RemoteNodes", "remoteNodes.room.permission", fallback: "Permission")
        /// Location: RoomConversationView.swift - Public key label
        public static let publicKey = L10n.tr("RemoteNodes", "remoteNodes.room.publicKey", fallback: "Public Key")
        /// Location: RoomConversationView.swift - Input placeholder
        public static let publicMessage = L10n.tr("RemoteNodes", "remoteNodes.room.publicMessage", fallback: "Public Message")
        /// Location: RoomConversationView.swift - VoiceOver announcement when room reconnects
        public static let reconnected = L10n.tr("RemoteNodes", "remoteNodes.room.reconnected", fallback: "Room reconnected")
        /// Location: RoomConversationView.swift - Status label
        public static let status = L10n.tr("RemoteNodes", "remoteNodes.room.status", fallback: "Status")
        /// Location: RoomConversationView.swift - Read-only banner
        public static let viewOnlyBanner = L10n.tr("RemoteNodes", "remoteNodes.room.viewOnlyBanner", fallback: "View only - join as member to post")
        /// Location: RoomConversationView.swift - Hint text for read-only banner
        public static let viewOnlyHint = L10n.tr("RemoteNodes", "remoteNodes.room.viewOnlyHint", fallback: "Tap to log in")
        public enum Message {
          /// Location: RoomMessageBubble.swift - Accessibility hint for retry button
          public static let retryHint = L10n.tr("RemoteNodes", "remoteNodes.room.message.retryHint", fallback: "Double-tap to resend this message")
          public enum Status {
            /// Location: RoomMessageBubble.swift - Accessibility label for delivered message status
            public static let deliveredLabel = L10n.tr("RemoteNodes", "remoteNodes.room.message.status.deliveredLabel", fallback: "Message delivered")
            /// Location: RoomMessageBubble.swift - Accessibility label for failed message status
            public static let failedLabel = L10n.tr("RemoteNodes", "remoteNodes.room.message.status.failedLabel", fallback: "Message failed to send. Double tap retry button to resend.")
            /// Location: RoomMessageBubble.swift - Accessibility label for sending message status
            public static let sendingLabel = L10n.tr("RemoteNodes", "remoteNodes.room.message.status.sendingLabel", fallback: "Sending message")
          }
        }
      }
      public enum RoomSettings {
        /// Location: RoomSettingsView.swift - Allow read-only toggle label
        public static let allowReadOnly = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.allowReadOnly", fallback: "Allow Read-Only")
        /// Location: RoomSettingsView.swift - Allow read-only footer
        public static let allowReadOnlyFooter = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.allowReadOnlyFooter", fallback: "Allow users without a password to connect in read-only mode.")
        /// Location: RoomSettingsView.swift - Apply room settings button
        public static let applyRoomSettings = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.applyRoomSettings", fallback: "Apply Room Settings")
        /// Location: RoomSettingsView.swift - Room behavior section footer
        public static let behaviorFooter = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.behaviorFooter", fallback: "Advertisement intervals and flood hops.")
        /// Location: RoomSettingsView.swift - Guest password label
        public static let guestPassword = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.guestPassword", fallback: "Guest Password")
        /// Location: RoomSettingsView.swift - Radio restart warning
        public static let radioRestartWarning = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.radioRestartWarning", fallback: "Applying these changes won't take effect until the room is rebooted")
        /// Location: RoomSettingsView.swift - Reboot confirmation title
        public static let rebootConfirmTitle = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.rebootConfirmTitle", fallback: "Reboot Room?")
        /// Location: RoomSettingsView.swift - Reboot confirmation message
        public static let rebootMessage = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.rebootMessage", fallback: "The room will restart and be temporarily unavailable.")
        /// Location: RoomSettingsView.swift - Room settings section footer
        public static let roomSettingsFooter = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.roomSettingsFooter", fallback: "Guest password and read-only access.")
        /// Location: RoomSettingsView.swift - Room settings section header
        public static let roomSettingsSection = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.roomSettingsSection", fallback: "Room Settings")
        /// Location: RoomSettingsView.swift - Navigation title
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.roomSettings.title", fallback: "Room Settings")
      }
      public enum RoomStatus {
        /// Location: RoomStatusView.swift - Posts pushed label
        public static let postsPushed = L10n.tr("RemoteNodes", "remoteNodes.roomStatus.postsPushed", fallback: "Posts Pushed")
        /// Location: RoomStatusView.swift - Posts received label
        public static let postsReceived = L10n.tr("RemoteNodes", "remoteNodes.roomStatus.postsReceived", fallback: "Posts Received")
        /// Location: RoomStatusView.swift - Navigation title
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.roomStatus.title", fallback: "Room Status")
      }
      public enum Sensor {
        /// Sensor management requires administrator access.
        public static let adminRequired = L10n.tr("RemoteNodes", "remoteNodes.sensor.adminRequired", fallback: "Sensor management requires administrator access.")
        /// This sensor exposes no settings.
        public static let empty = L10n.tr("RemoteNodes", "remoteNodes.sensor.empty", fallback: "This sensor exposes no settings.")
        /// Send a reboot request to this sensor?
        public static let rebootConfirmation = L10n.tr("RemoteNodes", "remoteNodes.sensor.rebootConfirmation", fallback: "Send a reboot request to this sensor?")
        /// Reboot request sent. The sensor has not confirmed a restart. Authenticate again before sending more commands.
        public static let rebootSent = L10n.tr("RemoteNodes", "remoteNodes.sensor.rebootSent", fallback: "Reboot request sent. The sensor has not confirmed a restart. Authenticate again before sending more commands.")
        /// Reload
        public static let reload = L10n.tr("RemoteNodes", "remoteNodes.sensor.reload", fallback: "Reload")
        /// Changes affect the running sensor. Persistence across reboot depends on its firmware.
        public static let runtimeOnly = L10n.tr("RemoteNodes", "remoteNodes.sensor.runtimeOnly", fallback: "Changes affect the running sensor. Persistence across reboot depends on its firmware.")
        /// Save
        public static let save = L10n.tr("RemoteNodes", "remoteNodes.sensor.save", fallback: "Save")
        /// Setting verified.
        public static let saved = L10n.tr("RemoteNodes", "remoteNodes.sensor.saved", fallback: "Setting verified.")
        /// Sensor Management
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.sensor.title", fallback: "Sensor Management")
        /// Value
        public static let value = L10n.tr("RemoteNodes", "remoteNodes.sensor.value", fallback: "Value")
      }
      public enum Settings {
        /// Location: RepeaterSettingsView.swift - Advert interval (0-hop) label
        public static let advertInterval0Hop = L10n.tr("RemoteNodes", "remoteNodes.settings.advertInterval0Hop", fallback: "Advert Interval (0-hop)")
        /// Location: RepeaterSettingsView.swift - Advert interval (flood) label
        public static let advertIntervalFlood = L10n.tr("RemoteNodes", "remoteNodes.settings.advertIntervalFlood", fallback: "Advert Interval (flood)")
        /// Location: RepeaterSettingsViewModel.swift - Advert interval validation error
        public static let advertIntervalValidation = L10n.tr("RemoteNodes", "remoteNodes.settings.advertIntervalValidation", fallback: "Accepts 0 (disabled) or 60-240 min")
        /// Location: RepeaterSettingsViewModel.swift - Advert sent success
        public static let advertSent = L10n.tr("RemoteNodes", "remoteNodes.settings.advertSent", fallback: "Advertisement sent")
        /// Location: RepeaterSettingsView.swift - Apply behavior settings button
        public static let applyBehaviorSettings = L10n.tr("RemoteNodes", "remoteNodes.settings.applyBehaviorSettings", fallback: "Apply Behavior Settings")
        /// Location: RepeaterSettingsView.swift - Apply contact info button
        public static let applyContactInfo = L10n.tr("RemoteNodes", "remoteNodes.settings.applyContactInfo", fallback: "Apply Contact Info")
        /// Location: RepeaterSettingsView.swift - Apply identity settings button
        public static let applyIdentitySettings = L10n.tr("RemoteNodes", "remoteNodes.settings.applyIdentitySettings", fallback: "Apply Identity Settings")
        /// Location: RepeaterSettingsView.swift - Apply radio settings button
        public static let applyRadioSettings = L10n.tr("RemoteNodes", "remoteNodes.settings.applyRadioSettings", fallback: "Apply Radio Settings")
        /// Location: RepeaterSettingsView.swift - Bandwidth accessibility hint
        public static let bandwidthHint = L10n.tr("RemoteNodes", "remoteNodes.settings.bandwidthHint", fallback: "Lower values increase range but decrease speed")
        /// Location: RepeaterSettingsView.swift - Bandwidth label
        public static let bandwidthKHz = L10n.tr("RemoteNodes", "remoteNodes.settings.bandwidthKHz", fallback: "Bandwidth (kHz)")
        /// Location: RepeaterSettingsView.swift - Behavior section title
        public static let behavior = L10n.tr("RemoteNodes", "remoteNodes.settings.behavior", fallback: "Behavior")
        /// Location: RepeaterSettingsView.swift - Behavior section footer
        public static let behaviorFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.behaviorFooter", fallback: "Advertisement intervals, flood hops, and repeater mode.")
        /// Location: RepeaterSettingsView.swift - Change password button
        public static let changePassword = L10n.tr("RemoteNodes", "remoteNodes.settings.changePassword", fallback: "Change Password")
        /// Location: RepeaterSettingsViewModel.swift - Clock ahead error
        public static let clockAheadError = L10n.tr("RemoteNodes", "remoteNodes.settings.clockAheadError", fallback: "Repeater clock is ahead of phone time. If it's too far forward, reboot the repeater then sync time again.")
        /// Location: RepeaterSettingsView.swift - Coding rate label
        public static let codingRate = L10n.tr("RemoteNodes", "remoteNodes.settings.codingRate", fallback: "Coding Rate")
        /// Location: RepeaterSettingsView.swift - Coding rate accessibility hint
        public static let codingRateHint = L10n.tr("RemoteNodes", "remoteNodes.settings.codingRateHint", fallback: "Higher values add error correction but decrease speed")
        /// Location: RepeaterSettingsView.swift - Confirm password placeholder
        public static let confirmPassword = L10n.tr("RemoteNodes", "remoteNodes.settings.confirmPassword", fallback: "Confirm Password")
        /// Location: RepeaterSettingsView.swift - Contact info section title
        public static let contactInfo = L10n.tr("RemoteNodes", "remoteNodes.settings.contactInfo", fallback: "Contact Info")
        /// Location: RepeaterSettingsView.swift - Contact info footer
        public static let contactInfoFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.contactInfoFooter", fallback: "Public contact details visible to other nodes. Use line breaks to separate fields.")
        /// Location: RepeaterSettingsView.swift - Contact info placeholder
        public static let contactInfoPlaceholder = L10n.tr("RemoteNodes", "remoteNodes.settings.contactInfoPlaceholder", fallback: "Frequency, operator name, website...")
        /// Location: RepeaterSettingsView.swift - dBm placeholder
        public static let dbm = L10n.tr("RemoteNodes", "remoteNodes.settings.dbm", fallback: "dBm")
        /// Location: RepeaterSettingsView.swift - Device actions section header
        public static let deviceActions = L10n.tr("RemoteNodes", "remoteNodes.settings.deviceActions", fallback: "Device Actions")
        /// Location: RepeaterSettingsView.swift - Device info section title
        public static let deviceInfo = L10n.tr("RemoteNodes", "remoteNodes.settings.deviceInfo", fallback: "Device Info")
        /// Location: RepeaterSettingsView.swift - Device info section footer
        public static let deviceInfoFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.deviceInfoFooter", fallback: "Firmware version and device clock.")
        /// Location: RepeaterSettingsView.swift - Device time label
        public static let deviceTime = L10n.tr("RemoteNodes", "remoteNodes.settings.deviceTime", fallback: "Device Time")
        /// Location: RepeaterSettingsView.swift - Done button (used in multiple places)
        public static let done = L10n.tr("RemoteNodes", "remoteNodes.settings.done", fallback: "Done")
        /// Location: RepeaterSettingsView.swift - Failed to load placeholder
        public static let failedToLoad = L10n.tr("RemoteNodes", "remoteNodes.settings.failedToLoad", fallback: "Failed to load")
        /// Location: RepeaterSettingsView.swift - Firmware label
        public static let firmware = L10n.tr("RemoteNodes", "remoteNodes.settings.firmware", fallback: "Firmware")
        /// Location: RepeaterSettingsViewModel.swift - Flood interval validation error
        public static let floodIntervalValidation = L10n.tr("RemoteNodes", "remoteNodes.settings.floodIntervalValidation", fallback: "Accepts 0 (off) or 3-168 hours")
        /// Location: RepeaterSettingsViewModel.swift - Flood max hops validation error
        public static let floodMaxValidation = L10n.tr("RemoteNodes", "remoteNodes.settings.floodMaxValidation", fallback: "Accepts 0-64 hops")
        /// Location: RepeaterSettingsView.swift - Frequency label
        public static let frequencyMHz = L10n.tr("RemoteNodes", "remoteNodes.settings.frequencyMHz", fallback: "Frequency (MHz)")
        /// Location: RepeaterSettingsView.swift - Behavior section footer when both advert intervals are 0
        public static let hiddenFromDiscoverFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.hiddenFromDiscoverFooter", fallback: "With both advert intervals set to 0, this repeater won't respond to the discovery ping.")
        /// Location: RepeaterSettingsView.swift - Hops unit
        public static let hops = L10n.tr("RemoteNodes", "remoteNodes.settings.hops", fallback: "hops")
        /// Location: RepeaterSettingsView.swift - Hours unit
        public static let hrs = L10n.tr("RemoteNodes", "remoteNodes.settings.hrs", fallback: "hrs")
        /// Location: RepeaterSettingsView.swift - Identity section footer
        public static let identityFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.identityFooter", fallback: "Repeater name and GPS coordinates for map display.")
        /// Location: RepeaterSettingsView.swift - Identity & location section title
        public static let identityLocation = L10n.tr("RemoteNodes", "remoteNodes.settings.identityLocation", fallback: "Identity & Location")
        /// Location: RepeaterSettingsView.swift - Latitude label
        public static let latitude = L10n.tr("RemoteNodes", "remoteNodes.settings.latitude", fallback: "Latitude")
        /// Location: NodeSettingsViewModel.swift - Latitude range validation error
        public static let latitudeValidation = L10n.tr("RemoteNodes", "remoteNodes.settings.latitudeValidation", fallback: "Accepts -90 to 90")
        /// Location: RepeaterSettingsView.swift - Loading placeholder
        public static let loading = L10n.tr("RemoteNodes", "remoteNodes.settings.loading", fallback: "Loading...")
        /// Location: RepeaterSettingsView.swift - Longitude label
        public static let longitude = L10n.tr("RemoteNodes", "remoteNodes.settings.longitude", fallback: "Longitude")
        /// Location: NodeSettingsViewModel.swift - Longitude range validation error
        public static let longitudeValidation = L10n.tr("RemoteNodes", "remoteNodes.settings.longitudeValidation", fallback: "Accepts -180 to 180")
        /// Location: RepeaterSettingsView.swift - Max flood hops label
        public static let maxFloodHops = L10n.tr("RemoteNodes", "remoteNodes.settings.maxFloodHops", fallback: "Max Flood Hops")
        /// Location: RepeaterSettingsView.swift - MHz placeholder
        public static let mhz = L10n.tr("RemoteNodes", "remoteNodes.settings.mhz", fallback: "MHz")
        /// Location: RepeaterSettingsView.swift - Minutes unit
        public static let min = L10n.tr("RemoteNodes", "remoteNodes.settings.min", fallback: "min")
        /// Location: NodeSettingsViewModel.swift - Node name length validation error
        public static func nameValidation(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.settings.nameValidation", p1, fallback: "Accepts up to %d bytes")
        }
        /// Location: RepeaterSettingsView.swift - New password placeholder
        public static let newPassword = L10n.tr("RemoteNodes", "remoteNodes.settings.newPassword", fallback: "New Password")
        /// Location: NodeSettingsViewModel.swift - No service error
        public static let noService = L10n.tr("RemoteNodes", "remoteNodes.settings.noService", fallback: "Service not available")
        /// Location: RepeaterSettingsView.swift - OK button
        public static let ok = L10n.tr("RemoteNodes", "remoteNodes.settings.ok", fallback: "OK")
        /// Location: RepeaterSettingsViewModel.swift - Password change failure
        public static let passwordChangeFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.passwordChangeFailed", fallback: "Failed to change password")
        /// Location: RepeaterSettingsViewModel.swift - Empty password error
        public static let passwordEmpty = L10n.tr("RemoteNodes", "remoteNodes.settings.passwordEmpty", fallback: "Password cannot be empty")
        /// Location: RepeaterSettingsViewModel.swift - Password mismatch error
        public static let passwordMismatch = L10n.tr("RemoteNodes", "remoteNodes.settings.passwordMismatch", fallback: "Passwords do not match")
        /// Location: RepeaterSettingsView.swift - Pick on map button
        public static let pickOnMap = L10n.tr("RemoteNodes", "remoteNodes.settings.pickOnMap", fallback: "Pick on Map")
        /// Location: RepeaterSettingsViewModel.swift - Radio applied success
        public static let radioAppliedSuccess = L10n.tr("RemoteNodes", "remoteNodes.settings.radioAppliedSuccess", fallback: "Radio settings applied. Restart device to take effect.")
        /// Location: RepeaterSettingsViewModel.swift - Radio apply failure
        public static let radioApplyFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.radioApplyFailed", fallback: "Radio settings failed to apply")
        /// Location: RepeaterSettingsView.swift - Radio settings section footer
        public static let radioFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.radioFooter", fallback: "Frequency, bandwidth, spreading factor, and coding rate.")
        /// Location: RepeaterSettingsViewModel.swift - Radio not loaded error
        public static let radioNotLoaded = L10n.tr("RemoteNodes", "remoteNodes.settings.radioNotLoaded", fallback: "Radio settings not loaded")
        /// Location: RepeaterSettingsView.swift - Radio parameters section title
        public static let radioParameters = L10n.tr("RemoteNodes", "remoteNodes.settings.radioParameters", fallback: "Radio Parameters")
        /// Location: RepeaterSettingsView.swift - Radio restart warning
        public static let radioRestartWarning = L10n.tr("RemoteNodes", "remoteNodes.settings.radioRestartWarning", fallback: "Applying these changes won't take effect until the repeater is rebooted")
        /// Location: RepeaterSettingsView.swift - Reboot confirmation dialog button
        public static let reboot = L10n.tr("RemoteNodes", "remoteNodes.settings.reboot", fallback: "Reboot")
        /// Location: RepeaterSettingsView.swift - Reboot confirmation dialog title
        public static let rebootConfirmTitle = L10n.tr("RemoteNodes", "remoteNodes.settings.rebootConfirmTitle", fallback: "Reboot Repeater?")
        /// Location: RepeaterSettingsView.swift - Reboot device button
        public static let rebootDevice = L10n.tr("RemoteNodes", "remoteNodes.settings.rebootDevice", fallback: "Reboot Device")
        /// Location: RepeaterSettingsView.swift - Reboot confirmation message
        public static let rebootMessage = L10n.tr("RemoteNodes", "remoteNodes.settings.rebootMessage", fallback: "The repeater will restart and be temporarily unavailable.")
        /// Location: RepeaterSettingsViewModel.swift - Reboot sent success
        public static let rebootSent = L10n.tr("RemoteNodes", "remoteNodes.settings.rebootSent", fallback: "Reboot command sent")
        /// Location: RepeaterSettingsView.swift - Regions section title
        public static let regions = L10n.tr("RemoteNodes", "remoteNodes.settings.regions", fallback: "Regions")
        /// Location: RepeaterSettingsView.swift - Regions section footer
        public static let regionsFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.regionsFooter", fallback: "Save to Repeater to keep changes across restarts.")
        /// Location: RepeaterSettingsView.swift - Repeater mode toggle
        public static let repeaterMode = L10n.tr("RemoteNodes", "remoteNodes.settings.repeaterMode", fallback: "Repeater Mode")
        /// Location: RepeaterSettingsView.swift - Security section title
        public static let security = L10n.tr("RemoteNodes", "remoteNodes.settings.security", fallback: "Security")
        /// Location: RepeaterSettingsView.swift - Security footer text
        public static let securityFooter = L10n.tr("RemoteNodes", "remoteNodes.settings.securityFooter", fallback: "Change the admin authentication password.")
        /// Location: RepeaterSettingsView.swift - Send advert button
        public static let sendAdvert = L10n.tr("RemoteNodes", "remoteNodes.settings.sendAdvert", fallback: "Send Advert")
        /// Location: RepeaterSettingsView.swift - Default success message
        public static let settingsApplied = L10n.tr("RemoteNodes", "remoteNodes.settings.settingsApplied", fallback: "Settings applied")
        /// Location: RepeaterSettingsViewModel.swift - General apply failure
        public static let someSettingsFailedToApply = L10n.tr("RemoteNodes", "remoteNodes.settings.someSettingsFailedToApply", fallback: "Some settings failed to apply")
        /// Location: RepeaterSettingsView.swift - Spreading factor label
        public static let spreadingFactor = L10n.tr("RemoteNodes", "remoteNodes.settings.spreadingFactor", fallback: "Spreading Factor")
        /// Location: RepeaterSettingsView.swift - Spreading factor accessibility hint
        public static let spreadingFactorHint = L10n.tr("RemoteNodes", "remoteNodes.settings.spreadingFactorHint", fallback: "Higher values increase range but decrease speed")
        /// Location: RepeaterSettingsView.swift - Success alert title
        public static let success = L10n.tr("RemoteNodes", "remoteNodes.settings.success", fallback: "Success")
        /// Location: RepeaterSettingsView.swift - Sync time button
        public static let syncTime = L10n.tr("RemoteNodes", "remoteNodes.settings.syncTime", fallback: "Sync Time")
        /// Location: RepeaterSettingsViewModel.swift - Sync time failure
        public static let syncTimeFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.syncTimeFailed", fallback: "Failed to sync time")
        /// Location: RepeaterSettingsViewModel.swift - Time synced success
        public static let timeSynced = L10n.tr("RemoteNodes", "remoteNodes.settings.timeSynced", fallback: "Time synced")
        /// Location: RepeaterSettingsView.swift - Navigation title
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.settings.title", fallback: "Repeater Settings")
        /// Location: RepeaterSettingsView.swift - TX power label
        public static let txPowerDbm = L10n.tr("RemoteNodes", "remoteNodes.settings.txPowerDbm", fallback: "TX Power (dBm)")
        /// Location: RepeaterSettingsViewModel.swift - Unexpected response error
        public static func unexpectedResponse(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.settings.unexpectedResponse", String(describing: p1), fallback: "Unexpected response: %@")
        }
        public enum Accessibility {
          /// Location: RepeaterSettingsView.swift - Accessibility label for bandwidth picker options - %@ is formatted bandwidth
          public static func bandwidthLabel(_ p1: Any) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.accessibility.bandwidthLabel", String(describing: p1), fallback: "%@ kilohertz")
          }
          /// Location: RepeaterSettingsView.swift - Accessibility label for coding rate picker options - %d is the rate
          public static func codingRateLabel(_ p1: Int) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.accessibility.codingRateLabel", p1, fallback: "Coding rate %d")
          }
          /// Location: RepeaterSettingsView.swift - Accessibility label for spreading factor picker options - %d is the factor
          public static func spreadingFactorLabel(_ p1: Int) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.accessibility.spreadingFactorLabel", p1, fallback: "Spreading factor %d")
          }
        }
        public enum Regions {
          /// Location: RepeaterSettingsView.swift - Add child region context menu item
          public static let addChild = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.addChild", fallback: "Add Child")
          /// Location: RepeaterSettingsViewModel.swift - Region add failure
          public static let addFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.addFailed", fallback: "Failed to add region")
          /// Location: RepeaterSettingsView.swift - Add region button
          public static let addRegion = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.addRegion", fallback: "Add Region")
          /// Location: RepeaterSettingsView.swift - Add region alert title
          public static let addRegionTitle = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.addRegionTitle", fallback: "Add Region")
          /// Location: RepeaterSettingsView.swift - Unscoped region display name
          public static let allTraffic = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.allTraffic", fallback: "Unscoped")
          /// Location: RepeaterSettingsView.swift - Unscoped region with asterisk display
          public static let allTrafficWildcard = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.allTrafficWildcard", fallback: "* (Unscoped)")
          /// Location: RepeaterSettingsView.swift - Alert title when deleting a parent region
          public static func cannotDelete(_ p1: Any) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.regions.cannotDelete", String(describing: p1), fallback: "Can't Delete \"%@\"")
          }
          /// Location: RegionFloodToggleRow.swift - Full VoiceOver label (name, parent)
          public static func childOf(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.regions.childOf", String(describing: p1), String(describing: p2), fallback: "%@, child of %@")
          }
          /// Location: RepeaterSettingsView.swift - Default scope picker label
          public static let defaultScope = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.defaultScope", fallback: "Default Scope")
          /// Location: RepeaterSettingsView.swift - Caption under default scope picker
          public static let defaultScopeCaption = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.defaultScopeCaption", fallback: "Scopes packets this node originates, such as adverts. This setting saves to the repeater immediately.")
          /// Location: RepeaterSettingsView.swift - Duplicate region name validation
          public static let duplicate = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.duplicate", fallback: "This region already exists.")
          /// Location: RepeaterSettingsViewModel.swift - No regions on device
          public static let empty = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.empty", fallback: "No regions configured")
          /// Location: RepeaterSettingsView.swift - Caption under the region flood list
          public static let floodToggleCaption = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.floodToggleCaption", fallback: "Flood packets are dropped for any region that is off.")
          /// Location: RepeaterSettingsView.swift - Accessibility hint for flood toggle
          public static let floodToggleHint = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.floodToggleHint", fallback: "When off, flood packets from this region are dropped")
          /// Location: RepeaterSettingsView.swift - Home region picker label
          public static let homeRegion = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.homeRegion", fallback: "Home Region")
          /// Location: RepeaterSettingsView.swift - Region name charset validation
          public static let invalidName = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.invalidName", fallback: "Region names can only contain letters, numbers, and hyphens.")
          /// Location: RepeaterSettingsView.swift - Load default scope button
          public static let loadDefaultScope = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.loadDefaultScope", fallback: "Load")
          /// Location: RepeaterSettingsView.swift - Region name length validation
          public static func nameTooLong(_ p1: Int) -> String {
            return L10n.tr("RemoteNodes", "remoteNodes.settings.regions.nameTooLong", p1, fallback: "Region names are limited to %d bytes.")
          }
          /// Location: RepeaterSettingsView.swift - No default scope
          public static let noDefault = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.noDefault", fallback: "None")
          /// Location: RepeaterSettingsViewModel.swift - Region has children error
          public static let notEmpty = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.notEmpty", fallback: "Remove child regions first")
          /// Location: RepeaterAddRegionSheet.swift - Parent picker label
          public static let parent = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.parent", fallback: "Parent")
          /// Location: RepeaterSettingsView.swift - Region name placeholder
          public static let regionName = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.regionName", fallback: "Region name")
          /// Location: RepeaterSettingsViewModel.swift - Region remove failure
          public static let removeFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.removeFailed", fallback: "Failed to remove region")
          /// Location: RepeaterSettingsViewModel.swift - Region save failure
          public static let saveFailed = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.saveFailed", fallback: "Failed to save regions")
          /// Location: RepeaterSettingsView.swift - Save regions to device button
          public static let saveToDevice = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.saveToDevice", fallback: "Save to Repeater")
          /// Location: RepeaterSettingsViewModel.swift - Region not found error
          public static let unknownRegion = L10n.tr("RemoteNodes", "remoteNodes.settings.regions.unknownRegion", fallback: "Unknown region")
        }
        public enum Tab {
          /// Location: NodeSettingsView.swift - CLI tab label
          public static let cli = L10n.tr("RemoteNodes", "remoteNodes.settings.tab.cli", fallback: "CLI")
          /// Location: NodeSettingsView.swift - View mode picker label
          public static let picker = L10n.tr("RemoteNodes", "remoteNodes.settings.tab.picker", fallback: "View mode")
          /// Location: NodeSettingsView.swift - Settings tab label
          public static let settings = L10n.tr("RemoteNodes", "remoteNodes.settings.tab.settings", fallback: "Settings")
          /// Location: NodeSettingsView.swift - Telemetry tab label
          public static let telemetry = L10n.tr("RemoteNodes", "remoteNodes.settings.tab.telemetry", fallback: "Telemetry")
        }
      }
      public enum Status {
        /// Location: SharedNodeViews.swift - Airtime label
        public static let airtime = L10n.tr("RemoteNodes", "remoteNodes.status.airtime", fallback: "Airtime")
        /// Location: SharedNodeViews.swift - Airtime percent label
        public static let airtimePercent = L10n.tr("RemoteNodes", "remoteNodes.status.airtimePercent", fallback: "Airtime %%")
        /// Location: RepeaterStatusView.swift - Battery label
        public static let battery = L10n.tr("RemoteNodes", "remoteNodes.status.battery", fallback: "Battery")
        /// Location: RepeaterStatusView.swift - Battery curve section label
        public static let batteryCurve = L10n.tr("RemoteNodes", "remoteNodes.status.batteryCurve", fallback: "Battery Curve")
        /// Location: RepeaterStatusView.swift - Battery curve section footer
        public static let batteryCurveFooter = L10n.tr("RemoteNodes", "remoteNodes.status.batteryCurveFooter", fallback: "Voltage-to-percentage mapping used for battery level estimation.")
        /// Location: RepeaterStatusView.swift - Channel header for grouped telemetry
        public static func channel(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.channel", p1, fallback: "Channel %d")
        }
        /// This node's clock is %@ ahead of your radio. A node with an inaccurate clock may ignore commands or show wrong message times.
        public static func clockAhead(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.clockAhead", String(describing: p1), fallback: "This node's clock is %@ ahead of your radio. A node with an inaccurate clock may ignore commands or show wrong message times.")
        }
        /// This node's clock is %@ behind your radio. A node with an inaccurate clock may ignore commands or show wrong message times.
        public static func clockBehind(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.clockBehind", String(describing: p1), fallback: "This node's clock is %@ behind your radio. A node with an inaccurate clock may ignore commands or show wrong message times.")
        }
        /// Location: RepeaterStatusView.swift - Discovery in progress with countdown
        public static func discoveringSeconds(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.discoveringSeconds", p1, fallback: "Discovering... %ds")
        }
        /// Location: RepeaterStatusView.swift - Discover neighbours button label
        public static let discoverNeighbors = L10n.tr("RemoteNodes", "remoteNodes.status.discoverNeighbors", fallback: "Discover Neighbours")
        /// Location: SharedNodeStatusViews.swift - Duplicate packets label
        public static let duplicates = L10n.tr("RemoteNodes", "remoteNodes.status.duplicates", fallback: "Duplicates")
        /// Location: RepeaterStatusView.swift - Guest mode badge in header
        public static let guestMode = L10n.tr("RemoteNodes", "remoteNodes.status.guestMode", fallback: "Guest Mode")
        /// Location: RepeaterStatusView.swift - Hours ago format
        public static func hoursAgo(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.hoursAgo", p1, fallback: "%dh ago")
        }
        /// Location: RepeaterStatusView.swift - Last RSSI label
        public static let lastRssi = L10n.tr("RemoteNodes", "remoteNodes.status.lastRssi", fallback: "Last RSSI")
        /// Location: RepeaterStatusView.swift - Last SNR label
        public static let lastSnr = L10n.tr("RemoteNodes", "remoteNodes.status.lastSnr", fallback: "Last SNR")
        /// Location: NodeStatusRoute.swift - Navigation title for the live location map
        public static let locationMapTitle = L10n.tr("RemoteNodes", "remoteNodes.status.locationMapTitle", fallback: "Location")
        /// Location: RepeaterStatusView.swift - Minutes ago format
        public static func minutesAgo(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.minutesAgo", p1, fallback: "%dm ago")
        }
        /// Location: RepeaterStatusView.swift - Neighbors section label
        public static let neighbors = L10n.tr("RemoteNodes", "remoteNodes.status.neighbors", fallback: "Neighbors")
        /// Location: RepeaterStatusView.swift - Neighbors section footer
        public static let neighborsFooter = L10n.tr("RemoteNodes", "remoteNodes.status.neighborsFooter", fallback: "Other nodes discovered by this repeater and their signal quality.")
        /// Location: NeighborSNRMapView.swift - Navigation title for the neighbors map
        public static let neighborsMapTitle = L10n.tr("RemoteNodes", "remoteNodes.status.neighborsMapTitle", fallback: "Neighbors Map")
        /// Location: NeighborSNRMapView.swift - Map pill and pushed-list title counting neighbors that could not be plotted - %d is the count
        public static func neighborsNotShown(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.neighborsNotShown", p1, fallback: "%d neighbors not shown")
        }
        /// Location: RepeaterStatusView.swift - Noise floor label
        public static let noiseFloor = L10n.tr("RemoteNodes", "remoteNodes.status.noiseFloor", fallback: "Noise Floor")
        /// Location: RepeaterStatusView.swift - No neighbors empty state
        public static let noNeighbors = L10n.tr("RemoteNodes", "remoteNodes.status.noNeighbors", fallback: "No neighbors discovered")
        /// Location: RepeaterStatusView.swift - No owner info empty state
        public static let noOwnerInfo = L10n.tr("RemoteNodes", "remoteNodes.status.noOwnerInfo", fallback: "No contact info")
        /// Location: RepeaterStatusView.swift - No sensor data empty state
        public static let noSensorData = L10n.tr("RemoteNodes", "remoteNodes.status.noSensorData", fallback: "No sensor data")
        /// Location: RepeaterStatusView.swift - No telemetry data empty state
        public static let noTelemetryData = L10n.tr("RemoteNodes", "remoteNodes.status.noTelemetryData", fallback: "No telemetry data")
        /// Location: RepeaterStatusViewModel.swift - Failed to load OCV settings
        public static let ocvLoadFailed = L10n.tr("RemoteNodes", "remoteNodes.status.ocvLoadFailed", fallback: "Failed to load battery curve settings")
        /// Location: RepeaterStatusViewModel.swift - OCV save failed
        public static func ocvSaveFailed(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.ocvSaveFailed", String(describing: p1), fallback: "Failed to save: %@")
        }
        /// Location: RepeaterStatusViewModel.swift - Cannot save OCV error
        public static let ocvSaveNoContact = L10n.tr("RemoteNodes", "remoteNodes.status.ocvSaveNoContact", fallback: "Cannot save: contact not found")
        /// Location: RepeaterStatusView.swift - Owner info section label
        public static let ownerInfo = L10n.tr("RemoteNodes", "remoteNodes.status.ownerInfo", fallback: "Contact Info")
        /// Location: RepeaterStatusView.swift - Owner info section footer
        public static let ownerInfoFooter = L10n.tr("RemoteNodes", "remoteNodes.status.ownerInfoFooter", fallback: "Contact info and firmware version.")
        /// Location: SharedNodeStatusViews.swift - Section header grouping the packet-count rows
        public static let packets = L10n.tr("RemoteNodes", "remoteNodes.status.packets", fallback: "Packets")
        /// Location: SharedNodeStatusViews.swift - Total received packets label, under the Packets group header
        public static let packetsReceived = L10n.tr("RemoteNodes", "remoteNodes.status.packetsReceived", fallback: "Received")
        /// Location: SharedNodeStatusViews.swift - Total sent packets label, under the Packets group header
        public static let packetsSent = L10n.tr("RemoteNodes", "remoteNodes.status.packetsSent", fallback: "Sent")
        /// Location: RepeaterStatusView.swift - Accessibility label for possible match indicator
        public static let possibleMatch = L10n.tr("RemoteNodes", "remoteNodes.status.possibleMatch", fallback: "Possible match, matched by short prefix")
        /// Location: RepeaterStatusView.swift - Explanation of what a possible match means
        public static let possibleMatchExplanation = L10n.tr("RemoteNodes", "remoteNodes.status.possibleMatchExplanation", fallback: "Multiple nodes share this prefix. The displayed name may not be correct.")
        /// Location: RepeaterStatusView.swift - Title for possible match explanation popover
        public static let possibleMatchTitle = L10n.tr("RemoteNodes", "remoteNodes.status.possibleMatchTitle", fallback: "Possible Match")
        /// Location: SharedNodeStatusViews.swift - Received (direct) packets label
        public static let receivedDirect = L10n.tr("RemoteNodes", "remoteNodes.status.receivedDirect", fallback: "Received (Direct)")
        /// Location: SharedNodeStatusViews.swift - Received (flood) packets label
        public static let receivedFlood = L10n.tr("RemoteNodes", "remoteNodes.status.receivedFlood", fallback: "Received (Flood)")
        /// Location: SharedNodeStatusViews.swift - Receive errors label, under the Packets group header
        public static let receiveErrors = L10n.tr("RemoteNodes", "remoteNodes.status.receiveErrors", fallback: "Errors")
        /// Location: NodeTelemetryView.swift - Refresh button accessibility label
        public static let refresh = L10n.tr("RemoteNodes", "remoteNodes.status.refresh", fallback: "Refresh")
        /// Location: RepeaterStatusViewModel.swift - Request timed out
        public static let requestTimedOut = L10n.tr("RemoteNodes", "remoteNodes.status.requestTimedOut", fallback: "Request timed out")
        /// Location: RepeaterStatusView.swift - Seconds ago format
        public static func secondsAgo(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.secondsAgo", p1, fallback: "%ds ago")
        }
        /// Location: SharedNodeStatusViews.swift - Sent (direct) packets label
        public static let sentDirect = L10n.tr("RemoteNodes", "remoteNodes.status.sentDirect", fallback: "Sent (Direct)")
        /// Location: SharedNodeStatusViews.swift - Sent (flood) packets label
        public static let sentFlood = L10n.tr("RemoteNodes", "remoteNodes.status.sentFlood", fallback: "Sent (Flood)")
        /// Location: NeighborSNRMapBuilder.swift - Unit suffix for the SNR value in the map midpoint badge, matching the "<distance> · <snr> dB" form
        public static let snrBadgeUnit = L10n.tr("RemoteNodes", "remoteNodes.status.snrBadgeUnit", fallback: "dB")
        /// Location: RepeaterStatusView.swift - SNR display format
        public static func snrFormat(_ p1: Any) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.snrFormat", String(describing: p1), fallback: "SNR %@dB")
        }
        /// Location: RepeaterStatusView.swift - Status section header
        public static let statusSection = L10n.tr("RemoteNodes", "remoteNodes.status.statusSection", fallback: "Status")
        /// Location: RepeaterStatusView.swift - Telemetry section label
        public static let telemetry = L10n.tr("RemoteNodes", "remoteNodes.status.telemetry", fallback: "Telemetry")
        /// Location: RepeaterStatusView.swift - Telemetry section footer
        public static let telemetryFooter = L10n.tr("RemoteNodes", "remoteNodes.status.telemetryFooter", fallback: "Sensor readings such as temperature, humidity, and voltage.")
        /// Timed out or contact has telemetry disabled
        public static let telemetryTimedOut = L10n.tr("RemoteNodes", "remoteNodes.status.telemetryTimedOut", fallback: "Timed out or contact has telemetry disabled")
        /// Location: RepeaterStatusView.swift - Navigation title
        public static let title = L10n.tr("RemoteNodes", "remoteNodes.status.title", fallback: "Repeater Status")
        /// Location: RepeaterStatusView.swift - Unknown neighbor name
        public static let unknown = L10n.tr("RemoteNodes", "remoteNodes.status.unknown", fallback: "Unknown")
        /// Location: RepeaterStatusView.swift - Uptime label
        public static let uptime = L10n.tr("RemoteNodes", "remoteNodes.status.uptime", fallback: "Uptime")
        /// Location: RepeaterStatusViewModel.swift - Uptime 1 day format
        public static func uptime1Day(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.uptime1Day", p1, p2, fallback: "1 day %dh %dm")
        }
        /// Location: RepeaterStatusViewModel.swift - Uptime multiple days format
        public static func uptimeDays(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.uptimeDays", p1, p2, p3, fallback: "%d days %dh %dm")
        }
        /// Location: RepeaterStatusViewModel.swift - Uptime hours format
        public static func uptimeHours(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.uptimeHours", p1, p2, fallback: "%dh %dm")
        }
        /// Location: RepeaterStatusViewModel.swift - Uptime minutes format
        public static func uptimeMinutes(_ p1: Int) -> String {
          return L10n.tr("RemoteNodes", "remoteNodes.status.uptimeMinutes", p1, fallback: "%dm")
        }
        /// Location: RepeaterStatusContent.swift - View on Map button in the Neighbors section
        public static let viewOnMap = L10n.tr("RemoteNodes", "remoteNodes.status.viewOnMap", fallback: "View on Map")
        public enum Accessibility {
          /// Location: RepeaterStatusContent.swift - Per-section reload button accessibility label for neighbors
          public static let reloadNeighbors = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.reloadNeighbors", fallback: "Reload neighbors")
          /// Location: RepeaterStatusContent.swift - Per-section reload button accessibility label for owner info
          public static let reloadOwnerInfo = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.reloadOwnerInfo", fallback: "Reload contact info")
          /// Location: SharedNodeStatusViews.swift - Per-section reload button accessibility label for the status counters
          public static let reloadStatus = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.reloadStatus", fallback: "Reload status")
          /// Location: SharedNodeStatusViews.swift - Per-section reload button accessibility label for telemetry
          public static let reloadTelemetry = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.reloadTelemetry", fallback: "Reload telemetry")
          /// Location: SharedNodeStatusViews.swift - Accessibility label for the location "View on Map" affordance
          public static let viewLocationOnMap = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.viewLocationOnMap", fallback: "View location on map")
          /// Location: RepeaterStatusContent.swift - Accessibility label for the View on Map button
          public static let viewNeighborsOnMap = L10n.tr("RemoteNodes", "remoteNodes.status.accessibility.viewNeighborsOnMap", fallback: "View neighbors on map")
        }
        public enum Sensor {
          /// Accelerometer
          public static let accelerometer = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.accelerometer", fallback: "Accelerometer")
          /// Altitude
          public static let altitude = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.altitude", fallback: "Altitude")
          /// Analog Input
          public static let analogInput = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.analogInput", fallback: "Analog Input")
          /// Analog Output
          public static let analogOutput = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.analogOutput", fallback: "Analog Output")
          /// Pressure
          public static let barometer = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.barometer", fallback: "Pressure")
          /// Colour
          public static let colour = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.colour", fallback: "Colour")
          /// Concentration
          public static let concentration = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.concentration", fallback: "Concentration")
          /// Current
          public static let current = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.current", fallback: "Current")
          /// Location: SharedNodeStatusViews.swift - Telemetry sensor type display labels
          public static let digitalInput = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.digitalInput", fallback: "Digital Input")
          /// Digital Output
          public static let digitalOutput = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.digitalOutput", fallback: "Digital Output")
          /// Direction
          public static let direction = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.direction", fallback: "Direction")
          /// Distance
          public static let distance = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.distance", fallback: "Distance")
          /// Energy
          public static let energy = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.energy", fallback: "Energy")
          /// Frequency
          public static let frequency = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.frequency", fallback: "Frequency")
          /// Sensor
          public static let genericSensor = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.genericSensor", fallback: "Sensor")
          /// GPS
          public static let gps = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.gps", fallback: "GPS")
          /// Gyrometer
          public static let gyrometer = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.gyrometer", fallback: "Gyrometer")
          /// Humidity
          public static let humidity = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.humidity", fallback: "Humidity")
          /// Illuminance
          public static let illuminance = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.illuminance", fallback: "Illuminance")
          /// Load
          public static let load = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.load", fallback: "Load")
          /// MCU temperature
          public static let mcuTemperature = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.mcuTemperature", fallback: "MCU temperature")
          /// Percentage
          public static let percentage = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.percentage", fallback: "Percentage")
          /// Power
          public static let power = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.power", fallback: "Power")
          /// Presence
          public static let presence = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.presence", fallback: "Presence")
          /// Switch
          public static let switchValue = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.switchValue", fallback: "Switch")
          /// Temperature
          public static let temperature = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.temperature", fallback: "Temperature")
          /// Time
          public static let unixTime = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.unixTime", fallback: "Time")
          /// Voltage
          public static let voltage = L10n.tr("RemoteNodes", "remoteNodes.status.sensor.voltage", fallback: "Voltage")
        }
      }
    }
  }
  public enum Settings {
    /// Build number display with build number
    public static func build(_ p1: Any) -> String {
      return L10n.tr("Settings", "build", String(describing: p1), fallback: "Build %@")
    }
    /// Placeholder shown in split view detail when no setting is selected
    public static let selectSetting = L10n.tr("Settings", "selectSetting", fallback: "Select a setting")
    /// Navigation title for the main settings screen
    public static let title = L10n.tr("Settings", "title", fallback: "Settings")
    /// Version display prefix with version number
    public static func version(_ p1: Any) -> String {
      return L10n.tr("Settings", "version", String(describing: p1), fallback: "v%@")
    }
    public enum Appearance {
      /// MARK: Appearance (selection) screen
      public static let title = L10n.tr("Settings", "Appearance.Title", fallback: "Appearance")
      public enum Accessibility {
        /// VoiceOver announcement when a refund reverts the active theme to the default
        public static let themeReverted = L10n.tr("Settings", "Appearance.Accessibility.ThemeReverted", fallback: "Theme reverted to the default.")
        public enum Swatch {
          /// %@, dark only
          public static func darkOnly(_ p1: Any) -> String {
            return L10n.tr("Settings", "Appearance.Accessibility.Swatch.DarkOnly", String(describing: p1), fallback: "%@, dark only")
          }
          /// %@, light and dark variants
          public static func dualMode(_ p1: Any) -> String {
            return L10n.tr("Settings", "Appearance.Accessibility.Swatch.DualMode", String(describing: p1), fallback: "%@, light and dark variants")
          }
        }
        public enum ThemeCard {
          /// Previews this theme
          public static let lockedHint = L10n.tr("Settings", "Appearance.Accessibility.ThemeCard.LockedHint", fallback: "Previews this theme")
          /// Applies this theme
          public static let ownedHint = L10n.tr("Settings", "Appearance.Accessibility.ThemeCard.OwnedHint", fallback: "Applies this theme")
          /// MARK: Appearance accessibility
          public static func ownedLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Appearance.Accessibility.ThemeCard.OwnedLabel", String(describing: p1), fallback: "Theme %@, owned")
          }
          /// Theme %@, currently selected
          public static func selectedLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Appearance.Accessibility.ThemeCard.SelectedLabel", String(describing: p1), fallback: "Theme %@, currently selected")
          }
        }
      }
      public enum MoreThemes {
        /// Unlock All Themes
        public static let link = L10n.tr("Settings", "Appearance.MoreThemes.Link", fallback: "Unlock All Themes")
      }
      public enum Preview {
        /// Preview
        public static let badge = L10n.tr("Settings", "Appearance.Preview.Badge", fallback: "Preview")
        /// Dark Only
        public static let darkOnly = L10n.tr("Settings", "Appearance.Preview.DarkOnly", fallback: "Dark Only")
        /// Light and Dark
        public static let dualMode = L10n.tr("Settings", "Appearance.Preview.DualMode", fallback: "Light and Dark")
        /// One-time purchase. Includes future themes.
        public static let footnote = L10n.tr("Settings", "Appearance.Preview.Footnote", fallback: "One-time purchase. Includes future themes.")
        /// #public
        public static let sampleChannel = L10n.tr("Settings", "Appearance.Preview.SampleChannel", fallback: "#public")
        /// Signal check
        public static let sampleIncoming = L10n.tr("Settings", "Appearance.Preview.SampleIncoming", fallback: "Signal check")
        /// Test
        public static let sampleMessage = L10n.tr("Settings", "Appearance.Preview.SampleMessage", fallback: "Test")
        /// Received 2 hops away
        public static let sampleOutgoing = L10n.tr("Settings", "Appearance.Preview.SampleOutgoing", fallback: "Received 2 hops away")
        /// Alice
        public static let sampleSender = L10n.tr("Settings", "Appearance.Preview.SampleSender", fallback: "Alice")
        /// Unlock All Themes — %@
        public static func unlockButton(_ p1: Any) -> String {
          return L10n.tr("Settings", "Appearance.Preview.UnlockButton", String(describing: p1), fallback: "Unlock All Themes — %@")
        }
        /// Unlock All Themes
        public static let unlockButtonNoPrice = L10n.tr("Settings", "Appearance.Preview.UnlockButtonNoPrice", fallback: "Unlock All Themes")
        public enum Accessibility {
          /// Sample conversation preview using the %@ theme
          public static func sampleLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Appearance.Preview.Accessibility.SampleLabel", String(describing: p1), fallback: "Sample conversation preview using the %@ theme")
          }
        }
      }
      public enum Scheme {
        /// Dark
        public static let dark = L10n.tr("Settings", "Appearance.Scheme.Dark", fallback: "Dark")
        /// Light/Dark Mode
        public static let header = L10n.tr("Settings", "Appearance.Scheme.Header", fallback: "Light/Dark Mode")
        /// Light
        public static let light = L10n.tr("Settings", "Appearance.Scheme.Light", fallback: "Light")
        /// System
        public static let system = L10n.tr("Settings", "Appearance.Scheme.System", fallback: "System")
      }
      public enum Themes {
        /// All themes unlocked. Thank you for your support.
        public static let allUnlockedFooter = L10n.tr("Settings", "Appearance.Themes.AllUnlockedFooter", fallback: "All themes unlocked. Thank you for your support.")
        /// Includes all current and future themes and supports MeshCore One.
        public static let footer = L10n.tr("Settings", "Appearance.Themes.Footer", fallback: "Includes all current and future themes and supports MeshCore One.")
        /// Choose a theme
        public static let header = L10n.tr("Settings", "Appearance.Themes.Header", fallback: "Choose a theme")
        /// Theme
        public static let sectionTitle = L10n.tr("Settings", "Appearance.Themes.SectionTitle", fallback: "Theme")
        /// Selected
        public static let selected = L10n.tr("Settings", "Appearance.Themes.Selected", fallback: "Selected")
      }
    }
    public enum Feedback {
      /// MARK: Feedback screen
      public static let title = L10n.tr("Settings", "Feedback.Title", fallback: "Feedback")
      public enum Email {
        /// Email about this fork
        public static let link = L10n.tr("Settings", "Feedback.Email.Link", fallback: "Email about this fork")
      }
      public enum GitHub {
        /// Open an issue on GitHub
        public static let link = L10n.tr("Settings", "Feedback.GitHub.Link", fallback: "Open an issue on GitHub")
      }
      public enum Header {
        /// Send feedback through TestFlight or by email. Please report problems with this fork here, not to MeshCore One.
        public static let body = L10n.tr("Settings", "Feedback.Header.Body", fallback: "Send feedback through TestFlight or by email. Please report problems with this fork here, not to MeshCore One.")
      }
    }
    public enum Support {
      /// MARK: Support (purchase) screen
      public static let title = L10n.tr("Settings", "Support.Title", fallback: "Support the Developer")
      public enum Accessibility {
        /// Thank you for your tip.
        public static let tipConfirmAnnouncement = L10n.tr("Settings", "Support.Accessibility.TipConfirmAnnouncement", fallback: "Thank you for your tip.")
        public enum BundleCard {
          /// All Themes bundle, loading price
          public static let loadingLabel = L10n.tr("Settings", "Support.Accessibility.BundleCard.LoadingLabel", fallback: "All Themes bundle, loading price")
          /// Purchases the All Themes bundle
          public static let lockedHint = L10n.tr("Settings", "Support.Accessibility.BundleCard.LockedHint", fallback: "Purchases the All Themes bundle")
          /// All Themes bundle, locked, %@
          public static func lockedLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Support.Accessibility.BundleCard.LockedLabel", String(describing: p1), fallback: "All Themes bundle, locked, %@")
          }
        }
        public enum ContributionRow {
          /// Sends a thank-you tip
          public static let hint = L10n.tr("Settings", "Support.Accessibility.ContributionRow.Hint", fallback: "Sends a thank-you tip")
          /// %1$@, %2$@
          public static func label(_ p1: Any, _ p2: Any) -> String {
            return L10n.tr("Settings", "Support.Accessibility.ContributionRow.Label", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
          }
        }
        public enum ThemeCard {
          /// MARK: Support accessibility (label = identity+state, hint = action)
          public static func lockedLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Support.Accessibility.ThemeCard.LockedLabel", String(describing: p1), fallback: "Theme %@, locked")
          }
          /// Theme %@, owned
          public static func ownedLabel(_ p1: Any) -> String {
            return L10n.tr("Settings", "Support.Accessibility.ThemeCard.OwnedLabel", String(describing: p1), fallback: "Theme %@, owned")
          }
        }
      }
      public enum Bundle {
        /// Including any themes added later.
        public static let subtitle = L10n.tr("Settings", "Support.Bundle.Subtitle", fallback: "Including any themes added later.")
        /// All Themes
        public static let title = L10n.tr("Settings", "Support.Bundle.Title", fallback: "All Themes")
      }
      public enum Contact {
        /// Email the developer
        public static let link = L10n.tr("Settings", "Support.Contact.Link", fallback: "Email the developer")
      }
      public enum Contributions {
        /// Contribute %@
        public static func confirmButton(_ p1: Any) -> String {
          return L10n.tr("Settings", "Support.Contributions.ConfirmButton", String(describing: p1), fallback: "Contribute %@")
        }
        /// Tips are a thank-you and support MC1's development. They don't include any goods, services, or membership benefits.
        public static let footer = L10n.tr("Settings", "Support.Contributions.Footer", fallback: "Tips are a thank-you and support MC1's development. They don't include any goods, services, or membership benefits.")
        /// Send a %@?
        public static func highValueConfirm(_ p1: Any) -> String {
          return L10n.tr("Settings", "Support.Contributions.HighValueConfirm", String(describing: p1), fallback: "Send a %@?")
        }
        /// Tips
        public static let title = L10n.tr("Settings", "Support.Contributions.Title", fallback: "Tips")
      }
      public enum Error {
        /// Network unavailable.
        public static let networkUnavailable = L10n.tr("Settings", "Support.Error.NetworkUnavailable", fallback: "Network unavailable.")
        /// Purchases are restricted on this device. Check Screen Time content restrictions.
        public static let notEntitled = L10n.tr("Settings", "Support.Error.NotEntitled", fallback: "Purchases are restricted on this device. Check Screen Time content restrictions.")
        /// Product not found.
        public static let productNotFound = L10n.tr("Settings", "Support.Error.ProductNotFound", fallback: "Product not found.")
        /// MARK: Support error messages (mapped from StoreServiceError)
        public static let productsNotLoaded = L10n.tr("Settings", "Support.Error.ProductsNotLoaded", fallback: "Products could not be loaded.")
        /// Purchase failed: %@
        public static func purchaseFailed(_ p1: Any) -> String {
          return L10n.tr("Settings", "Support.Error.PurchaseFailed", String(describing: p1), fallback: "Purchase failed: %@")
        }
        /// This product isn't available in your region.
        public static let storefrontUnavailable = L10n.tr("Settings", "Support.Error.StorefrontUnavailable", fallback: "This product isn't available in your region.")
        /// Error shown when applying a theme the user does not own
        public static let themeNotOwned = L10n.tr("Settings", "Support.Error.ThemeNotOwned", fallback: "You don't own this theme.")
        /// In-app purchases aren't supported on this device.
        public static let unsupported = L10n.tr("Settings", "Support.Error.Unsupported", fallback: "In-app purchases aren't supported on this device.")
        /// Could not verify your purchase.
        public static let verificationFailed = L10n.tr("Settings", "Support.Error.VerificationFailed", fallback: "Could not verify your purchase.")
      }
      public enum Fork {
        /// Support the Developer screen - explains the fork and asks people to support Avi0n
        public static let body = L10n.tr("Settings", "Support.Fork.Body", fallback: "DigitainoMesh is an unofficial fork of MeshCore One, shared on TestFlight with a small group. The app is Avi0n's work; this fork only adds a few experiments on top. If you find it useful, please support Avi0n directly.")
        /// Support the Developer screen - where questions about the fork go
        public static let footer = L10n.tr("Settings", "Support.Fork.Footer", fallback: "Questions about this fork go to mesh@digitaino.com, not to Avi0n.")
        /// Support the Developer screen - link to Avi0n's GitHub Sponsors page
        public static let sponsor = L10n.tr("Settings", "Support.Fork.Sponsor", fallback: "Sponsor Avi0n on GitHub")
        /// Support the Developer screen - link to the MeshCore One repository
        public static let upstream = L10n.tr("Settings", "Support.Fork.Upstream", fallback: "MeshCore One on GitHub")
      }
      public enum Header {
        /// MeshCore One is free and open source. Unlock extra themes or leave a tip to support ongoing work.
        public static let body = L10n.tr("Settings", "Support.Header.Body", fallback: "MeshCore One is free and open source. Unlock extra themes or leave a tip to support ongoing work.")
      }
      public enum Pending {
        /// Waiting for approval. Your purchase unlocks as soon as it's approved.
        public static let banner = L10n.tr("Settings", "Support.Pending.Banner", fallback: "Waiting for approval. Your purchase unlocks as soon as it's approved.")
        /// Awaiting approval
        public static let button = L10n.tr("Settings", "Support.Pending.Button", fallback: "Awaiting approval")
      }
      public enum Refund {
        /// Request a refund
        public static let link = L10n.tr("Settings", "Support.Refund.Link", fallback: "Request a refund")
      }
      public enum Restore {
        /// Restore Purchases
        public static let button = L10n.tr("Settings", "Support.Restore.Button", fallback: "Restore Purchases")
        /// Restoring…
        public static let syncing = L10n.tr("Settings", "Support.Restore.Syncing", fallback: "Restoring…")
      }
      public enum Row {
        /// GitHub Sponsors
        public static let sideloadSubtitle = L10n.tr("Settings", "Support.Row.SideloadSubtitle", fallback: "GitHub Sponsors")
        /// Optional themes and tips
        public static let subtitle = L10n.tr("Settings", "Support.Row.Subtitle", fallback: "Optional themes and tips")
        /// Thank you for your support
        public static let supporterSubtitle = L10n.tr("Settings", "Support.Row.SupporterSubtitle", fallback: "Thank you for your support")
      }
      public enum ThankYou {
        /// Thanks for your support, it means a lot. I'll keep working on making MC1 better!
        public static let body = L10n.tr("Settings", "Support.ThankYou.Body", fallback: "Thanks for your support, it means a lot. I'll keep working on making MC1 better!")
        /// Thank you!
        public static let title = L10n.tr("Settings", "Support.ThankYou.Title", fallback: "Thank you!")
      }
      public enum Theme {
        /// MARK: Theme display names
        public static let `default` = L10n.tr("Settings", "Support.Theme.Default", fallback: "Default")
        /// Ember
        public static let ember = L10n.tr("Settings", "Support.Theme.Ember", fallback: "Ember")
        /// Fern
        public static let fern = L10n.tr("Settings", "Support.Theme.Fern", fallback: "Fern")
        /// Lavender
        public static let lavender = L10n.tr("Settings", "Support.Theme.Lavender", fallback: "Lavender")
        /// Marine
        public static let marine = L10n.tr("Settings", "Support.Theme.Marine", fallback: "Marine")
        /// Olive
        public static let olive = L10n.tr("Settings", "Support.Theme.Olive", fallback: "Olive")
        /// Spruce
        public static let spruce = L10n.tr("Settings", "Support.Theme.Spruce", fallback: "Spruce")
      }
      public enum Themes {
        /// All themes unlocked!
        public static let allUnlocked = L10n.tr("Settings", "Support.Themes.AllUnlocked", fallback: "All themes unlocked!")
        /// Owned
        public static let owned = L10n.tr("Settings", "Support.Themes.Owned", fallback: "Owned")
        /// Apply your new theme in Settings → Appearance.
        public static let purchasedFooter = L10n.tr("Settings", "Support.Themes.PurchasedFooter", fallback: "Apply your new theme in Settings → Appearance.")
        /// Themes
        public static let title = L10n.tr("Settings", "Support.Themes.Title", fallback: "Themes")
      }
    }
    public enum About {
      /// Section footer crediting the upstream project
      public static let forkFooter = L10n.tr("Settings", "about.forkFooter", fallback: "DigitainoMesh is an unofficial fork of PocketMesh by Avi0n.")
      /// Link to GitHub repository
      public static let github = L10n.tr("Settings", "about.github", fallback: "GitHub")
      /// Section header for about links
      public static let header = L10n.tr("Settings", "about.header", fallback: "About")
      /// Link to MeshCore online map
      public static let onlineMap = L10n.tr("Settings", "about.onlineMap", fallback: "MeshCore Online Map")
      /// Link to the privacy policy
      public static let privacyPolicy = L10n.tr("Settings", "about.privacyPolicy", fallback: "Privacy Policy")
      /// Link to the upstream project this app is forked from
      public static let upstream = L10n.tr("Settings", "about.upstream", fallback: "PocketMesh (Upstream)")
      /// Link to MeshCore website
      public static let website = L10n.tr("Settings", "about.website", fallback: "MeshCore Website")
    }
    public enum AdaptivePower {
      /// Label for the external amplifier picker
      public static let amplifier = L10n.tr("Settings", "adaptivePower.amplifier", fallback: "Amplifier")
      /// Shown while power is at the base step
      public static let atBase = L10n.tr("Settings", "adaptivePower.atBase", fallback: "At starting power")
      /// Label for the base output level picker
      public static let baseOutput = L10n.tr("Settings", "adaptivePower.baseOutput", fallback: "Base Output")
      /// Radio-through-amplifier chain readout - %1$d is the radio setting in dBm, %2$@ is the output in dBm
      public static func chain(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "adaptivePower.chain", p1, String(describing: p2), fallback: "Radio %1$d dBm → PA → %2$@ dBm out")
      }
      /// Shown when the device confirmed the requested TX power
      public static let confirmed = L10n.tr("Settings", "adaptivePower.confirmed", fallback: "Confirmed")
      /// Toggle label enabling adaptive TX power
      public static let enable = L10n.tr("Settings", "adaptivePower.enable", fallback: "Adaptive Power")
      /// Shown while power is escalated above base - %@ is the base step label
      public static func escalatedFrom(_ p1: Any) -> String {
        return L10n.tr("Settings", "adaptivePower.escalatedFrom", String(describing: p1), fallback: "Escalated from %@")
      }
      /// Footer shown while adaptive power is off
      public static let footer = L10n.tr("Settings", "adaptivePower.footer", fallback: "Manages TX power automatically — starts low and escalates when messages aren't repeated.")
      /// Footer shown while adaptive power is on
      public static let footerEnabled = L10n.tr("Settings", "adaptivePower.footerEnabled", fallback: "Starts at your base output level and escalates when messages aren't repeated. Power stays at the level that worked until you reset or reconnect.")
      /// Section header for adaptive TX power
      public static let header = L10n.tr("Settings", "adaptivePower.header", fallback: "Adaptive Power")
      /// Badge marking a manually selected power level
      public static let manual = L10n.tr("Settings", "adaptivePower.manual", fallback: "Manual")
      /// Shown when the device reports a different TX power - %d is the reported dBm
      public static func mismatch(_ p1: Int) -> String {
        return L10n.tr("Settings", "adaptivePower.mismatch", p1, fallback: "Mismatch: radio at %d dBm")
      }
      /// Shown when the device never confirmed the requested TX power
      public static let notConfirmed = L10n.tr("Settings", "adaptivePower.notConfirmed", fallback: "Radio did not confirm")
      /// Shown before any TX power has been confirmed by the device
      public static let notVerified = L10n.tr("Settings", "adaptivePower.notVerified", fallback: "Not yet verified")
      /// Button returning power to the base step
      public static let reset = L10n.tr("Settings", "adaptivePower.reset", fallback: "Reset")
      /// Power step label - %1$@ is the output power, %2$@ is the output in dBm
      public static func stepLabel(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Settings", "adaptivePower.stepLabel", String(describing: p1), String(describing: p2), fallback: "%1$@ (%2$@ dBm)")
      }
      public enum Amplifier {
        /// Amplifier option: no external amplifier
        public static let builtIn = L10n.tr("Settings", "adaptivePower.amplifier.builtIn", fallback: "None (built-in radio only)")
        /// Amplifier option for a flat gain - %d is the gain in dB
        public static func custom(_ p1: Int) -> String {
          return L10n.tr("Settings", "adaptivePower.amplifier.custom", p1, fallback: "Custom +%d dB")
        }
        /// Amplifier option: Heltec V4, measured curve
        public static let heltecV4 = L10n.tr("Settings", "adaptivePower.amplifier.heltecV4", fallback: "Heltec V4 (measured)")
        /// Amplifier option: WisMesh Pocket 1W, measured curve
        public static let pocket1W = L10n.tr("Settings", "adaptivePower.amplifier.pocket1W", fallback: "WisMesh Pocket 1W (measured)")
      }
    }
    public enum AdvancedRadio {
      /// Button to apply radio settings
      public static let apply = L10n.tr("Settings", "advancedRadio.apply", fallback: "Apply Radio Settings")
      /// Label for bandwidth picker
      public static let bandwidth = L10n.tr("Settings", "advancedRadio.bandwidth", fallback: "Bandwidth (kHz)")
      /// Label for coding rate picker
      public static let codingRate = L10n.tr("Settings", "advancedRadio.codingRate", fallback: "Coding Rate")
      /// Footer warning about incorrect radio settings
      public static let footer = L10n.tr("Settings", "advancedRadio.footer", fallback: "Warning: Incorrect settings may prevent communication with other mesh devices.")
      /// Label for frequency input
      public static let frequency = L10n.tr("Settings", "advancedRadio.frequency", fallback: "Frequency (MHz)")
      /// Placeholder for frequency text field
      public static let frequencyPlaceholder = L10n.tr("Settings", "advancedRadio.frequencyPlaceholder", fallback: "MHz")
      /// Footer when Repeat Mode is on: frequency is owned by Repeat Mode.
      public static let frequencyRepeatModeFooter = L10n.tr("Settings", "advancedRadio.frequencyRepeatModeFooter", fallback: "Frequency is set by Repeat Mode.")
      /// Section header for manual radio parameters on Settings → Radio.
      public static let header = L10n.tr("Settings", "advancedRadio.header", fallback: "Advanced")
      /// Error message for invalid input
      public static let invalidInput = L10n.tr("Settings", "advancedRadio.invalidInput", fallback: "Invalid input values or device not connected")
      /// Label for spreading factor picker
      public static let spreadingFactor = L10n.tr("Settings", "advancedRadio.spreadingFactor", fallback: "Spreading Factor")
      /// Label for TX power input
      public static let txPower = L10n.tr("Settings", "advancedRadio.txPower", fallback: "TX Power (dBm)")
      /// Placeholder for TX power text field
      public static let txPowerPlaceholder = L10n.tr("Settings", "advancedRadio.txPowerPlaceholder", fallback: "dBm")
      public enum Accessibility {
        /// Accessibility hint for bandwidth picker
        public static let bandwidthHint = L10n.tr("Settings", "advancedRadio.accessibility.bandwidthHint", fallback: "Lower values increase range but decrease speed")
        /// Accessibility label for bandwidth picker options - %@ is formatted bandwidth value
        public static func bandwidthLabel(_ p1: Any) -> String {
          return L10n.tr("Settings", "advancedRadio.accessibility.bandwidthLabel", String(describing: p1), fallback: "%@ kilohertz")
        }
        /// Accessibility hint for coding rate picker
        public static let codingRateHint = L10n.tr("Settings", "advancedRadio.accessibility.codingRateHint", fallback: "Higher values add error correction but decrease speed")
        /// Accessibility label for coding rate picker options - %d is the rate value
        public static func codingRateLabel(_ p1: Int) -> String {
          return L10n.tr("Settings", "advancedRadio.accessibility.codingRateLabel", p1, fallback: "Coding rate %d")
        }
        /// Accessibility hint for spreading factor picker
        public static let spreadingFactorHint = L10n.tr("Settings", "advancedRadio.accessibility.spreadingFactorHint", fallback: "Higher values increase range but decrease speed")
        /// Accessibility label for spreading factor picker options - %d is the factor value
        public static func spreadingFactorLabel(_ p1: Int) -> String {
          return L10n.tr("Settings", "advancedRadio.accessibility.spreadingFactorLabel", p1, fallback: "Spreading factor %d")
        }
      }
    }
    public enum AdvancedSettings {
      /// Label for the advanced settings navigation row
      public static let title = L10n.tr("Settings", "advancedSettings.title", fallback: "Advanced Settings")
    }
    public enum Alert {
      public enum Error {
        /// Alert title for generic errors
        public static let title = L10n.tr("Settings", "alert.error.title", fallback: "Error")
      }
      public enum Retry {
        /// Alert title for connection errors
        public static let connectionError = L10n.tr("Settings", "alert.retry.connectionError", fallback: "Connection Error")
        /// Alert message when max retries exceeded
        public static let ensureConnected = L10n.tr("Settings", "alert.retry.ensureConnected", fallback: "Please ensure your device is connected.")
        /// Fallback message for retry alerts when error description is unavailable
        public static let fallbackMessage = L10n.tr("Settings", "alert.retry.fallbackMessage", fallback: "Please ensure device is connected and try again.")
        /// Button to retry the operation
        public static let retry = L10n.tr("Settings", "alert.retry.retry", fallback: "Retry")
        /// Alert title when max retries exceeded
        public static let unableToSave = L10n.tr("Settings", "alert.retry.unableToSave", fallback: "Unable to Save Setting")
      }
    }
    public enum AppSettings {
      /// Section header for app-level settings
      public static let header = L10n.tr("Settings", "appSettings.header", fallback: "App Settings")
    }
    public enum BatteryCurve {
      /// Option for custom battery curve
      public static let custom = L10n.tr("Settings", "batteryCurve.custom", fallback: "Custom")
      /// Disclosure group label for editing values
      public static let editValues = L10n.tr("Settings", "batteryCurve.editValues", fallback: "Edit Values")
      /// Footer explaining battery curve configuration
      public static let footer = L10n.tr("Settings", "batteryCurve.footer", fallback: "Configure the voltage-to-percentage curve for your device's battery.")
      /// Section header for battery curve
      public static let header = L10n.tr("Settings", "batteryCurve.header", fallback: "Battery Curve")
      /// Unit label for millivolts
      public static let mv = L10n.tr("Settings", "batteryCurve.mV", fallback: "mV")
      /// Label for preset picker
      public static let preset = L10n.tr("Settings", "batteryCurve.preset", fallback: "Preset")
      public enum Accessibility {
        /// Accessibility hint for voltage text field
        public static let voltageHint = L10n.tr("Settings", "batteryCurve.accessibility.voltageHint", fallback: "Enter the expected voltage at this charge level")
        /// Accessibility label for voltage text field - %d is the percentage level
        public static func voltageLabel(_ p1: Int) -> String {
          return L10n.tr("Settings", "batteryCurve.accessibility.voltageLabel", p1, fallback: "Voltage at %d percent")
        }
        /// Accessibility value for voltage text field - %d is the millivolt value
        public static func voltageValue(_ p1: Int) -> String {
          return L10n.tr("Settings", "batteryCurve.accessibility.voltageValue", p1, fallback: "%d millivolts")
        }
      }
      public enum Validation {
        /// Validation error for non-descending values
        public static let notDescending = L10n.tr("Settings", "batteryCurve.validation.notDescending", fallback: "Values must be in descending order")
        /// Validation error for value out of range - %d is the percentage level
        public static func outOfRange(_ p1: Int) -> String {
          return L10n.tr("Settings", "batteryCurve.validation.outOfRange", p1, fallback: "Value at %d%% must be 1000-99999 mV")
        }
      }
    }
    public enum BleStatus {
      /// Accessibility label for BLE status indicator
      public static let accessibilityLabel = L10n.tr("Settings", "bleStatus.accessibilityLabel", fallback: "Bluetooth connection status")
      /// Accessibility text combining a descriptive prefix and connection state or context; arguments may themselves contain a radio name and status
      public static func accessibilityValue(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Settings", "bleStatus.accessibilityValue", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
      }
      /// Menu item to cancel the current connection request
      public static let cancelConnection = L10n.tr("Settings", "bleStatus.cancelConnection", fallback: "Cancel Connection")
      /// Menu item to change the connected device
      public static let changeDevice = L10n.tr("Settings", "bleStatus.changeDevice", fallback: "Change Device")
      /// Menu item to disconnect from the current device
      public static let disconnect = L10n.tr("Settings", "bleStatus.disconnect", fallback: "Disconnect")
      /// Label shown in BLE status menu when repeat mode is active
      public static let repeatModeActive = L10n.tr("Settings", "bleStatus.repeatModeActive", fallback: "Repeat Mode Active")
      /// Menu item to send a flood advertisement
      public static let sendFloodAdvert = L10n.tr("Settings", "bleStatus.sendFloodAdvert", fallback: "Send Flood Advert")
      /// Menu item to send a zero-hop advertisement
      public static let sendZeroHopAdvert = L10n.tr("Settings", "bleStatus.sendZeroHopAdvert", fallback: "Send Zero-Hop Advert")
      /// Menu item to stop automatic reconnection until another explicit connection
      public static let stopReconnecting = L10n.tr("Settings", "bleStatus.stopReconnecting", fallback: "Stop Reconnecting")
      public enum AccessibilityHint {
        /// Accessibility hint when connected
        public static let connected = L10n.tr("Settings", "bleStatus.accessibilityHint.connected", fallback: "Shows device connection options")
        /// Accessibility hint when disconnected
        public static let disconnected = L10n.tr("Settings", "bleStatus.accessibilityHint.disconnected", fallback: "Double tap to connect device")
      }
      public enum SendFloodAdvert {
        /// Accessibility hint for flood advert button
        public static let hint = L10n.tr("Settings", "bleStatus.sendFloodAdvert.hint", fallback: "Floods advertisement across entire mesh")
      }
      public enum SendZeroHopAdvert {
        /// Accessibility hint for zero-hop advert button
        public static let hint = L10n.tr("Settings", "bleStatus.sendZeroHopAdvert.hint", fallback: "Broadcasts to direct neighbors only")
      }
      public enum Status {
        /// Status shown when device is connected but not ready
        public static let connected = L10n.tr("Settings", "bleStatus.status.connected", fallback: "Connected")
        /// Status shown when device is connecting
        public static let connecting = L10n.tr("Settings", "bleStatus.status.connecting", fallback: "Connecting...")
        /// Status shown when device is disconnected
        public static let disconnected = L10n.tr("Settings", "bleStatus.status.disconnected", fallback: "Disconnected")
        /// Status shown when device is ready
        public static let ready = L10n.tr("Settings", "bleStatus.status.ready", fallback: "Ready")
        /// Status shown while reconnecting to the selected device
        public static let reconnecting = L10n.tr("Settings", "bleStatus.status.reconnecting", fallback: "Reconnecting…")
        /// Status shown when device is syncing data
        public static let syncing = L10n.tr("Settings", "bleStatus.status.syncing", fallback: "Syncing")
        /// Status shown while automatic reconnection remains enabled between attempts
        public static let waitingToReconnect = L10n.tr("Settings", "bleStatus.status.waitingToReconnect", fallback: "Waiting to Reconnect")
      }
    }
    public enum Blocking {
      /// Location: BlockingSection.swift - Purpose: Channel senders row
      public static let channelSenders = L10n.tr("Settings", "blocking.channelSenders", fallback: "Channel Senders")
      /// Location: BlockingSection.swift - Purpose: Contacts row
      public static let contacts = L10n.tr("Settings", "blocking.contacts", fallback: "Contacts")
      /// Location: BlockingSection.swift - Purpose: Section header
      public static let header = L10n.tr("Settings", "blocking.header", fallback: "Blocking")
      public enum ChannelSenders {
        /// Location: BlockedChannelSendersView.swift - Purpose: Navigation title
        public static let title = L10n.tr("Settings", "blocking.channelSenders.title", fallback: "Blocked Channel Senders")
        public enum Empty {
          /// Location: BlockedChannelSendersView.swift - Purpose: Empty state description
          public static let description = L10n.tr("Settings", "blocking.channelSenders.empty.description", fallback: "Channel sender names you block will appear here.")
          /// Location: BlockedChannelSendersView.swift - Purpose: Empty state title
          public static let title = L10n.tr("Settings", "blocking.channelSenders.empty.title", fallback: "No Blocked Users")
        }
      }
    }
    public enum BlocksAndFilters {
      /// Blocks & Filters
      public static let title = L10n.tr("Settings", "blocksAndFilters.title", fallback: "Blocks & Filters")
    }
    public enum Bluetooth {
      /// Button to change the device display name
      public static let changeDisplayName = L10n.tr("Settings", "bluetooth.changeDisplayName", fallback: "Change Display Name")
      /// Button to change the PIN
      public static let changePin = L10n.tr("Settings", "bluetooth.changePin", fallback: "Change PIN")
      /// Label showing current PIN
      public static let currentPin = L10n.tr("Settings", "bluetooth.currentPin", fallback: "Current PIN")
      /// Footer explaining default PIN
      public static let defaultPinFooter = L10n.tr("Settings", "bluetooth.defaultPinFooter", fallback: "Default PIN is 123456. Devices with screens show their own PIN.")
      /// Section header for Bluetooth settings
      public static let header = L10n.tr("Settings", "bluetooth.header", fallback: "Bluetooth")
      /// Placeholder for PIN text field
      public static let pinPlaceholder = L10n.tr("Settings", "bluetooth.pinPlaceholder", fallback: "6-digit PIN")
      /// Label for PIN type picker
      public static let pinType = L10n.tr("Settings", "bluetooth.pinType", fallback: "PIN Type")
      /// Button to set the PIN
      public static let setPin = L10n.tr("Settings", "bluetooth.setPin", fallback: "Set PIN")
      public enum Alert {
        /// Button to confirm change
        public static let change = L10n.tr("Settings", "bluetooth.alert.change", fallback: "Change")
        public enum ChangePin {
          /// Alert message for changing PIN
          public static let message = L10n.tr("Settings", "bluetooth.alert.changePin.message", fallback: "Enter a new 6-digit PIN. The device will reboot to apply the change.")
          /// Alert title for changing custom PIN
          public static let title = L10n.tr("Settings", "bluetooth.alert.changePin.title", fallback: "Change Custom PIN")
        }
        public enum ChangePinType {
          /// Alert message for PIN type change
          public static let message = L10n.tr("Settings", "bluetooth.alert.changePinType.message", fallback: "The device will reboot to apply the change.")
          /// Alert title for confirming PIN type change
          public static let title = L10n.tr("Settings", "bluetooth.alert.changePinType.title", fallback: "Change PIN Type?")
        }
        public enum SetPin {
          /// Alert message for setting PIN
          public static let message = L10n.tr("Settings", "bluetooth.alert.setPin.message", fallback: "Enter a 6-digit PIN. The device will reboot to apply the change.")
          /// Alert title for setting custom PIN
          public static let title = L10n.tr("Settings", "bluetooth.alert.setPin.title", fallback: "Set Custom PIN")
        }
      }
      public enum Error {
        /// Error for invalid PIN format
        public static let invalidPin = L10n.tr("Settings", "bluetooth.error.invalidPin", fallback: "PIN must be a 6-digit number between 100000 and 999999")
      }
      public enum PinType {
        /// PIN type option for custom PIN
        public static let custom = L10n.tr("Settings", "bluetooth.pinType.custom", fallback: "Custom PIN")
        /// PIN type option for default PIN
        public static let `default` = L10n.tr("Settings", "bluetooth.pinType.default", fallback: "Default")
      }
    }
    public enum Chart {
      /// Accessibility label for battery curve chart
      public static let accessibility = L10n.tr("Settings", "chart.accessibility", fallback: "Battery discharge curve showing voltage at each percentage level")
      /// Chart X axis label
      public static let percent = L10n.tr("Settings", "chart.percent", fallback: "Percent")
      /// Chart Y axis label
      public static let voltage = L10n.tr("Settings", "chart.voltage", fallback: "Voltage (V)")
    }
    public enum ChatSettings {
      /// Navigation title for chat settings page
      public static let title = L10n.tr("Settings", "chatSettings.title", fallback: "Chats")
    }
    public enum ConfigExport {
      /// Channels
      public static let channels = L10n.tr("Settings", "configExport.channels", fallback: "Channels")
      /// Contacts
      public static let contacts = L10n.tr("Settings", "configExport.contacts", fallback: "Contacts")
      /// Export navigation row label
      public static let export = L10n.tr("Settings", "configExport.export", fallback: "Export Config")
      /// Export full config button
      public static let exportFull = L10n.tr("Settings", "configExport.exportFull", fallback: "Export Full Config")
      /// Export selected sections button
      public static let exportSelected = L10n.tr("Settings", "configExport.exportSelected", fallback: "Export Selected Sections")
      /// Export option: build the file from what this phone has stored instead of reading the radio
      public static let fromRecords = L10n.tr("Settings", "configExport.fromRecords", fallback: "From This Phone's Records")
      /// Toggle labels for export sections
      public static let nodeIdentity = L10n.tr("Settings", "configExport.nodeIdentity", fallback: "Node Identity (Name & Keys)")
      /// Other Settings
      public static let otherSettings = L10n.tr("Settings", "configExport.otherSettings", fallback: "Other Settings")
      /// Position
      public static let positionSettings = L10n.tr("Settings", "configExport.positionSettings", fallback: "Position")
      /// Radio Settings
      public static let radioSettings = L10n.tr("Settings", "configExport.radioSettings", fallback: "Radio Settings")
      /// Section footer explaining config export/import
      public static let sectionFooter = L10n.tr("Settings", "configExport.sectionFooter", fallback: "Export or import device settings, channels, and contacts as a JSON file.")
      /// Section title for config export/import
      public static let sectionTitle = L10n.tr("Settings", "configExport.sectionTitle", fallback: "Device Configuration")
      /// Select all toggle label
      public static let selectAll = L10n.tr("Settings", "configExport.selectAll", fallback: "Select All")
      /// Export screen navigation title
      public static let title = L10n.tr("Settings", "configExport.title", fallback: "Export Configuration")
      public enum Channels {
        /// All channels and their encryption keys
        public static let description = L10n.tr("Settings", "configExport.channels.description", fallback: "All channels and their encryption keys")
      }
      public enum Contacts {
        /// Names, keys, and last known positions
        public static let description = L10n.tr("Settings", "configExport.contacts.description", fallback: "Names, keys, and last known positions")
      }
      public enum FromRecords {
        /// Builds the file from what this phone holds, so it works without the radio the records came from. Never includes the private key.
        public static let description = L10n.tr("Settings", "configExport.fromRecords.description", fallback: "Builds the file from what this phone holds, so it works without the radio the records came from. Never includes the private key.")
      }
      public enum NodeIdentity {
        /// Device name, public key, and private key
        public static let description = L10n.tr("Settings", "configExport.nodeIdentity.description", fallback: "Device name, public key, and private key")
      }
      public enum OtherSettings {
        /// Contact permissions, location sharing
        public static let description = L10n.tr("Settings", "configExport.otherSettings.description", fallback: "Contact permissions, location sharing")
      }
      public enum PositionSettings {
        /// Latitude and longitude
        public static let description = L10n.tr("Settings", "configExport.positionSettings.description", fallback: "Latitude and longitude")
      }
      public enum RadioSettings {
        /// Frequency, bandwidth, spreading factor, coding rate, TX power
        public static let description = L10n.tr("Settings", "configExport.radioSettings.description", fallback: "Frequency, bandwidth, spreading factor, coding rate, TX power")
      }
    }
    public enum ConfigImport {
      /// Apply button label
      public static let applyButton = L10n.tr("Settings", "configImport.applyButton", fallback: "Apply to Device")
      /// Apply button label (additive only — channels/contacts)
      public static let applyButtonAdd = L10n.tr("Settings", "configImport.applyButtonAdd", fallback: "Add to Device")
      /// Apply button label (overwrite settings)
      public static let applyButtonOverwrite = L10n.tr("Settings", "configImport.applyButtonOverwrite", fallback: "Overwrite Settings")
      /// Import cancelled
      public static let cancelled = L10n.tr("Settings", "configImport.cancelled", fallback: "Import was cancelled.")
      /// Import cancelled after one or more settings were already written to the device
      public static let cancelledPartial = L10n.tr("Settings", "configImport.cancelledPartial", fallback: "Import cancelled, but some settings were already written to the device. Review the device's configuration.")
      /// Channel count (param: integer)
      public static func channelCount(_ p1: Int) -> String {
        return L10n.tr("Settings", "configImport.channelCount", p1, fallback: "Will add/update %d channels on device")
      }
      /// Confirmation note - %1$d is a count, %2$@ lists channel names
      public static func channelsBeyondCapacity(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.channelsBeyondCapacity", p1, String(describing: p2), fallback: "%1$d of your channel(s) sit in slots this radio does not have and will be left off: %2$@")
      }
      /// Confirmation note - %1$d is a count, %2$@ lists channel names
      public static func channelsBlocked(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.channelsBlocked", p1, String(describing: p2), fallback: "%1$d of your channel(s) will be left off, as this radio has its own channel in their slot: %2$@")
      }
      /// Confirmation note - %1$d is a count, %2$@ lists channel names
      public static func channelsRelocated(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.channelsRelocated", p1, String(describing: p2), fallback: "%1$d of this radio's own channel(s) will move to another slot: %2$@")
      }
      /// Confirmation note - %1$d is a count, %2$@ lists channel names
      public static func channelsRemoved(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.channelsRemoved", p1, String(describing: p2), fallback: "%1$d of this radio's own channel(s) will be removed, as no free slot is left: %2$@")
      }
      /// Interrupted identity import recovery
      public static func confirmIdentityRecovery(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.confirmIdentityRecovery", String(describing: p1), fallback: "This will replace the identity of the radio reached at %@ using the private key in the selected file. The configuration import will not continue.")
      }
      /// Confirmation alert message (param: device name)
      public static func confirmMessage(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.confirmMessage", String(describing: p1), fallback: "This will merge the selected settings into %@. Existing channels and contacts will be updated or added.")
      }
      /// Confirmation alert message (additive only, param: device name)
      public static func confirmMessageAdd(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.confirmMessageAdd", String(describing: p1), fallback: "This will add channels and contacts to %@. Existing data will not be removed.")
      }
      /// Confirmation alert message (mixed, param: device name)
      public static func confirmMessageMixed(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.confirmMessageMixed", String(describing: p1), fallback: "This will overwrite settings and add channels/contacts on %@.")
      }
      /// Confirmation alert message (overwrite only, param: device name)
      public static func confirmMessageOverwrite(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.confirmMessageOverwrite", String(describing: p1), fallback: "This will overwrite the selected settings on %@. Current values will be replaced.")
      }
      /// Confirmation alert title
      public static let confirmTitle = L10n.tr("Settings", "configImport.confirmTitle", fallback: "Apply Configuration?")
      /// Confirmation alert title (additive only)
      public static let confirmTitleAdd = L10n.tr("Settings", "configImport.confirmTitleAdd", fallback: "Add to Device?")
      /// Confirmation alert title when retrying an interrupted identity import
      public static let confirmTitleIdentityRecovery = L10n.tr("Settings", "configImport.confirmTitleIdentityRecovery", fallback: "Replace Radio Identity?")
      /// Confirmation alert title (overwrite settings)
      public static let confirmTitleOverwrite = L10n.tr("Settings", "configImport.confirmTitleOverwrite", fallback: "Overwrite Settings?")
      /// Location: NodeConfigImportViewModel.swift - confirmation note listing contacts the radio has no free slot for; %d count, %@ names
      public static func contactCapacityDropped(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.contactCapacityDropped", p1, String(describing: p2), fallback: "%d contact(s) will be skipped because this radio has no free slots left for them: %@")
      }
      /// Location: NodeConfigImportViewModel.swift - confirmation note listing contacts whose file coordinates were unusable; %d count, %@ names
      public static func contactCoordinateFallback(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Settings", "configImport.contactCoordinateFallback", p1, String(describing: p2), fallback: "%d contact(s) have an unusable location in this file and will be imported without one: %@")
      }
      /// Contact count (param: integer)
      public static func contactCount(_ p1: Int) -> String {
        return L10n.tr("Settings", "configImport.contactCount", p1, fallback: "Will add/update %d contacts on device")
      }
      /// Current: %@
      public static func current(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.current", String(describing: p1), fallback: "Current: %@")
      }
      /// Import failed after one or more settings were already written; %@ is the underlying error message
      public static func failedPartial(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.failedPartial", String(describing: p1), fallback: "%@ Some settings may have already been written to the device. Review the device's configuration.")
      }
      /// Interrupted identity import recovery
      public static func identityOutcomeUnknown(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.identityOutcomeUnknown", String(describing: p1), fallback: "The connection was interrupted while importing the identity on %@. The radio may have changed identity. The configuration import was not completed.")
      }
      /// Interrupted identity import recovery
      public static let identityRecoveryComplete = L10n.tr("Settings", "configImport.identityRecoveryComplete", fallback: "The identity was reapplied. The configuration import was not completed. Import the file again to apply its other settings.")
      /// Interrupted identity import recovery
      public static let identityRecoveryKeyRequired = L10n.tr("Settings", "configImport.identityRecoveryKeyRequired", fallback: "Select a configuration file containing the private key to retry identity import.")
      /// Import navigation row label
      public static let importConfig = L10n.tr("Settings", "configImport.importConfig", fallback: "Import Config")
      /// Import success
      public static let importSuccess = L10n.tr("Settings", "configImport.importSuccess", fallback: "Configuration imported successfully")
      /// Toggle allowing the radio's own channels to move out of the slots your channels belong in
      public static let makeRoom = L10n.tr("Settings", "configImport.makeRoom", fallback: "Make Room for Your Channels")
      /// New: %@
      public static func new(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.new", String(describing: p1), fallback: "New: %@")
      }
      /// Private key warning
      public static let privateKeyWarning = L10n.tr("Settings", "configImport.privateKeyWarning", fallback: "This will replace the node's cryptographic identity")
      /// Proximity warning
      public static let proximityWarning = L10n.tr("Settings", "configImport.proximityWarning", fallback: "Keep devices close together during import")
      /// Radio settings change warning
      public static let radioWarning = L10n.tr("Settings", "configImport.radioWarning", fallback: "Changing radio settings will disconnect from the current mesh network")
      /// Interrupted identity import recovery
      public static let retryIdentityImport = L10n.tr("Settings", "configImport.retryIdentityImport", fallback: "Retry Identity Import")
      /// Select file button
      public static let selectFile = L10n.tr("Settings", "configImport.selectFile", fallback: "Select JSON File")
      /// Import progress: importing a channel (param: channel name)
      public static func stepChannel(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.stepChannel", String(describing: p1), fallback: "Importing channel: %@")
      }
      /// Progress step - %d is the channel slot number being emptied
      public static func stepClearChannelSlot(_ p1: Int) -> String {
        return L10n.tr("Settings", "configImport.stepClearChannelSlot", p1, fallback: "Freeing channel slot %d")
      }
      /// Import progress: importing a contact (param: contact name)
      public static func stepContact(_ p1: Any) -> String {
        return L10n.tr("Settings", "configImport.stepContact", String(describing: p1), fallback: "Importing contact: %@")
      }
      /// Import progress: setting the node name
      public static let stepNodeName = L10n.tr("Settings", "configImport.stepNodeName", fallback: "Setting node name")
      /// Import progress: applying other parameters
      public static let stepOtherParameters = L10n.tr("Settings", "configImport.stepOtherParameters", fallback: "Setting other parameters")
      /// Import progress: applying position
      public static let stepPosition = L10n.tr("Settings", "configImport.stepPosition", fallback: "Setting position")
      /// Import progress: importing the private key
      public static let stepPrivateKey = L10n.tr("Settings", "configImport.stepPrivateKey", fallback: "Importing private key")
      /// Import progress: applying radio parameters
      public static let stepRadioParameters = L10n.tr("Settings", "configImport.stepRadioParameters", fallback: "Setting radio parameters")
      /// Import progress: setting TX power
      public static let stepTxPower = L10n.tr("Settings", "configImport.stepTxPower", fallback: "Setting TX power")
      /// Generic device-name fallback used in confirmation messages when the node has no name
      public static let thisDevice = L10n.tr("Settings", "configImport.thisDevice", fallback: "this device")
      /// Import screen navigation title
      public static let title = L10n.tr("Settings", "configImport.title", fallback: "Import Configuration")
      public enum CopyFromRecords {
        /// Intro on the Copy to This Radio screen
        public static let intro = L10n.tr("Settings", "configImport.copyFromRecords.intro", fallback: "Writes the contacts, channels and settings this phone holds for you onto the connected radio. Each channel goes back into its own slot, so its messages stay with it. The private key is not included.")
        /// Shown while the app reads the connected radio to work out what would be copied
        public static let loading = L10n.tr("Settings", "configImport.copyFromRecords.loading", fallback: "Checking this radio…")
        /// Button that closes the Copy to This Radio offer without copying
        public static let notNow = L10n.tr("Settings", "configImport.copyFromRecords.notNow", fallback: "Not Now")
        /// Intro when the screen opens by itself after a radio takes on your node's key - %@ is the node's name
        public static func swapIntro(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.copyFromRecords.swapIntro", String(describing: p1), fallback: "This radio has taken on %@. Copy the contacts, channels and settings this phone holds for it, so the radio can reach everyone you talk to. Nothing is written until you confirm.")
        }
        /// Settings row and screen title: write this phone's records of your node (contacts, channels, settings) onto the connected radio
        public static let title = L10n.tr("Settings", "configImport.copyFromRecords.title", fallback: "Copy to This Radio")
      }
      public enum Error {
        /// Validation error: not enough free contact slots (params: needed count, available count)
        public static func contactCapacityExceeded(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Settings", "configImport.error.contactCapacityExceeded", p1, p2, fallback: "Import needs %d free contact slot(s) but only %d remain on the device")
        }
        /// Validation error: contact coordinate invalid (params: contact name, field label)
        public static func contactCoordinateInvalid(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "configImport.error.contactCoordinateInvalid", String(describing: p1), String(describing: p2), fallback: "Contact \"%@\" %@ has an invalid or out-of-range coordinate")
        }
        /// Validation error: channel secret wrong length (params: channel index, hex char count)
        public static func invalidChannelSecret(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Settings", "configImport.error.invalidChannelSecret", p1, p2, fallback: "Channel %1$lld has invalid secret (%2$lld hex chars, expected 32)")
        }
        /// Validation error: contact public key malformed (param: contact name)
        public static func invalidContactPublicKey(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.error.invalidContactPublicKey", String(describing: p1), fallback: "Contact \"%@\" has an invalid public key")
        }
        /// Validation error: contact has an invalid routing path (param: contact name)
        public static func invalidOutPath(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.error.invalidOutPath", String(describing: p1), fallback: "Contact \"%@\" has an invalid routing path")
        }
        /// Validation error: unsupported path hash mode (params: contact name, mode value)
        public static func invalidPathHashMode(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Settings", "configImport.error.invalidPathHashMode", String(describing: p1), p2, fallback: "Contact \"%1$@\" has unsupported path hash mode %2$lld (expected 0, 1, or 2)")
        }
        /// Validation error: private key wrong length (params: hex char count, expected hex char count)
        public static func invalidPrivateKey(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Settings", "configImport.error.invalidPrivateKey", p1, p2, fallback: "Invalid private key (%1$lld hex chars, expected %2$lld)")
        }
        /// Validation error: no empty channel slot left (param: channel name)
        public static func noAvailableChannelSlot(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.error.noAvailableChannelSlot", String(describing: p1), fallback: "No empty channel slot available for \"%@\"")
        }
        /// Validation error: invalid coordinate (param: field label)
        public static func positionInvalid(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.error.positionInvalid", String(describing: p1), fallback: "%@ has an invalid or out-of-range coordinate")
        }
        /// Validation error: value outside radio's supported range (param: field label)
        public static func radioOutOfRange(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.error.radioOutOfRange", String(describing: p1), fallback: "%@ is outside the radio's supported range")
        }
      }
      public enum Field {
        /// Validation field label: radio bandwidth
        public static let bandwidth = L10n.tr("Settings", "configImport.field.bandwidth", fallback: "Bandwidth")
        /// Validation field label: coding rate
        public static let codingRate = L10n.tr("Settings", "configImport.field.codingRate", fallback: "Coding rate")
        /// Validation field label: radio frequency
        public static let frequency = L10n.tr("Settings", "configImport.field.frequency", fallback: "Frequency")
        /// Validation field label: latitude
        public static let latitude = L10n.tr("Settings", "configImport.field.latitude", fallback: "Latitude")
        /// Validation field label: longitude
        public static let longitude = L10n.tr("Settings", "configImport.field.longitude", fallback: "Longitude")
        /// Validation field label: spreading factor
        public static let spreadingFactor = L10n.tr("Settings", "configImport.field.spreadingFactor", fallback: "Spreading factor")
        /// Validation field label: TX power
        public static let txPower = L10n.tr("Settings", "configImport.field.txPower", fallback: "TX power")
      }
      public enum MakeRoom {
        /// Footer under the Make Room toggle - %@ lists your channels whose slots hold one of this radio's own channels
        public static func footer(_ p1: Any) -> String {
          return L10n.tr("Settings", "configImport.makeRoom.footer", String(describing: p1), fallback: "This radio has its own channels in the slots of %@. Turn this on to move them to free slots, or remove them when none are left, so yours go back where their messages are.")
        }
      }
    }
    public enum Connection {
      /// Settings row, page title, and phone address header
      public static let header = L10n.tr("Settings", "connection.header", fallback: "Connection")
      public enum Link {
        /// VoiceOver label for the Bluetooth info button
        public static let bluetoothInfo = L10n.tr("Settings", "connection.link.bluetoothInfo", fallback: "Bluetooth info")
        /// VoiceOver value for the link that is in use
        public static let inUse = L10n.tr("Settings", "connection.link.inUse", fallback: "In use")
        /// Header for the radio Wi-Fi group on the Wi-Fi page
        public static let radioWiFi = L10n.tr("Settings", "connection.link.radioWiFi", fallback: "Radio Wi-Fi")
        /// VoiceOver hint for switching to the other link
        public static let switchHint = L10n.tr("Settings", "connection.link.switchHint", fallback: "Switches the link to the radio")
        /// VoiceOver value while a switch to that link is in progress
        public static let switching = L10n.tr("Settings", "connection.link.switching", fallback: "Switching")
        /// Spoken name of the Wi-Fi link and the Wi-Fi page title
        public static let wifi = L10n.tr("Settings", "connection.link.wifi", fallback: "Wi-Fi")
        /// VoiceOver label for the Wi-Fi info button
        public static let wifiInfo = L10n.tr("Settings", "connection.link.wifiInfo", fallback: "Wi-Fi info")
      }
    }
    public enum DangerZone {
      /// Button to factory reset the device
      public static let factoryReset = L10n.tr("Settings", "dangerZone.factoryReset", fallback: "Factory Reset Device")
      /// Footer explaining factory reset
      public static let footer = L10n.tr("Settings", "dangerZone.footer", fallback: "Factory reset erases all contacts, messages, and settings on the device.")
      /// Button to forget/unpair the device
      public static let forgetDevice = L10n.tr("Settings", "dangerZone.forgetDevice", fallback: "Forget Device")
      /// Section header for danger zone
      public static let header = L10n.tr("Settings", "dangerZone.header", fallback: "Danger Zone")
      /// Label shown after successful removal
      public static let removed = L10n.tr("Settings", "dangerZone.removed", fallback: "Nodes Removed")
      /// Button to remove non-favorite nodes
      public static let removeUnfavorited = L10n.tr("Settings", "dangerZone.removeUnfavorited", fallback: "Remove Non-Favorite Nodes")
      /// Text shown while removing unfavorited nodes
      public static let removing = L10n.tr("Settings", "dangerZone.removing", fallback: "Removing...")
      /// Text shown while resetting
      public static let resetting = L10n.tr("Settings", "dangerZone.resetting", fallback: "Resetting...")
      public enum Alert {
        public enum RemoveUnfavorited {
          /// Button to confirm removal
          public static let confirm = L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.confirm", fallback: "Remove Nodes")
          /// Alert message for remove unfavorited (%d = count)
          public static func message(_ p1: Int) -> String {
            return L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.message", p1, fallback: "This will permanently delete %d nodes not marked as favorite from the device and the app, along with their messages.")
          }
          /// Message when no non-favorite nodes to remove
          public static let noneFound = L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.noneFound", fallback: "No non-favorite nodes to remove.")
          /// Partial success message (%d = removed, %d = total)
          public static func partial(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.partial", p1, p2, fallback: "Removed %d of %d nodes. The connection was interrupted — tap the button again to retry removing the remaining nodes.")
          }
          /// Alert title for removal result
          public static let resultTitle = L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.resultTitle", fallback: "Removal Result")
          /// Alert title for remove non-favorite confirmation
          public static let title = L10n.tr("Settings", "dangerZone.alert.removeUnfavorited.title", fallback: "Remove Non-Favorite Nodes")
        }
        public enum Reset {
          /// Button to confirm reset
          public static let confirm = L10n.tr("Settings", "dangerZone.alert.reset.confirm", fallback: "Reset")
          /// Alert message for factory reset
          public static let message = L10n.tr("Settings", "dangerZone.alert.reset.message", fallback: "This will erase all device data including contacts, messages, and settings. Tap Remove when prompted to unpair the device.")
          /// Factory reset alert body when another radio carries the same node - %@ names the other radio(s) by hardware
          public static func sharedMessage(_ p1: Any) -> String {
            return L10n.tr("Settings", "dangerZone.alert.reset.sharedMessage", String(describing: p1), fallback: "This will erase this radio's contacts and settings. Your messages, contacts and channels stay on this phone, because the same node is also on %@. Tap Remove when prompted to unpair the radio.")
          }
          /// Alert title for factory reset confirmation
          public static let title = L10n.tr("Settings", "dangerZone.alert.reset.title", fallback: "Factory Reset")
        }
      }
      public enum Dialog {
        public enum Forget {
          /// Button to forget device and delete all associated data
          public static let deleteAll = L10n.tr("Settings", "dangerZone.dialog.forget.deleteAll", fallback: "Forget Device & Delete Data")
          /// Button to forget device but keep data
          public static let keepData = L10n.tr("Settings", "dangerZone.dialog.forget.keepData", fallback: "Forget Device")
          /// Confirmation dialog message for forget device
          public static let message = L10n.tr("Settings", "dangerZone.dialog.forget.message", fallback: "Your device will be unpaired. You can choose to keep or delete your messages, contacts, and channels.")
          /// Forget dialog body when another radio carries the same node - %@ names the other radio(s) by hardware, e.g. "RAK 3401"
          public static func sharedMessage(_ p1: Any) -> String {
            return L10n.tr("Settings", "dangerZone.dialog.forget.sharedMessage", String(describing: p1), fallback: "This radio will be unpaired. Your messages, contacts and channels stay on this phone, because the same node is also on %@.")
          }
          /// Confirmation dialog title for forget device
          public static let title = L10n.tr("Settings", "dangerZone.dialog.forget.title", fallback: "Forget Device")
        }
      }
      public enum Error {
        /// Error when services are not available
        public static let servicesUnavailable = L10n.tr("Settings", "dangerZone.error.servicesUnavailable", fallback: "Services not available")
      }
    }
    public enum DefaultFloodScope {
      /// Option to clear the persisted default flood scope
      public static let disabled = L10n.tr("Settings", "defaultFloodScope.disabled", fallback: "None")
      /// Footer explaining default flood scope
      public static let footer = L10n.tr("Settings", "defaultFloodScope.footer", fallback: "When set, the device applies this scope to flood sends unless a channel-specific scope overrides it. The scope is saved on the device and survives reboots.")
      /// Section header for default flood scope picker
      public static let header = L10n.tr("Settings", "defaultFloodScope.header", fallback: "Default Flood Scope")
    }
    public enum DemoMode {
      /// Toggle label to enable demo mode
      public static let enabled = L10n.tr("Settings", "demoMode.enabled", fallback: "Enabled")
      /// Footer explaining what demo mode does
      public static let footer = L10n.tr("Settings", "demoMode.footer", fallback: "Demo mode allows testing without hardware using mock data.")
      /// Section header for demo mode
      public static let header = L10n.tr("Settings", "demoMode.header", fallback: "Demo Mode")
    }
    public enum Device {
      /// Button to connect a device
      public static let connect = L10n.tr("Settings", "device.connect", fallback: "Connect Device")
      /// Section header for device information
      public static let header = L10n.tr("Settings", "device.header", fallback: "Device")
      /// Footer shown when no device is connected
      public static let noDeviceConnected = L10n.tr("Settings", "device.noDeviceConnected", fallback: "No MeshCore device connected")
    }
    public enum DeviceActions {
      /// Section header for device actions
      public static let header = L10n.tr("Settings", "deviceActions.header", fallback: "Device")
      /// Button to turn the device off
      public static let powerOff = L10n.tr("Settings", "deviceActions.powerOff", fallback: "Power Off Device")
      /// Button to reboot the device
      public static let rebootDevice = L10n.tr("Settings", "deviceActions.rebootDevice", fallback: "Reboot Device")
      /// Text shown while rebooting
      public static let rebooting = L10n.tr("Settings", "deviceActions.rebooting", fallback: "Rebooting...")
      public enum Alert {
        public enum PowerOff {
          /// Button to confirm power off
          public static let confirm = L10n.tr("Settings", "deviceActions.alert.powerOff.confirm", fallback: "Power Off")
          /// Alert message for power off confirmation
          public static let message = L10n.tr("Settings", "deviceActions.alert.powerOff.message", fallback: "The device will turn off and disconnect. Turn it on with its power button, then reconnect.")
          /// Alert title for power off confirmation
          public static let title = L10n.tr("Settings", "deviceActions.alert.powerOff.title", fallback: "Power Off Device?")
        }
        public enum Reboot {
          /// Button to confirm reboot
          public static let confirm = L10n.tr("Settings", "deviceActions.alert.reboot.confirm", fallback: "Reboot")
          /// Alert message for reboot confirmation
          public static let message = L10n.tr("Settings", "deviceActions.alert.reboot.message", fallback: "The device will restart and temporarily disconnect.")
          /// Alert title for reboot confirmation
          public static let title = L10n.tr("Settings", "deviceActions.alert.reboot.title", fallback: "Reboot Device?")
        }
      }
    }
    public enum DeviceInfo {
      /// Label for battery level
      public static let battery = L10n.tr("Settings", "deviceInfo.battery", fallback: "Battery")
      /// Combined label for battery and storage when loading
      public static let batteryAndStorage = L10n.tr("Settings", "deviceInfo.batteryAndStorage", fallback: "Battery & Storage")
      /// Label for build date
      public static let buildDate = L10n.tr("Settings", "deviceInfo.buildDate", fallback: "Build Date")
      /// Fallback manufacturer name
      public static let defaultManufacturer = L10n.tr("Settings", "deviceInfo.defaultManufacturer", fallback: "MeshCore Device")
      /// Label for firmware version
      public static let firmwareVersion = L10n.tr("Settings", "deviceInfo.firmwareVersion", fallback: "Firmware Version")
      /// Firmware version fallback format when no version string is reported - %@ is the numeric version code
      public static func firmwareVersionFormat(_ p1: Any) -> String {
        return L10n.tr("Settings", "deviceInfo.firmwareVersionFormat", String(describing: p1), fallback: "v%@")
      }
      /// Heading above retained telemetry after a Device Info reload fails
      public static let lastSuccessfulReading = L10n.tr("Settings", "deviceInfo.lastSuccessfulReading", fallback: "Last successful reading")
      /// Label for manufacturer
      public static let manufacturer = L10n.tr("Settings", "deviceInfo.manufacturer", fallback: "Manufacturer")
      /// Label for max channels capability
      public static let maxChannels = L10n.tr("Settings", "deviceInfo.maxChannels", fallback: "Max Channels")
      /// Label for max nodes capability
      public static let maxNodes = L10n.tr("Settings", "deviceInfo.maxNodes", fallback: "Max Nodes")
      /// Label for max TX power capability
      public static let maxTxPower = L10n.tr("Settings", "deviceInfo.maxTxPower", fallback: "Max TX Power")
      /// Label for public key
      public static let publicKey = L10n.tr("Settings", "deviceInfo.publicKey", fallback: "Public Key")
      /// Button to share contact information
      public static let shareContact = L10n.tr("Settings", "deviceInfo.shareContact", fallback: "Share My Contact")
      /// Label for storage used
      public static let storageUsed = L10n.tr("Settings", "deviceInfo.storageUsed", fallback: "Storage Used")
      /// Navigation title for device info screen
      public static let title = L10n.tr("Settings", "deviceInfo.title", fallback: "Device Info")
      /// TX power display format with dBm unit
      public static func txPowerFormat(_ p1: Any) -> String {
        return L10n.tr("Settings", "deviceInfo.txPowerFormat", String(describing: p1), fallback: "%@ dBm")
      }
      /// Placeholder when a value is unknown
      public static let unknown = L10n.tr("Settings", "deviceInfo.unknown", fallback: "Unknown")
      public enum Capabilities {
        /// Section header for device capabilities
        public static let header = L10n.tr("Settings", "deviceInfo.capabilities.header", fallback: "Capabilities")
      }
      public enum Firmware {
        /// Section header for firmware information
        public static let header = L10n.tr("Settings", "deviceInfo.firmware.header", fallback: "Firmware")
      }
      public enum NoDevice {
        /// Description for ContentUnavailableView when no device is connected
        public static let description = L10n.tr("Settings", "deviceInfo.noDevice.description", fallback: "Connect to a MeshCore device to view its information")
        /// Title for ContentUnavailableView when no device is connected
        public static let title = L10n.tr("Settings", "deviceInfo.noDevice.title", fallback: "No Device Connected")
      }
      public enum PowerStorage {
        /// Section header for power and storage
        public static let header = L10n.tr("Settings", "deviceInfo.powerStorage.header", fallback: "Power & Storage")
      }
      public enum Telemetry {
        /// Section header for Device Info telemetry
        public static let header = L10n.tr("Settings", "deviceInfo.telemetry.header", fallback: "Node Telemetry")
      }
    }
    public enum DeviceNotificationRules {
      /// Footer explaining the refresh and resync actions
      public static let actionsFooter = L10n.tr("Settings", "deviceNotificationRules.actionsFooter", fallback: "Refresh re-reads the rules stored on the device. Force resync pushes the app's current mute and notification-level state to it.")
      /// Subtitle for a channel rule - %d is the channel index
      public static func channelIndex(_ p1: Int) -> String {
        return L10n.tr("Settings", "deviceNotificationRules.channelIndex", p1, fallback: "Index %d")
      }
      /// Row label for the number of per-channel overrides
      public static let channelOverrides = L10n.tr("Settings", "deviceNotificationRules.channelOverrides", fallback: "Channel Overrides")
      /// Section header for per-channel rules
      public static let channelRules = L10n.tr("Settings", "deviceNotificationRules.channelRules", fallback: "Per-Channel Rules")
      /// Shown when the radio is connected and supports notification rules
      public static let connected = L10n.tr("Settings", "deviceNotificationRules.connected", fallback: "Connected")
      /// Row label for the number of per-contact overrides
      public static let contactOverrides = L10n.tr("Settings", "deviceNotificationRules.contactOverrides", fallback: "Contact Overrides")
      /// Section header for per-contact rules
      public static let contactRules = L10n.tr("Settings", "deviceNotificationRules.contactRules", fallback: "Per-Contact Rules")
      /// Row label for the fallback notification mode
      public static let defaultMode = L10n.tr("Settings", "deviceNotificationRules.defaultMode", fallback: "Default Mode")
      /// Section header for the raw device state
      public static let deviceState = L10n.tr("Settings", "deviceNotificationRules.deviceState", fallback: "Device State")
      /// Footer for the device state section
      public static let deviceStateFooter = L10n.tr("Settings", "deviceNotificationRules.deviceStateFooter", fallback: "Anything not listed below uses the default mode.")
      /// Row label for when the rules were last read from the device
      public static let fetched = L10n.tr("Settings", "deviceNotificationRules.fetched", fallback: "Fetched")
      /// Footer explaining where the rules come from
      public static let footer = L10n.tr("Settings", "deviceNotificationRules.footer", fallback: "These rules are read directly from the radio. It uses them to decide when to beep or vibrate on its own.")
      /// Shown when the device stores no per-channel overrides
      public static let noChannelRules = L10n.tr("Settings", "deviceNotificationRules.noChannelRules", fallback: "No per-channel overrides")
      /// Shown when the device stores no per-contact overrides
      public static let noContactRules = L10n.tr("Settings", "deviceNotificationRules.noContactRules", fallback: "No per-contact overrides")
      /// Shown when no radio is connected
      public static let notConnected = L10n.tr("Settings", "deviceNotificationRules.notConnected", fallback: "Device is not connected")
      /// Section header shown when the rules could not be read
      public static let readFailed = L10n.tr("Settings", "deviceNotificationRules.readFailed", fallback: "Couldn't read device state")
      /// Button re-reading the rules from the device
      public static let refresh = L10n.tr("Settings", "deviceNotificationRules.refresh", fallback: "Refresh From Device")
      /// Button pushing the app's rules to the device
      public static let resync = L10n.tr("Settings", "deviceNotificationRules.resync", fallback: "Force Resync To Device")
      /// Shown after a successful manual resync
      public static let resynced = L10n.tr("Settings", "deviceNotificationRules.resynced", fallback: "Resynced")
      /// Footer on the row linking to the firmware notification rules screen
      public static let rowFooter = L10n.tr("Settings", "deviceNotificationRules.rowFooter", fallback: "View the per-channel and per-contact notification rules stored on your radio, and force a resync if needed.")
      /// Shown when the app has more rules than the firmware can store - %1$d fit, %2$d in the app
      public static func ruleOverflow(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Settings", "deviceNotificationRules.ruleOverflow", p1, p2, fallback: "%1$d of %2$d rules fit on the device. The rest apply on this phone only.")
      }
      /// Row label for the blob schema version
      public static let schemaVersion = L10n.tr("Settings", "deviceNotificationRules.schemaVersion", fallback: "Schema Version")
      /// Title of the firmware notification rules screen
      public static let title = L10n.tr("Settings", "deviceNotificationRules.title", fallback: "Device Notification Rules")
      /// Shown for a rule whose channel is not on this device
      public static let unknownChannel = L10n.tr("Settings", "deviceNotificationRules.unknownChannel", fallback: "Unknown channel")
      /// Shown for a rule whose contact is not on this device
      public static let unknownContact = L10n.tr("Settings", "deviceNotificationRules.unknownContact", fallback: "Unknown contact")
      /// Shown when the connected radio's firmware has no notification rule support
      public static let unsupported = L10n.tr("Settings", "deviceNotificationRules.unsupported", fallback: "This firmware does not store notification rules")
      public enum Mode {
        /// Firmware notification mode: all messages
        public static let all = L10n.tr("Settings", "deviceNotificationRules.mode.all", fallback: "All Messages")
        /// Firmware notification mode: mentions only
        public static let mentions = L10n.tr("Settings", "deviceNotificationRules.mode.mentions", fallback: "Mentions Only")
        /// Firmware notification mode: silent
        public static let silent = L10n.tr("Settings", "deviceNotificationRules.mode.silent", fallback: "Silent")
        /// Firmware notification mode: urgent only
        public static let urgent = L10n.tr("Settings", "deviceNotificationRules.mode.urgent", fallback: "Urgent Only")
      }
    }
    public enum DeviceSelection {
      /// Fallback connection type description
      public static let bluetooth = L10n.tr("Settings", "deviceSelection.bluetooth", fallback: "Bluetooth")
      /// Accessibility label for the connection menu on a radio with Bluetooth and Wi-Fi
      public static let changeConnection = L10n.tr("Settings", "deviceSelection.changeConnection", fallback: "Change connection")
      /// Label shown when device is connected to another app
      public static let connectedElsewhere = L10n.tr("Settings", "deviceSelection.connectedElsewhere", fallback: "Connected elsewhere")
      /// Button to connect via WiFi
      public static let connectViaWifi = L10n.tr("Settings", "deviceSelection.connectViaWifi", fallback: "Connect via WiFi")
      /// Destructive confirmation for several devices
      public static let forgetTheseDevices = L10n.tr("Settings", "deviceSelection.forgetTheseDevices", fallback: "Forget These Devices")
      /// Destructive confirmation for one device
      public static let forgetThisDevice = L10n.tr("Settings", "deviceSelection.forgetThisDevice", fallback: "Forget This Device")
      /// Description for empty state
      public static let noPairedDescription = L10n.tr("Settings", "deviceSelection.noPairedDescription", fallback: "You haven't paired any devices yet.")
      /// Title for empty state when no devices are paired
      public static let noPairedDevices = L10n.tr("Settings", "deviceSelection.noPairedDevices", fallback: "No Paired Devices")
      /// Section header for previously paired devices
      public static let previouslyPaired = L10n.tr("Settings", "deviceSelection.previouslyPaired", fallback: "Previously Paired")
      /// Button title while this radio is being paired again
      public static let rePairing = L10n.tr("Settings", "deviceSelection.rePairing", fallback: "Re-pairing...")
      /// Button to scan for Bluetooth devices
      public static let scanBluetooth = L10n.tr("Settings", "deviceSelection.scanBluetooth", fallback: "Scan for Bluetooth Device")
      /// Button to scan for new devices
      public static let scanForDevices = L10n.tr("Settings", "deviceSelection.scanForDevices", fallback: "Scan for Devices")
      /// Trailing control on a previously paired row that still needs iPhone setup
      public static let setup = L10n.tr("Settings", "deviceSelection.setup", fallback: "Set Up")
      /// Reassurance that forgetting the iPhone pairing does not delete conversations
      public static let setupConversations = L10n.tr("Settings", "deviceSelection.setupConversations", fallback: "This will not delete your conversations.")
      /// Footer under Previously Paired when one needs-setup row is present
      public static let setupFooter = L10n.tr("Settings", "deviceSelection.setupFooter", fallback: "Forget this device to add it to DigitainoMesh.")
      /// Footer under Previously Paired when several needs-setup rows are present
      public static let setupFooterPlural = L10n.tr("Settings", "deviceSelection.setupFooterPlural", fallback: "Forget these devices to add them to DigitainoMesh.")
      /// Sheet body when one device is paired with iPhone
      public static let setupMessage = L10n.tr("Settings", "deviceSelection.setupMessage", fallback: "This device is paired with iPhone. You'll need to forget it before adding it to DigitainoMesh.")
      /// Sheet body when several devices are paired with iPhone
      public static let setupMessagePlural = L10n.tr("Settings", "deviceSelection.setupMessagePlural", fallback: "These devices are paired with iPhone. You'll need to forget them before adding a radio to DigitainoMesh.")
      /// Sheet title when one device needs setup. %@ is the accessory name
      public static func setupTitle(_ p1: Any) -> String {
        return L10n.tr("Settings", "deviceSelection.setupTitle", String(describing: p1), fallback: "Set Up %@")
      }
      /// Sheet title when several devices need setup
      public static let setupTitleGeneric = L10n.tr("Settings", "deviceSelection.setupTitleGeneric", fallback: "Set Up")
      /// Navigation title for device selection
      public static let title = L10n.tr("Settings", "deviceSelection.title", fallback: "Connect Device")
      /// Menu title for the saved Wi-Fi link
      public static let wifi = L10n.tr("Settings", "deviceSelection.wifi", fallback: "Wi-Fi")
      public enum Accessibility {
        /// Accessibility hint for a device connected to another app
        public static let connectedElsewhereHint = L10n.tr("Settings", "deviceSelection.accessibility.connectedElsewhereHint", fallback: "This device is in use by another app. Connecting may cause communication issues.")
        /// Accessibility label for a device connected to another app - %1$@ is device name
        public static func connectedElsewhereLabel(_ p1: Any) -> String {
          return L10n.tr("Settings", "deviceSelection.accessibility.connectedElsewhereLabel", String(describing: p1), fallback: "%1$@, connected to another app")
        }
        /// Accessibility label for a device - %1$@ is device name, %2$@ is connection type
        public static func deviceLabel(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "deviceSelection.accessibility.deviceLabel", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
        }
        /// Accessibility hint for a device that is out of Bluetooth range
        public static let outOfRangeHint = L10n.tr("Settings", "deviceSelection.accessibility.outOfRangeHint", fallback: "Device is out of Bluetooth range")
        /// Accessibility hint for selecting a device
        public static let selectHint = L10n.tr("Settings", "deviceSelection.accessibility.selectHint", fallback: "Double tap to connect")
        /// VoiceOver hint for a needs-setup row
        public static let setupHint = L10n.tr("Settings", "deviceSelection.accessibility.setupHint", fallback: "Double tap to set up")
        /// VoiceOver label for a needs-setup row. %@ is the accessory name
        public static func setupLabel(_ p1: Any) -> String {
          return L10n.tr("Settings", "deviceSelection.accessibility.setupLabel", String(describing: p1), fallback: "%@, paired with iPhone")
        }
      }
    }
    public enum Diagnostics {
      /// Button to clear debug logs
      public static let clearLogs = L10n.tr("Settings", "diagnostics.clearLogs", fallback: "Clear Debug Logs")
      /// Toggle to enable collecting local debug logs
      public static let collectLogs = L10n.tr("Settings", "diagnostics.collectLogs", fallback: "Collect Debug Logs")
      /// Button to export debug logs
      public static let exportLogs = L10n.tr("Settings", "diagnostics.exportLogs", fallback: "Export Debug Logs")
      /// Footer explaining log export
      public static let footer = L10n.tr("Settings", "diagnostics.footer", fallback: "Export includes debug logs from all app sessions. Logs are stored locally and automatically removed after 7 days.")
      /// Section header for diagnostics
      public static let header = L10n.tr("Settings", "diagnostics.header", fallback: "Diagnostics")
      public enum Alert {
        public enum Clear {
          /// Button to confirm clear
          public static let confirm = L10n.tr("Settings", "diagnostics.alert.clear.confirm", fallback: "Clear")
          /// Alert message for clear logs
          public static let message = L10n.tr("Settings", "diagnostics.alert.clear.message", fallback: "This will delete all stored debug logs. Exported log files will not be affected.")
          /// Alert title for clear logs confirmation
          public static let title = L10n.tr("Settings", "diagnostics.alert.clear.title", fallback: "Clear Debug Logs")
        }
        public enum Disable {
          /// Button to confirm disabling collection
          public static let confirm = L10n.tr("Settings", "diagnostics.alert.disable.confirm", fallback: "Disable Collection")
          /// Alert message for disabling collection
          public static let message = L10n.tr("Settings", "diagnostics.alert.disable.message", fallback: "This will delete all stored debug logs and stop collecting them. Exported log files will not be affected.")
          /// Alert title for disabling collection
          public static let title = L10n.tr("Settings", "diagnostics.alert.disable.title", fallback: "Disable Collection")
        }
      }
      public enum Error {
        /// Error when export fails
        public static let exportFailed = L10n.tr("Settings", "diagnostics.error.exportFailed", fallback: "Failed to create export file")
      }
      public enum Footer {
        /// Footer shown when debug log collection is off
        public static let disabled = L10n.tr("Settings", "diagnostics.footer.disabled", fallback: "Local debug logs are not collected.")
      }
    }
    public enum DirectMessages {
      /// Picker label for number of acknowledgments
      public static let acknowledgments = L10n.tr("Settings", "directMessages.acknowledgments", fallback: "Acknowledgments")
      /// Footer when Fall Back to Flood is off
      public static let attemptsFooterOff = L10n.tr("Settings", "directMessages.attemptsFooterOff", fallback: "If the direct path doesn't work, the message is tried again on the direct path. Messages to a contact with no direct path are flooded.")
      /// Footer when Fall Back to Flood is on
      public static let attemptsFooterOn = L10n.tr("Settings", "directMessages.attemptsFooterOn", fallback: "If the direct path doesn't work, the message is tried again by flood. Messages to a contact with no direct path are flooded.")
      /// Picker label for attempts on the known route
      public static let directAttempts = L10n.tr("Settings", "directMessages.directAttempts", fallback: "Attempts on Path")
      /// Switch that clears the known route after the path attempts
      public static let fallback = L10n.tr("Settings", "directMessages.fallback", fallback: "Fall Back to Flood")
      /// Picker label for attempts sent by flood after the route is cleared
      public static let floodAttempts = L10n.tr("Settings", "directMessages.floodAttempts", fallback: "Flood Attempts")
      /// Footer explaining the acknowledgments setting
      public static let footer = L10n.tr("Settings", "directMessages.footer", fallback: "Number of acknowledgments sent per direct message. Use 2 for better delivery confirmation over unreliable links.")
      /// Section header for direct message settings
      public static let header = L10n.tr("Settings", "directMessages.header", fallback: "Direct Messages")
    }
    public enum ImportKey {
      /// Button to import the key
      public static let `import` = L10n.tr("Settings", "importKey.import", fallback: "Import Key")
      /// Progress label while importing
      public static let importing = L10n.tr("Settings", "importKey.importing", fallback: "Importing…")
      /// Button label to open import key sheet
      public static let title = L10n.tr("Settings", "importKey.title", fallback: "Import Key")
      public enum Error {
        /// Error when hex input is wrong length or invalid
        public static let invalidHex = L10n.tr("Settings", "importKey.error.invalidHex", fallback: "Key must be exactly 128 hex characters")
        /// Error when key fails Ed25519 validation
        public static let invalidKey = L10n.tr("Settings", "importKey.error.invalidKey", fallback: "Not a valid Ed25519 private key")
      }
      public enum KeyInput {
        /// Label for the private key input field
        public static let label = L10n.tr("Settings", "importKey.keyInput.label", fallback: "Private Key")
        /// Placeholder for the key input field
        public static let placeholder = L10n.tr("Settings", "importKey.keyInput.placeholder", fallback: "Paste 128-character hex key")
      }
      public enum Sheet {
        /// Explanation of what importing a key does
        public static let explanation = L10n.tr("Settings", "importKey.sheet.explanation", fallback: "Paste an existing Ed25519 private key (128 hex characters) to replace your device's current identity.")
        /// Navigation title for the import key sheet
        public static let title = L10n.tr("Settings", "importKey.sheet.title", fallback: "Import Key")
      }
    }
    public enum InlineImages {
      /// Toggle label for auto-play GIFs
      public static let autoPlayGifs = L10n.tr("Settings", "inlineImages.autoPlayGifs", fallback: "Auto-play GIFs")
    }
    public enum Language {
      /// Location: LanguageSettingsView.swift - Purpose: Option to follow the app UI language
      public static let matchAppLanguage = L10n.tr("Settings", "language.matchAppLanguage", fallback: "Use App Language")
      /// Location: SettingsView.swift - Purpose: Language row title
      public static let title = L10n.tr("Settings", "language.title", fallback: "Language")
      public enum All {
        /// Location: TranslateIntoLanguageView.swift - Purpose: All languages section header
        public static let header = L10n.tr("Settings", "language.all.header", fallback: "Languages")
      }
      public enum AppLanguage {
        /// Location: LanguageSettingsView.swift - Purpose: VoiceOver hint that App Language opens iOS Settings
        public static let accessibilityHint = L10n.tr("Settings", "language.appLanguage.accessibilityHint", fallback: "Opens iOS Settings")
        /// Location: LanguageSettingsView.swift - Purpose: Footer explaining App Language opens iOS Settings
        public static let footer = L10n.tr("Settings", "language.appLanguage.footer", fallback: "Buttons, menus, and other text.")
        /// Location: LanguageSettingsView.swift - Purpose: App Language row title
        public static let title = L10n.tr("Settings", "language.appLanguage.title", fallback: "App Language")
      }
      public enum DefaultTranslationApp {
        /// Location: LanguageSettingsView.swift - Purpose: Footer for Use Default Translation App
        public static let footer = L10n.tr("Settings", "language.defaultTranslationApp.footer", fallback: "Uses Translate, or another app you've chosen in iOS Settings.")
        /// Location: LanguageSettingsView.swift - Purpose: Toggle to use the system Translate sheet / default translation app
        public static let title = L10n.tr("Settings", "language.defaultTranslationApp.title", fallback: "Use Default Translation App")
      }
      public enum Search {
        /// Location: TranslateIntoLanguageView.swift - Purpose: Empty search title
        public static let noResults = L10n.tr("Settings", "language.search.noResults", fallback: "No Results")
        /// Location: TranslateIntoLanguageView.swift - Purpose: Empty search description
        public static func noResultsDescription(_ p1: Any) -> String {
          return L10n.tr("Settings", "language.search.noResultsDescription", String(describing: p1), fallback: "No languages match \"%@\"")
        }
        /// Location: TranslateIntoLanguageView.swift - Purpose: Search field placeholder
        public static let prompt = L10n.tr("Settings", "language.search.prompt", fallback: "Search Languages")
        /// Location: TranslateIntoLanguageView.swift - Purpose: Search result when the queried language isn't available in the app
        public static func unavailable(_ p1: Any) -> String {
          return L10n.tr("Settings", "language.search.unavailable", String(describing: p1), fallback: "%@ isn't available in the app. Translate using your default translation app.")
        }
      }
      public enum Suggested {
        /// Location: TranslateIntoLanguageView.swift - Purpose: Suggested languages section header
        public static let header = L10n.tr("Settings", "language.suggested.header", fallback: "Suggested")
      }
      public enum TranslateInto {
        /// Location: LanguageSettingsView.swift - Purpose: Footer for Translate Into language list
        public static let footer = L10n.tr("Settings", "language.translateInto.footer", fallback: "Incoming messages translate into this language when you tap Translate.")
        /// Location: LanguageSettingsView.swift - Purpose: Translate Into section header
        public static let header = L10n.tr("Settings", "language.translateInto.header", fallback: "Translate Into")
        /// Location: TranslateIntoLanguageView.swift - Purpose: Footer explaining the Translate Into list is in-app languages only
        public static let listFooter = L10n.tr("Settings", "language.translateInto.listFooter", fallback: "Languages this device can translate in the app. Other languages use your default translation app.")
      }
      public enum TranslationOffers {
        /// Location: LanguageSettingsView.swift - Purpose: Footer when Offer Translations is off
        public static let offFooter = L10n.tr("Settings", "language.translationOffers.offFooter", fallback: "Incoming messages in other languages won't show a Translate button.")
        /// Location: LanguageSettingsView.swift - Purpose: Toggle to show the Translate button on incoming messages
        public static let title = L10n.tr("Settings", "language.translationOffers.title", fallback: "Offer Translations")
      }
    }
    public enum LinkPreviews {
      /// Footer explaining link content privacy implications
      public static let footer = L10n.tr("Settings", "linkPreviews.footer", fallback: "Link previews and images are fetched over your phone's internet connection, not the mesh. This may reveal your IP address to the server hosting the content and can use cellular data.")
      /// Section header for link content settings
      public static let header = L10n.tr("Settings", "linkPreviews.header", fallback: "Link Content")
      /// Footer note shown when Reduce Motion is enabled
      public static let reduceMotionNote = L10n.tr("Settings", "linkPreviews.reduceMotionNote", fallback: "Reduce Motion is on, so GIFs will not auto-play.")
      /// Toggle label for showing link content in channels
      public static let showInChannels = L10n.tr("Settings", "linkPreviews.showInChannels", fallback: "Show in Channels")
      /// Toggle label for showing link content in DMs
      public static let showInDMs = L10n.tr("Settings", "linkPreviews.showInDMs", fallback: "Show in Direct Messages")
      /// Toggle label for the link content master switch
      public static let toggle = L10n.tr("Settings", "linkPreviews.toggle", fallback: "Show Link Content")
    }
    public enum LiveActivity {
      /// Label for the Live Activity toggle in App Settings
      public static let title = L10n.tr("Settings", "liveActivity.title", fallback: "Live Activity")
      public enum Tip {
        /// Message for the Live Activity tip
        public static let message = L10n.tr("Settings", "liveActivity.tip.message", fallback: "Your connection, battery, and messages stay visible — even without opening the app.")
        /// Title for the Live Activity tip shown after first connection
        public static let title = L10n.tr("Settings", "liveActivity.tip.title", fallback: "Radio status at a glance")
      }
    }
    public enum Location {
      /// Toggle label for auto-update location
      public static let autoUpdate = L10n.tr("Settings", "location.autoUpdate", fallback: "Auto-Update Location")
      /// Footer for location settings section
      public static let footer = L10n.tr("Settings", "location.footer", fallback: "When Share Location Publicly is enabled, your location will be broadcast across the mesh when sending adverts. Enabling Auto-Update Location will automatically update your device's location before sending adverts.")
      /// Label for GPS source picker
      public static let gpsSource = L10n.tr("Settings", "location.gpsSource", fallback: "GPS Source")
      /// Section header for location settings
      public static let header = L10n.tr("Settings", "location.header", fallback: "Location")
      /// Detail text when location is not being shared
      public static let notSharing = L10n.tr("Settings", "location.notSharing", fallback: "Not sharing")
      /// Detail text when location is being shared publicly
      public static let sharingPublicly = L10n.tr("Settings", "location.sharingPublicly", fallback: "Sharing publicly")
      public enum DeviceGps {
        /// Footer for device GPS controls
        public static let footer = L10n.tr("Settings", "location.deviceGps.footer", fallback: "Turns the radio's built-in GPS on or off. Saving a manual map location turns Device GPS off.")
        /// Section header for device GPS controls
        public static let header = L10n.tr("Settings", "location.deviceGps.header", fallback: "Device GPS")
        /// Toggle label for device GPS power
        public static let toggle = L10n.tr("Settings", "location.deviceGps.toggle", fallback: "Enable Device GPS")
      }
      public enum GpsSource {
        /// GPS source option: device GPS
        public static let device = L10n.tr("Settings", "location.gpsSource.device", fallback: "Device GPS")
        /// GPS source option: phone GPS
        public static let phone = L10n.tr("Settings", "location.gpsSource.phone", fallback: "Phone GPS")
      }
    }
    public enum LocationPicker {
      /// Button to clear the selected location
      public static let clearLocation = L10n.tr("Settings", "locationPicker.clearLocation", fallback: "Clear Location")
      /// Button to drop a pin at the map center
      public static let dropPin = L10n.tr("Settings", "locationPicker.dropPin", fallback: "Drop Pin at Center")
      /// Label for latitude display
      public static let latitude = L10n.tr("Settings", "locationPicker.latitude", fallback: "Latitude:")
      /// Label for longitude display
      public static let longitude = L10n.tr("Settings", "locationPicker.longitude", fallback: "Longitude:")
      /// Navigation title for location picker
      public static let title = L10n.tr("Settings", "locationPicker.title", fallback: "Set Location")
    }
    public enum MapPreviews {
      /// Footer explaining map preview privacy implications
      public static let footer = L10n.tr("Settings", "mapPreviews.footer", fallback: "Showing map thumbnails fetches map tiles for the coordinate from a third-party server, which may reveal your IP address.")
      /// Section header for chat map preview settings
      public static let header = L10n.tr("Settings", "mapPreviews.header", fallback: "Map Previews")
      /// Toggle label for chat map thumbnails
      public static let toggle = L10n.tr("Settings", "mapPreviews.toggle", fallback: "Show Map Thumbnails")
    }
    public enum Maps {
      /// Picker label for map basemap appearance
      public static let appearance = L10n.tr("Settings", "maps.appearance", fallback: "Map Appearance")
      /// Footer explaining map appearance is basemap-only
      public static let appearanceFooter = L10n.tr("Settings", "maps.appearanceFooter", fallback: "Controls the map basemap only. App colors still follow Appearance.")
      /// Section header for display preferences on Maps settings
      public static let displayHeader = L10n.tr("Settings", "maps.displayHeader", fallback: "Display")
      /// Section header for Offline Maps entry under Maps settings
      public static let offlineHeader = L10n.tr("Settings", "maps.offlineHeader", fallback: "Offline Maps")
      /// Navigation title for Settings → Maps hub
      public static let title = L10n.tr("Settings", "maps.title", fallback: "Maps")
    }
    public enum Messages {
      /// Footer explaining what the message display options show
      public static let footer = L10n.tr("Settings", "messages.footer", fallback: "Display routing and timing information inside incoming message bubbles.")
      /// Section header for message info settings in chats
      public static let header = L10n.tr("Settings", "messages.header", fallback: "Message Info")
      /// Toggle label for showing the extra-arrival ear chip on incoming message bubbles
      public static let showIncomingHeardCount = L10n.tr("Settings", "messages.showIncomingHeardCount", fallback: "Incoming Heard Count")
      /// Toggle label for showing hop count on incoming messages
      public static let showIncomingHopCount = L10n.tr("Settings", "messages.showIncomingHopCount", fallback: "Incoming Hop Count")
      /// Toggle label for showing routing path on incoming messages
      public static let showIncomingPath = L10n.tr("Settings", "messages.showIncomingPath", fallback: "Incoming Path")
      /// Toggle label for showing the radio region an incoming message was flooded under
      public static let showIncomingRegion = L10n.tr("Settings", "messages.showIncomingRegion", fallback: "Incoming Region")
    }
    public enum MyDevice {
      /// Section header for device-specific settings
      public static let header = L10n.tr("Settings", "myDevice.header", fallback: "My Device")
    }
    public enum Node {
      /// Footer explaining node visibility
      public static let footer = L10n.tr("Settings", "node.footer", fallback: "Your node name is visible to other mesh users when shared.")
      /// Section header for node settings
      public static let header = L10n.tr("Settings", "node.header", fallback: "Node")
      /// Text shown when location is not set
      public static let locationNotSet = L10n.tr("Settings", "node.locationNotSet", fallback: "Not Set")
      /// Text shown when location is set
      public static let locationSet = L10n.tr("Settings", "node.locationSet", fallback: "Set")
      /// Label for node name
      public static let name = L10n.tr("Settings", "node.name", fallback: "Node Name")
      /// Label for set location button
      public static let setLocation = L10n.tr("Settings", "node.setLocation", fallback: "Set Location")
      /// Toggle label for share location publicly
      public static let shareLocationPublicly = L10n.tr("Settings", "node.shareLocationPublicly", fallback: "Share Location Publicly")
      public enum Alert {
        public enum EditName {
          /// Alert title for editing node name
          public static let title = L10n.tr("Settings", "node.alert.editName.title", fallback: "Edit Node Name")
        }
      }
    }
    public enum NodeKeys {
      /// Advanced > Identity - footer explaining kept node keys
      public static let footer = L10n.tr("Settings", "nodeKeys.footer", fallback: "Lets the app set up a new or reflashed radio as one of your nodes, even when your other radio isn't with you. Keys stay on this iPhone only: never in iCloud or in app backups, and never shown. Turning this off forgets every saved key.")
      /// Advanced > Identity - toggle keeping node keys in the iPhone Keychain
      public static let keep = L10n.tr("Settings", "nodeKeys.keep", fallback: "Keep Node Keys on This iPhone")
    }
    public enum Nodes {
      /// Toggle label for auto-add contacts
      public static let autoAddContacts = L10n.tr("Settings", "nodes.autoAddContacts", fallback: "Contacts")
      /// Label for auto-add mode picker
      public static let autoAddMode = L10n.tr("Settings", "nodes.autoAddMode", fallback: "Auto-Add Mode")
      /// Toggle label for auto-add repeaters
      public static let autoAddRepeaters = L10n.tr("Settings", "nodes.autoAddRepeaters", fallback: "Repeaters")
      /// Toggle label for auto-add room servers
      public static let autoAddRoomServers = L10n.tr("Settings", "nodes.autoAddRoomServers", fallback: "Room Servers")
      /// Section header for nodes settings
      public static let header = L10n.tr("Settings", "nodes.header", fallback: "Nodes")
      /// Picker label for max hop distance
      public static let maxHops = L10n.tr("Settings", "nodes.maxHops", fallback: "Auto-Add Max Hop Limit")
      /// Toggle label for overwrite oldest
      public static let overwriteOldest = L10n.tr("Settings", "nodes.overwriteOldest", fallback: "Overwrite Oldest")
      /// Description for overwrite oldest toggle
      public static let overwriteOldestDescription = L10n.tr("Settings", "nodes.overwriteOldestDescription", fallback: "When storage is full, replace the oldest non-favorite node")
      public enum AutoAddMode {
        /// Auto-add mode: all
        public static let all = L10n.tr("Settings", "nodes.autoAddMode.all", fallback: "All")
        /// Auto-add mode: all description
        public static let allDescription = L10n.tr("Settings", "nodes.autoAddMode.allDescription", fallback: "Auto-add every discovered node")
        /// Auto-add mode: manual
        public static let manual = L10n.tr("Settings", "nodes.autoAddMode.manual", fallback: "Manual")
        /// Auto-add mode: manual description
        public static let manualDescription = L10n.tr("Settings", "nodes.autoAddMode.manualDescription", fallback: "Review all nodes in Discover before adding")
        /// Auto-add mode: selected types
        public static let selectedTypes = L10n.tr("Settings", "nodes.autoAddMode.selectedTypes", fallback: "Selected Types")
        /// Auto-add mode: selected types description
        public static let selectedTypesDescription = L10n.tr("Settings", "nodes.autoAddMode.selectedTypesDescription", fallback: "Auto-add only the types enabled below")
      }
      public enum MaxHops {
        /// Direct only option (0 hops)
        public static let directOnly = L10n.tr("Settings", "nodes.maxHops.directOnly", fallback: "Direct Only")
        /// Footer text when hop limit is active
        public static let footerActive = L10n.tr("Settings", "nodes.maxHops.footerActive", fallback: "Nodes beyond the selected hop distance will not be auto-added.")
        /// Plural hops format string
        public static func hops(_ p1: Int) -> String {
          return L10n.tr("Settings", "nodes.maxHops.hops", p1, fallback: "%d Hops")
        }
        /// No limit option
        public static let noLimit = L10n.tr("Settings", "nodes.maxHops.noLimit", fallback: "No Limit")
        /// Singular 1 hop option
        public static let oneHop = L10n.tr("Settings", "nodes.maxHops.oneHop", fallback: "1 Hop")
      }
      public enum StaleCleanup {
        /// Threshold option: number of days (%d = day count)
        public static func days(_ p1: Int) -> String {
          return L10n.tr("Settings", "nodes.staleCleanup.days", p1, fallback: "%d days")
        }
        /// Footer describing the auto-remove feature (shown when toggle is off)
        public static let footerDisabled = L10n.tr("Settings", "nodes.staleCleanup.footerDisabled", fallback: "Automatically removes non-favorite nodes that haven't been modified within a set period. Favorites are never removed.")
        /// Footer when enabled but device is disconnected
        public static let footerDisconnected = L10n.tr("Settings", "nodes.staleCleanup.footerDisconnected", fallback: "Will check for old nodes on next connection. Favorites are never removed.")
        /// Footer when auto-remove is enabled (%d = day count)
        public static func footerEnabled(_ p1: Int) -> String {
          return L10n.tr("Settings", "nodes.staleCleanup.footerEnabled", p1, fallback: "Non-favorite nodes not modified within %d days are automatically removed on connection.")
        }
        /// Footer when toggle is on but no threshold selected yet
        public static let footerSelect = L10n.tr("Settings", "nodes.staleCleanup.footerSelect", fallback: "Choose how long to keep nodes. Favorites are never removed.")
        /// Toggle label / section header for stale node cleanup
        public static let header = L10n.tr("Settings", "nodes.staleCleanup.header", fallback: "Auto-Remove Old Nodes")
        /// Last cleanup date row (%@ = relative date)
        public static func lastRun(_ p1: Any) -> String {
          return L10n.tr("Settings", "nodes.staleCleanup.lastRun", String(describing: p1), fallback: "Last checked %@")
        }
        /// Picker placeholder when no threshold is selected
        public static let select = L10n.tr("Settings", "nodes.staleCleanup.select", fallback: "Select")
        /// Label for threshold picker
        public static let threshold = L10n.tr("Settings", "nodes.staleCleanup.threshold", fallback: "Remove nodes older than")
      }
    }
    public enum Notifications {
      /// Toggle label for channel messages notifications
      public static let channelMessages = L10n.tr("Settings", "notifications.channelMessages", fallback: "Channel Messages")
      /// Toggle label for contact messages notifications
      public static let contactMessages = L10n.tr("Settings", "notifications.contactMessages", fallback: "Contact Messages")
      /// Label shown when notifications are disabled
      public static let disabled = L10n.tr("Settings", "notifications.disabled", fallback: "Notifications Disabled")
      /// Companions & Sensors
      public static let discoveryCompanionsAndSensors = L10n.tr("Settings", "notifications.discoveryCompanionsAndSensors", fallback: "Companions & Sensors")
      /// Toggle label for companion discovery notifications
      public static let discoveryContact = L10n.tr("Settings", "notifications.discoveryContact", fallback: "Companion")
      /// Toggle label for repeater discovery notifications
      public static let discoveryRepeater = L10n.tr("Settings", "notifications.discoveryRepeater", fallback: "Repeater")
      /// Toggle label for room discovery notifications
      public static let discoveryRoom = L10n.tr("Settings", "notifications.discoveryRoom", fallback: "Room")
      /// Button to enable notifications
      public static let enable = L10n.tr("Settings", "notifications.enable", fallback: "Enable Notifications")
      /// Section header for notifications
      public static let header = L10n.tr("Settings", "notifications.header", fallback: "Notifications")
      /// Toggle label for low battery warnings
      public static let lowBattery = L10n.tr("Settings", "notifications.lowBattery", fallback: "Low Battery Warnings")
      /// Picker label for the low battery alert percentage
      public static let lowBatteryThreshold = L10n.tr("Settings", "notifications.lowBatteryThreshold", fallback: "Alert At")
      /// Toggle label for new contact discovered notifications
      public static let newContactDiscovered = L10n.tr("Settings", "notifications.newContactDiscovered", fallback: "New Contact Discovered")
      /// Button to open system settings
      public static let openSettings = L10n.tr("Settings", "notifications.openSettings", fallback: "Open Settings")
      /// Toggle label for reaction notifications
      public static let reactions = L10n.tr("Settings", "notifications.reactions", fallback: "Reactions")
      /// Toggle label for room messages notifications
      public static let roomMessages = L10n.tr("Settings", "notifications.roomMessages", fallback: "Room Messages")
      public enum Discovery {
        /// Section header for discovery notification toggles
        public static let header = L10n.tr("Settings", "notifications.discovery.header", fallback: "Discovery")
      }
      public enum LowBatteryFooter {
        /// Footer when low battery alerts are off
        public static let off = L10n.tr("Settings", "notifications.lowBatteryFooter.off", fallback: "Get notified when your radio's battery runs low.")
        /// Footer when the alert percentage is the 5% floor. %@ is the formatted percentage.
        public static func singleAlert(_ p1: Any) -> String {
          return L10n.tr("Settings", "notifications.lowBatteryFooter.singleAlert", String(describing: p1), fallback: "Notifies you once at %@.")
        }
        /// Footer when a higher alert percentage also warns at 5%. %1$@ is the chosen percentage, %2$@ is 5%.
        public static func twoAlerts(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "notifications.lowBatteryFooter.twoAlerts", String(describing: p1), String(describing: p2), fallback: "Notifies you once at %1$@ and again at %2$@.")
        }
      }
      public enum Messages {
        /// Section header for message notification toggles
        public static let header = L10n.tr("Settings", "notifications.messages.header", fallback: "Messages")
      }
    }
    public enum OfflineMaps {
      /// Offline map download detail
      public static let baseDetail = L10n.tr("Settings", "offlineMaps.baseDetail", fallback: "Base map detail")
      /// Cancel button
      public static let cancel = L10n.tr("Settings", "offlineMaps.cancel", fallback: "Cancel")
      /// Status when pack download is complete
      public static let complete = L10n.tr("Settings", "offlineMaps.complete", fallback: "Downloaded")
      /// Button to start download
      public static let download = L10n.tr("Settings", "offlineMaps.download", fallback: "Download")
      /// Hint shown before estimate is available
      public static let downloadHint = L10n.tr("Settings", "offlineMaps.downloadHint", fallback: "Enter a name and select an area to download.")
      /// Status when pack is downloading
      public static let downloading = L10n.tr("Settings", "offlineMaps.downloading", fallback: "Downloading…")
      /// Button to download a new offline region
      public static let downloadRegion = L10n.tr("Settings", "offlineMaps.downloadRegion", fallback: "Download Region")
      /// Description for empty state
      public static let emptyDescription = L10n.tr("Settings", "offlineMaps.emptyDescription", fallback: "Download map regions for use without internet.")
      /// Title for empty state when no offline packs exist
      public static let emptyTitle = L10n.tr("Settings", "offlineMaps.emptyTitle", fallback: "No Offline Maps")
      /// Estimated download size
      public static func estimatedSize(_ p1: Any) -> String {
        return L10n.tr("Settings", "offlineMaps.estimatedSize", String(describing: p1), fallback: "Approximate saved map size: ~%@")
      }
      /// Uncertainty shown beside saved map size estimates, including when a warning is visible.
      public static let estimateUncertainty = L10n.tr("Settings", "offlineMaps.estimateUncertainty", fallback: "Actual size may be much larger or smaller, depending on the area and detail.")
      /// Download exceeds available storage
      public static let exceedsStorage = L10n.tr("Settings", "offlineMaps.exceedsStorage", fallback: "Not enough storage on this device. Zoom in to select a smaller area.")
      /// Large tile download warning
      public static let largeTileWarning = L10n.tr("Settings", "offlineMaps.largeTileWarning", fallback: "Large download area. This may take a while and use significant storage.")
      /// Estimated layer size: first placeholder is the localized layer name, second is the formatted byte size.
      public static func layerEstimate(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Settings", "offlineMaps.layerEstimate", String(describing: p1), String(describing: p2), fallback: "%@: ~%@")
      }
      /// Layers section header
      public static let layers = L10n.tr("Settings", "offlineMaps.layers", fallback: "Layers")
      /// No network available
      public static let noNetwork = L10n.tr("Settings", "offlineMaps.noNetwork", fallback: "An internet connection is required to download maps.")
      /// Pause download button
      public static let pause = L10n.tr("Settings", "offlineMaps.pause", fallback: "Pause")
      /// Paused status label
      public static let paused = L10n.tr("Settings", "offlineMaps.paused", fallback: "Paused")
      /// Navigation title for region picker sheet
      public static let pickRegion = L10n.tr("Settings", "offlineMaps.pickRegion", fallback: "Select Region")
      /// Placeholder for region name text field
      public static let regionName = L10n.tr("Settings", "offlineMaps.regionName", fallback: "Region Name")
      /// Resume download button
      public static let resume = L10n.tr("Settings", "offlineMaps.resume", fallback: "Resume")
      /// Starting download…
      public static let startingDownload = L10n.tr("Settings", "offlineMaps.startingDownload", fallback: "Starting download…")
      /// Section header for storage info
      public static let storage = L10n.tr("Settings", "offlineMaps.storage", fallback: "Storage")
      /// Storage section footer
      public static let storageFooter = L10n.tr("Settings", "offlineMaps.storageFooter", fallback: "Includes shared map data and database indexes. Region sizes do not add up to this total.")
      /// Reduce detail or select a smaller area to fit the available storage.
      public static let storageRemediation = L10n.tr("Settings", "offlineMaps.storageRemediation", fallback: "Reduce detail or select a smaller area to fit the available storage.")
      /// Label for total storage used
      public static let storageUsed = L10n.tr("Settings", "offlineMaps.storageUsed", fallback: "Storage Used")
      /// Navigation title for offline maps settings
      public static let title = L10n.tr("Settings", "offlineMaps.title", fallback: "Offline Maps")
      /// Topography detail
      public static let topographyDetail = L10n.tr("Settings", "offlineMaps.topographyDetail", fallback: "Topography detail")
      /// Fallback name for unknown region
      public static let unknownRegion = L10n.tr("Settings", "offlineMaps.unknownRegion", fallback: "Unknown Region")
      public enum Detail {
        /// Detailed
        public static let detailed = L10n.tr("Settings", "offlineMaps.detail.detailed", fallback: "Detailed")
        /// More detail uses more storage and takes longer to download. Lower detail lets you save larger areas.
        public static let explanation = L10n.tr("Settings", "offlineMaps.detail.explanation", fallback: "More detail uses more storage and takes longer to download. Lower detail lets you save larger areas.")
        /// Local
        public static let local = L10n.tr("Settings", "offlineMaps.detail.local", fallback: "Local")
        /// Overview
        public static let overview = L10n.tr("Settings", "offlineMaps.detail.overview", fallback: "Overview")
        /// Regional
        public static let regional = L10n.tr("Settings", "offlineMaps.detail.regional", fallback: "Regional")
        /// %@ (zoom %@)
        public static func value(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "offlineMaps.detail.value", String(describing: p1), String(describing: p2), fallback: "%@ (zoom %@)")
        }
      }
      public enum Error {
        /// Error: insufficient disk space
        public static let insufficientDiskSpace = L10n.tr("Settings", "offlineMaps.error.insufficientDiskSpace", fallback: "Not enough storage space. At least 100 MB is required.")
        /// Choose a supported map detail level.
        public static let invalidDetail = L10n.tr("Settings", "offlineMaps.error.invalidDetail", fallback: "Choose a supported map detail level.")
        /// The selected area exceeds the offline map provider limit.
        public static let providerLimitExceeded = L10n.tr("Settings", "offlineMaps.error.providerLimitExceeded", fallback: "Reduce detail or select a smaller area to stay within the map provider's download limit.")
        /// Error: tile limit reached
        public static let tileLimitReached = L10n.tr("Settings", "offlineMaps.error.tileLimitReached", fallback: "The download tile limit has been reached.")
      }
      public enum Layer {
        /// Layer type labels
        public static let base = L10n.tr("Settings", "offlineMaps.layer.base", fallback: "Base Map")
        /// Topography
        public static let topo = L10n.tr("Settings", "offlineMaps.layer.topo", fallback: "Topography")
      }
    }
    public enum PacketScope {
      /// This information comes from the internet, not from your radio or the mesh. Adds a Network View to a message's actions, showing which mesh observers heard its packet and at what signal level. Looking a message up sends that packet's identifier (never its content) to the server below over your phone's internet connection. Coverage depends on the observer network the server watches. Town names come from Apple, which is sent the published locations of repeaters and observers, never yours.
      public static let footer = L10n.tr("Settings", "packetScope.footer", fallback: "This information comes from the internet, not from your radio or the mesh. Adds a Network View to a message's actions, showing which mesh observers heard its packet and at what signal level. Looking a message up sends that packet's identifier (never its content) to the server below over your phone's internet connection. Coverage depends on the observer network the server watches. Town names come from Apple, which is sent the published locations of repeaters and observers, never yours.")
      /// Packet Scope (opt-in CoreScope observer lookup)
      public static let header = L10n.tr("Settings", "packetScope.header", fallback: "Network View")
      /// Show observer counts on messages
      public static let observerCounts = L10n.tr("Settings", "packetScope.observerCounts", fallback: "Show observer counts on messages")
      /// Also shows, on each message you send, how many observers heard it, by looking your sent messages up automatically while a chat is open.
      public static let observerCountsFooter = L10n.tr("Settings", "packetScope.observerCountsFooter", fallback: "Also shows, on each message you send, how many observers heard it, by looking your sent messages up automatically while a chat is open.")
      /// Server
      public static let server = L10n.tr("Settings", "packetScope.server", fallback: "Server")
      /// Look Up Message Coverage
      public static let toggle = L10n.tr("Settings", "packetScope.toggle", fallback: "Look Up Message Coverage")
    }
    public enum PathFallback {
      /// Switch that clears the known route after a timeout
      public static let fallback = L10n.tr("Settings", "pathFallback.fallback", fallback: "Fall Back to Flood")
      /// Footer when path fallback is off
      public static let footerOff = L10n.tr("Settings", "pathFallback.footerOff", fallback: "If sign-in, a command, or contact telemetry doesn't work on the direct path, it stops. Flood Routing on the sign-in screen clears that node's saved path.")
      /// Footer when path fallback is on
      public static let footerOn = L10n.tr("Settings", "pathFallback.footerOn", fallback: "If sign-in, a repeater or room command, or contact telemetry doesn't work on the direct path, it's tried again once by flood.")
      /// Section header for sign-in, command, and contact telemetry path fallback
      public static let header = L10n.tr("Settings", "pathFallback.header", fallback: "Path Fallback")
    }
    public enum PathHashMode {
      /// Footer explaining path hash mode tradeoff
      public static let footer = L10n.tr("Settings", "pathHashMode.footer", fallback: "Larger hashes reduce routing collisions but limit the maximum number of hops per path. Repeaters running firmware older than 1.14.0 will not repeat messages with a hash size greater than 1 byte.")
      /// Section header for path hash mode
      public static let header = L10n.tr("Settings", "pathHashMode.header", fallback: "Path Hash Size")
      /// Label for path hash mode picker
      public static let label = L10n.tr("Settings", "pathHashMode.label", fallback: "Hash Size")
      /// Path hash mode option: 1 byte
      public static let oneByte = L10n.tr("Settings", "pathHashMode.oneByte", fallback: "1 Byte")
      /// Path hash mode option: 3 bytes
      public static let threeBytes = L10n.tr("Settings", "pathHashMode.threeBytes", fallback: "3 Bytes")
      /// Path hash mode option: 2 bytes
      public static let twoBytes = L10n.tr("Settings", "pathHashMode.twoBytes", fallback: "2 Bytes")
    }
    public enum PrivateKey {
      /// Section header describing the key type
      public static let header = L10n.tr("Settings", "privateKey.header", fallback: "64-byte Ed25519 Private Key")
    }
    public enum PublicKey {
      /// Button to copy key to clipboard
      public static let copy = L10n.tr("Settings", "publicKey.copy", fallback: "Copy to Clipboard")
      /// Footer explaining the public key's purpose
      public static let footer = L10n.tr("Settings", "publicKey.footer", fallback: "This key uniquely identifies your device on the mesh network")
      /// Section header describing the key type
      public static let header = L10n.tr("Settings", "publicKey.header", fallback: "32-byte Ed25519 Public Key")
      /// Navigation title for public key screen
      public static let title = L10n.tr("Settings", "publicKey.title", fallback: "Public Key")
      public enum Base64 {
        /// Section header for base64 representation
        public static let header = L10n.tr("Settings", "publicKey.base64.header", fallback: "Base64")
      }
    }
    public enum QuickReplies {
      /// Navigation title and Chat Settings row for Quick Replies
      public static let title = L10n.tr("Settings", "quickReplies.title", fallback: "Quick Replies")
      public enum Editor {
        /// Destructive button inside editor when editing an existing Quick Message
        public static let deleteQuickMessageButton = L10n.tr("Settings", "quickReplies.editor.deleteQuickMessageButton", fallback: "Delete Quick Message")
        /// Destructive button inside editor when editing an existing Reply
        public static let deleteReplyButton = L10n.tr("Settings", "quickReplies.editor.deleteReplyButton", fallback: "Delete Reply")
        /// Navigation title when editing an existing Quick Message
        public static let editQuickMessageTitle = L10n.tr("Settings", "quickReplies.editor.editQuickMessageTitle", fallback: "Edit Quick Message")
        /// Navigation title when editing an existing Reply
        public static let editTitle = L10n.tr("Settings", "quickReplies.editor.editTitle", fallback: "Edit Reply")
        /// Accessibility label for variable chip bar
        public static let insertVariable = L10n.tr("Settings", "quickReplies.editor.insertVariable", fallback: "Insert variable")
        /// Section header above the template text field
        public static let messageHeader = L10n.tr("Settings", "quickReplies.editor.messageHeader", fallback: "Message")
        /// Navigation title when creating a new Quick Message
        public static let newQuickMessageTitle = L10n.tr("Settings", "quickReplies.editor.newQuickMessageTitle", fallback: "New Quick Message")
        /// Navigation title when creating a new Reply
        public static let newTitle = L10n.tr("Settings", "quickReplies.editor.newTitle", fallback: "New Reply")
        /// Placeholder inside Reply editor text field
        public static let placeholder = L10n.tr("Settings", "quickReplies.editor.placeholder", fallback: "Type a reply or insert variables below")
        /// Preview text in editor footer; %@ is the resolved sample output
        public static func previewSample(_ p1: Any) -> String {
          return L10n.tr("Settings", "quickReplies.editor.previewSample", String(describing: p1), fallback: "Preview: %@")
        }
        /// Placeholder inside Quick Message editor text field
        public static let quickMessagePlaceholder = L10n.tr("Settings", "quickReplies.editor.quickMessagePlaceholder", fallback: "Type a message or insert variables below")
      }
      public enum MessageReplies {
        /// Action button inside Replies section to add a new reply
        public static let addButton = L10n.tr("Settings", "quickReplies.messageReplies.addButton", fallback: "Add Reply")
        /// Section footer explaining automatic placement and DM path gating
        public static let footer = L10n.tr("Settings", "quickReplies.messageReplies.footer", fallback: "Shown when long-pressing an incoming message. Templates requiring a path are hidden on direct DMs.")
        /// Section header for incoming message replies
        public static let header = L10n.tr("Settings", "quickReplies.messageReplies.header", fallback: "Replies")
      }
      public enum PathFormat {
        /// Section footer for global path formatting options
        public static let footer = L10n.tr("Settings", "quickReplies.pathFormat.footer", fallback: "Applies to Path, First Hop, and Last Hop.")
        /// Section header for global path formatting options
        public static let header = L10n.tr("Settings", "quickReplies.pathFormat.header", fallback: "Path Format")
        /// Toggle label for uppercase hop hex bytes
        public static let uppercaseHex = L10n.tr("Settings", "quickReplies.pathFormat.uppercaseHex", fallback: "Uppercase Hex")
        public enum Separator {
          /// Arrow separator option
          public static let arrow = L10n.tr("Settings", "quickReplies.pathFormat.separator.arrow", fallback: "A1 → 2B")
          /// Comma separator option
          public static let comma = L10n.tr("Settings", "quickReplies.pathFormat.separator.comma", fallback: "A1,2B")
          /// Picker label for path hop separator
          public static let label = L10n.tr("Settings", "quickReplies.pathFormat.separator.label", fallback: "Separator")
          /// Space separator option
          public static let space = L10n.tr("Settings", "quickReplies.pathFormat.separator.space", fallback: "A1 2B")
        }
        public enum ZeroHop {
          /// 0-hop label option: direct
          public static let direct = L10n.tr("Settings", "quickReplies.pathFormat.zeroHop.direct", fallback: "direct")
          /// Picker label for 0-hop arrival formatting
          public static let label = L10n.tr("Settings", "quickReplies.pathFormat.zeroHop.label", fallback: "0-Hop Label")
          /// 0-hop label option: 0-hop
          public static let zeroHop = L10n.tr("Settings", "quickReplies.pathFormat.zeroHop.zeroHop", fallback: "0-hop")
        }
      }
      public enum QuickMessages {
        /// Action button inside Quick Messages section to add a new quick message
        public static let addButton = L10n.tr("Settings", "quickReplies.quickMessages.addButton", fallback: "Add Quick Message")
        /// Section footer for standalone messages
        public static let footer = L10n.tr("Settings", "quickReplies.quickMessages.footer", fallback: "Available from the plus menu in any channel or DM.")
        /// Section header for standalone plain-text messages
        public static let header = L10n.tr("Settings", "quickReplies.quickMessages.header", fallback: "Quick Messages")
      }
      public enum RestoreDefaults {
        /// Button to reset Quick Replies to starter defaults
        public static let button = L10n.tr("Settings", "quickReplies.restoreDefaults.button", fallback: "Restore Defaults")
        /// Confirmation button to restore default Quick Replies
        public static let confirm = L10n.tr("Settings", "quickReplies.restoreDefaults.confirm", fallback: "Restore")
        /// Confirmation message before restoring default Quick Replies
        public static let message = L10n.tr("Settings", "quickReplies.restoreDefaults.message", fallback: "Your custom Quick Replies and path formatting will be replaced with the defaults.")
        /// Confirmation title before restoring default Quick Replies
        public static let title = L10n.tr("Settings", "quickReplies.restoreDefaults.title", fallback: "Restore Defaults?")
      }
      public enum Token {
        /// Variable chip label for current altitude
        public static let altitude = L10n.tr("Settings", "quickReplies.token.altitude", fallback: "Altitude")
        /// Variable chip label for arrival count
        public static let arrivals = L10n.tr("Settings", "quickReplies.token.arrivals", fallback: "Arrivals")
        /// Variable chip label for connected radio battery percentage
        public static let battery = L10n.tr("Settings", "quickReplies.token.battery", fallback: "Battery")
        /// Variable chip label for latitude and longitude coordinates
        public static let coords = L10n.tr("Settings", "quickReplies.token.coords", fallback: "Coordinates")
        /// Variable chip label for current local date
        public static let date = L10n.tr("Settings", "quickReplies.token.date", fallback: "Date")
        /// Variable chip label for first repeater hop
        public static let firstHop = L10n.tr("Settings", "quickReplies.token.firstHop", fallback: "First Hop")
        /// Variable chip label for first repeater name
        public static let firstHopName = L10n.tr("Settings", "quickReplies.token.firstHopName", fallback: "First Hop Name")
        /// Variable chip label for Maidenhead grid square
        public static let grid = L10n.tr("Settings", "quickReplies.token.grid", fallback: "Grid")
        /// Variable chip label for hop count
        public static let hops = L10n.tr("Settings", "quickReplies.token.hops", fallback: "Hops")
        /// Variable chip label for last repeater hop
        public static let lastHop = L10n.tr("Settings", "quickReplies.token.lastHop", fallback: "Last Hop")
        /// Variable chip label for last repeater name
        public static let lastHopName = L10n.tr("Settings", "quickReplies.token.lastHopName", fallback: "Last Hop Name")
        /// Variable chip label for received message time
        public static let msgTime = L10n.tr("Settings", "quickReplies.token.msgTime", fallback: "Message Time")
        /// Variable chip label for packet path
        public static let path = L10n.tr("Settings", "quickReplies.token.path", fallback: "Path")
        /// Variable chip label for active region scope
        public static let region = L10n.tr("Settings", "quickReplies.token.region", fallback: "Region")
        /// Variable chip label for signal strength in dBm
        public static let rssi = L10n.tr("Settings", "quickReplies.token.rssi", fallback: "RSSI")
        /// Variable chip label for message sender
        public static let sender = L10n.tr("Settings", "quickReplies.token.sender", fallback: "Sender")
        /// Variable chip label for signal-to-noise ratio
        public static let snr = L10n.tr("Settings", "quickReplies.token.snr", fallback: "SNR")
        /// Variable chip label for current local time
        public static let time = L10n.tr("Settings", "quickReplies.token.time", fallback: "Time")
        /// Variable chip label for current UTC time
        public static let utc = L10n.tr("Settings", "quickReplies.token.utc", fallback: "UTC")
        /// Variable chip label for connected radio battery voltage
        public static let voltage = L10n.tr("Settings", "quickReplies.token.voltage", fallback: "Voltage")
      }
    }
    public enum Radio {
      /// Footer explaining radio presets. Location is geographic filter, not mesh Region.
      public static let footer = L10n.tr("Settings", "radio.footer", fallback: "Choose a preset matching nearby radios. MeshCore devices must use the same radio settings in order to communicate.")
      /// Section header for radio settings
      public static let header = L10n.tr("Settings", "radio.header", fallback: "Radio")
      /// Label for radio preset picker
      public static let preset = L10n.tr("Settings", "radio.preset", fallback: "Radio Preset")
      /// Radio row and PresetLocationView navigation title. Not Settings → Location (GPS pin).
      public static let presetLocation = L10n.tr("Settings", "radio.presetLocation", fallback: "Location")
      /// Location: RadioPresetSection.swift - Footer line listing the user's region
      public static func regionFooter(_ p1: Any) -> String {
        return L10n.tr("Settings", "radio.regionFooter", String(describing: p1), fallback: "Showing presets for %@.")
      }
      /// Location: RadioPresetSection.swift - Footer reminding the operator to comply with local radio laws
      public static let regulationsFooter = L10n.tr("Settings", "radio.regulationsFooter", fallback: "You are responsible for complying with local radio laws.")
      /// Toggle label for repeat mode
      public static let repeatMode = L10n.tr("Settings", "radio.repeatMode", fallback: "Repeat Mode")
      public enum PresetLocation {
        /// Open Settings alert message when Use my location is denied or restricted.
        public static let denied = L10n.tr("Settings", "radio.presetLocation.denied", fallback: "Location permission was previously denied. Please enable it in Settings to fill country and state.")
        /// Footer on the Radio location section and the Location subpage.
        public static let footer = L10n.tr("Settings", "radio.presetLocation.footer", fallback: "Filters the preset list. Does not change the radio.")
        /// Trailing value when the place is unset: Location row, and empty Country / State rows in RegionPickerRows (Radio and onboarding).
        public static let notSet = L10n.tr("Settings", "radio.presetLocation.notSet", fallback: "Not set")
        public enum UseMyLocation {
          /// errorAlert when Use my location is authorized but resolve() returns nil.
          public static let failure = L10n.tr("Settings", "radio.presetLocation.useMyLocation.failure", fallback: "Couldn't determine a place from your location. Choose country and state.")
          /// Visible label + VoiceOver value on Use my location while GPS / geocode is in flight. Not onboarding region.resolving.
          public static let locating = L10n.tr("Settings", "radio.presetLocation.useMyLocation.locating", fallback: "Finding your location…")
        }
      }
      public enum RepeatMode {
        /// Accessibility hint for repeat mode toggle
        public static let accessibilityHint = L10n.tr("Settings", "radio.repeatMode.accessibilityHint", fallback: "Enabling this will disconnect you from the main mesh network")
        /// Footer explaining repeat mode
        public static let footer = L10n.tr("Settings", "radio.repeatMode.footer", fallback: "Creates a local repeater on a dedicated frequency. Useful for hiking and remote areas.")
        public enum Confirm {
          /// Confirmation dialog enable button
          public static let enable = L10n.tr("Settings", "radio.repeatMode.confirm.enable", fallback: "Enable")
          /// Confirmation dialog message for enabling repeat mode
          public static let message = L10n.tr("Settings", "radio.repeatMode.confirm.message", fallback: "You will be disconnected from the main mesh network. Only devices on the same Repeat Mode frequency will be reachable.")
          /// Confirmation dialog title for enabling repeat mode
          public static let title = L10n.tr("Settings", "radio.repeatMode.confirm.title", fallback: "Enable Repeat Mode?")
        }
      }
    }
    public enum RadioCleanup {
      /// Radio data removed
      public static let completed = L10n.tr("Settings", "radioCleanup.completed", fallback: "Radio data removed")
      /// Hidden messages from this radio may still be on this installation.
      public static let failed = L10n.tr("Settings", "radioCleanup.failed", fallback: "Hidden messages from this radio may still be on this installation.")
      /// Try Radio Cleanup Again for %@
      public static func retryAccessibility(_ p1: Any) -> String {
        return L10n.tr("Settings", "radioCleanup.retryAccessibility", String(describing: p1), fallback: "Try Radio Cleanup Again for %@")
      }
      /// Removing radio data
      public static let running = L10n.tr("Settings", "radioCleanup.running", fallback: "Removing radio data")
      /// Cleanup
      public static let title = L10n.tr("Settings", "radioCleanup.title", fallback: "Cleanup")
    }
    public enum RadioSetUp {
      /// Set-up question - explanation; %@ is the radio's current node name, like 480A1F8A
      public static func body(_ p1: Any) -> String {
        return L10n.tr("Settings", "radioSetUp.body", String(describing: p1), fallback: "This radio is a new node, %@, with no history in this app. You can set it up as one of your nodes instead: it takes that node's key, and your chats, contacts and channels come with it.")
      }
      /// Set-up failed footer
      public static let failedFooter = L10n.tr("Settings", "radioSetUp.failedFooter", fallback: "Nothing else was changed. You can try again the next time this radio connects.")
      /// Set-up progress; %@ is the saved node name
      public static func settingUp(_ p1: Any) -> String {
        return L10n.tr("Settings", "radioSetUp.settingUp", String(describing: p1), fallback: "Setting up as %@…")
      }
      /// Set-up progress footer
      public static let settingUpFooter = L10n.tr("Settings", "radioSetUp.settingUpFooter", fallback: "Writing the key, then reconnecting.")
      /// Set-up question - button; %@ is one of the user's saved node names
      public static func setUpAs(_ p1: Any) -> String {
        return L10n.tr("Settings", "radioSetUp.setUpAs", String(describing: p1), fallback: "Set Up as %@")
      }
      /// Set-up question - footer under the set-up buttons
      public static let setUpFooter = L10n.tr("Settings", "radioSetUp.setUpFooter", fallback: "The key comes from this iPhone, so your other radio doesn't need to be on. Next, you'll see what else will be copied before anything is written.")
      /// Set-up question for a blank radio - sheet title
      public static let title = L10n.tr("Settings", "radioSetUp.title", fallback: "New Radio")
      /// Set-up question - button keeping the radio as its own new node
      public static let useAsNewNode = L10n.tr("Settings", "radioSetUp.useAsNewNode", fallback: "Use as a New Node")
      /// Set-up question - footer under Use as a New Node
      public static let useAsNewNodeFooter = L10n.tr("Settings", "radioSetUp.useAsNewNodeFooter", fallback: "Keep this radio as the node it is now. You won't be asked again for this radio.")
      public enum Confirm {
        /// Set-up confirmation - confirm button
        public static let button = L10n.tr("Settings", "radioSetUp.confirm.button", fallback: "Set Up")
        /// Set-up confirmation - message; %1$@ is the radio's current node, %2$@ the saved node
        public static func message(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "radioSetUp.confirm.message", String(describing: p1), String(describing: p2), fallback: "This replaces the radio's own key, so the node %1$@ goes away. Keep your other %2$@ radio switched off while you use this one.")
        }
        /// Set-up confirmation - title; %@ is the saved node name
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Settings", "radioSetUp.confirm.title", String(describing: p1), fallback: "Set Up as %@?")
        }
      }
      public enum Error {
        /// Set-up error - the saved key is gone
        public static let keyNotSaved = L10n.tr("Settings", "radioSetUp.error.keyNotSaved", fallback: "This iPhone no longer has that node's key.")
        /// Set-up error - the radio did not take the key
        public static let radioKeptItsKey = L10n.tr("Settings", "radioSetUp.error.radioKeptItsKey", fallback: "The radio didn't take the key. Its firmware may not support key import.")
      }
    }
    public enum RadioWiFi {
      /// Button that clears the radio's saved WiFi settings
      public static let clear = L10n.tr("Settings", "radioWiFi.clear", fallback: "Clear WiFi Settings")
      /// Toggle for the radio's WiFi radio
      public static let enabled = L10n.tr("Settings", "radioWiFi.enabled", fallback: "WiFi")
      /// Footer for the radio WiFi section
      public static let footer = L10n.tr("Settings", "radioWiFi.footer", fallback: "The radio joins this network after a reboot.")
      /// Accessibility label that hides the WiFi password
      public static let hidePassword = L10n.tr("Settings", "radioWiFi.hidePassword", fallback: "Hide Password")
      /// Label for the radio's IP address
      public static let ipAddress = L10n.tr("Settings", "radioWiFi.ipAddress", fallback: "IP Address")
      /// Label for the radio's WiFi network
      public static let network = L10n.tr("Settings", "radioWiFi.network", fallback: "Network")
      /// Field label for the network name
      public static let networkName = L10n.tr("Settings", "radioWiFi.networkName", fallback: "Network Name")
      /// Field label for the WiFi password
      public static let password = L10n.tr("Settings", "radioWiFi.password", fallback: "Password")
      /// Button that reboots to apply WiFi changes
      public static let rebootToApply = L10n.tr("Settings", "radioWiFi.rebootToApply", fallback: "Reboot to Apply")
      /// Accessibility label that reveals the WiFi password
      public static let showPassword = L10n.tr("Settings", "radioWiFi.showPassword", fallback: "Show Password")
      /// Label for the radio WiFi status
      public static let status = L10n.tr("Settings", "radioWiFi.status", fallback: "Status")
      public enum Alert {
        public enum Clear {
          /// Clear confirmation when the phone is connected over Bluetooth
          public static let message = L10n.tr("Settings", "radioWiFi.alert.clear.message", fallback: "The radio forgets the saved network name and password after it reboots. If its firmware has a built-in network, it joins that network instead.")
          /// Title for the clear WiFi confirmation
          public static let title = L10n.tr("Settings", "radioWiFi.alert.clear.title", fallback: "Clear WiFi Settings?")
          /// Clear confirmation when the phone is connected over WiFi
          public static let wifiMessage = L10n.tr("Settings", "radioWiFi.alert.clear.wifiMessage", fallback: "The radio forgets the saved network name and password after it reboots. It may not be reachable at this address. If that happens, connect over Bluetooth. If its firmware has a built-in network, it joins that network instead.")
        }
        public enum Reboot {
          /// Reboot confirmation when WiFi is turned off
          public static let disabled = L10n.tr("Settings", "radioWiFi.alert.reboot.disabled", fallback: "The radio will restart with WiFi turned off. It will no longer accept WiFi connections.")
          /// Reboot confirmation when a network name is stored. %@ is the network name.
          public static func join(_ p1: Any) -> String {
            return L10n.tr("Settings", "radioWiFi.alert.reboot.join", String(describing: p1), fallback: "The radio will restart and then join %@. The phone disconnects until the radio is back.")
          }
          /// Reboot confirmation when no network name is stored
          public static let restart = L10n.tr("Settings", "radioWiFi.alert.reboot.restart", fallback: "The radio will restart. The phone disconnects until the radio is back.")
          /// Title for the radio WiFi reboot confirmation
          public static let title = L10n.tr("Settings", "radioWiFi.alert.reboot.title", fallback: "Reboot the radio?")
        }
        public enum Save {
          /// Title before saving a network while connected over WiFi
          public static let title = L10n.tr("Settings", "radioWiFi.alert.save.title", fallback: "Save this network?")
        }
        public enum TurnOff {
          /// Confirm button before turning WiFi off
          public static let confirm = L10n.tr("Settings", "radioWiFi.alert.turnOff.confirm", fallback: "Turn Off")
          /// Title before turning WiFi off while connected over WiFi
          public static let title = L10n.tr("Settings", "radioWiFi.alert.turnOff.title", fallback: "Turn off WiFi?")
        }
        public enum WifiTransport {
          /// Warning before a WiFi change while connected over WiFi
          public static let message = L10n.tr("Settings", "radioWiFi.alert.wifiTransport.message", fallback: "After the radio reboots, it may not be reachable at this address. If that happens, connect over Bluetooth.")
        }
      }
      public enum Editor {
        /// Editor footer when the network name is empty
        public static let emptyName = L10n.tr("Settings", "radioWiFi.editor.emptyName", fallback: "Enter a network name.")
        /// Editor footer when the name and password are within the limits
        public static let footer = L10n.tr("Settings", "radioWiFi.editor.footer", fallback: "The radio uses this network after it reboots. A network name can be up to 32 bytes, and a password up to 63 bytes. Leave the password blank to store no password.")
        /// Editor footer when the network name is too long
        public static let nameLength = L10n.tr("Settings", "radioWiFi.editor.nameLength", fallback: "A network name can be up to 32 bytes.")
        /// Editor footer when the password is too long
        public static let passwordLength = L10n.tr("Settings", "radioWiFi.editor.passwordLength", fallback: "A password can be up to 63 bytes.")
        /// Editor footer when a credential contains a character the firmware cannot store
        public static let unsupportedCharacter = L10n.tr("Settings", "radioWiFi.editor.unsupportedCharacter", fallback: "The network name or password contains a character this radio can't store.")
      }
      public enum Network {
        /// Shown when the radio has no saved network name
        public static let notSet = L10n.tr("Settings", "radioWiFi.network.notSet", fallback: "None")
      }
      public enum Status {
        /// Radio WiFi status when associated
        public static let connected = L10n.tr("Settings", "radioWiFi.status.connected", fallback: "Connected")
        /// Radio WiFi status when not associated
        public static let notConnected = L10n.tr("Settings", "radioWiFi.status.notConnected", fallback: "Not Connected")
      }
    }
    public enum RegenerateIdentity {
      /// Button to generate a new key
      public static let generate = L10n.tr("Settings", "regenerateIdentity.generate", fallback: "Generate Key")
      /// Progress label while generating
      public static let generating = L10n.tr("Settings", "regenerateIdentity.generating", fallback: "Generating…")
      /// Section header for regenerate identity
      public static let header = L10n.tr("Settings", "regenerateIdentity.header", fallback: "Identity")
      /// Progress label while importing key to device
      public static let importing = L10n.tr("Settings", "regenerateIdentity.importing", fallback: "Importing…")
      /// Button to apply the generated key to the device
      public static let replace = L10n.tr("Settings", "regenerateIdentity.replace", fallback: "Use This Key")
      /// Button label to open regenerate identity sheet
      public static let title = L10n.tr("Settings", "regenerateIdentity.title", fallback: "Regenerate Key")
      public enum Alert {
        public enum Replace {
          /// Alert confirm button for replace identity
          public static let confirm = L10n.tr("Settings", "regenerateIdentity.alert.replace.confirm", fallback: "Replace")
          /// Alert message for replace identity
          public static let message = L10n.tr("Settings", "regenerateIdentity.alert.replace.message", fallback: "This will permanently replace your device's identity. Other devices will see you as a new contact.")
          /// Alert title for replace identity confirmation
          public static let title = L10n.tr("Settings", "regenerateIdentity.alert.replace.title", fallback: "Replace Identity?")
        }
      }
      public enum Error {
        /// Error when device rejects the key
        public static let deviceRejected = L10n.tr("Settings", "regenerateIdentity.error.deviceRejected", fallback: "The device rejected the key. Please try again.")
        /// Error when firmware does not support key import
        public static let featureDisabled = L10n.tr("Settings", "regenerateIdentity.error.featureDisabled", fallback: "Key import is not supported by this firmware version")
      }
      public enum Prefix {
        /// Footer explaining vanity prefix
        public static let footer = L10n.tr("Settings", "regenerateIdentity.prefix.footer", fallback: "Optionally specify up to 4 hex characters your public key should start with. Longer prefixes take more time.")
        /// Disclosure group label for custom prefix
        public static let label = L10n.tr("Settings", "regenerateIdentity.prefix.label", fallback: "Custom Prefix")
        /// Placeholder for prefix text field
        public static let placeholder = L10n.tr("Settings", "regenerateIdentity.prefix.placeholder", fallback: "e.g. 2BA1")
        public enum Error {
          /// Error when prefix is 00 or FF
          public static let reserved = L10n.tr("Settings", "regenerateIdentity.prefix.error.reserved", fallback: "00 and FF are reserved and cannot be used")
        }
      }
      public enum Sheet {
        /// Explanation of what regenerating identity does
        public static let explanation = L10n.tr("Settings", "regenerateIdentity.sheet.explanation", fallback: "Generate a new Ed25519 keypair to replace your device's current identity. All contacts will need to re-discover your device.")
        /// Navigation title for the regenerate identity sheet
        public static let title = L10n.tr("Settings", "regenerateIdentity.sheet.title", fallback: "Regenerate Key")
      }
    }
    public enum Region {
      public enum Subdivision {
        /// Location: RegionalAreas.subdivisionDisplayName - Australian Capital Territory (AU-ACT) state name
        public static let auAct = L10n.tr("Settings", "region.subdivision.AU-ACT", fallback: "Australian Capital Territory")
        /// Location: RegionalAreas.subdivisionDisplayName - New South Wales (AU-NSW) state name
        public static let auNsw = L10n.tr("Settings", "region.subdivision.AU-NSW", fallback: "New South Wales")
        /// Location: RegionalAreas.subdivisionDisplayName - Northern Territory (AU-NT) state name
        public static let auNt = L10n.tr("Settings", "region.subdivision.AU-NT", fallback: "Northern Territory")
        /// Location: RegionalAreas.subdivisionDisplayName - Queensland (AU-QLD) state name
        public static let auQld = L10n.tr("Settings", "region.subdivision.AU-QLD", fallback: "Queensland")
        /// Location: RegionalAreas.subdivisionDisplayName - South Australia (AU-SA) state name
        public static let auSa = L10n.tr("Settings", "region.subdivision.AU-SA", fallback: "South Australia")
        /// Location: RegionalAreas.subdivisionDisplayName - Tasmania (AU-TAS) state name
        public static let auTas = L10n.tr("Settings", "region.subdivision.AU-TAS", fallback: "Tasmania")
        /// Location: RegionalAreas.subdivisionDisplayName - Victoria (AU-VIC) state name
        public static let auVic = L10n.tr("Settings", "region.subdivision.AU-VIC", fallback: "Victoria")
        /// Location: RegionalAreas.subdivisionDisplayName - Western Australia (AU-WA) state name
        public static let auWa = L10n.tr("Settings", "region.subdivision.AU-WA", fallback: "Western Australia")
        /// Location: RegionalAreas.subdivisionDisplayName - Alberta (CA-AB) province name
        public static let caAb = L10n.tr("Settings", "region.subdivision.CA-AB", fallback: "Alberta")
        /// Location: RegionalAreas.subdivisionDisplayName - British Columbia (CA-BC) province name
        public static let caBc = L10n.tr("Settings", "region.subdivision.CA-BC", fallback: "British Columbia")
        /// Location: RegionalAreas.subdivisionDisplayName - Manitoba (CA-MB) province name
        public static let caMb = L10n.tr("Settings", "region.subdivision.CA-MB", fallback: "Manitoba")
        /// Location: RegionalAreas.subdivisionDisplayName - New Brunswick (CA-NB) province name
        public static let caNb = L10n.tr("Settings", "region.subdivision.CA-NB", fallback: "New Brunswick")
        /// Location: RegionalAreas.subdivisionDisplayName - Newfoundland and Labrador (CA-NL) province name
        public static let caNl = L10n.tr("Settings", "region.subdivision.CA-NL", fallback: "Newfoundland and Labrador")
        /// Location: RegionalAreas.subdivisionDisplayName - Nova Scotia (CA-NS) province name
        public static let caNs = L10n.tr("Settings", "region.subdivision.CA-NS", fallback: "Nova Scotia")
        /// Location: RegionalAreas.subdivisionDisplayName - Northwest Territories (CA-NT) province name
        public static let caNt = L10n.tr("Settings", "region.subdivision.CA-NT", fallback: "Northwest Territories")
        /// Location: RegionalAreas.subdivisionDisplayName - Nunavut (CA-NU) province name
        public static let caNu = L10n.tr("Settings", "region.subdivision.CA-NU", fallback: "Nunavut")
        /// Location: RegionalAreas.subdivisionDisplayName - Ontario (CA-ON) province name
        public static let caOn = L10n.tr("Settings", "region.subdivision.CA-ON", fallback: "Ontario")
        /// Location: RegionalAreas.subdivisionDisplayName - Prince Edward Island (CA-PE) province name
        public static let caPe = L10n.tr("Settings", "region.subdivision.CA-PE", fallback: "Prince Edward Island")
        /// Location: RegionalAreas.subdivisionDisplayName - Quebec (CA-QC) province name
        public static let caQc = L10n.tr("Settings", "region.subdivision.CA-QC", fallback: "Quebec")
        /// Location: RegionalAreas.subdivisionDisplayName - Saskatchewan (CA-SK) province name
        public static let caSk = L10n.tr("Settings", "region.subdivision.CA-SK", fallback: "Saskatchewan")
        /// Location: RegionalAreas.subdivisionDisplayName - Yukon (CA-YT) province name
        public static let caYt = L10n.tr("Settings", "region.subdivision.CA-YT", fallback: "Yukon")
        /// Location: RegionalAreas.subdivisionDisplayName - Alaska (US-AK) state name
        public static let usAk = L10n.tr("Settings", "region.subdivision.US-AK", fallback: "Alaska")
        /// Location: RegionalAreas.subdivisionDisplayName - Alabama (US-AL) state name
        public static let usAl = L10n.tr("Settings", "region.subdivision.US-AL", fallback: "Alabama")
        /// Location: RegionalAreas.subdivisionDisplayName - Arkansas (US-AR) state name
        public static let usAr = L10n.tr("Settings", "region.subdivision.US-AR", fallback: "Arkansas")
        /// Location: RegionalAreas.subdivisionDisplayName - Arizona (US-AZ) state name
        public static let usAz = L10n.tr("Settings", "region.subdivision.US-AZ", fallback: "Arizona")
        /// Location: RegionalAreas.subdivisionDisplayName - California (US-CA) state name
        public static let usCa = L10n.tr("Settings", "region.subdivision.US-CA", fallback: "California")
        /// Location: RegionalAreas.subdivisionDisplayName - Colorado (US-CO) state name
        public static let usCo = L10n.tr("Settings", "region.subdivision.US-CO", fallback: "Colorado")
        /// Location: RegionalAreas.subdivisionDisplayName - Connecticut (US-CT) state name
        public static let usCt = L10n.tr("Settings", "region.subdivision.US-CT", fallback: "Connecticut")
        /// Location: RegionalAreas.subdivisionDisplayName - District of Columbia (US-DC) state name
        public static let usDc = L10n.tr("Settings", "region.subdivision.US-DC", fallback: "District of Columbia")
        /// Location: RegionalAreas.subdivisionDisplayName - Delaware (US-DE) state name
        public static let usDe = L10n.tr("Settings", "region.subdivision.US-DE", fallback: "Delaware")
        /// Location: RegionalAreas.subdivisionDisplayName - Florida (US-FL) state name
        public static let usFl = L10n.tr("Settings", "region.subdivision.US-FL", fallback: "Florida")
        /// Location: RegionalAreas.subdivisionDisplayName - Georgia (US-GA) state name
        public static let usGa = L10n.tr("Settings", "region.subdivision.US-GA", fallback: "Georgia")
        /// Location: RegionalAreas.subdivisionDisplayName - Hawaii (US-HI) state name
        public static let usHi = L10n.tr("Settings", "region.subdivision.US-HI", fallback: "Hawaii")
        /// Location: RegionalAreas.subdivisionDisplayName - Iowa (US-IA) state name
        public static let usIa = L10n.tr("Settings", "region.subdivision.US-IA", fallback: "Iowa")
        /// Location: RegionalAreas.subdivisionDisplayName - Idaho (US-ID) state name
        public static let usId = L10n.tr("Settings", "region.subdivision.US-ID", fallback: "Idaho")
        /// Location: RegionalAreas.subdivisionDisplayName - Illinois (US-IL) state name
        public static let usIl = L10n.tr("Settings", "region.subdivision.US-IL", fallback: "Illinois")
        /// Location: RegionalAreas.subdivisionDisplayName - Indiana (US-IN) state name
        public static let usIn = L10n.tr("Settings", "region.subdivision.US-IN", fallback: "Indiana")
        /// Location: RegionalAreas.subdivisionDisplayName - Kansas (US-KS) state name
        public static let usKs = L10n.tr("Settings", "region.subdivision.US-KS", fallback: "Kansas")
        /// Location: RegionalAreas.subdivisionDisplayName - Kentucky (US-KY) state name
        public static let usKy = L10n.tr("Settings", "region.subdivision.US-KY", fallback: "Kentucky")
        /// Location: RegionalAreas.subdivisionDisplayName - Louisiana (US-LA) state name
        public static let usLa = L10n.tr("Settings", "region.subdivision.US-LA", fallback: "Louisiana")
        /// Location: RegionalAreas.subdivisionDisplayName - Massachusetts (US-MA) state name
        public static let usMa = L10n.tr("Settings", "region.subdivision.US-MA", fallback: "Massachusetts")
        /// Location: RegionalAreas.subdivisionDisplayName - Maryland (US-MD) state name
        public static let usMd = L10n.tr("Settings", "region.subdivision.US-MD", fallback: "Maryland")
        /// Location: RegionalAreas.subdivisionDisplayName - Maine (US-ME) state name
        public static let usMe = L10n.tr("Settings", "region.subdivision.US-ME", fallback: "Maine")
        /// Location: RegionalAreas.subdivisionDisplayName - Michigan (US-MI) state name
        public static let usMi = L10n.tr("Settings", "region.subdivision.US-MI", fallback: "Michigan")
        /// Location: RegionalAreas.subdivisionDisplayName - Minnesota (US-MN) state name
        public static let usMn = L10n.tr("Settings", "region.subdivision.US-MN", fallback: "Minnesota")
        /// Location: RegionalAreas.subdivisionDisplayName - Missouri (US-MO) state name
        public static let usMo = L10n.tr("Settings", "region.subdivision.US-MO", fallback: "Missouri")
        /// Location: RegionalAreas.subdivisionDisplayName - Mississippi (US-MS) state name
        public static let usMs = L10n.tr("Settings", "region.subdivision.US-MS", fallback: "Mississippi")
        /// Location: RegionalAreas.subdivisionDisplayName - Montana (US-MT) state name
        public static let usMt = L10n.tr("Settings", "region.subdivision.US-MT", fallback: "Montana")
        /// Location: RegionalAreas.subdivisionDisplayName - North Carolina (US-NC) state name
        public static let usNc = L10n.tr("Settings", "region.subdivision.US-NC", fallback: "North Carolina")
        /// Location: RegionalAreas.subdivisionDisplayName - North Dakota (US-ND) state name
        public static let usNd = L10n.tr("Settings", "region.subdivision.US-ND", fallback: "North Dakota")
        /// Location: RegionalAreas.subdivisionDisplayName - Nebraska (US-NE) state name
        public static let usNe = L10n.tr("Settings", "region.subdivision.US-NE", fallback: "Nebraska")
        /// Location: RegionalAreas.subdivisionDisplayName - New Hampshire (US-NH) state name
        public static let usNh = L10n.tr("Settings", "region.subdivision.US-NH", fallback: "New Hampshire")
        /// Location: RegionalAreas.subdivisionDisplayName - New Jersey (US-NJ) state name
        public static let usNj = L10n.tr("Settings", "region.subdivision.US-NJ", fallback: "New Jersey")
        /// Location: RegionalAreas.subdivisionDisplayName - New Mexico (US-NM) state name
        public static let usNm = L10n.tr("Settings", "region.subdivision.US-NM", fallback: "New Mexico")
        /// Location: RegionalAreas.subdivisionDisplayName - Nevada (US-NV) state name
        public static let usNv = L10n.tr("Settings", "region.subdivision.US-NV", fallback: "Nevada")
        /// Location: RegionalAreas.subdivisionDisplayName - New York (US-NY) state name
        public static let usNy = L10n.tr("Settings", "region.subdivision.US-NY", fallback: "New York")
        /// Location: RegionalAreas.subdivisionDisplayName - Ohio (US-OH) state name
        public static let usOh = L10n.tr("Settings", "region.subdivision.US-OH", fallback: "Ohio")
        /// Location: RegionalAreas.subdivisionDisplayName - Oklahoma (US-OK) state name
        public static let usOk = L10n.tr("Settings", "region.subdivision.US-OK", fallback: "Oklahoma")
        /// Location: RegionalAreas.subdivisionDisplayName - Oregon (US-OR) state name
        public static let usOr = L10n.tr("Settings", "region.subdivision.US-OR", fallback: "Oregon")
        /// Location: RegionalAreas.subdivisionDisplayName - Pennsylvania (US-PA) state name
        public static let usPa = L10n.tr("Settings", "region.subdivision.US-PA", fallback: "Pennsylvania")
        /// Location: RegionalAreas.subdivisionDisplayName - Rhode Island (US-RI) state name
        public static let usRi = L10n.tr("Settings", "region.subdivision.US-RI", fallback: "Rhode Island")
        /// Location: RegionalAreas.subdivisionDisplayName - South Carolina (US-SC) state name
        public static let usSc = L10n.tr("Settings", "region.subdivision.US-SC", fallback: "South Carolina")
        /// Location: RegionalAreas.subdivisionDisplayName - South Dakota (US-SD) state name
        public static let usSd = L10n.tr("Settings", "region.subdivision.US-SD", fallback: "South Dakota")
        /// Location: RegionalAreas.subdivisionDisplayName - Tennessee (US-TN) state name
        public static let usTn = L10n.tr("Settings", "region.subdivision.US-TN", fallback: "Tennessee")
        /// Location: RegionalAreas.subdivisionDisplayName - Texas (US-TX) state name
        public static let usTx = L10n.tr("Settings", "region.subdivision.US-TX", fallback: "Texas")
        /// Location: RegionalAreas.subdivisionDisplayName - Utah (US-UT) state name
        public static let usUt = L10n.tr("Settings", "region.subdivision.US-UT", fallback: "Utah")
        /// Location: RegionalAreas.subdivisionDisplayName - Virginia (US-VA) state name
        public static let usVa = L10n.tr("Settings", "region.subdivision.US-VA", fallback: "Virginia")
        /// Location: RegionalAreas.subdivisionDisplayName - Vermont (US-VT) state name
        public static let usVt = L10n.tr("Settings", "region.subdivision.US-VT", fallback: "Vermont")
        /// Location: RegionalAreas.subdivisionDisplayName - Washington (US-WA) state name
        public static let usWa = L10n.tr("Settings", "region.subdivision.US-WA", fallback: "Washington")
        /// Location: RegionalAreas.subdivisionDisplayName - Wisconsin (US-WI) state name
        public static let usWi = L10n.tr("Settings", "region.subdivision.US-WI", fallback: "Wisconsin")
        /// Location: RegionalAreas.subdivisionDisplayName - West Virginia (US-WV) state name
        public static let usWv = L10n.tr("Settings", "region.subdivision.US-WV", fallback: "West Virginia")
        /// Location: RegionalAreas.subdivisionDisplayName - Wyoming (US-WY) state name
        public static let usWy = L10n.tr("Settings", "region.subdivision.US-WY", fallback: "Wyoming")
      }
    }
    public enum RemoteCLI {
      /// Footer explaining remote CLI permission
      public static let footer = L10n.tr("Settings", "remoteCLI.footer", fallback: "Allowed contacts can control this radio over the mesh. The app will not alert you when they do.")
      /// Section header for remote CLI permission
      public static let header = L10n.tr("Settings", "remoteCLI.header", fallback: "Remote CLI")
      /// Navigation row to manage contacts allowed to send remote CLI
      public static let manage = L10n.tr("Settings", "remoteCLI.manage", fallback: "Allowed contacts")
    }
    public enum RemoteCLIContacts {
      /// Apply button label
      public static let apply = L10n.tr("Settings", "remoteCLIContacts.apply", fallback: "Apply")
      /// Toggle label for showing only favorite contacts
      public static let favoritesOnly = L10n.tr("Settings", "remoteCLIContacts.favoritesOnly", fallback: "Favorites Only")
      /// Title for empty state when no contacts exist
      public static let noContacts = L10n.tr("Settings", "remoteCLIContacts.noContacts", fallback: "No Contacts")
      /// Description for empty state
      public static let noContactsDescription = L10n.tr("Settings", "remoteCLIContacts.noContactsDescription", fallback: "Add contacts to allow remote CLI")
      /// Title for empty state when Favorites Only has no matches
      public static let noFavorites = L10n.tr("Settings", "remoteCLIContacts.noFavorites", fallback: "No Favorites")
      /// Description for empty state when Favorites Only has no matches
      public static let noFavoritesDescription = L10n.tr("Settings", "remoteCLIContacts.noFavoritesDescription", fallback: "No favorite contacts to show")
      /// Title for empty state when search returns no results
      public static let noResults = L10n.tr("Settings", "remoteCLIContacts.noResults", fallback: "No Results")
      /// Description for empty state when search returns no results
      public static func noResultsDescription(_ p1: Any) -> String {
        return L10n.tr("Settings", "remoteCLIContacts.noResultsDescription", String(describing: p1), fallback: "No contacts match \"%@\"")
      }
      /// Search prompt for remote CLI contacts list
      public static let searchPrompt = L10n.tr("Settings", "remoteCLIContacts.searchPrompt", fallback: "Search Contacts")
      /// Navigation title for remote CLI contacts picker
      public static let title = L10n.tr("Settings", "remoteCLIContacts.title", fallback: "Remote CLI")
    }
    public enum ReplyWithQuote {
      /// Replying includes a preview of the original message.
      public static let footer = L10n.tr("Settings", "replyWithQuote.footer", fallback: "Replying includes a preview of the original message.")
      /// Reply with Quote
      public static let toggle = L10n.tr("Settings", "replyWithQuote.toggle", fallback: "Reply with Quote")
    }
    public enum Settings {
      public enum Backup {
        /// Navigation title for backup & restore screen
        public static let title = L10n.tr("Settings", "settings.backup.title", fallback: "Backup & Restore")
        public enum Error {
          /// Backup error: manifest counts do not match arrays
          public static let corruptedManifest = L10n.tr("Settings", "settings.backup.error.corrupted_manifest", fallback: "The backup file appears to be corrupted. The declared item counts do not match the actual data.")
          /// Backup error: decompressed size exceeds safety cap; %d is max MB uncompressed
          public static func decompressedTooLarge(_ p1: Int) -> String {
            return L10n.tr("Settings", "settings.backup.error.decompressed_too_large", p1, fallback: "The backup file expands past the safe size limit (%d MB uncompressed).")
          }
          /// Backup error: export failed; %@ is underlying error
          public static func exportFailed(_ p1: Any) -> String {
            return L10n.tr("Settings", "settings.backup.error.export_failed", String(describing: p1), fallback: "Failed to create backup: %@")
          }
          /// Backup error: file exceeds parser size cap; %1$d actual MB, %2$d max MB
          public static func fileTooLarge(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Settings", "settings.backup.error.file_too_large", p1, p2, fallback: "The backup file is too large to import (%1$d MB; limit is %2$d MB).")
          }
          /// Backup error: import failed; %@ is underlying error
          public static func importFailed(_ p1: Any) -> String {
            return L10n.tr("Settings", "settings.backup.error.import_failed", String(describing: p1), fallback: "Failed to import backup: %@")
          }
          /// Backup error: file is corrupt or unreadable
          public static let invalidFile = L10n.tr("Settings", "settings.backup.error.invalid_file", fallback: "The backup file is invalid or could not be read.")
          /// Backup error: file version too new; %1$d found, %2$d max supported
          public static func unsupportedVersion(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Settings", "settings.backup.error.unsupported_version", p1, p2, fallback: "This backup was created with a newer format (version %1$d). This app supports up to version %2$d. Please update the app and try again.")
          }
        }
        public enum Export {
          /// Default filename for an exported backup; %@ is an ISO-style timestamp
          public static func defaultFilename(_ p1: Any) -> String {
            return L10n.tr("Settings", "settings.backup.export.default_filename", String(describing: p1), fallback: "MC1 Backup %@.mc1backup")
          }
          /// Export progress label
          public static let progress = L10n.tr("Settings", "settings.backup.export.progress", fallback: "Preparing backup…")
          /// Export row subtitle
          public static let subtitle = L10n.tr("Settings", "settings.backup.export.subtitle", fallback: "Save to a .mc1backup file")
          /// Export row title
          public static let title = L10n.tr("Settings", "settings.backup.export.title", fallback: "Export App Data")
          public enum Alert {
            /// Export confirmation alert cancel button
            public static let cancel = L10n.tr("Settings", "settings.backup.export.alert.cancel", fallback: "Cancel")
            /// Export confirmation alert export button
            public static let export = L10n.tr("Settings", "settings.backup.export.alert.export", fallback: "Export")
            /// Export confirmation alert message
            public static let message = L10n.tr("Settings", "settings.backup.export.alert.message", fallback: "This backup includes channel encryption keys, message history, your contact list, and the WiFi node's local network address and port. The backup may also include GPS coordinates captured from radios. Store the exported file securely.")
            /// Export confirmation alert title
            public static let title = L10n.tr("Settings", "settings.backup.export.alert.title", fallback: "Security Notice")
          }
          public enum Success {
            /// VoiceOver announcement when the export success sheet appears; %@ is the filename
            public static func announcement(_ p1: Any) -> String {
              return L10n.tr("Settings", "settings.backup.export.success.announcement", String(describing: p1), fallback: "Backup saved as %@")
            }
            /// Primary button on the export success sheet
            public static let done = L10n.tr("Settings", "settings.backup.export.success.done", fallback: "Done")
            /// Section header listing record counts included in the export
            public static let includedSection = L10n.tr("Settings", "settings.backup.export.success.included_section", fallback: "Included in backup")
            /// Hero title on the backup export success sheet
            public static let title = L10n.tr("Settings", "settings.backup.export.success.title", fallback: "Backup saved")
          }
        }
        public enum FileBackup {
          /// Section footer for file backup
          public static let footer = L10n.tr("Settings", "settings.backup.file_backup.footer", fallback: "Export or restore messages, contacts, channels, saved paths, and settings.")
          /// Section header for file backup
          public static let header = L10n.tr("Settings", "settings.backup.file_backup.header", fallback: "File Backup")
          /// Footer note that radio configuration is not included in the app-data backup
          public static let radioConfig = L10n.tr("Settings", "settings.backup.file_backup.radio_config", fallback: "Only app data is included in the backup. Backup radio config in Advanced Settings.")
        }
        public enum Import {
          /// Import cancelling label shown after the user taps Cancel during an active import
          public static let cancelling = L10n.tr("Settings", "settings.backup.import.cancelling", fallback: "Cancelling…")
          /// Footer shown above the backup section when a radio is connected, explaining why import is disabled
          public static let disabledWhenConnected = L10n.tr("Settings", "settings.backup.import.disabled_when_connected", fallback: "Disconnect from your radio before importing a backup.")
          /// Import parsing label
          public static let parsing = L10n.tr("Settings", "settings.backup.import.parsing", fallback: "Reading backup…")
          /// Import progress label
          public static let progress = L10n.tr("Settings", "settings.backup.import.progress", fallback: "Importing data…")
          /// Import row subtitle
          public static let subtitle = L10n.tr("Settings", "settings.backup.import.subtitle", fallback: "Restore from a .mc1backup file")
          /// Import row title
          public static let title = L10n.tr("Settings", "settings.backup.import.title", fallback: "Import App Data")
          public enum Cancelled {
            /// Import cancelled message — rollback ran and nothing on device was changed
            public static let message = L10n.tr("Settings", "settings.backup.import.cancelled.message", fallback: "No data was changed.")
            /// Import cancelled title shown after user cancels an import before it commits
            public static let title = L10n.tr("Settings", "settings.backup.import.cancelled.title", fallback: "Import Cancelled")
          }
          public enum Error {
            /// Import error dismiss button
            public static let dismiss = L10n.tr("Settings", "settings.backup.import.error.dismiss", fallback: "Dismiss")
            /// Import failure title
            public static let title = L10n.tr("Settings", "settings.backup.import.error.title", fallback: "Import Failed")
          }
          public enum NothingToImport {
            /// Import subtitle when the backup had nothing new to add
            public static let subtitle = L10n.tr("Settings", "settings.backup.import.nothing_to_import.subtitle", fallback: "This backup's contents are already on this device.")
            /// Import header title when the backup had nothing new to add (every record was skipped)
            public static let title = L10n.tr("Settings", "settings.backup.import.nothing_to_import.title", fallback: "Everything is already here")
          }
          public enum Preview {
            /// Import preview label: app version
            public static let appVersion = L10n.tr("Settings", "settings.backup.import.preview.app_version", fallback: "App Version")
            /// Import preview manifest label: blocked senders
            public static let blockedSenders = L10n.tr("Settings", "settings.backup.import.preview.blocked_senders", fallback: "Blocked Senders")
            /// Import preview import button
            public static let button = L10n.tr("Settings", "settings.backup.import.preview.button", fallback: "Import Data")
            /// Import preview cancel / dismiss toolbar button
            public static let cancel = L10n.tr("Settings", "settings.backup.import.preview.cancel", fallback: "Cancel")
            /// Import preview manifest label: channels
            public static let channels = L10n.tr("Settings", "settings.backup.import.preview.channels", fallback: "Channels")
            /// Import preview manifest label: contacts
            public static let contacts = L10n.tr("Settings", "settings.backup.import.preview.contacts", fallback: "Contacts")
            /// Import preview section header: contents
            public static let contents = L10n.tr("Settings", "settings.backup.import.preview.contents", fallback: "Contents")
            /// Import preview section header: backup details
            public static let details = L10n.tr("Settings", "settings.backup.import.preview.details", fallback: "Backup Details")
            /// Import preview manifest label: devices
            public static let devices = L10n.tr("Settings", "settings.backup.import.preview.devices", fallback: "Devices")
            /// Import preview manifest label: discovered nodes
            public static let discoveredNodes = L10n.tr("Settings", "settings.backup.import.preview.discovered_nodes", fallback: "Discovered Nodes")
            /// Import preview label: export date
            public static let exported = L10n.tr("Settings", "settings.backup.import.preview.exported", fallback: "Export Date")
            /// Import preview info text
            public static let info = L10n.tr("Settings", "settings.backup.import.preview.info", fallback: "Only new data is added; existing records aren't overwritten. Contacts you deleted after this backup was made will reappear, and any block, mute, or favorite flags from the backup will be re-applied. A pin in the backup is turned on if that chat is not pinned. A pin that is off in the backup does not unpin a chat.")
            /// Import preview manifest label: message repeats
            public static let messageRepeats = L10n.tr("Settings", "settings.backup.import.preview.message_repeats", fallback: "Message Repeats")
            /// Import preview manifest label: messages
            public static let messages = L10n.tr("Settings", "settings.backup.import.preview.messages", fallback: "Messages")
            /// Import preview manifest label: node status snapshots
            public static let nodeStatusSnapshots = L10n.tr("Settings", "settings.backup.import.preview.node_status_snapshots", fallback: "Node Snapshots")
            /// Import preview manifest label: reactions
            public static let reactions = L10n.tr("Settings", "settings.backup.import.preview.reactions", fallback: "Reactions")
            /// Import preview manifest label: remote node sessions
            public static let remoteNodeSessions = L10n.tr("Settings", "settings.backup.import.preview.remote_node_sessions", fallback: "Remote Node Sessions")
            /// Import preview manifest label: room messages
            public static let roomMessages = L10n.tr("Settings", "settings.backup.import.preview.room_messages", fallback: "Room Messages")
            /// Import preview manifest label: saved paths
            public static let savedPaths = L10n.tr("Settings", "settings.backup.import.preview.saved_paths", fallback: "Saved Paths")
            /// Import preview navigation title
            public static let title = L10n.tr("Settings", "settings.backup.import.preview.title", fallback: "Import Preview")
          }
          public enum Success {
            /// Import success section header: items that were newly added to this device
            public static let addedSection = L10n.tr("Settings", "settings.backup.import.success.added_section", fallback: "Added to this device")
            /// Import success section footer: always visible under the "Already on this device" section
            public static let alreadyHereFooter = L10n.tr("Settings", "settings.backup.import.success.already_here_footer", fallback: "Your device's existing data was kept as-is; nothing was overwritten.")
            /// Import success footer line appended when some of the already-here items had metadata refreshed (pluralized in .stringsdict)
            public static func alreadyHereRefreshed(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.already_here_refreshed", p1, fallback: "%d of these were refreshed with newer info from the backup.")
            }
            /// Import success section header: items in the backup that were already on this device
            public static let alreadyHereSection = L10n.tr("Settings", "settings.backup.import.success.already_here_section", fallback: "Already on this device")
            /// Import success disclosure row summary for the "Already on this device" section (pluralized in .stringsdict)
            public static func alreadyHereSummary(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.already_here_summary", p1, fallback: "%d items already here")
            }
            /// Import success done button
            public static let done = L10n.tr("Settings", "settings.backup.import.success.done", fallback: "Done")
            /// Import success footer explaining why some channels couldn't be restored and how to recover them
            public static let droppedFooter = L10n.tr("Settings", "settings.backup.import.success.dropped_footer", fallback: "These channels had no free slot on this radio, so they and their messages were not imported. Free a channel slot and import again to restore them.")
            /// Import success footer when only discovered nodes exceeded the per-radio discover-list cap
            public static func droppedFooterDiscoveredNodes(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.dropped_footer_discovered_nodes", p1, fallback: "These discovered nodes could not be restored because this radio’s discover list is full (%d nodes). Existing local nodes were kept; the mesh will re-advertise missing ones.")
            }
            /// Import success footer when both channel slots and the discover-list cap caused drops
            public static func droppedFooterMixed(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.dropped_footer_mixed", p1, fallback: "Some items couldn’t be restored: channels with no free radio slot, and discovered nodes that exceeded this radio’s discover-list capacity (%d nodes). Free a channel slot and re-import for channels; the mesh will re-advertise missing discovered nodes.")
            }
            /// Import success section header: channels that had no free local slot and couldn't be restored
            public static let droppedSection = L10n.tr("Settings", "settings.backup.import.success.dropped_section", fallback: "Couldn't be restored")
            /// Import success disclosure row summary for the "Couldn't be restored" section
            public static func droppedSummary(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.dropped_summary", p1, fallback: "%d items couldn't be restored")
            }
            /// Import success hero subtitle when new items were added (pluralized in .stringsdict)
            public static func subtitleAdded(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.subtitle_added", p1, fallback: "%d items added.")
            }
            /// Import success hero subtitle when only existing items were refreshed (pluralized in .stringsdict)
            public static func subtitleRefreshed(_ p1: Int) -> String {
              return L10n.tr("Settings", "settings.backup.import.success.subtitle_refreshed", p1, fallback: "%d existing items refreshed.")
            }
            /// Import success title
            public static let title = L10n.tr("Settings", "settings.backup.import.success.title", fallback: "Import Complete")
          }
        }
      }
    }
    public enum SignalBars {
      /// Toggle label enabling repeater signal tracking
      public static let enable = L10n.tr("Settings", "signalBars.enable", fallback: "Track Repeater Signals")
      /// Footer explaining what repeater signal tracking does and costs
      public static let footer = L10n.tr("Settings", "signalBars.footer", fallback: "Measures how well nearby repeaters and this radio hear each other, and shows the best link in the toolbar. On stock firmware the app does the measuring, which transmits a discovery request and occasional probes.")
      /// Section header for repeater signal tracking
      public static let header = L10n.tr("Settings", "signalBars.header", fallback: "Repeater Signals")
    }
    public enum SignalMapperData {
      /// Location: SignalMapperDataView.swift - A retention length; %lld is the number of days
      public static func days(_ p1: Int) -> String {
        return L10n.tr("Settings", "signalMapperData.days", p1, fallback: "%lld days")
      }
      /// Location: SettingsListContent.swift - Section header for the signal mapper's stored observations
      public static let header = L10n.tr("Settings", "signalMapperData.header", fallback: "Signal Mapper")
      /// Location: SignalMapperDataView.swift - Retention picker label
      public static let keepFor = L10n.tr("Settings", "signalMapperData.keepFor", fallback: "Keep for")
      /// Location: SignalMapperDataView.swift - Label for the stored row count and size
      public static let observations = L10n.tr("Settings", "signalMapperData.observations", fallback: "Observations")
      /// Location: SignalMapperDataView.swift - Date of the oldest row still kept
      public static let oldestKept = L10n.tr("Settings", "signalMapperData.oldestKept", fallback: "Oldest kept")
      /// Location: SignalMapperDataView.swift - Footer explaining when older rows go
      public static let retentionFooter = L10n.tr("Settings", "signalMapperData.retentionFooter", fallback: "Older rows are deleted when the app starts. Export anything you want to keep before then.")
      /// Location: SettingsListContent.swift - Row opening the observation table's screen
      public static let row = L10n.tr("Settings", "signalMapperData.row", fallback: "Data")
      /// Location: SignalMapperDataView.swift - Row count and on-disk size; %1$@ rows, %2$@ size
      public static func rows(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Settings", "signalMapperData.rows", String(describing: p1), String(describing: p2), fallback: "%1$@ rows · %2$@")
      }
      /// Location: SignalMapperDataView.swift - What the table holds, under the section header
      public static let subtitle = L10n.tr("Settings", "signalMapperData.subtitle", fallback: "Everything the radio heard, one row per observation")
      /// Location: SignalMapperDataView.swift - Navigation title of the observation table's screen
      public static let title = L10n.tr("Settings", "signalMapperData.title", fallback: "Signal Mapper Data")
      public enum Delete {
        /// Location: SignalMapperDataView.swift - Menu opening the delete-older-than choices
        public static let button = L10n.tr("Settings", "signalMapperData.delete.button", fallback: "Delete rows older than…")
        /// Location: SignalMapperDataView.swift - Destructive confirmation button
        public static let confirm = L10n.tr("Settings", "signalMapperData.delete.confirm", fallback: "Delete")
        /// Location: SignalMapperDataView.swift - Confirmation message
        public static let confirmMessage = L10n.tr("Settings", "signalMapperData.delete.confirmMessage", fallback: "This cannot be undone. Export them first if you want to keep them.")
        /// Location: SignalMapperDataView.swift - Confirmation title; %@ is how many rows go
        public static func confirmTitle(_ p1: Any) -> String {
          return L10n.tr("Settings", "signalMapperData.delete.confirmTitle", String(describing: p1), fallback: "Delete %@ rows?")
        }
        /// Location: SignalMapperDataView.swift - Delete every row, whatever its age
        public static let everything = L10n.tr("Settings", "signalMapperData.delete.everything", fallback: "Everything")
        /// Location: SignalMapperDataView.swift - Delete rows older than one day
        public static let olderThan24Hours = L10n.tr("Settings", "signalMapperData.delete.olderThan24Hours", fallback: "24 hours")
        /// Location: SignalMapperDataView.swift - Delete rows older than one month
        public static let olderThan30Days = L10n.tr("Settings", "signalMapperData.delete.olderThan30Days", fallback: "30 days")
        /// Location: SignalMapperDataView.swift - Delete rows older than one week
        public static let olderThan7Days = L10n.tr("Settings", "signalMapperData.delete.olderThan7Days", fallback: "7 days")
      }
      public enum Export {
        /// Location: SignalMapperDataView.swift - Date-window picker label
        public static let dates = L10n.tr("Settings", "signalMapperData.export.dates", fallback: "Dates")
        /// Location: SignalMapperDataView.swift - Alert shown when the file could not be written
        public static let failed = L10n.tr("Settings", "signalMapperData.export.failed", fallback: "The export could not be written.")
        /// Location: SignalMapperDataView.swift - Footer saying what the exported file contains
        public static let footer = L10n.tr("Settings", "signalMapperData.export.footer", fallback: "One row per observation, at full precision: your positions, the repeater keys and the packet bytes. The file is removed from this phone when you leave this screen.")
        /// Location: SignalMapperDataView.swift - File-format picker label
        public static let format = L10n.tr("Settings", "signalMapperData.export.format", fallback: "Format")
        /// Location: SignalMapperDataView.swift - Export section header
        public static let header = L10n.tr("Settings", "signalMapperData.export.header", fallback: "Export")
        /// Location: SignalMapperDataView.swift - Hexagon-scope picker label
        public static let hexagons = L10n.tr("Settings", "signalMapperData.export.hexagons", fallback: "Hexagons")
        /// Location: SignalMapperDataView.swift - Packet-kind picker label and its screen title
        public static let kinds = L10n.tr("Settings", "signalMapperData.export.kinds", fallback: "Kinds")
        /// Location: SignalMapperDataView.swift - Repeater picker label
        public static let repeater = L10n.tr("Settings", "signalMapperData.export.repeater", fallback: "Repeater")
        /// Location: SignalMapperDataView.swift - Button that writes the file; %@ is the row count
        public static func run(_ p1: Any) -> String {
          return L10n.tr("Settings", "signalMapperData.export.run", String(describing: p1), fallback: "Export %@ rows…")
        }
      }
      public enum Hexagons {
        /// Location: SignalMapperDataView.swift - Hexagon scope: every hexagon
        public static let all = L10n.tr("Settings", "signalMapperData.hexagons.all", fallback: "All")
        /// Location: SignalMapperDataView.swift - Hexagon scope: the most recent ride's hexagons
        public static let thisRide = L10n.tr("Settings", "signalMapperData.hexagons.thisRide", fallback: "This ride")
      }
      public enum Kinds {
        /// Location: SignalMapperDataView.swift - Every packet kind is selected
        public static let all = L10n.tr("Settings", "signalMapperData.kinds.all", fallback: "All")
        /// Location: SignalMapperDataView.swift - Footer of the packet-kind list
        public static let footer = L10n.tr("Settings", "signalMapperData.kinds.footer", fallback: "Only the kinds ticked here are written to the file.")
        /// Location: SignalMapperDataView.swift - No packet kind is selected
        public static let noneSelected = L10n.tr("Settings", "signalMapperData.kinds.noneSelected", fallback: "None")
      }
      public enum Range {
        /// Location: SignalMapperDataView.swift - Date window: no date filter at all
        public static let everything = L10n.tr("Settings", "signalMapperData.range.everything", fallback: "Everything")
        /// Location: SignalMapperDataView.swift - Date window: the last day
        public static let last24Hours = L10n.tr("Settings", "signalMapperData.range.last24Hours", fallback: "Last 24 hours")
        /// Location: SignalMapperDataView.swift - Date window: the last month
        public static let last30Days = L10n.tr("Settings", "signalMapperData.range.last30Days", fallback: "Last 30 days")
        /// Location: SignalMapperDataView.swift - Date window: the last week
        public static let last7Days = L10n.tr("Settings", "signalMapperData.range.last7Days", fallback: "Last 7 days")
        /// Location: SignalMapperDataView.swift - Date window: the whole retention period
        public static let last90Days = L10n.tr("Settings", "signalMapperData.range.last90Days", fallback: "Last 90 days")
      }
      public enum Repeater {
        /// Location: SignalMapperDataView.swift - Repeater filter: no repeater filter
        public static let any = L10n.tr("Settings", "signalMapperData.repeater.any", fallback: "Any")
        /// Location: SignalMapperDataView.swift - A repeater in the picker; %1$@ name, %2$@ hash ID
        public static func named(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "signalMapperData.repeater.named", String(describing: p1), String(describing: p2), fallback: "%1$@ (%2$@)")
        }
      }
      public enum Sharing {
        /// Location: SignalMapperDataView.swift - Footer explaining what publishing would send
        public static let footer = L10n.tr("Settings", "signalMapperData.sharing.footer", fallback: "Sends what this radio hears, with your position, under your radio's key. World-readable. Coming later.")
        /// Location: SignalMapperDataView.swift - Sharing section header
        public static let header = L10n.tr("Settings", "signalMapperData.sharing.header", fallback: "Sharing")
        /// Location: SignalMapperDataView.swift - Disabled toggle for publishing to CoreScope
        public static let publish = L10n.tr("Settings", "signalMapperData.sharing.publish", fallback: "Publish to scope.digitaino.com")
      }
    }
    public enum Telemetry {
      /// Section header for telemetry settings
      public static let header = L10n.tr("Settings", "telemetry.header", fallback: "Telemetry")
      /// Row label on Advanced settings opening telemetry sharing settings
      public static let `open` = L10n.tr("Settings", "telemetry.open", fallback: "Sharing Permissions")
      /// Menu picker row label for selecting who can request a telemetry category
      public static let whoCanRequest = L10n.tr("Settings", "telemetry.whoCanRequest", fallback: "Who Can Request")
      public enum Audience {
        /// Audience picker option: Contacts
        public static let contacts = L10n.tr("Settings", "telemetry.audience.contacts", fallback: "Contacts")
        /// Audience picker option: Everyone
        public static let everyone = L10n.tr("Settings", "telemetry.audience.everyone", fallback: "Everyone")
        /// Audience picker option: Off
        public static let off = L10n.tr("Settings", "telemetry.audience.off", fallback: "Off")
      }
      public enum Category {
        /// Telemetry category noun: Battery
        public static let battery = L10n.tr("Settings", "telemetry.category.battery", fallback: "Battery")
        /// Telemetry category noun: Location
        public static let location = L10n.tr("Settings", "telemetry.category.location", fallback: "Location")
        /// Telemetry category noun: Sensors
        public static let sensors = L10n.tr("Settings", "telemetry.category.sensors", fallback: "Sensors")
      }
      public enum Contacts {
        /// Toggle label for showing only favorite contacts
        public static let favoritesOnly = L10n.tr("Settings", "telemetry.contacts.favoritesOnly", fallback: "Favorites Only")
        /// Footer under the telemetry contacts section
        public static let footer = L10n.tr("Settings", "telemetry.contacts.footer", fallback: "Choose which contacts can request any category set to Contacts. Repeaters, rooms, and sensor nodes are managed separately.")
        /// Section header for the telemetry contact list
        public static let header = L10n.tr("Settings", "telemetry.contacts.header", fallback: "Contacts")
        /// Empty state title when there are no chat contacts
        public static let noContacts = L10n.tr("Settings", "telemetry.contacts.noContacts", fallback: "No Contacts")
        /// Empty state description when there are no chat contacts
        public static let noContactsDescription = L10n.tr("Settings", "telemetry.contacts.noContactsDescription", fallback: "Add contacts to choose who can request telemetry.")
        /// Empty state title when Favorites Only has no matching contacts
        public static let noFavorites = L10n.tr("Settings", "telemetry.contacts.noFavorites", fallback: "No Favorites")
        /// Empty state description when Favorites Only has no matching contacts
        public static let noFavoritesDescription = L10n.tr("Settings", "telemetry.contacts.noFavoritesDescription", fallback: "Mark contacts as favorites to see them here.")
        /// Empty state title when search has no matching contacts
        public static let noResults = L10n.tr("Settings", "telemetry.contacts.noResults", fallback: "No Results")
        /// Empty state description when search has no matching contacts
        public static func noResultsDescription(_ p1: Any) -> String {
          return L10n.tr("Settings", "telemetry.contacts.noResultsDescription", String(describing: p1), fallback: "No contacts match \"%@\".")
        }
        /// Search prompt for the telemetry contact list
        public static let searchPrompt = L10n.tr("Settings", "telemetry.contacts.searchPrompt", fallback: "Search Contacts")
      }
      public enum Location {
        /// Confirmation dialog message before sharing location with everyone
        public static let confirmMessage = L10n.tr("Settings", "telemetry.location.confirmMessage", fallback: "Anyone who requests telemetry will get your location.")
        /// Confirmation dialog message before sharing location with everyone while Battery is Contacts
        public static let confirmMessageContacts = L10n.tr("Settings", "telemetry.location.confirmMessageContacts", fallback: "Allowed contacts will receive your location now. If you later set Battery to Everyone, anyone on the mesh will receive it.")
        /// Confirmation button to share location with everyone
        public static let confirmShare = L10n.tr("Settings", "telemetry.location.confirmShare", fallback: "Share Location")
        /// Confirmation dialog title before sharing location with everyone
        public static let confirmTitle = L10n.tr("Settings", "telemetry.location.confirmTitle", fallback: "Share Location with Everyone?")
        /// Footer when Location is set to Contacts and Requests is Everyone
        public static let contacts = L10n.tr("Settings", "telemetry.location.contacts", fallback: "Selected contacts receive your location. Everyone else can still request telemetry without it.")
        /// Footer when Location is set to Contacts and Requests is Contacts
        public static let contactsLimited = L10n.tr("Settings", "telemetry.location.contactsLimited", fallback: "Only contacts you allow below receive your location.")
        /// Footer when Location is set to Everyone
        public static let everyone = L10n.tr("Settings", "telemetry.location.everyone", fallback: "Anyone who requests telemetry also gets your location.")
        /// Footer when Location is set to Everyone and Battery is Contacts
        public static let everyoneLimited = L10n.tr("Settings", "telemetry.location.everyoneLimited", fallback: "Your location is included for every contact allowed to request telemetry.")
        /// Section header and Sharing row label for location
        public static let header = L10n.tr("Settings", "telemetry.location.header", fallback: "Location")
        /// Footer when Location is set to Off
        public static let off = L10n.tr("Settings", "telemetry.location.off", fallback: "Share Location Publicly isn't affected.")
      }
      public enum Requests {
        /// Footer when Requests is set to Contacts
        public static let contacts = L10n.tr("Settings", "telemetry.requests.contacts", fallback: "Only selected contacts can request your battery level or trace a path to you.")
        /// Footer when Requests is set to Everyone
        public static let everyone = L10n.tr("Settings", "telemetry.requests.everyone", fallback: "Anyone can request your battery level or trace a path to you.")
        /// Row label for battery requests
        public static let header = L10n.tr("Settings", "telemetry.requests.header", fallback: "Battery")
        /// Footer when Requests is set to Off
        public static let off = L10n.tr("Settings", "telemetry.requests.off", fallback: "No one can request your battery level or trace a path to you.")
      }
      public enum Sensors {
        /// Footer when Sensors is set to Contacts and Requests is Everyone
        public static let contacts = L10n.tr("Settings", "telemetry.sensors.contacts", fallback: "Selected contacts receive temperature, humidity, and other sensor readings.")
        /// Footer when Sensors is set to Contacts and Requests is Contacts
        public static let contactsLimited = L10n.tr("Settings", "telemetry.sensors.contactsLimited", fallback: "Only contacts you allow below receive temperature, humidity, and other sensor readings.")
        /// Footer when Sensors is set to Everyone
        public static let everyone = L10n.tr("Settings", "telemetry.sensors.everyone", fallback: "Anyone who requests telemetry also gets sensor readings.")
        /// Footer when Sensors is set to Everyone and Battery is Contacts
        public static let everyoneLimited = L10n.tr("Settings", "telemetry.sensors.everyoneLimited", fallback: "Sensor readings are included for every contact allowed to request telemetry.")
        /// Section header and Sharing row label for sensors
        public static let header = L10n.tr("Settings", "telemetry.sensors.header", fallback: "Sensors")
      }
      public enum Settings {
        /// Footer when Requests is Off in the Who Can Request section
        public static let requestsRequired = L10n.tr("Settings", "telemetry.settings.requestsRequired", fallback: "Allow Battery sharing to include location or sensor readings.")
      }
      public enum Sharing {
        /// Contact sharing status when base is Contacts, category is Everyone, and contact has Requests
        public static let included = L10n.tr("Settings", "telemetry.sharing.included", fallback: "Included")
        /// Sharing screen footer when one or more items are controlled globally
        public static let managedInSettings = L10n.tr("Settings", "telemetry.sharing.managedInSettings", fallback: "Change who can request each category in Sharing Permissions.")
        /// Sharing screen footer when contact lacks base request permission
        public static let needsRequests = L10n.tr("Settings", "telemetry.sharing.needsRequests", fallback: "Allow Battery to share telemetry with this contact.")
        /// Sharing screen footer when contact lacks base request permission and dependent categories use Contacts
        public static func needsRequestsWithDependent(_ p1: Any) -> String {
          return L10n.tr("Settings", "telemetry.sharing.needsRequestsWithDependent", String(describing: p1), fallback: "Allow Battery to share telemetry with this contact. Allowing %@ also allows Battery.")
        }
        /// Contact sharing status when base requests are required and not granted
        public static let noAccess = L10n.tr("Settings", "telemetry.sharing.noAccess", fallback: "Not Shared")
        /// Contact sharing status when telemetry requests are off
        public static let repliesOff = L10n.tr("Settings", "telemetry.sharing.repliesOff", fallback: "Off")
        /// Sharing screen footer when telemetry requests are off
        public static let repliesOffFooter = L10n.tr("Settings", "telemetry.sharing.repliesOffFooter", fallback: "Telemetry sharing is turned off in Sharing Permissions.")
        /// Sharing screen footer when disabling Requests also removes dependent categories
        public static func requestsStopsSharing(_ p1: Any) -> String {
          return L10n.tr("Settings", "telemetry.sharing.requestsStopsSharing", String(describing: p1), fallback: "Turning off Battery sharing also stops sharing %@ with this contact.")
        }
        /// Contact sharing status when Battery is Contacts, category is Everyone, and contact lacks Battery
        public static let requiresBattery = L10n.tr("Settings", "telemetry.sharing.requiresBattery", fallback: "Requires Battery")
        /// Navigation title for the per-contact telemetry sharing screen
        public static let title = L10n.tr("Settings", "telemetry.sharing.title", fallback: "Telemetry Sharing")
        /// Contact sharing status when no matching radio is connected
        public static let unavailable = L10n.tr("Settings", "telemetry.sharing.unavailable", fallback: "Unavailable")
        /// Sharing screen footer when no matching radio is connected
        public static let unavailableFooter = L10n.tr("Settings", "telemetry.sharing.unavailableFooter", fallback: "Connect this contact's radio to change telemetry sharing.")
      }
      public enum Summary {
        /// Summary segment when telemetry items are open to everyone
        public static func forEveryone(_ p1: Any) -> String {
          return L10n.tr("Settings", "telemetry.summary.forEveryone", String(describing: p1), fallback: "Everyone: %@")
        }
        /// Summary segment when telemetry items are limited to selected contacts
        public static func forSelectedContacts(_ p1: Any) -> String {
          return L10n.tr("Settings", "telemetry.summary.forSelectedContacts", String(describing: p1), fallback: "Contacts: %@")
        }
        /// Summary on Advanced settings when telemetry requests are off
        public static let off = L10n.tr("Settings", "telemetry.summary.off", fallback: "Off")
      }
    }
    public enum TextRules {
      /// No Filter Rules
      public static let empty = L10n.tr("Settings", "textRules.empty", fallback: "No Filter Rules")
      /// Could not load filter rules. New messages won’t use filter rules until they can be loaded.
      public static let loadFailed = L10n.tr("Settings", "textRules.loadFailed", fallback: "Could not load filter rules. New messages won’t use filter rules until they can be loaded.")
      /// Loading Filter Rules…
      public static let loading = L10n.tr("Settings", "textRules.loading", fallback: "Loading Filter Rules…")
      /// Try Loading Filter Rules Again
      public static let retryAccessibility = L10n.tr("Settings", "textRules.retryAccessibility", fallback: "Try Loading Filter Rules Again")
      /// Filter Rules
      public static let rules = L10n.tr("Settings", "textRules.rules", fallback: "Filter Rules")
      /// %1$@ · %2$@
      public static func ruleSummary(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Settings", "textRules.ruleSummary", String(describing: p1), String(describing: p2), fallback: "%1$@ · %2$@")
      }
      /// Could not save filter rules. Try again.
      public static let saveFailed = L10n.tr("Settings", "textRules.saveFailed", fallback: "Could not save filter rules. Try again.")
      public enum Archive {
        /// Recently Blocked row. %1$@ is the chat, %2$@ is the matched phrase, %3$@ is the rule summary.
        public static func caption(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Settings", "textRules.archive.caption", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@ · “%2$@” · %3$@")
        }
        /// Recently Blocked row when the chat name is missing. %1$@ is the matched phrase, %2$@ is the rule summary.
        public static func captionWithoutChat(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Settings", "textRules.archive.captionWithoutChat", String(describing: p1), String(describing: p2), fallback: "“%1$@” · %2$@")
        }
        /// Chat
        public static let chat = L10n.tr("Settings", "textRules.archive.chat", fallback: "Chat")
        /// No Hidden Messages
        public static let empty = L10n.tr("Settings", "textRules.archive.empty", fallback: "No Hidden Messages")
        /// The latest %d hidden messages are kept on this device. They aren’t included in app backups.
        public static func footer(_ p1: Int) -> String {
          return L10n.tr("Settings", "textRules.archive.footer", p1, fallback: "The latest %d hidden messages are kept on this device. They aren’t included in app backups.")
        }
        /// %@: 
        public static func labelPrefix(_ p1: Any) -> String {
          return L10n.tr("Settings", "textRules.archive.labelPrefix", String(describing: p1), fallback: "%@: ")
        }
        /// My Node
        public static let myNode = L10n.tr("Settings", "textRules.archive.myNode", fallback: "My Node")
        /// Rule
        public static let rule = L10n.tr("Settings", "textRules.archive.rule", fallback: "Rule")
        /// Time
        public static let time = L10n.tr("Settings", "textRules.archive.time", fallback: "Time")
        /// Recently Blocked
        public static let title = L10n.tr("Settings", "textRules.archive.title", fallback: "Recently Blocked")
        /// Unknown Conversation
        public static let unknownConversation = L10n.tr("Settings", "textRules.archive.unknownConversation", fallback: "Unknown Conversation")
        /// Unknown Radio
        public static let unknownRadio = L10n.tr("Settings", "textRules.archive.unknownRadio", fallback: "Unknown Radio")
      }
      public enum Field {
        /// Message
        public static let message = L10n.tr("Settings", "textRules.field.message", fallback: "Message")
        /// Message or Sender
        public static let messageOrSender = L10n.tr("Settings", "textRules.field.messageOrSender", fallback: "Message or Sender")
        /// Sender
        public static let sender = L10n.tr("Settings", "textRules.field.sender", fallback: "Sender")
      }
      public enum Match {
        /// Contains
        public static let contains = L10n.tr("Settings", "textRules.match.contains", fallback: "Contains")
        /// Whole Field
        public static let wholeField = L10n.tr("Settings", "textRules.match.wholeField", fallback: "Whole Field")
        /// Whole Message
        public static let wholeMessage = L10n.tr("Settings", "textRules.match.wholeMessage", fallback: "Whole Message")
        /// Whole Name
        public static let wholeName = L10n.tr("Settings", "textRules.match.wholeName", fallback: "Whole Name")
      }
      public enum New {
        /// Matches anywhere in the message, including inside a word.
        public static let containsMessageFooter = L10n.tr("Settings", "textRules.new.containsMessageFooter", fallback: "Matches anywhere in the message, including inside a word.")
        /// Matches the message or the sender’s name, including inside a word. Reactions from a matching sender are hidden too.
        public static let containsMessageOrSenderFooter = L10n.tr("Settings", "textRules.new.containsMessageOrSenderFooter", fallback: "Matches the message or the sender’s name, including inside a word. Reactions from a matching sender are hidden too.")
        /// Matches anywhere in the sender’s name, including inside a word. Reactions from that sender are hidden too.
        public static let containsSenderFooter = L10n.tr("Settings", "textRules.new.containsSenderFooter", fallback: "Matches anywhere in the sender’s name, including inside a word. Reactions from that sender are hidden too.")
        /// Look In
        public static let lookIn = L10n.tr("Settings", "textRules.new.lookIn", fallback: "Look In")
        /// Match
        public static let match = L10n.tr("Settings", "textRules.new.match", fallback: "Match")
        /// Word or phrase
        public static let phrase = L10n.tr("Settings", "textRules.new.phrase", fallback: "Word or phrase")
        /// New Rule
        public static let title = L10n.tr("Settings", "textRules.new.title", fallback: "New Rule")
        /// Matches only when the whole message is this phrase.
        public static let wholeMessageFooter = L10n.tr("Settings", "textRules.new.wholeMessageFooter", fallback: "Matches only when the whole message is this phrase.")
        /// Matches only when the whole message or the whole sender name is this phrase. Reactions from a matching sender are hidden too.
        public static let wholeMessageOrSenderFooter = L10n.tr("Settings", "textRules.new.wholeMessageOrSenderFooter", fallback: "Matches only when the whole message or the whole sender name is this phrase. Reactions from a matching sender are hidden too.")
        /// Matches only when the sender’s name is exactly this. Reactions from that sender are hidden too.
        public static let wholeNameFooter = L10n.tr("Settings", "textRules.new.wholeNameFooter", fallback: "Matches only when the sender’s name is exactly this. Reactions from that sender are hidden too.")
      }
      public enum Selection {
        /// Chats for %@
        public static func accessibilityChats(_ p1: Any) -> String {
          return L10n.tr("Settings", "textRules.selection.accessibilityChats", String(describing: p1), fallback: "Chats for %@")
        }
        /// All
        public static let all = L10n.tr("Settings", "textRules.selection.all", fallback: "All")
        /// %d Chats
        public static func count(_ p1: Int) -> String {
          return L10n.tr("Settings", "textRules.selection.count", p1, fallback: "%d Chats")
        }
        /// All includes chats you join later.
        public static let footer = L10n.tr("Settings", "textRules.selection.footer", fallback: "All includes chats you join later.")
        /// None
        public static let `none` = L10n.tr("Settings", "textRules.selection.none", fallback: "None")
      }
      public enum Types {
        /// On includes every chat of that type, including chats you join later.
        public static let footer = L10n.tr("Settings", "textRules.types.footer", fallback: "On includes every chat of that type, including chats you join later.")
        /// Hashtag Channels
        public static let hashtagChannel = L10n.tr("Settings", "textRules.types.hashtagChannel", fallback: "Hashtag Channels")
        /// Use rules for
        public static let header = L10n.tr("Settings", "textRules.types.header", fallback: "Use rules for")
        /// Private Channels
        public static let privateChannel = L10n.tr("Settings", "textRules.types.privateChannel", fallback: "Private Channels")
        /// Public
        public static let publicChannel = L10n.tr("Settings", "textRules.types.publicChannel", fallback: "Public")
      }
    }
    public enum Wifi {
      /// Label for IP address
      public static let address = L10n.tr("Settings", "wifi.address", fallback: "Address")
      /// Button to edit WiFi connection
      public static let editConnection = L10n.tr("Settings", "wifi.editConnection", fallback: "Edit Connection")
      /// Label for port number
      public static let port = L10n.tr("Settings", "wifi.port", fallback: "Port")
    }
    public enum WifiEdit {
      /// Section header for connection details
      public static let connectionDetails = L10n.tr("Settings", "wifiEdit.connectionDetails", fallback: "Connection Details")
      /// Footer explaining reconnection
      public static let footer = L10n.tr("Settings", "wifiEdit.footer", fallback: "Changing these values will disconnect and reconnect to the new address.")
      /// Text shown while reconnecting
      public static let reconnecting = L10n.tr("Settings", "wifiEdit.reconnecting", fallback: "Reconnecting...")
      /// Button to save changes
      public static let saveChanges = L10n.tr("Settings", "wifiEdit.saveChanges", fallback: "Save Changes")
      /// Navigation title for WiFi edit sheet
      public static let title = L10n.tr("Settings", "wifiEdit.title", fallback: "Edit WiFi Connection")
      public enum Error {
        /// Error for invalid port
        public static let invalidPort = L10n.tr("Settings", "wifiEdit.error.invalidPort", fallback: "Invalid port number")
      }
    }
  }
  public enum Tools {
    /// Location: SendMessageIntent.swift - App Intents parameter summary shown in the shortcut editor; ${message} and ${target} are framework parameter tokens
    public static let sendMessageToTarget = L10n.tr("Tools", "Send ${message} to ${target}", fallback: "Send ${message} to ${target}")
    /// Location: SendAdvertIntent.swift - App Intents parameter summary shown in the shortcut editor; ${reach} is the framework parameter token
    public static let sendAReachAdvert = L10n.tr("Tools", "Send a ${reach} advert", fallback: "Send a ${reach} advert")
    public enum Intent {
      public enum Advert {
        /// Location: SendAdvertIntent.swift - App Intents: description of the send advert intent
        public static let description = L10n.tr("Tools", "intent.advert.description", fallback: "Broadcast a self-advertisement so nearby mesh nodes can discover your radio.")
        /// Location: MC1AppShortcutsProvider.swift - App Shortcuts: short title for the send advert shortcut
        public static let shortTitle = L10n.tr("Tools", "intent.advert.shortTitle", fallback: "Send advert")
        /// Location: SendAdvertIntent.swift - App Intents: title of the send advert intent
        public static let title = L10n.tr("Tools", "intent.advert.title", fallback: "Send an advert")
        public enum Dialog {
          /// Location: SendAdvertIntent.swift - Spoken after a flood advert is sent
          public static let sentFlood = L10n.tr("Tools", "intent.advert.dialog.sentFlood", fallback: "Sent your advert across the mesh.")
          /// Location: SendAdvertIntent.swift - Spoken after a zero-hop advert is sent
          public static let sentZeroHop = L10n.tr("Tools", "intent.advert.dialog.sentZeroHop", fallback: "Sent your advert to nearby nodes.")
        }
        public enum Param {
          /// Location: SendAdvertIntent.swift - App Intents: title of the advert reach parameter (zero-hop or flood)
          public static let reach = L10n.tr("Tools", "intent.advert.param.reach", fallback: "Reach")
        }
        public enum Reach {
          /// Location: AdvertReach.swift - App Intents: flood reach case (entire mesh)
          public static let flood = L10n.tr("Tools", "intent.advert.reach.flood", fallback: "Flood")
          /// Location: AdvertReach.swift - App Intents: type name for the advert reach enum
          public static let type = L10n.tr("Tools", "intent.advert.reach.type", fallback: "Advert reach")
          /// Location: AdvertReach.swift - App Intents: zero-hop reach case (direct neighbors only)
          public static let zeroHop = L10n.tr("Tools", "intent.advert.reach.zeroHop", fallback: "Zero-hop")
        }
      }
      public enum Entity {
        /// Location: MessageTargetEntity.swift - App Intents recipient-picker subtitle marking a channel (broadcast) target
        public static let channel = L10n.tr("Tools", "intent.entity.channel", fallback: "Channel")
        /// Location: MessageTargetEntity.swift - App Intents entity type name for a send target (a contact DM or a channel broadcast)
        public static let target = L10n.tr("Tools", "intent.entity.target", fallback: "Recipient")
      }
      public enum Send {
        /// Location: SendMessageIntent.swift - Confirmation prompt shown before sending; %@ is the recipient name
        public static func confirm(_ p1: Any) -> String {
          return L10n.tr("Tools", "intent.send.confirm", String(describing: p1), fallback: "Send this message to %@?")
        }
        /// Location: SendMessageIntent.swift - App Intents: description of the send message intent
        public static let description = L10n.tr("Tools", "intent.send.description", fallback: "Send text to a contact or a channel on your radio.")
        /// Location: SendMessageIntent.swift - Spoken when the app must come to the foreground to send (still connecting or reconnecting)
        public static let foreground = L10n.tr("Tools", "intent.send.foreground", fallback: "Open DigitainoMesh to finish sending this message.")
        /// Location: MC1AppShortcutsProvider.swift - App Shortcuts: short title for the send message shortcut
        public static let shortTitle = L10n.tr("Tools", "intent.send.shortTitle", fallback: "Send message")
        /// Location: SendMessageIntent.swift - App Intents: title of the send message intent
        public static let title = L10n.tr("Tools", "intent.send.title", fallback: "Send a message")
        public enum Param {
          /// Location: SendMessageIntent.swift - App Intents: title of the message text parameter
          public static let message = L10n.tr("Tools", "intent.send.param.message", fallback: "Message")
          /// Location: SendMessageIntent.swift - App Intents: title of the recipient parameter (a contact or a channel)
          public static let target = L10n.tr("Tools", "intent.send.param.target", fallback: "Recipient")
        }
      }
      public enum Status {
        /// Location: StatusQueryIntent.swift - App Intents: description of the radio status query intent
        public static let description = L10n.tr("Tools", "intent.status.description", fallback: "Report your connected radio's name, connection state, and last known battery level.")
        /// Location: StatusQueryIntent.swift - Generic radio name used when no device name is known
        public static let radioFallbackName = L10n.tr("Tools", "intent.status.radioFallbackName", fallback: "Your radio")
        /// Location: MC1AppShortcutsProvider.swift - App Shortcuts: short title for the radio status shortcut
        public static let shortTitle = L10n.tr("Tools", "intent.status.shortTitle", fallback: "Radio status")
        /// Location: StatusQueryIntent.swift - App Intents: title of the radio status query intent
        public static let title = L10n.tr("Tools", "intent.status.title", fallback: "Check radio status")
        public enum Dialog {
          /// Location: StatusQueryIntent.swift - Spoken when connected but no battery reading is available; %@ is the radio name
          public static func connectedNoBattery(_ p1: Any) -> String {
            return L10n.tr("Tools", "intent.status.dialog.connectedNoBattery", String(describing: p1), fallback: "%@ is connected. No battery reading is available.")
          }
          /// Location: StatusQueryIntent.swift - Spoken when connected; %1$@ is the radio name, %2$lld is the cached battery percent
          public static func connectedWithBattery(_ p1: Any, _ p2: Int) -> String {
            return L10n.tr("Tools", "intent.status.dialog.connectedWithBattery", String(describing: p1), p2, fallback: "%1$@ is connected. Battery is about %2$lld%%, as of the last reading.")
          }
          /// Location: StatusQueryIntent.swift - Spoken while the radio is connecting; %@ is the radio name
          public static func connecting(_ p1: Any) -> String {
            return L10n.tr("Tools", "intent.status.dialog.connecting", String(describing: p1), fallback: "%@ is connecting.")
          }
          /// Location: StatusQueryIntent.swift - Spoken when not connected and a last radio name is known; %@ is the radio name
          public static func disconnectedNamed(_ p1: Any) -> String {
            return L10n.tr("Tools", "intent.status.dialog.disconnectedNamed", String(describing: p1), fallback: "%@ is not connected.")
          }
          /// Location: StatusQueryIntent.swift - Spoken when not connected and no radio has been connected before
          public static let disconnectedUnknown = L10n.tr("Tools", "intent.status.dialog.disconnectedUnknown", fallback: "No radio is connected.")
          /// Location: StatusQueryIntent.swift - Spoken when the app is still launching and has no state to read yet
          public static let notReady = L10n.tr("Tools", "intent.status.dialog.notReady", fallback: "DigitainoMesh is still starting up. Try again in a moment.")
        }
      }
    }
    public enum Tools {
      /// Location: ToolSelection.swift - Tool selection label
      public static let benchmark = L10n.tr("Tools", "tools.benchmark", fallback: "Repeater Benchmark")
      /// Location: CLIToolView.swift - Tool selection label
      public static let cli = L10n.tr("Tools", "tools.cli", fallback: "CLI")
      /// Location: ToolsView.swift - Tool selection label
      public static let lineOfSight = L10n.tr("Tools", "tools.lineOfSight", fallback: "Line of Sight")
      /// Location: ToolsView.swift - Tool selection label
      public static let nodeDiscovery = L10n.tr("Tools", "tools.nodeDiscovery", fallback: "Discover Nodes")
      /// Location: ToolsView.swift - Tool selection label
      public static let noiseFloor = L10n.tr("Tools", "tools.noiseFloor", fallback: "Noise Floor")
      /// Location: ToolsView.swift - Tool selection label
      public static let rxLog = L10n.tr("Tools", "tools.rxLog", fallback: "RX Log")
      /// Location: ToolsView.swift - Empty state when no tool selected
      public static let selectTool = L10n.tr("Tools", "tools.selectTool", fallback: "Select a tool")
      /// Location: ToolSelection.swift - Tool selection label
      public static let signalMapper = L10n.tr("Tools", "tools.signalMapper", fallback: "Signal Mapper")
      /// Location: ToolsView.swift - Navigation title
      public static let title = L10n.tr("Tools", "tools.title", fallback: "Tools")
      /// Location: ToolsView.swift - Tool selection label
      public static let tracePath = L10n.tr("Tools", "tools.tracePath", fallback: "Trace Path")
      /// Location: ToolSelection.swift - Tool selection label
      public static let trafficMap = L10n.tr("Tools", "tools.trafficMap", fallback: "Traffic Map")
      public enum Benchmark {
        /// Location: BenchmarkHistoryView.swift - Average round-trip time of a saved run; %lld is milliseconds
        public static func averageMilliseconds(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.averageMilliseconds", p1, fallback: "avg %lldms")
        }
        /// Location: RepeaterBenchmarkView.swift - Button that stops a run in progress
        public static let cancel = L10n.tr("Tools", "tools.benchmark.cancel", fallback: "Cancel")
        /// Location: BenchmarkHistoryView.swift - Toolbar button opening the comparison of two runs
        public static let compare = L10n.tr("Tools", "tools.benchmark.compare", fallback: "Compare")
        /// Location: BenchmarkTargetRow.swift - Signal value; %@ is the already-formatted decibel number
        public static func decibels(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.benchmark.decibels", String(describing: p1), fallback: "%@ dB")
        }
        /// Location: RepeaterBenchmarkView.swift - Title of the error alert
        public static let errorTitle = L10n.tr("Tools", "tools.benchmark.errorTitle", fallback: "Benchmark Error")
        /// Location: RepeaterBenchmarkView.swift - Toolbar button opening saved runs
        public static let history = L10n.tr("Tools", "tools.benchmark.history", fallback: "History")
        /// Location: BenchmarkTargetRow.swift - Round-trip time value; %lld is milliseconds
        public static func milliseconds(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.milliseconds", p1, fallback: "%lldms")
        }
        /// Location: RepeaterBenchmarkView.swift - Disconnected state title
        public static let notConnected = L10n.tr("Tools", "tools.benchmark.notConnected", fallback: "Radio Required")
        /// Location: RepeaterBenchmarkView.swift - Disconnected state description
        public static let notConnectedDescription = L10n.tr("Tools", "tools.benchmark.notConnectedDescription", fallback: "Connect a radio to benchmark the repeaters around it.")
        /// Location: RepeaterBenchmarkView.swift - Text field placeholder for the note a run is saved under
        public static let notePlaceholder = L10n.tr("Tools", "tools.benchmark.notePlaceholder", fallback: "Note (e.g. \"stock whip antenna\")")
        /// Location: BenchmarkHistoryView.swift - Success rate; %lld is the percentage
        public static func percent(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.percent", p1, fallback: "%lld%%")
        }
        /// Location: RepeaterBenchmarkView.swift - Section header while a run is in progress
        public static let progress = L10n.tr("Tools", "tools.benchmark.progress", fallback: "Progress")
        /// Location: RepeaterBenchmarkView.swift - Section header for the measured results
        public static let results = L10n.tr("Tools", "tools.benchmark.results", fallback: "Results")
        /// Location: RepeaterBenchmarkView.swift - Button that starts the run
        public static let run = L10n.tr("Tools", "tools.benchmark.run", fallback: "Run Benchmark")
        /// Location: RepeaterBenchmarkView.swift - Button that saves the run to history
        public static let save = L10n.tr("Tools", "tools.benchmark.save", fallback: "Save Results")
        /// Location: RepeaterBenchmarkView.swift - Button state after the run has been saved
        public static let saved = L10n.tr("Tools", "tools.benchmark.saved", fallback: "Saved")
        /// Location: RepeaterBenchmarkView.swift - Section footer explaining how saved runs are grouped
        public static let saveFooter = L10n.tr("Tools", "tools.benchmark.saveFooter", fallback: "Runs are grouped in history by their note, so two notes can be compared side by side.")
        /// Location: RepeaterBenchmarkView.swift - Section header for saving results
        public static let saveHeader = L10n.tr("Tools", "tools.benchmark.saveHeader", fallback: "Save")
        /// Location: RepeaterBenchmarkView.swift - Toolbar action selecting every repeater currently being heard
        public static let selectHeard = L10n.tr("Tools", "tools.benchmark.selectHeard", fallback: "Select Heard")
        /// Location: RepeaterBenchmarkView.swift - Placeholder shown when nothing is chosen yet
        public static let selectPrompt = L10n.tr("Tools", "tools.benchmark.selectPrompt", fallback: "Select…")
        /// Location: BenchmarkTargetRow.swift - Probe failed because the radio refused the send
        public static let sendFailed = L10n.tr("Tools", "tools.benchmark.sendFailed", fallback: "send failed")
        /// Location: RepeaterBenchmarkView.swift - Section header for the run setup fields
        public static let setup = L10n.tr("Tools", "tools.benchmark.setup", fallback: "Setup")
        /// Location: RepeaterBenchmarkView.swift - Section footer explaining what is measured
        public static let setupFooter = L10n.tr("Tools", "tools.benchmark.setupFooter", fallback: "Each probe travels out through the test repeater to a target and back, so one reply measures both directions of the link.")
        /// Location: BenchmarkTargetRow.swift - Successful probes out of total; %1$lld is successes, %2$lld the total
        public static func successCount(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.successCount", p1, p2, fallback: "%1$lld/%2$lld")
        }
        /// Location: RepeaterBenchmarkView.swift - Which target is being probed; %1$lld is the current index, %2$lld the total
        public static func targetProgress(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.targetProgress", p1, p2, fallback: "Target %1$lld of %2$lld")
        }
        /// Location: RepeaterBenchmarkView.swift - Row label for the repeaters being reached
        public static let targets = L10n.tr("Tools", "tools.benchmark.targets", fallback: "Targets")
        /// Location: RepeaterBenchmarkView.swift - Trailing value showing how many targets are chosen; %lld is the count
        public static func targetsSelected(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.targetsSelected", p1, fallback: "%lld selected")
        }
        /// Location: RepeaterBenchmarkView.swift - Row label for the repeater whose links are measured
        public static let testRepeater = L10n.tr("Tools", "tools.benchmark.testRepeater", fallback: "Test Repeater")
        /// Location: BenchmarkTargetRow.swift - Probe failed because no reply arrived in time
        public static let timedOut = L10n.tr("Tools", "tools.benchmark.timedOut", fallback: "timed out")
        /// Location: BenchmarkTargetRow.swift - Disclosure label for the per-probe log; %lld is the probe count
        public static func traceLog(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.traceLog", p1, fallback: "Probes (%lld)")
        }
        /// Location: RepeaterBenchmarkView.swift - Which probe is in flight; %1$lld is the current index, %2$lld the batch size
        public static func traceProgress(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Tools", "tools.benchmark.traceProgress", p1, p2, fallback: "Probe %1$lld of %2$lld")
        }
        /// Location: RepeaterBenchmarkView.swift - Picker label for the number of probes sent at each target
        public static let tracesPerTarget = L10n.tr("Tools", "tools.benchmark.tracesPerTarget", fallback: "Probes per Target")
        public enum Comparison {
          /// Location: BenchmarkComparisonView.swift - Label for the newer of the two runs
          public static let after = L10n.tr("Tools", "tools.benchmark.comparison.after", fallback: "B (After)")
          /// Location: BenchmarkComparisonView.swift - Label for the older of the two runs
          public static let before = L10n.tr("Tools", "tools.benchmark.comparison.before", fallback: "A (Before)")
          /// Location: BenchmarkComparisonView.swift - Section header naming the two runs being compared
          public static let comparing = L10n.tr("Tools", "tools.benchmark.comparison.comparing", fallback: "Comparing")
          /// Location: BenchmarkComparisonView.swift - Section header for the per-target deltas
          public static let perTarget = L10n.tr("Tools", "tools.benchmark.comparison.perTarget", fallback: "Per Target")
          /// Location: BenchmarkComparisonView.swift - Success rate metric label
          public static let reliability = L10n.tr("Tools", "tools.benchmark.comparison.reliability", fallback: "Success")
          /// Location: BenchmarkComparisonView.swift - Round-trip time metric label
          public static let roundTrip = L10n.tr("Tools", "tools.benchmark.comparison.roundTrip", fallback: "RTT")
          /// Location: BenchmarkComparisonView.swift - Section header for the overall deltas
          public static let summary = L10n.tr("Tools", "tools.benchmark.comparison.summary", fallback: "Summary")
          /// Location: BenchmarkComparisonView.swift - Navigation title
          public static let title = L10n.tr("Tools", "tools.benchmark.comparison.title", fallback: "Comparison")
        }
        public enum History {
          /// Location: BenchmarkHistoryView.swift - Swipe action deleting a saved run
          public static let delete = L10n.tr("Tools", "tools.benchmark.history.delete", fallback: "Delete")
          /// Location: BenchmarkHistoryView.swift - Empty state title
          public static let empty = L10n.tr("Tools", "tools.benchmark.history.empty", fallback: "No Saved Runs")
          /// Location: BenchmarkHistoryView.swift - Empty state description
          public static let emptyDescription = L10n.tr("Tools", "tools.benchmark.history.emptyDescription", fallback: "Run a benchmark and save the results to compare them later.")
          /// Location: BenchmarkHistoryView.swift - Swipe action loading a saved run's setup back into the plan
          public static let repeatRun = L10n.tr("Tools", "tools.benchmark.history.repeatRun", fallback: "Repeat")
          /// Location: BenchmarkHistoryView.swift - Section footer counting picked runs; %lld is how many of two are chosen
          public static func selectedCount(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.benchmark.history.selectedCount", p1, fallback: "%lld of 2 selected")
          }
          /// Location: BenchmarkHistoryView.swift - Section header telling the user to pick runs to compare
          public static let selectPrompt = L10n.tr("Tools", "tools.benchmark.history.selectPrompt", fallback: "Tap to select runs for comparison")
          /// Location: BenchmarkHistoryView.swift - How many targets a saved run covered; %lld is the count
          public static func targetCount(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.benchmark.history.targetCount", p1, fallback: "%lld targets")
          }
          /// Location: BenchmarkHistoryView.swift - Navigation title of saved runs
          public static let title = L10n.tr("Tools", "tools.benchmark.history.title", fallback: "Benchmark History")
          /// Location: BenchmarkHistoryView.swift - Name shown for a run saved without a note
          public static let untitled = L10n.tr("Tools", "tools.benchmark.history.untitled", fallback: "No note")
        }
        public enum Picker {
          /// Location: RepeaterPickerView.swift - Toolbar button that closes the picker
          public static let done = L10n.tr("Tools", "tools.benchmark.picker.done", fallback: "Done")
          /// Location: RepeaterPickerView.swift - Empty state when no repeater matches
          public static let empty = L10n.tr("Tools", "tools.benchmark.picker.empty", fallback: "No Repeaters")
          /// Location: RepeaterPickerView.swift - Empty state description
          public static let emptyDescription = L10n.tr("Tools", "tools.benchmark.picker.emptyDescription", fallback: "Repeaters appear here once they are saved as contacts or heard on the mesh.")
          /// Location: RepeaterPickerView.swift - Search field prompt
          public static let searchPrompt = L10n.tr("Tools", "tools.benchmark.picker.searchPrompt", fallback: "Name or hex prefix")
        }
        public enum Stat {
          /// Location: BenchmarkTargetRow.swift - Mean round-trip time label
          public static let average = L10n.tr("Tools", "tools.benchmark.stat.average", fallback: "avg")
          /// Location: BenchmarkTargetRow.swift - Slowest round-trip time label
          public static let maximum = L10n.tr("Tools", "tools.benchmark.stat.maximum", fallback: "max")
          /// Location: BenchmarkTargetRow.swift - Fastest round-trip time label
          public static let minimum = L10n.tr("Tools", "tools.benchmark.stat.minimum", fallback: "min")
        }
        public enum Unit {
          /// Location: BenchmarkComparisonView.swift - Unit suffix appended to a signal delta
          public static let decibels = L10n.tr("Tools", "tools.benchmark.unit.decibels", fallback: " dB")
          /// Location: BenchmarkComparisonView.swift - Unit suffix appended to a round-trip delta
          public static let milliseconds = L10n.tr("Tools", "tools.benchmark.unit.milliseconds", fallback: "ms")
          /// Location: BenchmarkComparisonView.swift - Unit suffix appended to a success-rate delta
          public static let percent = L10n.tr("Tools", "tools.benchmark.unit.percent", fallback: "%%")
        }
      }
      public enum Cli {
        /// Location: CLIToolView.swift - Command cancelled
        public static let cancelled = L10n.tr("Tools", "tools.cli.cancelled", fallback: "Command cancelled")
        /// Location: CLIInputAccessoryView.swift - Cancel operation button label
        public static let cancelOperation = L10n.tr("Tools", "tools.cli.cancelOperation", fallback: "Cancel operation")
        /// Location: CLIToolViewModel+Sessions.swift - Channel empty name placeholder
        public static let channelEmpty = L10n.tr("Tools", "tools.cli.channelEmpty", fallback: "empty")
        /// Location: CLIToolViewModel+Sessions.swift - Channels header with count
        public static func channelsHeader(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.cli.channelsHeader", p1, fallback: "Channels (%lld):")
        }
        /// Location: CLIToolView.swift - Accessibility label for command input
        public static let commandInput = L10n.tr("Tools", "tools.cli.commandInput", fallback: "Command input")
        /// Location: CLIToolView.swift - Accessibility label for command prompt
        public static let commandPrompt = L10n.tr("Tools", "tools.cli.commandPrompt", fallback: "Command prompt")
        /// Location: CLIToolViewModel.swift - Command timeout (post-login)
        public static let commandTimeout = L10n.tr("Tools", "tools.cli.commandTimeout", fallback: "Request timed out")
        /// Location: CLIToolViewModel.swift - Confirmation prompt for a dangerous local command; %@ is the command name
        public static func confirmPrompt(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.cli.confirmPrompt", String(describing: p1), fallback: "confirm %@? (yes/no):")
        }
        /// Location: CLIInputAccessoryView.swift - Cursor left button
        public static let cursorLeft = L10n.tr("Tools", "tools.cli.cursorLeft", fallback: "Move cursor left")
        /// Location: CLIInputAccessoryView.swift - Cursor right button
        public static let cursorRight = L10n.tr("Tools", "tools.cli.cursorRight", fallback: "Move cursor right")
        /// Location: CLIToolView.swift - Default device name
        public static let defaultDevice = L10n.tr("Tools", "tools.cli.defaultDevice", fallback: "Device")
        /// Location: CLIToolView.swift - Disconnected prompt
        public static let disconnected = L10n.tr("Tools", "tools.cli.disconnected", fallback: "disconnected")
        /// Location: CLIToolView.swift - Accessory button: dismiss
        public static let dismiss = L10n.tr("Tools", "tools.cli.dismiss", fallback: "Dismiss keyboard")
        /// Location: CLIToolViewModel.swift - Help: channels command
        public static let helpChannels = L10n.tr("Tools", "tools.cli.helpChannels", fallback: "  channels\n    Show list of channels with device slot numbers")
        /// Location: CLIToolViewModel.swift - Help: clear command
        public static let helpClear = L10n.tr("Tools", "tools.cli.helpClear", fallback: "  clear\n    Clear terminal")
        /// Location: CLIToolView.swift - Help command output header
        public static let helpHeader = L10n.tr("Tools", "tools.cli.helpHeader", fallback: "Available commands:")
        /// Location: CLIToolViewModel.swift - Help: help command
        public static let helpHelp = L10n.tr("Tools", "tools.cli.helpHelp", fallback: "  help\n    Show this help")
        /// Location: CLIToolViewModel.swift - Local radio commands help header
        public static let helpLocalHeader = L10n.tr("Tools", "tools.cli.helpLocalHeader", fallback: "Local radio commands:")
        /// Location: CLIToolViewModel.swift - Local radio commands help line 1
        public static let helpLocalList1 = L10n.tr("Tools", "tools.cli.helpLocalList1", fallback: "  clock [sync], ver, board")
        /// Location: CLIToolViewModel.swift - Local radio commands help line 2
        public static let helpLocalList2 = L10n.tr("Tools", "tools.cli.helpLocalList2", fallback: "  advert (zero-hop), floodadv (flood), reboot")
        /// Location: CLIToolViewModel.swift - Local radio commands help line 3
        public static let helpLocalList3 = L10n.tr("Tools", "tools.cli.helpLocalList3", fallback: "  get <key>, set <key> <value>")
        /// Location: CLIToolViewModel.swift - Local radio commands help line 4
        public static let helpLocalList4 = L10n.tr("Tools", "tools.cli.helpLocalList4", fallback: "    keys: name, lat, lon, tx, radio, freq, multi.acks, path.hash.mode, public.key, bat")
        /// Location: CLIToolViewModel.swift - Local radio commands help line 5
        public static let helpLocalList5 = L10n.tr("Tools", "tools.cli.helpLocalList5", fallback: "  get custom  (all custom firmware vars); unknown get/set keys route to custom vars")
        /// Location: CLIToolViewModel.swift - Help: login command
        public static let helpLogin = L10n.tr("Tools", "tools.cli.helpLogin", fallback: "  login [-f] <node>\n    Login to repeater (-f: forget saved password)")
        /// Location: CLIToolViewModel.swift - Help: logout command
        public static let helpLogout = L10n.tr("Tools", "tools.cli.helpLogout", fallback: "  logout\n    End remote session")
        /// Location: CLIToolViewModel.swift - Help: nodes command
        public static let helpNodes = L10n.tr("Tools", "tools.cli.helpNodes", fallback: "  nodes\n    Show list of repeaters and rooms")
        /// Location: CLIToolViewModel.swift - Help: repeater commands header
        public static let helpRepeaterHeader = L10n.tr("Tools", "tools.cli.helpRepeaterHeader", fallback: "Repeater commands (passthrough):")
        /// Location: CLIToolViewModel.swift - Help: repeater commands list 1
        public static let helpRepeaterList1 = L10n.tr("Tools", "tools.cli.helpRepeaterList1", fallback: "  ver, clock, reboot, advert, neighbors")
        /// Location: CLIToolViewModel.swift - Help: repeater commands list 2
        public static let helpRepeaterList2 = L10n.tr("Tools", "tools.cli.helpRepeaterList2", fallback: "  get/set <param>, password <new>")
        /// Location: CLIToolViewModel.swift - Help: repeater commands list 3
        public static let helpRepeaterList3 = L10n.tr("Tools", "tools.cli.helpRepeaterList3", fallback: "  log start/stop/erase")
        /// Location: CLIToolViewModel.swift - Help: repeater commands list 4
        public static let helpRepeaterList4 = L10n.tr("Tools", "tools.cli.helpRepeaterList4", fallback: "  setperm, tempradio, neighbor.remove")
        /// Location: CLIToolViewModel.swift - Help: session list command
        public static let helpSessionList = L10n.tr("Tools", "tools.cli.helpSessionList", fallback: "  session list\n    Show active sessions")
        /// Location: CLIToolViewModel.swift - Help: session local command
        public static let helpSessionLocal = L10n.tr("Tools", "tools.cli.helpSessionLocal", fallback: "  session local\n    Switch to local")
        /// Location: CLIToolViewModel.swift - Help: session name command
        public static let helpSessionName = L10n.tr("Tools", "tools.cli.helpSessionName", fallback: "  session <name>\n    Switch to session")
        /// Location: CLIToolViewModel.swift - Help: session shortcut
        public static let helpSessionShortcut = L10n.tr("Tools", "tools.cli.helpSessionShortcut", fallback: "  s<n>\n    Switch to session n (e.g., s1, s2)")
        /// Location: CLIToolView.swift - Accessory button: history down
        public static let historyDown = L10n.tr("Tools", "tools.cli.historyDown", fallback: "Next command")
        /// Location: CLIToolView.swift - Accessory button: history up
        public static let historyUp = L10n.tr("Tools", "tools.cli.historyUp", fallback: "Previous command")
        /// Location: CLIToolViewModel+LocalCommands.swift - Custom var key/value contains a reserved character
        public static let invalidCustomVarToken = L10n.tr("Tools", "tools.cli.invalidCustomVarToken", fallback: "Keys can't contain ':' or ','; values can't contain ','")
        /// Location: CLIToolViewModel+LocalCommands.swift - Invalid value error
        public static let invalidValue = L10n.tr("Tools", "tools.cli.invalidValue", fallback: "Invalid value")
        /// Location: CLIToolView.swift - Jump to bottom button
        public static let jumpToBottom = L10n.tr("Tools", "tools.cli.jumpToBottom", fallback: "Jump to bottom")
        /// Location: CLIToolViewModel.swift - Login countdown
        public static func loggingIn(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.cli.loggingIn", p1, fallback: "Logging in... (%ds)")
        }
        /// Location: CLIToolView.swift - Login failed
        public static let loginFailed = L10n.tr("Tools", "tools.cli.loginFailed", fallback: "Login failed:")
        /// Location: CLIToolView.swift - Login failed reason
        public static let loginFailedAuth = L10n.tr("Tools", "tools.cli.loginFailedAuth", fallback: "Authentication failed")
        /// Location: CLIToolView.swift - Login from local only
        public static let loginFromLocalOnly = L10n.tr("Tools", "tools.cli.loginFromLocalOnly", fallback: "Login only available from local session")
        /// Location: CLIToolView.swift - Login success
        public static let loginSuccess = L10n.tr("Tools", "tools.cli.loginSuccess", fallback: "Logged in to")
        /// Location: CLIToolView.swift - Login usage
        public static let loginUsage = L10n.tr("Tools", "tools.cli.loginUsage", fallback: "Usage: login [-f] <node>")
        /// Location: CLIToolView.swift - Logout success
        public static let logoutSuccess = L10n.tr("Tools", "tools.cli.logoutSuccess", fallback: "Logged out")
        /// Location: CLIToolViewModel+Sessions.swift - No channels found
        public static let noChannels = L10n.tr("Tools", "tools.cli.noChannels", fallback: "No channels found")
        /// Location: CLIToolView.swift - Node not found error
        public static let nodeNotFound = L10n.tr("Tools", "tools.cli.nodeNotFound", fallback: "Node not found:")
        /// Location: CLIToolViewModel+Sessions.swift - Nodes header with count
        public static func nodesHeader(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.cli.nodesHeader", p1, fallback: "Nodes (%lld):")
        }
        /// Location: CLIToolViewModel+Sessions.swift - No nodes found
        public static let noNodes = L10n.tr("Tools", "tools.cli.noNodes", fallback: "No nodes found")
        /// Location: CLIToolView.swift - Disconnected state title
        public static let notConnected = L10n.tr("Tools", "tools.cli.notConnected", fallback: "Not Connected")
        /// Location: CLIToolView.swift - Disconnected state description
        public static let notConnectedDescription = L10n.tr("Tools", "tools.cli.notConnectedDescription", fallback: "Connect to a mesh radio to use the CLI.")
        /// Location: CLIToolView.swift - Not logged in error
        public static let notLoggedIn = L10n.tr("Tools", "tools.cli.notLoggedIn", fallback: "Not logged in to any repeater")
        /// Location: CLIToolViewModel.swift - Password prompt
        public static let passwordPrompt = L10n.tr("Tools", "tools.cli.passwordPrompt", fallback: "Password:")
        /// Location: CLIToolView.swift - Password required error
        public static let passwordRequired = L10n.tr("Tools", "tools.cli.passwordRequired", fallback: "Password required")
        /// Location: CLIInputAccessoryView.swift - Paste button
        public static let paste = L10n.tr("Tools", "tools.cli.paste", fallback: "Paste")
        /// Location: CLIToolViewModel+Sessions.swift - Power off command confirmation
        public static let powerOffSent = L10n.tr("Tools", "tools.cli.powerOffSent", fallback: "Power off command sent")
        /// Location: CLIToolView.swift - Prompt suffix
        public static let promptSuffix = L10n.tr("Tools", "tools.cli.promptSuffix", fallback: ">")
        /// Location: CLIToolViewModel.swift - Reboot command confirmation
        public static let rebootSent = L10n.tr("Tools", "tools.cli.rebootSent", fallback: "Reboot command sent")
        /// Location: CLIToolView.swift - Session list header
        public static let sessionListHeader = L10n.tr("Tools", "tools.cli.sessionListHeader", fallback: "Active sessions:")
        /// Location: CLIToolView.swift - Local session label
        public static let sessionLocal = L10n.tr("Tools", "tools.cli.sessionLocal", fallback: "local")
        /// Location: CLIToolView.swift - Session not found
        public static let sessionNotFound = L10n.tr("Tools", "tools.cli.sessionNotFound", fallback: "Session not found:")
        /// Location: CLIToolView.swift - Accessory button: sessions
        public static let sessions = L10n.tr("Tools", "tools.cli.sessions", fallback: "Sessions")
        /// Location: CLIToolView.swift - Session switched
        public static let sessionSwitched = L10n.tr("Tools", "tools.cli.sessionSwitched", fallback: "Switched to")
        /// Location: CLIToolView.swift - Accessory button: tab complete
        public static let tabComplete = L10n.tr("Tools", "tools.cli.tabComplete", fallback: "Tab complete")
        /// Location: CLIToolView.swift - Command timeout
        public static let timeout = L10n.tr("Tools", "tools.cli.timeout", fallback: "Timeout waiting for response")
        /// Location: CLIToolView.swift - Unknown command error
        public static let unknownCommand = L10n.tr("Tools", "tools.cli.unknownCommand", fallback: "Unknown command:")
        /// Location: CLIToolViewModel+LocalCommands.swift - Usage for the get command
        public static let usageGet = L10n.tr("Tools", "tools.cli.usageGet", fallback: "Usage: get <key>")
        /// Location: CLIToolViewModel+LocalCommands.swift - Usage for the set command
        public static let usageSet = L10n.tr("Tools", "tools.cli.usageSet", fallback: "Usage: set <key> <value>")
        /// Location: CLIToolViewModel+LocalCommands.swift - Usage for set radio
        public static let usageSetRadio = L10n.tr("Tools", "tools.cli.usageSetRadio", fallback: "Usage: set radio <freq>,<bw>,<sf>,<cr>")
        /// Location: CLIToolViewModel.swift - Welcome banner line 2
        public static func welcomeConnected(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.cli.welcomeConnected", String(describing: p1), fallback: "Connected to %@")
        }
        /// Location: CLIToolViewModel.swift - Welcome banner line 3
        public static let welcomeHint = L10n.tr("Tools", "tools.cli.welcomeHint", fallback: "Type 'help' for available commands.")
        /// Location: CLIToolViewModel.swift - Welcome banner line 1
        public static let welcomeLine1 = L10n.tr("Tools", "tools.cli.welcomeLine1", fallback: "DigitainoMesh CLI")
      }
      public enum LineOfSight {
        /// Location: LineOfSightView.swift - Additional height label
        public static let additionalHeight = L10n.tr("Tools", "tools.lineOfSight.additionalHeight", fallback: "Additional height")
        /// Location: LineOfSightView.swift - Add repeater button
        public static let addRepeater = L10n.tr("Tools", "tools.lineOfSight.addRepeater", fallback: "Add Repeater")
        /// Location: LineOfSightView.swift - Analysis failed title
        public static let analysisFailed = L10n.tr("Tools", "tools.lineOfSight.analysisFailed", fallback: "Analysis Failed")
        /// Location: LineOfSightView.swift - Analyze button
        public static let analyze = L10n.tr("Tools", "tools.lineOfSight.analyze", fallback: "Analyze Line of Sight")
        /// Location: LineOfSightView.swift - Analyzing progress
        public static let analyzing = L10n.tr("Tools", "tools.lineOfSight.analyzing", fallback: "Analyzing path...")
        /// Location: ResultsCardView.swift - Assumptions footnote; %1$@ is frequency, %2$@ is k-factor
        public static func assumptions(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Tools", "tools.lineOfSight.assumptions", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@, 60%% 1st Fresnel threshold")
        }
        /// Location: LineOfSightView.swift - Back button label
        public static let back = L10n.tr("Tools", "tools.lineOfSight.back", fallback: "Back")
        /// Location: LineOfSightView.swift - Cancel button
        public static let cancel = L10n.tr("Tools", "tools.lineOfSight.cancel", fallback: "Cancel")
        /// Location: LineOfSightView.swift - Clear button
        public static let clear = L10n.tr("Tools", "tools.lineOfSight.clear", fallback: "Clear")
        /// Location: ResultsCardView.swift - Clearance section title
        public static let clearance = L10n.tr("Tools", "tools.lineOfSight.clearance", fallback: "Clearance")
        /// Clearance percentage; %@ is a localized percentage
        public static func clearancePercent(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.lineOfSight.clearancePercent", String(describing: p1), fallback: "%@ clearance")
        }
        /// Location: LineOfSightView.swift - Copy coordinates button
        public static let copyCoordinates = L10n.tr("Tools", "tools.lineOfSight.copyCoordinates", fallback: "Copy Coordinates")
        /// Location: ResultsCardView.swift - Diffraction loss label
        public static let diffractionLoss = L10n.tr("Tools", "tools.lineOfSight.diffractionLoss", fallback: "Diffraction loss")
        /// Location: ResultsCardView.swift - Distance label
        public static let distance = L10n.tr("Tools", "tools.lineOfSight.distance", fallback: "Distance")
        /// Location: LineOfSightView.swift - Done button
        public static let done = L10n.tr("Tools", "tools.lineOfSight.done", fallback: "Done")
        /// Location: LineOfSightView.swift - Drag to adjust tooltip
        public static let dragToAdjust = L10n.tr("Tools", "tools.lineOfSight.dragToAdjust", fallback: "Drag to adjust")
        /// Location: LineOfSightViewModel.swift - Dropped pin display name
        public static let droppedPin = L10n.tr("Tools", "tools.lineOfSight.droppedPin", fallback: "Dropped pin")
        /// Location: LineOfSightView.swift - Earth curvature note, %@ is k-factor
        public static func earthCurvature(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.lineOfSight.earthCurvature", String(describing: p1), fallback: "Adjusted for earth curvature (%@)")
        }
        /// Location: LineOfSightView.swift - Edit button
        public static let edit = L10n.tr("Tools", "tools.lineOfSight.edit", fallback: "Edit")
        /// Location: TerrainProfileCanvas.swift - Elevation data attribution
        public static let elevationAttribution = L10n.tr("Tools", "tools.lineOfSight.elevationAttribution", fallback: "Elevation data: Copernicus DEM GLO-90 via Open-Meteo")
        /// Location: LineOfSightView.swift - Elevation unavailable warning
        public static let elevationUnavailable = L10n.tr("Tools", "tools.lineOfSight.elevationUnavailable", fallback: "Elevation data unavailable. Using sea level (0m) as approximation.")
        /// Location: LOSRepeaterPickerView.swift - Button and sheet title to pick a point by repeater name
        public static let findRepeater = L10n.tr("Tools", "tools.lineOfSight.findRepeater", fallback: "Find repeater")
        /// Location: ResultsCardView.swift - Free space loss label
        public static let freeSpaceLoss = L10n.tr("Tools", "tools.lineOfSight.freeSpaceLoss", fallback: "Free space loss")
        /// Location: LineOfSightView.swift - Frequency label
        public static let frequency = L10n.tr("Tools", "tools.lineOfSight.frequency", fallback: "Frequency")
        /// Location: LineOfSightView.swift - Ground elevation label
        public static let groundElevation = L10n.tr("Tools", "tools.lineOfSight.groundElevation", fallback: "Ground elevation")
        /// Location: TerrainProfileCanvas.swift - Indirect route label
        public static let indirectRoute = L10n.tr("Tools", "tools.lineOfSight.indirectRoute", fallback: "Indirect route via R · Relocate on map to adjust")
        /// Location: LineOfSightView.swift - Loading elevation status
        public static let loadingElevation = L10n.tr("Tools", "tools.lineOfSight.loadingElevation", fallback: "Loading elevation...")
        /// Location: LineOfSightView.swift - Long press points hint
        public static let longPressPointsHint = L10n.tr("Tools", "tools.lineOfSight.longPressPointsHint", fallback: "Long press on the map to add a location")
        /// Location: ResultsCardView.swift - Loss suffix
        public static let loss = L10n.tr("Tools", "tools.lineOfSight.loss", fallback: "loss")
        /// Location: LineOfSightView.swift - MHz unit
        public static let mhz = L10n.tr("Tools", "tools.lineOfSight.mhz", fallback: "MHz")
        /// Location: TerrainProfileCanvas.swift - Empty state title
        public static let noData = L10n.tr("Tools", "tools.lineOfSight.noData", fallback: "No Data")
        /// Location: LOSRepeaterPickerView.swift - Empty state when no repeater has a location
        public static let noRepeatersWithLocation = L10n.tr("Tools", "tools.lineOfSight.noRepeatersWithLocation", fallback: "No repeaters with a location")
        /// Location: LineOfSightView.swift - Not selected placeholder
        public static let notSelected = L10n.tr("Tools", "tools.lineOfSight.notSelected", fallback: "Not selected")
        /// Location: ResultsCardView.swift - Obstructions found label
        public static let obstructionsFound = L10n.tr("Tools", "tools.lineOfSight.obstructionsFound", fallback: "Obstructions found")
        /// Location: LineOfSightView.swift - Open in Maps button
        public static let openInMaps = L10n.tr("Tools", "tools.lineOfSight.openInMaps", fallback: "Open in Maps")
        /// Location: ResultsCardView.swift - Path loss breakdown section
        public static let pathLossBreakdown = L10n.tr("Tools", "tools.lineOfSight.pathLossBreakdown", fallback: "Path Loss Breakdown")
        /// Location: LineOfSightView.swift - Point A annotation
        public static let pointA = L10n.tr("Tools", "tools.lineOfSight.pointA", fallback: "Point A")
        /// Location: LineOfSightView.swift - Point B annotation
        public static let pointB = L10n.tr("Tools", "tools.lineOfSight.pointB", fallback: "Point B")
        /// Location: LineOfSightView.swift - Points section title
        public static let points = L10n.tr("Tools", "tools.lineOfSight.points", fallback: "Points")
        /// Location: LineOfSightView.swift - Refraction label
        public static let refraction = L10n.tr("Tools", "tools.lineOfSight.refraction", fallback: "Refraction")
        /// Location: LineOfSightView.swift - Relocate button
        public static let relocate = L10n.tr("Tools", "tools.lineOfSight.relocate", fallback: "Relocate")
        /// Location: LineOfSightView.swift - Relocating message, %@ is point name
        public static func relocating(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.lineOfSight.relocating", String(describing: p1), fallback: "Relocating %@...")
        }
        /// Location: LineOfSightView.swift - Repeater annotation
        public static let repeater = L10n.tr("Tools", "tools.lineOfSight.repeater", fallback: "Repeater")
        /// Location: LineOfSightView.swift - Repeater location map item name
        public static let repeaterLocation = L10n.tr("Tools", "tools.lineOfSight.repeaterLocation", fallback: "Repeater Location")
        /// Location: LOSRepeaterPickerView.swift - Search field prompt in the repeater picker
        public static let repeaterNamePrompt = L10n.tr("Tools", "tools.lineOfSight.repeaterNamePrompt", fallback: "Repeater name")
        /// Location: ResultsCardView.swift - Section title
        public static let results = L10n.tr("Tools", "tools.lineOfSight.results", fallback: "Results")
        /// Location: LineOfSightView.swift - Retry button
        public static let retry = L10n.tr("Tools", "tools.lineOfSight.retry", fallback: "Retry")
        /// Location: LineOfSightView.swift - RF Settings section
        public static let rfSettings = L10n.tr("Tools", "tools.lineOfSight.rfSettings", fallback: "RF Settings")
        /// Location: TerrainProfileCanvas.swift - Empty state description
        public static let selectTwoPoints = L10n.tr("Tools", "tools.lineOfSight.selectTwoPoints", fallback: "Select two points to analyze")
        /// Location: LineOfSightView.swift - Share button
        public static let share = L10n.tr("Tools", "tools.lineOfSight.share", fallback: "Share...")
        /// Location: LineOfSightView.swift - Share label
        public static let shareLabel = L10n.tr("Tools", "tools.lineOfSight.shareLabel", fallback: "Share")
        /// Location: ResultsCardView.swift - Status label
        public static let status = L10n.tr("Tools", "tools.lineOfSight.status", fallback: "Status")
        /// Location: LineOfSightView.swift - Tap map instruction
        public static let tapMapInstruction = L10n.tr("Tools", "tools.lineOfSight.tapMapInstruction", fallback: "Tap the map to set a new location")
        /// Location: LineOfSightView.swift - Terrain profile section
        public static let terrainProfile = L10n.tr("Tools", "tools.lineOfSight.terrainProfile", fallback: "Terrain Profile")
        /// Location: ResultsCardView.swift - Total label
        public static let total = L10n.tr("Tools", "tools.lineOfSight.total", fallback: "Total")
        /// Location: LineOfSightView.swift - Total height label
        public static let totalHeight = L10n.tr("Tools", "tools.lineOfSight.totalHeight", fallback: "Total height")
        /// Location: ResultsCardView.swift - Worst clearance short label
        public static let worstClearanceShort = L10n.tr("Tools", "tools.lineOfSight.worstClearanceShort", fallback: "Worst clearance")
        public enum Coverage {
          /// Location: CoverageSectionView.swift - Caveat under the coverage map
          public static let bareEarthNote = L10n.tr("Tools", "tools.lineOfSight.coverage.bareEarthNote", fallback: "Bare-earth terrain: buildings and trees are not included.")
          /// Location: CoverageSectionView.swift - Progress while the coverage is computed
          public static let computing = L10n.tr("Tools", "tools.lineOfSight.coverage.computing", fallback: "Calculating coverage…")
          /// Location: CoverageSectionView.swift - Error when terrain could not be loaded
          public static let failed = L10n.tr("Tools", "tools.lineOfSight.coverage.failed", fallback: "Couldn't load terrain. Check your connection and try again.")
          /// Location: CoverageSectionView.swift - Button that removes the coverage map
          public static let hide = L10n.tr("Tools", "tools.lineOfSight.coverage.hide", fallback: "Hide")
          /// Location: CoverageSectionView.swift - Legend: clear line of sight
          public static let legendClear = L10n.tr("Tools", "tools.lineOfSight.coverage.legendClear", fallback: "Clear line of sight")
          /// Location: CoverageSectionView.swift - Legend: line of sight with Fresnel zone partly blocked
          public static let legendPartial = L10n.tr("Tools", "tools.lineOfSight.coverage.legendPartial", fallback: "Line of sight, Fresnel zone partly blocked")
          /// Location: CoverageSectionView.swift - Progress while terrain tiles download (loaded, total)
          public static func loading(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Tools", "tools.lineOfSight.coverage.loading", p1, p2, fallback: "Loading terrain %d of %d")
          }
          /// Location: CoverageSectionView.swift - Progress before tile count is known
          public static let loadingStart = L10n.tr("Tools", "tools.lineOfSight.coverage.loadingStart", fallback: "Loading terrain…")
          /// Location: CoverageSectionView.swift - Shown when no known repeater can see point A
          public static let noRepeatersInView = L10n.tr("Tools", "tools.lineOfSight.coverage.noRepeatersInView", fallback: "No known repeaters in view")
          /// Location: CoverageSectionView.swift - Coverage radius picker label
          public static let radius = L10n.tr("Tools", "tools.lineOfSight.coverage.radius", fallback: "Radius")
          /// Location: CoverageSectionView.swift - Receiver antenna height label
          public static let receiverHeight = L10n.tr("Tools", "tools.lineOfSight.coverage.receiverHeight", fallback: "Receiver height")
          /// Location: CoverageSectionView.swift - Header for repeaters that can see point A
          public static let repeatersInView = L10n.tr("Tools", "tools.lineOfSight.coverage.repeatersInView", fallback: "Repeaters in view of A")
          /// Location: CoverageSectionView.swift - Accessibility hint on a repeater row
          public static let setAsPointB = L10n.tr("Tools", "tools.lineOfSight.coverage.setAsPointB", fallback: "Sets this repeater as point B")
          /// Location: CoverageSectionView.swift - Button that computes the coverage map
          public static let show = L10n.tr("Tools", "tools.lineOfSight.coverage.show", fallback: "Show coverage")
          /// Location: CoverageSectionView.swift - Coverage section header
          public static let title = L10n.tr("Tools", "tools.lineOfSight.coverage.title", fallback: "Coverage from A")
          /// Location: CoverageSectionView.swift - Summary, %@ is a percentage
          public static func visibleShare(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.lineOfSight.coverage.visibleShare", String(describing: p1), fallback: "%@ of the area has line of sight to A")
          }
        }
        public enum Legend {
          /// Location: TerrainProfileCanvas.swift - Legend: clear
          public static let clear = L10n.tr("Tools", "tools.lineOfSight.legend.clear", fallback: "Clear")
          /// Location: TerrainProfileCanvas.swift - Legend: line of sight
          public static let los = L10n.tr("Tools", "tools.lineOfSight.legend.los", fallback: "LOS")
          /// Location: TerrainProfileCanvas.swift - Legend: obstructed
          public static let obstructed = L10n.tr("Tools", "tools.lineOfSight.legend.obstructed", fallback: "Obstructed")
          /// Location: TerrainProfileCanvas.swift - Legend: terrain
          public static let terrain = L10n.tr("Tools", "tools.lineOfSight.legend.terrain", fallback: "Terrain")
        }
        public enum Refraction {
          /// Location: LineOfSightView.swift - Refraction: ducting
          public static let ducting = L10n.tr("Tools", "tools.lineOfSight.refraction.ducting", fallback: "Ducting (k=4)")
          /// Location: LineOfSightView.swift - Refraction: none
          public static let `none` = L10n.tr("Tools", "tools.lineOfSight.refraction.none", fallback: "None")
          /// Location: LineOfSightView.swift - Refraction: standard
          public static let standard = L10n.tr("Tools", "tools.lineOfSight.refraction.standard", fallback: "Standard (k=1.33)")
        }
        public enum Status {
          /// Location: ClearanceStatusView.swift, ResultsCardView.swift - Clearance status: blocked
          public static let blocked = L10n.tr("Tools", "tools.lineOfSight.status.blocked", fallback: "Blocked")
          /// Location: ResultsCardView.swift - Subtitle shown when path is blocked
          public static let blockedSubtitle = L10n.tr("Tools", "tools.lineOfSight.status.blockedSubtitle", fallback: "Direct path intersects terrain")
          /// Location: ClearanceStatusView.swift, ResultsCardView.swift - Clearance status: clear
          public static let clear = L10n.tr("Tools", "tools.lineOfSight.status.clear", fallback: "Clear")
          /// Location: ClearanceStatusView.swift, ResultsCardView.swift - Clearance status: marginal
          public static let marginal = L10n.tr("Tools", "tools.lineOfSight.status.marginal", fallback: "Marginal")
          /// Location: ClearanceStatusView.swift, ResultsCardView.swift - Clearance status: partial obstruction
          public static let partialObstruction = L10n.tr("Tools", "tools.lineOfSight.status.partialObstruction", fallback: "Partial obstruction")
        }
      }
      public enum LiveMap {
        /// Location: LiveMapView.swift - Back button shown while the sheet is up
        public static let back = L10n.tr("Tools", "tools.liveMap.back", fallback: "Back")
        /// Location: LiveMapPacketDetailView.swift - Closes the packet detail and returns to the feed
        public static let close = L10n.tr("Tools", "tools.liveMap.close", fallback: "Close")
        /// Location: LiveMapSummary.swift - Panel title while showing live packets
        public static let live = L10n.tr("Tools", "tools.liveMap.live", fallback: "Live")
        /// Location: LiveMapTimeline.swift - Label under the timeline ruler's playhead
        public static let now = L10n.tr("Tools", "tools.liveMap.now", fallback: "Now")
        /// Location: LiveMapSummary.swift - Pause the live map
        public static let pause = L10n.tr("Tools", "tools.liveMap.pause", fallback: "Pause")
        /// Location: LiveMapSummary.swift - Play the replay
        public static let play = L10n.tr("Tools", "tools.liveMap.play", fallback: "Play")
        /// Location: LiveMapSummary.swift - Panel title while replaying stored packets
        public static let replayTitle = L10n.tr("Tools", "tools.liveMap.replayTitle", fallback: "Replay")
        /// Location: LiveMapSummary.swift - Resume the live map
        public static let resume = L10n.tr("Tools", "tools.liveMap.resume", fallback: "Resume")
        /// Location: LiveMapSummary.swift - Expands the sheet to the full packet feed
        public static let seeAll = L10n.tr("Tools", "tools.liveMap.seeAll", fallback: "See All")
        /// Location: LiveMapView.swift - Tool title and navigation title
        public static let title = L10n.tr("Tools", "tools.liveMap.title", fallback: "Live Map")
        public enum Accessibility {
          /// Location: LiveMapMapCanvas.swift - Accessibility label for the packet type filter button
          public static let filter = L10n.tr("Tools", "tools.liveMap.accessibility.filter", fallback: "Filter packet types")
          /// Location: LiveMapTimeline.swift - Accessibility action on the timeline ruler that opens Replay
          public static let openReplay = L10n.tr("Tools", "tools.liveMap.accessibility.openReplay", fallback: "Open Replay")
          /// Location: LiveMapMapCanvas.swift - Accessibility label for the replayed time shown on the map; %@ is the time
          public static func replayTime(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.liveMap.accessibility.replayTime", String(describing: p1), fallback: "Replaying %@")
          }
          /// Location: LiveMapTimeline.swift - Accessibility label for the timeline ruler
          public static let scrubber = L10n.tr("Tools", "tools.liveMap.accessibility.scrubber", fallback: "Replay position")
          /// Location: LiveMapMapCanvas.swift - Toolbox button that zooms the map to fit every node in the current traffic
          public static let showAllNodes = L10n.tr("Tools", "tools.liveMap.accessibility.showAllNodes", fallback: "Show all nodes")
          /// Location: LiveMapView.swift - Accessibility label for the sound toolbar button
          public static let sound = L10n.tr("Tools", "tools.liveMap.accessibility.sound", fallback: "Sound")
          /// Location: LiveMapView.swift - Sound toolbar button state
          public static let soundOff = L10n.tr("Tools", "tools.liveMap.accessibility.soundOff", fallback: "Off")
          /// Location: LiveMapView.swift - Sound toolbar button state
          public static let soundOn = L10n.tr("Tools", "tools.liveMap.accessibility.soundOn", fallback: "On")
          /// Location: LiveMapSummary.swift - Accessibility label for the replay speed menu
          public static let speed = L10n.tr("Tools", "tools.liveMap.accessibility.speed", fallback: "Replay speed")
        }
        public enum Confidence {
          /// Location: LiveMapPacketText.swift - Path note for an ambiguous hop; %lld is how many located repeaters share its prefix
          public static func fallback(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.confidence.fallback", p1, fallback: "Location uncertain · %lld repeaters match · nearest shown")
          }
          /// Location: LiveMapPacketText.swift - Path note for a hop too far from its neighbors to be right
          public static let implausible = L10n.tr("Tools", "tools.liveMap.confidence.implausible", fallback: "Location uncertain · too far from neighbors")
          /// Location: LiveMapPacketText.swift - Path note for a trace target the packet has not reached
          public static let notReached = L10n.tr("Tools", "tools.liveMap.confidence.notReached", fallback: "Not reached yet")
          /// Location: LiveMapPacketText.swift - Path note for a hop matched to one repeater
          public static let repeater = L10n.tr("Tools", "tools.liveMap.confidence.repeater", fallback: "Repeater")
          /// Location: LiveMapPacketText.swift - Path note for a hop with no located repeater
          public static let unresolved = L10n.tr("Tools", "tools.liveMap.confidence.unresolved", fallback: "Location unknown")
        }
        public enum Detail {
          /// Location: LiveMapPacketDetailView.swift - Detail label for how many times the packet arrived
          public static let arrivals = L10n.tr("Tools", "tools.liveMap.detail.arrivals", fallback: "Arrivals")
          /// Location: LiveMapPacketDetailView.swift - Detail label for hop count and route type
          public static let hops = L10n.tr("Tools", "tools.liveMap.detail.hops", fallback: "Hops")
          /// Location: LiveMapPacketDetailView.swift - Shown when a packet's route is not known
          public static let noPath = L10n.tr("Tools", "tools.liveMap.detail.noPath", fallback: "Route not known")
          /// Location: LiveMapPacketDetailView.swift - Path list heading
          public static let path = L10n.tr("Tools", "tools.liveMap.detail.path", fallback: "Path")
          /// Location: LiveMapPacketDetailView.swift - Path list heading when a packet took several routes; %lld is the route number
          public static func pathNumbered(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.detail.pathNumbered", p1, fallback: "Path %lld")
          }
          /// Location: LiveMapPacketDetailView.swift - Detail label for the receive time
          public static let received = L10n.tr("Tools", "tools.liveMap.detail.received", fallback: "Received")
          /// Location: LiveMapPacketDetailView.swift - Detail label for received signal strength
          public static let rssi = L10n.tr("Tools", "tools.liveMap.detail.rssi", fallback: "RSSI")
          /// Location: LiveMapPacketDetailView.swift - RSSI value; %lld is dBm
          public static func rssiValue(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.detail.rssiValue", p1, fallback: "%lld dBm")
          }
          /// Location: LiveMapPacketDetailView.swift - Role note for the packet's sender in the path list
          public static let sender = L10n.tr("Tools", "tools.liveMap.detail.sender", fallback: "Sender")
          /// Location: LiveMapPacketDetailView.swift - Role note for a sender whose identity is not verified
          public static let senderUncertain = L10n.tr("Tools", "tools.liveMap.detail.senderUncertain", fallback: "Sender · not verified")
          /// Location: LiveMapPacketDetailView.swift - Detail label for signal-to-noise ratio
          public static let snr = L10n.tr("Tools", "tools.liveMap.detail.snr", fallback: "SNR")
        }
        public enum Feed {
          /// Location: LiveMapPacketText.swift - Feed detail line for a direct packet; %@ is the next hop
          public static func next(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.liveMap.feed.next", String(describing: p1), fallback: "next %@")
          }
          /// Location: LiveMapFeedRow.swift - Repeat count badge; %lld is how many times the packet was heard
          public static func repeats(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.feed.repeats", p1, fallback: "×%lld")
          }
          /// Location: LiveMapPacketText.swift - Feed detail line; %@ is the repeater this radio heard
          public static func via(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.liveMap.feed.via", String(describing: p1), fallback: "via %@")
          }
        }
        public enum PacketType {
          /// Location: LiveMapPacketStyle.swift - Friendly name for an ACK packet
          public static let ack = L10n.tr("Tools", "tools.liveMap.packetType.ack", fallback: "ACK")
          /// Location: LiveMapPacketStyle.swift - Friendly name for an advert packet
          public static let advert = L10n.tr("Tools", "tools.liveMap.packetType.advert", fallback: "Advert")
          /// Location: LiveMapPacketStyle.swift - Friendly name for an anonymous request
          public static let anonRequest = L10n.tr("Tools", "tools.liveMap.packetType.anonRequest", fallback: "Anonymous Request")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a CONTROL packet
          public static let control = L10n.tr("Tools", "tools.liveMap.packetType.control", fallback: "Control")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a TEXT_MSG packet; names the payload type, not the route
          public static let directMessage = L10n.tr("Tools", "tools.liveMap.packetType.directMessage", fallback: "Direct Message")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a channel (group data) packet
          public static let groupData = L10n.tr("Tools", "tools.liveMap.packetType.groupData", fallback: "Channel Data")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a channel (group text) packet
          public static let groupText = L10n.tr("Tools", "tools.liveMap.packetType.groupText", fallback: "Channel Message")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a multipart packet
          public static let multipart = L10n.tr("Tools", "tools.liveMap.packetType.multipart", fallback: "Multipart")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a PATH packet
          public static let path = L10n.tr("Tools", "tools.liveMap.packetType.path", fallback: "Path")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a raw custom packet
          public static let rawCustom = L10n.tr("Tools", "tools.liveMap.packetType.rawCustom", fallback: "Custom")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a REQUEST packet
          public static let request = L10n.tr("Tools", "tools.liveMap.packetType.request", fallback: "Request")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a RESPONSE packet
          public static let response = L10n.tr("Tools", "tools.liveMap.packetType.response", fallback: "Response")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a trace packet
          public static let trace = L10n.tr("Tools", "tools.liveMap.packetType.trace", fallback: "Trace")
          /// Location: LiveMapPacketStyle.swift - Friendly name for a packet whose type is not defined
          public static let unknown = L10n.tr("Tools", "tools.liveMap.packetType.unknown", fallback: "Unknown")
        }
        public enum Replay {
          /// Location: LiveMapTimeline.swift - Label on a compressed idle gap in the timeline ruler; %@ is its duration
          public static func gap(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.liveMap.replay.gap", String(describing: p1), fallback: "%@ idle")
          }
          /// Location: LiveMapSummary.swift - Replay speed menu; %lld is the multiplier
          public static func speed(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.replay.speed", p1, fallback: "%lld×")
          }
        }
        public enum Status {
          /// Location: LiveMapSummary.swift - Status line; %lld is the number of packets heard in the last 5 minutes
          public static func listening(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.status.listening", p1, fallback: "Listening · %lld packets in 5 min")
          }
          /// Location: LiveMapSummary.swift - Status line with no radio connected
          public static let notConnected = L10n.tr("Tools", "tools.liveMap.status.notConnected", fallback: "Not connected")
          /// Location: LiveMapSummary.swift - Status line while paused; %lld is the number of packets held
          public static func paused(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.liveMap.status.paused", p1, fallback: "Paused · %lld held")
          }
        }
      }
      public enum NodeDiscovery {
        /// Location: NodeDiscoveryView.swift - Error alert title
        public static let errorTitle = L10n.tr("Tools", "tools.nodeDiscovery.errorTitle", fallback: "Scan Failed")
        /// Location: NodeDiscoveryView.swift - Empty state when the repeater filter hides zero-interval nodes
        public static let hiddenRepeatersNote = L10n.tr("Tools", "tools.nodeDiscovery.hiddenRepeatersNote", fallback: "Repeaters with both advert intervals set to 0 don't respond to the discovery ping.")
        /// Location: NodeDiscoveryView.swift - No results empty state title
        public static func noResults(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.noResults", String(describing: p1), fallback: "No %@ Found")
        }
        /// Location: NodeDiscoveryView.swift - No results empty state description
        public static func noResultsDescription(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.noResultsDescription", String(describing: p1), fallback: "No %@ responded to the discovery ping. Try again or move closer to the mesh.")
        }
        /// Location: NodeDiscoveryView.swift - Disconnected state description
        public static func notConnectedDescription(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.notConnectedDescription", String(describing: p1), fallback: "Connect to a mesh radio to discover %@.")
        }
        /// Location: NodeDiscoveryView.swift - Segment label
        public static let repeaters = L10n.tr("Tools", "tools.nodeDiscovery.repeaters", fallback: "Repeaters")
        /// Location: NodeDiscoveryRowView.swift - RSSI label
        public static func rssi(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.rssi", String(describing: p1), fallback: "RSSI %@ dBm")
        }
        /// Location: NodeDiscoveryView.swift - Scan button label (idle)
        public static func scanButton(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.scanButton", String(describing: p1), fallback: "Scan for %@")
        }
        /// Location: NodeDiscoveryView.swift - Initial empty state title
        public static func scanPrompt(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.scanPrompt", String(describing: p1), fallback: "Scan for %@")
        }
        /// Location: NodeDiscoveryView.swift - Initial empty state description
        public static func scanPromptDescription(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.scanPromptDescription", String(describing: p1), fallback: "Tap the button below to discover nearby %@.")
        }
        /// Location: NodeDiscoveryView.swift - Segment label
        public static let sensors = L10n.tr("Tools", "tools.nodeDiscovery.sensors", fallback: "Sensors")
        /// Location: NodeDiscoveryRowView.swift - SNR label (local receive)
        public static func snrDown(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.snrDown", String(describing: p1), fallback: "↓ %@ dB")
        }
        /// Location: NodeDiscoveryRowView.swift - SNR label (remote receive)
        public static func snrUp(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.nodeDiscovery.snrUp", String(describing: p1), fallback: "↑ %@ dB")
        }
        /// Location: NodeDiscoveryView.swift - Sort menu accessibility label
        public static let sortMenu = L10n.tr("Tools", "tools.nodeDiscovery.sortMenu", fallback: "Sort nodes")
        /// Location: NodeDiscoveryView.swift - Sort menu accessibility hint
        public static let sortMenuHint = L10n.tr("Tools", "tools.nodeDiscovery.sortMenuHint", fallback: "Changes the sort order of discovered nodes")
        /// Location: NodeDiscoveryView.swift - Sort option
        public static let sortName = L10n.tr("Tools", "tools.nodeDiscovery.sortName", fallback: "Name")
        /// Location: NodeDiscoveryView.swift - Sort option
        public static let sortSignal = L10n.tr("Tools", "tools.nodeDiscovery.sortSignal", fallback: "Signal Strength")
        /// Location: NodeDiscoveryView.swift - Scan button label (scanning)
        public static let stopButton = L10n.tr("Tools", "tools.nodeDiscovery.stopButton", fallback: "Stop Scanning")
        /// Location: NodeDiscoveryRowView.swift - Node type: repeater
        public static let typeRepeater = L10n.tr("Tools", "tools.nodeDiscovery.typeRepeater", fallback: "Repeater")
        /// Location: NodeDiscoveryRowView.swift - Node type: sensor
        public static let typeSensor = L10n.tr("Tools", "tools.nodeDiscovery.typeSensor", fallback: "Sensor")
        /// Location: NodeDiscoveryRowView.swift - Unknown node name fallback
        public static let unknownNode = L10n.tr("Tools", "tools.nodeDiscovery.unknownNode", fallback: "Unknown")
      }
      public enum NoiseFloor {
        /// Location: NoiseFloorView.swift - Average label
        public static let average = L10n.tr("Tools", "tools.noiseFloor.average", fallback: "Average")
        /// Location: NoiseFloorView.swift - Chart accessibility, %lld readings, %lld min, %lld max, %lld avg, %@ trend
        public static func chartAccessibility(_ p1: Int, _ p2: Int, _ p3: Int, _ p4: Int, _ p5: Any) -> String {
          return L10n.tr("Tools", "tools.noiseFloor.chartAccessibility", p1, p2, p3, p4, String(describing: p5), fallback: "Noise floor history: %lld readings, minimum %lld dBm, maximum %lld dBm, average %lld dBm, trend %@")
        }
        /// Location: NoiseFloorView.swift - Chart accessibility when empty
        public static let chartAccessibilityEmpty = L10n.tr("Tools", "tools.noiseFloor.chartAccessibilityEmpty", fallback: "Noise floor history chart, no data")
        /// Location: NoiseFloorView.swift - Collecting data title
        public static let collectingData = L10n.tr("Tools", "tools.noiseFloor.collectingData", fallback: "Collecting Data...")
        /// Location: NoiseFloorView.swift - Collecting data description
        public static let collectingDataDescription = L10n.tr("Tools", "tools.noiseFloor.collectingDataDescription", fallback: "Noise floor readings will appear as they are collected.")
        /// Location: NoiseFloorView.swift - Unit label for decibels
        public static let db = L10n.tr("Tools", "tools.noiseFloor.dB", fallback: "dB")
        /// Location: NoiseFloorView.swift - Unit label
        public static let dBm = L10n.tr("Tools", "tools.noiseFloor.dBm", fallback: "dBm")
        /// Location: NoiseFloorView.swift - Last RSSI label
        public static let lastRssi = L10n.tr("Tools", "tools.noiseFloor.lastRssi", fallback: "Last RSSI")
        /// Location: NoiseFloorView.swift - Last SNR label
        public static let lastSnr = L10n.tr("Tools", "tools.noiseFloor.lastSnr", fallback: "Last SNR")
        /// Location: NoiseFloorView.swift - Maximum label
        public static let maximum = L10n.tr("Tools", "tools.noiseFloor.maximum", fallback: "Maximum")
        /// Location: NoiseFloorView.swift - Minimum label
        public static let minimum = L10n.tr("Tools", "tools.noiseFloor.minimum", fallback: "Minimum")
        /// Location: NoiseFloorView.swift - No reading accessibility
        public static let noReading = L10n.tr("Tools", "tools.noiseFloor.noReading", fallback: "No reading available")
        /// Location: NoiseFloorView.swift - Disconnected state description
        public static let notConnectedDescription = L10n.tr("Tools", "tools.noiseFloor.notConnectedDescription", fallback: "Connect to a mesh radio to measure noise floor.")
        /// Location: NoiseFloorView.swift - Statistics section title
        public static let statistics = L10n.tr("Tools", "tools.noiseFloor.statistics", fallback: "Statistics")
        /// Location: NoiseFloorView.swift - Trend: decreasing
        public static let trendDecreasing = L10n.tr("Tools", "tools.noiseFloor.trendDecreasing", fallback: "decreasing")
        /// Location: NoiseFloorView.swift - Trend: increasing
        public static let trendIncreasing = L10n.tr("Tools", "tools.noiseFloor.trendIncreasing", fallback: "increasing")
        /// Location: NoiseFloorView.swift - Trend: stable
        public static let trendStable = L10n.tr("Tools", "tools.noiseFloor.trendStable", fallback: "stable")
        public enum Error {
          /// Location: NoiseFloorViewModel.swift - Error: device disconnected
          public static let disconnected = L10n.tr("Tools", "tools.noiseFloor.error.disconnected", fallback: "Device disconnected")
          /// Location: NoiseFloorViewModel.swift - Error: unable to read stats
          public static let unableToRead = L10n.tr("Tools", "tools.noiseFloor.error.unableToRead", fallback: "Unable to read radio stats")
        }
        public enum Quality {
          /// Location: NoiseFloorViewModel.swift - Signal quality: excellent
          public static let excellent = L10n.tr("Tools", "tools.noiseFloor.quality.excellent", fallback: "Excellent")
          /// Location: NoiseFloorViewModel.swift - Signal quality: fair
          public static let fair = L10n.tr("Tools", "tools.noiseFloor.quality.fair", fallback: "Fair")
          /// Location: NoiseFloorViewModel.swift - Signal quality: good
          public static let good = L10n.tr("Tools", "tools.noiseFloor.quality.good", fallback: "Good")
          /// Location: NoiseFloorViewModel.swift - Signal quality: poor
          public static let poor = L10n.tr("Tools", "tools.noiseFloor.quality.poor", fallback: "Poor")
          /// Location: NoiseFloorViewModel.swift - Signal quality: unknown
          public static let unknown = L10n.tr("Tools", "tools.noiseFloor.quality.unknown", fallback: "Unknown")
        }
      }
      public enum RxLog {
        /// Location: RxLogView.swift - Bytes suffix for size display
        public static let bytes = L10n.tr("Tools", "tools.rxLog.bytes", fallback: "bytes")
        /// Location: RxLogView.swift - Channel hash label
        public static let channelHashLabel = L10n.tr("Tools", "tools.rxLog.channelHashLabel", fallback: "Channel Hash")
        /// Location: RxLogStatusBar.swift - Button that resets all filters
        public static let clearFilters = L10n.tr("Tools", "tools.rxLog.clearFilters", fallback: "Clear Filters")
        /// Location: RxLogView.swift - Copy button
        public static let copy = L10n.tr("Tools", "tools.rxLog.copy", fallback: "Copy")
        /// Location: RxLogRowView.swift - Context menu action to copy the packet hash
        public static let copyHash = L10n.tr("Tools", "tools.rxLog.copyHash", fallback: "Copy Hash")
        /// Location: RxLogRowView.swift - Context menu action to copy the raw payload hex
        public static let copyRawPayload = L10n.tr("Tools", "tools.rxLog.copyRawPayload", fallback: "Copy Raw Payload")
        /// Location: RxLogView.swift - Filter menu section header
        public static let decryptStatus = L10n.tr("Tools", "tools.rxLog.decryptStatus", fallback: "Decrypt Status")
        /// Location: RxLogView.swift - Delete confirmation button
        public static let delete = L10n.tr("Tools", "tools.rxLog.delete", fallback: "Delete")
        /// Location: RxLogView.swift - Delete confirmation dialog title
        public static let deleteConfirmation = L10n.tr("Tools", "tools.rxLog.deleteConfirmation", fallback: "Delete all logs?")
        /// Location: RxLogView.swift - Delete logs button
        public static let deleteLogs = L10n.tr("Tools", "tools.rxLog.deleteLogs", fallback: "Delete Logs")
        /// Location: RxLogView.swift - Direct route label
        public static let direct = L10n.tr("Tools", "tools.rxLog.direct", fallback: "Direct")
        /// Location: RxLogView.swift - Filter button label
        public static let filter = L10n.tr("Tools", "tools.rxLog.filter", fallback: "Filter")
        /// Location: RxLogEntryDetailView.swift - Flood route label
        public static let flood = L10n.tr("Tools", "tools.rxLog.flood", fallback: "Flood")
        /// Location: RxLogView.swift - Group duplicates toggle
        public static let groupDuplicates = L10n.tr("Tools", "tools.rxLog.groupDuplicates", fallback: "Group Duplicates")
        /// Location: RxLogView.swift - Hash label
        public static let hashLabel = L10n.tr("Tools", "tools.rxLog.hashLabel", fallback: "Hash")
        /// Location: RxLogRowView.swift - Context menu action to hide a packet type, %@ is the type name
        public static func hideType(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.rxLog.hideType", String(describing: p1), fallback: "Hide %@")
        }
        /// Location: RxLogView.swift - Path detail for multiple hops
        public static let hopPlural = L10n.tr("Tools", "tools.rxLog.hopPlural", fallback: "hops")
        /// Location: RxLogView.swift - Path detail for single hop
        public static let hopSingular = L10n.tr("Tools", "tools.rxLog.hopSingular", fallback: "hop")
        /// Location: RxLogView.swift - Empty state title when listening
        public static let listening = L10n.tr("Tools", "tools.rxLog.listening", fallback: "Listening...")
        /// Location: RxLogView.swift - Empty state description
        public static let listeningDescription = L10n.tr("Tools", "tools.rxLog.listeningDescription", fallback: "RF packets will appear here as they arrive.")
        /// Location: RxLogView.swift - Live status indicator
        public static let live = L10n.tr("Tools", "tools.rxLog.live", fallback: "Live")
        /// Location: RxLogView.swift - Overflow menu button label
        public static let more = L10n.tr("Tools", "tools.rxLog.more", fallback: "More")
        /// Location: RxLogStatusBar.swift - Count of packets held while paused, %lld is count
        public static func newPackets(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.rxLog.newPackets", p1, fallback: "%lld new")
        }
        /// Location: RxLogView.swift - Empty state title when filters hide every packet
        public static let noMatchingPackets = L10n.tr("Tools", "tools.rxLog.noMatchingPackets", fallback: "No Matching Packets")
        /// Location: RxLogView.swift - Empty state description when filters hide every packet
        public static let noMatchingPacketsDescription = L10n.tr("Tools", "tools.rxLog.noMatchingPacketsDescription", fallback: "No packets match the current filters.")
        /// Location: RxLogView.swift - Disconnected state title
        public static let notConnected = L10n.tr("Tools", "tools.rxLog.notConnected", fallback: "Not Connected")
        /// Location: RxLogView.swift - Disconnected state description
        public static let notConnectedDescription = L10n.tr("Tools", "tools.rxLog.notConnectedDescription", fallback: "Connect to a mesh radio to view RF packets.")
        /// Location: RxLogView.swift - Offline status indicator
        public static let offline = L10n.tr("Tools", "tools.rxLog.offline", fallback: "Offline")
        /// Location: RxLogEntryDetailView.swift - Packet detail title
        public static let packetDetails = L10n.tr("Tools", "tools.rxLog.packetDetails", fallback: "Packet Details")
        /// Location: RxLogView.swift - Packet count in header, %lld is count
        public static func packetsCount(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.rxLog.packetsCount", p1, fallback: "%lld packets")
        }
        /// Location: RxLogEntryDetailView.swift - Packet detail section header
        public static let packetSection = L10n.tr("Tools", "tools.rxLog.packetSection", fallback: "Packet")
        /// Location: RxLogStatusBar.swift - Packet count when filters hide some packets, %1$lld is shown, %2$lld is total
        public static func packetsFilteredCount(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Tools", "tools.rxLog.packetsFilteredCount", p1, p2, fallback: "%1$lld of %2$lld packets")
        }
        /// Location: RxLogView.swift - Filter menu section header for packet types
        public static let packetType = L10n.tr("Tools", "tools.rxLog.packetType", fallback: "Packet Type")
        /// Location: RxLogEntryDetailView.swift - Packet detail section header
        public static let pathSection = L10n.tr("Tools", "tools.rxLog.pathSection", fallback: "Path")
        /// Location: RxLogRowView - Label for local device in path display
        public static let pathYou = L10n.tr("Tools", "tools.rxLog.pathYou", fallback: "You")
        /// Location: RxLogStatusBar.swift - Paused status indicator
        public static let paused = L10n.tr("Tools", "tools.rxLog.paused", fallback: "Paused")
        /// Location: RxLogStatusBar.swift - Accessibility hint when live
        public static let pauseHint = L10n.tr("Tools", "tools.rxLog.pauseHint", fallback: "Pauses live updates")
        /// Location: RxLogView.swift - Raw payload section title
        public static let rawPayload = L10n.tr("Tools", "tools.rxLog.rawPayload", fallback: "Raw Payload")
        /// Location: RxLogView.swift - Duplicate count accessibility label, %lld is count
        public static func receivedTimes(_ p1: Int) -> String {
          return L10n.tr("Tools", "tools.rxLog.receivedTimes", p1, fallback: "Received %lld times")
        }
        /// Location: RxLogView.swift - Region label
        public static let regionLabel = L10n.tr("Tools", "tools.rxLog.regionLabel", fallback: "Region")
        /// Location: RxLogView.swift - Unresolved region value
        public static let regionUnresolved = L10n.tr("Tools", "tools.rxLog.regionUnresolved", fallback: "Unknown")
        /// Location: RxLogView.swift - Unscoped region value
        public static let regionUnscoped = L10n.tr("Tools", "tools.rxLog.regionUnscoped", fallback: "Unscoped")
        /// Location: RxLogStatusBar.swift - Accessibility hint when paused
        public static let resumeHint = L10n.tr("Tools", "tools.rxLog.resumeHint", fallback: "Shows new packets and scrolls to the top")
        /// Location: RxLogEntryDetailView.swift - Route label
        public static let routeLabel = L10n.tr("Tools", "tools.rxLog.routeLabel", fallback: "Route Type")
        /// Location: RxLogView.swift - Filter menu section header
        public static let routeType = L10n.tr("Tools", "tools.rxLog.routeType", fallback: "Route Type")
        /// Location: RxLogView.swift - Search field prompt
        public static let searchPrompt = L10n.tr("Tools", "tools.rxLog.searchPrompt", fallback: "Text, channel, node, or hash")
        /// Location: RxLogView.swift - Signal strength accessibility label, %@ is quality
        public static func signalStrength(_ p1: Any) -> String {
          return L10n.tr("Tools", "tools.rxLog.signalStrength", String(describing: p1), fallback: "Signal strength: %@")
        }
        /// Location: RxLogView.swift - Size label
        public static let sizeLabel = L10n.tr("Tools", "tools.rxLog.sizeLabel", fallback: "Size")
        /// Location: RxLogEntryPathSection.swift - Section header for repeaters that have not yet relayed a direct packet
        public static let stillToRelay = L10n.tr("Tools", "tools.rxLog.stillToRelay", fallback: "Still to Relay")
        /// Location: RxLogEntryDetailView.swift - Payload version label
        public static let versionLabel = L10n.tr("Tools", "tools.rxLog.versionLabel", fallback: "Version")
        public enum DecryptStatus {
          /// Location: DecryptStatus+Display.swift - Decrypt status: decrypted successfully
          public static let decrypted = L10n.tr("Tools", "tools.rxLog.decryptStatus.decrypted", fallback: "Decrypted")
          /// Location: DecryptStatus+Display.swift - Decrypt status: AES decryption failed
          public static let decryptFailed = L10n.tr("Tools", "tools.rxLog.decryptStatus.decryptFailed", fallback: "Decrypt Failed")
          /// Location: DecryptStatus+Display.swift - Decrypt status: key found, decryption pending
          public static let hasKey = L10n.tr("Tools", "tools.rxLog.decryptStatus.hasKey", fallback: "Has Key")
          /// Location: DecryptStatus+Display.swift - Decrypt status: HMAC validation failed
          public static let hmacFailed = L10n.tr("Tools", "tools.rxLog.decryptStatus.hmacFailed", fallback: "HMAC Failed")
          /// Location: DecryptStatus+Display.swift - Decrypt status: missing direct message key
          public static let noDmKey = L10n.tr("Tools", "tools.rxLog.decryptStatus.noDmKey", fallback: "No DM Key")
          /// Location: DecryptStatus+Display.swift - Decrypt status: no stored channel key matches
          public static let noKey = L10n.tr("Tools", "tools.rxLog.decryptStatus.noKey", fallback: "No Key")
          /// Location: DecryptStatus+Display.swift - Decrypt status: not a decryptable packet
          public static let notApplicable = L10n.tr("Tools", "tools.rxLog.decryptStatus.notApplicable", fallback: "N/A")
        }
        public enum Filter {
          /// Location: RxLogViewModel.swift - Route filter: all
          public static let all = L10n.tr("Tools", "tools.rxLog.filter.all", fallback: "All")
          /// Location: RxLogViewModel.swift - Decrypt filter: decrypted
          public static let decrypted = L10n.tr("Tools", "tools.rxLog.filter.decrypted", fallback: "Decrypted")
          /// Location: RxLogViewModel.swift - Route filter: direct only
          public static let directOnly = L10n.tr("Tools", "tools.rxLog.filter.directOnly", fallback: "Direct Only")
          /// Location: RxLogViewModel.swift - Decrypt filter: failed
          public static let failed = L10n.tr("Tools", "tools.rxLog.filter.failed", fallback: "Failed")
          /// Location: RxLogViewModel.swift - Route filter: flood only
          public static let floodOnly = L10n.tr("Tools", "tools.rxLog.filter.floodOnly", fallback: "Flood Only")
        }
      }
      public enum SavedPaths {
        /// Location: SavedPathsViewModel.swift - Error deleting a saved path
        public static let deleteFailed = L10n.tr("Tools", "tools.savedPaths.deleteFailed", fallback: "Failed to delete path.")
        /// Location: SavedPathsViewModel.swift - Error loading saved paths
        public static let loadFailed = L10n.tr("Tools", "tools.savedPaths.loadFailed", fallback: "Failed to load saved paths.")
        /// Location: SavedPathsViewModel.swift - Error renaming a saved path
        public static let renameFailed = L10n.tr("Tools", "tools.savedPaths.renameFailed", fallback: "Failed to rename path.")
      }
      public enum SignalMapper {
        /// Location: SignalMapperCoverageView.swift - Explains that frequently-visited areas are excluded from the map
        public static let anchorNote = L10n.tr("Tools", "tools.signalMapper.anchorNote", fallback: "Places where you spend a lot of time are deliberately left off the map.")
        /// Location: SignalMapperCoverageView.swift - Explains what capture does, under the toggle
        public static let captureExplainer = L10n.tr("Tools", "tools.signalMapper.captureExplainer", fallback: "Runs only while the app is open, and never transmits anything on the mesh. It maps the traffic your radio was going to handle anyway.")
        /// Location: SignalMapperCoverageView.swift - Toggle switching passive coverage capture on and off
        public static let captureToggle = L10n.tr("Tools", "tools.signalMapper.captureToggle", fallback: "Capture coverage while using the app")
        /// Location: SignalMapperCoverageView.swift - Map control that frames every captured cell
        public static let centerOnCoverage = L10n.tr("Tools", "tools.signalMapper.centerOnCoverage", fallback: "Center on Coverage")
        /// Location: SignalMapperCoverageView.swift - Empty state title before anything has been captured
        public static let empty = L10n.tr("Tools", "tools.signalMapper.empty", fallback: "No Coverage Captured Yet")
        /// Location: SignalMapperCoverageView.swift - Empty state description explaining how to start capturing
        public static let emptyDescription = L10n.tr("Tools", "tools.signalMapper.emptyDescription", fallback: "Turn on capture below, then carry the app with you. Packets your radio hears, echoes of your own messages coming back off repeaters, and delivery receipts all get mapped to the hexagon you were standing in.")
        /// Location: SignalMapperCoverageView.swift - Toolbar menu holding the tool's options
        public static let options = L10n.tr("Tools", "tools.signalMapper.options", fallback: "Options")
        /// Location: SignalMapperCoverageView.swift - Privacy note under the capture toggle
        public static let privacyNote = L10n.tr("Tools", "tools.signalMapper.privacyNote", fallback: "Everything stays on this device. Your exact position is never stored — only the hexagon you were in. Nothing is ever uploaded without asking you first.")
        public enum Card {
          /// Location: SignalMapperCellCard.swift - Card scope covering everything recorded
          public static let allTime = L10n.tr("Tools", "tools.signalMapper.card.allTime", fallback: "All time")
          /// Location: SignalMapperCellCard.swift - Accessibility label on the header readout for the strongest link in this hexagon
          public static let bestLink = L10n.tr("Tools", "tools.signalMapper.card.bestLink", fallback: "Best link here")
          /// Location: SignalMapperCellCard.swift - Accessibility label on the chevron that returns the repeater list to three rows
          public static let collapse = L10n.tr("Tools", "tools.signalMapper.card.collapse", fallback: "Show fewer repeaters")
          /// Location: SignalMapperCellCard.swift - VoiceOver; %lld is decibels we hear them at
          public static func downlinkAccessibility(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.downlinkAccessibility", p1, fallback: "you hear them at %lld decibels")
          }
          /// Location: SignalMapperCellCard.swift - Accessibility label on the chevron that grows the repeater list
          public static let expand = L10n.tr("Tools", "tools.signalMapper.card.expand", fallback: "Show more repeaters")
          /// Location: SignalMapperCellCard.swift - Shown when GPS quality is refusing to place anything
          public static let fixesRejected = L10n.tr("Tools", "tools.signalMapper.card.fixesRejected", fallback: "GPS too poor to place anything here")
          /// Location: SignalMapperCellCard.swift - Packets heard in this hexagon; %lld is the count
          public static func heardCount(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.heardCount", p1, fallback: "%lld heard")
          }
          /// Location: SignalMapperCellCard.swift - A repeater echoed your packet, proving it heard you without a number
          public static let heardYou = L10n.tr("Tools", "tools.signalMapper.card.heardYou", fallback: "heard you")
          /// Location: SignalMapperCellCard.swift - A repeater reported the SNR it received you at; %@ is decibels
          public static func hearsYou(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.hearsYou", String(describing: p1), fallback: "hears you %@ dB")
          }
          /// Location: SignalMapperCellCard.swift - Age of the most recent evidence; %@ is a duration
          public static func lastHeardAgo(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.lastHeardAgo", String(describing: p1), fallback: "last %@ ago")
          }
          /// Location: SignalMapperCellCard.swift - Header when the card follows the rider's current hexagon
          public static let myCell = L10n.tr("Tools", "tools.signalMapper.card.myCell", fallback: "My Cell")
          /// Location: SignalMapperCellCard.swift - Repeater listed from a reply or an echo that our radio has never measured
          public static let noDirectReading = L10n.tr("Tools", "tools.signalMapper.card.noDirectReading", fallback: "not heard directly here")
          /// Location: SignalMapperCellCard.swift - Shown when there is no GPS fix at all yet
          public static let noFixYet = L10n.tr("Tools", "tools.signalMapper.card.noFixYet", fallback: "No GPS fix yet, so nothing can be placed")
          /// Location: SignalMapperCellCard.swift - Shown when packets were heard here but none credit a repeater; %lld packets heard
          public static func noneAttributable(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.noneAttributable", p1, fallback: "%lld heard, none from a repeater we can name")
          }
          /// Location: SignalMapperCellCard.swift - Header when probes from this hexagon were never answered
          public static let noResponse = L10n.tr("Tools", "tools.signalMapper.card.noResponse", fallback: "No Response")
          /// Location: SignalMapperCellCard.swift - Subtitle of the no-response header
          public static let noResponseDetail = L10n.tr("Tools", "tools.signalMapper.card.noResponseDetail", fallback: "Probe sent, no response")
          /// Location: SignalMapperCellCard.swift - Shown when the ride has heard nothing in this hexagon
          public static let nothingThisRide = L10n.tr("Tools", "tools.signalMapper.card.nothingThisRide", fallback: "Nothing heard here this ride")
          /// Location: SignalMapperCellCard.swift - Shown when the ride has captured nothing anywhere yet
          public static let nothingYet = L10n.tr("Tools", "tools.signalMapper.card.nothingYet", fallback: "Nothing captured yet this ride")
          /// Location: SignalMapperCellCard.swift - Uplink readings repeaters reported for you here; %lld is the count
          public static func readingsOfYou(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.readingsOfYou", p1, fallback: "%lld readings of you")
          }
          /// Location: SignalMapperCellCard.swift - Accessibility hint for a repeater row
          public static let rowHint = L10n.tr("Tools", "tools.signalMapper.card.rowHint", fallback: "Opens every observation of this repeater in this hexagon")
          /// Location: SignalMapperCellCard.swift - Downlink readings for one repeater; %1$@ latest, %2$@ best, %3$@ average
          public static func rxLine(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.rxLine", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@ now · %2$@ best · %3$@ avg")
          }
          /// Location: SignalMapperCellCard.swift - Card scope limited to the open ride
          public static let thisRide = L10n.tr("Tools", "tools.signalMapper.card.thisRide", fallback: "This ride")
          /// Location: SignalMapperCellCard.swift - Uplink readings one repeater reported; %1$@ latest, %2$@ best, %3$@ average
          public static func txLine(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.card.txLine", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "hears you %1$@ now · %2$@ best · %3$@ avg")
          }
        }
        public enum Delete {
          /// Location: SignalMapperCoverageView.swift - Menu item that deletes every captured cell
          public static let action = L10n.tr("Tools", "tools.signalMapper.delete.action", fallback: "Delete Captured Coverage")
          /// Location: SignalMapperCoverageView.swift - Confirmation alert body before deleting captured cells
          public static let message = L10n.tr("Tools", "tools.signalMapper.delete.message", fallback: "Removes every hexagon and every observation captured on this device, including the rows you could export. This cannot be undone.")
          /// Location: SignalMapperCoverageView.swift - Confirmation alert title before deleting captured cells
          public static let title = L10n.tr("Tools", "tools.signalMapper.delete.title", fallback: "Delete Captured Coverage?")
        }
        public enum Detail {
          /// Location: SignalMapperRepeaterDetailView.swift - Total row count when the list is capped; %lld is the total
          public static func allRows(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.detail.allRows", p1, fallback: "All %lld …")
          }
          /// Location: SignalMapperCellDetailSheet.swift - Accessibility label marking a repeater name as a best guess
          public static let ambiguousName = L10n.tr("Tools", "tools.signalMapper.detail.ambiguousName", fallback: "More than one node answers to this hash")
          /// Location: SignalMapperRepeaterDetailView.swift - How many hops a packet had taken; %lld is the count
          public static func hops(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.detail.hops", p1, fallback: "%lld hops")
          }
          /// Location: SignalMapperRepeaterDetailView.swift - Repeater subtitle; %1$lld packets heard directly, %2$@ the first date
          public static func inThisHexagon(_ p1: Int, _ p2: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.detail.inThisHexagon", p1, String(describing: p2), fallback: "In this hexagon · %1$lld heard directly · since %2$@")
          }
          /// Location: SignalMapperRepeaterDetailView.swift - Chart key for the uplink series
          public static let itHearsYou = L10n.tr("Tools", "tools.signalMapper.detail.itHearsYou", fallback: "↑ it hears you")
          /// Location: SignalMapperCellDetailSheet.swift - Value when probes went out and nothing ever answered
          public static let neverHeardBack = L10n.tr("Tools", "tools.signalMapper.detail.neverHeardBack", fallback: "Never heard back")
          /// Location: SignalMapperCellDetailSheet.swift - Shown for a cell proved only by delivery receipts
          public static let noPacketsHeard = L10n.tr("Tools", "tools.signalMapper.detail.noPacketsHeard", fallback: "No packets heard")
          /// Location: SignalMapperRepeaterDetailView.swift - Section header above the raw rows
          public static let observationsHere = L10n.tr("Tools", "tools.signalMapper.detail.observationsHere", fallback: "Observations here")
          /// Location: SignalMapperRepeaterDetailView.swift - Chart key for the downlink series
          public static let youHearIt = L10n.tr("Tools", "tools.signalMapper.detail.youHearIt", fallback: "↓ you hear it")
          public enum Kind {
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a received advert
            public static let advert = L10n.tr("Tools", "tools.signalMapper.detail.kind.advert", fallback: "advert")
            /// Location: SignalMapperDataView.swift - Row kind: a periodic position marker
            public static let breadcrumb = L10n.tr("Tools", "tools.signalMapper.detail.kind.breadcrumb", fallback: "breadcrumb")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a message confirmed delivered
            public static let delivered = L10n.tr("Tools", "tools.signalMapper.detail.kind.delivered", fallback: "delivered")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a direct-routed packet
            public static let direct = L10n.tr("Tools", "tools.signalMapper.detail.kind.direct", fallback: "direct")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a reply to a discover probe
            public static let discoverReply = L10n.tr("Tools", "tools.signalMapper.detail.kind.discoverReply", fallback: "discover reply")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: one of your own packets heard being rebroadcast
            public static let echo = L10n.tr("Tools", "tools.signalMapper.detail.kind.echo", fallback: "echo of your message")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a flood-routed packet
            public static let flood = L10n.tr("Tools", "tools.signalMapper.detail.kind.flood", fallback: "flood")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a received packet of unknown route
            public static let heard = L10n.tr("Tools", "tools.signalMapper.detail.kind.heard", fallback: "heard")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: an observer's sighting of one of your packets
            public static let observer = L10n.tr("Tools", "tools.signalMapper.detail.kind.observer", fallback: "observer heard you")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a probe nothing answered
            public static let probeLost = L10n.tr("Tools", "tools.signalMapper.detail.kind.probeLost", fallback: "no reply")
            /// Location: SignalMapperDataView.swift - Row kind: a repeater answered a probe (trace or discover)
            public static let probeReply = L10n.tr("Tools", "tools.signalMapper.detail.kind.probeReply", fallback: "probe reply")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a probe this radio transmitted
            public static let probeSent = L10n.tr("Tools", "tools.signalMapper.detail.kind.probeSent", fallback: "probe sent")
            /// Location: SignalMapperDataView.swift - Row kind: the link to the radio went down or came back
            public static let radioLink = L10n.tr("Tools", "tools.signalMapper.detail.kind.radioLink", fallback: "radio link")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: one of your own transmissions
            public static let sent = L10n.tr("Tools", "tools.signalMapper.detail.kind.sent", fallback: "you sent")
            /// Location: SignalMapperRepeaterDetailView.swift - Row kind: a reply to a trace probe
            public static let traceReply = L10n.tr("Tools", "tools.signalMapper.detail.kind.traceReply", fallback: "trace reply")
          }
        }
        public enum Focus {
          /// Location: SignalMapperFocusPickerView.swift - Confirm button applying the lock-on selection
          public static let apply = L10n.tr("Tools", "tools.signalMapper.focus.apply", fallback: "Lock On")
          /// Location: SignalMapperFocusPickerView.swift - Empty state when no repeater with a known key exists
          public static let empty = L10n.tr("Tools", "tools.signalMapper.focus.empty", fallback: "No repeaters with known keys yet. Ride a little — discover replies will find them.")
          /// Location: SignalMapperFocusPickerView.swift - Footer; %lld is the selection cap
          public static func footer(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.focus.footer", p1, fallback: "Pick up to %lld repeaters to track live. Everything else keeps logging in the background.")
          }
          /// Location: SignalMapperFocusPickerView.swift - Search field placeholder
          public static let search = L10n.tr("Tools", "tools.signalMapper.focus.search", fallback: "Search repeaters")
          /// Location: SignalMapperFocusPickerView.swift - Section: repeaters that answered during this survey
          public static let sectionHeard = L10n.tr("Tools", "tools.signalMapper.focus.sectionHeard", fallback: "Heard This Session")
          /// Location: SignalMapperFocusPickerView.swift - Section: repeaters with known positions, nearest first
          public static let sectionNearby = L10n.tr("Tools", "tools.signalMapper.focus.sectionNearby", fallback: "Nearby")
          /// Location: SignalMapperFocusPickerView.swift - Section: everything else
          public static let sectionOther = L10n.tr("Tools", "tools.signalMapper.focus.sectionOther", fallback: "Other Repeaters")
          /// Location: SignalMapperFocusPickerView.swift - Start the run with no lock-on selection
          public static let startWithout = L10n.tr("Tools", "tools.signalMapper.focus.startWithout", fallback: "Start Without Lock-On")
          /// Location: SignalMapperFocusBlocks.swift - Link state: we hear them, they are not answering
          public static let stateDownlinkOnly = L10n.tr("Tools", "tools.signalMapper.focus.stateDownlinkOnly", fallback: "Receiving only")
          /// Location: SignalMapperFocusBlocks.swift - Link state: replies flowing both ways
          public static let stateHeard = L10n.tr("Tools", "tools.signalMapper.focus.stateHeard", fallback: "Heard both ways")
          /// Location: SignalMapperFocusBlocks.swift - Link state: probes going unanswered
          public static let stateLost = L10n.tr("Tools", "tools.signalMapper.focus.stateLost", fallback: "Out of reach")
          /// Location: SignalMapperFocusBlocks.swift - Link state: nothing heard recently
          public static let stateUnknown = L10n.tr("Tools", "tools.signalMapper.focus.stateUnknown", fallback: "No signal yet")
          /// Location: SignalMapperFocusBlocks.swift - Removes one repeater from the lock-on set
          public static let unlock = L10n.tr("Tools", "tools.signalMapper.focus.unlock", fallback: "Unlock")
          /// Location: SignalMapperFocusBlocks.swift - Accessibility fragment; %lld is the uplink SNR in dB
          public static func uplinkAccessibility(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.focus.uplinkAccessibility", p1, fallback: "they hear you at %lld decibels")
          }
        }
        public enum Layer {
          /// Location: SignalMapperCoverageView.swift - Layer showing what the phone heard (downlink)
          public static let heard = L10n.tr("Tools", "tools.signalMapper.layer.heard", fallback: "I hear them")
          /// Location: SignalMapperCoverageView.swift - Layer showing what hears the phone (uplink)
          public static let reach = L10n.tr("Tools", "tools.signalMapper.layer.reach", fallback: "They hear me")
          /// Location: SignalMapperCoverageView.swift - Map layer picker title
          public static let title = L10n.tr("Tools", "tools.signalMapper.layer.title", fallback: "Map Layer")
        }
        public enum Legend {
          /// Location: SignalMapperCoverageView.swift - Legend totals for the whole map; %1$lld hexagons, %2$lld observations
          public static func allTime(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.legend.allTime", p1, p2, fallback: "All time · %1$lld hexagons · %2$lld observations")
          }
          /// Location: SignalMapperLegend.swift - Legend note explaining hexagon opacity
          public static let density = L10n.tr("Tools", "tools.signalMapper.legend.density", fallback: "Solid hexagons were observed more often than faint ones.")
          /// Location: SignalMapperLegend.swift - Legend row for cells where repeaters echoed you but reported no number
          public static let heardYou = L10n.tr("Tools", "tools.signalMapper.legend.heardYou", fallback: "heard you, no number")
          /// Location: SignalMapperLegend.swift - Legend row for probed-but-never-heard cells
          public static let noReach = L10n.tr("Tools", "tools.signalMapper.legend.noReach", fallback: "probed, nobody heard")
          /// Location: SignalMapperLegend.swift - Legend caption for the Reach layer's color scale
          public static let reachSignal = L10n.tr("Tools", "tools.signalMapper.legend.reachSignal", fallback: "Color is how well repeaters heard your transmissions from that hexagon.")
          /// Location: SignalMapperLegend.swift - Legend note explaining hexagon color
          public static let signal = L10n.tr("Tools", "tools.signalMapper.legend.signal", fallback: "Color is the average signal the mesh reached that hexagon with.")
          /// Location: SignalMapperCoverageView.swift - Legend totals for the open ride; %1$lld hexagons, %2$lld observations
          public static func thisRide(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.legend.thisRide", p1, p2, fallback: "This ride · %1$lld hexagons · %2$lld observations")
          }
          /// Location: SignalMapperLegend.swift - Legend title
          public static let title = L10n.tr("Tools", "tools.signalMapper.legend.title", fallback: "Legend")
        }
        public enum Precise {
          /// Location: SignalMapperCoverageView.swift - Alert button requesting temporary full accuracy
          public static let enable = L10n.tr("Tools", "tools.signalMapper.precise.enable", fallback: "Allow Precise Location")
          /// Location: SignalMapperCoverageView.swift - Alert body explaining why the ride would record nothing
          public static let message = L10n.tr("Tools", "tools.signalMapper.precise.message", fallback: "Without precise location, every sample fails the accuracy gate and the ride records nothing. Allow precise location for this session, or turn it on in Settings → Privacy → Location Services.")
          /// Location: SignalMapperCoverageView.swift - Alert button starting the ride regardless
          public static let startAnyway = L10n.tr("Tools", "tools.signalMapper.precise.startAnyway", fallback: "Start Anyway")
          /// Location: SignalMapperCoverageView.swift - Alert title when Precise Location is off before a ride
          public static let title = L10n.tr("Tools", "tools.signalMapper.precise.title", fallback: "Precise Location Is Off")
        }
        public enum Quality {
          /// Location: SignalQuality+Color.swift - Signal quality below the poor threshold
          public static let veryPoor = L10n.tr("Tools", "tools.signalMapper.quality.veryPoor", fallback: "Very Poor")
        }
        public enum Ride {
          /// Location: SignalMapperRideHUD.swift - Seconds since a focus repeater was last heard; %lld seconds
          public static func age(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.ride.age", p1, fallback: "%llds")
          }
          /// Location: SignalMapperRideHUD.swift - Expanded HUD row: hexagons probed this run
          public static let cells = L10n.tr("Tools", "tools.signalMapper.ride.cells", fallback: "Hexagons probed")
          /// Location: SignalMapperRunDetailSheet.swift - Sheet title
          public static let detailTitle = L10n.tr("Tools", "tools.signalMapper.ride.detailTitle", fallback: "Survey Details")
          /// Location: SignalMapperFocusBlocks.swift - Caption over the automatic repeater blocks when nothing is locked on
          public static let hearingNow = L10n.tr("Tools", "tools.signalMapper.ride.hearingNow", fallback: "Hearing now")
          /// Location: SignalMapperFocusBlocks.swift - Empty auto row before any repeater has replied
          public static let listening = L10n.tr("Tools", "tools.signalMapper.ride.listening", fallback: "Listening for repeaters…")
          /// Location: SignalMapperFocusBlocks.swift - Caption above the locked-on rows
          public static let lockedOn = L10n.tr("Tools", "tools.signalMapper.ride.lockedOn", fallback: "Locked On")
          /// Location: SignalMapperRideHUD.swift - Button opening the lock-on repeater picker
          public static let lockOn = L10n.tr("Tools", "tools.signalMapper.ride.lockOn", fallback: "Lock On Repeaters")
          /// Location: SignalMapperRideHUD.swift - Expanded HUD row: farthest reply distance for a focus repeater; %@ is its name
          public static func maxRange(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.ride.maxRange", String(describing: p1), fallback: "Max range · %@")
          }
          /// Location: SignalMapperRunDetailSheet.swift - Section header over per-repeater max reply distances
          public static let maxRangeHeader = L10n.tr("Tools", "tools.signalMapper.ride.maxRangeHeader", fallback: "Farthest Reply")
          /// Location: SignalMapperRideHUD.swift - Expanded HUD row: samples skipped for lack of a GPS fix (loud when Precise Location is off)
          public static let noFixDrops = L10n.tr("Tools", "tools.signalMapper.ride.noFixDrops", fallback: "Skipped: no usable fix")
          /// Location: SignalMapperRunDetailSheet.swift - Max-range value before any reply arrived
          public static let noReplyYet = L10n.tr("Tools", "tools.signalMapper.ride.noReplyYet", fallback: "No reply yet")
          /// Location: SignalMapperRideHUD.swift - Expanded HUD row: probes sent · replies · lost
          public static let probes = L10n.tr("Tools", "tools.signalMapper.ride.probes", fallback: "Probes · replies · lost")
          /// Location: SignalMapperRideHUD.swift - Banner while the BLE link to the radio is down mid-ride
          public static let radioDisconnected = L10n.tr("Tools", "tools.signalMapper.ride.radioDisconnected", fallback: "Radio disconnected — still recording position")
          /// Location: SignalMapperRunDetailSheet.swift - Raw ride-log rows recorded so far
          public static let rawSamples = L10n.tr("Tools", "tools.signalMapper.ride.rawSamples", fallback: "Raw samples")
        }
        public enum Strip {
          /// Location: SignalMapperLiveStrip.swift - Accessibility summary; %1$@ elapsed, %2$lld probes, %3$lld replies, %4$lld lost, %5$lld hexagons
          public static func accessibility(_ p1: Any, _ p2: Int, _ p3: Int, _ p4: Int, _ p5: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.strip.accessibility", String(describing: p1), p2, p3, p4, p5, fallback: "Surveying for %1$@. %2$lld probes, %3$lld replies, %4$lld lost, %5$lld hexagons.")
          }
          /// Location: SignalMapperLiveStrip.swift - Live counts; %1$lld probes, %2$lld replies, %3$lld lost
          public static func counts(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.strip.counts", p1, p2, p3, fallback: "%1$lld probes · %2$lld replies · %3$lld lost")
          }
          /// Location: SignalMapperLiveStrip.swift - Accessibility hint on the live strip (opens run details)
          public static let detailHint = L10n.tr("Tools", "tools.signalMapper.strip.detailHint", fallback: "Shows survey details")
          /// Location: SignalMapperLiveStrip.swift - Warning chip while GPS fixes exist but are too poor to place observations
          public static let fixRejected = L10n.tr("Tools", "tools.signalMapper.strip.fixRejected", fallback: "Fixes rejected")
          /// Location: SignalMapperLiveStrip.swift - Spoken explanation of the fix-rejected chip
          public static let fixRejectedHint = L10n.tr("Tools", "tools.signalMapper.strip.fixRejectedHint", fallback: "GPS accuracy is too poor to place what the radio is hearing")
          /// Location: SignalMapperLiveStrip.swift - Warning chip while GPS fixes are being rejected
          public static let noFix = L10n.tr("Tools", "tools.signalMapper.strip.noFix", fallback: "No fix")
          /// Location: SignalMapperLiveStrip.swift - Spoken value of the adaptive-power chip; %@ is the step label
          public static func power(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.signalMapper.strip.power", String(describing: p1), fallback: "Transmit power %@.")
          }
        }
        public enum Survey {
          /// Location: SignalMapperCoverageView.swift - Disabled start button while no radio is connected
          public static let connectToStart = L10n.tr("Tools", "tools.signalMapper.survey.connectToStart", fallback: "Connect to Start")
          /// Location: SignalMapperCoverageView.swift - Live session pill; %1$lld probes sent, %2$lld replies heard
          public static func hud(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Tools", "tools.signalMapper.survey.hud", p1, p2, fallback: "Surveying · %1$lld probes · %2$lld replies")
          }
          /// Location: SignalMapperCoverageView.swift - One-tap probe of the cell the user stands in
          public static let spotCheck = L10n.tr("Tools", "tools.signalMapper.survey.spotCheck", fallback: "Spot Check")
          /// Location: SignalMapperCoverageView.swift - Menu/button starting a manual survey session
          public static let start = L10n.tr("Tools", "tools.signalMapper.survey.start", fallback: "Start Survey")
          /// Location: SignalMapperCoverageView.swift - Menu/button ending the running survey session
          public static let stop = L10n.tr("Tools", "tools.signalMapper.survey.stop", fallback: "End Survey")
          public enum Summary {
            /// Location: SignalMapperSessionSummarySheet.swift - Row: how long the run lasted
            public static let duration = L10n.tr("Tools", "tools.signalMapper.survey.summary.duration", fallback: "Duration")
            /// Location: SignalMapperSessionSummarySheet.swift - Button generating the shareable ride log
            public static let export = L10n.tr("Tools", "tools.signalMapper.survey.summary.export", fallback: "Export Ride Log")
            /// Location: SignalMapperSessionSummarySheet.swift - Caption under the export button explaining the scrubbing
            public static let exportNote = L10n.tr("Tools", "tools.signalMapper.survey.summary.exportNote", fallback: "Shared files are scrubbed: positions coarsened, the first and last 500 m trimmed, repeater keys shortened. The full log stays on this device.")
            /// Location: SignalMapperSessionSummarySheet.swift - Hexagons the ride recorded rows in
            public static let hexagons = L10n.tr("Tools", "tools.signalMapper.survey.summary.hexagons", fallback: "Hexagons touched")
            /// Location: SignalMapperSessionSummarySheet.swift - Footer: results never leave the device
            public static let localNote = L10n.tr("Tools", "tools.signalMapper.survey.summary.localNote", fallback: "Survey results are stored on this device only.")
            /// Location: SignalMapperSessionSummarySheet.swift - Probes whose reply never arrived
            public static let noReply = L10n.tr("Tools", "tools.signalMapper.survey.summary.noReply", fallback: "Probes with no reply")
            /// Location: SignalMapperSessionSummarySheet.swift - Probe cycles the session transmitted
            public static let probes = L10n.tr("Tools", "tools.signalMapper.survey.summary.probes", fallback: "Probe cycles sent")
            /// Location: SignalMapperSessionSummarySheet.swift - Distinct repeaters heard directly on the ride
            public static let repeatersHeard = L10n.tr("Tools", "tools.signalMapper.survey.summary.repeatersHeard", fallback: "Repeaters heard directly")
            /// Location: SignalMapperSessionSummarySheet.swift - Trace and discover replies heard back
            public static let replies = L10n.tr("Tools", "tools.signalMapper.survey.summary.replies", fallback: "Replies heard")
            /// Location: SignalMapperSessionSummarySheet.swift - Share button once the export file is ready
            public static let share = L10n.tr("Tools", "tools.signalMapper.survey.summary.share", fallback: "Share Ride Log")
            /// Location: SignalMapperSessionSummarySheet.swift - Completion sheet title
            public static let title = L10n.tr("Tools", "tools.signalMapper.survey.summary.title", fallback: "Survey Complete")
          }
        }
        public enum Transmit {
          /// Location: SignalMapperTransmitSheet.swift - Picker label for the flood channel
          public static let channel = L10n.tr("Tools", "tools.signalMapper.transmit.channel", fallback: "Channel")
          /// Location: SignalMapperTransmitSheet.swift - Name given to the created survey channel
          public static let channelName = L10n.tr("Tools", "tools.signalMapper.transmit.channelName", fallback: "Survey")
          /// Location: SignalMapperTransmitSheet.swift - Creates a private channel for flood tests
          public static let createChannel = L10n.tr("Tools", "tools.signalMapper.transmit.createChannel", fallback: "Create Survey Channel")
          /// Location: SignalMapperTransmitSheet.swift - Sends one zero-hop discover broadcast
          public static let discover = L10n.tr("Tools", "tools.signalMapper.transmit.discover", fallback: "Send Discover")
          /// Location: SignalMapperTransmitBar.swift - Compact button on the ride HUD
          public static let discoverShort = L10n.tr("Tools", "tools.signalMapper.transmit.discoverShort", fallback: "Discover")
          /// Location: SignalMapperTransmitSheet.swift - Sends a real relayed message
          public static let flood = L10n.tr("Tools", "tools.signalMapper.transmit.flood", fallback: "Send Flood Message")
          /// Location: SignalMapperTransmitSheet.swift - Footer explaining the flood test
          public static let floodFooter = L10n.tr("Tools", "tools.signalMapper.transmit.floodFooter", fallback: "This one is relayed by the whole mesh — that is the point, because repeaters rebroadcasting your own packet is the only proof your signal got out. Pick a private channel nobody else uses, or make a survey channel: the message travels the mesh but is readable only by holders of that key, and it appears in that channel's conversation. The automatic survey never floods.")
          /// Location: SignalMapperTransmitSheet.swift - Flood footer when no survey is running
          public static let floodFooterIdle = L10n.tr("Tools", "tools.signalMapper.transmit.floodFooterIdle", fallback: "Relayed by the whole mesh, on the private channel you pick — choose one nobody else uses, or make a survey channel. The message appears in that channel's conversation. With no survey running the echoes are still captured, but nothing records which hexagon you sent from.")
          /// Location: SignalMapperTransmitSheet.swift - Section header for the flood test
          public static let floodHeader = L10n.tr("Tools", "tools.signalMapper.transmit.floodHeader", fallback: "Flood Test")
          /// Location: SignalMapperTransmitBar.swift - Compact button on the ride HUD
          public static let floodShort = L10n.tr("Tools", "tools.signalMapper.transmit.floodShort", fallback: "Flood")
          /// Location: SignalMapperTransmitSheet.swift - Body of the flood test message
          public static let floodText = L10n.tr("Tools", "tools.signalMapper.transmit.floodText", fallback: "signal survey")
          /// Location: SignalMapperTransmitSheet.swift - Footer when no survey is running
          public static let needsSurvey = L10n.tr("Tools", "tools.signalMapper.transmit.needsSurvey", fallback: "Start a survey first. Replies are recorded against the hexagon you send from, and without a run there is nothing to record them in.")
          /// Location: SignalMapperTransmitSheet.swift - Picker entry meaning no flood channel is chosen
          public static let noChannel = L10n.tr("Tools", "tools.signalMapper.transmit.noChannel", fallback: "None selected")
          /// Location: SignalMapperTransmitSheet.swift - Footer explaining what the probes do
          public static let probesFooter = L10n.tr("Tools", "tools.signalMapper.transmit.probesFooter", fallback: "A discover asks every repeater in direct range to answer. A trace goes to one repeater and comes back. Neither is relayed onward, so neither reaches anyone else's radio.")
          /// Location: SignalMapperTransmitSheet.swift - Section header for directed probes
          public static let probesHeader = L10n.tr("Tools", "tools.signalMapper.transmit.probesHeader", fallback: "Probes")
          /// Location: SignalMapperTransmitSheet.swift - A transmission was refused (no fix, no budget, no radio)
          public static let refused = L10n.tr("Tools", "tools.signalMapper.transmit.refused", fallback: "Not sent — no usable fix, no transmit budget left, or no radio")
          /// Location: SignalMapperTransmitSheet.swift - A transmission went out
          public static let sent = L10n.tr("Tools", "tools.signalMapper.transmit.sent", fallback: "Sent")
          /// Location: SignalMapperTransmitSheet.swift - Title of the manual transmission sheet
          public static let title = L10n.tr("Tools", "tools.signalMapper.transmit.title", fallback: "Transmit")
          /// Location: SignalMapperTransmitSheet.swift - Sends one directed trace
          public static let trace = L10n.tr("Tools", "tools.signalMapper.transmit.trace", fallback: "Send Trace")
          /// Location: SignalMapperTransmitBar.swift - Compact button on the ride HUD
          public static let traceShort = L10n.tr("Tools", "tools.signalMapper.transmit.traceShort", fallback: "Trace")
          /// Location: SignalMapperTransmitSheet.swift - Picker label for the trace destination
          public static let traceTarget = L10n.tr("Tools", "tools.signalMapper.transmit.traceTarget", fallback: "Repeater")
        }
      }
      public enum TrafficMap {
        /// Location: TrafficHeatmapView.swift - Map control that frames every mapped node
        public static let centerOnTraffic = L10n.tr("Tools", "tools.trafficMap.centerOnTraffic", fallback: "Center on Traffic")
        /// Location: TrafficHeatmapView.swift - Empty state title when the packet log is empty
        public static let noData = L10n.tr("Tools", "tools.trafficMap.noData", fallback: "No Traffic Yet")
        /// Location: TrafficHeatmapView.swift - Empty state description when the packet log is empty
        public static let noDataDescription = L10n.tr("Tools", "tools.trafficMap.noDataDescription", fallback: "Packets appear here as your radio hears them. Leave it listening for a while and come back.")
        /// Location: TrafficHeatmapView.swift - Empty state title when no relaying node has a known location
        public static let noPlacedNodes = L10n.tr("Tools", "tools.trafficMap.noPlacedNodes", fallback: "Nothing to Place")
        /// Location: TrafficHeatmapView.swift - Empty state description when no relaying node has a known location
        public static let noPlacedNodesDescription = L10n.tr("Tools", "tools.trafficMap.noPlacedNodesDescription", fallback: "Traffic was heard, but none of the repeaters that relayed it have a known location yet.")
        /// Location: TrafficHeatmapView.swift - Disconnected state title
        public static let notConnected = L10n.tr("Tools", "tools.trafficMap.notConnected", fallback: "Radio Required")
        /// Location: TrafficHeatmapView.swift - Disconnected state description
        public static let notConnectedDescription = L10n.tr("Tools", "tools.trafficMap.notConnectedDescription", fallback: "Connect a radio to map the traffic it has been hearing.")
        /// Location: TrafficHeatmapView.swift - Banner counting what the map is showing; %1$lld is nodes, %2$lld links, %3$lld packets
        public static func summary(_ p1: Int, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Tools", "tools.trafficMap.summary", p1, p2, p3, fallback: "%1$lld nodes · %2$lld links · %3$lld packets")
        }
        /// Location: TrafficHeatmapView.swift - Toolbar menu selecting how far back the map reaches
        public static let timeWindow = L10n.tr("Tools", "tools.trafficMap.timeWindow", fallback: "Time Window")
        public enum Callout {
          /// Location: TrafficNodeCallout.swift - Mean signal when this node was the last hop; %@ is the already-formatted decibel number
          public static func averageSignal(_ p1: Any) -> String {
            return L10n.tr("Tools", "tools.trafficMap.callout.averageSignal", String(describing: p1), fallback: "%@ dB average")
          }
          /// Location: TrafficNodeCallout.swift - Shown for a node only ever seen relaying for others
          public static let neverHeardDirectly = L10n.tr("Tools", "tools.trafficMap.callout.neverHeardDirectly", fallback: "Never heard directly")
          /// Location: TrafficNodeCallout.swift - Packets a node relayed; %lld is the count
          public static func packets(_ p1: Int) -> String {
            return L10n.tr("Tools", "tools.trafficMap.callout.packets", p1, fallback: "%lld packets relayed")
          }
        }
        public enum Legend {
          /// Location: TrafficHeatmapLegend.swift - Legend note explaining bubble color
          public static let signal = L10n.tr("Tools", "tools.trafficMap.legend.signal", fallback: "Bubble color is how well your radio hears that node directly. Links are never colored by signal — only the last hop into your radio is measured.")
          /// Location: TrafficHeatmapLegend.swift - Legend title
          public static let title = L10n.tr("Tools", "tools.trafficMap.legend.title", fallback: "Legend")
          /// Location: TrafficHeatmapLegend.swift - Legend note explaining size and thickness
          public static let weight = L10n.tr("Tools", "tools.trafficMap.legend.weight", fallback: "Bigger bubbles and thicker links carry more traffic.")
        }
        public enum Window {
          /// Location: TrafficHeatmapView.swift - Time window covering everything still logged
          public static let all = L10n.tr("Tools", "tools.trafficMap.window.all", fallback: "All Time")
          /// Location: TrafficHeatmapView.swift - Time window covering the last day
          public static let day1 = L10n.tr("Tools", "tools.trafficMap.window.day1", fallback: "Last 24 Hours")
          /// Location: TrafficHeatmapView.swift - Time window covering the last three days
          public static let days3 = L10n.tr("Tools", "tools.trafficMap.window.days3", fallback: "Last 3 Days")
          /// Location: TrafficHeatmapView.swift - Time window covering the last seven days
          public static let days7 = L10n.tr("Tools", "tools.trafficMap.window.days7", fallback: "Last 7 Days")
          /// Location: TrafficHeatmapView.swift - Time window covering the last hour
          public static let hour1 = L10n.tr("Tools", "tools.trafficMap.window.hour1", fallback: "Last Hour")
          /// Location: TrafficHeatmapView.swift - Time window covering the last twelve hours
          public static let hours12 = L10n.tr("Tools", "tools.trafficMap.window.hours12", fallback: "Last 12 Hours")
          /// Location: TrafficHeatmapView.swift - Time window covering the last three hours
          public static let hours3 = L10n.tr("Tools", "tools.trafficMap.window.hours3", fallback: "Last 3 Hours")
          /// Location: TrafficHeatmapView.swift - Time window covering the last six hours
          public static let hours6 = L10n.tr("Tools", "tools.trafficMap.window.hours6", fallback: "Last 6 Hours")
          /// Location: TrafficHeatmapView.swift - Time window covering the last fifteen minutes
          public static let minutes15 = L10n.tr("Tools", "tools.trafficMap.window.minutes15", fallback: "Last 15 Minutes")
          /// Location: TrafficHeatmapView.swift - Time window covering the last thirty minutes
          public static let minutes30 = L10n.tr("Tools", "tools.trafficMap.window.minutes30", fallback: "Last 30 Minutes")
        }
      }
    }
  }
  public enum Weather {
    public enum Weather {
      /// Location: ToolSelection.swift - Tool selection label and screen title
      public static let title = L10n.tr("Weather", "weather.title", fallback: "Weather")
      public enum About {
        /// Location: WeatherRadioView.swift - Row that lets the app choose the weather radio
        public static let automatic = L10n.tr("Weather", "weather.about.automatic", fallback: "Choose automatically")
        /// Location: WeatherRadioView.swift - Detail under the automatic row, %@ is the radio's name
        public static func automaticDetail(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.about.automaticDetail", String(describing: p1), fallback: "Using %@")
        }
        /// Location: WeatherRadioView.swift - Detail on a weather radio row when two radios share its name or its four hex digits (phase 2). %@ is the name, or the digits
        public static func conflict(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.about.conflict", String(describing: p1), fallback: "two radios use %@")
        }
        /// Location: WeatherRadioView.swift - Footer under the weather radios while two radios share a name or an id (phase 2). %@ is the name, or the four hex digits
        public static func conflictFooter(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.about.conflictFooter", String(describing: p1), fallback: "Two radios use %@. The app won't use either one, or notify you of their alerts, until you pick one.")
        }
        /// Location: WeatherRadioView.swift - The weather radio has never received anything from the Weather Service
        public static let feedNone = L10n.tr("Weather", "weather.about.feedNone", fallback: "no Weather Service data received")
        /// Location: WeatherRadioView.swift - When a weather radio was heard, %@ is a time ago
        public static func heard(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.about.heard", String(describing: p1), fallback: "heard %@")
        }
        /// Location: WeatherRadioView.swift - Last weather datagram label
        public static let lastMessage = L10n.tr("Weather", "weather.about.lastMessage", fallback: "Last weather message")
        /// Location: WeatherRadioView.swift - No weather message received
        public static let noMessage = L10n.tr("Weather", "weather.about.noMessage", fallback: "None received")
        /// Location: WeatherRadioView.swift - Channel slot value when #meshwx is not on your radio
        public static let noSlot = L10n.tr("Weather", "weather.about.noSlot", fallback: "Not on your radio")
        /// Location: WeatherRadioView.swift - A weather radio never heard
        public static let notHeard = L10n.tr("Weather", "weather.about.notHeard", fallback: "not heard yet")
        /// Location: WeatherRadioView.swift - Channel slot value while your radio is not connected or still syncing
        public static let radioOffline = L10n.tr("Weather", "weather.about.radioOffline", fallback: "Your radio isn't connected")
        public enum Alert {
          /// Location: WeatherRadioView.swift - Alert button that clears
          public static let clear = L10n.tr("Weather", "weather.about.alert.clear", fallback: "Delete")
          /// Location: WeatherRadioView.swift - Alert message before clearing, %@ is the radio's name
          public static func message(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.about.alert.message", String(describing: p1), fallback: "Its alerts, readings, forecasts and reports are removed from this phone. They come back as %@ broadcasts them.")
          }
          /// Location: WeatherRadioView.swift - Alert title before clearing, %@ is the radio's name
          public static func title(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.about.alert.title", String(describing: p1), fallback: "Delete weather saved from %@?")
          }
        }
      }
      public enum AlertDetail {
        /// Location: WeatherAlertDetailView.swift - Section of the areas the alert names
        public static let areas = L10n.tr("Weather", "weather.alertDetail.areas", fallback: "Areas")
        /// Location: WeatherAlertDetailView.swift - Area kind
        public static let county = L10n.tr("Weather", "weather.alertDetail.county", fallback: "County")
        /// Location: WeatherAlertDetailView.swift - Section of the alert's tags
        public static let details = L10n.tr("Weather", "weather.alertDetail.details", fallback: "Details")
        /// Location: WeatherAlertDetailView.swift - Which weather radios hold the alert (phase 2). %@ is a list like "WX-AUS 1D04, WX-SAT 2B11"
        public static func from(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertDetail.from", String(describing: p1), fallback: "from %@")
        }
        /// Location: WeatherAlertDetailView.swift - Section with the warning's narrative
        public static let fullText = L10n.tr("Weather", "weather.alertDetail.fullText", fallback: "Full text")
        /// Location: WeatherAlertDetailView.swift - Shown when the alert is no longer held; no reason is claimed
        public static let gone = L10n.tr("Weather", "weather.alertDetail.gone", fallback: "No longer held by this phone")
        /// Location: WeatherAlertDetailView.swift - When NWS issued the warning (spec §3, revision 5), shown in place of the receipt time whenever the wire carried it. %@ is a time
        public static func issued(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertDetail.issued", String(describing: p1), fallback: "issued %@")
        }
        /// Location: WeatherAlertDetailView.swift - Issuing office, %@ is like "NWS Austin/San Antonio"
        public static func issuedBy(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertDetail.issuedBy", String(describing: p1), fallback: "Issued by %@")
        }
        /// Location: WeatherAlertDetailView.swift - When this phone received the warning, %@ is a time
        public static func received(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertDetail.received", String(describing: p1), fallback: "received %@")
        }
        /// Location: WeatherAlertDetailView.swift - Area kind
        public static let zone = L10n.tr("Weather", "weather.alertDetail.zone", fallback: "Forecast zone")
      }
      public enum AlertStatus {
        /// Location: WeatherCopy.swift - Status line when no station report has come in the last day, so the radio's area is unknown. %@ is the radio's name at the start of a sentence
        public static func coverageUnknown(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.coverageUnknown", String(describing: p1), fallback: "%@ hasn't sent its station report yet, so the area it covers isn't known. It comes about every hour.")
        }
        /// Location: WeatherCopy.swift - Status line when the radio has never received anything from the Weather Service. %@ is the radio's name at the start of a sentence
        public static func feedNone(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.feedNone", String(describing: p1), fallback: "%@ hasn't received anything from the Weather Service. New alerts may not reach you.")
        }
        /// Location: WeatherCopy.swift - Status line when the radio's own Weather Service office has sent nothing for over 4 hours, which is usual on a quiet night. %1$@ is the radio's name at the start of a sentence, %2$@ a duration like "5 h"
        public static func feedQuiet(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.feedQuiet", String(describing: p1), String(describing: p2), fallback: "%1$@ hasn't had anything from its home Weather Service office for %2$@. That's normal on a quiet night, but its feed could also be down.")
        }
        /// Location: WeatherCopy.swift - Status line when the radio's alert list names an alert that never arrived. %1$@ is the radio's name and starts the sentence; %2$@ is the alert's name like "Tornado Warning"
        public static func listedAlert(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.listedAlert", String(describing: p1), String(describing: p2), fallback: "%1$@ lists an alert this phone didn't get: %2$@. It may cover this place.")
        }
        /// Location: WeatherCopy.swift - Status line for an old alert list, %@ is a time like "8:02 PM"
        public static func listOld(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.listOld", String(describing: p1), fallback: "Last alert list as of %@.")
        }
        /// Location: WeatherCopy.swift - Status line for an old location fix, %@ is an age like "3 h old"
        public static func locationOld(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.locationOld", String(describing: p1), fallback: "Your location is %@.")
        }
        /// Location: WeatherCopy.swift - Status line when the radio's own count shows that an alert message was lost. It may have been a new alert, a repeat or a cancel, so "alert message", not "alert". %@ is the radio's name
        public static func lostAlert(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.lostAlert", String(describing: p1), fallback: "This phone missed an alert message from %@.")
        }
        /// Location: WeatherCopy.swift - Status line when a message was missed and nobody knows what it was. %1$@ is a time of day, "8:02 PM" or "yesterday 8:11 PM"; %2$@ is the weather radio's name, "WX-AUS"
        public static func missedMessages(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.missedMessages", String(describing: p1), String(describing: p2), fallback: "Since %1$@, this phone missed something from %2$@. It could have been an alert.")
        }
        /// Location: WeatherCopy.swift - Status line with no place
        public static let noPlace = L10n.tr("Weather", "weather.alertStatus.noPlace", fallback: "Choose a place to see which alerts cover it")
        /// Location: WeatherCopy.swift - Status line before any alert list arrived, %@ is the radio's name
        public static func notChecked(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.notChecked", String(describing: p1), fallback: "This phone hasn't received %@'s alert list yet, so it can't tell whether any alerts are active. The list comes every 3 hours.")
        }
        /// Location: WeatherCopy.swift - Status line when the place's office may not be carried. %1$@ is the radio's name, %2$@ the county or place, %3$@ the office like "NWS Fort Worth"
        public static func officeNotCovered(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.officeNotCovered", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@ may not carry alerts for %2$@ (%3$@).")
        }
        /// Location: WeatherCopy.swift - Status line outside coverage. %1$@ is the place, %2$@ the radio's name
        public static func outOfCoverage(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.outOfCoverage", String(describing: p1), String(describing: p2), fallback: "%1$@ is outside %2$@'s area, so alerts there are unknown.")
        }
        /// Location: WeatherCopy.swift - Status line with your radio not connected, %@ is a time like "11:02 PM"
        public static func radioOffline(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertStatus.radioOffline", String(describing: p1), fallback: "Your radio isn't connected. Last alert list as of %@.")
        }
      }
      public enum Alerts {
        /// Location: WeatherFormatting.swift - One area. %1$@ is its name, %2$@ its state
        public static func area(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.area", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
        }
        /// Location: WeatherCopy.swift - Where an alert away from the place is. %1$@ is its first area like "Llano County", %2$@ a distance like "105 km W"
        public static func areaDistance(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.areaDistance", String(describing: p1), String(describing: p2), fallback: "%1$@ · %2$@")
        }
        /// Location: WeatherCopy.swift - Row line while area outlines load
        public static let checking = L10n.tr("Weather", "weather.alerts.checking", fallback: "Checking where this is…")
        /// Location: WeatherCopy.swift - Row line for an alert here that another weather radio cancelled, though a radio still sends it (phase 2). %1$@ is a duration like "3 h", %2$@ the radio that cancelled it, "WX-SAT 2B11"
        public static func ended(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.ended", String(describing: p1), String(describing: p2), fallback: "Cancelled %1$@ ago by %2$@")
        }
        /// Location: WeatherCopy.swift - Row line for an alert here that just expired, %@ is a duration like "3 min"
        public static func expired(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.expired", String(describing: p1), fallback: "Expired %@ ago · no update received")
        }
        /// Revision 12: an alert not in effect yet, "from Wed 19:00 until Fri 19:00"
        public static func fromUntil(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.fromUntil", String(describing: p1), String(describing: p2), fallback: "from %1$@ until %2$@")
        }
        /// Revision 12: time left on an alert ending within 12 hours, "40 min left"
        public static func `left`(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.left", String(describing: p1), fallback: "%@ left")
        }
        /// Location: WeatherPlacePageView.swift - Other alerts covering the place, beside the banner, %lld is how many
        public static func more(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.alerts.more", p1, fallback: "+%lld more")
        }
        /// Location: WeatherMapPanel.swift - Source line under the alert status, %@ is the radio's name
        public static func source(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.source", String(describing: p1), fallback: "National Weather Service alerts via %@")
        }
        /// Location: WeatherMapPanel.swift - Source line with no known radio
        public static let sourceGeneric = L10n.tr("Weather", "weather.alerts.sourceGeneric", fallback: "National Weather Service alerts via weather radios")
        /// Location: WeatherFormatting.swift - When an alert in effect ends within 12 hours. %1$@ is a time like "11:41 PM", %2$@ the time left, "weather.alerts.left", like "40 min left"
        public static func until(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.until", String(describing: p1), String(describing: p2), fallback: "until %1$@ · %2$@")
        }
        /// Revision 12: an alert that ends more than 12 hours from now, "until Fri 19:00"
        public static func untilOnly(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alerts.untilOnly", String(describing: p1), fallback: "until %@")
        }
        /// Location: WeatherCopy.swift - Row line for a warning cancelled as upgraded whose replacement has not arrived
        public static let upgraded = L10n.tr("Weather", "weather.alerts.upgraded", fallback: "Upgraded — replacement not received")
      }
      public enum AlertsLine {
        /// Location: WeatherPlacePageView.swift - Alerts in force that do not cover the place. %lld is how many
        public static func elsewhere(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.alertsLine.elsewhere", p1, fallback: "%lld alerts nearby or in the wider area")
        }
        /// Location: WeatherPlacePageView.swift - One alert in force that does not cover the place
        public static let elsewhereOne = L10n.tr("Weather", "weather.alertsLine.elsewhereOne", fallback: "1 alert nearby or in the wider area")
        /// Location: WeatherPlacePageView.swift - Beside "No alerts here": how many alerts are nearby or in the wider area
        public static func nearby(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.alertsLine.nearby", p1, fallback: "%lld nearby")
        }
        /// Location: WeatherPlacePageView.swift - No alert covers the place. %@ is when the alert list was made
        public static func `none`(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertsLine.none", String(describing: p1), fallback: "No alerts here as of %@")
        }
      }
      public enum AlertsList {
        /// Location: WeatherMapPanel.swift - Row line for an alert the list named that the radio said it didn't have when asked. %@ is the radio's name
        public static func notAvailable(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.alertsList.notAvailable", String(describing: p1), fallback: "Listed, but %@ didn't have it when asked")
        }
        /// Location: WeatherMapPanel.swift - Row line for an alert the list named that never arrived
        public static let notReceived = L10n.tr("Weather", "weather.alertsList.notReceived", fallback: "Listed, not received")
      }
      public enum AppWarning {
        /// Location: WeatherWarningMonitor.swift - The warning strip on every screen: it covers a place with its bell on. %@ is the place
        public static func covers(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.appWarning.covers", String(describing: p1), fallback: "Covers %@")
        }
        /// Location: WeatherWarningMonitor.swift - The warning strip on every screen: it covers where the phone is
        public static let coversYou = L10n.tr("Weather", "weather.appWarning.coversYou", fallback: "Covers you")
        /// Location: WeatherWarningMonitor.swift - Closes the warning strip until the warning gets worse
        public static let hide = L10n.tr("Weather", "weather.appWarning.hide", fallback: "Hide this warning")
      }
      public enum Area {
        /// Location: WeatherScreenBuilder.swift - A county name, %@ is the name like "Bell"
        public static func county(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.area.county", String(describing: p1), fallback: "%@ County")
        }
      }
      public enum AreaMap {
        /// Location: WeatherMapPanel.swift - One area in that list. %1$@ is the area's name, %2$@ its state
        public static func areaIn(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.areaIn", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
        }
        /// Location: WeatherMapPanel.swift - Button asking the radio to send the packets that never arrived, %lld is two or more
        public static func askParts(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.areaMap.askParts", p1, fallback: "Ask for the %lld missing parts")
        }
        /// Location: WeatherMapPanel.swift - The same button when one packet is missing
        public static let askPartsOne = L10n.tr("Weather", "weather.areaMap.askPartsOne", fallback: "Ask for the missing part")
        /// Location: WeatherMapPanel.swift - When the radio built the map, %@ is a time like "8:02 PM"
        public static func asOf(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.asOf", String(describing: p1), fallback: "Map as of %@")
        }
        /// Location: WeatherCopy.swift - The radio's rate limit refused the map (Not available, reason 4). %@ is the radio's name
        public static func busy(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.busy", String(describing: p1), fallback: "Another radio asked %@ for the map recently — try again in a few minutes.")
        }
        /// Location: WeatherMapPanel.swift - What one tap costs, said before it is spent. %lld is a number of packets
        public static func cost(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.areaMap.cost", p1, fallback: "About %lld packets on the shared channel.")
        }
        /// Location: WeatherMapPanel.swift - The same when one packet is all it costs
        public static let costOne = L10n.tr("Weather", "weather.areaMap.costOne", fallback: "About 1 packet on the shared channel.")
        /// Location: WeatherMapPanel.swift - The radio dropped areas to make the map fit
        public static let cut = L10n.tr("Weather", "weather.areaMap.cut", fallback: "Cut to fit — an area not shaded here may still be under an alert")
        /// Location: WeatherMapPanel.swift - Header over the colors used on the map
        public static let legend = L10n.tr("Weather", "weather.areaMap.legend", fallback: "What the colors mean")
        /// Location: WeatherMapPanel.swift - Two states in a list, all but the last pair. %1$@ and %2$@ are state names
        public static func listJoin(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.listJoin", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
        }
        /// Location: WeatherMapPanel.swift - The last pair of states in a list. %1$@ and %2$@ are state names
        public static func listJoinAnd(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.listJoinAnd", String(describing: p1), String(describing: p2), fallback: "%1$@ and %2$@")
        }
        /// Location: WeatherMapPanel.swift - The tapped area is on the map but no alert for it has arrived. %@ is a time like "1:20 PM"
        public static func onMapAsOf(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.areaMap.onMapAsOf", String(describing: p1), fallback: "On the map as of %@. Details not received.")
        }
        /// Location: WeatherMapPanel.swift - What that button costs, %lld is two or more
        public static func packets(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.areaMap.packets", p1, fallback: "%lld packets")
        }
        /// Location: WeatherMapPanel.swift - What that button costs when it is one packet
        public static let packetsOne = L10n.tr("Weather", "weather.areaMap.packetsOne", fallback: "1 packet")
        /// Location: WeatherMapPanel.swift - Closes the state picker where it is presented rather than pushed (the web client)
        public static let pickerDone = L10n.tr("Weather", "weather.areaMap.pickerDone", fallback: "Done")
        /// Location: WeatherMapPanel.swift - The search in the state picker found nothing
        public static let pickerNoMatches = L10n.tr("Weather", "weather.areaMap.pickerNoMatches", fallback: "No states match that search.")
        /// Location: WeatherMapPanel.swift - Search field prompt in the state picker
        public static let pickerSearch = L10n.tr("Weather", "weather.areaMap.pickerSearch", fallback: "Search states")
        /// Location: WeatherMapPanel.swift - First row of the state picker
        public static let pickerWholeCountry = L10n.tr("Weather", "weather.areaMap.pickerWholeCountry", fallback: "The whole country")
        /// Location: WeatherMapPanel.swift - Too many states to name one by one, %lld is four or more
        public static func stateCount(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.areaMap.stateCount", p1, fallback: "%lld states")
        }
        /// Location: WeatherMapPanel.swift - Screen title, and the row in the alerts list that opens it
        public static let title = L10n.tr("Weather", "weather.areaMap.title", fallback: "Alert map")
        /// Location: WeatherMapPanel.swift - Said before the tap when the selection is wider than one request can name. %lld is the limit
        public static func tooManyStates(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.areaMap.tooManyStates", p1, fallback: "More than %lld states asks for the whole country.")
        }
        /// Location: WeatherMapPanel.swift - Status card: the national part, where nothing newer covers any state
        public static let wholeCountry = L10n.tr("Weather", "weather.areaMap.wholeCountry", fallback: "The whole country")
      }
      public enum AskBar {
        /// Location: WeatherAskBar.swift, WeatherRadarPanel.swift - The capsule over the bottom bar: scrolls back up to where a screen's answer landed. Also under the radar button: moves the map to the area that was asked for
        public static let show = L10n.tr("Weather", "weather.askBar.show", fallback: "Show")
        /// Location: WeatherAskBar.swift - VoiceOver hint for the Show button in the capsule over the bottom bar
        public static let showHint = L10n.tr("Weather", "weather.askBar.showHint", fallback: "Scrolls back to the answer.")
      }
      public enum Banner {
        /// Location: WeatherPlacePageView.swift - Banner button that offers to add #meshwx
        public static let addChannel = L10n.tr("Weather", "weather.banner.addChannel", fallback: "Add channel")
        /// Location: WeatherToolView.swift - Banner when every weather radio there is to ask shares its name or id with another radio (phase 2). %@ is the name, or the four hex digits
        public static func botConflict(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.banner.botConflict", String(describing: p1), fallback: "Two radios use %@. Pick one under Weather radios to ask for weather.")
        }
        /// Location: WeatherCopy.swift - Banner when no channel slot holds #meshwx
        public static let channelMissing = L10n.tr("Weather", "weather.banner.channelMissing", fallback: "#meshwx isn't set up on your radio.")
        /// Location: WeatherCopy.swift - Banner when your radio's firmware cannot deliver weather, %@ is the version like "1.14"
        public static func firmware(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.banner.firmware", String(describing: p1), fallback: "Your radio has firmware %@. Weather needs MeshCore 1.15 or newer.")
        }
        /// Location: WeatherCopy.swift - Banner when no weather radio is known
        public static let noBot = L10n.tr("Weather", "weather.banner.noBot", fallback: "No weather radio heard yet. They appear as nodes named like WX-AUS.")
      }
      public enum Bot {
        /// Location: WeatherToolModel.swift - Name for the source when no weather radio is known; starts lowercase, capitalised by the app at a sentence start
        public static let generic = L10n.tr("Weather", "weather.bot.generic", fallback: "the weather radio")
        /// Location: WeatherFormatting.swift - Name for a weather radio heard without an advert, %@ is its four-digit hex id
        public static func heardOnly(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.bot.heardOnly", String(describing: p1), fallback: "Weather radio %@")
        }
      }
      public enum Cache {
        /// Location: WeatherCachedView.swift - Group of coded airport reports
        public static let airportReports = L10n.tr("Weather", "weather.cache.airportReports", fallback: "Airport reports (METAR/TAF)")
        /// Location: WeatherCachedView.swift - Segment showing what is held grouped by kind
        public static let byKind = L10n.tr("Weather", "weather.cache.byKind", fallback: "By kind")
        /// Location: WeatherCachedView.swift - Group of forecasts
        public static let forecasts = L10n.tr("Weather", "weather.cache.forecasts", fallback: "Forecasts")
        /// Location: WeatherCachedView.swift - Group header. %1$@ is the kind of thing, %2$lld how many are held
        public static func group(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.cache.group", String(describing: p1), p2, fallback: "%1$@ (%2$lld)")
        }
        /// Location: WeatherCachedView.swift - Header saying where all of it came from
        public static let intro = L10n.tr("Weather", "weather.cache.intro", fallback: "Everything here was overheard on #meshwx. This phone can't tell who asked for any of it.")
        /// Location: WeatherCachedView.swift - Group of the full texts of warnings
        public static let narratives = L10n.tr("Weather", "weather.cache.narratives", fallback: "Warning narratives")
        /// Location: WeatherCachedView.swift - Segment showing what is held in the order it arrived
        public static let newestFirst = L10n.tr("Weather", "weather.cache.newestFirst", fallback: "Newest first")
        /// Location: WeatherCachedView.swift - Group of warnings for places other than the one on screen
        public static let warningsElsewhere = L10n.tr("Weather", "weather.cache.warningsElsewhere", fallback: "Warnings for places elsewhere")
      }
      public enum Card {
        /// Location: WeatherToolsCard.swift - On the weather card in Tools: no alert covers the place
        public static let noAlerts = L10n.tr("Weather", "weather.card.noAlerts", fallback: "No alerts here")
        /// Location: WeatherToolsCard.swift - The weather card in Tools. %1$@ is a town, %2$@ the sky ("clear")
        public static func town(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.card.town", String(describing: p1), String(describing: p2), fallback: "%1$@, %2$@")
        }
      }
      public enum Channel {
        /// Location: WeatherToolModel.swift - Error when every channel slot is taken
        public static let full = L10n.tr("Weather", "weather.channel.full", fallback: "No free channel slot. Remove a channel in Chats to make room.")
        /// Location: WeatherToolModel.swift - Error when Add is tapped before your radio's channel sync has finished
        public static let notSynced = L10n.tr("Weather", "weather.channel.notSynced", fallback: "Your radio is still syncing its channels. Try again when it has finished.")
        /// Location: WeatherToolModel.swift - Error when the slot the app chose is in use on your radio, %lld is the slot number
        public static func slotInUse(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.channel.slotInUse", p1, fallback: "Slot %lld on your radio is in use, so nothing was changed.")
        }
        public enum Alert {
          /// Location: WeatherToolView.swift - Alert button that writes #meshwx to your radio
          public static let add = L10n.tr("Weather", "weather.channel.alert.add", fallback: "Add channel")
          /// Location: WeatherToolView.swift - Alert message before writing #meshwx to your radio
          public static let message = L10n.tr("Weather", "weather.channel.alert.message", fallback: "Weather radios broadcast on #meshwx. Its key comes from its name, so there is nothing secret to share.")
          /// Location: WeatherToolView.swift - Alert title before writing #meshwx to your radio
          public static let title = L10n.tr("Weather", "weather.channel.alert.title", fallback: "Add #meshwx to your radio?")
        }
      }
      public enum Common {
        /// Location: WeatherToolView.swift - Cancel button in alerts and sheets
        public static let cancel = L10n.tr("Weather", "weather.common.cancel", fallback: "Cancel")
        /// Location: WeatherRadioView.swift - Done button closing the sheet
        public static let done = L10n.tr("Weather", "weather.common.done", fallback: "Done")
        /// Location: WeatherPlacePickerView.swift - Accessibility label for a checkmark
        public static let selected = L10n.tr("Weather", "weather.common.selected", fallback: "Selected")
      }
      public enum Conditions {
        /// Location: WeatherCopy.swift - No reading good enough for the place: the ask. %1$@ is the place, %2$@ the radio's name, %3$@ an airport code like KAQO
        public static func ask(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.conditions.ask", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "No current conditions for %1$@. Pull down to ask %2$@ for %3$@.")
        }
        /// Location: WeatherCopy.swift - No good reading and nothing can be asked at all, so the sentence does not offer the pull. %1$@ is the place, %2$@ an airport code like KAQO
        public static func askBlocked(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.conditions.askBlocked", String(describing: p1), String(describing: p2), fallback: "No current conditions for %1$@. The nearest station is %2$@.")
        }
      }
      public enum Coverage {
        /// Location: WeatherCopy.swift - Alert detail while area outlines load, %@ is the place
        public static func checking(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.coverage.checking", String(describing: p1), fallback: "Checking whether this covers %@…")
        }
        /// Location: WeatherCopy.swift - Alert detail, %@ is the place
        public static func covers(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.coverage.covers", String(describing: p1), fallback: "Covers %@")
        }
        /// Location: WeatherCopy.swift - Alert detail for an alert far away, %@ is the place
        public static func doesNotCover(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.coverage.doesNotCover", String(describing: p1), fallback: "Doesn't cover %@")
        }
        /// Location: WeatherCopy.swift - Alert detail for an alert nearby. %1$@ is the place, %2$@ a distance like "25 km N"
        public static func near(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.coverage.near", String(describing: p1), String(describing: p2), fallback: "Doesn't cover %1$@ (%2$@)")
        }
        /// Location: WeatherCopy.swift - Alert detail and row for an alert with no outline, %@ is the place
        public static func unknown(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.coverage.unknown", String(describing: p1), fallback: "Not sure it covers %@")
        }
      }
      public enum Covers {
        /// Location: WeatherRadioView.swift - The radio had to cut a list to fit, so what is missing from it may still be covered. %@ is the list it did send
        public static func andMore(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.covers.andMore", String(describing: p1), fallback: "%@, and more it didn't list")
        }
        /// Location: WeatherRadioView.swift - The radio stated no area filter at all
        public static let everywhere = L10n.tr("Weather", "weather.covers.everywhere", fallback: "Everything its Weather Service feed carries")
        /// Location: WeatherRadioView.swift - Section header for what the weather radio says it covers
        public static let header = L10n.tr("Weather", "weather.covers.header", fallback: "What it covers")
        /// Location: WeatherRadioView.swift - Shown when the radio has not said what it covers, %@ is its name at the start of a sentence
        public static func `none`(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.covers.none", String(describing: p1), fallback: "%@ hasn't said what it covers yet.")
        }
        /// Location: WeatherRadioView.swift - Row label for the Weather Service offices the radio carries
        public static let offices = L10n.tr("Weather", "weather.covers.offices", fallback: "Weather Service offices")
        /// Location: WeatherRadioView.swift - The cap on one hourly report, %lld is the number
        public static func stationCap(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.covers.stationCap", p1, fallback: "up to %lld")
        }
        /// Location: WeatherRadioView.swift - Row label for the forecast zones the radio covers
        public static let zones = L10n.tr("Weather", "weather.covers.zones", fallback: "Forecast zones")
      }
      public enum Empty {
        /// Location: WeatherCopy.swift - What to do about an empty place, %@ is the radio's name
        public static func ask(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.empty.ask", String(describing: p1), fallback: "Pull down, or tap the refresh button, to ask %@.")
        }
        /// Location: WeatherCopy.swift - Nothing near enough to ask about, %@ is the place
        public static func nothing(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.empty.nothing", String(describing: p1), fallback: "There's no weather station or forecast point near %@.")
        }
        /// Location: WeatherCopy.swift - The forecast point worth asking about, %1$@ is its name, %2$@ a distance
        public static func point(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.empty.point", String(describing: p1), String(describing: p2), fallback: "Nearest forecast point %1$@, %2$@")
        }
        /// Location: WeatherCopy.swift - The forecast point worth asking about, distance unknown, %@ is its name
        public static func pointOnly(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.empty.pointOnly", String(describing: p1), fallback: "Nearest forecast point %@")
        }
        /// Location: WeatherCopy.swift - The station worth asking about, %1$@ is an airport code like KAQO, %2$@ a distance
        public static func station(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.empty.station", String(describing: p1), String(describing: p2), fallback: "Nearest station %1$@, %2$@")
        }
        /// Location: WeatherCopy.swift - The station worth asking about, distance unknown, %@ is an airport code like KAQO
        public static func stationOnly(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.empty.stationOnly", String(describing: p1), fallback: "Nearest station %@")
        }
        /// Location: WeatherCopy.swift - One card for a place with no reading and no forecast, %@ is the place
        public static func title(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.empty.title", String(describing: p1), fallback: "No weather for %@ yet.")
        }
      }
      public enum FloodDamageTag {
        /// Location: WeatherFormatting.swift - Flood damage tag value
        public static let catastrophic = L10n.tr("Weather", "weather.floodDamageTag.catastrophic", fallback: "catastrophic")
        /// Location: WeatherFormatting.swift - Flood damage tag value
        public static let considerable = L10n.tr("Weather", "weather.floodDamageTag.considerable", fallback: "considerable")
      }
      public enum FloodSourceTag {
        /// Location: WeatherFormatting.swift - Flood source tag value
        public static let observed = L10n.tr("Weather", "weather.floodSourceTag.observed", fallback: "observed")
        /// Location: WeatherFormatting.swift - Flood source tag value
        public static let radar = L10n.tr("Weather", "weather.floodSourceTag.radar", fallback: "radar")
        /// Location: WeatherFormatting.swift - Flood source tag value
        public static let radarAndGauge = L10n.tr("Weather", "weather.floodSourceTag.radarAndGauge", fallback: "radar and gauge")
      }
      public enum Forecast {
        /// Location: Asks for a forecast at the place's own coordinate. %@ is the radio's name. On iOS the page's Update sends it and the card carries no button of its own
        public static func askNearby(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.askNearby", String(describing: p1), fallback: "Ask %@ for a forecast here")
        }
        /// Location: WeatherForecastSection.swift - The forecast is for a point the radio picked, which this app cannot name. %@ is the radio's name
        public static func chosenByBot(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.chosenByBot", String(describing: p1), fallback: "Forecast point chosen by %@")
        }
        /// Location: WeatherCopy.swift - High only, %@ is a temperature
        public static func high(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.high", String(describing: p1), fallback: "High %@")
        }
        /// Location: WeatherCopy.swift - High and low. %1$@ is the high, %2$@ the low
        public static func highLow(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.highLow", String(describing: p1), String(describing: p2), fallback: "%1$@ / %2$@")
        }
        /// Location: WeatherForecastSection.swift - When the forecast was issued, %@ is a time or an age like "14 h ago"
        public static func issued(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.issued", String(describing: p1), fallback: "issued %@")
        }
        /// Location: WeatherCopy.swift - Low only, %@ is a temperature
        public static func low(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.low", String(describing: p1), fallback: "Low %@")
        }
        /// Location: WeatherCopy.swift - Nothing held for the place's point, %@ is the place
        public static func missing(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.missing", String(describing: p1), fallback: "No forecast for %@ yet.")
        }
        /// Location: WeatherCopy.swift - Nothing held, and the nearest point is over 10 km away. %1$@ is the place, %2$@ the point's name, %3$@ its distance like "60 km"
        public static func missingFar(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.forecast.missingFar", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "No forecast for %1$@ yet. The nearest forecast point is %2$@, %3$@.")
        }
        /// Location: WeatherCopy.swift - Chance of rain, %lld is percent
        public static func rain(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.forecast.rain", p1, fallback: "%lld%% rain")
        }
        /// Location: WeatherCopy.swift - Chance of rain carried by the night of a day row, %lld is percent
        public static func rainTonight(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.forecast.rainTonight", p1, fallback: "%lld%% rain tonight")
        }
        /// Location: WeatherWeekBandView.swift - The days ahead, drawn as one band of temperature
        public static let thisWeek = L10n.tr("Weather", "weather.forecast.thisWeek", fallback: "This week")
        /// Location: WeatherForecastSection.swift - Forecast card title with no place
        public static let titleGeneric = L10n.tr("Weather", "weather.forecast.titleGeneric", fallback: "Forecast")
        public enum Accessibility {
          /// Location: WeatherForecastSection.swift - Accessibility summary, %lld is how many forecast rows
          public static func rows(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.forecast.accessibility.rows", p1, fallback: "%lld entries")
          }
        }
        public enum Hazard {
          /// Location: WeatherCopy.swift - Forecast hazard word
          public static let fog = L10n.tr("Weather", "weather.forecast.hazard.fog", fallback: "Fog")
          /// Location: WeatherCopy.swift - Forecast hazard word
          public static let thunder = L10n.tr("Weather", "weather.forecast.hazard.thunder", fallback: "Storms")
          /// Location: WeatherCopy.swift - Forecast hazard word
          public static let windy = L10n.tr("Weather", "weather.forecast.hazard.windy", fallback: "Windy")
          /// Location: WeatherCopy.swift - Forecast hazard word
          public static let wintry = L10n.tr("Weather", "weather.forecast.hazard.wintry", fallback: "Snow or ice")
        }
        public enum Label {
          /// Location: WeatherCopy.swift - Forecast row label for a later night, %@ is a weekday
          public static func night(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.forecast.label.night", String(describing: p1), fallback: "%@ night")
          }
          /// Location: WeatherCopy.swift - Forecast row label
          public static let today = L10n.tr("Weather", "weather.forecast.label.today", fallback: "Today")
          /// Location: WeatherCopy.swift - Forecast row label
          public static let tomorrow = L10n.tr("Weather", "weather.forecast.label.tomorrow", fallback: "Tomorrow")
          /// Location: WeatherCopy.swift - Forecast row label
          public static let tomorrowNight = L10n.tr("Weather", "weather.forecast.label.tomorrowNight", fallback: "Tomorrow night")
          /// Location: WeatherCopy.swift - Forecast row label
          public static let tonight = L10n.tr("Weather", "weather.forecast.label.tonight", fallback: "Tonight")
        }
      }
      public enum Header {
        /// Location: WeatherCopy.swift - Header second line while waiting for a location fix
        public static let locating = L10n.tr("Weather", "weather.header.locating", fallback: "Locating…")
        /// Location: WeatherCopy.swift - Header second line when location permission is denied
        public static let locationOff = L10n.tr("Weather", "weather.header.locationOff", fallback: "Location is off")
        /// Location: WeatherPlacePageView.swift - Header link opening the Settings app
        public static let settings = L10n.tr("Weather", "weather.header.settings", fallback: "Settings")
      }
      public enum Heard {
        /// Location: WeatherRadioView.swift - Footer under what the channel carried; it never says who asked
        public static let footer = L10n.tr("Weather", "weather.heard.footer", fallback: "What the channel carried recently, broadcasts and answers alike. This phone can't tell who asked.")
        /// Location: WeatherRadioView.swift - One message carrying several stations' readings, %lld is two or more
        public static func readings(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.heard.readings", p1, fallback: "%lld station readings")
        }
        /// Location: WeatherRadioView.swift - One message carrying one station's reading
        public static let readingsOne = L10n.tr("Weather", "weather.heard.readingsOne", fallback: "1 station reading")
        /// Location: WeatherRadioView.swift - A text reply whose subject has no name of its own
        public static let text = L10n.tr("Weather", "weather.heard.text", fallback: "Weather Service text")
      }
      public enum Hero {
        /// Location: WeatherCopy.swift - The same line when the station did not report the sky, and on the card in Tools
        public static func highLow(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.hero.highLow", String(describing: p1), String(describing: p2), fallback: "High %1$@, low %2$@")
        }
        /// Location: WeatherCopy.swift - Under the big temperature. %1$@ is the sky ("Clear"), %2$@ the high, %3$@ the low
        public static func skyHighLow(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.hero.skyHighLow", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "%1$@, high %2$@, low %3$@")
        }
        /// Location: WeatherCopy.swift - The same line in the evening, when only tonight's low is left
        public static func skyLow(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.hero.skyLow", String(describing: p1), String(describing: p2), fallback: "%1$@, low %2$@")
        }
        /// Location: WeatherCopy.swift - The wind. %1$@ is a compass direction like NNW
        public static func wind(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.hero.wind", String(describing: p1), p2, fallback: "%1$@ %2$lld mph")
        }
        /// Location: WeatherCopy.swift - The wind, then what it feels like. %1$@ is the wind, %2$@ a temperature
        public static func windFeels(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.hero.windFeels", String(describing: p1), String(describing: p2), fallback: "%1$@. Feels like %2$@.")
        }
        /// Location: WeatherCopy.swift - The wind with its gusts
        public static func windGusts(_ p1: Any, _ p2: Int, _ p3: Int) -> String {
          return L10n.tr("Weather", "weather.hero.windGusts", String(describing: p1), p2, p3, fallback: "%1$@ %2$lld mph, gusts %3$lld")
        }
      }
      public enum KeyPoint {
        /// Location: WeatherKeyPointView.swift - Under the map, when it also draws the active alerts about the point
        public static let alertArea = L10n.tr("Weather", "weather.keyPoint.alertArea", fallback: "Outlined: exactly where the alerts below are in force.")
        /// Location: WeatherKeyPointView.swift - Heading over active alerts for the same kind of weather
        public static let alerts = L10n.tr("Weather", "weather.keyPoint.alerts", fallback: "Alerts about this")
        /// Location: WeatherKeyPointView.swift - Under the map. %@ is a Weather Service office
        public static func area(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoint.area", String(describing: p1), fallback: "Shaded: everywhere %@ forecasts for. The forecaster gives places in words, not as an outline, so this point may be about only part of it.")
        }
        /// Location: WeatherKeyPointView.swift - The radio sends only the first part of a long discussion
        public static let cut = L10n.tr("Weather", "weather.keyPoint.cut", fallback: "The radio sends only the start of a long discussion.")
        /// Location: WeatherKeyPointView.swift - Heading over the parts of the discussion about the same weather
        public static let more = L10n.tr("Weather", "weather.keyPoint.more", fallback: "More in the discussion")
        /// Location: WeatherKeyPointView.swift - The counties or zones the point names, darker on the map. %@ is a list
        public static func named(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoint.named", String(describing: p1), fallback: "Named, and darker on the map: %@")
        }
        /// Location: WeatherKeyPointView.swift - No active alert is about the point
        public static let noAlerts = L10n.tr("Weather", "weather.keyPoint.noAlerts", fallback: "This phone has no active alert about this. An alert is what gives exact counties and times.")
        /// Location: WeatherKeyPointView.swift - The point names no day
        public static let noDay = L10n.tr("Weather", "weather.keyPoint.noDay", fallback: "The forecaster doesn't name a day.")
        /// Location: WeatherKeyPointView.swift - Nothing else was found
        public static let noMore = L10n.tr("Weather", "weather.keyPoint.noMore", fallback: "The app found nothing more about this in the discussion this phone has.")
        /// Location: WeatherKeyPointView.swift - Beside a time the point names that is already over
        public static let past = L10n.tr("Weather", "weather.keyPoint.past", fallback: "already past")
        /// Location: WeatherKeyPointView.swift - Title of the screen about one key point
        public static let title = L10n.tr("Weather", "weather.keyPoint.title", fallback: "Key point")
        /// Location: WeatherKeyPointView.swift - Heading over the days a key point names
        public static let when = L10n.tr("Weather", "weather.keyPoint.when", fallback: "When")
        /// Location: WeatherKeyPointView.swift - Heading over the map of the area
        public static let `where` = L10n.tr("Weather", "weather.keyPoint.where", fallback: "Where")
      }
      public enum KeyPoints {
        /// Location: WeatherKeyPointsSection.swift - Under the key points: the region they are about, which is wider than the town. %1$@ is a Weather Service office, %2$@ "written 5:22 AM"
        public static func area(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoints.area", String(describing: p1), String(describing: p2), fallback: "For the whole %1$@ area · %2$@")
        }
        /// Location: WeatherKeyPointsSection.swift - Asks the radio for the forecast discussion, whose key points then show here
        public static let ask = L10n.tr("Weather", "weather.keyPoints.ask", fallback: "Get the forecaster's key points")
        /// Location: WeatherKeyPointsSection.swift - What that request costs. %lld is a number of packets
        public static func cost(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.keyPoints.cost", p1, fallback: "Up to %lld packets on the shared channel.")
        }
        /// Location: WeatherKeyPointsSection.swift - Asks the radio for the discussion again
        public static let latest = L10n.tr("Weather", "weather.keyPoints.latest", fallback: "Get the latest")
        /// Location: WeatherKeyPointsSection.swift - Points six hours old or more. %@ is like "7 h ago"
        public static func older(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoints.older", String(describing: p1), fallback: "These are from %@. There may be a newer version.")
        }
        /// Location: WeatherKeyPointsSection.swift - Opens the whole forecast discussion
        public static let readMore = L10n.tr("Weather", "weather.keyPoints.readMore", fallback: "Read the discussion")
        /// Location: WeatherKeyPointsSection.swift - When the phone received them, for an office that does not say when it wrote them. %@ is a time
        public static func received(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoints.received", String(describing: p1), fallback: "received %@")
        }
        /// Location: WeatherKeyPointsSection.swift - The forecaster's key points on a place page
        public static let title = L10n.tr("Weather", "weather.keyPoints.title", fallback: "From the forecaster")
        /// Location: WeatherKeyPointsSection.swift - When the forecaster wrote the points. %@ is a time
        public static func written(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.keyPoints.written", String(describing: p1), fallback: "written %@")
        }
      }
      public enum Map {
        /// Location: WeatherMapPanel.swift - How many counties or zones an alert covers, %lld is two or more
        public static func areas(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.map.areas", p1, fallback: "%lld areas")
        }
        /// Location: WeatherMapPanel.swift - Closes what the panel shows and brings the list back
        public static let back = L10n.tr("Weather", "weather.map.back", fallback: "Back to the list")
        /// Location: WeatherMapPanel.swift - Switch: notify about warnings for this place
        public static let bell = L10n.tr("Weather", "weather.map.bell", fallback: "Tell me about warnings here")
        /// Location: WeatherMapPanel.swift - Title of the state picker in the panel
        public static let choose = L10n.tr("Weather", "weather.map.choose", fallback: "Show alerts in")
        /// Location: WeatherMapPanel.swift - Under the title. %1$lld alerts, %2$@ the chosen states, %3$@ when the map was made
        public static func count(_ p1: Int, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.map.count", p1, String(describing: p2), String(describing: p3), fallback: "%1$lld in %2$@ · map as of %3$@")
        }
        /// Location: WeatherMapPanel.swift - The same with no map of those states. %1$lld alerts this phone knows of, %2$@ the chosen states
        public static func countKnown(_ p1: Int, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.map.countKnown", p1, String(describing: p2), fallback: "%1$lld known in %2$@. No map of it yet.")
        }
        /// Location: WeatherMapPanel.swift - Title over the list: an alert covers the town. %1$@ is the alert, %2$@ the town
        public static func covers(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.map.covers", String(describing: p1), String(describing: p2), fallback: "%1$@ covers %2$@")
        }
        /// Location: WeatherMapPanel.swift - Asks the radio about an alert known only from the map
        public static let getDetails = L10n.tr("Weather", "weather.map.getDetails", fallback: "Get the details")
        /// Location: WeatherMapPanel.swift - Asks the radio for the map of the chosen states. %@ names them
        public static func getLatest(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.map.getLatest", String(describing: p1), fallback: "Get the latest for %@")
        }
        /// Location: WeatherMapPanel.swift - Under a state in the picker with no map of it
        public static let noMap = L10n.tr("Weather", "weather.map.noMap", fallback: "No map yet")
        /// Location: WeatherMapPanel.swift - Title over the list: nothing covers the town. %@ is a town
        public static func `none`(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.map.none", String(describing: p1), fallback: "No alerts in %@")
        }
        /// Location: WeatherMapPanel.swift - The map is three hours old or more. %@ is like "5 h ago"
        public static func old(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.map.old", String(describing: p1), fallback: "This map is from %@. Some of it may be over.")
        }
        /// Location: WeatherMapPanel.swift - Accessibility label of the panel's handle, which is dragged up or down
        public static let panel = L10n.tr("Weather", "weather.map.panel", fallback: "Panel size")
        /// Location: WeatherMapView.swift, WeatherRadarPanel.swift - Goes back to what the panel is about. %@ is a town, states or an alert. The spoken name of the round button over the map, and of Show under the radar button
        public static func show(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.map.show", String(describing: p1), fallback: "Show %@")
        }
      }
      public enum Notifications {
        /// Location: WeatherAlertNotificationsView.swift - Section header over the two opt-in toggles
        public static let alsoHeader = L10n.tr("Weather", "weather.notifications.alsoHeader", fallback: "Also notify me about")
        /// Location: WeatherAlertNotificationsView.swift - A watched place while your radio is connected
        public static let connected = L10n.tr("Weather", "weather.notifications.connected", fallback: "Watching · radio connected")
        /// Location: WeatherAlertNotificationsView.swift - Shown when iOS has notifications turned off for the app
        public static let denied = L10n.tr("Weather", "weather.notifications.denied", fallback: "Notifications are off for DigitainoMesh, so a bell can't ring.")
        /// Location: WeatherAlertNotificationsView.swift - A watched place while your radio is not connected and the app does not know since when
        public static let disconnected = L10n.tr("Weather", "weather.notifications.disconnected", fallback: "Not watching — your radio isn't connected")
        /// Location: WeatherAlertNotificationsView.swift - A watched place while your radio is not connected, %@ is a time like "8:42 PM"
        public static func disconnectedSince(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.disconnectedSince", String(describing: p1), fallback: "Not watching — radio disconnected since %@")
        }
        /// Location: WeatherAlertNotificationsView.swift - Shown when no place is watched
        public static let empty = L10n.tr("Weather", "weather.notifications.empty", fallback: "No place is watched yet. Turn on the bell beside a place in Places, and a warning covering it will notify you.")
        /// Location: WeatherAlertNotificationCopy.swift - Second line of a notification for a warning drained from the radio's queue
        public static let late = L10n.tr("Weather", "weather.notifications.late", fallback: "Received late — sent while your radio was out of range.")
        /// Location: WeatherAlertNotificationsView.swift - The row for the phone's own position
        public static let myLocation = L10n.tr("Weather", "weather.notifications.myLocation", fallback: "My location")
        /// Location: WeatherAlertNotificationCopy.swift - Name for the phone's own place in a notification when no town is near enough
        public static let myLocationLabel = L10n.tr("Weather", "weather.notifications.myLocationLabel", fallback: "your location")
        /// Location: WeatherAlertNotificationCopy.swift - A warning near the place, in a notification. %1$@ is a distance and direction like "25 km N", %2$@ the place
        public static func near(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.near", String(describing: p1), String(describing: p2), fallback: "%1$@ of %2$@")
        }
        /// Location: WeatherAlertNotificationsView.swift - No position has been taken yet
        public static let noPosition = L10n.tr("Weather", "weather.notifications.noPosition", fallback: "No position yet. Open Weather with location turned on to give it one.")
        /// Location: WeatherAlertNotificationsView.swift - Button opening the Settings app
        public static let openSettings = L10n.tr("Weather", "weather.notifications.openSettings", fallback: "Open Settings")
        /// Location: WeatherAlertNotificationsView.swift - Toggle for warnings that are not storm warnings
        public static let otherWarnings = L10n.tr("Weather", "weather.notifications.otherWarnings", fallback: "Other warnings")
        /// Location: WeatherAlertNotificationsView.swift - What the other-warnings toggle covers
        public static let otherWarningsDetail = L10n.tr("Weather", "weather.notifications.otherWarningsDetail", fallback: "Flood, winter storm, wind and the rest, delivered silently.")
        /// Location: WeatherAlertNotificationsView.swift - Section header over the places being watched
        public static let placesHeader = L10n.tr("Weather", "weather.notifications.placesHeader", fallback: "Watched places")
        /// Location: WeatherAlertNotificationsView.swift - How old the position it is matched against is, %@ is an age like "3 h old"
        public static func positionAge(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.positionAge", String(describing: p1), fallback: "Last position %@")
        }
        /// Location: WeatherAlertNotificationsView.swift - Footer saying exactly what this can promise
        public static let promise = L10n.tr("Weather", "weather.notifications.promise", fallback: "Alerts arrive only while your radio is connected and in range, and while DigitainoMesh is running. This is not a substitute for a NOAA weather radio or your phone's emergency alerts.")
        /// Location: WeatherPlacePickerView.swift - Accessibility label for a bell that is off, %@ is the place
        public static func startWatching(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.startWatching", String(describing: p1), fallback: "Notify me about warnings for %@")
        }
        /// Location: WeatherPlacePickerView.swift - Accessibility label for a bell that is on, %@ is the place
        public static func stopWatching(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.stopWatching", String(describing: p1), fallback: "Stop notifying me about warnings for %@")
        }
        /// Location: WeatherAlertNotificationsView.swift - Footer saying what always notifies and what never does
        public static let stormsAlways = L10n.tr("Weather", "weather.notifications.stormsAlways", fallback: "Tornado, Extreme Wind, Flash Flood and Severe Thunderstorm Warnings covering a watched place always notify, with a sound. Watches, advisories and statements never do.")
        /// Location: WeatherAlertNotificationsView.swift - Screen title, and the row that opens it
        public static let title = L10n.tr("Weather", "weather.notifications.title", fallback: "Alert notifications")
        /// Location: WeatherAlertNotificationsView.swift - Toggle for tornado warnings that do not cover the place
        public static let tornadoNearby = L10n.tr("Weather", "weather.notifications.tornadoNearby", fallback: "Tornado warnings nearby")
        /// Location: WeatherAlertNotificationsView.swift - What the nearby-tornado toggle covers
        public static func tornadoNearbyDetail(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.tornadoNearbyDetail", String(describing: p1), fallback: "Within %@, even when they don't cover the place.")
        }
        /// Location: WeatherAlertNotificationCopy.swift - When a warning ends, in a notification. %@ is a time like "9:41 PM"
        public static func until(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.notifications.until", String(describing: p1), fallback: "until %@")
        }
        /// Location: WeatherRadioView.swift - How many places are watched, %lld is one or more
        public static func watchingCount(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.notifications.watchingCount", p1, fallback: "%lld watched")
        }
        /// Location: WeatherRadioView.swift - Shown when nothing is watched
        public static let watchingNone = L10n.tr("Weather", "weather.notifications.watchingNone", fallback: "Off")
      }
      public enum Now {
        /// Location: WeatherConditionsSection.swift - Now card with no observations, %@ is the radio's name
        public static func empty(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.now.empty", String(describing: p1), fallback: "No current conditions yet. %@ broadcasts them every hour.")
        }
        /// Location: WeatherConditionsSection.swift - Apparent temperature, %@ is a temperature
        public static func feelsLike(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.now.feelsLike", String(describing: p1), fallback: "Feels like %@")
        }
        /// Location: WeatherConditionsSection.swift - Above the temperature when the reading is 25-40 km off: shown, but attributed to its station, never as the town's. %1$@ is the station's town, %2$@ a distance
        public static func nearbyReading(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.now.nearbyReading", String(describing: p1), String(describing: p2), fallback: "Nearest report: %1$@, %2$@ away")
        }
        /// Location: WeatherConditionsSection.swift - The same, distance unknown. %1$@ is the station's town
        public static func nearbyReadingUnknown(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.now.nearbyReadingUnknown", String(describing: p1), fallback: "Nearest report: %1$@")
        }
        /// Location: WeatherCopy.swift - No station close enough for its reading to be shown (40 km). %1$@ is the place, %2$@ the nearest station's town, %3$@ a distance
        public static func noneNearby(_ p1: Any, _ p2: Any, _ p3: Any) -> String {
          return L10n.tr("Weather", "weather.now.noneNearby", String(describing: p1), String(describing: p2), String(describing: p3), fallback: "No weather station near %1$@. Nearest: %2$@, %3$@.")
        }
        /// Location: WeatherCopy.swift - No station close enough for its reading to be shown (40 km), distance unknown. %1$@ is the place, %2$@ the nearest station's town
        public static func noneNearbyUnknown(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.now.noneNearbyUnknown", String(describing: p1), String(describing: p2), fallback: "No weather station near %1$@. Nearest: %2$@.")
        }
        /// Location: WeatherCopy.swift - Which report a reading came in. %1$@ is the radio's name, %2$@ a time like "11:18 PM"
        public static func report(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.now.report", String(describing: p1), String(describing: p2), fallback: "in %1$@'s %2$@ report")
        }
        /// Location: WeatherConditionsSection.swift - Accessibility label for the current conditions card, which has no visible title
        public static let summary = L10n.tr("Weather", "weather.now.summary", fallback: "Current conditions")
      }
      public enum Picker {
        /// Location: WeatherPlacePickerView.swift - Your location row before permission is asked
        public static let allowLocation = L10n.tr("Weather", "weather.picker.allowLocation", fallback: "Tap to allow location access")
        /// Location: WeatherPlacePickerView.swift - Footer shown only when the phone has no fix and distances are measured from the page on screen, %@ is that place
        public static func distancesFrom(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.picker.distancesFrom", String(describing: p1), fallback: "Distances from %@")
        }
        /// Location: WeatherPlacePickerView.swift - Shown in place of a distance when the phone has no fix and the tool has no place to measure from either
        public static let distanceUnknown = L10n.tr("Weather", "weather.picker.distanceUnknown", fallback: "Distance unknown")
        /// Location: WeatherPlacePickerView.swift - When somebody's forecast was heard, %@ is a time ago
        public static func heard(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.picker.heard", String(describing: p1), fallback: "heard %@")
        }
        /// Location: WeatherPlacePickerView.swift - Section of places whose forecasts were heard on the channel; never says who asked
        public static let heardOnChannel = L10n.tr("Weather", "weather.picker.heardOnChannel", fallback: "Heard on #meshwx")
        /// Location: WeatherPlacePickerView.swift - Your location row when permission is denied
        public static let locationOff = L10n.tr("Weather", "weather.picker.locationOff", fallback: "Location is off")
        /// Location: WeatherPlacePickerView.swift - Your location row when the phone has no fix and nothing is being located
        public static let noFix = L10n.tr("Weather", "weather.picker.noFix", fallback: "Tap to use your location")
        /// Location: WeatherCopy.swift - A Places row with nothing held for its place
        public static let noReading = L10n.tr("Weather", "weather.picker.noReading", fallback: "—")
        /// Location: WeatherPlacePickerView.swift - Shown when a search matches nothing
        public static let noResults = L10n.tr("Weather", "weather.picker.noResults", fallback: "No matching place")
        /// Location: WeatherPlacePickerView.swift - Search field prompt
        public static let prompt = L10n.tr("Weather", "weather.picker.prompt", fallback: "Town, ZIP or airport code")
        /// Location: WeatherPlacePickerView.swift - Swipe action that takes a place off the list
        public static let remove = L10n.tr("Weather", "weather.picker.remove", fallback: "Remove")
        /// Location: WeatherPlacePickerView.swift - Section of the places kept on this phone
        public static let saved = L10n.tr("Weather", "weather.picker.saved", fallback: "Saved places")
        /// Location: WeatherPlacePickerView.swift - Row for a US ZIP code the phone's ZIP list doesn't have, %@ is the 5-digit ZIP like "20500"
        public static func unknownZip(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.picker.unknownZip", String(describing: p1), fallback: "ZIP code %@ isn't known")
        }
        /// Location: WeatherPlacePickerView.swift - Second line of the unknown ZIP code row
        public static let unknownZipHint = L10n.tr("Weather", "weather.picker.unknownZipHint", fallback: "PO box and some business ZIP codes aren't listed. Try the town instead.")
        /// Location: WeatherPlacePickerView.swift - Row for the phone's location
        public static let yourLocation = L10n.tr("Weather", "weather.picker.yourLocation", fallback: "My location")
      }
      public enum Place {
        /// Location: WeatherConditionsSection.swift - Card line with no place chosen
        public static let choosePrompt = L10n.tr("Weather", "weather.place.choosePrompt", fallback: "Choose a place in Places to see weather for it.")
        /// Location: WeatherToolView.swift - Item in the title's menu that opens the Places sheet
        public static let manage = L10n.tr("Weather", "weather.place.manage", fallback: "Add or edit places…")
        /// Location: WeatherConditionsSection.swift - Quiet line for a place outside the radio's area; never says there are no alerts
        public static let outsideArea = L10n.tr("Weather", "weather.place.outsideArea", fallback: "Warnings aren't pushed here — pull to check.")
        /// Location: WeatherToolView.swift - Accessibility label for the pager's dots, %1$lld is the page on screen and %2$lld how many there are
        public static func pageOf(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.place.pageOf", p1, p2, fallback: "Page %1$lld of %2$lld")
        }
        /// Location: WeatherUpdateControl.swift - Button and sheet title for the one place control
        public static let places = L10n.tr("Weather", "weather.place.places", fallback: "Places")
        /// Location: WeatherScreenBuilder.swift - Label for a location with no town or station nearby
        public static let thisLocation = L10n.tr("Weather", "weather.place.thisLocation", fallback: "this location")
        /// Location: WeatherAlertRow.swift - Button asking for a fresh location fix
        public static let updateLocation = L10n.tr("Weather", "weather.place.updateLocation", fallback: "Update location")
        /// Location: WeatherConditionsSection.swift - The one button that may ask for location permission
        public static let useMyLocation = L10n.tr("Weather", "weather.place.useMyLocation", fallback: "Use my location")
        /// Location: WeatherConditionsSection.swift - My location page before permission, above the one tap that asks for it
        public static let useMyLocationPrompt = L10n.tr("Weather", "weather.place.useMyLocationPrompt", fallback: "See the weather where you are.")
      }
      public enum Radar {
        /// Location: WeatherRadarSection.swift - On Now only: the ask once a picture is already on screen
        public static let askNewer = L10n.tr("Weather", "weather.radar.askNewer", fallback: "Ask for a newer picture")
        /// Location: WeatherMapView.swift - The button over the radar map that takes it back to the selected place. %@ is a town
        public static func backTo(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.backTo", String(describing: p1), fallback: "Back to %@")
        }
        /// Location: WeatherCopy.swift - Under the large button after an answer. %@ is the weather radio's name
        public static func behind(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.behind", String(describing: p1), fallback: "%@ sent an older picture than the one shown.")
        }
        /// Location: WeatherRadarPanel.swift - VoiceOver action that zooms the map in to half as much ground. It asks for nothing
        public static let closer = L10n.tr("Weather", "weather.radar.closer", fallback: "See closer")
        /// Location: WeatherCopy.swift - The line under the title, or what the pictures say: a weather radar may not see the ground on screen
        public static let farOut = L10n.tr("Weather", "weather.radar.farOut", fallback: "Radar may not reach this far")
        /// Location: WeatherRadarPanel.swift - VoiceOver action that zooms the map out to twice as much ground. It asks for nothing
        public static let further = L10n.tr("Weather", "weather.radar.further", fallback: "See further out")
        /// Location: WeatherCopy.swift - The line under the panel's title while the middle of the screen has no radar picture: what the gray on the map means
        public static let gray = L10n.tr("Weather", "weather.radar.gray", fallback: "Gray means no radar picture yet.")
        /// Location: WeatherRadarSection.swift - When the last radar picture was taken. %@ is a time
        public static func last(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.last", String(describing: p1), fallback: "Last %@")
        }
        /// Location: WeatherCopy.swift - Which of the Weather Service mosaics the tile was cut from, %@ is its name
        public static func mosaic(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.mosaic", String(describing: p1), fallback: "Cut from the %@ mosaic.")
        }
        /// Location: WeatherCopy.swift - Radar page: the title of the panel. %@ is the largest town on screen, or the selected place
        public static func near(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.near", String(describing: p1), fallback: "Radar near %@")
        }
        /// Location: WeatherCopy.swift - The nearest precipitation elsewhere on the picture. %1$@ is a distance like "45 km", %2$@ a compass point like "NW"
        public static func nearest(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radar.nearest", String(describing: p1), String(describing: p2), fallback: "Nearest precipitation %1$@ %2$@.")
        }
        /// Location: WeatherCopy.swift - The nearest heavy core, when it is not the cell already named. %1$@ is a distance, %2$@ a compass point
        public static func nearestHeavy(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radar.nearestHeavy", String(describing: p1), String(describing: p2), fallback: "Heavy precipitation %1$@ %2$@.")
        }
        /// Location: WeatherCopy.swift - Under the large button, after an answer whose picture was not new. %@ is the weather radio's name
        public static func newest(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.newest", String(describing: p1), fallback: "This is the newest picture %@ has.")
        }
        /// Location: WeatherCopy.swift - Nothing at all on this picture
        public static let `none` = L10n.tr("Weather", "weather.radar.none", fallback: "No precipitation on this picture.")
        /// Location: WeatherCopy.swift - VoiceOver only, for the line under the title: the middle of the screen has no radar picture
        public static let noneHere = L10n.tr("Weather", "weather.radar.noneHere", fallback: "No radar picture here")
        /// Location: WeatherRadarSection.swift - On Now only: the radar row when no recent picture is held
        public static let noneRecent = L10n.tr("Weather", "weather.radar.noneRecent", fallback: "No recent radar")
        /// Location: WeatherRadarSection.swift - The radar row when a recent picture shows no rain or snow
        public static let nothing = L10n.tr("Weather", "weather.radar.nothing", fallback: "Nothing on radar")
        /// Location: WeatherCopy.swift - VoiceOver only, after what the pictures say of the ground on screen
        public static let someGray = L10n.tr("Weather", "weather.radar.someGray", fallback: "Part of this area has no radar picture.")
        /// Location: WeatherCopy.swift - Under the large button and in the details: part of what is on screen is drawn from old pictures
        public static let someOld = L10n.tr("Weather", "weather.radar.someOld", fallback: "Some of this radar is over 30 minutes old.")
        /// Location: WeatherCopy.swift - Radar page: the title of the panel when no town is on screen
        public static let thisArea = L10n.tr("Weather", "weather.radar.thisArea", fallback: "Radar for this area")
        /// Location: WeatherCopy.swift - When the picture was taken, %@ is a clock time
        public static func time(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radar.time", String(describing: p1), fallback: "Picture from %@")
        }
        /// Location: WeatherRadarSection.swift - The Radar section of a place page, and the radar page and button on the map
        public static let title = L10n.tr("Weather", "weather.radar.title", fallback: "Radar")
        /// Location: WeatherCopy.swift - Under the large button: a picture somebody else asked for covers more ground, in larger cells
        public static let wider = L10n.tr("Weather", "weather.radar.wider", fallback: "A newer, wider picture arrived.")
        public enum Area {
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen
          public static let heavy = L10n.tr("Weather", "weather.radar.area.heavy", fallback: "Heavy precipitation in this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen: heavy on under a twentieth of it
          public static let heavySpot = L10n.tr("Weather", "weather.radar.area.heavySpot", fallback: "Heavy precipitation in a small part of this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen
          public static let light = L10n.tr("Weather", "weather.radar.area.light", fallback: "Light precipitation in this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen: precipitation on under a twentieth of it
          public static let little = L10n.tr("Weather", "weather.radar.area.little", fallback: "A little precipitation in this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen
          public static let moderate = L10n.tr("Weather", "weather.radar.area.moderate", fallback: "Moderate precipitation in this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen: nothing on it
          public static let `none` = L10n.tr("Weather", "weather.radar.area.none", fallback: "No precipitation in this area.")
          /// Location: WeatherCopy.swift - What the pictures say of the ground on screen when part of it has no picture
          public static let noneKnown = L10n.tr("Weather", "weather.radar.area.noneKnown", fallback: "No precipitation where there is a picture.")
        }
        public enum Ask {
          /// Location: WeatherRadarPanel.swift, WeatherCopy.swift - In the radar page's details, or under the large button while they are shown: how often new radar pictures are made
          public static let footnote = L10n.tr("Weather", "weather.radar.ask.footnote", fallback: "Pictures are made about every 15 minutes.")
        }
        public enum Asked {
          /// Location: WeatherCopy.swift - The same as elsewhere.arrived, for ground without a name
          public static let arrived = L10n.tr("Weather", "weather.radar.asked.arrived", fallback: "The radar you asked for arrived")
          /// Location: WeatherCopy.swift - The same as elsewhere.missing, for ground without a name
          public static let missing = L10n.tr("Weather", "weather.radar.asked.missing", fallback: "The radar you asked for did not come")
        }
        public enum Cached {
          /// Location: WeatherCopy.swift - On the Cached screen, how many pictures of one square are held, %lld is two or more
          public static func frames(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.radar.cached.frames", p1, fallback: "%lld pictures")
          }
          /// Location: WeatherCopy.swift - The group of stored radar tiles on the Cached screen
          public static let title = L10n.tr("Weather", "weather.radar.cached.title", fallback: "Radar pictures")
        }
        public enum Elsewhere {
          /// Location: WeatherCopy.swift - The radar asked for came while the map is somewhere else, %@ is a town
          public static func arrived(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.elsewhere.arrived", String(describing: p1), fallback: "Radar near %@ arrived")
          }
          /// Location: WeatherCopy.swift - The radar asked for did not come and the map is somewhere else, %@ is a town
          public static func missing(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.elsewhere.missing", String(describing: p1), fallback: "No radar came for %@")
          }
          /// Location: WeatherCopy.swift - A radar picture is on its way while the map is somewhere else, %@ is a town
          public static func pending(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.elsewhere.pending", String(describing: p1), fallback: "Still getting radar near %@…")
          }
        }
        public enum Get {
          /// Location: WeatherCopy.swift - The large button: asks the weather radio for a radar picture of ground on screen without one. Also spoken for the round refresh button
          public static let here = L10n.tr("Weather", "weather.radar.get.here", fallback: "Get radar here")
          /// Location: WeatherCopy.swift - The large button, with a picture on screen that is not new any more. Also spoken for the round refresh button
          public static let newer = L10n.tr("Weather", "weather.radar.get.newer", fallback: "Get a newer picture")
          /// Location: WeatherCopy.swift - The large button, while the picture in the middle of the screen is coarser than one for this zoom would be. Also spoken for the round refresh button
          public static let sharper = L10n.tr("Weather", "weather.radar.get.sharper", fallback: "Get a sharper picture")
          /// Location: WeatherCopy.swift - Under the large button before anything was asked. %@ is the weather radio's name
          public static func tap(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.get.tap", String(describing: p1), fallback: "Tap to ask %@. The answer can take a minute.")
          }
          /// Location: WeatherCopy.swift - The large button, off, while there is nothing newer to get
          public static let upToDate = L10n.tr("Weather", "weather.radar.get.upToDate", fallback: "Up to date")
          /// Location: WeatherCopy.swift - The large button, off, while the map shows more ground than one radar picture can cover
          public static let zoomIn = L10n.tr("Weather", "weather.radar.get.zoomIn", fallback: "Zoom in to get radar")
        }
        public enum Here {
          /// Location: WeatherCopy.swift - Nothing falling on the place, %@ is the place
          public static func dry(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.here.dry", String(describing: p1), fallback: "Dry at %@.")
          }
          /// Location: WeatherCopy.swift - Heavy precipitation over the place, %@ is the place
          public static func heavy(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.here.heavy", String(describing: p1), fallback: "Heavy precipitation at %@.")
          }
          /// Location: WeatherCopy.swift - Light precipitation over the place, %@ is the place
          public static func light(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.here.light", String(describing: p1), fallback: "Light precipitation at %@.")
          }
          /// Location: WeatherCopy.swift - Moderate precipitation over the place, %@ is the place
          public static func moderate(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.here.moderate", String(describing: p1), fallback: "Moderate precipitation at %@.")
          }
          /// Location: WeatherCopy.swift - The place is inside the tile but outside the radar picture, %@ is the place
          public static func outside(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.here.outside", String(describing: p1), fallback: "This picture does not reach %@.")
          }
        }
        public enum Key {
          /// Location: WeatherCopy.swift - In the key to the colors, beside an empty box: a picture shows no precipitation there
          public static let dry = L10n.tr("Weather", "weather.radar.key.dry", fallback: "Dry")
          /// Location: WeatherCopy.swift - In the key to the colors, beside the gray of ground without a picture
          public static let `none` = L10n.tr("Weather", "weather.radar.key.none", fallback: "No picture yet")
        }
        public enum Level {
          /// Location: WeatherCopy.swift - Legend swatch, 50 dBZ and up
          public static let heavy = L10n.tr("Weather", "weather.radar.level.heavy", fallback: "Heavy")
          /// Location: WeatherCopy.swift - Legend swatch, 20 dBZ and up
          public static let light = L10n.tr("Weather", "weather.radar.level.light", fallback: "Light")
          /// Location: WeatherCopy.swift - Legend swatch, 35 dBZ and up
          public static let moderate = L10n.tr("Weather", "weather.radar.level.moderate", fallback: "Moderate")
        }
        public enum Loop {
          /// Location: WeatherCopy.swift - Under the large button while the pictures of the last hour arrive one after another
          public static let arriving = L10n.tr("Weather", "weather.radar.loop.arriving", fallback: "Getting the last hour of pictures…")
          /// Location: WeatherRadarPanel.swift - Asks the radio for the radar pictures of the last hour
          public static let ask = L10n.tr("Weather", "weather.radar.loop.ask", fallback: "Get the last hour of pictures")
          /// Location: WeatherCopy.swift - Beside the loop ask, %lld is about how many packets can come, two or more
          public static func cost(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.radar.loop.cost", p1, fallback: "Up to %lld packets")
          }
          /// Location: WeatherCopy.swift - The line under the title while the last hour plays or is paused. %1$@ is the time the map shows, %2$lld its place among the marks of the strip, %3$lld how many marks there are
          public static func frame(_ p1: Any, _ p2: Int, _ p3: Int) -> String {
            return L10n.tr("Weather", "weather.radar.loop.frame", String(describing: p1), p2, p3, fallback: "%1$@ · %2$lld of %3$lld")
          }
          /// Location: WeatherRadarStripView.swift - A picture of the last hour is not held
          public static let missing = L10n.tr("Weather", "weather.radar.loop.missing", fallback: "Some pictures from this hour are missing.")
          /// Location: WeatherRadarPanel.swift - Pauses the loop on the picture on screen
          public static let pause = L10n.tr("Weather", "weather.radar.loop.pause", fallback: "Pause")
          /// Location: WeatherRadarPanel.swift - Plays the last hour of radar pictures as a loop
          public static let play = L10n.tr("Weather", "weather.radar.loop.play", fallback: "Play")
          /// Location: WeatherCopy.swift - Under the ask for the last hour: which ground it is for
          public static let scope = L10n.tr("Weather", "weather.radar.loop.scope", fallback: "For the middle of the screen.")
          public enum Request {
            /// Location: WeatherCopy.swift, WeatherRadarStripView.swift - What a loop request is called in a request row, the line under the large button while the last hour plays or is paused, and what VoiceOver calls the strip of marks
            public static let title = L10n.tr("Weather", "weather.radar.loop.request.title", fallback: "Radar, last hour")
          }
        }
        public enum Move {
          /// Location: WeatherCopy.swift - VoiceOver action that moves the map east by half the screen. It asks for nothing
          public static let east = L10n.tr("Weather", "weather.radar.move.east", fallback: "Move east")
          /// Location: WeatherCopy.swift - VoiceOver action that moves the map north by half the screen. It asks for nothing
          public static let north = L10n.tr("Weather", "weather.radar.move.north", fallback: "Move north")
          /// Location: WeatherCopy.swift - VoiceOver action that moves the map south by half the screen. It asks for nothing
          public static let south = L10n.tr("Weather", "weather.radar.move.south", fallback: "Move south")
          /// Location: WeatherCopy.swift - VoiceOver action that moves the map west by half the screen. It asks for nothing
          public static let west = L10n.tr("Weather", "weather.radar.move.west", fallback: "Move west")
        }
        public enum Refused {
          /// Location: WeatherCopy.swift - Refusal reason 4 when no picture of the area is on the phone, %@ is the weather radio's name
          public static func missed(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.refused.missed", String(describing: p1), fallback: "%@ sent this recently, but it did not arrive here. Try again in 5 minutes.")
          }
          /// Location: WeatherCopy.swift - Refusal reason 0, %@ is the weather radio's name
          public static func noPicture(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.refused.noPicture", String(describing: p1), fallback: "%@ has no recent radar picture for this area.")
          }
          /// Location: WeatherCopy.swift - Refusal reason 4: the same picture went out minutes ago
          public static func recent(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.refused.recent", String(describing: p1), fallback: "%@ sent this picture a few minutes ago and has nothing newer yet.")
          }
          /// Location: WeatherCopy.swift - Refusal reason 2: the radio has no dish
          public static func unsupported(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.radar.refused.unsupported", String(describing: p1), fallback: "%@ does not receive radar pictures.")
          }
        }
        public enum Request {
          /// Location: WeatherCopy.swift - What a radar answer is called in a request row and in channel traffic
          public static let title = L10n.tr("Weather", "weather.radar.request.title", fallback: "Radar picture")
        }
        public enum Traffic {
          /// Location: WeatherTrafficView.swift - How many cells of a tile carry precipitation, %lld is two or more
          public static func cells(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.radar.traffic.cells", p1, fallback: "%lld cells with precipitation")
          }
          /// Location: WeatherTrafficView.swift - The same when one cell does
          public static let cellsOne = L10n.tr("Weather", "weather.radar.traffic.cellsOne", fallback: "1 cell with precipitation")
        }
        public enum Width {
          /// Location: WeatherCopy.swift - The narrowest width, a 2 degree square
          public static let local = L10n.tr("Weather", "weather.radar.width.local", fallback: "Local")
          /// Location: WeatherCopy.swift - A 4 degree square
          public static let regional = L10n.tr("Weather", "weather.radar.width.regional", fallback: "Regional")
          /// Location: WeatherCopy.swift - An 8 degree square
          public static let wide = L10n.tr("Weather", "weather.radar.width.wide", fallback: "Wide")
        }
      }
      public enum Radio {
        /// Location: WeatherRadioView.swift - How many alerts are in force
        public static func active(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.radio.active", p1, fallback: "%lld active")
        }
        /// Location: WeatherRadioView.swift - Row to the technical page, and its title
        public static let advanced = L10n.tr("Weather", "weather.radio.advanced", fallback: "Advanced")
        /// Location: WeatherRadioView.swift - What it covers. %1$@ is a distance, %2$@ the town at the centre
        public static func area(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radio.area", String(describing: p1), String(describing: p2), fallback: "Covers %1$@ around %2$@")
        }
        /// Location: WeatherRadioView.swift - Accessibility label of the small map of that circle
        public static let areaMap = L10n.tr("Weather", "weather.radio.areaMap", fallback: "Map of the area it covers")
        /// Location: WeatherRadioAdvancedView.swift - Row and title: this phone's requests
        public static let asked = L10n.tr("Weather", "weather.radio.asked", fallback: "What you asked for")
        /// Location: WeatherRadioView.swift - How often warnings come
        public static let asTheyHappen = L10n.tr("Weather", "weather.radio.asTheyHappen", fallback: "As they happen")
        /// Location: WeatherRadioCopy.swift - The same, when the firmware or the channel stops weather arriving
        public static let blocked = L10n.tr("Weather", "weather.radio.blocked", fallback: "Weather can't reach this phone")
        /// Location: WeatherRadioView.swift - Header: what the radio sends without being asked
        public static let byItself = L10n.tr("Weather", "weather.radio.byItself", fallback: "Comes by itself")
        /// Location: WeatherRadioAdvancedView.swift - Header on the technical page
        public static let channel = L10n.tr("Weather", "weather.radio.channel", fallback: "Channel")
        /// Location: WeatherRadioView.swift - Header: what to look at when the radio is not heard
        public static let check = L10n.tr("Weather", "weather.radio.check", fallback: "What to check")
        /// Location: WeatherRadioView.swift - First thing, already true
        public static let checkConnected = L10n.tr("Weather", "weather.radio.checkConnected", fallback: "Your radio is connected")
        /// Location: WeatherRadioView.swift - Third thing. %@ is the radio's name
        public static func checkOff(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.checkOff", String(describing: p1), fallback: "%@ may be off")
        }
        /// Location: WeatherRadioView.swift - Under it when another radio is listed below
        public static let checkOther = L10n.tr("Weather", "weather.radio.checkOther", fallback: "You can choose another one below.")
        /// Location: WeatherRadioView.swift - Second thing
        public static let checkSignal = L10n.tr("Weather", "weather.radio.checkSignal", fallback: "Try a spot with a better signal")
        /// Location: WeatherRadioView.swift - Under it with no other radio known
        public static let checkWait = L10n.tr("Weather", "weather.radio.checkWait", fallback: "Nothing on this phone can turn it on. It shows up again by itself.")
        /// Location: WeatherRadioView.swift - In a radio's row. %@ is a town
        public static func covers(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.covers", String(describing: p1), fallback: "covers %@")
        }
        /// Location: WeatherRadioView.swift - In a radio's row. %@ is a town
        public static func coversNot(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.coversNot", String(describing: p1), fallback: "doesn't cover %@")
        }
        /// Location: WeatherRadioAdvancedView.swift - Red button: remove everything received
        public static let delete = L10n.tr("Weather", "weather.radio.delete", fallback: "Delete saved weather")
        /// Location: WeatherRadioAdvancedView.swift - Footer under it. %@ is the radio's name
        public static func deleteNote(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.deleteNote", String(describing: p1), fallback: "Removes everything received from %1$@. It comes back as %1$@ sends it.")
        }
        /// Location: WeatherRadioAdvancedView.swift - Header over the radio's own technical facts. %@ is its name
        public static func details(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.details", String(describing: p1), fallback: "%@ details")
        }
        /// Location: WeatherRadioView.swift - How often station readings come. %lld is how many stations this phone holds
        public static func everyHour(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.radio.everyHour", p1, fallback: "Every hour · %lld held")
        }
        /// Location: WeatherRadioView.swift - How often the list comes
        public static let everyThreeHours = L10n.tr("Weather", "weather.radio.everyThreeHours", fallback: "Every 3 hours")
        /// Location: WeatherRadioView.swift - Row under it
        public static let forecast = L10n.tr("Weather", "weather.radio.forecast", fallback: "Forecast")
        /// Location: WeatherRadioAdvancedView.swift - Row to the channel's traffic
        public static let heardAll = L10n.tr("Weather", "weather.radio.heardAll", fallback: "Everything heard on the channel")
        /// Location: WeatherRadioAdvancedView.swift - The radio's four-character id
        public static let id = L10n.tr("Weather", "weather.radio.id", fallback: "ID")
        /// Location: WeatherRadioCopy.swift - Under it, for a saved place. %@ is a town
        public static func inside(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.inside", String(describing: p1), fallback: "%@ is inside its area.")
        }
        /// Location: WeatherRadioCopy.swift - Under it, on My location
        public static let insideYou = L10n.tr("Weather", "weather.radio.insideYou", fallback: "You are inside its area.")
        /// Location: WeatherRadioView.swift - Row: the bot's full list of alerts
        public static let list = L10n.tr("Weather", "weather.radio.list", fallback: "Full alert list")
        /// Location: WeatherRadioCopy.swift - The same, when the list is old. %@ is a time
        public static func listOldDetail(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.listOldDetail", String(describing: p1), fallback: "The last full alert list is from %@. A new one comes every 3 hours.")
        }
        /// Location: WeatherRadioCopy.swift - The same, when messages were missed or the alert list is old
        public static let mayMiss = L10n.tr("Weather", "weather.radio.mayMiss", fallback: "Some alerts may be missing")
        /// Location: WeatherRadioCopy.swift - On the weather radio's page, under "Some alerts may be missing". "It" is the missed message, "it comes" and "ask for it" the alert list. Often follows the sentence of weather.alertStatus.missedMessages
        public static let missedDetail = L10n.tr("Weather", "weather.radio.missedDetail", fallback: "It could also have been a reading or a radar picture. The full alert list will tell. It comes every 3 hours, or ask for it now.")
        /// Location: WeatherRadioView.swift - Header over the radios to choose from
        public static let nearby = L10n.tr("Weather", "weather.radio.nearby", fallback: "Weather radios")
        /// Location: WeatherRadioView.swift - Footer under them
        public static let nearbyNote = L10n.tr("Weather", "weather.radio.nearbyNote", fallback: "The app picks the one it hears that covers your place.")
        /// Location: WeatherRadioCopy.swift - The same when it was never heard live
        public static let neverHeard = L10n.tr("Weather", "weather.radio.neverHeard", fallback: "It hasn't been heard yet. New warnings may not reach this phone.")
        /// Location: WeatherRadioCopy.swift - The same, when the radio is on but has no Weather Service data
        public static func noFeed(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.noFeed", String(describing: p1), fallback: "%@ isn't getting weather data")
        }
        /// Location: WeatherRadioCopy.swift - Under "isn't getting weather data"
        public static let noFeedDetail = L10n.tr("Weather", "weather.radio.noFeedDetail", fallback: "It's on, but nothing from the Weather Service has reached it. New warnings may not arrive.")
        /// Location: WeatherRadioCopy.swift - The same, when none has arrived
        public static let noListDetail = L10n.tr("Weather", "weather.radio.noListDetail", fallback: "The full alert list hasn't arrived yet. It comes every 3 hours.")
        /// Location: WeatherRadioCopy.swift - The same, when no weather radio is known
        public static let `none` = L10n.tr("Weather", "weather.radio.none", fallback: "No weather radio heard yet")
        /// Location: WeatherRadioCopy.swift - Under "No weather radio heard yet"
        public static let noneDetail = L10n.tr("Weather", "weather.radio.noneDetail", fallback: "They show up in Nodes with names like WX-AUS once one is in range.")
        /// Location: WeatherRadioView.swift - No alert is held
        public static let noneReceived = L10n.tr("Weather", "weather.radio.noneReceived", fallback: "None received")
        /// Location: WeatherRadioCopy.swift - The same, when the radio has not been heard for 90 minutes
        public static func notHearing(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.notHearing", String(describing: p1), fallback: "Not hearing %@")
        }
        /// Location: WeatherRadioCopy.swift - Under the headline. %1$@ is an age, %2$@ a time
        public static func notHearingDetail(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radio.notHearingDetail", String(describing: p1), String(describing: p2), fallback: "Last heard %1$@ (%2$@). New warnings may not reach this phone.")
        }
        /// Location: WeatherRadioView.swift - Nothing of that kind has arrived
        public static let notYet = L10n.tr("Weather", "weather.radio.notYet", fallback: "Not yet")
        /// Location: WeatherRadioCopy.swift - Under "Your radio isn't connected"
        public static let offlineDetail = L10n.tr("Weather", "weather.radio.offlineDetail", fallback: "New warnings can't reach this phone until it is. What already arrived is still here.")
        /// Location: WeatherRadioView.swift - Header: what is sent only as an answer
        public static let onAsk = L10n.tr("Weather", "weather.radio.onAsk", fallback: "Only when someone asks")
        /// Location: WeatherRadioView.swift - Footer: who hears the answer, and what a request gives away
        public static let onAskNote = L10n.tr("Weather", "weather.radio.onAskNote", fallback: "Everyone listening on #meshwx gets the answer. What you send includes part of your radio's key, and your coordinates when you ask about My location.")
        /// Location: WeatherRadioAdvancedView.swift - Header on the technical page
        public static let onPhone = L10n.tr("Weather", "weather.radio.onPhone", fallback: "On this phone")
        /// Location: WeatherRadioCopy.swift - Under it. %@ is a town
        public static func outside(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.outside", String(describing: p1), fallback: "%@ is outside its area, so alerts there may not arrive.")
        }
        /// Location: WeatherRadioAdvancedView.swift - How many stations an hourly report can hold
        public static let perReport = L10n.tr("Weather", "weather.radio.perReport", fallback: "Stations in each hourly report")
        /// Location: WeatherRadioAdvancedView.swift - Row and title: everything held from the channel
        public static let saved = L10n.tr("Weather", "weather.radio.saved", fallback: "Weather saved here")
        /// Location: WeatherRadioAdvancedView.swift - The channel's place on the user's radio
        public static func slot(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.radio.slot", p1, fallback: "Slot %lld on your radio")
        }
        /// Location: WeatherRadioAdvancedView.swift - Footer. %1$@ is the radio's name, %2$@ a time
        public static func stated(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radio.stated", String(describing: p1), String(describing: p2), fallback: "From %1$@ itself, received %2$@.")
        }
        /// Location: WeatherRadioView.swift - Title of the weather radio's own page
        public static let title = L10n.tr("Weather", "weather.radio.title", fallback: "Weather radio")
        /// Location: WeatherRadioCopy.swift - Under it. %@ is a town
        public static func unsure(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.unsure", String(describing: p1), fallback: "It isn't certain that %@ is inside.")
        }
        /// Location: WeatherRadioCopy.swift - The page's headline, and the last row on Now. %@ is the radio's name
        public static func working(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.working", String(describing: p1), fallback: "%@ is working")
        }
        /// Location: WeatherRadioCopy.swift - Under the headline. %@ is an age like "2 min ago"
        public static func workingDetail(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.radio.workingDetail", String(describing: p1), fallback: "Heard %@, and it's getting data from the Weather Service.")
        }
        /// Location: WeatherRadioCopy.swift - Under the headline when its Weather Service office has sent nothing for hours. %1$@ is an age, %2$@ a length of time
        public static func workingQuiet(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.radio.workingQuiet", String(describing: p1), String(describing: p2), fallback: "Heard %1$@. Its Weather Service office has sent nothing new for %2$@, which is usual on a quiet day.")
        }
      }
      public enum Reports {
        /// Location: WeatherReportsView.swift - Button asking the radio to send the chunks of a report that never arrived, %lld is two or more
        public static func askParts(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.reports.askParts", p1, fallback: "Ask for the %lld missing parts")
        }
        /// Location: WeatherReportsView.swift - The same button when one chunk is missing
        public static let askPartsOne = L10n.tr("Weather", "weather.reports.askPartsOne", fallback: "Ask for the missing part")
        /// Location: WeatherReportsView.swift - Last line of a reply the weather radio had to cut; a sentence, joined to the source line with a middot
        public static let cut = L10n.tr("Weather", "weather.reports.cut", fallback: "Shortened for radio")
        /// Location: WeatherReportsView.swift - Marker where a part of a text never arrived
        public static let missingPart = L10n.tr("Weather", "weather.reports.missingPart", fallback: "\n[missing part]\n")
        /// Location: WeatherReportsView.swift - Shown instead of Ask when the request needs a place
        public static let needsPlace = L10n.tr("Weather", "weather.reports.needsPlace", fallback: "Choose a place to ask for this.")
        /// Location: WeatherReportsView.swift - State row value when no state is known
        public static let noState = L10n.tr("Weather", "weather.reports.noState", fallback: "not set")
        /// Location: WeatherReportsView.swift - Shown when nothing is held for a product
        public static let nothingYet = L10n.tr("Weather", "weather.reports.nothingYet", fallback: "Nothing received yet.")
        /// Location: WeatherReportsView.swift, WeatherForecastSection.swift - Header part for an answer this phone never asked for; lowercase, joined with a middot
        public static let overheard = L10n.tr("Weather", "weather.reports.overheard", fallback: "heard on #meshwx")
        /// Location: WeatherReportsView.swift - When this phone received a text, %@ is a time
        public static func received(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.reports.received", String(describing: p1), fallback: "received %@")
        }
        /// Location: WeatherReportsView.swift - Row opening the state list, %@ is the state's name like "Texas"
        public static func stateRow(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.reports.stateRow", String(describing: p1), fallback: "State: %@")
        }
        /// Location: WeatherReportsView.swift - State list title
        public static let stateTitle = L10n.tr("Weather", "weather.reports.stateTitle", fallback: "State")
        /// Location: WeatherReportsView.swift - Reports screen title and root row
        public static let title = L10n.tr("Weather", "weather.reports.title", fallback: "Weather Service text reports")
        /// Location: WeatherReportsView.swift - Header part for a text nobody here asked for, whose office or state the wire never carries
        public static let unknownArea = L10n.tr("Weather", "weather.reports.unknownArea", fallback: "area unknown")
        public enum Discussion {
          /// Location: WeatherReportsView.swift - Product description; says what the product is, never where a copy came from
          public static let description = L10n.tr("Weather", "weather.reports.discussion.description", fallback: "Forecaster's notes, technical")
          /// Location: WeatherReportsView.swift - Product title
          public static let title = L10n.tr("Weather", "weather.reports.discussion.title", fallback: "Forecast discussion")
        }
        public enum Outlook {
          /// Location: WeatherReportsView.swift - Product description; says what the product is, never where a copy came from
          public static let description = L10n.tr("Weather", "weather.reports.outlook.description", fallback: "Hazards expected over the next week")
          /// Location: WeatherReportsView.swift - Product title
          public static let title = L10n.tr("Weather", "weather.reports.outlook.title", fallback: "Hazardous weather outlook")
        }
        public enum Rainfall {
          /// Location: WeatherReportsView.swift - Product description
          public static let description = L10n.tr("Weather", "weather.reports.rainfall.description", fallback: "Recent rain gauge totals")
          /// Location: WeatherReportsView.swift - Product title
          public static let title = L10n.tr("Weather", "weather.reports.rainfall.title", fallback: "Rainfall totals")
        }
        public enum Space {
          /// Location: WeatherReportsView.swift - Product description
          public static let description = L10n.tr("Weather", "weather.reports.space.description", fallback: "Solar storms and radio conditions")
          /// Location: WeatherReportsView.swift - Product title
          public static let title = L10n.tr("Weather", "weather.reports.space.title", fallback: "Space weather")
        }
        public enum Storms {
          /// Location: WeatherReportsView.swift - Product description
          public static let description = L10n.tr("Weather", "weather.reports.storms.description", fallback: "Hail, wind and tornado reports from spotters")
          /// Location: WeatherReportsView.swift - Product title
          public static let title = L10n.tr("Weather", "weather.reports.storms.title", fallback: "Storm reports")
        }
      }
      public enum Request {
        /// Location: WeatherCopy.swift - An answer arrived. %1$@ is the radio's name, %2$@ a time
        public static func answeredAt(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.answeredAt", String(describing: p1), String(describing: p2), fallback: "%1$@ answered at %2$@")
        }
        /// Location: WeatherCopy.swift - An answer arrived that changed nothing. %1$@ is the radio's name, %2$@ a time
        public static func answeredNothingNew(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.answeredNothingNew", String(describing: p1), String(describing: p2), fallback: "%1$@ answered at %2$@ · nothing new")
        }
        /// Location: WeatherAlertRow.swift - Request button
        public static let askAlerts = L10n.tr("Weather", "weather.request.askAlerts", fallback: "Ask for alerts")
        /// Location: WeatherRadioView.swift - Request button asking the radio what it covers
        public static let askCoverage = L10n.tr("Weather", "weather.request.askCoverage", fallback: "Ask what it covers")
        /// Location: WeatherAlertDetailView.swift - Request button
        public static let askFullText = L10n.tr("Weather", "weather.request.askFullText", fallback: "Ask for full text")
        /// Location: WeatherReportsView.swift - Request button
        public static let askLatest = L10n.tr("Weather", "weather.request.askLatest", fallback: "Ask for latest")
        /// Location: WeatherStationsView.swift - Request button for the coded current conditions
        public static let askMetar = L10n.tr("Weather", "weather.request.askMetar", fallback: "Ask for METAR (conditions)")
        /// Location: WeatherStationsView.swift - Request button for the coded airport forecast
        public static let askTaf = L10n.tr("Weather", "weather.request.askTaf", fallback: "Ask for TAF (forecast)")
        /// Location: WeatherCopy.swift - Request button that asks for one alert the list named but this phone never received, %@ is the alert's name like "Tornado Warning"
        public static func askWarning(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.askWarning", String(describing: p1), fallback: "Ask for %@")
        }
        /// Location: WeatherCopy.swift - Content time of a forecast answer, %@ is a time
        public static func contentIssued(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.contentIssued", String(describing: p1), fallback: "issued %@")
        }
        /// Location: WeatherCopy.swift - Content time of an alert list or warnings answer, %@ is a time
        public static func contentList(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.contentList", String(describing: p1), fallback: "list as of %@")
        }
        /// Location: WeatherCopy.swift - Content time of a station readings answer, %@ is a time
        public static func contentReadings(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.contentReadings", String(describing: p1), fallback: "readings as of %@")
        }
        /// Location: WeatherCopy.swift - Your radio refused to send the request, %@ is a time
        public static func failed(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.failed", String(describing: p1), fallback: "Your radio couldn't send this at %@.")
        }
        /// Location: WeatherCopy.swift - Status while the third send of a request goes out by flood, after the route to the radio was forgotten
        public static let flooding = L10n.tr("Weather", "weather.request.flooding", fallback: "Asking again by flood…")
        /// Location: WeatherCopy.swift - No answer from a radio that was heard, which drops requests silently when busy. %1$@ is the radio's name, %2$@ a time
        public static func heardNoAnswer(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.heardNoAnswer", String(describing: p1), String(describing: p2), fallback: "%1$@ was heard but didn't answer at %2$@. It may be busy.")
        }
        /// Location: WeatherCopy.swift - No answer from a silent radio, which may be out of range or dropping requests because it is busy. %1$@ is a time, %2$@ the radio's name
        public static func noAnswer(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.noAnswer", String(describing: p1), String(describing: p2), fallback: "No answer at %1$@. %2$@ may be out of range or busy.")
        }
        /// Location: WeatherCopy.swift - A forecast answer with nothing newer than what is shown, %@ is the radio's name
        public static func noNewerForecast(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.noNewerForecast", String(describing: p1), fallback: "No newer forecast from %@")
        }
        /// Location: WeatherCopy.swift - A readings answer with nothing newer than what is shown, %@ is the radio's name
        public static func noNewerReadings(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.noNewerReadings", String(describing: p1), fallback: "No newer readings from %@")
        }
        /// Location: WeatherCopy.swift - Request on the air, %@ is the radio's name
        public static func pending(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.pending", String(describing: p1), fallback: "Asking %@…")
        }
        /// Location: WeatherAskControl.swift - Note under the first request button on a screen
        public static let publicNote = L10n.tr("Weather", "weather.request.publicNote", fallback: "Everyone listening on #meshwx gets the answer.")
        /// Location: WeatherCopy.swift - Caption for a radio not heard for 90 minutes. %1$@ is the radio's name, %2$@ a time
        public static func quiet(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.quiet", String(describing: p1), String(describing: p2), fallback: "%1$@ not heard since %2$@ — it may not answer")
        }
        /// Location: WeatherToolModel.swift - Request refused inside the five-second spacing
        public static let rateLimited = L10n.tr("Weather", "weather.request.rateLimited", fallback: "Wait a few seconds between requests")
        /// Location: WeatherCopy.swift - An answer the channel already delivered, so nothing was sent. %@ is a time ago like "40 s ago"
        public static func received(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.request.received", String(describing: p1), fallback: "Received %@")
        }
        /// Location: WeatherCopy.swift - An answer already delivered, with what it was as of. %1$@ is like "Received 40 s ago", %2$@ like "list as of 3:02 PM"
        public static func receivedContent(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.receivedContent", String(describing: p1), String(describing: p2), fallback: "%1$@ · %2$@")
        }
        /// Location: WeatherCopy.swift - No answer although your radio confirmed the weather radio received the request: it may be busy, or its answer was lost on the way back. %1$@ is the radio's name, %2$@ a time
        public static func receivedNoAnswer(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.request.receivedNoAnswer", String(describing: p1), String(describing: p2), fallback: "%1$@ received the request, but no answer reached this phone by %2$@. It may be busy, or its answer was lost.")
        }
        /// Location: WeatherCopy.swift - The one retry on the air
        public static let retrying = L10n.tr("Weather", "weather.request.retrying", fallback: "Asking again…")
        /// Location: WeatherCopy.swift - Another request is on the air
        public static let waiting = L10n.tr("Weather", "weather.request.waiting", fallback: "Waiting for another answer…")
        public enum Blocked {
          /// Location: WeatherAskControl.swift - In place of a request button while two radios share the only weather radio's name or id (phase 2)
          public static let botConflict = L10n.tr("Weather", "weather.request.blocked.botConflict", fallback: "Pick a weather radio to ask")
          /// Location: WeatherCopy.swift - In place of a request button without #meshwx
          public static let channel = L10n.tr("Weather", "weather.request.blocked.channel", fallback: "Add #meshwx to your radio to ask")
          /// Location: WeatherCopy.swift - In place of a request button on old firmware
          public static let firmware = L10n.tr("Weather", "weather.request.blocked.firmware", fallback: "Your radio's firmware can't ask for weather")
          /// Location: WeatherCopy.swift - In place of a request button with no weather radio
          public static let noBot = L10n.tr("Weather", "weather.request.blocked.noBot", fallback: "No weather radio to ask yet")
          /// Location: WeatherCopy.swift - In place of a request button for a weather radio heard without an advert
          public static let notAnnounced = L10n.tr("Weather", "weather.request.blocked.notAnnounced", fallback: "Can't ask until it announces itself")
          /// Location: WeatherCopy.swift - In place of a request button with your radio not connected, %@ is the weather radio's name
          public static func offline(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.blocked.offline", String(describing: p1), fallback: "Connect your radio to ask %@")
          }
        }
        public enum NotAvailable {
          /// Location: WeatherCopy.swift - The radio is rate limited, %@ is its name
          public static func busy(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.busy", String(describing: p1), fallback: "%@ is busy, try again in a few minutes")
          }
          /// Location: WeatherCopy.swift - The radio reported an error, %@ is its name
          public static func error(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.error", String(describing: p1), fallback: "%@ had an error")
          }
          /// Location: WeatherCopy.swift - The radio has no data, %@ is its name
          public static func noData(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.noData", String(describing: p1), fallback: "%@ has no data for that yet")
          }
          /// Location: WeatherCopy.swift - The radio declined for an unknown reason, %@ is its name
          public static func other(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.other", String(describing: p1), fallback: "%@ can't answer that")
          }
          /// Location: WeatherCopy.swift - The radio did not recognize the place, %@ is its name
          public static func unknownPlace(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.unknownPlace", String(describing: p1), fallback: "%@ didn't recognize that place")
          }
          /// Location: WeatherCopy.swift - The radio does not support the request, %@ is its name
          public static func unsupported(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.request.notAvailable.unsupported", String(describing: p1), fallback: "%@ can't do that")
          }
        }
      }
      public enum RequestName {
        /// Location: WeatherCopy.swift - Name of a request for every active warning
        public static let activeWarnings = L10n.tr("Weather", "weather.requestName.activeWarnings", fallback: "Active warnings")
        /// Location: WeatherCopy.swift - Name of a request for the radio's alert list
        public static let alertList = L10n.tr("Weather", "weather.requestName.alertList", fallback: "Alert list")
        /// Location: WeatherCopy.swift - Name of a request for the national alert map
        public static let areaMap = L10n.tr("Weather", "weather.requestName.areaMap", fallback: "National alert map")
        /// Location: WeatherCopy.swift - Name of a request for the national alert map including advisories
        public static let areaMapAll = L10n.tr("Weather", "weather.requestName.areaMapAll", fallback: "National alert map · with advisories")
        /// Location: WeatherCopy.swift - Name of a request for an alert map of some states. %@ is a list of state names
        public static func areaMapStates(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.areaMapStates", String(describing: p1), fallback: "Alert map · %@")
        }
        /// Location: WeatherCopy.swift - The same, including advisories. %@ is a list of state names
        public static func areaMapStatesAll(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.areaMapStatesAll", String(describing: p1), fallback: "Alert map · %@ · with advisories")
        }
        /// Location: WeatherCopy.swift - Name of a request for warnings naming one area, %@ is a county or zone code like TXZ192
        public static func areaWarnings(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.areaWarnings", String(describing: p1), fallback: "Alerts for %@")
        }
        /// Location: WeatherCopy.swift - Name of a request asking the radio what it covers
        public static let coverage = L10n.tr("Weather", "weather.requestName.coverage", fallback: "What it covers")
        /// Location: WeatherCopy.swift - Name of a request for a forecast, %@ is a place or forecast point
        public static func forecast(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.forecast", String(describing: p1), fallback: "Forecast for %@")
        }
        /// Location: WeatherCopy.swift - Name of a request for a forecast at a coordinate. %@ is the coordinate that was asked about
        public static func forecastAt(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.forecastAt", String(describing: p1), fallback: "Forecast for %@")
        }
        /// Location: WeatherCopy.swift - Name of a request for the coded current conditions
        public static let metar = L10n.tr("Weather", "weather.requestName.metar", fallback: "METAR")
        /// Location: WeatherCopy.swift - Name of a request for the packets of an answer that never arrived. %@ is what the answer was
        public static func parts(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.parts", String(describing: p1), fallback: "Missing parts of %@")
        }
        /// Location: WeatherCopy.swift - The same, for an answer this app cannot name
        public static let partsGeneric = L10n.tr("Weather", "weather.requestName.partsGeneric", fallback: "Missing parts")
        /// Location: WeatherCopy.swift - Name of a request for the hourly station readings
        public static let readings = L10n.tr("Weather", "weather.requestName.readings", fallback: "Station readings")
        /// Location: WeatherCopy.swift - Name of a request for one station, %@ is an airport code like KAUS
        public static func stationReading(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.stationReading", String(describing: p1), fallback: "Readings for %@")
        }
        /// Location: WeatherCopy.swift - Name of a request for the coded airport forecast
        public static let taf = L10n.tr("Weather", "weather.requestName.taf", fallback: "TAF")
        /// Location: WeatherCopy.swift - Name of a request for a warning's full text, %@ is the alert's name like "Tornado Warning"
        public static func warningText(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.warningText", String(describing: p1), fallback: "Full text of %@")
        }
        /// Location: WeatherCopy.swift - A request and what it named. %1$@ is what was asked for, %2$@ its subject like a state, an office or an airport code
        public static func withSubject(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.requestName.withSubject", String(describing: p1), String(describing: p2), fallback: "%1$@ · %2$@")
        }
      }
      public enum Requests {
        /// Location: WeatherRadioView.swift - Row opening the whole request log, %lld is how many it holds
        public static func all(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.requests.all", p1, fallback: "All requests (%lld)")
        }
        /// Location: WeatherRadioView.swift - How a request ended: the answer arrived
        public static let answered = L10n.tr("Weather", "weather.requests.answered", fallback: "answered")
        /// Location: WeatherRadioView.swift - Footer under the requests this phone sent
        public static let footer = L10n.tr("Weather", "weather.requests.footer", fallback: "What this phone asked for. Every answer was broadcast, so everyone listening got it too.")
        /// Location: WeatherRadioView.swift - How a request ended: nothing came back
        public static let noAnswer = L10n.tr("Weather", "weather.requests.noAnswer", fallback: "no answer")
        /// Location: WeatherRadioView.swift - Shown when this phone has asked for nothing
        public static let `none` = L10n.tr("Weather", "weather.requests.none", fallback: "This phone hasn't asked for anything yet.")
        /// Location: WeatherRadioView.swift - How a request ended: the radio said it can't serve it
        public static let notAvailable = L10n.tr("Weather", "weather.requests.notAvailable", fallback: "not available")
        /// Location: WeatherRadioView.swift - A request still on the air
        public static let pending = L10n.tr("Weather", "weather.requests.pending", fallback: "waiting for an answer")
        /// Location: WeatherRadioView.swift - How a request ended: your own radio would not send it
        public static let refused = L10n.tr("Weather", "weather.requests.refused", fallback: "your radio couldn't send it")
      }
      public enum Section {
        /// Location: WeatherToolView.swift - What the Now / Map / Alerts switch chooses, for VoiceOver
        public static let label = L10n.tr("Weather", "weather.section.label", fallback: "Weather view")
        /// Location: WeatherToolView.swift - Second view: the alert map
        public static let map = L10n.tr("Weather", "weather.section.map", fallback: "Map")
        /// Location: WeatherToolView.swift - First view: the weather at a place now
        public static let now = L10n.tr("Weather", "weather.section.now", fallback: "Now")
      }
      public enum Sky {
        /// Location: WeatherFormatting.swift - Sky condition
        public static let broken = L10n.tr("Weather", "weather.sky.broken", fallback: "Mostly cloudy")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let clear = L10n.tr("Weather", "weather.sky.clear", fallback: "Clear")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let drizzle = L10n.tr("Weather", "weather.sky.drizzle", fallback: "Drizzle")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let dust = L10n.tr("Weather", "weather.sky.dust", fallback: "Blowing dust")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let few = L10n.tr("Weather", "weather.sky.few", fallback: "Mostly clear")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let fog = L10n.tr("Weather", "weather.sky.fog", fallback: "Fog")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let haze = L10n.tr("Weather", "weather.sky.haze", fallback: "Haze")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let mist = L10n.tr("Weather", "weather.sky.mist", fallback: "Mist")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let overcast = L10n.tr("Weather", "weather.sky.overcast", fallback: "Overcast")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let rain = L10n.tr("Weather", "weather.sky.rain", fallback: "Rain")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let scattered = L10n.tr("Weather", "weather.sky.scattered", fallback: "Partly cloudy")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let smoke = L10n.tr("Weather", "weather.sky.smoke", fallback: "Smoke")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let snow = L10n.tr("Weather", "weather.sky.snow", fallback: "Snow")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let squall = L10n.tr("Weather", "weather.sky.squall", fallback: "Squalls")
        /// Location: WeatherFormatting.swift - Sky condition
        public static let thunderstorm = L10n.tr("Weather", "weather.sky.thunderstorm", fallback: "Thunderstorm")
      }
      public enum Source {
        /// Location: WeatherReportsView.swift, WeatherForecastSection.swift, WeatherAlertDetailView.swift - Where the weather radio got the data: off its own satellite dish. Nothing is shown when the radio doesn't say.
        public static let goes = L10n.tr("Weather", "weather.source.goes", fallback: "Via GOES satellite")
        /// Location: WeatherReportsView.swift, WeatherForecastSection.swift, WeatherAlertDetailView.swift - Where the weather radio got the data: fetched over the internet
        public static let internet = L10n.tr("Weather", "weather.source.internet", fallback: "Via internet")
        /// Location: WeatherReportsView.swift, WeatherForecastSection.swift, WeatherAlertDetailView.swift - Where the weather radio got the data: built from both the satellite and the internet
        public static let mixed = L10n.tr("Weather", "weather.source.mixed", fallback: "Via GOES and internet")
      }
      public enum Station {
        /// Location: WeatherStationsView.swift - Section with METAR and TAF
        public static let airportReports = L10n.tr("Weather", "weather.station.airportReports", fallback: "Airport reports (coded)")
        /// Location: WeatherStationsView.swift - Reading field
        public static let dewPoint = L10n.tr("Weather", "weather.station.dewPoint", fallback: "Dew point")
        /// Location: WeatherStationsView.swift - Reading field
        public static let feelsLike = L10n.tr("Weather", "weather.station.feelsLike", fallback: "Feels like")
        /// Location: WeatherStationsView.swift - Reading field
        public static let humidity = L10n.tr("Weather", "weather.station.humidity", fallback: "Humidity")
        /// Location: WeatherStationsView.swift - Pressure value, %@ is inches of mercury
        public static func inchesOfMercury(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.station.inchesOfMercury", String(describing: p1), fallback: "%@ inHg")
        }
        /// Location: WeatherStationsView.swift - Station screen with no reading received yet
        public static let nothingHeld = L10n.tr("Weather", "weather.station.nothingHeld", fallback: "No reading from this station yet.")
        /// Location: WeatherStationsView.swift - Why a station's reading is old: the radio's hourly report does not carry it
        public static let notInBatch = L10n.tr("Weather", "weather.station.notInBatch", fallback: "Answered on request, not in the hourly batch")
        /// Location: WeatherStationsView.swift - Percent value, %lld is percent
        public static func percent(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.station.percent", p1, fallback: "%lld%%")
        }
        /// Location: WeatherStationsView.swift - Reading field
        public static let pressure = L10n.tr("Weather", "weather.station.pressure", fallback: "Pressure")
        /// Location: WeatherStationsView.swift - Reading field
        public static let sky = L10n.tr("Weather", "weather.station.sky", fallback: "Sky")
        /// Location: WeatherStationsView.swift - Reading field
        public static let temperature = L10n.tr("Weather", "weather.station.temperature", fallback: "Temperature")
        /// Location: WeatherStationsView.swift - Reading field
        public static let visibility = L10n.tr("Weather", "weather.station.visibility", fallback: "Visibility")
        /// Location: WeatherStationsView.swift - Reading field
        public static let wind = L10n.tr("Weather", "weather.station.wind", fallback: "Wind")
      }
      public enum Stations {
        /// Location: WeatherStationsView.swift - Section of stations from single-station answers seen on the channel; never says who asked
        public static let answers = L10n.tr("Weather", "weather.stations.answers", fallback: "From answers on the channel")
        /// Location: WeatherStationsView.swift - When a reading was taken, %@ is a time
        public static func asOf(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.stations.asOf", String(describing: p1), fallback: "as of %@")
        }
        /// Location: WeatherStationsView.swift - Row detail when a reading came from another radio, %@ is that radio's name
        public static func fromBot(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.stations.fromBot", String(describing: p1), fallback: "from %@")
        }
        /// Location: WeatherStationsView.swift - Distance from the place. %1$@ is a distance like "3 km NW", %2$@ the place
        public static func fromPlace(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.stations.fromPlace", String(describing: p1), String(describing: p2), fallback: "%1$@ from %2$@")
        }
        /// Location: WeatherStationsView.swift - Stations screen header, %@ is the radio's name
        public static func intro(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.stations.intro", String(describing: p1), fallback: "Airport weather stations. %@ broadcasts their readings every hour.")
        }
        /// Location: WeatherStationsView.swift - Section of stations from the radio's scheduled hourly report
        public static let scheduled = L10n.tr("Weather", "weather.stations.scheduled", fallback: "From the hourly report")
        /// Location: WeatherStationsView.swift - Stations screen title
        public static let title = L10n.tr("Weather", "weather.stations.title", fallback: "Weather stations")
      }
      public enum Tag {
        /// Location: WeatherFormatting.swift - Flood damage tag, %@ is the damage wording
        public static func floodDamage(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.tag.floodDamage", String(describing: p1), fallback: "Flash flood damage: %@")
        }
        /// Location: WeatherFormatting.swift - Flood source tag, %@ is the source wording
        public static func floodSource(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.tag.floodSource", String(describing: p1), fallback: "Flood source: %@")
        }
        /// Location: WeatherFormatting.swift - Hail tag, %@ is inches
        public static func hail(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.tag.hail", String(describing: p1), fallback: "Hail %@ in")
        }
        /// Location: WeatherFormatting.swift - Tornado tag, %@ is the confidence wording
        public static func tornado(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.tag.tornado", String(describing: p1), fallback: "Tornado: %@")
        }
        /// Location: WeatherFormatting.swift - Wind tag, %lld is miles per hour
        public static func wind(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.tag.wind", p1, fallback: "Wind %lld mph")
        }
      }
      public enum Time {
        /// Location: WeatherFormatting.swift - Time ago, %@ is a duration like "2 min"
        public static func ago(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.time.ago", String(describing: p1), fallback: "%@ ago")
        }
        /// Location: WeatherFormatting.swift - Time ago under five seconds
        public static let justNow = L10n.tr("Weather", "weather.time.justNow", fallback: "just now")
        /// Location: WeatherFormatting.swift - Age, %@ is a duration like "3 h"
        public static func old(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.time.old", String(describing: p1), fallback: "%@ old")
        }
        /// Location: WeatherFormatting.swift - Countdown, %@ is a duration like "40 min"
        public static func within(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.time.within", String(describing: p1), fallback: "in %@")
        }
        /// Location: WeatherFormatting.swift - A time yesterday, %@ is a time like "2:00 PM"
        public static func yesterday(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.time.yesterday", String(describing: p1), fallback: "yesterday %@")
        }
      }
      public enum TitleMenu {
        /// Location: WeatherToolView.swift - The title menu's way to the alerts list for the radio's area
        public static let alerts = L10n.tr("Weather", "weather.titleMenu.alerts", fallback: "Alerts")
      }
      public enum TornadoTag {
        /// Location: WeatherFormatting.swift - Tornado tag value
        public static let observed = L10n.tr("Weather", "weather.tornadoTag.observed", fallback: "observed")
        /// Location: WeatherFormatting.swift - Tornado tag value
        public static let possible = L10n.tr("Weather", "weather.tornadoTag.possible", fallback: "possible")
        /// Location: WeatherFormatting.swift - Tornado tag value
        public static let radarIndicated = L10n.tr("Weather", "weather.tornadoTag.radarIndicated", fallback: "radar indicated")
      }
      public enum Traffic {
        /// Location: WeatherTrafficView.swift - Header over the datagram's own facts
        public static let about = L10n.tr("Weather", "weather.traffic.about", fallback: "This datagram")
        /// Location: WeatherTrafficView.swift - The datagram was drained from your radio's queue, not heard live
        public static let backlog = L10n.tr("Weather", "weather.traffic.backlog", fallback: "from the radio's queue")
        /// Location: WeatherTrafficView.swift - Payload length in bytes, %lld is the number
        public static func bytes(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.traffic.bytes", p1, fallback: "%lld B")
        }
        /// Location: WeatherTrafficView.swift - Empties the log
        public static let clear = L10n.tr("Weather", "weather.traffic.clear", fallback: "Clear")
        /// Location: WeatherTrafficView.swift - Body of that confirmation, %lld is how many rows go
        public static func clearMessage(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.traffic.clearMessage", p1, fallback: "This removes the %lld rows this phone kept of what went past on #meshwx. The weather it has stored is not touched.")
        }
        /// Location: WeatherTrafficView.swift - Title of the confirmation for that
        public static let clearTitle = L10n.tr("Weather", "weather.traffic.clearTitle", fallback: "Clear the channel log?")
        /// Location: WeatherTrafficView.swift - The app had already applied this message
        public static let duplicate = L10n.tr("Weather", "weather.traffic.duplicate", fallback: "duplicate")
        /// Location: WeatherTrafficView.swift - Shown while the log is empty
        public static let empty = L10n.tr("Weather", "weather.traffic.empty", fallback: "Nothing heard on this channel yet.")
        /// Location: WeatherTrafficView.swift - Header over what the decoded message says
        public static let fields = L10n.tr("Weather", "weather.traffic.fields", fallback: "What it says")
        /// Location: WeatherTrafficView.swift - The packet carried no path at all: it was flooded to the mesh
        public static let flood = L10n.tr("Weather", "weather.traffic.flood", fallback: "flooded")
        /// Location: WeatherTrafficView.swift - Header over the raw payload
        public static let hex = L10n.tr("Weather", "weather.traffic.hex", fallback: "Bytes")
        /// Location: WeatherTrafficView.swift - How many repeaters the packet passed, %lld is two or more
        public static func hops(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.traffic.hops", p1, fallback: "%lld hops")
        }
        /// Location: WeatherTrafficView.swift - The packet passed one repeater
        public static let hopsOne = L10n.tr("Weather", "weather.traffic.hopsOne", fallback: "1 hop")
        /// Location: WeatherTrafficView.swift - On the detail screen of a datagram the codec could not read
        public static let notDecoded = L10n.tr("Weather", "weather.traffic.notDecoded", fallback: "This app could not read this datagram.")
        /// Location: WeatherTrafficView.swift - Shown in place of the sender for a datagram this phone put on the air
        public static let sent = L10n.tr("Weather", "weather.traffic.sent", fallback: "Sent from this device")
        /// Location: WeatherTrafficView.swift - The radio's counter in a bubble's facts line, %lld is the number
        public static func seq(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.traffic.seq", p1, fallback: "seq %lld")
        }
        /// Location: WeatherTrafficView.swift - Signal-to-noise in a bubble's facts line, %@ is a number like "12"
        public static func snr(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.traffic.snr", String(describing: p1), fallback: "SNR %@ dB")
        }
        /// Location: WeatherTrafficView.swift - Under that title
        public static let subtitle = L10n.tr("Weather", "weather.traffic.subtitle", fallback: "Everything heard on #meshwx, newest at the bottom.")
        /// Location: WeatherTrafficView.swift - Row on the radio page, and the title of the timeline it opens
        public static let title = L10n.tr("Weather", "weather.traffic.title", fallback: "Channel traffic")
        /// Location: WeatherTrafficView.swift - Name over a datagram whose header could not be read far enough to name a radio
        public static let unknownSender = L10n.tr("Weather", "weather.traffic.unknownSender", fallback: "Unknown sender")
        /// Location: WeatherTrafficView.swift - Name over a request this phone sent
        public static let you = L10n.tr("Weather", "weather.traffic.you", fallback: "This phone")
        public enum CancelReason {
          /// Location: WeatherTrafficView.swift - Why an alert ended (spec cancel reason 0)
          public static let cancelled = L10n.tr("Weather", "weather.traffic.cancelReason.cancelled", fallback: "cancelled")
          /// Location: WeatherTrafficView.swift - Cancel reason 1
          public static let expiredEarly = L10n.tr("Weather", "weather.traffic.cancelReason.expiredEarly", fallback: "expired early")
          /// Location: WeatherTrafficView.swift - Cancel reason 2: a stronger alert follows, so nothing improved
          public static let upgraded = L10n.tr("Weather", "weather.traffic.cancelReason.upgraded", fallback: "upgraded")
        }
        public enum Detail {
          /// Location: WeatherTrafficView.swift - The map packet's sweep carries advisories as well as warnings and watches
          public static let advisories = L10n.tr("Weather", "weather.traffic.detail.advisories", fallback: "with advisories")
          /// Location: WeatherTrafficView.swift - How many alerts a list named, %lld is two or more
          public static func alerts(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.traffic.detail.alerts", p1, fallback: "%lld alerts")
          }
          /// Location: WeatherTrafficView.swift - A list naming one alert
          public static let alertsOne = L10n.tr("Weather", "weather.traffic.detail.alertsOne", fallback: "1 alert")
          /// Location: WeatherTrafficView.swift - How many areas one map packet shaded, %lld is two or more
          public static func areas(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.traffic.detail.areas", p1, fallback: "%lld areas")
          }
          /// Location: WeatherTrafficView.swift - One map packet shading one area
          public static let areasOne = L10n.tr("Weather", "weather.traffic.detail.areasOne", fallback: "1 area")
          /// Location: WeatherTrafficView.swift - A forecast for a point the radio picked, which this app's tables cannot name
          public static let botPoint = L10n.tr("Weather", "weather.traffic.detail.botPoint", fallback: "point chosen by the bot")
          /// Location: WeatherTrafficView.swift - The radio dropped entries or text to make the message fit
          public static let cut = L10n.tr("Weather", "weather.traffic.detail.cut", fallback: "cut to fit")
          /// Location: WeatherTrafficView.swift - A map packet belonging to a sweep of the whole country
          public static let national = L10n.tr("Weather", "weather.traffic.detail.national", fallback: "the whole country")
          /// Location: WeatherTrafficView.swift - How many Weather Service offices a coverage statement named, %lld is two or more
          public static func offices(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.traffic.detail.offices", p1, fallback: "%lld offices")
          }
          /// Location: WeatherTrafficView.swift - A coverage statement naming one office
          public static let officesOne = L10n.tr("Weather", "weather.traffic.detail.officesOne", fallback: "1 office")
          /// Location: WeatherTrafficView.swift - Which packet of a multi-packet answer this is. %1$lld is its number, %2$lld how many there are
          public static func part(_ p1: Int, _ p2: Int) -> String {
            return L10n.tr("Weather", "weather.traffic.detail.part", p1, p2, fallback: "part %1$lld of %2$lld")
          }
          /// Location: WeatherTrafficView.swift - A map packet of a sweep covering some states, where this packet does not carry which
          public static let scopedUnknown = L10n.tr("Weather", "weather.traffic.detail.scopedUnknown", fallback: "scoped, states not in this packet")
          /// Location: WeatherTrafficView.swift - How many stations a readings message carried, %lld is two or more
          public static func stations(_ p1: Int) -> String {
            return L10n.tr("Weather", "weather.traffic.detail.stations", p1, fallback: "%lld stations")
          }
          /// Location: WeatherTrafficView.swift - A readings message for one station
          public static let stationsOne = L10n.tr("Weather", "weather.traffic.detail.stationsOne", fallback: "1 station")
        }
        public enum Field {
          /// Location: WeatherTrafficView.swift - The MeshCore data type the datagram was sent under
          public static let dataType = L10n.tr("Weather", "weather.traffic.field.dataType", fallback: "Data type")
          /// Location: WeatherTrafficView.swift - Which radio sent it
          public static let from = L10n.tr("Weather", "weather.traffic.field.from", fallback: "From")
          /// Location: WeatherTrafficView.swift - How many repeaters it passed through
          public static let hops = L10n.tr("Weather", "weather.traffic.field.hops", fallback: "Hops")
          /// Location: WeatherTrafficView.swift - The radio's own counter for this message
          public static let seq = L10n.tr("Weather", "weather.traffic.field.seq", fallback: "Sequence")
          /// Location: WeatherTrafficView.swift - Signal-to-noise of the received packet
          public static let signal = L10n.tr("Weather", "weather.traffic.field.signal", fallback: "Signal")
          /// Location: WeatherTrafficView.swift - How many bytes of airtime it took
          public static let size = L10n.tr("Weather", "weather.traffic.field.size", fallback: "Size")
          /// Location: WeatherTrafficView.swift - Which channel slot it arrived on
          public static let slot = L10n.tr("Weather", "weather.traffic.field.slot", fallback: "Channel slot")
          /// Location: WeatherTrafficView.swift - The message type nibble the header carries
          public static let type = L10n.tr("Weather", "weather.traffic.field.type", fallback: "Message type")
          /// Location: WeatherTrafficView.swift - When this phone heard or sent it
          public static let when = L10n.tr("Weather", "weather.traffic.field.when", fallback: "Time")
        }
        public enum Reason {
          /// Location: WeatherTrafficView.swift - Reason 3
          public static let botError = L10n.tr("Weather", "weather.traffic.reason.botError", fallback: "bot error")
          /// Location: WeatherTrafficView.swift - Why the radio could not serve a request (spec reason 0)
          public static let noData = L10n.tr("Weather", "weather.traffic.reason.noData", fallback: "no data")
          /// Location: WeatherTrafficView.swift - Any other reason
          public static let other = L10n.tr("Weather", "weather.traffic.reason.other", fallback: "no reason given")
          /// Location: WeatherTrafficView.swift - Reason 4
          public static let rateLimited = L10n.tr("Weather", "weather.traffic.reason.rateLimited", fallback: "asked too recently")
          /// Location: WeatherTrafficView.swift - Reason 1
          public static let unknownLocation = L10n.tr("Weather", "weather.traffic.reason.unknownLocation", fallback: "unknown location")
          /// Location: WeatherTrafficView.swift - Reason 2
          public static let unsupported = L10n.tr("Weather", "weather.traffic.reason.unsupported", fallback: "not supported")
        }
        public enum Title {
          /// Location: WeatherTrafficView.swift - A bubble carrying one packet of an alert map
          public static let areaSweep = L10n.tr("Weather", "weather.traffic.title.areaSweep", fallback: "Alert map")
          /// Location: WeatherTrafficView.swift - A bubble saying an alert has ended
          public static let cancel = L10n.tr("Weather", "weather.traffic.title.cancel", fallback: "Alert ended")
          /// Location: WeatherTrafficView.swift - A bubble carrying the radio's statement of its area
          public static let coverage = L10n.tr("Weather", "weather.traffic.title.coverage", fallback: "What it covers")
          /// Location: WeatherTrafficView.swift - A bubble carrying the list of active alerts
          public static let digest = L10n.tr("Weather", "weather.traffic.title.digest", fallback: "Alert list")
          /// Location: WeatherTrafficView.swift - A bubble carrying a forecast
          public static let forecast = L10n.tr("Weather", "weather.traffic.title.forecast", fallback: "Forecast")
          /// Location: WeatherTrafficView.swift - A bubble saying the radio cannot serve a request
          public static let notAvailable = L10n.tr("Weather", "weather.traffic.title.notAvailable", fallback: "Not available")
          /// Location: WeatherTrafficView.swift - A bubble carrying station readings
          public static let observations = L10n.tr("Weather", "weather.traffic.title.observations", fallback: "Observations")
          /// Location: WeatherTrafficView.swift - A bubble of a message type this app does not know
          public static let otherData = L10n.tr("Weather", "weather.traffic.title.otherData", fallback: "Other data")
          /// Location: WeatherTrafficView.swift - A bubble carrying somebody's request. %@ is the first bytes of their key
          public static func request(_ p1: Any) -> String {
            return L10n.tr("Weather", "weather.traffic.title.request", String(describing: p1), fallback: "Request from %@")
          }
          /// Location: WeatherTrafficView.swift - The same bubble for a request this phone sent
          public static let requestSent = L10n.tr("Weather", "weather.traffic.title.requestSent", fallback: "Request sent")
          /// Location: WeatherTrafficView.swift - A bubble carrying one chunk of a text reply
          public static let text = L10n.tr("Weather", "weather.traffic.title.text", fallback: "Text report")
          /// Location: WeatherTrafficView.swift - A bubble whose bytes the codec could not read
          public static let unreadable = L10n.tr("Weather", "weather.traffic.title.unreadable", fallback: "Unreadable")
          /// Location: WeatherTrafficView.swift - A bubble carrying one alert
          public static let warning = L10n.tr("Weather", "weather.traffic.title.warning", fallback: "Alert")
        }
      }
      public enum Unit {
        /// Location: WeatherFormatting.swift - Duration in days
        public static func days(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.days", p1, fallback: "%lld d")
        }
        /// Location: WeatherFormatting.swift - Distance and compass direction. %1$@ is a distance, %2$@ like "NW"
        public static func distanceDirection(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.unit.distanceDirection", String(describing: p1), String(describing: p2), fallback: "%1$@ %2$@")
        }
        /// Location: WeatherFormatting.swift - Duration in hours
        public static func hours(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.hours", p1, fallback: "%lld h")
        }
        /// Location: WeatherFormatting.swift - Duration in hours and minutes
        public static func hoursMinutes(_ p1: Int, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.unit.hoursMinutes", p1, p2, fallback: "%1$lld h %2$lld min")
        }
        /// Location: WeatherFormatting.swift - Distance in kilometres
        public static func kilometres(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.kilometres", p1, fallback: "%lld km")
        }
        /// Location: WeatherFormatting.swift - Distance in miles, where the phone's region uses them
        public static func miles(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.miles", p1, fallback: "%lld mi")
        }
        /// Location: WeatherFormatting.swift - Duration in minutes
        public static func minutes(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.minutes", p1, fallback: "%lld min")
        }
        /// Location: WeatherFormatting.swift - Duration in seconds
        public static func seconds(_ p1: Int) -> String {
          return L10n.tr("Weather", "weather.unit.seconds", p1, fallback: "%lld s")
        }
        /// Location: WeatherFormatting.swift - Visibility below the smallest whole unit the weather radio sends, %@ is a distance like "1 mi"
        public static func under(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.unit.under", String(describing: p1), fallback: "under %@")
        }
        /// Location: WeatherFormatting.swift - Distance under one kilometre
        public static let underOneKilometre = L10n.tr("Weather", "weather.unit.underOneKilometre", fallback: "under 1 km")
        /// Location: WeatherFormatting.swift - Distance under one mile
        public static let underOneMile = L10n.tr("Weather", "weather.unit.underOneMile", fallback: "under 1 mi")
      }
      public enum Update {
        /// Location: WeatherCopy.swift - What a pull or the Update button will ask for. %1$@ is the radio's name, %2$@ a list like "alert list, readings"
        public static func asks(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.update.asks", String(describing: p1), String(describing: p2), fallback: "Update will ask %1$@ for: %2$@")
        }
        /// Location: WeatherUpdateControl.swift - The one request button on a place or station screen
        public static let button = L10n.tr("Weather", "weather.update.button", fallback: "Update")
        /// Location: WeatherCopy.swift - Nothing worth asking for. %1$@ is the radio's name, %2$@ the time the oldest thing held is current as of
        public static func current(_ p1: Any, _ p2: Any) -> String {
          return L10n.tr("Weather", "weather.update.current", String(describing: p1), String(describing: p2), fallback: "Everything is current · %1$@ %2$@")
        }
        /// Location: WeatherCopy.swift - Nothing worth asking for, with no content time to name
        public static let currentUnknown = L10n.tr("Weather", "weather.update.currentUnknown", fallback: "Everything is current")
        /// Location: WeatherCopy.swift - Nothing sent because the channel just delivered it, which is not the same as being current. %@ is the radio's name at the start of a sentence
        public static func justReceived(_ p1: Any) -> String {
          return L10n.tr("Weather", "weather.update.justReceived", String(describing: p1), fallback: "%@ answered in the last 5 minutes")
        }
        public enum Item {
          /// Location: WeatherCopy.swift - One thing Update asks for, in a list
          public static let alerts = L10n.tr("Weather", "weather.update.item.alerts", fallback: "alert list")
          /// Location: WeatherCopy.swift - One thing Update asks for, outside the radio's own area
          public static let areaAlerts = L10n.tr("Weather", "weather.update.item.areaAlerts", fallback: "alerts for this county and zone")
          /// Location: WeatherCopy.swift - One thing Update asks for, in a list
          public static let coverage = L10n.tr("Weather", "weather.update.item.coverage", fallback: "what it covers")
          /// Location: WeatherCopy.swift - One thing Update asks for, in a list
          public static let forecast = L10n.tr("Weather", "weather.update.item.forecast", fallback: "forecast")
          /// Location: WeatherCopy.swift - One thing Update asks for, in a list
          public static let readings = L10n.tr("Weather", "weather.update.item.readings", fallback: "readings")
        }
      }
      public enum Warning {
        /// Location: WeatherPlacePageView.swift - On a warning card: the warning covers where the phone is
        public static let coversYou = L10n.tr("Weather", "weather.warning.coversYou", fallback: "Covers you")
        /// Location: WeatherPlacePageView.swift - Button on a warning card that opens the warning
        public static let details = L10n.tr("Weather", "weather.warning.details", fallback: "See details")
      }
      public enum Wind {
        /// Location: WeatherFormatting.swift - Wind speed zero
        public static let calm = L10n.tr("Weather", "weather.wind.calm", fallback: "calm")
        /// Location: WeatherFormatting.swift - Wind with a gust, %1$@ is the wind and %2$lld the gust in mph
        public static func gusting(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.wind.gusting", String(describing: p1), p2, fallback: "%1$@ gusting %2$lld")
        }
        /// Location: WeatherFormatting.swift - Wind, %1$@ is a compass point and %2$lld the speed in mph
        public static func speed(_ p1: Any, _ p2: Int) -> String {
          return L10n.tr("Weather", "weather.wind.speed", String(describing: p1), p2, fallback: "%1$@ %2$lld")
        }
      }
    }
  }
  public enum WhatsNew {
    public enum WhatsNew {
      /// Button to dismiss the What's New sheet
      public static let continueButton = L10n.tr("WhatsNew", "whatsNew.continueButton", fallback: "Continue")
      /// Link on the What's New sheet to the full GitHub release notes
      public static let fullReleaseNotes = L10n.tr("WhatsNew", "whatsNew.fullReleaseNotes", fallback: "See all new changes")
      /// What's New - button opening Avi0n's GitHub Sponsors page
      public static let supportButton = L10n.tr("WhatsNew", "whatsNew.supportButton", fallback: "Support Avi0n")
      /// Title of the What's New sheet shown once after an app update
      public static let title = L10n.tr("WhatsNew", "whatsNew.title", fallback: "What's New")
      public enum AdvancedMapFilters {
        /// What's New v1.6 - Advanced map filters, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.advancedMapFilters.description", fallback: "Filter the map by last heard time and hop count. You can pick a preset or set a custom range, and remove a filter from its chip.")
        /// What's New v1.6 - Advanced map filters, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.advancedMapFilters.title", fallback: "Advanced map filters")
      }
      public enum BlocksAndFilters {
        /// What's New v1.7 - Blocks and filters, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.blocksAndFilters.description", fallback: "Hide messages that match a word or phrase. A rule can look at the message, the sender's name, or both, and you choose which chats it applies to. Hidden messages can be seen in Recently Blocked under Settings > Blocks & Filters.")
        /// What's New v1.7 - Blocks and filters, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.blocksAndFilters.title", fallback: "Blocks & Filters")
      }
      public enum BluetoothAndWiFi {
        /// What's New v1.6 - Bluetooth and Wi-Fi, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.bluetoothAndWiFi.description", fallback: "If a radio is on firmware 1.18 or later and paired over both Bluetooth and Wi-Fi, you can switch between them in Connect Device and in Settings > Connection.")
        /// What's New v1.6 - Bluetooth and Wi-Fi, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.bluetoothAndWiFi.title", fallback: "Bluetooth and Wi-Fi")
      }
      public enum Credit {
        /// What's New - credit to Avi0n, who wrote MeshCore One
        public static let body = L10n.tr("WhatsNew", "whatsNew.credit.body", fallback: "DigitainoMesh is an unofficial fork of MeshCore One, shared on TestFlight with a small group. The app is Avi0n's work; this fork only adds a few experiments. If it's useful to you, please support Avi0n.")
        /// What's New - heading of the credit to the app this fork is built on
        public static let title = L10n.tr("WhatsNew", "whatsNew.credit.title", fallback: "Built on MeshCore One")
        /// What's New - link to MeshCore One's own release notes for this version
        public static let upstreamNotes = L10n.tr("WhatsNew", "whatsNew.credit.upstreamNotes", fallback: "What's new in MeshCore One 1.9")
      }
      public enum DirectMessages {
        /// What's New v1.7 - Direct messages, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.directMessages.description", fallback: "Direct messages now try the path 4 times, then flood 4 times. Change Attempts on Path, Flood Attempts, and Fall Back to Flood in Advanced Settings.")
        /// What's New v1.7 - Direct messages, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.directMessages.title", fallback: "Direct messages")
      }
      public enum FasterChatLoading {
        /// What's New v1.5 - Faster chat loading, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.fasterChatLoading.description", fallback: "Opening a chat is up to 90%% faster.")
        /// What's New v1.5 - Faster chat loading, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.fasterChatLoading.title", fallback: "Faster chat loading")
      }
      public enum FavoritesEveryRadio {
        /// What's New v1.6 (fork) - favorites written to every radio carrying the node, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.favoritesEveryRadio.description", fallback: "If your node runs on more than one radio, the app writes your favorites to whichever radio you connect, so they all keep the same ones.")
        /// What's New v1.6 (fork) - favorites written to every radio carrying the node, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.favoritesEveryRadio.title", fallback: "Favorites on every radio")
      }
      public enum ForgetOneRadio {
        /// What's New v1.7 (fork) - forget or reset one radio of several, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.forgetOneRadio.description", fallback: "If your node runs on more than one radio, forgetting or factory resetting one now removes only that radio. Your chats and your other radios stay.")
        /// What's New v1.7 (fork) - forget or reset one radio of several, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.forgetOneRadio.title", fallback: "Forget one radio, keep the rest")
      }
      public enum IPadTabBar {
        /// What's New v1.6 - iPad tab bar, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.iPadTabBar.description", fallback: "iPad is moving the tab icons from the left to the top. This helps us better support all devices including the iPhone Duo.")
        /// What's New v1.6 - iPad tab bar, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.iPadTabBar.title", fallback: "iPad tab bar")
      }
      public enum IPhoneDuo {
        /// What's New v1.6 - iPhone Duo, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.iPhoneDuo.description", fallback: "MC1 is ready for iPhone Duo with resizable layouts.")
        /// What's New v1.6 - iPhone Duo, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.iPhoneDuo.title", fallback: "iPhone Duo")
      }
      public enum LiveActivity {
        /// What's New v1.7 - Live Activity, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.liveActivity.description", fallback: "Unread messages are more prominent and the packets per minute rate is easier to understand.")
        /// What's New v1.7 - Live Activity, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.liveActivity.title", fallback: "Live Activity")
      }
      public enum LiveMap {
        /// What's New v1.8 - Live Map, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.liveMap.description", fallback: "Watch live mesh activity in the new Live Map in the Tools tab. Inspired by packet analyzers such as CoreScope.")
        /// What's New v1.8 - Live Map, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.liveMap.title", fallback: "Live Map")
      }
      public enum LosCoverage {
        /// What's New v1.9 (fork) - Line of Sight coverage map, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.losCoverage.description", fallback: "Pick a point and Line of Sight shades where a radio there should reach. You can type antenna heights and find a repeater by name.")
        /// What's New v1.9 (fork) - Line of Sight coverage map, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.losCoverage.title", fallback: "Line of Sight coverage")
      }
      public enum MaidenheadGrid {
        /// What's New v1.9 - Maidenhead grid, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.maidenheadGrid.description", fallback: "Toggle the Maidenhead grid overlay from the map options menu, and view six-character grid squares in contact and node details.")
        /// What's New v1.9 - Maidenhead grid, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.maidenheadGrid.title", fallback: "Maidenhead grid")
      }
      public enum MessageActions {
        /// What's New v1.9 - Redesigned message actions, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.messageActions.description", fallback: "Long-press a message for a cleaner sheet with reactions at the top, quick replies, and inline path and repeat details.")
        /// What's New v1.9 - Redesigned message actions, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.messageActions.title", fallback: "Redesigned message actions")
      }
      public enum MessageSearch {
        /// What's New v1.9 - Message search, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.messageSearch.description", fallback: "Search across all conversations from the Chats tab, or search inside any open DM, channel, or room to jump straight to a match.")
        /// What's New v1.9 - Message search, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.messageSearch.title", fallback: "Message search")
      }
      public enum MoreChanges {
        /// What's New v1.6 - More changes, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.moreChanges.description", fallback: "Tap \"See all new changes\" below to view the full list of bug fixes and other features.")
        /// What's New v1.6 - More changes, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.moreChanges.title", fallback: "More changes")
      }
      public enum NetworkView {
        /// What's New v1.9 (fork) - Network View, description. The feature is off until turned on from the message sheet.
        public static let description = L10n.tr("WhatsNew", "whatsNew.networkView.description", fallback: "Network View shows how many areas a message reached and how far it went. This comes from the internet, where observers report the messages they hear, not from your radio. Hold a message and tap Network View to turn it on.")
        /// What's New v1.9 (fork) - Network View, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.networkView.title", fallback: "See where your message got to")
      }
      public enum NodeTelemetry {
        /// What's New v1.7 - Node telemetry, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.nodeTelemetry.description", fallback: "Settings > Device Info shows telemetry from the node you are connected to.")
        /// What's New v1.7 - Node telemetry, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.nodeTelemetry.title", fallback: "Node telemetry")
      }
      public enum PathDetails {
        /// What's New v1.5 - Path Details feature, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.pathDetails.description", fallback: "View Path now shows every way a message reached you. When it arrived more than once, tabs above the map switch between the paths.")
        /// What's New v1.5 - Path Details feature, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.pathDetails.title", fallback: "Every path a message took")
      }
      public enum PinnedChats {
        /// What's New v1.6 - Pinned chats, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.pinnedChats.description", fallback: "Pinned chats are now separate from favorites. Pinned chats appear in a Pinned section, and contacts you had already favorited are pinned the first time you open the app.")
        /// What's New v1.6 - Pinned chats, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.pinnedChats.title", fallback: "Pinned chats")
      }
      public enum PixelPaint {
        /// What's New v1.8 - Pixel Paint, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.pixelPaint.description", fallback: "Send and receive pixel photos that only take 1 packet. These are only viewable by other clients that support MCOimg. Pixel paintings in channels send as datagrams, so clients that don't support MCOimg won't see text they can't decode. Direct messages send pixel paintings as regular text messages.")
        /// What's New v1.8 - Pixel Paint, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.pixelPaint.title", fallback: "Pixel Paint")
      }
      public enum QuickReplies {
        /// What's New v1.9 - Quick Replies & Messages, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.quickReplies.description", fallback: "Create customizable reply and message templates with variables like signal strength, path, and grid square. Manage them in Settings > Chats > Quick Replies, and send from message actions or the chat share menu.")
        /// What's New v1.9 - Quick Replies & Messages, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.quickReplies.title", fallback: "Quick Replies & Messages")
      }
      public enum RadarLoops {
        /// What's New v1.5 (fork) - weather radar loops, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.radarLoops.description", fallback: "In Weather, ask for the last hour of radar and play it as a loop.")
        /// What's New v1.5 (fork) - weather radar loops, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.radarLoops.title", fallback: "Radar loops")
      }
      public enum RadioSwap {
        /// What's New v1.5 (fork) - one node on several radios, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.radioSwap.description", fallback: "Use your node on more than one radio. Pick one from the radio list and your chats, contacts and channels come along; the first time, one tap copies your channels and settings across.")
        /// What's New v1.5 (fork) - one node on several radios, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.radioSwap.title", fallback: "Switch radios, keep everything")
      }
      public enum Reactions {
        /// What's New v1.5 (fork) - reactions as tapbacks and who reacted, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.reactions.description", fallback: "Your reactions show as tapbacks on current MeshCore One apps again. Tap a reaction to see who added it.")
        /// What's New v1.5 (fork) - reactions as tapbacks and who reacted, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.reactions.title", fallback: "Reactions that land")
      }
      public enum ReadAndUnread {
        /// What's New v1.6 - Read and unread, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.readAndUnread.description", fallback: "Mark a conversation as read or unread by long pressing on the chat.")
        /// What's New v1.6 - Read and unread, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.readAndUnread.title", fallback: "Read and unread")
      }
      public enum RxLog {
        /// What's New v1.8 - Revamped RX Log, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.rxLog.description", fallback: "Search packets, filter by packet type, and the log no longer moves unless you're at the top.")
        /// What's New v1.8 - Revamped RX Log, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.rxLog.title", fallback: "Revamped RX Log")
      }
      public enum Spruce {
        /// What's New v1.9 - Spruce, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.spruce.description", fallback: "A light and dark theme inspired by a warm cabin in snowy woods. Find it in Settings > Appearance.")
        /// What's New v1.9 - Spruce, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.spruce.title", fallback: "Spruce")
      }
      public enum Watchlist {
        /// What's New v1.8 - Watchlist, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.watchlist.description", fallback: "Add nodes to see their battery and firmware version at a glance in the new Watchlist at the top of the Nodes tab.")
        /// What's New v1.8 - Watchlist, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.watchlist.title", fallback: "Watchlist")
      }
      public enum WeatherBots {
        /// What's New v1.6 (fork) - several weather radios on one channel, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.weatherBots.description", fallback: "When more than one weather radio is on #meshwx, Weather asks the one that covers where you are and names each with its ID, such as WX-AUS 1D04.")
        /// What's New v1.6 (fork) - several weather radios on one channel, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.weatherBots.title", fallback: "Weather from several radios")
      }
      public enum WhoReacted {
        /// What's New v1.5 - Tap a reaction to see who added it, description
        public static let description = L10n.tr("WhatsNew", "whatsNew.whoReacted.description", fallback: "Tap a reaction on a message to see who added it, instead of sending the reaction.")
        /// What's New v1.5 - Tap a reaction to see who added it, title
        public static let title = L10n.tr("WhatsNew", "whatsNew.whoReacted.title", fallback: "Who reacted")
      }
    }
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
