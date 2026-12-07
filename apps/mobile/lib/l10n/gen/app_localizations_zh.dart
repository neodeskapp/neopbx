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
  String get callWeakDelay => '连接较弱：你的声音延迟到达';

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
  String get chatActionFailed => '操作失败，请重试。';

  @override
  String get chatAddMember => '添加';

  @override
  String get chatAddPeople => '添加人员';

  @override
  String get chatAttach => '添加附件';

  @override
  String get chatAttachedFiles => '附件';

  @override
  String get chatBackToList => '返回会话列表';

  @override
  String get chatCameraUnavailable => '此设备没有可用的摄像头。';

  @override
  String get chatCancelEdit => '取消编辑';

  @override
  String get chatCancelReply => '取消回复';

  @override
  String get chatChooseFile => '选择文件';

  @override
  String get chatChooseMembers => '选择成员';

  @override
  String get chatChoosePerson => '选择人员';

  @override
  String get chatChoosePhoto => '选择照片';

  @override
  String get chatClose => '标记为已处理';

  @override
  String get chatCloseText => '该会话会从进行中列表移出。对方发来新消息时会开始新会话。';

  @override
  String chatCloseTitle(String title) {
    return '要将 $title 标记为已处理吗？';
  }

  @override
  String get chatClosedDone => '已将会话标记为已处理。';

  @override
  String get chatClosedNotice => '此会话已处理完毕，请重新打开后再回复。';

  @override
  String get chatContactOptedOut => '拒收消息（STOP）';

  @override
  String get chatConversationActions => '会话操作';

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
  String get chatDeleteMessage => '删除消息';

  @override
  String get chatDeleteMessageText => '会话中的所有人都会看到有一条消息被删除，其正文和文件将被移除。';

  @override
  String get chatDeleteMessageTitle => '删除此消息？';

  @override
  String get chatDeleteText => '此会话的所有消息和文件都将对所有人删除。';

  @override
  String chatDeleteTitle(String title) {
    return '删除 $title？';
  }

  @override
  String get chatDeliveryDelivered => '已送达';

  @override
  String get chatDeliveryFailed => '未送达';

  @override
  String get chatDeliveryQueued => '等待发送';

  @override
  String get chatDeliverySent => '已发送';

  @override
  String get chatDepartment => '部门';

  @override
  String get chatDepartmentConversation => '部门全体成员';

  @override
  String chatDraftPrefix(String text) {
    return '草稿：$text';
  }

  @override
  String get chatEdit => '编辑';

  @override
  String get chatEdited => '已修改';

  @override
  String get chatEditing => '正在编辑你的消息';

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
    return '文件：$count';
  }

  @override
  String chatFilesLimit(String max) {
    return '每条消息最多 $max 个文件。';
  }

  @override
  String get chatForbidden => '你没有此操作的权限。';

  @override
  String get chatGroupTitle => '群组名称';

  @override
  String get chatLeave => '退出';

  @override
  String get chatLeaveText => '你将无法再看到此群组及其消息。';

  @override
  String chatLeaveTitle(String title) {
    return '退出 $title？';
  }

  @override
  String get chatLinkOpenFailed => '无法打开链接。';

  @override
  String get chatLoadFailed => '无法加载聊天。';

  @override
  String get chatLoadOlder => '加载更早的消息';

  @override
  String get chatLoadingConversations => '正在加载会话。';

  @override
  String get chatLoadingMembers => '正在加载成员。';

  @override
  String get chatLoadingMessages => '正在加载消息。';

  @override
  String get chatLoadingPeople => '正在加载人员。';

  @override
  String chatLost(String title) {
    return '你已无法查看会话 $title。';
  }

  @override
  String get chatMakeAdmin => '设为管理员';

  @override
  String get chatMakeMember => '设为成员';

  @override
  String get chatMakeOwner => '转让群组';

  @override
  String chatMemberActions(String name) {
    return '$name 的操作';
  }

  @override
  String get chatMembers => '成员';

  @override
  String chatMembersCount(String count) {
    return '成员：$count';
  }

  @override
  String get chatMembersFailed => '无法加载成员列表。';

  @override
  String chatMembersTitle(String title) {
    return '$title 的成员';
  }

  @override
  String get chatMessageActions => '消息操作';

  @override
  String get chatMessageDeleted => '此消息已被删除。';

  @override
  String chatMessageTo(String title) {
    return '发送给 $title 的消息';
  }

  @override
  String chatMessagesLabel(String title) {
    return '与 $title 的消息';
  }

  @override
  String get chatMessagesMatching => '消息';

  @override
  String get chatMute => '免打扰';

  @override
  String get chatMuted => '已免打扰，仅当消息提及你时才会提醒。';

  @override
  String get chatNew => '新会话';

  @override
  String get chatNewDirect => '单人';

  @override
  String get chatNewGroup => '群组';

  @override
  String get chatNewKind => '会话对象';

  @override
  String get chatNewMessage => '新消息';

  @override
  String chatNewMessageFrom(String name) {
    return '来自 $name 的新消息';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新会话';

  @override
  String get chatNoConversation => '未打开会话';

  @override
  String get chatNoConversationsFiltered => '没有匹配的会话。';

  @override
  String get chatNoMembers => '暂无成员。';

  @override
  String get chatNoMessages => '尚无消息，发第一条吧。';

  @override
  String get chatNoPeople => '目前还没有可以聊天的人员。';

  @override
  String get chatNoPeopleFound => '没有匹配的人员。';

  @override
  String get chatNoPermission => '您没有执行此操作的权限。请联系管理员。';

  @override
  String get chatNoSmsNumbers => '你的号码尚未开通短信功能。';

  @override
  String get chatNotificationChannel => '聊天消息';

  @override
  String get chatNotificationReply => '回复';

  @override
  String get chatNotificationReplyHint => '输入回复';

  @override
  String get chatNumbersFailed => '无法加载短信号码。';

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
  String get chatPeopleFailed => '无法加载人员列表。';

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
  String get chatReadOnlyNotice => '请先接手此会话再回复。';

  @override
  String chatRemoveFile(String name) {
    return '移除 $name';
  }

  @override
  String get chatRemoveMember => '移除';

  @override
  String get chatRemoveMemberText => '对方将无法再看到此群组及其消息。';

  @override
  String chatRemoveMemberTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get chatRename => '重命名';

  @override
  String get chatRenameTitle => '重命名群组';

  @override
  String get chatReopen => '重新打开';

  @override
  String get chatReply => '回复';

  @override
  String chatReplyingTo(String name) {
    return '正在回复 $name';
  }

  @override
  String get chatRetry => '重试';

  @override
  String get chatRoleAdmin => '管理员';

  @override
  String get chatRoleMember => '成员';

  @override
  String get chatRoleOwner => '群主';

  @override
  String get chatSaveEdit => '保存';

  @override
  String get chatSaveFile => '保存文件';

  @override
  String get chatSearchConversations => '搜索会话';

  @override
  String get chatSearchPeople => '搜索人员';

  @override
  String get chatSeen => '已读';

  @override
  String get chatSend => '发送';

  @override
  String get chatSendFailed => '消息发送失败。';

  @override
  String get chatSending => '正在发送';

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
  String get chatSmsFirstMessage => '首条消息';

  @override
  String get chatSmsFrom => '发送号码';

  @override
  String get chatSmsTo => '收件号码';

  @override
  String get chatSmsToHint => '按拨号方式填写，例如 030 23125821。';

  @override
  String chatSmsVia(String number) {
    return '发往 $number 的短信';
  }

  @override
  String get chatSomeone => '某人';

  @override
  String get chatStart => '开始';

  @override
  String get chatStartFailed => '无法开始会话。';

  @override
  String get chatStateActive => '已接手';

  @override
  String get chatStateClosed => '已处理';

  @override
  String get chatStateWaiting => '等待中';

  @override
  String chatSystemClosed(String name) {
    return '$name 将会话标记为已处理。';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return '因 $days 天无消息而自动关闭。';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name 希望重新接收消息。';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name 要求不再接收消息。';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name 创建了群组 $title。';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name 将群组重命名为 $title。';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name 添加了 $member。';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name 退出了群组。';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name 移除了 $member。';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name 将 $member 设为管理员。';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name 将 $member 设为成员。';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name 将群组转让给了 $member。';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name 重新打开了会话。';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name 接手了会话。';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name 将会话退回至 $to。';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name 将会话转交给了 $to。';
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
    return '由 $name 负责';
  }

  @override
  String chatTooLong(String max) {
    return '消息超过 $max 个字符。';
  }

  @override
  String get chatTranscriptHint => '留空则不发送邮件。';

  @override
  String get chatTranscriptTo => '将聊天记录发送至邮箱';

  @override
  String get chatTransfer => '转交';

  @override
  String chatTransferBack(String name) {
    return '退回至 $name，由首位回复的人接手';
  }

  @override
  String get chatTransferFailed => '无法转交会话。';

  @override
  String chatTransferTitle(String title) {
    return '转交 $title';
  }

  @override
  String chatTypingMany(String count) {
    return '正在输入的人数：$count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name 正在输入。';
  }

  @override
  String get chatUnmute => '取消免打扰';

  @override
  String get chatUploadFailed => '文件上传失败。';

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
    return '$name（你）';
  }

  @override
  String get close => '关闭';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '继续';

  @override
  String get commonCopied => '已复制到剪贴板';

  @override
  String get commonDone => '完成';

  @override
  String get commonNobodyMatches => '没有匹配的人。';

  @override
  String get commonRefresh => '刷新';

  @override
  String get commonRetry => '重试';

  @override
  String get commonToday => '今天';

  @override
  String get commonYesterday => '昨天';

  @override
  String get contactKindFax => '传真';

  @override
  String get contactKindHome => '住宅';

  @override
  String get contactKindMobile => '手机';

  @override
  String get contactKindOther => '其他';

  @override
  String get contactKindWork => '工作';

  @override
  String get decline => '拒接';

  @override
  String get deleteLabel => '删除';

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
  String get queuesActionFailed => '操作未成功，请重试。';

  @override
  String get queuesEndBreak => '结束休息';

  @override
  String get queuesLogInAll => '全部登录';

  @override
  String get queuesLogOutAll => '全部登出';

  @override
  String get queuesLoggedIn => '已登录';

  @override
  String queuesLoggedInTo(String name) {
    return '已登录 $name';
  }

  @override
  String get queuesMineFailed => '无法加载你的队列。';

  @override
  String get queuesOnBreakSince => '休息开始于';

  @override
  String get queuesStateAvailable => '空闲';

  @override
  String get queuesStateBusy => '通话中';

  @override
  String get queuesStateLoggedOut => '已登出';

  @override
  String get queuesStateOnBreak => '休息中';

  @override
  String get queuesStateRinging => '振铃中';

  @override
  String get queuesStateWrapUp => '话后处理';

  @override
  String get queuesTakeBreak => '休息一下';

  @override
  String get queuesTitle => '我的队列';

  @override
  String get readOnlyPage => '您可以查看此页面，但无法更改。';

  @override
  String get recentAddContact => '添加到联系人';

  @override
  String get recentAll => '全部';

  @override
  String get recentCallBack => '回拨';

  @override
  String get recentContactsDenied => '请在手机设置中允许访问联系人以保存此号码。';

  @override
  String get recentCopyNumber => '复制号码';

  @override
  String get recentDetailFailed => '无法加载通话详情。';

  @override
  String get recentEarpiece => '听筒';

  @override
  String get recentElsewhere => '由他人接听';

  @override
  String get recentEmptyIncoming => '没有来电。';

  @override
  String get recentEmptyMissed => '没有未接来电。';

  @override
  String get recentEmptyOutgoing => '没有去电。';

  @override
  String get recentEmptyText => '你在任何设备上拨打和接听的电话都会显示在这里。';

  @override
  String get recentEmptyTitle => '还没有通话';

  @override
  String get recentFactCall => '通话';

  @override
  String get recentFactDevice => '设备';

  @override
  String get recentFactLength => '时长';

  @override
  String get recentFactLine => '线路';

  @override
  String get recentFactQuality => '质量';

  @override
  String get recentFactQueue => '队列';

  @override
  String get recentFactWhen => '时间';

  @override
  String get recentHiddenNumber => '隐藏号码';

  @override
  String get recentIncoming => '来电';

  @override
  String recentKindIncoming(String number) {
    return '来电，$number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return '经由 $line 来电';
  }

  @override
  String recentKindMissed(String number) {
    return '未接，$number';
  }

  @override
  String recentKindOutgoing(String number) {
    return '去电，$number';
  }

  @override
  String get recentLoadFailed => '无法加载通话。';

  @override
  String get recentLoadMore => '加载更多';

  @override
  String get recentMissed => '未接';

  @override
  String get recentNoExtension => '你的账号还没有分机号。';

  @override
  String get recentOpenDialPad => '打开拨号盘';

  @override
  String get recentOutgoing => '去电';

  @override
  String get recentPause => '暂停';

  @override
  String get recentPlay => '播放';

  @override
  String get recentPlayerFailed => '无法播放音频。';

  @override
  String get recentPosition => '位置';

  @override
  String get recentRecordingForbidden => '你无法在此服务器上收听录音。';

  @override
  String get recentRecordingProcessing => '正在准备录音。';

  @override
  String get recentRecordingTitle => '录音';

  @override
  String get recentSavedContact => '已保存到联系人';

  @override
  String recentSpeakerChannel(String channel) {
    return '说话人 $channel';
  }

  @override
  String get recentSummaryTitle => '摘要';

  @override
  String get recentTranscribe => '转写';

  @override
  String get recentTranscriptLoadFailed => '无法加载转写。';

  @override
  String get recentTranscriptNone => '没有转写。';

  @override
  String get recentTranscriptPending => '正在生成转写。';

  @override
  String get recentTranscriptSilent => '没有人说话。';

  @override
  String get recentTranscriptTitle => '转写';

  @override
  String get record => '录音';

  @override
  String get recoveryCode => '恢复码';

  @override
  String get refresh => '刷新';

  @override
  String get retry => '重试';

  @override
  String get save => '保存';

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
  String get speechMakeTranscript => '转写';

  @override
  String get speechMakeTranscriptAgain => '重新转写';

  @override
  String get speechSummaryPending => '正在撰写摘要。';

  @override
  String get speechSummaryTitle => '摘要';

  @override
  String speechTranscriptFailed(String reason) {
    return '没有转写：$reason';
  }

  @override
  String get speechTranscriptPending => '正在生成转写。';

  @override
  String get speechTranscriptSilent => '没有人说话。';

  @override
  String get speechTranscriptTitle => '转写';

  @override
  String get statusActive => '启用';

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
  String get stop => '停止';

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
  String tabsRecentCount(String count) {
    return '最近 ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return '最近，$count 个未接来电';
  }

  @override
  String get tabsTeam => '团队';

  @override
  String get tabsVoicemail => '语音信箱';

  @override
  String get teamAllDepartments => '所有部门';

  @override
  String get teamChatAction => '聊天';

  @override
  String get teamDepartment => '部门';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department，分机 $number';
  }

  @override
  String get teamEmptyText => '你的同事及其状态会显示在这里。';

  @override
  String get teamEmptyTitle => '没有可显示的同事';

  @override
  String get teamEveryone => '所有人';

  @override
  String teamExtensionLine(String number) {
    return '分机 $number';
  }

  @override
  String get teamFavourite => '收藏';

  @override
  String get teamFavouriteFailed => '无法保存收藏。请重试。';

  @override
  String get teamFavourites => '收藏';

  @override
  String get teamFavouritesOnly => '仅显示收藏';

  @override
  String get teamLoadFailed => '无法加载同事。';

  @override
  String get teamNobodyMatches => '团队中没有匹配项。';

  @override
  String get teamNumbers => '号码';

  @override
  String get teamPresenceOffline => '离线';

  @override
  String get teamPresenceOnCall => '通话中';

  @override
  String get teamPresenceOnHold => '保持中';

  @override
  String get teamPresenceRinging => '响铃中';

  @override
  String get teamQueueBreak => '休息中';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state，无人等待';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state，$count 人等待';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active/$total 已激活';
  }

  @override
  String get teamSearch => '搜索团队';

  @override
  String get teamStatusCustom1 => '午餐';

  @override
  String get teamStatusCustom2 => '出差';

  @override
  String get teamStatusNote => '状态';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '浅色';

  @override
  String get today => '今天';

  @override
  String get undo => '撤销';

  @override
  String get username => '用户名';

  @override
  String get voicemailAccessDenied => '你没有权限查看或更改此语音信箱。';

  @override
  String get voicemailActionFailed => '没有成功。请重试。';

  @override
  String get voicemailActiveGreeting => '当前问候语';

  @override
  String get voicemailAudioFailed => '无法播放录音，请重试。';

  @override
  String get voicemailAudioOutput => '音频输出';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return '音频输出：$output';
  }

  @override
  String get voicemailBluetooth => '蓝牙';

  @override
  String get voicemailBoxOff => '关闭：来电者无法留言';

  @override
  String get voicemailBoxPicker => '语音信箱';

  @override
  String get voicemailCallBack => '回拨';

  @override
  String get voicemailChatUnavailable => '无法打开与此同事的聊天。';

  @override
  String get voicemailColCaller => '来电者';

  @override
  String get voicemailColLength => '时长';

  @override
  String get voicemailColReceived => '收到时间';

  @override
  String get voicemailDelete => '删除留言';

  @override
  String get voicemailDeletedDone => '留言已删除。';

  @override
  String get voicemailDeliveryAttach => '附带录音的邮件';

  @override
  String get voicemailDeliveryAttachDelete => '附带录音的邮件，然后删除录音';

  @override
  String get voicemailDeliveryNone => '不发邮件';

  @override
  String get voicemailDeliveryNotify => '附带链接的邮件';

  @override
  String get voicemailEarpiece => '听筒';

  @override
  String get voicemailEmptyFiltered => '没有与筛选条件匹配的留言。';

  @override
  String get voicemailEmptyText => '给你的留言和你可以收听的信箱会显示在这里。';

  @override
  String get voicemailEmptyTitle => '没有留言';

  @override
  String get voicemailFilterAll => '全部';

  @override
  String get voicemailFilterHeard => '已听';

  @override
  String get voicemailFilterNew => '新留言';

  @override
  String get voicemailForward => '转发';

  @override
  String get voicemailForwardHint => '目标语音信箱收到一份副本；本信箱保留留言。';

  @override
  String get voicemailForwardPick => '选择语音信箱';

  @override
  String get voicemailForwardTitle => '转发留言';

  @override
  String voicemailForwardedDone(String box) {
    return '已将副本发送到 $box。';
  }

  @override
  String get voicemailGreetingBusy => '通话中';

  @override
  String get voicemailGreetingBusyHint => '在你进行另一通电话时播放。';

  @override
  String get voicemailGreetingByPhone => '通过电话录制';

  @override
  String get voicemailGreetingDefault => '默认提示音';

  @override
  String get voicemailGreetingDelete => '删除问候语';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return '删除问候语“$greeting”？将重新播放默认提示音。';
  }

  @override
  String get voicemailGreetingDeleteTitle => '删除此问候语？';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return '问候语“$greeting”已删除。';
  }

  @override
  String get voicemailGreetingName => '你的名字';

  @override
  String get voicemailGreetingNameHint => '在默认提示音中代替号码播报。';

  @override
  String get voicemailGreetingTemporary => '临时';

  @override
  String get voicemailGreetingTemporaryHint => '开启期间代替其他问候语播放，例如休假时。';

  @override
  String get voicemailGreetingUnavailable => '无法接听';

  @override
  String get voicemailGreetingUnavailableHint => '无人接听或没有电话在线时播放。';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return '问候语“$greeting”已保存。';
  }

  @override
  String get voicemailGreetingUploadedState => '已上传';

  @override
  String get voicemailGreetingsFailed => '无法加载问候语。';

  @override
  String get voicemailGreetingsIntro => '来电者在提示音前会听到问候语。没有自己的问候语时播放默认提示音。';

  @override
  String get voicemailGroupAdmin => '语音信箱';

  @override
  String get voicemailGroupMenu => '拨入菜单';

  @override
  String get voicemailGroupMenuDesc => '在电话上拨 *97，或从外部拨入并输入语音信箱及其 PIN。';

  @override
  String get voicemailGroupTemporary => '临时问候语';

  @override
  String get voicemailHeadphones => '耳机';

  @override
  String get voicemailLanguageDe => '德语';

  @override
  String get voicemailLanguageDefault => '与部门相同';

  @override
  String get voicemailLanguageEn => '英语';

  @override
  String get voicemailListFailed => '无法加载留言。';

  @override
  String get voicemailListen => '收听';

  @override
  String get voicemailLoadFailed => '无法加载你的语音信箱。';

  @override
  String get voicemailLoadMore => '显示更多';

  @override
  String get voicemailLockedUntil => '因 PIN 错误而锁定，直到';

  @override
  String get voicemailMailAddressInvalid => '请输入有效的邮箱地址，或将其留空。';

  @override
  String get voicemailMarkHeard => '标为已听';

  @override
  String get voicemailMarkNew => '标为新留言';

  @override
  String get voicemailMicDeniedText => 'NeoPBX 需要使用麦克风来录制问候语。请在手机设置中为 NeoPBX 开启麦克风，然后重试。';

  @override
  String voicemailNewCount(String count) {
    return '$count 条新留言';
  }

  @override
  String get voicemailNoBox => '你的账户没有分机，因此没有语音信箱。';

  @override
  String get voicemailNoForwardTargets => '没有其他可转发的语音信箱。';

  @override
  String get voicemailPause => '暂停';

  @override
  String get voicemailPinAgain => '再次输入相同的 PIN';

  @override
  String get voicemailPinChange => '更改 PIN…';

  @override
  String get voicemailPinChoose => '设置 PIN…';

  @override
  String get voicemailPinInvalid => '请输入 4 到 12 位数字。';

  @override
  String get voicemailPinMismatch => '两次输入的 PIN 不一致。';

  @override
  String get voicemailPinNew => '新 PIN';

  @override
  String get voicemailPinRules => '只能是数字，至少四位。重复数字、1234 这样的连续数字和分机号码会被拒绝。';

  @override
  String get voicemailPinSave => '保存 PIN';

  @override
  String get voicemailPinSaved => 'PIN 已保存。';

  @override
  String get voicemailPinSetHelp => '此语音信箱已设置 PIN。';

  @override
  String get voicemailPinUnsetHelp => '没有 PIN 时，语音信箱只能从它自己的电话打开。';

  @override
  String get voicemailPlay => '播放';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return '播放速度：$speed';
  }

  @override
  String get voicemailRecordAgain => '重新录制';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '录制$greeting';
  }

  @override
  String get voicemailRecording => '正在录制';

  @override
  String get voicemailScrubPosition => '留言播放位置';

  @override
  String get voicemailSelectMessage => '选择一条留言以收听并阅读文字转写。';

  @override
  String get voicemailSetDelivery => '新留言邮件';

  @override
  String get voicemailSetDeliveryHelp => '发送到下面的地址，否则发送到账户地址。';

  @override
  String get voicemailSetEnabled => '来电者可以留言';

  @override
  String get voicemailSetEnabledHelp => '关闭：没人能进入语音信箱，留言指示灯保持熄灭。';

  @override
  String get voicemailSetLanguage => '提示音语言';

  @override
  String get voicemailSetLanguageHelp => '来电者和拨入菜单听到的语言。';

  @override
  String get voicemailSetLocked => '锁定';

  @override
  String get voicemailSetMailAddress => '邮件地址';

  @override
  String get voicemailSetMailAddressHelp => '留空：使用你账户的地址。';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => '在留言前播报来电者';

  @override
  String get voicemailSetPlayReceivedAt => '播报留言到达时间';

  @override
  String get voicemailSetSkipPin => '从我自己的电话访问时无需 PIN';

  @override
  String get voicemailSetSkipPinHelp => '在你的任一设备上拨 *97 会立即打开语音信箱。';

  @override
  String get voicemailSetTakeUnanswered => '接收无人接听的来电';

  @override
  String get voicemailSetTakeUnansweredHelp => '当没有转接规则接收无人接听、占线或找不到电话的来电时，来电会到这里。';

  @override
  String get voicemailSetTemporary => '播放临时问候语';

  @override
  String get voicemailSetTemporaryHelp => '来电者会听到它，而不是其他问候语。';

  @override
  String get voicemailSetTemporaryMissing => '请先录制或上传临时问候语。';

  @override
  String get voicemailSettingsSaved => '语音信箱设置已保存。';

  @override
  String get voicemailStateHeard => '已听';

  @override
  String get voicemailStateNew => '新留言';

  @override
  String get voicemailTabGreetings => '问候语';

  @override
  String voicemailTabNewLabel(String count) {
    return '语音信箱，$count 条新留言';
  }

  @override
  String get voicemailTabSettings => '设置';

  @override
  String get voicemailUnknownCaller => '未知来电者';

  @override
  String get voicemailUnlock => '解除锁定';

  @override
  String get voicemailUnlocked => '锁定已解除。';

  @override
  String get yesterday => '昨天';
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
  String get callWeakDelay => '連線較弱：你的聲音延遲抵達';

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
  String get chatActionFailed => '操作失敗，請再試一次。';

  @override
  String get chatAddMember => '新增';

  @override
  String get chatAddPeople => '新增人員';

  @override
  String get chatAttach => '附加檔案';

  @override
  String get chatAttachedFiles => '附加檔案';

  @override
  String get chatBackToList => '返回對話清單';

  @override
  String get chatCameraUnavailable => '此裝置沒有可用的相機。';

  @override
  String get chatCancelEdit => '取消編輯';

  @override
  String get chatCancelReply => '取消回覆';

  @override
  String get chatChooseFile => '選擇檔案';

  @override
  String get chatChooseMembers => '選擇成員';

  @override
  String get chatChoosePerson => '選擇人員';

  @override
  String get chatChoosePhoto => '選擇相片';

  @override
  String get chatClose => '標記為已處理';

  @override
  String get chatCloseText => '對話會移出開啟中清單。對方傳來新訊息時會建立新對話。';

  @override
  String chatCloseTitle(String title) {
    return '要將 $title 標記為已處理嗎？';
  }

  @override
  String get chatClosedDone => '已將對話標記為已處理。';

  @override
  String get chatClosedNotice => '此對話已處理完畢，請重新開啟後再回覆。';

  @override
  String get chatContactOptedOut => '拒收訊息（STOP）';

  @override
  String get chatConversationActions => '對話操作';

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
  String get chatDeleteMessage => '刪除訊息';

  @override
  String get chatDeleteMessageText => '對話中的所有人都會看到有一則訊息被刪除，其內容與檔案將會移除。';

  @override
  String get chatDeleteMessageTitle => '刪除此訊息？';

  @override
  String get chatDeleteText => '此對話的所有訊息與檔案都會對所有人刪除。';

  @override
  String chatDeleteTitle(String title) {
    return '刪除 $title？';
  }

  @override
  String get chatDeliveryDelivered => '已送達';

  @override
  String get chatDeliveryFailed => '未送達';

  @override
  String get chatDeliveryQueued => '等待傳送';

  @override
  String get chatDeliverySent => '已傳送';

  @override
  String get chatDepartment => '部門';

  @override
  String get chatDepartmentConversation => '部門全體成員';

  @override
  String chatDraftPrefix(String text) {
    return '草稿：$text';
  }

  @override
  String get chatEdit => '編輯';

  @override
  String get chatEdited => '已修改';

  @override
  String get chatEditing => '正在編輯你的訊息';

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
    return '檔案：$count';
  }

  @override
  String chatFilesLimit(String max) {
    return '每則訊息最多 $max 個檔案。';
  }

  @override
  String get chatForbidden => '你沒有此操作的權限。';

  @override
  String get chatGroupTitle => '群組名稱';

  @override
  String get chatLeave => '離開';

  @override
  String get chatLeaveText => '你將無法再看到此群組與其訊息。';

  @override
  String chatLeaveTitle(String title) {
    return '離開 $title？';
  }

  @override
  String get chatLinkOpenFailed => '無法開啟連結。';

  @override
  String get chatLoadFailed => '無法載入聊天。';

  @override
  String get chatLoadOlder => '載入較早的訊息';

  @override
  String get chatLoadingConversations => '正在載入對話。';

  @override
  String get chatLoadingMembers => '正在載入成員。';

  @override
  String get chatLoadingMessages => '正在載入訊息。';

  @override
  String get chatLoadingPeople => '正在載入人員。';

  @override
  String chatLost(String title) {
    return '你已無法檢視對話 $title。';
  }

  @override
  String get chatMakeAdmin => '設為管理員';

  @override
  String get chatMakeMember => '設為成員';

  @override
  String get chatMakeOwner => '移交群組';

  @override
  String chatMemberActions(String name) {
    return '$name 的操作';
  }

  @override
  String get chatMembers => '成員';

  @override
  String chatMembersCount(String count) {
    return '成員：$count';
  }

  @override
  String get chatMembersFailed => '無法載入成員清單。';

  @override
  String chatMembersTitle(String title) {
    return '$title 的成員';
  }

  @override
  String get chatMessageActions => '訊息操作';

  @override
  String get chatMessageDeleted => '此訊息已被刪除。';

  @override
  String chatMessageTo(String title) {
    return '傳給 $title 的訊息';
  }

  @override
  String chatMessagesLabel(String title) {
    return '與 $title 的訊息';
  }

  @override
  String get chatMessagesMatching => '訊息';

  @override
  String get chatMute => '靜音';

  @override
  String get chatMuted => '已靜音，僅當訊息提及你時才會通知。';

  @override
  String get chatNew => '新對話';

  @override
  String get chatNewDirect => '單人';

  @override
  String get chatNewGroup => '群組';

  @override
  String get chatNewKind => '對話對象';

  @override
  String get chatNewMessage => '新訊息';

  @override
  String chatNewMessageFrom(String name) {
    return '來自 $name 的新訊息';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新對話';

  @override
  String get chatNoConversation => '未開啟對話';

  @override
  String get chatNoConversationsFiltered => '沒有符合的對話。';

  @override
  String get chatNoMembers => '尚無成員。';

  @override
  String get chatNoMessages => '尚無訊息，輸入第一則訊息吧。';

  @override
  String get chatNoPeople => '目前沒有可聊天的人員。';

  @override
  String get chatNoPeopleFound => '沒有符合的人員。';

  @override
  String get chatNoPermission => '您沒有執行此操作的權限。請聯絡管理員。';

  @override
  String get chatNoSmsNumbers => '你的號碼尚未啟用簡訊功能。';

  @override
  String get chatNotificationChannel => '聊天訊息';

  @override
  String get chatNotificationReply => '回覆';

  @override
  String get chatNotificationReplyHint => '輸入回覆';

  @override
  String get chatNumbersFailed => '無法載入簡訊號碼。';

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
  String get chatPeopleFailed => '無法載入人員清單。';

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
  String get chatReadOnlyNotice => '請先接手此對話再回覆。';

  @override
  String chatRemoveFile(String name) {
    return '移除 $name';
  }

  @override
  String get chatRemoveMember => '移除';

  @override
  String get chatRemoveMemberText => '對方將無法再看到此群組與其訊息。';

  @override
  String chatRemoveMemberTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get chatRename => '重新命名';

  @override
  String get chatRenameTitle => '重新命名群組';

  @override
  String get chatReopen => '重新開啟';

  @override
  String get chatReply => '回覆';

  @override
  String chatReplyingTo(String name) {
    return '正在回覆 $name';
  }

  @override
  String get chatRetry => '重試';

  @override
  String get chatRoleAdmin => '管理員';

  @override
  String get chatRoleMember => '成員';

  @override
  String get chatRoleOwner => '擁有者';

  @override
  String get chatSaveEdit => '儲存';

  @override
  String get chatSaveFile => '儲存檔案';

  @override
  String get chatSearchConversations => '搜尋對話';

  @override
  String get chatSearchPeople => '搜尋人員';

  @override
  String get chatSeen => '已讀';

  @override
  String get chatSend => '傳送';

  @override
  String get chatSendFailed => '訊息傳送失敗。';

  @override
  String get chatSending => '傳送中';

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
  String get chatSmsFirstMessage => '第一則訊息';

  @override
  String get chatSmsFrom => '發訊號碼';

  @override
  String get chatSmsTo => '收訊號碼';

  @override
  String get chatSmsToHint => '依撥號方式輸入，例如 030 23125821。';

  @override
  String chatSmsVia(String number) {
    return '傳至 $number 的簡訊';
  }

  @override
  String get chatSomeone => '某人';

  @override
  String get chatStart => '開始';

  @override
  String get chatStartFailed => '無法開始對話。';

  @override
  String get chatStateActive => '已接手';

  @override
  String get chatStateClosed => '已處理';

  @override
  String get chatStateWaiting => '等待中';

  @override
  String chatSystemClosed(String name) {
    return '$name 將對話標記為已處理。';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return '因連續 $days 天無訊息而自動關閉。';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name 希望重新接收訊息。';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name 要求不再接收訊息。';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name 建立了群組 $title。';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name 將群組重新命名為 $title。';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name 新增了 $member。';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name 離開了群組。';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name 移除了 $member。';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name 將 $member 設為管理員。';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name 將 $member 設為成員。';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name 將群組移交給 $member。';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name 重新開啟了對話。';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name 接手了對話。';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name 將對話退回至 $to。';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name 將對話轉交給 $to。';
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
    return '由 $name 負責';
  }

  @override
  String chatTooLong(String max) {
    return '訊息超過 $max 個字元。';
  }

  @override
  String get chatTranscriptHint => '留空則不寄送郵件。';

  @override
  String get chatTranscriptTo => '將對話紀錄寄送至信箱';

  @override
  String get chatTransfer => '轉交';

  @override
  String chatTransferBack(String name) {
    return '退回至 $name，由首位回覆的人接手';
  }

  @override
  String get chatTransferFailed => '無法轉交對話。';

  @override
  String chatTransferTitle(String title) {
    return '轉交 $title';
  }

  @override
  String chatTypingMany(String count) {
    return '正在輸入的人數：$count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name 正在輸入。';
  }

  @override
  String get chatUnmute => '取消靜音';

  @override
  String get chatUploadFailed => '檔案上傳失敗。';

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
    return '$name（你）';
  }

  @override
  String get close => '關閉';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '繼續';

  @override
  String get commonCopied => '已複製到剪貼板';

  @override
  String get commonDone => '完成';

  @override
  String get commonNobodyMatches => '沒有符合的人。';

  @override
  String get commonRefresh => '重新整理';

  @override
  String get commonRetry => '重試';

  @override
  String get commonToday => '今天';

  @override
  String get commonYesterday => '昨天';

  @override
  String get contactKindFax => '傳真';

  @override
  String get contactKindHome => '住家';

  @override
  String get contactKindMobile => '手機';

  @override
  String get contactKindOther => '其他';

  @override
  String get contactKindWork => '公司';

  @override
  String get decline => '拒接';

  @override
  String get deleteLabel => '刪除';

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
  String get dialPad => '撥號鍵盤';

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
  String get queuesActionFailed => '操作未成功，請再試一次。';

  @override
  String get queuesEndBreak => '結束休息';

  @override
  String get queuesLogInAll => '全部登入';

  @override
  String get queuesLogOutAll => '全部登出';

  @override
  String get queuesLoggedIn => '已登入';

  @override
  String queuesLoggedInTo(String name) {
    return '已登入 $name';
  }

  @override
  String get queuesMineFailed => '無法載入你的佇列。';

  @override
  String get queuesOnBreakSince => '休息開始於';

  @override
  String get queuesStateAvailable => '空閒';

  @override
  String get queuesStateBusy => '通話中';

  @override
  String get queuesStateLoggedOut => '已登出';

  @override
  String get queuesStateOnBreak => '休息中';

  @override
  String get queuesStateRinging => '響鈴中';

  @override
  String get queuesStateWrapUp => '話後處理';

  @override
  String get queuesTakeBreak => '休息一下';

  @override
  String get queuesTitle => '我的佇列';

  @override
  String get readOnlyPage => '您可以檢視此頁面，但無法變更。';

  @override
  String get recentAddContact => '加入聯絡人';

  @override
  String get recentAll => '全部';

  @override
  String get recentCallBack => '回撥';

  @override
  String get recentContactsDenied => '請在手機設定中允許存取聯絡人以儲存此號碼。';

  @override
  String get recentCopyNumber => '複製號碼';

  @override
  String get recentDetailFailed => '無法載入通話詳細資料。';

  @override
  String get recentEarpiece => '聽筒';

  @override
  String get recentElsewhere => '由他人接聽';

  @override
  String get recentEmptyIncoming => '沒有來電。';

  @override
  String get recentEmptyMissed => '沒有未接來電。';

  @override
  String get recentEmptyOutgoing => '沒有去電。';

  @override
  String get recentEmptyText => '你在任何裝置上撥打和接聽的電話都會顯示在這裡。';

  @override
  String get recentEmptyTitle => '還沒有通話';

  @override
  String get recentFactCall => '通話';

  @override
  String get recentFactDevice => '裝置';

  @override
  String get recentFactLength => '長度';

  @override
  String get recentFactLine => '線路';

  @override
  String get recentFactQuality => '品質';

  @override
  String get recentFactQueue => '佇列';

  @override
  String get recentFactWhen => '時間';

  @override
  String get recentHiddenNumber => '隱藏號碼';

  @override
  String get recentIncoming => '來電';

  @override
  String recentKindIncoming(String number) {
    return '來電，$number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return '經由 $line 來電';
  }

  @override
  String recentKindMissed(String number) {
    return '未接，$number';
  }

  @override
  String recentKindOutgoing(String number) {
    return '去電，$number';
  }

  @override
  String get recentLoadFailed => '無法載入通話。';

  @override
  String get recentLoadMore => '載入更多';

  @override
  String get recentMissed => '未接';

  @override
  String get recentNoExtension => '你的帳號還沒有分機號碼。';

  @override
  String get recentOpenDialPad => '開啟撥號鍵盤';

  @override
  String get recentOutgoing => '撥出';

  @override
  String get recentPause => '暫停';

  @override
  String get recentPlay => '播放';

  @override
  String get recentPlayerFailed => '無法播放音訊。';

  @override
  String get recentPosition => '位置';

  @override
  String get recentRecordingForbidden => '你無法在此伺服器上收聽錄音。';

  @override
  String get recentRecordingProcessing => '正在準備錄音。';

  @override
  String get recentRecordingTitle => '錄音';

  @override
  String get recentSavedContact => '已儲存到聯絡人';

  @override
  String recentSpeakerChannel(String channel) {
    return '說話者 $channel';
  }

  @override
  String get recentSummaryTitle => '摘要';

  @override
  String get recentTranscribe => '轉寫';

  @override
  String get recentTranscriptLoadFailed => '無法載入逐字稿。';

  @override
  String get recentTranscriptNone => '沒有逐字稿。';

  @override
  String get recentTranscriptPending => '正在製作逐字稿。';

  @override
  String get recentTranscriptSilent => '沒有人說話。';

  @override
  String get recentTranscriptTitle => '逐字稿';

  @override
  String get record => '錄音';

  @override
  String get recoveryCode => '復原碼';

  @override
  String get refresh => '重新整理';

  @override
  String get retry => '重試';

  @override
  String get save => '儲存';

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
  String get speechMakeTranscript => '轉寫';

  @override
  String get speechMakeTranscriptAgain => '重新轉寫';

  @override
  String get speechSummaryPending => '正在撰寫摘要。';

  @override
  String get speechSummaryTitle => '摘要';

  @override
  String speechTranscriptFailed(String reason) {
    return '沒有逐字稿：$reason';
  }

  @override
  String get speechTranscriptPending => '正在製作逐字稿。';

  @override
  String get speechTranscriptSilent => '沒有人說話。';

  @override
  String get speechTranscriptTitle => '逐字稿';

  @override
  String get statusActive => '啟用';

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
  String get stop => '停止';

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
  String tabsRecentCount(String count) {
    return '最近 ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return '最近，$count 通未接來電';
  }

  @override
  String get tabsTeam => '團隊';

  @override
  String get tabsVoicemail => '語音信箱';

  @override
  String get teamAllDepartments => '所有部門';

  @override
  String get teamChatAction => '聊天';

  @override
  String get teamDepartment => '部門';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department，分機 $number';
  }

  @override
  String get teamEmptyText => '你的同事及其狀態會顯示在這裡。';

  @override
  String get teamEmptyTitle => '沒有可顯示的同事';

  @override
  String get teamEveryone => '所有人';

  @override
  String teamExtensionLine(String number) {
    return '分機 $number';
  }

  @override
  String get teamFavourite => '最愛';

  @override
  String get teamFavouriteFailed => '無法儲存最愛。請重試。';

  @override
  String get teamFavourites => '最愛';

  @override
  String get teamFavouritesOnly => '僅顯示最愛';

  @override
  String get teamLoadFailed => '無法載入同事。';

  @override
  String get teamNobodyMatches => '團隊中沒有符合的項目。';

  @override
  String get teamNumbers => '號碼';

  @override
  String get teamPresenceOffline => '離線';

  @override
  String get teamPresenceOnCall => '通話中';

  @override
  String get teamPresenceOnHold => '保留中';

  @override
  String get teamPresenceRinging => '響鈴中';

  @override
  String get teamQueueBreak => '休息中';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state，無人等待';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state，$count 人等待';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active/$total 已啟用';
  }

  @override
  String get teamSearch => '搜尋團隊';

  @override
  String get teamStatusCustom1 => '午餐';

  @override
  String get teamStatusCustom2 => '出差';

  @override
  String get teamStatusNote => '狀態';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '淺色';

  @override
  String get today => '今天';

  @override
  String get undo => '復原';

  @override
  String get username => '使用者名稱';

  @override
  String get voicemailAccessDenied => '你沒有權限檢視或變更此語音信箱。';

  @override
  String get voicemailActionFailed => '沒有成功。請再試一次。';

  @override
  String get voicemailActiveGreeting => '目前的問候語';

  @override
  String get voicemailAudioFailed => '無法播放錄音，請重試。';

  @override
  String get voicemailAudioOutput => '音訊輸出';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return '音訊輸出：$output';
  }

  @override
  String get voicemailBluetooth => '藍牙';

  @override
  String get voicemailBoxOff => '關閉：來電者無法留言';

  @override
  String get voicemailBoxPicker => '語音信箱';

  @override
  String get voicemailCallBack => '回撥';

  @override
  String get voicemailChatUnavailable => '無法開啟與這位同事的聊天。';

  @override
  String get voicemailColCaller => '來電者';

  @override
  String get voicemailColLength => '長度';

  @override
  String get voicemailColReceived => '收到時間';

  @override
  String get voicemailDelete => '刪除留言';

  @override
  String get voicemailDeletedDone => '留言已刪除。';

  @override
  String get voicemailDeliveryAttach => '附上錄音的郵件';

  @override
  String get voicemailDeliveryAttachDelete => '附上錄音的郵件，然後刪除錄音';

  @override
  String get voicemailDeliveryNone => '不寄郵件';

  @override
  String get voicemailDeliveryNotify => '附上連結的郵件';

  @override
  String get voicemailEarpiece => '聽筒';

  @override
  String get voicemailEmptyFiltered => '沒有符合篩選條件的留言。';

  @override
  String get voicemailEmptyText => '給你的留言和你可以收聽的信箱會顯示在這裡。';

  @override
  String get voicemailEmptyTitle => '沒有留言';

  @override
  String get voicemailFilterAll => '全部';

  @override
  String get voicemailFilterHeard => '已聽';

  @override
  String get voicemailFilterNew => '新留言';

  @override
  String get voicemailForward => '轉寄';

  @override
  String get voicemailForwardHint => '目標語音信箱會收到一份副本；本信箱保留留言。';

  @override
  String get voicemailForwardPick => '選擇語音信箱';

  @override
  String get voicemailForwardTitle => '轉寄留言';

  @override
  String voicemailForwardedDone(String box) {
    return '已將副本寄到 $box。';
  }

  @override
  String get voicemailGreetingBusy => '通話中';

  @override
  String get voicemailGreetingBusyHint => '在你正在進行另一通電話時播放。';

  @override
  String get voicemailGreetingByPhone => '以電話錄製';

  @override
  String get voicemailGreetingDefault => '預設提示音';

  @override
  String get voicemailGreetingDelete => '刪除問候語';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return '刪除問候語「$greeting」？將再次播放預設提示音。';
  }

  @override
  String get voicemailGreetingDeleteTitle => '刪除此問候語？';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return '問候語「$greeting」已刪除。';
  }

  @override
  String get voicemailGreetingName => '你的名字';

  @override
  String get voicemailGreetingNameHint => '在預設提示音中代替號碼念出。';

  @override
  String get voicemailGreetingTemporary => '暫時';

  @override
  String get voicemailGreetingTemporaryHint => '開啟期間取代其他問候語播放，例如休假時。';

  @override
  String get voicemailGreetingUnavailable => '無法接聽';

  @override
  String get voicemailGreetingUnavailableHint => '沒人接聽或沒有電話在線上時播放。';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return '問候語「$greeting」已儲存。';
  }

  @override
  String get voicemailGreetingUploadedState => '已上傳';

  @override
  String get voicemailGreetingsFailed => '無法載入問候語。';

  @override
  String get voicemailGreetingsIntro => '來電者在提示音前會聽到問候語。沒有自己的問候語時播放預設提示音。';

  @override
  String get voicemailGroupAdmin => '語音信箱';

  @override
  String get voicemailGroupMenu => '撥入選單';

  @override
  String get voicemailGroupMenuDesc => '在電話上撥 *97，或從外部撥入並輸入語音信箱及其 PIN。';

  @override
  String get voicemailGroupTemporary => '暫時問候語';

  @override
  String get voicemailHeadphones => '耳機';

  @override
  String get voicemailLanguageDe => '德文';

  @override
  String get voicemailLanguageDefault => '與部門相同';

  @override
  String get voicemailLanguageEn => '英文';

  @override
  String get voicemailListFailed => '無法載入留言。';

  @override
  String get voicemailListen => '收聽';

  @override
  String get voicemailLoadFailed => '無法載入你的語音信箱。';

  @override
  String get voicemailLoadMore => '顯示更多';

  @override
  String get voicemailLockedUntil => '因 PIN 錯誤而鎖定，直到';

  @override
  String get voicemailMailAddressInvalid => '請輸入有效的電子郵件地址，或保持空白。';

  @override
  String get voicemailMarkHeard => '標為已聽';

  @override
  String get voicemailMarkNew => '標為新留言';

  @override
  String get voicemailMicDeniedText => 'NeoPBX 需要使用麥克風來錄製問候語。請在手機設定中為 NeoPBX 開啟麥克風，然後重試。';

  @override
  String voicemailNewCount(String count) {
    return '$count 則新留言';
  }

  @override
  String get voicemailNoBox => '你的帳戶沒有分機，因此沒有語音信箱。';

  @override
  String get voicemailNoForwardTargets => '沒有其他可轉寄的語音信箱。';

  @override
  String get voicemailPause => '暫停';

  @override
  String get voicemailPinAgain => '再次輸入相同的 PIN';

  @override
  String get voicemailPinChange => '變更 PIN…';

  @override
  String get voicemailPinChoose => '設定 PIN…';

  @override
  String get voicemailPinInvalid => '請輸入 4 到 12 位數字。';

  @override
  String get voicemailPinMismatch => '兩次輸入的 PIN 不一樣。';

  @override
  String get voicemailPinNew => '新 PIN';

  @override
  String get voicemailPinRules => '只能是數字，至少四位。重複數字、1234 這類連續數字和分機號碼會被拒絕。';

  @override
  String get voicemailPinSave => '儲存 PIN';

  @override
  String get voicemailPinSaved => 'PIN 已儲存。';

  @override
  String get voicemailPinSetHelp => '此語音信箱已設定 PIN。';

  @override
  String get voicemailPinUnsetHelp => '沒有 PIN 時，語音信箱只能從它自己的電話開啟。';

  @override
  String get voicemailPlay => '播放';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return '播放速度：$speed';
  }

  @override
  String get voicemailRecordAgain => '重新錄製';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '錄製$greeting';
  }

  @override
  String get voicemailRecording => '正在錄製';

  @override
  String get voicemailScrubPosition => '留言播放位置';

  @override
  String get voicemailSelectMessage => '選擇一則留言以收聽並閱讀逐字稿。';

  @override
  String get voicemailSetDelivery => '新留言郵件';

  @override
  String get voicemailSetDeliveryHelp => '寄到下方的地址，否則寄到帳戶的地址。';

  @override
  String get voicemailSetEnabled => '來電者可以留言';

  @override
  String get voicemailSetEnabledHelp => '關閉：沒人能進入語音信箱，留言指示燈保持熄滅。';

  @override
  String get voicemailSetLanguage => '提示音語言';

  @override
  String get voicemailSetLanguageHelp => '來電者和撥入選單聽到的語言。';

  @override
  String get voicemailSetLocked => '鎖定';

  @override
  String get voicemailSetMailAddress => '郵件地址';

  @override
  String get voicemailSetMailAddressHelp => '留空：使用你帳戶的地址。';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => '在留言前念出來電者';

  @override
  String get voicemailSetPlayReceivedAt => '念出留言到達的時間';

  @override
  String get voicemailSetSkipPin => '從我自己的電話使用時不需 PIN';

  @override
  String get voicemailSetSkipPinHelp => '在你的任一裝置上撥 *97 會立即開啟語音信箱。';

  @override
  String get voicemailSetTakeUnanswered => '接收沒人接聽的來電';

  @override
  String get voicemailSetTakeUnansweredHelp => '當沒有轉接規則接收未接、忙線或找不到電話的來電時，來電會到這裡。';

  @override
  String get voicemailSetTemporary => '播放暫時問候語';

  @override
  String get voicemailSetTemporaryHelp => '來電者會聽到它，而不是其他問候語。';

  @override
  String get voicemailSetTemporaryMissing => '請先錄製或上傳暫時問候語。';

  @override
  String get voicemailSettingsSaved => '已儲存語音信箱設定。';

  @override
  String get voicemailStateHeard => '已聽';

  @override
  String get voicemailStateNew => '新留言';

  @override
  String get voicemailTabGreetings => '問候語';

  @override
  String voicemailTabNewLabel(String count) {
    return '語音信箱，$count 則新留言';
  }

  @override
  String get voicemailTabSettings => '設定';

  @override
  String get voicemailUnknownCaller => '不明來電者';

  @override
  String get voicemailUnlock => '解除鎖定';

  @override
  String get voicemailUnlocked => '鎖定已解除。';

  @override
  String get yesterday => '昨天';
}
