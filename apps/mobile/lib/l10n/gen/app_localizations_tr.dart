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
  String get commonCopied => 'Panoya kopyalandı';

  @override
  String get commonDone => 'Bitti';

  @override
  String get commonNobodyMatches => 'Eşleşen kimse yok.';

  @override
  String get commonRefresh => 'Yenile';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonToday => 'Bugün';

  @override
  String get commonYesterday => 'Dün';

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
  String get queuesActionFailed => 'Bu olmadı. Yeniden deneyin.';

  @override
  String get queuesEndBreak => 'Molayı bitir';

  @override
  String get queuesLogInAll => 'Hepsinde oturum aç';

  @override
  String get queuesLogOutAll => 'Hepsinden çık';

  @override
  String get queuesLoggedIn => 'Oturum açık';

  @override
  String queuesLoggedInTo(String name) {
    return '$name oturumu açık';
  }

  @override
  String get queuesMineFailed => 'Kuyruklarınız yüklenemedi.';

  @override
  String get queuesOnBreakSince => 'Mola başlangıcı';

  @override
  String get queuesStateAvailable => 'Boş';

  @override
  String get queuesStateBusy => 'Görüşmede';

  @override
  String get queuesStateLoggedOut => 'Oturum kapalı';

  @override
  String get queuesStateOnBreak => 'Molada';

  @override
  String get queuesStateRinging => 'Çalıyor';

  @override
  String get queuesStateWrapUp => 'Son işlem';

  @override
  String get queuesTakeBreak => 'Mola ver';

  @override
  String get queuesTitle => 'Kuyruklarım';

  @override
  String get recentAddContact => 'Kişilere ekle';

  @override
  String get recentAll => 'Tümü';

  @override
  String get recentCallBack => 'Geri ara';

  @override
  String get recentContactsDenied => 'Bu numarayı kaydetmek için telefon ayarlarından kişilere izin verin.';

  @override
  String get recentCopyNumber => 'Numarayı kopyala';

  @override
  String get recentDetailFailed => 'Aramanın ayrıntıları yüklenemedi.';

  @override
  String get recentEarpiece => 'Ahize';

  @override
  String get recentElsewhere => 'Başka biri yanıtladı';

  @override
  String get recentEmptyIncoming => 'Gelen arama yok.';

  @override
  String get recentEmptyMissed => 'Cevapsız arama yok.';

  @override
  String get recentEmptyOutgoing => 'Giden arama yok.';

  @override
  String get recentEmptyText => 'Cihazlarından yaptığın ve aldığın aramalar burada görünür.';

  @override
  String get recentEmptyTitle => 'Henüz arama yok';

  @override
  String get recentFactCall => 'Arama';

  @override
  String get recentFactDevice => 'Cihaz';

  @override
  String get recentFactLength => 'Süre';

  @override
  String get recentFactLine => 'Hat';

  @override
  String get recentFactQuality => 'Kalite';

  @override
  String get recentFactQueue => 'Kuyruk';

  @override
  String get recentFactWhen => 'Ne zaman';

  @override
  String get recentHiddenNumber => 'Gizli numara';

  @override
  String get recentIncoming => 'Gelen';

  @override
  String recentKindIncoming(String number) {
    return 'Gelen, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return '$line üzerinden gelen';
  }

  @override
  String recentKindMissed(String number) {
    return 'Cevapsız, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Giden, $number';
  }

  @override
  String get recentLoadFailed => 'Aramalar yüklenemedi.';

  @override
  String get recentLoadMore => 'Daha fazla yükle';

  @override
  String get recentMissed => 'Cevapsız';

  @override
  String get recentNoExtension => 'Hesabınızın henüz bir dahili numarası yok.';

  @override
  String get recentOpenDialPad => 'Tuş takımını aç';

  @override
  String get recentOutgoing => 'Giden';

  @override
  String get recentPause => 'Duraklat';

  @override
  String get recentPlay => 'Oynat';

  @override
  String get recentPlayerFailed => 'Ses çalınamadı.';

  @override
  String get recentPosition => 'Konum';

  @override
  String get recentQualityFair => 'Orta';

  @override
  String get recentQualityGood => 'İyi';

  @override
  String get recentQualityPoor => 'Zayıf';

  @override
  String get recentQualityReasonJitter => 'Kararsız bağlantı';

  @override
  String get recentQualityReasonLatency => 'Yüksek gecikme';

  @override
  String get recentQualityReasonNoAudio => 'Ses kesildi';

  @override
  String get recentQualityReasonPacketLoss => 'Paket kaybı';

  @override
  String get recentRecordingForbidden => 'Bu sunucuda kayıtları dinleyemezsiniz.';

  @override
  String get recentRecordingProcessing => 'Kayıt hazırlanıyor.';

  @override
  String get recentRecordingTitle => 'Kayıt';

  @override
  String get recentSavedContact => 'Kişilere kaydedildi';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Konuşmacı $channel';
  }

  @override
  String get recentSummaryTitle => 'Özet';

  @override
  String get recentTranscribe => 'Dök';

  @override
  String get recentTranscriptLoadFailed => 'Döküm yüklenemedi.';

  @override
  String get recentTranscriptNone => 'Döküm yok.';

  @override
  String get recentTranscriptPending => 'Döküm hazırlanıyor.';

  @override
  String get recentTranscriptSilent => 'Kimse konuşmadı.';

  @override
  String get recentTranscriptTitle => 'Döküm';

  @override
  String get record => 'Kaydet';

  @override
  String get recoveryCode => 'Kurtarma kodu';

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
  String tabsRecentCount(String count) {
    return 'Son ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Son, $count cevapsız';
  }

  @override
  String get tabsTeam => 'Ekip';

  @override
  String get tabsVoicemail => 'Sesli mesaj';

  @override
  String get teamAllDepartments => 'Tüm departmanlar';

  @override
  String get teamChatAction => 'Sohbet';

  @override
  String get teamDepartment => 'Departman';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, dahili $number';
  }

  @override
  String get teamEmptyText => 'İş arkadaşların ve durumları burada görünür.';

  @override
  String get teamEmptyTitle => 'Gösterilecek iş arkadaşı yok';

  @override
  String get teamEveryone => 'Herkes';

  @override
  String teamExtensionLine(String number) {
    return 'Dahili $number';
  }

  @override
  String get teamFavourite => 'Favori';

  @override
  String get teamFavouriteFailed => 'Favori kaydedilemedi. Tekrar deneyin.';

  @override
  String get teamFavourites => 'Sık kullanılanlar';

  @override
  String get teamFavouritesOnly => 'Yalnızca favorileri göster';

  @override
  String get teamLoadFailed => 'İş arkadaşları yüklenemedi.';

  @override
  String get teamNobodyMatches => 'Ekipte eşleşen kimse yok.';

  @override
  String get teamNumbers => 'Numaralar';

  @override
  String get teamPresenceOffline => 'Çevrimdışı';

  @override
  String get teamPresenceOnCall => 'Görüşmede';

  @override
  String get teamPresenceOnHold => 'Beklemede';

  @override
  String get teamPresenceRinging => 'Çalıyor';

  @override
  String get teamQueueBreak => 'Molada';

  @override
  String get teamQueueNoneWaiting => 'Bekleyen yok';

  @override
  String teamQueueWaiting(String count) {
    return '$count bekliyor';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$total kuyruktan $active tanesi etkin';
  }

  @override
  String get teamSearch => 'Ekipte ara';

  @override
  String get teamStatusCustom1 => 'Öğle yemeği';

  @override
  String get teamStatusCustom2 => 'İş seyahati';

  @override
  String get teamStatusNote => 'Durum';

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
