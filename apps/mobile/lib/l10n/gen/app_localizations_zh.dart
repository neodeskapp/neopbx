// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get addAddress => '地址';

  @override
  String get addChecking => '正在检查地址';

  @override
  String get addErrorCertificate => '此地址的证书无效，因此应用不会连接。';

  @override
  String get addErrorEmpty => '请先输入地址。';

  @override
  String get addErrorHttp => '应用只通过 https 连接。';

  @override
  String get addErrorInvalid => '这不是地址。请按 pbx.example.com 的格式输入。';

  @override
  String get addErrorNetwork => '无法访问该地址。请检查地址和网络连接。';

  @override
  String get addErrorNotNeopbx => '此地址没有 NeoPBX 应答。';

  @override
  String get addText => '输入你的电话系统的地址。你的管理员可以告诉你。';

  @override
  String get answer => '接听';

  @override
  String get askFirst => '先询问';

  @override
  String get audio => '音频';

  @override
  String get backToCall => '返回通话';

  @override
  String get barSettings => '设置';

  @override
  String barSystem(String name) {
    return '电话系统：$name。切换';
  }

  @override
  String get call => '呼叫';

  @override
  String get callAddNow => '添加到通话';

  @override
  String get callAddPerson => '添加人员';

  @override
  String get callAddTitle => '向通话添加人员';

  @override
  String callCalledYou(String number) {
    return '从 $number 给你打了电话';
  }

  @override
  String get callControls => '通话控制';

  @override
  String get callFindColleague => '查找同事';

  @override
  String get callGood => '连接良好';

  @override
  String get callHangUp => '挂断';

  @override
  String callHeldRow(String name) {
    return '$name，保持中。切换到此通话';
  }

  @override
  String get callHereNow => '此通话现在在这里';

  @override
  String get callHoldAnswer => '保持并接听';

  @override
  String callIncomingFrom(String name) {
    return '$name 的来电';
  }

  @override
  String callIncomingOn(String line) {
    return '来自 $line 的来电';
  }

  @override
  String get callJoin => '合并';

  @override
  String get callMicOpen => '打开手机设置';

  @override
  String get callMicText => 'NeoPBX 需要麦克风来拨打和接听电话。请在手机设置中为 NeoPBX 打开麦克风，然后返回。';

  @override
  String get callMicTitle => '允许使用麦克风';

  @override
  String get callMove => '转移此通话';

  @override
  String get callMoveBack => '移回这部手机';

  @override
  String get callMoveCall => '转移通话';

  @override
  String get callNoise => '降噪';

  @override
  String callNowOn(String device) {
    return '现在在 $device';
  }

  @override
  String callOnHold(String time) {
    return '保持中 $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '在 $line，来自 $number';
  }

  @override
  String callReconnecting(String seconds) {
    return '正在重新连接，$seconds 秒';
  }

  @override
  String get callReply => '用消息回复';

  @override
  String get callReplyBusy => '我正在通话中。请留言。';

  @override
  String get callReplyChat => '你能给我发聊天消息吗？';

  @override
  String get callReplyLater => '我几分钟后给你回电。';

  @override
  String get callReplyOwn => '或自己写';

  @override
  String get callReplySend => '发送并拒绝';

  @override
  String callReplyTitle(String name) {
    return '回复 $name';
  }

  @override
  String get callResume => '恢复';

  @override
  String get callSecondCall => '第二个来电';

  @override
  String get callSendNow => '立即转接';

  @override
  String get callSendVoicemail => '转到语音信箱';

  @override
  String get callSwap => '切换';

  @override
  String get callTonesSent => '已发送的音调';

  @override
  String get callTransfer => '转接';

  @override
  String callTransferTitle(String name) {
    return '转接 $name';
  }

  @override
  String get callVideo => '视频';

  @override
  String get callWeak => '连接较弱';

  @override
  String get callWeakNote => '连接较弱：你的网络正在丢失音频';

  @override
  String callWith(String name) {
    return '与 $name 通话';
  }

  @override
  String callYouCalled(String number) {
    return '你拨打了 $number';
  }

  @override
  String get cancel => '取消';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => '添加附件';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => '此设备没有可用的摄像头。';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => '选择文件';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => '选择照片';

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
  String get chatConversations => '会话';

  @override
  String get chatCopied => '已复制到剪贴板';

  @override
  String get chatCopy => '复制';

  @override
  String get chatDayToday => '今天';

  @override
  String get chatDayYesterday => '昨天';

  @override
  String get chatDelete => '删除';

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
  String get chatDeliveryDelivered => '已送达';

  @override
  String get chatDeliveryFailed => '未送达';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => '已发送';

  @override
  String get chatDepartment => '部门';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return '草稿：$text';
  }

  @override
  String get chatEdit => '编辑';

  @override
  String get chatEdited => '已修改';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => '与同事的聊天和来自外部的消息会显示在这里。';

  @override
  String get chatEmptyTitle => '还没有会话';

  @override
  String get chatExtension => '分机';

  @override
  String get chatFileOpenFailed => '无法打开文件。';

  @override
  String chatFileTooLarge(String max) {
    return '文件大于 $max。';
  }

  @override
  String get chatFileTypeNotAllowed => '不允许此文件类型。';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return '每条消息最多 $max 个文件。';
  }

  @override
  String get chatForbidden => '你没有此操作的权限。';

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
  String get chatLinkOpenFailed => '无法打开链接。';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => '加载更早的消息';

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
  String get chatMembers => '成员';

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
  String get chatMessageDeleted => '此消息已被删除。';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => '消息';

  @override
  String get chatMute => '免打扰';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => '新会话';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => '新消息';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新会话';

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
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => '聊天消息';

  @override
  String get chatNotificationReply => '回复';

  @override
  String get chatNotificationReplyHint => '输入回复';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => '离线';

  @override
  String get chatOfflineQueued => '等待连接';

  @override
  String get chatOnline => '在线';

  @override
  String get chatOpen => '打开';

  @override
  String get chatOpenFile => '打开文件';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return '$name 的详情';
  }

  @override
  String get chatPick => '请从列表中选择一个会话。';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => '快速回复';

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
  String get chatReopen => '重新打开';

  @override
  String get chatReply => '回复';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => '重试';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => '保存文件';

  @override
  String get chatSearchConversations => '搜索会话';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => '已读';

  @override
  String get chatSend => '发送';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => '全部';

  @override
  String get chatShowClosed => '已处理';

  @override
  String get chatShowExternal => '客户';

  @override
  String get chatShowLabel => '显示';

  @override
  String get chatShowMine => '我的';

  @override
  String get chatShowTeam => '团队';

  @override
  String get chatShowWaiting => '等待中';

  @override
  String get chatSignedOut => '请重新登录以阅读和发送消息。';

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
  String get chatStart => '开始';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => '已接手';

  @override
  String get chatStateClosed => '已处理';

  @override
  String get chatStateWaiting => '等待中';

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
  String get chatTake => '接手';

  @override
  String get chatTakePhoto => '拍照';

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
  String get chatUnmute => '取消免打扰';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return '正在上传，$percent%';
  }

  @override
  String get chatWriteMessage => '输入消息';

  @override
  String get chatYou => '你';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => '关闭';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '继续';

  @override
  String get commonDone => '完成';

  @override
  String get commonNobodyMatches => '没有匹配的人。';

  @override
  String get decline => '拒接';

  @override
  String dialCallAgain(String name, String number) {
    return '再次呼叫 $name，$number';
  }

  @override
  String dialCallTarget(String name) {
    return '呼叫 $name';
  }

  @override
  String get dialErase => '删除最后一个字符';

  @override
  String dialExtension(String number) {
    return '分机 $number';
  }

  @override
  String dialFillsIn(String name) {
    return '呼叫，填入 $name';
  }

  @override
  String get dialHash => '井号';

  @override
  String get dialNothingTyped => '未输入内容';

  @override
  String get dialPad => '拨号盘';

  @override
  String get dialPlaceholder => '输入姓名或号码';

  @override
  String get dialPlus => '添加加号';

  @override
  String get dialStar => '星号';

  @override
  String get hold => '保持';

  @override
  String get keypad => '拨号键盘';

  @override
  String get microphone => '麦克风';

  @override
  String get mute => '静音';

  @override
  String get password => '密码';

  @override
  String get recentEmptyText => '你在任何设备上拨打和接听的电话都会显示在这里。';

  @override
  String get recentEmptyTitle => '还没有通话';

  @override
  String get recentOpenDialPad => '打开拨号盘';

  @override
  String get record => '录音';

  @override
  String get recoveryCode => '恢复码';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsClose => '关闭设置';

  @override
  String get settingsGallery => '组件库';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLicences => '许可证';

  @override
  String get settingsRemove => '从此手机移除';

  @override
  String get settingsRemoveText => '应用会退出并忘记此电话系统。你以后可以再次添加。';

  @override
  String settingsRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get settingsSameAsPhone => '与手机相同';

  @override
  String get settingsSignInAgain => '重新登录';

  @override
  String get settingsTitle => '设置';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get signIn => '登录';

  @override
  String get signInCode => '验证码';

  @override
  String get signInCodeText => '打开你的身份验证应用，输入它为此电话系统显示的六位数字。';

  @override
  String get signInCodeTitle => '输入验证码';

  @override
  String get signInErrorUnknown => '出了点问题。请重试。';

  @override
  String get signInMustEnrol => '你的电话系统要求先设置第二因素。请在网页控制台中设置，然后在这里登录。';

  @override
  String get signInOtherAddress => '使用其他地址';

  @override
  String signInProvider(String name) {
    return '使用 $name 登录';
  }

  @override
  String signInProviderFailed(String name) {
    return '通过 $name 的登录没有完成。';
  }

  @override
  String signInProviderUnsupported(String name) {
    return '此电话系统暂时无法通过 $name 让应用登录。请使用密码登录，或询问你的管理员。';
  }

  @override
  String signInServer(String host, String version) {
    return '$host，NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '登录到 $name';
  }

  @override
  String get signInUseAppCode => '使用应用中的验证码';

  @override
  String get signInUseRecovery => '使用恢复码';

  @override
  String get signOut => '退出登录';

  @override
  String get speaker => '扬声器';

  @override
  String get statusAvailable => '空闲可接';

  @override
  String get statusAvailableDetail => '来电会在你的所有设备上响铃';

  @override
  String get statusAway => '离开';

  @override
  String get statusAwayDetail => '来电仍会响铃，团队会看到你不在';

  @override
  String statusChange(String status) {
    return '你的状态：$status。更改状态';
  }

  @override
  String get statusDnd => '免打扰';

  @override
  String get statusDndDetail => '来电转到语音信箱';

  @override
  String get statusTitle => '你的状态';

  @override
  String get systemsAdd => '添加电话系统';

  @override
  String systemsDetail(String name, String number) {
    return '$name，分机 $number';
  }

  @override
  String get systemsHeading => '电话系统';

  @override
  String get systemsSignedOut => '已退出';

  @override
  String get systemsTitle => '电话系统';

  @override
  String get tabsChat => '聊天';

  @override
  String get tabsRecent => '最近';

  @override
  String get tabsTeam => '团队';

  @override
  String get tabsVoicemail => '语音信箱';

  @override
  String get teamEmptyText => '你的同事及其状态会显示在这里。';

  @override
  String get teamEmptyTitle => '没有可显示的同事';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '浅色';

  @override
  String get username => '用户名';

  @override
  String get voicemailEmptyText => '给你的留言和你可以收听的信箱会显示在这里。';

  @override
  String get voicemailEmptyTitle => '没有留言';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get addAddress => '位址';

  @override
  String get addChecking => '正在檢查位址';

  @override
  String get addErrorCertificate => '這個位址的憑證無效，因此 App 不會連線。';

  @override
  String get addErrorEmpty => '請先輸入位址。';

  @override
  String get addErrorHttp => 'App 只透過 https 連線。';

  @override
  String get addErrorInvalid => '這不是位址。請依 pbx.example.com 的格式輸入。';

  @override
  String get addErrorNetwork => '無法連到這個位址。請檢查位址和網路連線。';

  @override
  String get addErrorNotNeopbx => '這個位址沒有 NeoPBX 回應。';

  @override
  String get addText => '輸入你的電話系統位址。你的管理員可以告訴你。';

  @override
  String get answer => '接聽';

  @override
  String get askFirst => '先詢問';

  @override
  String get audio => '音訊';

  @override
  String get backToCall => '返回通話';

  @override
  String get barSettings => '設定';

  @override
  String barSystem(String name) {
    return '電話系統：$name。切換';
  }

  @override
  String get call => '撥打';

  @override
  String get callAddNow => '新增到通話';

  @override
  String get callAddPerson => '新增人員';

  @override
  String get callAddTitle => '在通話中新增人員';

  @override
  String callCalledYou(String number) {
    return '從 $number 打給你';
  }

  @override
  String get callControls => '通話控制';

  @override
  String get callFindColleague => '尋找同事';

  @override
  String get callGood => '連線良好';

  @override
  String get callHangUp => '掛斷';

  @override
  String callHeldRow(String name) {
    return '$name，保留中。切換到這通電話';
  }

  @override
  String get callHereNow => '這通電話現在在這裡';

  @override
  String get callHoldAnswer => '保留並接聽';

  @override
  String callIncomingFrom(String name) {
    return '$name 的來電';
  }

  @override
  String callIncomingOn(String line) {
    return '來自 $line 的來電';
  }

  @override
  String get callJoin => '合併';

  @override
  String get callMicOpen => '開啟手機設定';

  @override
  String get callMicText => 'NeoPBX 需要麥克風來撥打和接聽電話。請在手機設定中為 NeoPBX 開啟麥克風，然後返回。';

  @override
  String get callMicTitle => '允許使用麥克風';

  @override
  String get callMove => '移動這通電話';

  @override
  String get callMoveBack => '移回這支手機';

  @override
  String get callMoveCall => '移動通話';

  @override
  String get callNoise => '降噪';

  @override
  String callNowOn(String device) {
    return '現在在 $device';
  }

  @override
  String callOnHold(String time) {
    return '保留中 $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '在 $line，來自 $number';
  }

  @override
  String callReconnecting(String seconds) {
    return '正在重新連線，$seconds 秒';
  }

  @override
  String get callReply => '以訊息回覆';

  @override
  String get callReplyBusy => '我正在通話中。請留言。';

  @override
  String get callReplyChat => '你可以傳聊天訊息給我嗎？';

  @override
  String get callReplyLater => '我幾分鐘後回電給你。';

  @override
  String get callReplyOwn => '或自己寫';

  @override
  String get callReplySend => '傳送並拒絕';

  @override
  String callReplyTitle(String name) {
    return '回覆 $name';
  }

  @override
  String get callResume => '繼續通話';

  @override
  String get callSecondCall => '第二通來電';

  @override
  String get callSendNow => '立即轉接';

  @override
  String get callSendVoicemail => '轉到語音信箱';

  @override
  String get callSwap => '切換';

  @override
  String get callTonesSent => '已傳送的音調';

  @override
  String get callTransfer => '轉接';

  @override
  String callTransferTitle(String name) {
    return '轉接 $name';
  }

  @override
  String get callVideo => '視訊';

  @override
  String get callWeak => '連線較弱';

  @override
  String get callWeakNote => '連線較弱：你的網路正在遺失聲音';

  @override
  String callWith(String name) {
    return '與 $name 通話';
  }

  @override
  String callYouCalled(String number) {
    return '你撥打了 $number';
  }

  @override
  String get cancel => '取消';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => '附加檔案';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => '此裝置沒有可用的相機。';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => '選擇檔案';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => '選擇相片';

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
  String get chatConversations => '對話';

  @override
  String get chatCopied => '已複製到剪貼板';

  @override
  String get chatCopy => '複製';

  @override
  String get chatDayToday => '今天';

  @override
  String get chatDayYesterday => '昨天';

  @override
  String get chatDelete => '刪除';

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
  String get chatDeliveryDelivered => '已送達';

  @override
  String get chatDeliveryFailed => '未送達';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => '已傳送';

  @override
  String get chatDepartment => '部門';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return '草稿：$text';
  }

  @override
  String get chatEdit => '編輯';

  @override
  String get chatEdited => '已修改';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => '與同事的聊天和來自外部的訊息會顯示在這裡。';

  @override
  String get chatEmptyTitle => '還沒有對話';

  @override
  String get chatExtension => '分機';

  @override
  String get chatFileOpenFailed => '無法開啟檔案。';

  @override
  String chatFileTooLarge(String max) {
    return '檔案大於 $max。';
  }

  @override
  String get chatFileTypeNotAllowed => '不允許此檔案類型。';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return '每則訊息最多 $max 個檔案。';
  }

  @override
  String get chatForbidden => '你沒有此操作的權限。';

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
  String get chatLinkOpenFailed => '無法開啟連結。';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => '載入較早的訊息';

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
  String get chatMembers => '成員';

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
  String get chatMessageDeleted => '此訊息已被刪除。';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => '訊息';

  @override
  String get chatMute => '靜音';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => '新對話';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => '新訊息';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新對話';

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
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => '聊天訊息';

  @override
  String get chatNotificationReply => '回覆';

  @override
  String get chatNotificationReplyHint => '輸入回覆';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => '離線';

  @override
  String get chatOfflineQueued => '等待連線';

  @override
  String get chatOnline => '在線';

  @override
  String get chatOpen => '開啟';

  @override
  String get chatOpenFile => '開啟檔案';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return '$name 的詳細資訊';
  }

  @override
  String get chatPick => '請從清單中選擇一個對話。';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => '快速回覆';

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
  String get chatReopen => '重新開啟';

  @override
  String get chatReply => '回覆';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => '重試';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => '儲存檔案';

  @override
  String get chatSearchConversations => '搜尋對話';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => '已讀';

  @override
  String get chatSend => '傳送';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => '全部';

  @override
  String get chatShowClosed => '已處理';

  @override
  String get chatShowExternal => '客戶';

  @override
  String get chatShowLabel => '顯示';

  @override
  String get chatShowMine => '我的';

  @override
  String get chatShowTeam => '團隊';

  @override
  String get chatShowWaiting => '等待中';

  @override
  String get chatSignedOut => '請重新登入以閱讀和傳送訊息。';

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
  String get chatStart => '開始';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => '已接手';

  @override
  String get chatStateClosed => '已處理';

  @override
  String get chatStateWaiting => '等待中';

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
  String get chatTake => '接手';

  @override
  String get chatTakePhoto => '拍照';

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
  String get chatUnmute => '取消靜音';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return '正在上傳，$percent%';
  }

  @override
  String get chatWriteMessage => '輸入訊息';

  @override
  String get chatYou => '你';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => '關閉';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '繼續';

  @override
  String get commonDone => '完成';

  @override
  String get commonNobodyMatches => '沒有符合的人。';

  @override
  String get decline => '拒接';

  @override
  String dialCallAgain(String name, String number) {
    return '再次撥打給 $name，$number';
  }

  @override
  String dialCallTarget(String name) {
    return '撥打給 $name';
  }

  @override
  String get dialErase => '刪除最後一個字元';

  @override
  String dialExtension(String number) {
    return '分機 $number';
  }

  @override
  String dialFillsIn(String name) {
    return '撥打，填入 $name';
  }

  @override
  String get dialHash => '井字號';

  @override
  String get dialNothingTyped => '尚未輸入';

  @override
  String get dialPad => '撥號盤';

  @override
  String get dialPlaceholder => '輸入姓名或號碼';

  @override
  String get dialPlus => '新增加號';

  @override
  String get dialStar => '星號';

  @override
  String get hold => '保留';

  @override
  String get keypad => '撥號鍵盤';

  @override
  String get microphone => '麥克風';

  @override
  String get mute => '靜音';

  @override
  String get password => '密碼';

  @override
  String get recentEmptyText => '你在任何裝置上撥打和接聽的電話都會顯示在這裡。';

  @override
  String get recentEmptyTitle => '還沒有通話';

  @override
  String get recentOpenDialPad => '開啟撥號鍵盤';

  @override
  String get record => '錄音';

  @override
  String get recoveryCode => '復原碼';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsClose => '關閉設定';

  @override
  String get settingsGallery => '元件庫';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLicences => '授權';

  @override
  String get settingsRemove => '從這支手機移除';

  @override
  String get settingsRemoveText => 'App 會登出並忘記這個電話系統。你之後可以再新增。';

  @override
  String settingsRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get settingsSameAsPhone => '與手機相同';

  @override
  String get settingsSignInAgain => '重新登入';

  @override
  String get settingsTitle => '設定';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get signIn => '登入';

  @override
  String get signInCode => '驗證碼';

  @override
  String get signInCodeText => '開啟你的驗證器 App，輸入它為這個電話系統顯示的六位數字。';

  @override
  String get signInCodeTitle => '輸入驗證碼';

  @override
  String get signInErrorUnknown => '發生錯誤。請再試一次。';

  @override
  String get signInMustEnrol => '你的電話系統要求先設定第二因素。請在網頁主控台設定，然後在這裡登入。';

  @override
  String get signInOtherAddress => '使用其他位址';

  @override
  String signInProvider(String name) {
    return '使用 $name 登入';
  }

  @override
  String signInProviderFailed(String name) {
    return '透過 $name 的登入沒有完成。';
  }

  @override
  String signInProviderUnsupported(String name) {
    return '這個電話系統目前無法透過 $name 讓 App 登入。請用密碼登入，或詢問你的管理員。';
  }

  @override
  String signInServer(String host, String version) {
    return '$host，NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '登入 $name';
  }

  @override
  String get signInUseAppCode => '使用 App 中的驗證碼';

  @override
  String get signInUseRecovery => '使用復原碼';

  @override
  String get signOut => '登出';

  @override
  String get speaker => '喇叭';

  @override
  String get statusAvailable => '可接聽';

  @override
  String get statusAvailableDetail => '來電會在你的所有裝置上響鈴';

  @override
  String get statusAway => '離開';

  @override
  String get statusAwayDetail => '來電仍會響鈴，團隊會看到你不在';

  @override
  String statusChange(String status) {
    return '你的狀態：$status。變更狀態';
  }

  @override
  String get statusDnd => '勿擾';

  @override
  String get statusDndDetail => '來電轉到語音信箱';

  @override
  String get statusTitle => '你的狀態';

  @override
  String get systemsAdd => '新增電話系統';

  @override
  String systemsDetail(String name, String number) {
    return '$name，分機 $number';
  }

  @override
  String get systemsHeading => '電話系統';

  @override
  String get systemsSignedOut => '已登出';

  @override
  String get systemsTitle => '電話系統';

  @override
  String get tabsChat => '聊天';

  @override
  String get tabsRecent => '最近';

  @override
  String get tabsTeam => '團隊';

  @override
  String get tabsVoicemail => '語音信箱';

  @override
  String get teamEmptyText => '你的同事及其狀態會顯示在這裡。';

  @override
  String get teamEmptyTitle => '沒有可顯示的同事';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '淺色';

  @override
  String get username => '使用者名稱';

  @override
  String get voicemailEmptyText => '給你的留言和你可以收聽的信箱會顯示在這裡。';

  @override
  String get voicemailEmptyTitle => '沒有留言';
}
