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
  String get callWeakDelay => 'Koneksi lemah: suara Anda tiba terlambat';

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
  String get commonCopied => 'Disalin ke papan klip';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonNobodyMatches => 'Tidak ada yang cocok.';

  @override
  String get commonRefresh => 'Muat ulang';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonToday => 'Hari ini';

  @override
  String get commonYesterday => 'Kemarin';

  @override
  String get contactKindFax => 'Faks';

  @override
  String get contactKindHome => 'Rumah';

  @override
  String get contactKindMobile => 'Ponsel';

  @override
  String get contactKindOther => 'Lainnya';

  @override
  String get contactKindWork => 'Kantor';

  @override
  String get decline => 'Tolak';

  @override
  String get deleteLabel => 'Hapus';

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
  String get queuesActionFailed => 'Itu tidak berhasil. Coba lagi.';

  @override
  String get queuesEndBreak => 'Akhiri istirahat';

  @override
  String get queuesLogInAll => 'Masuk ke semua';

  @override
  String get queuesLogOutAll => 'Keluar dari semua';

  @override
  String get queuesLoggedIn => 'Masuk';

  @override
  String queuesLoggedInTo(String name) {
    return 'Masuk ke $name';
  }

  @override
  String get queuesMineFailed => 'Antrean Anda tidak dapat dimuat.';

  @override
  String get queuesOnBreakSince => 'Istirahat sejak';

  @override
  String get queuesStateAvailable => 'Bebas';

  @override
  String get queuesStateBusy => 'Dalam panggilan';

  @override
  String get queuesStateLoggedOut => 'Keluar';

  @override
  String get queuesStateOnBreak => 'Istirahat';

  @override
  String get queuesStateRinging => 'Berdering';

  @override
  String get queuesStateWrapUp => 'Pekerjaan pasca panggilan';

  @override
  String get queuesTakeBreak => 'Istirahat';

  @override
  String get queuesTitle => 'Antrean saya';

  @override
  String get readOnlyPage => 'Anda dapat melihat halaman ini, tetapi tidak dapat mengubahnya.';

  @override
  String get recentAddContact => 'Tambahkan ke kontak';

  @override
  String get recentAll => 'Semua';

  @override
  String get recentCallBack => 'Telepon balik';

  @override
  String get recentContactsDenied => 'Izinkan kontak di pengaturan ponsel untuk menyimpan nomor ini.';

  @override
  String get recentCopyNumber => 'Salin nomor';

  @override
  String get recentDetailFailed => 'Detail panggilan tidak dapat dimuat.';

  @override
  String get recentEarpiece => 'Lubang suara';

  @override
  String get recentElsewhere => 'Dijawab orang lain';

  @override
  String get recentEmptyIncoming => 'Tidak ada panggilan masuk.';

  @override
  String get recentEmptyMissed => 'Tidak ada panggilan tak terjawab.';

  @override
  String get recentEmptyOutgoing => 'Tidak ada panggilan keluar.';

  @override
  String get recentEmptyText => 'Panggilan yang Anda lakukan dan terima di perangkat mana pun muncul di sini.';

  @override
  String get recentEmptyTitle => 'Belum ada panggilan';

  @override
  String get recentFactCall => 'Panggilan';

  @override
  String get recentFactDevice => 'Perangkat';

  @override
  String get recentFactLength => 'Durasi';

  @override
  String get recentFactLine => 'Saluran';

  @override
  String get recentFactQuality => 'Kualitas';

  @override
  String get recentFactQueue => 'Antrean';

  @override
  String get recentFactWhen => 'Kapan';

  @override
  String get recentHiddenNumber => 'Nomor tersembunyi';

  @override
  String get recentIncoming => 'Masuk';

  @override
  String recentKindIncoming(String number) {
    return 'Masuk, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Masuk di $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Tak terjawab, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Keluar, $number';
  }

  @override
  String get recentLoadFailed => 'Panggilan tidak dapat dimuat.';

  @override
  String get recentLoadMore => 'Muat lainnya';

  @override
  String get recentMissed => 'Tak terjawab';

  @override
  String get recentNoExtension => 'Akun Anda belum memiliki ekstensi.';

  @override
  String get recentOpenDialPad => 'Buka papan tombol';

  @override
  String get recentOutgoing => 'Keluar';

  @override
  String get recentPause => 'Jeda';

  @override
  String get recentPlay => 'Putar';

  @override
  String get recentPlayerFailed => 'Audio tidak bisa diputar.';

  @override
  String get recentPosition => 'Posisi';

  @override
  String get recentRecordingForbidden => 'Anda tidak dapat mendengarkan rekaman di server ini.';

  @override
  String get recentRecordingProcessing => 'Rekaman sedang disiapkan.';

  @override
  String get recentRecordingTitle => 'Rekaman';

  @override
  String get recentSavedContact => 'Disimpan ke kontak';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Pembicara $channel';
  }

  @override
  String get recentSummaryTitle => 'Ringkasan';

  @override
  String get recentTranscribe => 'Transkripsikan';

  @override
  String get recentTranscriptLoadFailed => 'Transkrip tidak dapat dimuat.';

  @override
  String get recentTranscriptNone => 'Tidak ada transkrip.';

  @override
  String get recentTranscriptPending => 'Transkrip sedang dibuat.';

  @override
  String get recentTranscriptSilent => 'Tidak ada yang berbicara di dalamnya.';

  @override
  String get recentTranscriptTitle => 'Transkrip';

  @override
  String get record => 'Rekam';

  @override
  String get recoveryCode => 'Kode pemulihan';

  @override
  String get refresh => 'Muat ulang';

  @override
  String get retry => 'Coba lagi';

  @override
  String get save => 'Simpan';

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
  String get speechMakeTranscript => 'Transkripsikan';

  @override
  String get speechMakeTranscriptAgain => 'Transkripsikan lagi';

  @override
  String get speechSummaryPending => 'Ringkasan sedang ditulis.';

  @override
  String get speechSummaryTitle => 'Ringkasan';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Tidak ada transkrip: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transkrip sedang dibuat.';

  @override
  String get speechTranscriptSilent => 'Tidak ada yang berbicara di dalamnya.';

  @override
  String get speechTranscriptTitle => 'Transkrip';

  @override
  String get statusActive => 'Aktif';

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
  String get stop => 'Berhenti';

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
  String tabsRecentCount(String count) {
    return 'Terbaru ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Terbaru, $count tak terjawab';
  }

  @override
  String get tabsTeam => 'Tim';

  @override
  String get tabsVoicemail => 'Pesan suara';

  @override
  String get teamAllDepartments => 'Semua departemen';

  @override
  String get teamChatAction => 'Obrolan';

  @override
  String get teamDepartment => 'Departemen';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, ekstensi $number';
  }

  @override
  String get teamEmptyText => 'Rekan Anda dan status mereka muncul di sini.';

  @override
  String get teamEmptyTitle => 'Tidak ada rekan untuk ditampilkan';

  @override
  String get teamEveryone => 'Semua orang';

  @override
  String teamExtensionLine(String number) {
    return 'Ekstensi $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Tidak dapat menyimpan favorit. Coba lagi.';

  @override
  String get teamFavourites => 'Favorit';

  @override
  String get teamFavouritesOnly => 'Tampilkan favorit saja';

  @override
  String get teamLoadFailed => 'Rekan kerja tidak dapat dimuat.';

  @override
  String get teamNobodyMatches => 'Tidak ada anggota tim yang cocok.';

  @override
  String get teamNumbers => 'Nomor';

  @override
  String get teamPresenceOffline => 'Luring';

  @override
  String get teamPresenceOnCall => 'Sedang menelepon';

  @override
  String get teamPresenceOnHold => 'Ditahan';

  @override
  String get teamPresenceRinging => 'Berdering';

  @override
  String get teamQueueBreak => 'Sedang istirahat';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, tidak ada yang menunggu';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count menunggu';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active dari $total aktif';
  }

  @override
  String get teamSearch => 'Cari tim';

  @override
  String get teamStatusCustom1 => 'Makan siang';

  @override
  String get teamStatusCustom2 => 'Perjalanan dinas';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeLight => 'Terang';

  @override
  String get today => 'Hari ini';

  @override
  String get undo => 'Urungkan';

  @override
  String get username => 'Nama pengguna';

  @override
  String get voicemailAccessDenied => 'Anda tidak memiliki izin untuk melihat atau mengubah kotak pesan ini.';

  @override
  String get voicemailActionFailed => 'Itu tidak berhasil. Coba lagi.';

  @override
  String get voicemailActiveGreeting => 'Salam aktif';

  @override
  String get voicemailAudioFailed => 'Rekaman tidak dapat diputar. Coba lagi.';

  @override
  String get voicemailAudioOutput => 'Keluaran audio';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Keluaran audio: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Mati: penelepon tidak dapat meninggalkan pesan';

  @override
  String get voicemailBoxPicker => 'Kotak pesan suara';

  @override
  String get voicemailCallBack => 'Telepon balik';

  @override
  String get voicemailChatUnavailable => 'Tidak dapat membuka obrolan dengan rekan kerja ini.';

  @override
  String get voicemailColCaller => 'Penelepon';

  @override
  String get voicemailColLength => 'Durasi';

  @override
  String get voicemailColReceived => 'Diterima';

  @override
  String get voicemailDelete => 'Hapus pesan';

  @override
  String get voicemailDeletedDone => 'Pesan telah dihapus.';

  @override
  String get voicemailDeliveryAttach => 'Email dengan rekaman';

  @override
  String get voicemailDeliveryAttachDelete => 'Email dengan rekaman, lalu hapus rekamannya';

  @override
  String get voicemailDeliveryNone => 'Tanpa email';

  @override
  String get voicemailDeliveryNotify => 'Email dengan tautan';

  @override
  String get voicemailEarpiece => 'Lubang suara';

  @override
  String get voicemailEmptyFiltered => 'Tidak ada pesan yang cocok dengan filter.';

  @override
  String get voicemailEmptyText => 'Pesan untuk Anda dan kotak suara yang boleh Anda dengar muncul di sini.';

  @override
  String get voicemailEmptyTitle => 'Tidak ada pesan';

  @override
  String get voicemailFilterAll => 'Semua';

  @override
  String get voicemailFilterHeard => 'Sudah didengar';

  @override
  String get voicemailFilterNew => 'Baru';

  @override
  String get voicemailForward => 'Teruskan';

  @override
  String get voicemailForwardHint => 'Kotak tujuan mendapat salinan; kotak ini tetap menyimpan pesan.';

  @override
  String get voicemailForwardPick => 'Pilih kotak pesan suara';

  @override
  String get voicemailForwardTitle => 'Teruskan pesan';

  @override
  String voicemailForwardedDone(String box) {
    return 'Salinan telah dikirim ke $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Sedang menelepon';

  @override
  String get voicemailGreetingBusyHint => 'Diputar saat kamu sedang dalam panggilan lain.';

  @override
  String get voicemailGreetingByPhone => 'Direkam lewat telepon';

  @override
  String get voicemailGreetingDefault => 'Pengumuman default';

  @override
  String get voicemailGreetingDelete => 'Hapus salam';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Hapus salam $greeting? Pengumuman default akan diputar lagi.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Hapus salam ini?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Salam $greeting telah dihapus.';
  }

  @override
  String get voicemailGreetingName => 'Namamu';

  @override
  String get voicemailGreetingNameHint => 'Diucapkan dalam pengumuman default sebagai ganti nomor.';

  @override
  String get voicemailGreetingTemporary => 'Sementara';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Diputar sebagai ganti yang lain selama dinyalakan, misalnya saat liburan.';

  @override
  String get voicemailGreetingUnavailable => 'Tidak tersedia';

  @override
  String get voicemailGreetingUnavailableHint =>
      'Diputar saat tidak ada yang mengangkat atau tidak ada telepon yang online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Salam $greeting telah disimpan.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Diunggah';

  @override
  String get voicemailGreetingsFailed => 'Salam tidak dapat dimuat.';

  @override
  String get voicemailGreetingsIntro =>
      'Penelepon mendengar salam sebelum nada. Tanpa salam sendiri, pengumuman default yang diputar.';

  @override
  String get voicemailGroupAdmin => 'Kotak pesan suara';

  @override
  String get voicemailGroupMenu => 'Menu akses';

  @override
  String get voicemailGroupMenuDesc =>
      'Tekan *97 di telepon, atau telepon dari luar lalu masukkan kotak pesan suara dan PIN-nya.';

  @override
  String get voicemailGroupTemporary => 'Salam sementara';

  @override
  String get voicemailHeadphones => 'Headphone';

  @override
  String get voicemailLanguageDe => 'Jerman';

  @override
  String get voicemailLanguageDefault => 'Seperti departemen';

  @override
  String get voicemailLanguageEn => 'Inggris';

  @override
  String get voicemailListFailed => 'Pesan tidak dapat dimuat.';

  @override
  String get voicemailListen => 'Dengarkan';

  @override
  String get voicemailLoadFailed => 'Kotak pesan suaramu tidak dapat dimuat.';

  @override
  String get voicemailLoadMore => 'Tampilkan lebih banyak';

  @override
  String get voicemailLockedUntil => 'Terkunci karena PIN salah hingga';

  @override
  String get voicemailMailAddressInvalid => 'Masukkan alamat email yang valid atau biarkan kosong.';

  @override
  String get voicemailMarkHeard => 'Tandai sudah didengar';

  @override
  String get voicemailMarkNew => 'Tandai sebagai baru';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX memerlukan mikrofon untuk merekam salam. Aktifkan Mikrofon untuk NeoPBX di pengaturan ponsel, lalu coba lagi.';

  @override
  String voicemailNewCount(String count) {
    return '$count baru';
  }

  @override
  String get voicemailNoBox => 'Akunmu tidak punya ekstensi, jadi tidak punya kotak pesan suara.';

  @override
  String get voicemailNoForwardTargets => 'Tidak ada kotak pesan lain yang tersedia untuk meneruskan.';

  @override
  String get voicemailPause => 'Jeda';

  @override
  String get voicemailPinAgain => 'PIN yang sama sekali lagi';

  @override
  String get voicemailPinChange => 'Ubah PIN…';

  @override
  String get voicemailPinChoose => 'Pilih PIN…';

  @override
  String get voicemailPinInvalid => 'Masukkan 4 hingga 12 digit.';

  @override
  String get voicemailPinMismatch => 'Kedua PIN tidak sama.';

  @override
  String get voicemailPinNew => 'PIN baru';

  @override
  String get voicemailPinRules =>
      'Hanya angka, minimal empat. Angka berulang, urutan seperti 1234, dan nomor ekstensi ditolak.';

  @override
  String get voicemailPinSave => 'Simpan PIN';

  @override
  String get voicemailPinSaved => 'PIN telah disimpan.';

  @override
  String get voicemailPinSetHelp => 'Kotak pesan suara ini punya PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Tanpa PIN, kotak pesan suara hanya terbuka dari teleponnya sendiri.';

  @override
  String get voicemailPlay => 'Putar';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Kecepatan pemutaran: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Rekam lagi';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Rekam $greeting';
  }

  @override
  String get voicemailRecording => 'Merekam';

  @override
  String get voicemailScrubPosition => 'Posisi dalam pesan';

  @override
  String get voicemailSelectMessage => 'Pilih pesan untuk mendengarkan dan membaca transkripnya.';

  @override
  String get voicemailSetDelivery => 'Email tentang pesan baru';

  @override
  String get voicemailSetDeliveryHelp => 'Dikirim ke alamat di bawah, atau ke alamat akun.';

  @override
  String get voicemailSetEnabled => 'Penelepon dapat meninggalkan pesan';

  @override
  String get voicemailSetEnabledHelp => 'Mati: tidak ada yang mencapai kotak pesan suara dan lampu pesan tetap padam.';

  @override
  String get voicemailSetLanguage => 'Bahasa pengumuman';

  @override
  String get voicemailSetLanguageHelp => 'Yang didengar penelepon dan menu akses.';

  @override
  String get voicemailSetLocked => 'Penguncian';

  @override
  String get voicemailSetMailAddress => 'Alamat email';

  @override
  String get voicemailSetMailAddressHelp => 'Kosong: alamat akunmu.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Sebutkan siapa yang menelepon sebelum pesan';

  @override
  String get voicemailSetPlayReceivedAt => 'Sebutkan kapan pesan masuk';

  @override
  String get voicemailSetSkipPin => 'Tanpa PIN dari teleponku sendiri';

  @override
  String get voicemailSetSkipPinHelp => '*97 di salah satu perangkatmu langsung membuka kotak pesan suara.';

  @override
  String get voicemailSetTakeUnanswered => 'Terima panggilan yang tidak dijawab';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Jika tidak ada aturan penerusan yang mengambil panggilan yang tidak dijawab, sibuk, atau tidak menemukan telepon, panggilan berakhir di sini.';

  @override
  String get voicemailSetTemporary => 'Putar salam sementara';

  @override
  String get voicemailSetTemporaryHelp => 'Penelepon mendengarnya sebagai ganti salam lain.';

  @override
  String get voicemailSetTemporaryMissing => 'Rekam atau unggah salam sementara terlebih dahulu.';

  @override
  String get voicemailSettingsSaved => 'Pengaturan kotak pesan disimpan.';

  @override
  String get voicemailStateHeard => 'Sudah didengar';

  @override
  String get voicemailStateNew => 'Baru';

  @override
  String get voicemailTabGreetings => 'Salam';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Pesan suara, $count baru';
  }

  @override
  String get voicemailTabSettings => 'Pengaturan';

  @override
  String get voicemailUnknownCaller => 'Penelepon tidak dikenal';

  @override
  String get voicemailUnlock => 'Akhiri penguncian';

  @override
  String get voicemailUnlocked => 'Penguncian telah berakhir.';

  @override
  String get yesterday => 'Kemarin';
}
