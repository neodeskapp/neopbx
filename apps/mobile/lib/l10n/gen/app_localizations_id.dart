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
  String get chatEmptyText => 'Obrolan dengan rekan dan pesan dari luar muncul di sini.';

  @override
  String get chatEmptyTitle => 'Belum ada percakapan';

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
  String get recentQualityFair => 'Cukup';

  @override
  String get recentQualityGood => 'Baik';

  @override
  String get recentQualityPoor => 'Lemah';

  @override
  String get recentQualityReasonJitter => 'Koneksi tidak stabil';

  @override
  String get recentQualityReasonLatency => 'Jeda tinggi';

  @override
  String get recentQualityReasonNoAudio => 'Audio terputus';

  @override
  String get recentQualityReasonPacketLoss => 'Kehilangan paket';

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
  String get teamQueueNoneWaiting => 'Tidak ada yang menunggu';

  @override
  String teamQueueWaiting(String count) {
    return '$count menunggu';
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
  String get username => 'Nama pengguna';

  @override
  String get voicemailEmptyText => 'Pesan untuk Anda dan kotak suara yang boleh Anda dengar muncul di sini.';

  @override
  String get voicemailEmptyTitle => 'Tidak ada pesan';
}
