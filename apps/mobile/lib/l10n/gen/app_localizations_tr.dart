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
  String get chatActionFailed => 'İşlem başarısız oldu. Yeniden dene.';

  @override
  String get chatAddMember => 'Ekle';

  @override
  String get chatAddPeople => 'Kişi ekle';

  @override
  String get chatAttach => 'Dosya ekle';

  @override
  String get chatAttachedFiles => 'Ekli dosyalar';

  @override
  String get chatBackToList => 'Konuşmalara dön';

  @override
  String get chatCameraUnavailable => 'Bu cihazda kamera kullanılamıyor.';

  @override
  String get chatCancelEdit => 'Düzenlemeyi bitir';

  @override
  String get chatCancelReply => 'Yanıtı iptal et';

  @override
  String get chatChooseFile => 'Dosya seç';

  @override
  String get chatChooseMembers => 'Üyeleri seç';

  @override
  String get chatChoosePerson => 'Bir kişi seç';

  @override
  String get chatChoosePhoto => 'Fotoğraf seç';

  @override
  String get chatClose => 'Tamamlandı olarak işaretle';

  @override
  String get chatCloseText => 'Açık listelerden çıkar. Kişiden gelen yeni bir mesaj yeni bir konuşma başlatır.';

  @override
  String chatCloseTitle(String title) {
    return '$title tamamlandı olarak işaretlensin mi?';
  }

  @override
  String get chatClosedDone => 'Konuşma tamamlandı olarak işaretlendi.';

  @override
  String get chatClosedNotice => 'Bu konuşma kapatıldı. Yanıtlamak için yeniden aç.';

  @override
  String get chatContactOptedOut => 'Mesaj istemiyor (STOP)';

  @override
  String get chatConversationActions => 'Konuşma işlemleri';

  @override
  String get chatConversations => 'Konuşmalar';

  @override
  String get chatCopied => 'Panoya kopyalandı';

  @override
  String get chatCopy => 'Kopyala';

  @override
  String get chatDayToday => 'Bugün';

  @override
  String get chatDayYesterday => 'Dün';

  @override
  String get chatDelete => 'Sil';

  @override
  String get chatDeleteMessage => 'Mesajı sil';

  @override
  String get chatDeleteMessageText =>
      'Konuşmadaki herkes bir mesajın silindiğini görür. Metni ve dosyaları kaldırılır.';

  @override
  String get chatDeleteMessageTitle => 'Bu mesaj silinsin mi?';

  @override
  String get chatDeleteText => 'Konuşmanın tüm mesajları ve dosyaları herkes için silinir.';

  @override
  String chatDeleteTitle(String title) {
    return '$title silinsin mi?';
  }

  @override
  String get chatDeliveryDelivered => 'Teslim edildi';

  @override
  String get chatDeliveryFailed => 'Teslim edilmedi';

  @override
  String get chatDeliveryQueued => 'Gönderilmeyi bekliyor';

  @override
  String get chatDeliverySent => 'Gönderildi';

  @override
  String get chatDepartment => 'Departman';

  @override
  String get chatDepartmentConversation => 'Departmandaki herkes';

  @override
  String chatDraftPrefix(String text) {
    return 'Taslak: $text';
  }

  @override
  String get chatEdit => 'Düzenle';

  @override
  String get chatEdited => 'değiştirildi';

  @override
  String get chatEditing => 'Mesajını düzenliyorsun';

  @override
  String get chatEmptyText => 'İş arkadaşlarınla sohbetler ve dışarıdan gelen mesajlar burada görünür.';

  @override
  String get chatEmptyTitle => 'Henüz konuşma yok';

  @override
  String get chatExtension => 'Dahili';

  @override
  String get chatFileOpenFailed => 'Dosya açılamadı.';

  @override
  String chatFileTooLarge(String max) {
    return 'Dosya $max boyutundan büyük.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Bu dosya türüne izin verilmiyor.';

  @override
  String chatFilesCount(String count) {
    return 'Dosyalar: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Mesaj başına en fazla $max dosya.';
  }

  @override
  String get chatForbidden => 'Bunun için izniniz yok.';

  @override
  String get chatGroupTitle => 'Grup adı';

  @override
  String get chatLeave => 'Ayrıl';

  @override
  String get chatLeaveText => 'Artık grubu ve mesajlarını görmezsin.';

  @override
  String chatLeaveTitle(String title) {
    return '$title grubundan ayrılınsın mı?';
  }

  @override
  String get chatLinkOpenFailed => 'Bağlantı açılamadı.';

  @override
  String get chatLoadFailed => 'Sohbet yüklenemedi.';

  @override
  String get chatLoadOlder => 'Daha eski mesajları yükle';

  @override
  String get chatLoadingConversations => 'Konuşmalar yükleniyor.';

  @override
  String get chatLoadingMembers => 'Üyeler yükleniyor.';

  @override
  String get chatLoadingMessages => 'Mesajlar yükleniyor.';

  @override
  String get chatLoadingPeople => 'Kişiler yükleniyor.';

  @override
  String chatLost(String title) {
    return '$title konuşmasını artık göremiyorsun.';
  }

  @override
  String get chatMakeAdmin => 'Yönetici yap';

  @override
  String get chatMakeMember => 'Üye yap';

  @override
  String get chatMakeOwner => 'Grubu devret';

  @override
  String chatMemberActions(String name) {
    return '$name için işlemler';
  }

  @override
  String get chatMembers => 'Üyeler';

  @override
  String chatMembersCount(String count) {
    return 'Üyeler: $count';
  }

  @override
  String get chatMembersFailed => 'Üyeler yüklenemedi.';

  @override
  String chatMembersTitle(String title) {
    return '$title üyeleri';
  }

  @override
  String get chatMessageActions => 'Mesaj işlemleri';

  @override
  String get chatMessageDeleted => 'Bu mesaj silindi.';

  @override
  String chatMessageTo(String title) {
    return '$title için mesaj';
  }

  @override
  String chatMessagesLabel(String title) {
    return '$title ile mesajlar';
  }

  @override
  String get chatMessagesMatching => 'Mesajlar';

  @override
  String get chatMute => 'Sessize al';

  @override
  String get chatMuted => 'Sessize alındı. Yalnızca bir mesaj senden söz ettiğinde bildirim alırsın.';

  @override
  String get chatNew => 'Yeni konuşma';

  @override
  String get chatNewDirect => 'Tek kişi';

  @override
  String get chatNewGroup => 'Bir grup';

  @override
  String get chatNewKind => 'Konuşma türü';

  @override
  String get chatNewMessage => 'Yeni mesaj';

  @override
  String chatNewMessageFrom(String name) {
    return '$name kişisinden yeni mesaj';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Yeni konuşma';

  @override
  String get chatNoConversation => 'Açık konuşma yok';

  @override
  String get chatNoConversationsFiltered => 'Eşleşen konuşma yok.';

  @override
  String get chatNoMembers => 'Üye yok.';

  @override
  String get chatNoMessages => 'Henüz mesaj yok. İlk mesajı yaz.';

  @override
  String get chatNoPeople => 'Henüz sohbet edebileceğin kimse yok.';

  @override
  String get chatNoPeopleFound => 'Eşleşen kimse yok.';

  @override
  String get chatNoPermission => 'Bunu yapma izniniz yok. Bir yöneticiye başvurun.';

  @override
  String get chatNoSmsNumbers => 'Numaralarından hiçbiri henüz SMS almıyor.';

  @override
  String get chatNotificationChannel => 'Sohbet mesajları';

  @override
  String get chatNotificationReply => 'Yanıtla';

  @override
  String get chatNotificationReplyHint => 'Yanıt yaz';

  @override
  String get chatNumbersFailed => 'SMS numaraları yüklenemedi.';

  @override
  String get chatOffline => 'Çevrimdışı';

  @override
  String get chatOfflineQueued => 'Bağlantı bekleniyor';

  @override
  String get chatOnline => 'Çevrimiçi';

  @override
  String get chatOpen => 'Aç';

  @override
  String get chatOpenFile => 'Dosyayı aç';

  @override
  String get chatPeopleFailed => 'Kişiler yüklenemedi.';

  @override
  String chatPersonInfo(String name) {
    return '$name ayrıntıları';
  }

  @override
  String get chatPick => 'Listeden bir konuşma seç.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Hızlı yanıtlar';

  @override
  String get chatReadOnlyNotice => 'Yanıtlamak için konuşmayı devral.';

  @override
  String chatRemoveFile(String name) {
    return '$name kaldır';
  }

  @override
  String get chatRemoveMember => 'Çıkar';

  @override
  String get chatRemoveMemberText => 'Artık grubu ve mesajlarını göremez.';

  @override
  String chatRemoveMemberTitle(String name) {
    return '$name çıkarılsın mı?';
  }

  @override
  String get chatRename => 'Yeniden adlandır';

  @override
  String get chatRenameTitle => 'Grubu yeniden adlandır';

  @override
  String get chatReopen => 'Yeniden aç';

  @override
  String get chatReply => 'Yanıtla';

  @override
  String chatReplyingTo(String name) {
    return '$name yanıtlanıyor';
  }

  @override
  String get chatRetry => 'Tekrar dene';

  @override
  String get chatRoleAdmin => 'Yönetici';

  @override
  String get chatRoleMember => 'Üye';

  @override
  String get chatRoleOwner => 'Sahip';

  @override
  String get chatSaveEdit => 'Kaydet';

  @override
  String get chatSaveFile => 'Dosyayı kaydet';

  @override
  String get chatSearchConversations => 'Konuşmalarda ara';

  @override
  String get chatSearchPeople => 'Kişi ara';

  @override
  String get chatSeen => 'Görüldü';

  @override
  String get chatSend => 'Gönder';

  @override
  String get chatSendFailed => 'Mesaj gönderilemedi.';

  @override
  String get chatSending => 'Gönderiliyor';

  @override
  String get chatShowAll => 'Tümü';

  @override
  String get chatShowClosed => 'Kapatılan';

  @override
  String get chatShowExternal => 'Müşteriler';

  @override
  String get chatShowLabel => 'Göster';

  @override
  String get chatShowMine => 'Benimkiler';

  @override
  String get chatShowTeam => 'Ekip';

  @override
  String get chatShowWaiting => 'Bekleyen';

  @override
  String get chatSignedOut => 'Mesajları okumak ve göndermek için yeniden giriş yapın.';

  @override
  String get chatSmsFirstMessage => 'İlk mesaj';

  @override
  String get chatSmsFrom => 'Gönderen';

  @override
  String get chatSmsTo => 'Alıcı numara';

  @override
  String get chatSmsToHint => 'Tuşladığın gibi, örneğin 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return '$number numarasına SMS';
  }

  @override
  String get chatSomeone => 'Biri';

  @override
  String get chatStart => 'Başlat';

  @override
  String get chatStartFailed => 'Konuşma başlatılamadı.';

  @override
  String get chatStateActive => 'Üstlenildi';

  @override
  String get chatStateClosed => 'Kapatıldı';

  @override
  String get chatStateWaiting => 'Bekliyor';

  @override
  String chatSystemClosed(String name) {
    return '$name konuşmayı tamamlandı olarak işaretledi.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return '$days gün mesaj gelmediği için kapatıldı.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name yeniden mesaj almak istiyor.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name artık mesaj istemediğini bildirdi.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name, $title grubunu başlattı.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name grubun adını $title olarak değiştirdi.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name, $member kişisini ekledi.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name gruptan ayrıldı.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name, $member kişisini çıkardı.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name, $member kişisini yönetici yaptı.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name, $member kişisini üye yaptı.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name grubu $member kişisine devretti.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name konuşmayı yeniden açtı.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name konuşmayı devraldı.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name konuşmayı $to hedefine geri gönderdi.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name konuşmayı $to kişisine aktardı.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Üstlen';

  @override
  String get chatTakePhoto => 'Fotoğraf çek';

  @override
  String chatTakenBy(String name) {
    return '$name ilgileniyor';
  }

  @override
  String chatTooLong(String max) {
    return 'Mesaj $max karakterden uzun.';
  }

  @override
  String get chatTranscriptHint => 'E-posta göndermemek için boş bırak.';

  @override
  String get chatTranscriptTo => 'Konuşma dökümünü şu adrese e-postayla gönder';

  @override
  String get chatTransfer => 'Devret';

  @override
  String chatTransferBack(String name) {
    return '$name hedefine geri gönder, ilk yanıtlayan devralır';
  }

  @override
  String get chatTransferFailed => 'Konuşma devredilemedi.';

  @override
  String chatTransferTitle(String title) {
    return '$title konuşmasını devret';
  }

  @override
  String chatTypingMany(String count) {
    return 'Yazan kişi sayısı: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name yazıyor.';
  }

  @override
  String get chatUnmute => 'Sesi aç';

  @override
  String get chatUploadFailed => 'Dosya yüklenemedi.';

  @override
  String chatUploading(String percent) {
    return 'Yükleniyor, %$percent';
  }

  @override
  String get chatWriteMessage => 'Mesaj yaz';

  @override
  String get chatYou => 'Sen';

  @override
  String chatYouNamed(String name) {
    return '$name (sen)';
  }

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
