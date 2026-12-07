// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addAddress => 'Address';

  @override
  String get addChecking => 'Checking the address';

  @override
  String get addErrorCertificate => 'The certificate of this address is not valid, so the app does not connect.';

  @override
  String get addErrorEmpty => 'Type the address first.';

  @override
  String get addErrorHttp => 'The app only connects over https.';

  @override
  String get addErrorInvalid => 'This is not an address. Type it like pbx.example.com.';

  @override
  String get addErrorNetwork => 'The address cannot be reached. Check it and the connection.';

  @override
  String get addErrorNotNeopbx => 'No NeoPBX answers at this address.';

  @override
  String get addText => 'Type the address of your phone system. Your administrator can tell you what it is.';

  @override
  String get answer => 'Answer';

  @override
  String get askFirst => 'Ask first';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Back to the call';

  @override
  String get barSettings => 'Settings';

  @override
  String barSystem(String name) {
    return 'Phone system: $name. Switch';
  }

  @override
  String get call => 'Call';

  @override
  String get callAddNow => 'Add to call';

  @override
  String get callAddPerson => 'Add person';

  @override
  String get callAddTitle => 'Add a person to the call';

  @override
  String callCalledYou(String number) {
    return 'Called you from $number';
  }

  @override
  String get callControls => 'Call controls';

  @override
  String get callFindColleague => 'Find a colleague';

  @override
  String get callGood => 'Good connection';

  @override
  String get callHangUp => 'Hang up';

  @override
  String callHeldRow(String name) {
    return '$name, on hold. Swap to this call';
  }

  @override
  String get callHereNow => 'This call is here now';

  @override
  String get callHoldAnswer => 'Hold and answer';

  @override
  String callIncomingFrom(String name) {
    return 'Incoming call from $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Incoming on $line';
  }

  @override
  String get callJoin => 'Join';

  @override
  String get callMicOpen => 'Open phone settings';

  @override
  String get callMicText =>
      'NeoPBX needs the microphone to make and take calls. Turn on Microphone for NeoPBX in the phone’s settings, then come back.';

  @override
  String get callMicTitle => 'Allow the microphone';

  @override
  String get callMove => 'Move this call';

  @override
  String get callMoveBack => 'Move back to this phone';

  @override
  String get callMoveCall => 'Move call';

  @override
  String get callNoise => 'Noise suppression';

  @override
  String callNowOn(String device) {
    return 'Now on $device';
  }

  @override
  String callOnHold(String time) {
    return 'On hold $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'On $line from $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Reconnecting, $seconds s';
  }

  @override
  String get callReply => 'Reply with a message';

  @override
  String get callReplyBusy => 'I’m on another call. Please leave a message.';

  @override
  String get callReplyChat => 'Can you send me a chat message?';

  @override
  String get callReplyLater => 'I’ll call you back in a few minutes.';

  @override
  String get callReplyOwn => 'Or write your own';

  @override
  String get callReplySend => 'Send and decline';

  @override
  String callReplyTitle(String name) {
    return 'Reply to $name';
  }

  @override
  String get callResume => 'Resume';

  @override
  String get callSecondCall => 'Second call';

  @override
  String get callSendNow => 'Send now';

  @override
  String get callSendVoicemail => 'Send to voicemail';

  @override
  String get callSwap => 'Swap';

  @override
  String get callTonesSent => 'Tones sent';

  @override
  String get callTransfer => 'Transfer';

  @override
  String callTransferTitle(String name) {
    return 'Transfer $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Weak connection';

  @override
  String get callWeakNote => 'Weak connection: your network is losing audio';

  @override
  String callWith(String name) {
    return 'Call with $name';
  }

  @override
  String callYouCalled(String number) {
    return 'You called $number';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Attach files';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'No camera is available on this device.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Choose a file';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Choose a photo';

  @override
  String get chatClose => 'Mark dealt with';

  @override
  String get chatCloseText => 'It leaves the open lists. A new message of the person starts a new conversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Mark $title dealt with?';
  }

  @override
  String get chatClosedDone => 'The conversation was marked dealt with.';

  @override
  String get chatClosedNotice => 'This conversation was dealt with. Open it again to answer.';

  @override
  String get chatContactOptedOut => 'Does not want messages (STOP)';

  @override
  String get chatConversationActions => 'Conversation actions';

  @override
  String get chatConversations => 'Conversations';

  @override
  String get chatCopied => 'Copied to clipboard';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatDayToday => 'Today';

  @override
  String get chatDayYesterday => 'Yesterday';

  @override
  String get chatDelete => 'Delete';

  @override
  String get chatDeleteMessage => 'Delete message';

  @override
  String get chatDeleteMessageText =>
      'Everyone in the conversation sees that a message was deleted. Its text and files are gone.';

  @override
  String get chatDeleteMessageTitle => 'Delete this message?';

  @override
  String get chatDeleteText => 'Every message and file of the conversation is deleted for everyone.';

  @override
  String chatDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Delivered';

  @override
  String get chatDeliveryFailed => 'Not delivered';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Sent';

  @override
  String get chatDepartment => 'Department';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Draft: $text';
  }

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatEdited => 'changed';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => 'Chats with your colleagues and messages from outside show up here.';

  @override
  String get chatEmptyTitle => 'No conversations yet';

  @override
  String get chatExtension => 'Extension';

  @override
  String get chatFileOpenFailed => 'The file could not be opened.';

  @override
  String chatFileTooLarge(String max) {
    return 'The file is larger than $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'This file type is not allowed.';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'At most $max files per message.';
  }

  @override
  String get chatForbidden => 'You do not have permission for this.';

  @override
  String get chatGroupTitle => 'Name of the group';

  @override
  String get chatLeave => 'Leave';

  @override
  String get chatLeaveText => 'You no longer see the group and its messages.';

  @override
  String chatLeaveTitle(String title) {
    return 'Leave $title?';
  }

  @override
  String get chatLinkOpenFailed => 'The link could not be opened.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Load older messages';

  @override
  String get chatLoadingConversations => 'Loading conversations.';

  @override
  String get chatLoadingMembers => 'Loading members.';

  @override
  String get chatLoadingMessages => 'Loading messages.';

  @override
  String get chatLoadingPeople => 'Loading people.';

  @override
  String chatLost(String title) {
    return 'You no longer see the conversation $title.';
  }

  @override
  String get chatMakeAdmin => 'Make admin';

  @override
  String get chatMakeMember => 'Make member';

  @override
  String get chatMakeOwner => 'Hand the group on';

  @override
  String chatMemberActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get chatMembers => 'Members';

  @override
  String chatMembersCount(String count) {
    return 'Members: $count';
  }

  @override
  String get chatMembersFailed => 'The members could not be loaded.';

  @override
  String chatMembersTitle(String title) {
    return 'Members of $title';
  }

  @override
  String get chatMessageActions => 'Message actions';

  @override
  String get chatMessageDeleted => 'This message was deleted.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Messages';

  @override
  String get chatMute => 'Mute';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'New conversation';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'New message';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'New conversation';

  @override
  String get chatNoConversation => 'No conversation open';

  @override
  String get chatNoConversationsFiltered => 'No conversation matches.';

  @override
  String get chatNoMembers => 'No members.';

  @override
  String get chatNoMessages => 'No messages yet. Write the first one.';

  @override
  String get chatNoPeople => 'There is nobody you can chat with yet.';

  @override
  String get chatNoPeopleFound => 'Nobody matches.';

  @override
  String get chatNoPermission => 'You don\'t have permission to do this. Ask an administrator.';

  @override
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => 'Chat messages';

  @override
  String get chatNotificationReply => 'Reply';

  @override
  String get chatNotificationReplyHint => 'Write a reply';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Waiting for connection';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Open';

  @override
  String get chatOpenFile => 'Open file';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return 'Details for $name';
  }

  @override
  String get chatPick => 'Pick a conversation from the list.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Quick replies';

  @override
  String get chatReadOnlyNotice => 'Take the conversation to answer.';

  @override
  String chatRemoveFile(String name) {
    return 'Remove $name';
  }

  @override
  String get chatRemoveMember => 'Remove';

  @override
  String get chatRemoveMemberText => 'They no longer see the group and its messages.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get chatRename => 'Rename';

  @override
  String get chatRenameTitle => 'Rename the group';

  @override
  String get chatReopen => 'Open again';

  @override
  String get chatReply => 'Reply';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Try again';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Save file';

  @override
  String get chatSearchConversations => 'Search conversations';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Seen';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => 'All';

  @override
  String get chatShowClosed => 'Closed';

  @override
  String get chatShowExternal => 'Customers';

  @override
  String get chatShowLabel => 'Show';

  @override
  String get chatShowMine => 'Mine';

  @override
  String get chatShowTeam => 'Team';

  @override
  String get chatShowWaiting => 'Waiting';

  @override
  String get chatSignedOut => 'Sign in again to read and send messages.';

  @override
  String get chatSmsFirstMessage => 'First message';

  @override
  String get chatSmsFrom => 'Send from';

  @override
  String get chatSmsTo => 'To number';

  @override
  String get chatSmsToHint => 'As you dial it, such as 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS to $number';
  }

  @override
  String get chatSomeone => 'Someone';

  @override
  String get chatStart => 'Start';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Taken';

  @override
  String get chatStateClosed => 'Closed';

  @override
  String get chatStateWaiting => 'Waiting';

  @override
  String chatSystemClosed(String name) {
    return '$name marked the conversation dealt with.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Closed after $days days without a message.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name wants messages again.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name asked for no more messages.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name started the group $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name renamed the group to $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name added $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name left the group.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name removed $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name made $member an admin.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name made $member a member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name handed the group to $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name opened the conversation again.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name took the conversation.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sent the conversation back to $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name handed the conversation to $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Take';

  @override
  String get chatTakePhoto => 'Take a photo';

  @override
  String chatTakenBy(String name) {
    return 'with $name';
  }

  @override
  String chatTooLong(String max) {
    return 'The message is longer than $max characters.';
  }

  @override
  String get chatTranscriptHint => 'Leave it empty to send no mail.';

  @override
  String get chatTranscriptTo => 'Mail the transcript to';

  @override
  String get chatTransfer => 'Hand on';

  @override
  String chatTransferBack(String name) {
    return 'Back to $name, where the first who answers takes it';
  }

  @override
  String get chatTransferFailed => 'The conversation could not be handed on.';

  @override
  String chatTransferTitle(String title) {
    return 'Hand on $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'People typing: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name is typing.';
  }

  @override
  String get chatUnmute => 'Unmute';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return 'Uploading, $percent%';
  }

  @override
  String get chatWriteMessage => 'Write a message';

  @override
  String get chatYou => 'You';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonNobodyMatches => 'Nobody matches.';

  @override
  String get decline => 'Decline';

  @override
  String dialCallAgain(String name, String number) {
    return 'Call $name again, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Call $name';
  }

  @override
  String get dialErase => 'Delete the last character';

  @override
  String dialExtension(String number) {
    return 'Extension $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Call, fills in $name';
  }

  @override
  String get dialHash => 'Hash';

  @override
  String get dialNothingTyped => 'Nothing typed';

  @override
  String get dialPad => 'Dial pad';

  @override
  String get dialPlaceholder => 'Type a name or number';

  @override
  String get dialPlus => 'Add a plus sign';

  @override
  String get dialStar => 'Star';

  @override
  String get hold => 'Hold';

  @override
  String get keypad => 'Keypad';

  @override
  String get microphone => 'Microphone';

  @override
  String get mute => 'Mute';

  @override
  String get password => 'Password';

  @override
  String get recentEmptyText => 'Calls you make and take on any of your devices show up here.';

  @override
  String get recentEmptyTitle => 'No calls yet';

  @override
  String get recentOpenDialPad => 'Open the dial pad';

  @override
  String get record => 'Record';

  @override
  String get recoveryCode => 'Recovery code';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsClose => 'Close settings';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsRemove => 'Remove from this phone';

  @override
  String get settingsRemoveText => 'The app signs out and forgets this phone system. You can add it again later.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get settingsSameAsPhone => 'Same as the phone';

  @override
  String get settingsSignInAgain => 'Sign in again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText => 'Open your authenticator app and enter the six digits it shows for this phone system.';

  @override
  String get signInCodeTitle => 'Enter the code';

  @override
  String get signInErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get signInMustEnrol =>
      'Your phone system asks for a second factor first. Set one up in the web console, then sign in here.';

  @override
  String get signInOtherAddress => 'Use another address';

  @override
  String signInProvider(String name) {
    return 'Sign in with $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'The sign-in through $name did not finish.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'This phone system cannot sign the app in through $name yet. Sign in with your password, or ask your administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Sign in to $name';
  }

  @override
  String get signInUseAppCode => 'Use the code from the app';

  @override
  String get signInUseRecovery => 'Use a recovery code';

  @override
  String get signOut => 'Sign out';

  @override
  String get speaker => 'Speaker';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusAvailableDetail => 'Calls ring on all your devices';

  @override
  String get statusAway => 'Away';

  @override
  String get statusAwayDetail => 'Calls still ring, the team sees you are away';

  @override
  String statusChange(String status) {
    return 'Your status: $status. Change status';
  }

  @override
  String get statusDnd => 'Do not disturb';

  @override
  String get statusDndDetail => 'Calls go to voicemail';

  @override
  String get statusTitle => 'Your status';

  @override
  String get systemsAdd => 'Add a phone system';

  @override
  String systemsDetail(String name, String number) {
    return '$name, extension $number';
  }

  @override
  String get systemsHeading => 'Phone systems';

  @override
  String get systemsSignedOut => 'Signed out';

  @override
  String get systemsTitle => 'Phone system';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recent';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Voicemail';

  @override
  String get teamEmptyText => 'Your colleagues and their status show up here.';

  @override
  String get teamEmptyTitle => 'No colleagues to show';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get username => 'Username';

  @override
  String get voicemailEmptyText => 'Messages for you and the mailboxes you may hear show up here.';

  @override
  String get voicemailEmptyTitle => 'No messages';
}
