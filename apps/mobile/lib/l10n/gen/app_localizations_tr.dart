// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get addAddress => 'Adres';

  @override
  String get addChecking => 'Adres kontrol ediliyor';

  @override
  String get addErrorCertificate => 'Bu adresin sertifikası geçerli değil, bu yüzden uygulama bağlanmaz.';

  @override
  String get addErrorEmpty => 'Önce adresi yaz.';

  @override
  String get addErrorHttp => 'Uygulama yalnızca https üzerinden bağlanır.';

  @override
  String get addErrorInvalid => 'Bu bir adres değil. pbx.example.com gibi yaz.';

  @override
  String get addErrorNetwork => 'Adrese ulaşılamıyor. Adresi ve bağlantıyı kontrol et.';

  @override
  String get addErrorNotNeopbx => 'Bu adreste yanıt veren bir NeoPBX yok.';

  @override
  String get addText => 'Telefon sisteminin adresini yaz. Yöneticin sana söyleyebilir.';

  @override
  String get answer => 'Yanıtla';

  @override
  String get askFirst => 'Önce sor';

  @override
  String get audio => 'Ses';

  @override
  String get backToCall => 'Aramaya dön';

  @override
  String get barSettings => 'Ayarlar';

  @override
  String barSystem(String name) {
    return 'Telefon sistemi: $name. Değiştir';
  }

  @override
  String get call => 'Ara';

  @override
  String get callAddNow => 'Aramaya ekle';

  @override
  String get callAddPerson => 'Kişi ekle';

  @override
  String get callAddTitle => 'Aramaya bir kişi ekle';

  @override
  String callCalledYou(String number) {
    return 'Seni $number numarasından aradı';
  }

  @override
  String get callControls => 'Arama denetimleri';

  @override
  String get callFindColleague => 'İş arkadaşı bul';

  @override
  String get callGood => 'İyi bağlantı';

  @override
  String get callHangUp => 'Kapat';

  @override
  String callHeldRow(String name) {
    return '$name, beklemede. Bu aramaya geç';
  }

  @override
  String get callHereNow => 'Bu arama artık burada';

  @override
  String get callHoldAnswer => 'Beklet ve yanıtla';

  @override
  String callIncomingFrom(String name) {
    return '$name gelen arama';
  }

  @override
  String callIncomingOn(String line) {
    return '$line üzerinden gelen';
  }

  @override
  String get callJoin => 'Birleştir';

  @override
  String get callMicOpen => 'Telefonun ayarlarını aç';

  @override
  String get callMicText =>
      'NeoPBX arama yapmak ve almak için mikrofona ihtiyaç duyar. Telefonun ayarlarında NeoPBX için Mikrofon’u aç, sonra geri dön.';

  @override
  String get callMicTitle => 'Mikrofona izin ver';

  @override
  String get callMove => 'Bu aramayı taşı';

  @override
  String get callMoveBack => 'Bu telefona geri taşı';

  @override
  String get callMoveCall => 'Aramayı taşı';

  @override
  String get callNoise => 'Gürültü bastırma';

  @override
  String callNowOn(String device) {
    return 'Şimdi $device üzerinde';
  }

  @override
  String callOnHold(String time) {
    return 'Beklemede $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '$line üzerinden, $number numarasından';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Yeniden bağlanıyor, $seconds sn';
  }

  @override
  String get callReply => 'Mesajla yanıtla';

  @override
  String get callReplyBusy => 'Başka bir aramadayım. Lütfen mesaj bırak.';

  @override
  String get callReplyChat => 'Bana sohbetten mesaj gönderebilir misin?';

  @override
  String get callReplyLater => 'Birkaç dakika içinde seni geri arayacağım.';

  @override
  String get callReplyOwn => 'Ya da kendin yaz';

  @override
  String get callReplySend => 'Gönder ve reddet';

  @override
  String callReplyTitle(String name) {
    return '$name yanıtla';
  }

  @override
  String get callResume => 'Devam et';

  @override
  String get callSecondCall => 'İkinci arama';

  @override
  String get callSendNow => 'Şimdi aktar';

  @override
  String get callSendVoicemail => 'Sesli mesaja gönder';

  @override
  String get callSwap => 'Değiştir';

  @override
  String get callTonesSent => 'Gönderilen tonlar';

  @override
  String get callTransfer => 'Aktar';

  @override
  String callTransferTitle(String name) {
    return '$name aktar';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Zayıf bağlantı';

  @override
  String get callWeakNote => 'Zayıf bağlantı: ağın ses kaybediyor';

  @override
  String callWith(String name) {
    return '$name ile arama';
  }

  @override
  String callYouCalled(String number) {
    return '$number numarasını aradın';
  }

  @override
  String get cancel => 'İptal';

  @override
  String get chatEmptyText => 'İş arkadaşlarınla sohbetler ve dışarıdan gelen mesajlar burada görünür.';

  @override
  String get chatEmptyTitle => 'Henüz konuşma yok';

  @override
  String get close => 'Kapat';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonContinue => 'Devam';

  @override
  String get commonDone => 'Bitti';

  @override
  String get commonLoading => 'Yükleniyor...';

  @override
  String get commonNobodyMatches => 'Eşleşen kimse yok.';

  @override
  String get commonNone => 'Yok';

  @override
  String get commonOff => 'Kapalı';

  @override
  String get commonOn => 'Açık';

  @override
  String get commonReadOnlyPage => 'Bu sayfayı görüntüleyebilirsiniz ama değiştiremezsiniz.';

  @override
  String get commonRefresh => 'Yenile';

  @override
  String get commonRetry => 'Yeniden dene';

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
  String get decline => 'Reddet';

  @override
  String dialCallAgain(String name, String number) {
    return '$name yeniden ara, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name ara';
  }

  @override
  String get dialErase => 'Son karakteri sil';

  @override
  String dialExtension(String number) {
    return 'Dahili $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ara, $name doldurulur';
  }

  @override
  String get dialHash => 'Kare';

  @override
  String get dialNothingTyped => 'Hiçbir şey yazılmadı';

  @override
  String get dialPad => 'Tuş takımı';

  @override
  String get dialPlaceholder => 'Bir ad veya numara yaz';

  @override
  String get dialPlus => 'Artı işareti ekle';

  @override
  String get dialStar => 'Yıldız';

  @override
  String get errorNetwork => 'Sunucuya ulaşılamadı. Bağlantınızı kontrol edip yeniden deneyin.';

  @override
  String get errorNoPermission => 'Bunu yapma izniniz yok. Bir yöneticiye başvurun.';

  @override
  String get errorTryAgain => 'Tekrar dene';

  @override
  String forwardingAllCallers(String when) {
    return '$when: tüm arayanlar';
  }

  @override
  String get forwardingAllCallersShort => 'Tüm arayanlar';

  @override
  String get forwardingBoxUnknown => 'Göremediğin bir posta kutusu';

  @override
  String get forwardingBusyNow => 'Meşgul';

  @override
  String get forwardingCallerPattern => 'Arayanlar';

  @override
  String get forwardingCallerPatternHint =>
      'Bir numara, bir dahili, anonymous veya başında ya da sonunda * olan rakamlar. Tüm arayanlar için boş bırakın.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Arayanlar: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Bir posta kutusu seç';

  @override
  String get forwardingChooseExtension => 'Bir dahili seçin';

  @override
  String get forwardingColDays => 'Günler';

  @override
  String get forwardingDaysEvery => 'Her gün';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from - $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Pazartesiden cumaya';

  @override
  String get forwardingDaysWeekend => 'Hafta sonu';

  @override
  String get forwardingDid => 'Aranan numara';

  @override
  String get forwardingDidHint => 'Yalnızca bu numaraya gelen aramalar. Tüm aramalar için boş bırakın.';

  @override
  String forwardingDidLine(String number) {
    return '$number numarasına';
  }

  @override
  String get forwardingDndNote =>
      'Rahatsız etmeyin hiçbir cihazı çaldırmaz. Aramalar aşağıdaki kuralların söylediği yere gider ya da sona erer.';

  @override
  String get forwardingDuration => 'Ne kadar süreyle';

  @override
  String get forwardingDurationHint => 'Bu sürenin sonunda durum öncekine döner.';

  @override
  String get forwardingDurationNone => 'Ben değiştirene kadar';

  @override
  String get forwardingExceptionAdd => 'İstisna ekle';

  @override
  String get forwardingExceptionAddTitle => 'İstisna ekle';

  @override
  String get forwardingExceptionDelete => 'Sil';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '$name istisnası silinsin mi? Aramaları yeniden durum kurallarına uyar.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'İstisnayı sil';

  @override
  String get forwardingExceptionDeleted => 'İstisna silindi.';

  @override
  String get forwardingExceptionDestination => 'Aramaların gideceği yer';

  @override
  String get forwardingExceptionEdit => 'Düzenle';

  @override
  String get forwardingExceptionEditTitle => 'İstisnayı düzenle';

  @override
  String get forwardingExceptionName => 'Ad';

  @override
  String get forwardingExceptionNameHint => 'Yeniden bulmak için, örneğin Hamburg ofisi.';

  @override
  String get forwardingExceptionSave => 'İstisnayı kaydet';

  @override
  String get forwardingExceptionSaved => 'İstisna kaydedildi.';

  @override
  String get forwardingExceptionUnnamed => 'Adsız';

  @override
  String get forwardingExceptionsEmpty => 'İstisna yok. Her arama durum kurallarına uyar.';

  @override
  String get forwardingExceptionsNote =>
      'İstisnalar, durum kurallarından önce bu sırayla gelir. Arayana, numaraya ve saate uyan ilk istisna aramayı alır.';

  @override
  String get forwardingExceptionsTitle => 'İstisnalar';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: dışarıdan arayanlar';
  }

  @override
  String get forwardingFrom => 'Başlangıç';

  @override
  String get forwardingHoursInvalid => 'İki saati de girin ya da hiçbirini girmeyin; iki saat farklı olsun.';

  @override
  String get forwardingHoursNote =>
      'Gün seçilmezse her gün geçerlidir. Saat girilmezse tüm gün geçerlidir. Saatler departmanın saat dilimindedir.';

  @override
  String get forwardingHoursTitle => 'Günler ve saatler';

  @override
  String get forwardingIgnoreRingGroups => 'Beni çalma grubu aramalarının dışında tut';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: bu santralden arayanlar';
  }

  @override
  String get forwardingLoadFailed => 'Bu yüklenemedi.';

  @override
  String get forwardingMessage => 'Mesaj';

  @override
  String get forwardingMessageHint => 'Diğerleri bunu durumunuzun yanında görür, örneğin Saat 14\'te dönerim.';

  @override
  String get forwardingMobileConfirm => 'Cep telefonunda aramaları 1 ile kabul et';

  @override
  String get forwardingMobileConfirmHint =>
      'Cep telefonu bir ton duyar ve aramayı 1 ile alır. Cep telefonunun sesli mesajı açarsa arama cevapsız sayılır.';

  @override
  String get forwardingMobileNumber => 'Cep telefonu numarası';

  @override
  String get forwardingMobileNumberHint =>
      'Cep telefonum\'un aradığı numara. Arama, sizin yaptığınız bir arama gibi, arama kısıtlamanızla çıkar.';

  @override
  String get forwardingMobileTitle => 'Cep telefonum';

  @override
  String get forwardingMultipleCalls => 'Görüşme sırasında başka aramaları kabul et';

  @override
  String get forwardingMultipleCallsHint => 'Kapalı: görüşmedeyken yeni aramalar meşgul kuralına uyar.';

  @override
  String get forwardingNameCustom1 => 'Birinci özel durumun adı';

  @override
  String get forwardingNameCustom2 => 'İkinci özel durumun adı';

  @override
  String get forwardingNamesNote => 'İki özel durum için kendi adlarınız. Boş bırakılırsa santralin adı kullanılır.';

  @override
  String get forwardingNamesTitle => 'Durum adları';

  @override
  String get forwardingNoExtension =>
      'Hesabınızın dahilisi yok, bu yüzden durumu ve yönlendirmesi de yok. Bir yöneticiden isteyin.';

  @override
  String get forwardingPush => 'Gelen aramaları uygulamalara bildir';

  @override
  String get forwardingQueues => 'Kuyruklar';

  @override
  String get forwardingQueuesHint => 'Bu durumun kuyruk oturumlarınıza ne yaptığı.';

  @override
  String get forwardingQueuesKeep => 'Olduğu gibi bırak';

  @override
  String get forwardingQueuesLogIn => 'Kuyruklarıma giriş yap';

  @override
  String get forwardingQueuesLogOut => 'Kuyruklarımdan çıkış yap';

  @override
  String get forwardingRingDevices => 'Cihazlarımı çaldır';

  @override
  String get forwardingRingDevicesHint => 'Kapalıyken her arama hemen cevap yok kuralına gider.';

  @override
  String get forwardingRingMobile => 'Cep telefonumu da aynı anda çaldır';

  @override
  String get forwardingRingMobileHint => 'Aşağıda bir cep telefonu numarası gerekir.';

  @override
  String get forwardingRingSeconds => 'Saniye cinsinden çalma süresi';

  @override
  String get forwardingRingSecondsHint =>
      'Bir arama cevapsız sayılmadan önce cihazların ne kadar çaldığı. 0, dahilinin çalma süresini kullanır.';

  @override
  String get forwardingRingSecondsInvalid => 'Çalma süresi 0 ya da 5 ile 600 saniye arasıdır.';

  @override
  String get forwardingRulesNote =>
      'Bir durum seçin ve aramalarının nereye gideceğini belirtin. Bu santralden ve dışarıdan arayanlar farklı yerlere gidebilir.';

  @override
  String get forwardingRulesTitle => 'Duruma göre yönlendirme';

  @override
  String get forwardingSameForAll => 'Tüm arayanlar için aynı';

  @override
  String get forwardingSave => 'Yönlendirmeyi kaydet';

  @override
  String get forwardingSaveFailed => 'Yönlendirme kaydedilemedi.';

  @override
  String get forwardingSaved => 'Yönlendirme kaydedildi.';

  @override
  String get forwardingSendTo => 'Aramaları gönder';

  @override
  String get forwardingStatusCustom1 => 'Öğle arası';

  @override
  String get forwardingStatusCustom2 => 'İş seyahati';

  @override
  String get forwardingTargetBusy => 'Meşgul sinyali';

  @override
  String get forwardingTargetExtension => 'Başka bir dahili';

  @override
  String get forwardingTargetExternal => 'Dış numara';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status kurallarından birinde dahili veya numara eksik.';
  }

  @override
  String get forwardingTargetMissing => 'Bir dahili seçin veya bir numara girin.';

  @override
  String get forwardingTargetMyMobile => 'Cep telefonum';

  @override
  String get forwardingTargetNone => 'Hiçbir yere, aramayı bitir';

  @override
  String get forwardingTargetVoicemail => 'Sesli mesaj';

  @override
  String get forwardingTo => 'Bitiş';

  @override
  String forwardingUntilLine(String at, String status) {
    return '$at saatine kadar, sonra $status';
  }

  @override
  String get forwardingWhenBusy => 'Meşgulken';

  @override
  String get forwardingWhenBusyHint => 'Başka arama almadığınızda veya birini reddettiğinizde.';

  @override
  String get forwardingWhenNoAnswer => 'Kimse cevap vermezse';

  @override
  String get forwardingWhenNoAnswerHint => 'Çalma süresinden sonra veya hiçbir cihaz çalmıyorsa hemen.';

  @override
  String get forwardingWhenUnregistered => 'Hiçbir cihaz çevrimiçi değilse';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Telefonlarınızdan, uygulamalarınızdan veya web telefonlarınızdan hiçbiri oturum açmamışsa.';

  @override
  String get hold => 'Beklet';

  @override
  String get keypad => 'Tuş takımı';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Sessiz';

  @override
  String get password => 'Parola';

  @override
  String get recentEmptyText => 'Cihazlarından yaptığın ve aldığın aramalar burada görünür.';

  @override
  String get recentEmptyTitle => 'Henüz arama yok';

  @override
  String get recentOpenDialPad => 'Tuş takımını aç';

  @override
  String get record => 'Kaydet';

  @override
  String get recoveryCode => 'Kurtarma kodu';

  @override
  String get sessionsEmpty => 'Oturum yok.';

  @override
  String get sessionsEnd => 'Sonlandır';

  @override
  String get sessionsEndFailed => 'Oturum sonlandırılamadı.';

  @override
  String sessionsLastSeen(String time) {
    return 'Son etkinlik: $time';
  }

  @override
  String get sessionsLoadFailed => 'Oturumlar yüklenemedi.';

  @override
  String get sessionsOwnNote => 'Hesabının şu anda nerede oturum açık olduğu.';

  @override
  String get sessionsSignOutEverywhere => 'Her yerden çıkış yap…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Hesabının her oturumu sona erer, bu da dahil. Sonra yeniden oturum açarsın.';

  @override
  String sessionsStartedAt(String date) {
    return 'Oturum açıldı: $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Oturum açıldı: $date, $ip adresinden';
  }

  @override
  String get sessionsTitle => 'Oturumlar';

  @override
  String get sessionsUnknownDevice => 'Bilinmeyen tarayıcı';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsAllowNotifications => 'Bildirimlere izin ver';

  @override
  String get settingsAppLock => 'Uygulama kilidi';

  @override
  String get settingsAppLock15m => '15 dakika';

  @override
  String get settingsAppLock1m => '1 dakika';

  @override
  String get settingsAppLock30m => '30 dakika';

  @override
  String get settingsAppLock5m => '5 dakika';

  @override
  String get settingsAppLockAfter => 'Şu süreden sonra kilitle';

  @override
  String get settingsAppLockHint =>
      'Uygulamayı açmayı parmak izi, yüz tanıma veya telefonun ekran kilidiyle kilitler ve uygulama değiştiricide içeriği gizler. Gelen aramalar ve bildirimler görünmeye devam eder.';

  @override
  String get settingsAppLockImmediately => 'Hemen';

  @override
  String get settingsAppLockUnavailable => 'Önce telefon ayarlarından parmak izi, yüz tanıma veya ekran kilidi ayarla.';

  @override
  String get settingsAppLockedReason => 'NeoPBX kilidini aç';

  @override
  String get settingsAppLockedTitle => 'NeoPBX kilitli';

  @override
  String get settingsAppUnlock => 'Kilidi aç';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsCallWaiting => 'Çağrı bekletme';

  @override
  String get settingsCallWaitingHint => 'Görüşmedeyken ikinci bir aramanın çalmasına izin ver.';

  @override
  String get settingsCalls => 'Aramalar';

  @override
  String get settingsClose => 'Ayarları kapat';

  @override
  String get settingsDefaultRoute => 'Varsayılan ses yolu';

  @override
  String get settingsDeviceOffline => 'Çevrimdışı';

  @override
  String get settingsDeviceOnline => 'Çevrimiçi';

  @override
  String get settingsDevicesEmpty => 'Kayıtlı cihaz yok.';

  @override
  String get settingsDevicesHeading => 'Kayıtlı cihazlar';

  @override
  String get settingsDevicesNoPermission => 'Bu telefon sistemindeki cihazları yalnızca yöneticiler görebilir.';

  @override
  String get settingsDiagnostics => 'Tanı verilerini kaydet';

  @override
  String get settingsDiagnosticsFailed => 'Tanı dosyası kaydedilemedi.';

  @override
  String get settingsDiagnosticsHint => 'Belirteç, telefon numarası veya ad olmadan bir dosya yazar.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Tanı verileri $path konumuna kaydedildi.';
  }

  @override
  String get settingsForwarding => 'Yönlendirme';

  @override
  String get settingsForwardingTitle => 'Durum ve yönlendirme';

  @override
  String get settingsGallery => 'Bileşen galerisi';

  @override
  String get settingsInputLevel => 'Giriş seviyesi';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLicences => 'Lisanslar';

  @override
  String get settingsLicencesNotices => 'Üçüncü taraf bildirimleri';

  @override
  String get settingsLicencesPackages => 'Paketler';

  @override
  String get settingsMoveDown => 'Aşağı taşı';

  @override
  String get settingsMoveUp => 'Yukarı taşı';

  @override
  String get settingsNoiseDefault => 'Varsayılan olarak gürültü azaltma';

  @override
  String get settingsNotifications => 'Bildirimler';

  @override
  String get settingsNotifyCalls => 'Gelen aramalar';

  @override
  String get settingsNotifyCallsHint => 'Hiçbir aramayı kaçırmaman için her zaman açık.';

  @override
  String get settingsNotifyMessages => 'Mesajlar';

  @override
  String get settingsNotifyMissed => 'Cevapsız aramalar';

  @override
  String get settingsNotifyPermissionOff => 'Bildirimler telefon ayarlarında kapalı.';

  @override
  String get settingsNotifyVoicemail => 'Sesli mesaj';

  @override
  String get settingsOpenPhoneSettings => 'Telefon ayarlarını aç';

  @override
  String get settingsPermissionDefault => 'Henüz sorulmadı';

  @override
  String get settingsPermissionDenied => 'Engellendi';

  @override
  String get settingsPermissionGranted => 'İzin verildi';

  @override
  String get settingsPhoneCallList => 'Aramaları telefonun kendi arama listesinde göster';

  @override
  String get settingsPhoneSystemActive => 'Tuş takımı buradan arar';

  @override
  String get settingsPhoneSystemName => 'Bu telefondaki ad';

  @override
  String get settingsPhoneSystemRename => 'Yeniden adlandır';

  @override
  String get settingsPhoneSystemRenameTitle => 'Telefon sistemini yeniden adlandır';

  @override
  String get settingsPlayTone => 'Zil sesini çal';

  @override
  String get settingsRemove => 'Bu telefondan kaldır';

  @override
  String get settingsRemoveText =>
      'Uygulama oturumu kapatır ve bu telefon sistemini unutur. Daha sonra yeniden ekleyebilirsin.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name kaldırılsın mı?';
  }

  @override
  String get settingsRingTone => 'Zil sesi';

  @override
  String get settingsRingToneSystem => 'Telefonun varsayılanı';

  @override
  String get settingsRouteBluetooth => 'Bluetooth veya kulaklık';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Hoparlör';

  @override
  String get settingsRunSetup => 'Kurulumu yeniden çalıştır';

  @override
  String get settingsSameAsPhone => 'Telefonla aynı';

  @override
  String get settingsSecurity => 'Güvenlik';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: sunucu $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: sürüm kullanılamıyor';
  }

  @override
  String get settingsSessionsAndDevices => 'Oturumlar ve cihazlar';

  @override
  String get settingsSessionsThisPhone => 'Bu telefon';

  @override
  String get settingsSignInAgain => 'Yeniden oturum aç';

  @override
  String get settingsSignOutPhone => 'Bu telefondan çıkış yap';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Tekrar giriş yapana kadar bu telefonda $name üzerinden arama almayacaksın.';
  }

  @override
  String get settingsStopTest => 'Durdur';

  @override
  String get settingsTestMic => 'Mikrofonu test et';

  @override
  String get settingsTestSpeaker => 'Test sesi çal';

  @override
  String get settingsTextSize => 'Metin boyutu';

  @override
  String get settingsTextSizeHint => 'Telefonun metin boyutu ayarını takip eder.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsToneBright => 'Parlak';

  @override
  String get settingsToneChord => 'Akor';

  @override
  String get settingsToneClassic => 'Klasik';

  @override
  String get settingsToneSoft => 'Yumuşak';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsVibration => 'Titreşim';

  @override
  String get setupAudioText => 'Bir şey söyle. Mikrofon seni duyduğunda çubuk hareket eder.';

  @override
  String get setupAudioTitle => 'Sesini test et';

  @override
  String get setupMicAllow => 'Mikrofona izin ver';

  @override
  String get setupMicAllowed => 'Mikrofon izni verildi.';

  @override
  String get setupMicText =>
      'NeoPBX arama yapmak ve yanıtlamak için mikrofona ihtiyaç duyar. Ses yalnızca görüşme sırasında gönderilir.';

  @override
  String get setupNotificationsAllowed => 'Bildirim izni verildi.';

  @override
  String get setupNotificationsText =>
      'NeoPBX gelen aramaları, mesajları ve sesli mesajları bildirmek için bildirimleri kullanır.';

  @override
  String get setupPlayTestSound => 'Test sesi çal';

  @override
  String get setupSkip => 'Atla';

  @override
  String get setupStart => 'Başla';

  @override
  String setupStep(String current, String total) {
    return 'Adım $current / $total';
  }

  @override
  String get setupSystemText =>
      'Tuş takımından yapılan aramalar bu telefon sisteminden geçer. Daha sonra Ayarlar bölümünden başka bir tane ekleyebilirsin.';

  @override
  String get setupSystemTitle => 'Telefon sistemini seç';

  @override
  String get signIn => 'Oturum aç';

  @override
  String get signInCode => 'Kod';

  @override
  String get signInCodeText => 'Kimlik doğrulama uygulamanı aç ve bu telefon sistemi için gösterdiği altı haneyi gir.';

  @override
  String get signInCodeTitle => 'Kodu gir';

  @override
  String get signInErrorUnknown => 'Bir şeyler ters gitti. Yeniden dene.';

  @override
  String get signInMustEnrol =>
      'Telefon sistemin önce ikinci bir faktör istiyor. Web konsolunda kur, sonra burada oturum aç.';

  @override
  String get signInOtherAddress => 'Başka bir adres kullan';

  @override
  String signInProvider(String name) {
    return '$name ile oturum aç';
  }

  @override
  String signInProviderFailed(String name) {
    return '$name ile oturum açma tamamlanmadı.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Bu telefon sistemi uygulamada henüz $name ile oturum açamıyor. Parolanla oturum aç veya yöneticine sor.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '$name sistemine oturum aç';
  }

  @override
  String get signInUseAppCode => 'Uygulamadaki kodu kullan';

  @override
  String get signInUseRecovery => 'Kurtarma kodu kullan';

  @override
  String get signOut => 'Oturumu kapat';

  @override
  String get speaker => 'Hoparlör';

  @override
  String get statusAvailable => 'Müsait';

  @override
  String get statusAvailableDetail => 'Aramalar tüm cihazlarında çalar';

  @override
  String get statusAway => 'Uzakta';

  @override
  String get statusAwayDetail => 'Aramalar yine çalar, ekip uzakta olduğunu görür';

  @override
  String statusChange(String status) {
    return 'Durumun: $status. Durumu değiştir';
  }

  @override
  String get statusClear => 'Durumu temizle';

  @override
  String get statusCustomTime => 'Saat seç';

  @override
  String get statusDnd => 'Rahatsız etmeyin';

  @override
  String get statusDndDetail => 'Aramalar sesli mesaja gider';

  @override
  String get statusDuration1h => '1 saat';

  @override
  String get statusDuration2h => '2 saat';

  @override
  String get statusDuration30m => '30 dakika';

  @override
  String get statusDuration4h => '4 saat';

  @override
  String get statusDuration8h => '8 saat';

  @override
  String get statusNoRingDetail => 'Aramalar cihazlarında çalmaz';

  @override
  String get statusRevertTo => 'Sonra şuna dön';

  @override
  String get statusSave => 'Kaydet';

  @override
  String get statusTitle => 'Durumun';

  @override
  String statusUntilShort(String time) {
    return '$time saatine kadar';
  }

  @override
  String get systemsAdd => 'Telefon sistemi ekle';

  @override
  String systemsDetail(String name, String number) {
    return '$name, dahili $number';
  }

  @override
  String get systemsHeading => 'Telefon sistemleri';

  @override
  String get systemsSignedOut => 'Oturum kapalı';

  @override
  String get systemsTitle => 'Telefon sistemi';

  @override
  String get tabsChat => 'Sohbet';

  @override
  String get tabsRecent => 'Son aramalar';

  @override
  String get tabsTeam => 'Ekip';

  @override
  String get tabsVoicemail => 'Sesli mesaj';

  @override
  String get teamEmptyText => 'İş arkadaşların ve durumları burada görünür.';

  @override
  String get teamEmptyTitle => 'Gösterilecek iş arkadaşı yok';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeLight => 'Açık';

  @override
  String get username => 'Kullanıcı adı';

  @override
  String get voicemailEmptyText => 'Sana gelen mesajlar ve dinleyebildiğin kutular burada görünür.';

  @override
  String get voicemailEmptyTitle => 'Mesaj yok';
}
