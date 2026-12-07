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
  String get chatEmptyText => '与同事的聊天和来自外部的消息会显示在这里。';

  @override
  String get chatEmptyTitle => '还没有会话';

  @override
  String get close => '关闭';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '继续';

  @override
  String get commonDone => '完成';

  @override
  String get commonLoading => '加载中...';

  @override
  String get commonNobodyMatches => '没有匹配的人。';

  @override
  String get commonNone => '无';

  @override
  String get commonOff => '关';

  @override
  String get commonOn => '开';

  @override
  String get commonReadOnlyPage => '您可以查看此页面，但无法更改。';

  @override
  String get commonRefresh => '刷新';

  @override
  String get commonRetry => '重试';

  @override
  String get dayFriday => 'Friday';

  @override
  String get dayMonday => 'Monday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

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
  String get errorNetwork => '无法连接到服务器。请检查网络连接后重试。';

  @override
  String get errorNoPermission => '您没有执行此操作的权限。请联系管理员。';

  @override
  String get errorTryAgain => '重试';

  @override
  String forwardingAllCallers(String when) {
    return '$when：所有来电者';
  }

  @override
  String get forwardingAllCallersShort => '所有来电者';

  @override
  String get forwardingBoxUnknown => '你无法查看的语音信箱';

  @override
  String get forwardingBusyNow => '通话中';

  @override
  String get forwardingCallerPattern => '来电者';

  @override
  String get forwardingCallerPatternHint => '号码、分机、anonymous，或开头或结尾带 * 的数字。留空表示所有来电者。';

  @override
  String forwardingCallersLine(String pattern) {
    return '来电者：$pattern';
  }

  @override
  String get forwardingChooseBox => '选择语音信箱';

  @override
  String get forwardingChooseExtension => '选择分机';

  @override
  String get forwardingColDays => '日期';

  @override
  String get forwardingDaysEvery => '每天';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days，$from 至 $to';
  }

  @override
  String get forwardingDaysWeekdays => '周一至周五';

  @override
  String get forwardingDaysWeekend => '周末';

  @override
  String get forwardingDid => '被叫号码';

  @override
  String get forwardingDidHint => '仅限打到此号码的来电。留空表示所有来电。';

  @override
  String forwardingDidLine(String number) {
    return '打到 $number';
  }

  @override
  String get forwardingDndNote => '免打扰不会让任何设备振铃。来电会转到下方规则指定的位置，或结束。';

  @override
  String get forwardingDuration => '持续多久';

  @override
  String get forwardingDurationHint => '之后状态会恢复为之前的状态。';

  @override
  String get forwardingDurationNone => '直到我更改';

  @override
  String get forwardingExceptionAdd => '添加例外';

  @override
  String get forwardingExceptionAddTitle => '添加例外';

  @override
  String get forwardingExceptionDelete => '删除';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '删除例外 $name？其来电将重新按状态规则处理。';
  }

  @override
  String get forwardingExceptionDeleteTitle => '删除例外';

  @override
  String get forwardingExceptionDeleted => '已删除例外。';

  @override
  String get forwardingExceptionDestination => '来电去向';

  @override
  String get forwardingExceptionEdit => '编辑';

  @override
  String get forwardingExceptionEditTitle => '编辑例外';

  @override
  String get forwardingExceptionName => '名称';

  @override
  String get forwardingExceptionNameHint => '便于再次找到，例如汉堡办公室。';

  @override
  String get forwardingExceptionSave => '保存例外';

  @override
  String get forwardingExceptionSaved => '已保存例外。';

  @override
  String get forwardingExceptionUnnamed => '未命名';

  @override
  String get forwardingExceptionsEmpty => '没有例外。所有来电都按状态规则处理。';

  @override
  String get forwardingExceptionsNote => '例外按此顺序先于状态规则生效。第一个与来电者、号码和时间相符的例外接收来电。';

  @override
  String get forwardingExceptionsTitle => '例外';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when：外部来电者';
  }

  @override
  String get forwardingFrom => '从';

  @override
  String get forwardingHoursInvalid => '请填写两个时间或都不填，且两个时间不同。';

  @override
  String get forwardingHoursNote => '不选日期表示每天，不填时间表示全天。时间按部门所在时区计算。';

  @override
  String get forwardingHoursTitle => '日期和时间';

  @override
  String get forwardingIgnoreRingGroups => '振铃组来电时不呼叫我';

  @override
  String forwardingInternalCallers(String when) {
    return '$when：本电话系统的来电者';
  }

  @override
  String get forwardingLoadFailed => '无法加载。';

  @override
  String get forwardingMessage => '消息';

  @override
  String get forwardingMessageHint => '其他人会在你的状态旁看到它，例如下午 2 点回来。';

  @override
  String get forwardingMobileConfirm => '在手机上按 1 接听来电';

  @override
  String get forwardingMobileConfirmHint => '手机会听到提示音，按 1 接听。如果是手机的语音信箱接听，来电算作未接。';

  @override
  String get forwardingMobileNumber => '手机号码';

  @override
  String get forwardingMobileNumberHint => '我的手机拨打的号码。来电会像你自己拨出的电话一样外呼，并受你的呼叫限制约束。';

  @override
  String get forwardingMobileTitle => '我的手机';

  @override
  String get forwardingMultipleCalls => '通话中也接受其他来电';

  @override
  String get forwardingMultipleCallsHint => '关闭：通话时，新来电按忙线规则处理。';

  @override
  String get forwardingNameCustom1 => '第一个自定义状态的名称';

  @override
  String get forwardingNameCustom2 => '第二个自定义状态的名称';

  @override
  String get forwardingNamesNote => '你为两个自定义状态起的名称。留空则使用电话系统的名称。';

  @override
  String get forwardingNamesTitle => '状态名称';

  @override
  String get forwardingNoExtension => '你的账户没有分机，因此没有状态和转接。请向管理员申请一个分机。';

  @override
  String get forwardingPush => '向应用推送来电通知';

  @override
  String get forwardingQueues => '队列';

  @override
  String get forwardingQueuesHint => '此状态如何处理你的队列登录。';

  @override
  String get forwardingQueuesKeep => '保持不变';

  @override
  String get forwardingQueuesLogIn => '登录我的队列';

  @override
  String get forwardingQueuesLogOut => '退出我的队列';

  @override
  String get forwardingRingDevices => '让我的设备振铃';

  @override
  String get forwardingRingDevicesHint => '关闭后，每个来电会立即按无人接听规则处理。';

  @override
  String get forwardingRingMobile => '同时让我的手机振铃';

  @override
  String get forwardingRingMobileHint => '需要在下方填写手机号码。';

  @override
  String get forwardingRingSeconds => '振铃时间（秒）';

  @override
  String get forwardingRingSecondsHint => '设备振铃多久后来电算作未接。0 表示使用分机的振铃时间。';

  @override
  String get forwardingRingSecondsInvalid => '振铃时间为 0 或 5 到 600 秒。';

  @override
  String get forwardingRulesNote => '选择一种状态，然后设置其来电的去向。本电话系统的来电者和外部来电者可以转到不同位置。';

  @override
  String get forwardingRulesTitle => '按状态转接';

  @override
  String get forwardingSameForAll => '对所有来电者相同';

  @override
  String get forwardingSave => '保存转接';

  @override
  String get forwardingSaveFailed => '无法保存转接。';

  @override
  String get forwardingSaved => '已保存转接。';

  @override
  String get forwardingSendTo => '来电转到';

  @override
  String get forwardingStatusCustom1 => '午休';

  @override
  String get forwardingStatusCustom2 => '出差';

  @override
  String get forwardingTargetBusy => '忙音';

  @override
  String get forwardingTargetExtension => '其他分机';

  @override
  String get forwardingTargetExternal => '外部号码';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status 的某条规则缺少分机或号码。';
  }

  @override
  String get forwardingTargetMissing => '请选择分机或输入号码。';

  @override
  String get forwardingTargetMyMobile => '我的手机';

  @override
  String get forwardingTargetNone => '不转接，结束通话';

  @override
  String get forwardingTargetVoicemail => '语音信箱';

  @override
  String get forwardingTo => '至';

  @override
  String forwardingUntilLine(String at, String status) {
    return '截至 $at，之后为 $status';
  }

  @override
  String get forwardingWhenBusy => '忙线时';

  @override
  String get forwardingWhenBusyHint => '当你不再接听来电或拒接一个来电时。';

  @override
  String get forwardingWhenNoAnswer => '无人接听时';

  @override
  String get forwardingWhenNoAnswerHint => '振铃时间结束后，或在没有设备振铃时立即。';

  @override
  String get forwardingWhenUnregistered => '没有设备在线时';

  @override
  String get forwardingWhenUnregisteredHint => '当你的电话、应用和网页电话都没有登录时。';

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
  String get sessionsEmpty => '没有会话。';

  @override
  String get sessionsEnd => '结束';

  @override
  String get sessionsEndFailed => '无法结束会话。';

  @override
  String sessionsLastSeen(String time) {
    return '最后活动：$time';
  }

  @override
  String get sessionsLoadFailed => '无法加载会话。';

  @override
  String get sessionsOwnNote => '你的账户当前登录的位置。';

  @override
  String get sessionsSignOutEverywhere => '在所有地方注销…';

  @override
  String get sessionsSignOutEverywhereConfirm => '你账户的每个会话都会结束，包括当前会话。之后你需要重新登录。';

  @override
  String sessionsStartedAt(String date) {
    return '$date 登录';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return '$date 从 $ip 登录';
  }

  @override
  String get sessionsTitle => '会话';

  @override
  String get sessionsUnknownDevice => '未知浏览器';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAllowNotifications => '允许通知';

  @override
  String get settingsAppLock => '应用锁';

  @override
  String get settingsAppLock15m => '15分钟';

  @override
  String get settingsAppLock1m => '1分钟';

  @override
  String get settingsAppLock30m => '30分钟';

  @override
  String get settingsAppLock5m => '5分钟';

  @override
  String get settingsAppLockAfter => '锁定时长';

  @override
  String get settingsAppLockHint => '使用指纹、面容或手机屏幕锁锁定打开应用，并在应用切换器中隐藏内容。来电和通知仍会显示。';

  @override
  String get settingsAppLockImmediately => '立即';

  @override
  String get settingsAppLockUnavailable => '请先在手机设置中启用指纹、面容或屏幕锁。';

  @override
  String get settingsAppLockedReason => '解锁 NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX 已锁定';

  @override
  String get settingsAppUnlock => '解锁';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsCallWaiting => '呼叫等待';

  @override
  String get settingsCallWaitingHint => '通话时允许第二个来电响铃。';

  @override
  String get settingsCalls => '通话';

  @override
  String get settingsClose => '关闭设置';

  @override
  String get settingsDefaultRoute => '默认音频路由';

  @override
  String get settingsDeviceOffline => '离线';

  @override
  String get settingsDeviceOnline => '在线';

  @override
  String get settingsDevicesEmpty => '没有已注册的设备。';

  @override
  String get settingsDevicesHeading => '已注册的设备';

  @override
  String get settingsDevicesNoPermission => '只有管理员可以查看此电话系统上的设备。';

  @override
  String get settingsDiagnostics => '保存诊断信息';

  @override
  String get settingsDiagnosticsFailed => '无法保存诊断文件。';

  @override
  String get settingsDiagnosticsHint => '生成不包含令牌、电话号码或姓名的文件。';

  @override
  String settingsDiagnosticsSaved(String path) {
    return '诊断信息已保存到 $path。';
  }

  @override
  String get settingsForwarding => '呼叫转移';

  @override
  String get settingsForwardingTitle => '状态与转移';

  @override
  String get settingsGallery => '组件库';

  @override
  String get settingsInputLevel => '输入音量';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLicences => '许可证';

  @override
  String get settingsLicencesNotices => '第三方声明';

  @override
  String get settingsLicencesPackages => '软件包';

  @override
  String get settingsMoveDown => '下移';

  @override
  String get settingsMoveUp => '上移';

  @override
  String get settingsNoiseDefault => '默认开启降噪';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifyCalls => '来电';

  @override
  String get settingsNotifyCallsHint => '始终开启，避免漏接来电。';

  @override
  String get settingsNotifyMessages => '消息';

  @override
  String get settingsNotifyMissed => '未接来电';

  @override
  String get settingsNotifyPermissionOff => '手机设置中的通知已关闭。';

  @override
  String get settingsNotifyVoicemail => '语音信箱';

  @override
  String get settingsOpenPhoneSettings => '打开手机设置';

  @override
  String get settingsPermissionDefault => '尚未询问';

  @override
  String get settingsPermissionDenied => '已阻止';

  @override
  String get settingsPermissionGranted => '已允许';

  @override
  String get settingsPhoneCallList => '在手机通话记录中显示通话';

  @override
  String get settingsPhoneSystemActive => '拨号盘从此系统呼出';

  @override
  String get settingsPhoneSystemName => '此手机上的名称';

  @override
  String get settingsPhoneSystemRename => '重命名';

  @override
  String get settingsPhoneSystemRenameTitle => '重命名电话系统';

  @override
  String get settingsPlayTone => '播放铃声';

  @override
  String get settingsRemove => '从此手机移除';

  @override
  String get settingsRemoveText => '应用会退出并忘记此电话系统。你以后可以再次添加。';

  @override
  String settingsRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get settingsRingTone => '铃声';

  @override
  String get settingsRingToneSystem => '手机默认';

  @override
  String get settingsRouteBluetooth => '蓝牙或耳机';

  @override
  String get settingsRouteEarpiece => '听筒';

  @override
  String get settingsRouteSpeaker => '扬声器';

  @override
  String get settingsRunSetup => '重新运行初始设置';

  @override
  String get settingsSameAsPhone => '与手机相同';

  @override
  String get settingsSecurity => '安全';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name：服务器 $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name：版本不可用';
  }

  @override
  String get settingsSessionsAndDevices => '会话和设备';

  @override
  String get settingsSessionsThisPhone => '此手机';

  @override
  String get settingsSignInAgain => '重新登录';

  @override
  String get settingsSignOutPhone => '从此手机退出登录';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return '在重新登录之前，此手机将不再接收来自 $name 的来电。';
  }

  @override
  String get settingsStopTest => '停止';

  @override
  String get settingsTestMic => '测试麦克风';

  @override
  String get settingsTestSpeaker => '播放测试音';

  @override
  String get settingsTextSize => '文字大小';

  @override
  String get settingsTextSizeHint => '跟随手机的文字大小设置。';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsToneBright => '明亮';

  @override
  String get settingsToneChord => '和弦';

  @override
  String get settingsToneClassic => '经典';

  @override
  String get settingsToneSoft => '柔和';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsVibration => '振动';

  @override
  String get setupAudioText => '说点什么。麦克风收到声音时，音量条会移动。';

  @override
  String get setupAudioTitle => '测试音频';

  @override
  String get setupMicAllow => '允许使用麦克风';

  @override
  String get setupMicAllowed => '已允许使用麦克风。';

  @override
  String get setupMicText => 'NeoPBX 需要麦克风才能拨打和接听电话。仅在通话期间传输音频。';

  @override
  String get setupNotificationsAllowed => '已允许通知。';

  @override
  String get setupNotificationsText => 'NeoPBX 使用通知提醒你接听来电、查看消息和语音信箱。';

  @override
  String get setupPlayTestSound => '播放测试音';

  @override
  String get setupSkip => '跳过';

  @override
  String get setupStart => '开始';

  @override
  String setupStep(String current, String total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get setupSystemText => '拨号盘的通话将通过此电话系统呼出。你可以稍后在设置中添加其他系统。';

  @override
  String get setupSystemTitle => '选择你的电话系统';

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
  String get statusClear => '清除状态';

  @override
  String get statusCustomTime => '选择时间';

  @override
  String get statusDnd => '免打扰';

  @override
  String get statusDndDetail => '来电转到语音信箱';

  @override
  String get statusDuration1h => '1小时';

  @override
  String get statusDuration2h => '2小时';

  @override
  String get statusDuration30m => '30分钟';

  @override
  String get statusDuration4h => '4小时';

  @override
  String get statusDuration8h => '8小时';

  @override
  String get statusNoRingDetail => '来电不会在你的设备上响铃';

  @override
  String get statusRevertTo => '之后恢复为';

  @override
  String get statusSave => '保存';

  @override
  String get statusTitle => '你的状态';

  @override
  String statusUntilShort(String time) {
    return '至 $time';
  }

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
  String get chatEmptyText => '與同事的聊天和來自外部的訊息會顯示在這裡。';

  @override
  String get chatEmptyTitle => '還沒有對話';

  @override
  String get close => '關閉';

  @override
  String get commonBack => '返回';

  @override
  String get commonContinue => '繼續';

  @override
  String get commonDone => '完成';

  @override
  String get commonLoading => '加載中...';

  @override
  String get commonNobodyMatches => '沒有符合的人。';

  @override
  String get commonNone => '無';

  @override
  String get commonOff => '關';

  @override
  String get commonOn => '開';

  @override
  String get commonReadOnlyPage => '您可以檢視此頁面，但無法變更。';

  @override
  String get commonRefresh => '重新整理';

  @override
  String get commonRetry => '重試';

  @override
  String get dayFriday => 'Friday';

  @override
  String get dayMonday => 'Monday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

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
  String get errorNetwork => '無法連線到伺服器。請檢查網路連線後再試一次。';

  @override
  String get errorNoPermission => '您沒有執行此操作的權限。請聯絡管理員。';

  @override
  String get errorTryAgain => '重試';

  @override
  String forwardingAllCallers(String when) {
    return '$when：所有來電者';
  }

  @override
  String get forwardingAllCallersShort => '所有來電者';

  @override
  String get forwardingBoxUnknown => '你無法檢視的語音信箱';

  @override
  String get forwardingBusyNow => '通話中';

  @override
  String get forwardingCallerPattern => '來電者';

  @override
  String get forwardingCallerPatternHint => '號碼、分機、anonymous，或開頭或結尾帶 * 的數字。留空表示所有來電者。';

  @override
  String forwardingCallersLine(String pattern) {
    return '來電者：$pattern';
  }

  @override
  String get forwardingChooseBox => '選擇語音信箱';

  @override
  String get forwardingChooseExtension => '選擇分機';

  @override
  String get forwardingColDays => '日期';

  @override
  String get forwardingDaysEvery => '每天';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days，$from 至 $to';
  }

  @override
  String get forwardingDaysWeekdays => '星期一至星期五';

  @override
  String get forwardingDaysWeekend => '週末';

  @override
  String get forwardingDid => '被叫號碼';

  @override
  String get forwardingDidHint => '僅限打到此號碼的來電。留空表示所有來電。';

  @override
  String forwardingDidLine(String number) {
    return '打到 $number';
  }

  @override
  String get forwardingDndNote => '勿擾不會讓任何裝置響鈴。來電會轉到下方規則指定的位置，或結束。';

  @override
  String get forwardingDuration => '持續多久';

  @override
  String get forwardingDurationHint => '之後狀態會恢復為之前的狀態。';

  @override
  String get forwardingDurationNone => '直到我變更';

  @override
  String get forwardingExceptionAdd => '新增例外';

  @override
  String get forwardingExceptionAddTitle => '新增例外';

  @override
  String get forwardingExceptionDelete => '刪除';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '刪除例外 $name？其來電將重新依狀態規則處理。';
  }

  @override
  String get forwardingExceptionDeleteTitle => '刪除例外';

  @override
  String get forwardingExceptionDeleted => '已刪除例外。';

  @override
  String get forwardingExceptionDestination => '來電去向';

  @override
  String get forwardingExceptionEdit => '編輯';

  @override
  String get forwardingExceptionEditTitle => '編輯例外';

  @override
  String get forwardingExceptionName => '名稱';

  @override
  String get forwardingExceptionNameHint => '方便再次找到，例如漢堡辦公室。';

  @override
  String get forwardingExceptionSave => '儲存例外';

  @override
  String get forwardingExceptionSaved => '已儲存例外。';

  @override
  String get forwardingExceptionUnnamed => '未命名';

  @override
  String get forwardingExceptionsEmpty => '沒有例外。所有來電都依狀態規則處理。';

  @override
  String get forwardingExceptionsNote => '例外依此順序先於狀態規則生效。第一個符合來電者、號碼和時間的例外接收來電。';

  @override
  String get forwardingExceptionsTitle => '例外';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when：外部來電者';
  }

  @override
  String get forwardingFrom => '從';

  @override
  String get forwardingHoursInvalid => '請填寫兩個時間或都不填，且兩個時間不同。';

  @override
  String get forwardingHoursNote => '不選日期表示每天，不填時間表示全天。時間依部門所在時區計算。';

  @override
  String get forwardingHoursTitle => '日期與時間';

  @override
  String get forwardingIgnoreRingGroups => '響鈴群組來電時不呼叫我';

  @override
  String forwardingInternalCallers(String when) {
    return '$when：本電話系統的來電者';
  }

  @override
  String get forwardingLoadFailed => '無法載入。';

  @override
  String get forwardingMessage => '訊息';

  @override
  String get forwardingMessageHint => '其他人會在你的狀態旁看到它，例如下午 2 點回來。';

  @override
  String get forwardingMobileConfirm => '在手機上按 1 接聽來電';

  @override
  String get forwardingMobileConfirmHint => '手機會聽到提示音，按 1 接聽。如果是手機的語音信箱接聽，來電算作未接。';

  @override
  String get forwardingMobileNumber => '手機號碼';

  @override
  String get forwardingMobileNumberHint => '我的手機撥打的號碼。來電會像你自己撥出的電話一樣外撥，並受你的撥號限制約束。';

  @override
  String get forwardingMobileTitle => '我的手機';

  @override
  String get forwardingMultipleCalls => '通話中也接受其他來電';

  @override
  String get forwardingMultipleCallsHint => '關閉：通話時，新來電依忙線規則處理。';

  @override
  String get forwardingNameCustom1 => '第一個自訂狀態的名稱';

  @override
  String get forwardingNameCustom2 => '第二個自訂狀態的名稱';

  @override
  String get forwardingNamesNote => '你為兩個自訂狀態取的名稱。留空則使用電話系統的名稱。';

  @override
  String get forwardingNamesTitle => '狀態名稱';

  @override
  String get forwardingNoExtension => '你的帳戶沒有分機，因此沒有狀態和轉接。請向管理員申請一個分機。';

  @override
  String get forwardingPush => '向應用程式推送來電通知';

  @override
  String get forwardingQueues => '佇列';

  @override
  String get forwardingQueuesHint => '此狀態如何處理你的佇列登入。';

  @override
  String get forwardingQueuesKeep => '保持不變';

  @override
  String get forwardingQueuesLogIn => '登入我的佇列';

  @override
  String get forwardingQueuesLogOut => '登出我的佇列';

  @override
  String get forwardingRingDevices => '讓我的裝置響鈴';

  @override
  String get forwardingRingDevicesHint => '關閉後，每通來電會立即依無人接聽規則處理。';

  @override
  String get forwardingRingMobile => '同時讓我的手機響鈴';

  @override
  String get forwardingRingMobileHint => '需要在下方填寫手機號碼。';

  @override
  String get forwardingRingSeconds => '響鈴時間（秒）';

  @override
  String get forwardingRingSecondsHint => '裝置響鈴多久後來電算作未接。0 表示使用分機的響鈴時間。';

  @override
  String get forwardingRingSecondsInvalid => '響鈴時間為 0 或 5 到 600 秒。';

  @override
  String get forwardingRulesNote => '選擇一種狀態，然後設定其來電的去向。本電話系統的來電者和外部來電者可以轉到不同位置。';

  @override
  String get forwardingRulesTitle => '依狀態轉接';

  @override
  String get forwardingSameForAll => '對所有來電者相同';

  @override
  String get forwardingSave => '儲存轉接';

  @override
  String get forwardingSaveFailed => '無法儲存轉接。';

  @override
  String get forwardingSaved => '已儲存轉接。';

  @override
  String get forwardingSendTo => '來電轉到';

  @override
  String get forwardingStatusCustom1 => '午休';

  @override
  String get forwardingStatusCustom2 => '出差';

  @override
  String get forwardingTargetBusy => '忙線音';

  @override
  String get forwardingTargetExtension => '其他分機';

  @override
  String get forwardingTargetExternal => '外部號碼';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status 的某條規則缺少分機或號碼。';
  }

  @override
  String get forwardingTargetMissing => '請選擇分機或輸入號碼。';

  @override
  String get forwardingTargetMyMobile => '我的手機';

  @override
  String get forwardingTargetNone => '不轉接，結束通話';

  @override
  String get forwardingTargetVoicemail => '語音信箱';

  @override
  String get forwardingTo => '至';

  @override
  String forwardingUntilLine(String at, String status) {
    return '截至 $at，之後為 $status';
  }

  @override
  String get forwardingWhenBusy => '忙線時';

  @override
  String get forwardingWhenBusyHint => '當你不再接聽來電或拒接一通來電時。';

  @override
  String get forwardingWhenNoAnswer => '無人接聽時';

  @override
  String get forwardingWhenNoAnswerHint => '響鈴時間結束後，或在沒有裝置響鈴時立即。';

  @override
  String get forwardingWhenUnregistered => '沒有裝置在線時';

  @override
  String get forwardingWhenUnregisteredHint => '當你的電話、應用程式和網頁電話都沒有登入時。';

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
  String get sessionsEmpty => '沒有會話。';

  @override
  String get sessionsEnd => '結束';

  @override
  String get sessionsEndFailed => '無法結束會話。';

  @override
  String sessionsLastSeen(String time) {
    return '最後活動：$time';
  }

  @override
  String get sessionsLoadFailed => '無法載入會話。';

  @override
  String get sessionsOwnNote => '你的帳戶當前登入的位置。';

  @override
  String get sessionsSignOutEverywhere => '在所有地方登出…';

  @override
  String get sessionsSignOutEverywhereConfirm => '你帳戶的每個會話都會結束，包括當前會話。之後你需要重新登入。';

  @override
  String sessionsStartedAt(String date) {
    return '$date 登入';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return '$date 從 $ip 登入';
  }

  @override
  String get sessionsTitle => '會話';

  @override
  String get sessionsUnknownDevice => '未知瀏覽器';

  @override
  String get settingsAbout => '關於';

  @override
  String get settingsAllowNotifications => '允許通知';

  @override
  String get settingsAppLock => '應用程式鎖';

  @override
  String get settingsAppLock15m => '15分鐘';

  @override
  String get settingsAppLock1m => '1分鐘';

  @override
  String get settingsAppLock30m => '30分鐘';

  @override
  String get settingsAppLock5m => '5分鐘';

  @override
  String get settingsAppLockAfter => '鎖定時間';

  @override
  String get settingsAppLockHint => '使用指紋、臉部或手機螢幕鎖定來鎖定開啟應用程式，並在應用程式切換器中隱藏內容。來電與通知仍會顯示。';

  @override
  String get settingsAppLockImmediately => '立即';

  @override
  String get settingsAppLockUnavailable => '請先在手機設定中啟用指紋、臉部或螢幕鎖定。';

  @override
  String get settingsAppLockedReason => '解鎖 NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX 已鎖定';

  @override
  String get settingsAppUnlock => '解鎖';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsCallWaiting => '插撥';

  @override
  String get settingsCallWaitingHint => '通話時允許第二通來電響鈴。';

  @override
  String get settingsCalls => '通話';

  @override
  String get settingsClose => '關閉設定';

  @override
  String get settingsDefaultRoute => '預設音訊路徑';

  @override
  String get settingsDeviceOffline => '離線';

  @override
  String get settingsDeviceOnline => '線上';

  @override
  String get settingsDevicesEmpty => '沒有已註冊的裝置。';

  @override
  String get settingsDevicesHeading => '已註冊的裝置';

  @override
  String get settingsDevicesNoPermission => '只有管理員可以檢視此電話系統上的裝置。';

  @override
  String get settingsDiagnostics => '儲存診斷資訊';

  @override
  String get settingsDiagnosticsFailed => '無法儲存診斷檔案。';

  @override
  String get settingsDiagnosticsHint => '產生不包含權杖、電話號碼或姓名的檔案。';

  @override
  String settingsDiagnosticsSaved(String path) {
    return '診斷資訊已儲存至 $path。';
  }

  @override
  String get settingsForwarding => '來電轉接';

  @override
  String get settingsForwardingTitle => '狀態與轉接';

  @override
  String get settingsGallery => '元件庫';

  @override
  String get settingsInputLevel => '輸入音量';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLicences => '授權';

  @override
  String get settingsLicencesNotices => '第三方聲明';

  @override
  String get settingsLicencesPackages => '套件';

  @override
  String get settingsMoveDown => '下移';

  @override
  String get settingsMoveUp => '上移';

  @override
  String get settingsNoiseDefault => '預設開啟降噪';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifyCalls => '來電';

  @override
  String get settingsNotifyCallsHint => '一律開啟，避免漏接來電。';

  @override
  String get settingsNotifyMessages => '訊息';

  @override
  String get settingsNotifyMissed => '未接來電';

  @override
  String get settingsNotifyPermissionOff => '手機設定中的通知已關閉。';

  @override
  String get settingsNotifyVoicemail => '語音信箱';

  @override
  String get settingsOpenPhoneSettings => '開啟手機設定';

  @override
  String get settingsPermissionDefault => '尚未詢問';

  @override
  String get settingsPermissionDenied => '已封鎖';

  @override
  String get settingsPermissionGranted => '已允許';

  @override
  String get settingsPhoneCallList => '在手機通話紀錄中顯示通話';

  @override
  String get settingsPhoneSystemActive => '撥號鍵盤從此系統撥出';

  @override
  String get settingsPhoneSystemName => '此手機上的名稱';

  @override
  String get settingsPhoneSystemRename => '重新命名';

  @override
  String get settingsPhoneSystemRenameTitle => '重新命名電話系統';

  @override
  String get settingsPlayTone => '播放鈴聲';

  @override
  String get settingsRemove => '從這支手機移除';

  @override
  String get settingsRemoveText => 'App 會登出並忘記這個電話系統。你之後可以再新增。';

  @override
  String settingsRemoveTitle(String name) {
    return '移除 $name？';
  }

  @override
  String get settingsRingTone => '鈴聲';

  @override
  String get settingsRingToneSystem => '手機預設';

  @override
  String get settingsRouteBluetooth => '藍牙或耳機';

  @override
  String get settingsRouteEarpiece => '聽筒';

  @override
  String get settingsRouteSpeaker => '擴音器';

  @override
  String get settingsRunSetup => '重新執行初始設定';

  @override
  String get settingsSameAsPhone => '與手機相同';

  @override
  String get settingsSecurity => '安全性';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name：伺服器 $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name：版本無法取得';
  }

  @override
  String get settingsSessionsAndDevices => '工作階段與裝置';

  @override
  String get settingsSessionsThisPhone => '此手機';

  @override
  String get settingsSignInAgain => '重新登入';

  @override
  String get settingsSignOutPhone => '從此手機登出';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return '在重新登入之前，此手機將不再接收來自 $name 的來電。';
  }

  @override
  String get settingsStopTest => '停止';

  @override
  String get settingsTestMic => '測試麥克風';

  @override
  String get settingsTestSpeaker => '播放測試音';

  @override
  String get settingsTextSize => '文字大小';

  @override
  String get settingsTextSizeHint => '跟隨手機的文字大小設定。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsToneBright => '明亮';

  @override
  String get settingsToneChord => '和弦';

  @override
  String get settingsToneClassic => '經典';

  @override
  String get settingsToneSoft => '柔和';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get settingsVibration => '震動';

  @override
  String get setupAudioText => '說些什麼。麥克風收到聲音時，音量條會移動。';

  @override
  String get setupAudioTitle => '測試音訊';

  @override
  String get setupMicAllow => '允許使用麥克風';

  @override
  String get setupMicAllowed => '已允許使用麥克風。';

  @override
  String get setupMicText => 'NeoPBX 需要麥克風才能撥打和接聽電話。僅在通話期間傳輸音訊。';

  @override
  String get setupNotificationsAllowed => '已允許通知。';

  @override
  String get setupNotificationsText => 'NeoPBX 使用通知提醒你接聽來電、查看訊息與語音信箱。';

  @override
  String get setupPlayTestSound => '播放測試音';

  @override
  String get setupSkip => '略過';

  @override
  String get setupStart => '開始';

  @override
  String setupStep(String current, String total) {
    return '第 $current 步，共 $total 步';
  }

  @override
  String get setupSystemText => '撥號鍵盤的通話將透過此電話系統撥出。你可以稍後在設定中新增其他系統。';

  @override
  String get setupSystemTitle => '選擇你的電話系統';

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
  String get statusClear => '清除狀態';

  @override
  String get statusCustomTime => '選擇時間';

  @override
  String get statusDnd => '勿擾';

  @override
  String get statusDndDetail => '來電轉到語音信箱';

  @override
  String get statusDuration1h => '1小時';

  @override
  String get statusDuration2h => '2小時';

  @override
  String get statusDuration30m => '30分鐘';

  @override
  String get statusDuration4h => '4小時';

  @override
  String get statusDuration8h => '8小時';

  @override
  String get statusNoRingDetail => '來電不會在你的裝置上響鈴';

  @override
  String get statusRevertTo => '之後恢復為';

  @override
  String get statusSave => '儲存';

  @override
  String get statusTitle => '你的狀態';

  @override
  String statusUntilShort(String time) {
    return '至 $time';
  }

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
