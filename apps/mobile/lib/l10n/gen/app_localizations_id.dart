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
  String get addErrorCertificate =>
      'Sertifikat alamat ini tidak valid, jadi aplikasi tidak terhubung.';

  @override
  String get addErrorEmpty => 'Ketik alamatnya dulu.';

  @override
  String get addErrorHttp => 'Aplikasi hanya terhubung melalui https.';

  @override
  String get addErrorInvalid =>
      'Ini bukan alamat. Ketik seperti pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'Alamat tidak dapat dijangkau. Periksa alamat dan koneksinya.';

  @override
  String get addErrorNotNeopbx =>
      'Tidak ada NeoPBX yang menjawab di alamat ini.';

  @override
  String get addText =>
      'Ketik alamat sistem telepon Anda. Administrator Anda dapat memberitahukannya.';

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
  String get callReplyBusy =>
      'Saya sedang dalam panggilan lain. Silakan tinggalkan pesan.';

  @override
  String get callReplyChat => 'Bisakah Anda mengirim pesan obrolan?';

  @override
  String get callReplyLater =>
      'Saya akan menelepon balik dalam beberapa menit.';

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
  String get chatEmptyText =>
      'Obrolan dengan rekan dan pesan dari luar muncul di sini.';

  @override
  String get chatEmptyTitle => 'Belum ada percakapan';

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
  String get recentEmptyText =>
      'Panggilan yang Anda lakukan dan terima di perangkat mana pun muncul di sini.';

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
  String get statusAvailableDetail =>
      'Panggilan berdering di semua perangkat Anda';

  @override
  String get statusAway => 'Tidak di tempat';

  @override
  String get statusAwayDetail =>
      'Panggilan tetap berdering, tim melihat Anda sedang pergi';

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
  String get voicemailEmptyText =>
      'Pesan untuk Anda dan kotak suara yang boleh Anda dengar muncul di sini.';

  @override
  String get voicemailEmptyTitle => 'Tidak ada pesan';
}
