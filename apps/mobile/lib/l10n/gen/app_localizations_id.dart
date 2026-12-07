// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get addAddress => 'Alamat';

  @override
  String get addChecking => 'Memeriksa alamat';

  @override
  String get addErrorCertificate => 'Sertifikat alamat ini tidak valid, jadi aplikasi tidak terhubung.';

  @override
  String get addErrorEmpty => 'Ketik alamatnya dulu.';

  @override
  String get addErrorHttp => 'Aplikasi hanya terhubung melalui https.';

  @override
  String get addErrorInvalid => 'Ini bukan alamat. Ketik seperti pbx.example.com.';

  @override
  String get addErrorNetwork => 'Alamat tidak dapat dijangkau. Periksa alamat dan koneksinya.';

  @override
  String get addErrorNotNeopbx => 'Tidak ada NeoPBX yang menjawab di alamat ini.';

  @override
  String get addText => 'Ketik alamat sistem telepon Anda. Administrator Anda dapat memberitahukannya.';

  @override
  String get answer => 'Jawab';

  @override
  String get askFirst => 'Tanya dulu';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Kembali ke panggilan';

  @override
  String get barSettings => 'Pengaturan';

  @override
  String barSystem(String name) {
    return 'Sistem telepon: $name. Ganti';
  }

  @override
  String get call => 'Panggil';

  @override
  String get callAddNow => 'Tambahkan ke panggilan';

  @override
  String get callAddPerson => 'Tambah orang';

  @override
  String get callAddTitle => 'Tambahkan orang ke panggilan';

  @override
  String callCalledYou(String number) {
    return 'Menelepon Anda dari $number';
  }

  @override
  String get callControls => 'Kontrol panggilan';

  @override
  String get callFindColleague => 'Cari rekan';

  @override
  String get callGood => 'Koneksi baik';

  @override
  String get callHangUp => 'Tutup telepon';

  @override
  String callHeldRow(String name) {
    return '$name, ditahan. Beralih ke panggilan ini';
  }

  @override
  String get callHereNow => 'Panggilan ini sekarang di sini';

  @override
  String get callHoldAnswer => 'Tahan dan jawab';

  @override
  String callIncomingFrom(String name) {
    return 'Panggilan masuk dari $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Masuk di $line';
  }

  @override
  String get callJoin => 'Gabungkan';

  @override
  String get callMicOpen => 'Buka pengaturan telepon';

  @override
  String get callMicText =>
      'NeoPBX memerlukan mikrofon untuk melakukan dan menerima panggilan. Aktifkan Mikrofon untuk NeoPBX di pengaturan telepon, lalu kembali.';

  @override
  String get callMicTitle => 'Izinkan mikrofon';

  @override
  String get callMove => 'Pindahkan panggilan ini';

  @override
  String get callMoveBack => 'Pindahkan kembali ke telepon ini';

  @override
  String get callMoveCall => 'Pindahkan panggilan';

  @override
  String get callNoise => 'Peredam bising';

  @override
  String callNowOn(String device) {
    return 'Sekarang di $device';
  }

  @override
  String callOnHold(String time) {
    return 'Ditahan $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Di $line dari $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Menyambung ulang, $seconds dtk';
  }

  @override
  String get callReply => 'Balas dengan pesan';

  @override
  String get callReplyBusy => 'Saya sedang dalam panggilan lain. Silakan tinggalkan pesan.';

  @override
  String get callReplyChat => 'Bisakah Anda mengirim pesan obrolan?';

  @override
  String get callReplyLater => 'Saya akan menelepon balik dalam beberapa menit.';

  @override
  String get callReplyOwn => 'Atau tulis sendiri';

  @override
  String get callReplySend => 'Kirim dan tolak';

  @override
  String callReplyTitle(String name) {
    return 'Balas $name';
  }

  @override
  String get callResume => 'Lanjutkan';

  @override
  String get callSecondCall => 'Panggilan kedua';

  @override
  String get callSendNow => 'Alihkan sekarang';

  @override
  String get callSendVoicemail => 'Kirim ke pesan suara';

  @override
  String get callSwap => 'Tukar';

  @override
  String get callTonesSent => 'Nada terkirim';

  @override
  String get callTransfer => 'Alihkan';

  @override
  String callTransferTitle(String name) {
    return 'Alihkan $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Koneksi lemah';

  @override
  String get callWeakNote => 'Koneksi lemah: jaringan Anda kehilangan suara';

  @override
  String callWith(String name) {
    return 'Panggilan dengan $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Anda menelepon $number';
  }

  @override
  String get cancel => 'Batalkan';

  @override
  String get chatActionFailed => 'Gagal dilakukan. Coba lagi.';

  @override
  String get chatAddMember => 'Tambah';

  @override
  String get chatAddPeople => 'Tambah orang';

  @override
  String get chatAttach => 'Lampirkan file';

  @override
  String get chatAttachedFiles => 'File terlampir';

  @override
  String get chatBackToList => 'Kembali ke daftar percakapan';

  @override
  String get chatCameraUnavailable => 'Kamera tidak tersedia di perangkat ini.';

  @override
  String get chatCancelEdit => 'Batal ubah';

  @override
  String get chatCancelReply => 'Batal balas';

  @override
  String get chatChooseFile => 'Pilih file';

  @override
  String get chatChooseMembers => 'Pilih anggota';

  @override
  String get chatChoosePerson => 'Pilih seseorang';

  @override
  String get chatChoosePhoto => 'Pilih foto';

  @override
  String get chatClose => 'Tandai selesai';

  @override
  String get chatCloseText =>
      'Percakapan keluar dari daftar terbuka. Pesan baru dari orang ini akan memulai percakapan baru.';

  @override
  String chatCloseTitle(String title) {
    return 'Tandai $title selesai?';
  }

  @override
  String get chatClosedDone => 'Percakapan ditandai selesai.';

  @override
  String get chatClosedNotice => 'Percakapan ini sudah ditandai selesai. Buka lagi untuk membalas.';

  @override
  String get chatContactOptedOut => 'Tidak ingin menerima pesan (STOP)';

  @override
  String get chatConversationActions => 'Tindakan percakapan';

  @override
  String get chatConversations => 'Percakapan';

  @override
  String get chatCopied => 'Disalin ke papan klip';

  @override
  String get chatCopy => 'Salin';

  @override
  String get chatDayToday => 'Hari ini';

  @override
  String get chatDayYesterday => 'Kemarin';

  @override
  String get chatDelete => 'Hapus';

  @override
  String get chatDeleteMessage => 'Hapus pesan';

  @override
  String get chatDeleteMessageText => 'Semua peserta melihat bahwa pesan telah dihapus. Teks dan filenya hilang.';

  @override
  String get chatDeleteMessageTitle => 'Hapus pesan ini?';

  @override
  String get chatDeleteText => 'Semua pesan dan file dalam percakapan ini dihapus untuk semua orang.';

  @override
  String chatDeleteTitle(String title) {
    return 'Hapus $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Diterima';

  @override
  String get chatDeliveryFailed => 'Tidak diterima';

  @override
  String get chatDeliveryQueued => 'Menunggu dikirim';

  @override
  String get chatDeliverySent => 'Terkirim';

  @override
  String get chatDepartment => 'Departemen';

  @override
  String get chatDepartmentConversation => 'Semua orang di departemen';

  @override
  String chatDraftPrefix(String text) {
    return 'Draf: $text';
  }

  @override
  String get chatEdit => 'Ubah';

  @override
  String get chatEdited => 'diubah';

  @override
  String get chatEditing => 'Mengubah pesan Anda';

  @override
  String get chatEmptyText => 'Obrolan dengan rekan dan pesan dari luar muncul di sini.';

  @override
  String get chatEmptyTitle => 'Belum ada percakapan';

  @override
  String get chatExtension => 'Ekstensi';

  @override
  String get chatFileOpenFailed => 'File tidak dapat dibuka.';

  @override
  String chatFileTooLarge(String max) {
    return 'Ukuran file lebih besar dari $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Jenis file ini tidak diizinkan.';

  @override
  String chatFilesCount(String count) {
    return 'File: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Maksimal $max file per pesan.';
  }

  @override
  String get chatForbidden => 'Anda tidak memiliki izin untuk ini.';

  @override
  String get chatGroupTitle => 'Nama grup';

  @override
  String get chatLeave => 'Keluar';

  @override
  String get chatLeaveText => 'Anda tidak lagi melihat grup ini beserta pesannya.';

  @override
  String chatLeaveTitle(String title) {
    return 'Keluar dari $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Tautan tidak dapat dibuka.';

  @override
  String get chatLoadFailed => 'Obrolan tidak dapat dimuat.';

  @override
  String get chatLoadOlder => 'Muat pesan lama';

  @override
  String get chatLoadingConversations => 'Memuat percakapan.';

  @override
  String get chatLoadingMembers => 'Memuat anggota.';

  @override
  String get chatLoadingMessages => 'Memuat pesan.';

  @override
  String get chatLoadingPeople => 'Memuat daftar orang.';

  @override
  String chatLost(String title) {
    return 'Anda tidak lagi melihat percakapan $title.';
  }

  @override
  String get chatMakeAdmin => 'Jadikan admin';

  @override
  String get chatMakeMember => 'Jadikan anggota';

  @override
  String get chatMakeOwner => 'Serahkan grup';

  @override
  String chatMemberActions(String name) {
    return 'Tindakan untuk $name';
  }

  @override
  String get chatMembers => 'Anggota';

  @override
  String chatMembersCount(String count) {
    return 'Anggota: $count';
  }

  @override
  String get chatMembersFailed => 'Anggota tidak dapat dimuat.';

  @override
  String chatMembersTitle(String title) {
    return 'Anggota $title';
  }

  @override
  String get chatMessageActions => 'Tindakan pesan';

  @override
  String get chatMessageDeleted => 'Pesan ini telah dihapus.';

  @override
  String chatMessageTo(String title) {
    return 'Pesan ke $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Pesan dengan $title';
  }

  @override
  String get chatMessagesMatching => 'Pesan';

  @override
  String get chatMute => 'Bisukan';

  @override
  String get chatMuted => 'Dibisukan. Anda hanya mendapat notifikasi jika pesan menyebut Anda.';

  @override
  String get chatNew => 'Percakapan baru';

  @override
  String get chatNewDirect => 'Satu orang';

  @override
  String get chatNewGroup => 'Grup';

  @override
  String get chatNewKind => 'Percakapan dengan';

  @override
  String get chatNewMessage => 'Pesan baru';

  @override
  String chatNewMessageFrom(String name) {
    return 'Pesan baru dari $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Percakapan baru';

  @override
  String get chatNoConversation => 'Tidak ada percakapan terbuka';

  @override
  String get chatNoConversationsFiltered => 'Tidak ada percakapan yang cocok.';

  @override
  String get chatNoMembers => 'Belum ada anggota.';

  @override
  String get chatNoMessages => 'Belum ada pesan. Tulis pesan pertama.';

  @override
  String get chatNoPeople => 'Belum ada orang yang dapat diajak mengobrol.';

  @override
  String get chatNoPeopleFound => 'Tidak ada yang cocok.';

  @override
  String get chatNoPermission => 'Anda tidak punya izin untuk melakukan ini. Minta bantuan administrator.';

  @override
  String get chatNoSmsNumbers => 'Belum ada nomor Anda yang menerima SMS.';

  @override
  String get chatNotificationChannel => 'Pesan obrolan';

  @override
  String get chatNotificationReply => 'Balas';

  @override
  String get chatNotificationReplyHint => 'Tulis balasan';

  @override
  String get chatNumbersFailed => 'Nomor SMS tidak dapat dimuat.';

  @override
  String get chatOffline => 'Luring';

  @override
  String get chatOfflineQueued => 'Menunggu koneksi';

  @override
  String get chatOnline => 'Daring';

  @override
  String get chatOpen => 'Buka';

  @override
  String get chatOpenFile => 'Buka file';

  @override
  String get chatPeopleFailed => 'Daftar orang tidak dapat dimuat.';

  @override
  String chatPersonInfo(String name) {
    return 'Detail untuk $name';
  }

  @override
  String get chatPick => 'Pilih percakapan dari daftar.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Balasan cepat';

  @override
  String get chatReadOnlyNotice => 'Ambil percakapan ini untuk membalas.';

  @override
  String chatRemoveFile(String name) {
    return 'Hapus $name';
  }

  @override
  String get chatRemoveMember => 'Keluarkan';

  @override
  String get chatRemoveMemberText => 'Mereka tidak lagi melihat grup ini beserta pesannya.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Keluarkan $name?';
  }

  @override
  String get chatRename => 'Ganti nama';

  @override
  String get chatRenameTitle => 'Ganti nama grup';

  @override
  String get chatReopen => 'Buka lagi';

  @override
  String get chatReply => 'Balas';

  @override
  String chatReplyingTo(String name) {
    return 'Membalas $name';
  }

  @override
  String get chatRetry => 'Coba lagi';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Anggota';

  @override
  String get chatRoleOwner => 'Pemilik';

  @override
  String get chatSaveEdit => 'Simpan';

  @override
  String get chatSaveFile => 'Simpan file';

  @override
  String get chatSearchConversations => 'Cari percakapan';

  @override
  String get chatSearchPeople => 'Cari orang';

  @override
  String get chatSeen => 'Dilihat';

  @override
  String get chatSend => 'Kirim';

  @override
  String get chatSendFailed => 'Pesan tidak dapat dikirim.';

  @override
  String get chatSending => 'Mengirim';

  @override
  String get chatShowAll => 'Semua';

  @override
  String get chatShowClosed => 'Selesai';

  @override
  String get chatShowExternal => 'Pelanggan';

  @override
  String get chatShowLabel => 'Tampilkan';

  @override
  String get chatShowMine => 'Milik saya';

  @override
  String get chatShowTeam => 'Tim';

  @override
  String get chatShowWaiting => 'Menunggu';

  @override
  String get chatSignedOut => 'Masuk lagi untuk membaca dan mengirim pesan.';

  @override
  String get chatSmsFirstMessage => 'Pesan pertama';

  @override
  String get chatSmsFrom => 'Kirim dari';

  @override
  String get chatSmsTo => 'Ke nomor';

  @override
  String get chatSmsToHint => 'Seperti saat Anda memanggilnya, misalnya 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS ke $number';
  }

  @override
  String get chatSomeone => 'Seseorang';

  @override
  String get chatStart => 'Mulai';

  @override
  String get chatStartFailed => 'Percakapan tidak dapat dimulai.';

  @override
  String get chatStateActive => 'Diambil';

  @override
  String get chatStateClosed => 'Selesai';

  @override
  String get chatStateWaiting => 'Menunggu';

  @override
  String chatSystemClosed(String name) {
    return '$name menandai percakapan selesai.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Ditutup setelah $days hari tanpa pesan.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name ingin menerima pesan lagi.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name meminta tidak dikirimi pesan lagi.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name memulai grup $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name mengganti nama grup menjadi $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name menambahkan $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name keluar dari grup.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name mengeluarkan $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name menjadikan $member admin.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name menjadikan $member anggota.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name menyerahkan grup kepada $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name membuka percakapan kembali.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name mengambil percakapan.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name mengembalikan percakapan ke $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name menyerahkan percakapan kepada $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Ambil';

  @override
  String get chatTakePhoto => 'Ambil foto';

  @override
  String chatTakenBy(String name) {
    return 'dengan $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Pesan lebih panjang dari $max karakter.';
  }

  @override
  String get chatTranscriptHint => 'Biarkan kosong untuk tidak mengirim email.';

  @override
  String get chatTranscriptTo => 'Kirim transkrip lewat email ke';

  @override
  String get chatTransfer => 'Serahkan';

  @override
  String chatTransferBack(String name) {
    return 'Kembali ke $name, diambil oleh orang pertama yang menjawab';
  }

  @override
  String get chatTransferFailed => 'Percakapan tidak dapat diserahkan.';

  @override
  String chatTransferTitle(String title) {
    return 'Serahkan $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Sedang mengetik: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name sedang mengetik.';
  }

  @override
  String get chatUnmute => 'Bunyikan';

  @override
  String get chatUploadFailed => 'File tidak dapat diunggah.';

  @override
  String chatUploading(String percent) {
    return 'Mengunggah, $percent%';
  }

  @override
  String get chatWriteMessage => 'Tulis pesan';

  @override
  String get chatYou => 'Anda';

  @override
  String chatYouNamed(String name) {
    return '$name (Anda)';
  }

  @override
  String get close => 'Tutup';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonContinue => 'Lanjutkan';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonNobodyMatches => 'Tidak ada yang cocok.';

  @override
  String get decline => 'Tolak';

  @override
  String dialCallAgain(String name, String number) {
    return 'Panggil $name lagi, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Panggil $name';
  }

  @override
  String get dialErase => 'Hapus karakter terakhir';

  @override
  String dialExtension(String number) {
    return 'Ekstensi $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Panggil, mengisi $name';
  }

  @override
  String get dialHash => 'Pagar';

  @override
  String get dialNothingTyped => 'Belum ada yang diketik';

  @override
  String get dialPad => 'Papan panggil';

  @override
  String get dialPlaceholder => 'Ketik nama atau nomor';

  @override
  String get dialPlus => 'Tambahkan tanda plus';

  @override
  String get dialStar => 'Bintang';

  @override
  String get hold => 'Tahan';

  @override
  String get keypad => 'Papan tombol';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Bisukan';

  @override
  String get password => 'Kata sandi';

  @override
  String get recentEmptyText => 'Panggilan yang Anda lakukan dan terima di perangkat mana pun muncul di sini.';

  @override
  String get recentEmptyTitle => 'Belum ada panggilan';

  @override
  String get recentOpenDialPad => 'Buka papan tombol';

  @override
  String get record => 'Rekam';

  @override
  String get recoveryCode => 'Kode pemulihan';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get settingsClose => 'Tutup pengaturan';

  @override
  String get settingsGallery => 'Galeri komponen';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsLicences => 'Lisensi';

  @override
  String get settingsRemove => 'Hapus dari telepon ini';

  @override
  String get settingsRemoveText =>
      'Aplikasi keluar dan melupakan sistem telepon ini. Anda dapat menambahkannya lagi nanti.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get settingsSameAsPhone => 'Sama seperti telepon';

  @override
  String get settingsSignInAgain => 'Masuk lagi';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String settingsVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get signIn => 'Masuk';

  @override
  String get signInCode => 'Kode';

  @override
  String get signInCodeText =>
      'Buka aplikasi autentikator dan masukkan enam angka yang ditampilkannya untuk sistem telepon ini.';

  @override
  String get signInCodeTitle => 'Masukkan kode';

  @override
  String get signInErrorUnknown => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get signInMustEnrol =>
      'Sistem telepon Anda meminta faktor kedua lebih dulu. Siapkan di konsol web, lalu masuk di sini.';

  @override
  String get signInOtherAddress => 'Gunakan alamat lain';

  @override
  String signInProvider(String name) {
    return 'Masuk dengan $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Proses masuk melalui $name tidak selesai.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Sistem telepon ini belum dapat memasukkan aplikasi melalui $name. Masuk dengan kata sandi Anda, atau tanyakan administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Masuk ke $name';
  }

  @override
  String get signInUseAppCode => 'Gunakan kode dari aplikasi';

  @override
  String get signInUseRecovery => 'Gunakan kode pemulihan';

  @override
  String get signOut => 'Keluar';

  @override
  String get speaker => 'Speaker';

  @override
  String get statusAvailable => 'Tersedia';

  @override
  String get statusAvailableDetail => 'Panggilan berdering di semua perangkat Anda';

  @override
  String get statusAway => 'Tidak di tempat';

  @override
  String get statusAwayDetail => 'Panggilan tetap berdering, tim melihat Anda sedang pergi';

  @override
  String statusChange(String status) {
    return 'Status Anda: $status. Ubah status';
  }

  @override
  String get statusDnd => 'Jangan ganggu';

  @override
  String get statusDndDetail => 'Panggilan masuk ke pesan suara';

  @override
  String get statusTitle => 'Status Anda';

  @override
  String get systemsAdd => 'Tambahkan sistem telepon';

  @override
  String systemsDetail(String name, String number) {
    return '$name, ekstensi $number';
  }

  @override
  String get systemsHeading => 'Sistem telepon';

  @override
  String get systemsSignedOut => 'Sudah keluar';

  @override
  String get systemsTitle => 'Sistem telepon';

  @override
  String get tabsChat => 'Obrolan';

  @override
  String get tabsRecent => 'Terbaru';

  @override
  String get tabsTeam => 'Tim';

  @override
  String get tabsVoicemail => 'Pesan suara';

  @override
  String get teamEmptyText => 'Rekan Anda dan status mereka muncul di sini.';

  @override
  String get teamEmptyTitle => 'Tidak ada rekan untuk ditampilkan';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeLight => 'Terang';

  @override
  String get username => 'Nama pengguna';

  @override
  String get voicemailEmptyText => 'Pesan untuk Anda dan kotak suara yang boleh Anda dengar muncul di sini.';

  @override
  String get voicemailEmptyTitle => 'Tidak ada pesan';
}
