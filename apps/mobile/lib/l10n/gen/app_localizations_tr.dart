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
  String get commonNobodyMatches => 'Eşleşen kimse yok.';

  @override
  String get decline => 'Reddet';

  @override
  String get deleteLabel => 'Sil';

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
  String get readOnlyPage => 'Bu sayfayı görüntüleyebilirsiniz ama değiştiremezsiniz.';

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
  String get refresh => 'Yenile';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get save => 'Kaydet';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get settingsClose => 'Ayarları kapat';

  @override
  String get settingsGallery => 'Bileşen galerisi';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLicences => 'Lisanslar';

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
  String get settingsSameAsPhone => 'Telefonla aynı';

  @override
  String get settingsSignInAgain => 'Yeniden oturum aç';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String settingsVersion(String version) {
    return 'Sürüm $version';
  }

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
  String get speechMakeTranscript => 'Dök';

  @override
  String get speechMakeTranscriptAgain => 'Yeniden dök';

  @override
  String get speechSummaryPending => 'Özet yazılıyor.';

  @override
  String get speechSummaryTitle => 'Özet';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Döküm yok: $reason';
  }

  @override
  String get speechTranscriptPending => 'Döküm hazırlanıyor.';

  @override
  String get speechTranscriptSilent => 'Kimse konuşmadı.';

  @override
  String get speechTranscriptTitle => 'Döküm';

  @override
  String get statusActive => 'Etkin';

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
  String get statusDnd => 'Rahatsız etmeyin';

  @override
  String get statusDndDetail => 'Aramalar sesli mesaja gider';

  @override
  String get statusTitle => 'Durumun';

  @override
  String get stop => 'Durdur';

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
  String get today => 'Bugün';

  @override
  String get undo => 'Geri al';

  @override
  String get username => 'Kullanıcı adı';

  @override
  String get voicemailAccessDenied => 'Bu sesli mesaj kutusunu görüntüleme veya değiştirme izniniz yok.';

  @override
  String get voicemailActionFailed => 'Bu işe yaramadı. Tekrar dene.';

  @override
  String get voicemailActiveGreeting => 'Etkin karşılama';

  @override
  String get voicemailAudioFailed => 'Kayıt oynatılamadı. Tekrar deneyin.';

  @override
  String get voicemailAudioOutput => 'Ses çıkışı';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Ses çıkışı: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Kapalı: arayanlar mesaj bırakamaz';

  @override
  String get voicemailBoxPicker => 'Posta kutusu';

  @override
  String get voicemailCallBack => 'Geri ara';

  @override
  String get voicemailChatUnavailable => 'Bu iş arkadaşıyla sohbet açılamadı.';

  @override
  String get voicemailColCaller => 'Arayan';

  @override
  String get voicemailColLength => 'Süre';

  @override
  String get voicemailColReceived => 'Alındı';

  @override
  String get voicemailDelete => 'Mesajı sil';

  @override
  String get voicemailDeletedDone => 'Mesaj silindi.';

  @override
  String get voicemailDeliveryAttach => 'Kayıtla birlikte bir e-posta';

  @override
  String get voicemailDeliveryAttachDelete => 'Kayıtla birlikte bir e-posta, sonra kaydı sil';

  @override
  String get voicemailDeliveryNone => 'E-posta yok';

  @override
  String get voicemailDeliveryNotify => 'Bağlantılı bir e-posta';

  @override
  String get voicemailEarpiece => 'Ahize';

  @override
  String get voicemailEmptyFiltered => 'Filtreyle eşleşen mesaj yok.';

  @override
  String get voicemailEmptyText => 'Sana gelen mesajlar ve dinleyebildiğin kutular burada görünür.';

  @override
  String get voicemailEmptyTitle => 'Mesaj yok';

  @override
  String get voicemailFilterAll => 'Tümü';

  @override
  String get voicemailFilterHeard => 'Dinlenen';

  @override
  String get voicemailFilterNew => 'Yeni';

  @override
  String get voicemailForward => 'İlet';

  @override
  String get voicemailForwardHint => 'Posta kutusu bir kopya alır; bu kutu mesajı saklar.';

  @override
  String get voicemailForwardPick => 'Bir posta kutusu seç';

  @override
  String get voicemailForwardTitle => 'Mesajı ilet';

  @override
  String voicemailForwardedDone(String box) {
    return 'Bir kopya $box kutusuna gitti.';
  }

  @override
  String get voicemailGreetingBusy => 'Görüşmede';

  @override
  String get voicemailGreetingBusyHint => 'Başka bir görüşmedeyken çalar.';

  @override
  String get voicemailGreetingByPhone => 'Telefonla kaydedildi';

  @override
  String get voicemailGreetingDefault => 'Varsayılan anons';

  @override
  String get voicemailGreetingDelete => 'Karşılamayı sil';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return '$greeting karşılaması silinsin mi? Varsayılan anons yeniden çalar.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Bu karşılama silinsin mi?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return '$greeting karşılaması silindi.';
  }

  @override
  String get voicemailGreetingName => 'Adın';

  @override
  String get voicemailGreetingNameHint => 'Varsayılan anonsta numara yerine söylenir.';

  @override
  String get voicemailGreetingTemporary => 'Geçici';

  @override
  String get voicemailGreetingTemporaryHint => 'Açık olduğu sürece diğerlerinin yerine çalar, örneğin tatilde.';

  @override
  String get voicemailGreetingUnavailable => 'Ulaşılamıyor';

  @override
  String get voicemailGreetingUnavailableHint => 'Kimse açmadığında veya hiçbir telefon çevrimiçi olmadığında çalar.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return '$greeting karşılaması kaydedildi.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Yüklendi';

  @override
  String get voicemailGreetingsFailed => 'Karşılamalar yüklenemedi.';

  @override
  String get voicemailGreetingsIntro =>
      'Arayanlar sinyal sesinden önce bir karşılama duyar. Kendi karşılaman yoksa varsayılan anons çalar.';

  @override
  String get voicemailGroupAdmin => 'Posta kutusu';

  @override
  String get voicemailGroupMenu => 'Arama menüsü';

  @override
  String get voicemailGroupMenuDesc =>
      'Bir telefonda *97\'yi tuşla veya dışarıdan ara ve posta kutusunu ve PIN\'ini gir.';

  @override
  String get voicemailGroupTemporary => 'Geçici karşılama';

  @override
  String get voicemailHeadphones => 'Kulaklık';

  @override
  String get voicemailLanguageDe => 'Almanca';

  @override
  String get voicemailLanguageDefault => 'Departman gibi';

  @override
  String get voicemailLanguageEn => 'İngilizce';

  @override
  String get voicemailListFailed => 'Mesajlar yüklenemedi.';

  @override
  String get voicemailListen => 'Dinle';

  @override
  String get voicemailLoadFailed => 'Posta kutuların yüklenemedi.';

  @override
  String get voicemailLoadMore => 'Daha fazla göster';

  @override
  String get voicemailLockedUntil => 'Yanlış PIN\'lerden sonra şu zamana kadar kilitli:';

  @override
  String get voicemailMailAddressInvalid => 'Geçerli bir e-posta adresi girin veya boş bırakın.';

  @override
  String get voicemailMarkHeard => 'Dinlendi olarak işaretle';

  @override
  String get voicemailMarkNew => 'Yeni olarak işaretle';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX, karşılama kaydetmek için mikrofona ihtiyaç duyar. Telefon ayarlarından NeoPBX için Mikrofon iznini açın ve tekrar deneyin.';

  @override
  String voicemailNewCount(String count) {
    return '$count yeni';
  }

  @override
  String get voicemailNoBox => 'Hesabının dahilisi yok, bu yüzden posta kutusu da yok.';

  @override
  String get voicemailNoForwardTargets => 'Yönlendirilecek başka sesli mesaj kutusu yok.';

  @override
  String get voicemailPause => 'Duraklat';

  @override
  String get voicemailPinAgain => 'Aynı PIN bir kez daha';

  @override
  String get voicemailPinChange => 'PIN\'i değiştir…';

  @override
  String get voicemailPinChoose => 'PIN seç…';

  @override
  String get voicemailPinInvalid => '4 ile 12 arasında rakam girin.';

  @override
  String get voicemailPinMismatch => 'İki PIN aynı değil.';

  @override
  String get voicemailPinNew => 'Yeni PIN';

  @override
  String get voicemailPinRules =>
      'Yalnızca rakam, en az dört. Tekrarlanan rakamlar, 1234 gibi diziler ve dahili numarası reddedilir.';

  @override
  String get voicemailPinSave => 'PIN\'i kaydet';

  @override
  String get voicemailPinSaved => 'PIN kaydedildi.';

  @override
  String get voicemailPinSetHelp => 'Posta kutusunun bir PIN\'i var.';

  @override
  String get voicemailPinUnsetHelp => 'PIN olmadan posta kutusu yalnızca kendi telefonlarından açılır.';

  @override
  String get voicemailPlay => 'Oynat';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Oynatma hızı: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Tekrar kaydet';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '$greeting kaydet';
  }

  @override
  String get voicemailRecording => 'Kaydediliyor';

  @override
  String get voicemailScrubPosition => 'Mesajdaki konum';

  @override
  String get voicemailSelectMessage => 'Dinlemek ve dökümü okumak için bir mesaj seçin.';

  @override
  String get voicemailSetDelivery => 'Yeni mesajlar hakkında e-posta';

  @override
  String get voicemailSetDeliveryHelp => 'Aşağıdaki adrese, yoksa hesabın adresine gider.';

  @override
  String get voicemailSetEnabled => 'Arayanlar mesaj bırakabilir';

  @override
  String get voicemailSetEnabledHelp => 'Kapalı: kimse posta kutusuna ulaşamaz ve mesaj lambası sönük kalır.';

  @override
  String get voicemailSetLanguage => 'Anonsların dili';

  @override
  String get voicemailSetLanguageHelp => 'Arayanların ve arama menüsünün duyduğu.';

  @override
  String get voicemailSetLocked => 'Kilit';

  @override
  String get voicemailSetMailAddress => 'E-posta adresi';

  @override
  String get voicemailSetMailAddressHelp => 'Boş: hesabının adresi.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Mesajdan önce kimin aradığını söyle';

  @override
  String get voicemailSetPlayReceivedAt => 'Mesajın ne zaman geldiğini söyle';

  @override
  String get voicemailSetSkipPin => 'Kendi telefonlarımdan PIN yok';

  @override
  String get voicemailSetSkipPinHelp => 'Cihazlarından birinde *97 posta kutusunu hemen açar.';

  @override
  String get voicemailSetTakeUnanswered => 'Cevapsız aramaları al';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Hiçbir yönlendirme kuralı cevaplanmayan, meşgul olan veya telefon bulamayan bir aramayı almazsa arama burada biter.';

  @override
  String get voicemailSetTemporary => 'Geçici karşılamayı çal';

  @override
  String get voicemailSetTemporaryHelp => 'Arayanlar onu diğer karşılamaların yerine duyar.';

  @override
  String get voicemailSetTemporaryMissing => 'Önce geçici bir karşılama kaydet veya yükle.';

  @override
  String get voicemailSettingsSaved => 'Sesli mesaj kutusu ayarları kaydedildi.';

  @override
  String get voicemailStateHeard => 'Dinlendi';

  @override
  String get voicemailStateNew => 'Yeni';

  @override
  String get voicemailTabGreetings => 'Karşılamalar';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Sesli mesaj, $count yeni';
  }

  @override
  String get voicemailTabSettings => 'Ayarlar';

  @override
  String get voicemailUnknownCaller => 'Bilinmeyen arayan';

  @override
  String get voicemailUnlock => 'Kilidi bitir';

  @override
  String get voicemailUnlocked => 'Kilit bitti.';

  @override
  String get yesterday => 'Dün';
}
