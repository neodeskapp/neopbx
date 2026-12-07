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
  String get commonDone => 'Selesai';

  @override
  String get commonLoading => 'Memuat...';

  @override
  String get commonNobodyMatches => 'Tidak ada yang cocok.';

  @override
  String get commonNone => 'Tidak ada';

  @override
  String get commonOff => 'Nonaktif';

  @override
  String get commonOn => 'Aktif';

  @override
  String get commonReadOnlyPage => 'Anda dapat melihat halaman ini, tetapi tidak dapat mengubahnya.';

  @override
  String get commonRefresh => 'Muat ulang';

  @override
  String get commonRetry => 'Coba lagi';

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
  String get errorNetwork => 'Tidak dapat menjangkau server. Periksa koneksi Anda dan coba lagi.';

  @override
  String get errorNoPermission => 'Anda tidak punya izin untuk melakukan ini. Minta bantuan administrator.';

  @override
  String get errorTryAgain => 'Coba lagi';

  @override
  String forwardingAllCallers(String when) {
    return '$when: semua penelepon';
  }

  @override
  String get forwardingAllCallersShort => 'Semua penelepon';

  @override
  String get forwardingBoxUnknown => 'Kotak pesan suara yang tidak dapat kamu lihat';

  @override
  String get forwardingBusyNow => 'Sibuk';

  @override
  String get forwardingCallerPattern => 'Penelepon';

  @override
  String get forwardingCallerPatternHint =>
      'Nomor, ekstensi, anonymous, atau angka dengan * di awal atau akhir. Kosongkan untuk semua penelepon.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Penelepon: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Pilih kotak pesan suara';

  @override
  String get forwardingChooseExtension => 'Pilih ekstensi';

  @override
  String get forwardingColDays => 'Hari';

  @override
  String get forwardingDaysEvery => 'Setiap hari';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from sampai $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Senin sampai Jumat';

  @override
  String get forwardingDaysWeekend => 'Akhir pekan';

  @override
  String get forwardingDid => 'Nomor yang dipanggil';

  @override
  String get forwardingDidHint => 'Hanya panggilan ke nomor ini. Kosongkan untuk semua panggilan.';

  @override
  String forwardingDidLine(String number) {
    return 'Ke $number';
  }

  @override
  String get forwardingDndNote =>
      'Jangan ganggu tidak membuat perangkat mana pun berdering. Panggilan diteruskan sesuai aturan di bawah, atau berakhir.';

  @override
  String get forwardingDuration => 'Berapa lama';

  @override
  String get forwardingDurationHint => 'Setelah itu status kembali ke yang sebelumnya.';

  @override
  String get forwardingDurationNone => 'Sampai saya mengubahnya';

  @override
  String get forwardingExceptionAdd => 'Tambah pengecualian';

  @override
  String get forwardingExceptionAddTitle => 'Tambah pengecualian';

  @override
  String get forwardingExceptionDelete => 'Hapus';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Hapus pengecualian $name? Panggilannya kembali mengikuti aturan status.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Hapus pengecualian';

  @override
  String get forwardingExceptionDeleted => 'Pengecualian dihapus.';

  @override
  String get forwardingExceptionDestination => 'Ke mana panggilan diteruskan';

  @override
  String get forwardingExceptionEdit => 'Edit';

  @override
  String get forwardingExceptionEditTitle => 'Edit pengecualian';

  @override
  String get forwardingExceptionName => 'Nama';

  @override
  String get forwardingExceptionNameHint => 'Agar mudah ditemukan lagi, misalnya Kantor Hamburg.';

  @override
  String get forwardingExceptionSave => 'Simpan pengecualian';

  @override
  String get forwardingExceptionSaved => 'Pengecualian disimpan.';

  @override
  String get forwardingExceptionUnnamed => 'Tanpa nama';

  @override
  String get forwardingExceptionsEmpty => 'Tidak ada pengecualian. Setiap panggilan mengikuti aturan status.';

  @override
  String get forwardingExceptionsNote =>
      'Pengecualian berlaku sebelum aturan status, dengan urutan ini. Yang pertama cocok dengan penelepon, nomor, dan waktu mengambil panggilan.';

  @override
  String get forwardingExceptionsTitle => 'Pengecualian';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: penelepon dari luar';
  }

  @override
  String get forwardingFrom => 'Dari';

  @override
  String get forwardingHoursInvalid => 'Isi kedua waktu, atau tidak sama sekali, dan dua waktu yang berbeda.';

  @override
  String get forwardingHoursNote =>
      'Tanpa hari berarti setiap hari. Tanpa waktu berarti sepanjang hari. Waktu mengikuti zona waktu departemen.';

  @override
  String get forwardingHoursTitle => 'Hari dan jam';

  @override
  String get forwardingIgnoreRingGroups => 'Jangan sertakan saya dalam panggilan grup dering';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: penelepon dari sistem telepon ini';
  }

  @override
  String get forwardingLoadFailed => 'Tidak dapat dimuat.';

  @override
  String get forwardingMessage => 'Pesan';

  @override
  String get forwardingMessageHint => 'Orang lain melihatnya di samping status Anda, misalnya Kembali pukul 14.00.';

  @override
  String get forwardingMobileConfirm => 'Terima panggilan di ponsel dengan tombol 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Ponsel mendengar nada dan menerima panggilan dengan 1. Jika kotak suara ponsel yang menjawab, panggilan dihitung tidak dijawab.';

  @override
  String get forwardingMobileNumber => 'Nomor ponsel';

  @override
  String get forwardingMobileNumberHint =>
      'Nomor yang dihubungi Ponsel saya. Panggilan keluar seperti panggilan yang Anda buat, dengan pembatasan panggilan Anda.';

  @override
  String get forwardingMobileTitle => 'Ponsel saya';

  @override
  String get forwardingMultipleCalls => 'Terima panggilan lain saat sedang menelepon';

  @override
  String get forwardingMultipleCallsHint => 'Mati: selama Anda menelepon, panggilan baru mengikuti aturan sibuk.';

  @override
  String get forwardingNameCustom1 => 'Nama status sendiri yang pertama';

  @override
  String get forwardingNameCustom2 => 'Nama status sendiri yang kedua';

  @override
  String get forwardingNamesNote => 'Nama Anda untuk dua status sendiri. Kosong memakai nama dari sistem telepon.';

  @override
  String get forwardingNamesTitle => 'Nama status';

  @override
  String get forwardingNoExtension =>
      'Akun Anda tidak punya ekstensi, jadi tidak punya status atau penerusan. Minta satu kepada administrator.';

  @override
  String get forwardingPush => 'Beri tahu aplikasi tentang panggilan masuk';

  @override
  String get forwardingQueues => 'Antrean';

  @override
  String get forwardingQueuesHint => 'Apa yang dilakukan status ini pada login antrean Anda.';

  @override
  String get forwardingQueuesKeep => 'Biarkan seperti apa adanya';

  @override
  String get forwardingQueuesLogIn => 'Masuk ke antrean saya';

  @override
  String get forwardingQueuesLogOut => 'Keluar dari antrean saya';

  @override
  String get forwardingRingDevices => 'Bunyikan perangkat saya';

  @override
  String get forwardingRingDevicesHint => 'Jika mati, setiap panggilan langsung ke aturan tidak dijawab.';

  @override
  String get forwardingRingMobile => 'Bunyikan ponsel saya pada saat yang sama';

  @override
  String get forwardingRingMobileHint => 'Perlu nomor ponsel di bawah.';

  @override
  String get forwardingRingSeconds => 'Waktu dering dalam detik';

  @override
  String get forwardingRingSecondsHint =>
      'Berapa lama perangkat berdering sebelum panggilan dihitung tidak dijawab. 0 memakai waktu dering ekstensi.';

  @override
  String get forwardingRingSecondsInvalid => 'Waktu dering adalah 0 atau 5 sampai 600 detik.';

  @override
  String get forwardingRulesNote =>
      'Pilih status, lalu tentukan ke mana panggilannya diteruskan. Penelepon dari sistem telepon ini dan dari luar bisa diteruskan ke tempat berbeda.';

  @override
  String get forwardingRulesTitle => 'Penerusan menurut status';

  @override
  String get forwardingSameForAll => 'Sama untuk semua penelepon';

  @override
  String get forwardingSave => 'Simpan penerusan';

  @override
  String get forwardingSaveFailed => 'Penerusan tidak dapat disimpan.';

  @override
  String get forwardingSaved => 'Penerusan disimpan.';

  @override
  String get forwardingSendTo => 'Kirim panggilan ke';

  @override
  String get forwardingStatusCustom1 => 'Makan siang';

  @override
  String get forwardingStatusCustom2 => 'Perjalanan dinas';

  @override
  String get forwardingTargetBusy => 'Nada sibuk';

  @override
  String get forwardingTargetExtension => 'Ekstensi lain';

  @override
  String get forwardingTargetExternal => 'Nomor luar';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Salah satu aturan $status belum punya ekstensi atau nomor.';
  }

  @override
  String get forwardingTargetMissing => 'Pilih ekstensi atau isi nomor.';

  @override
  String get forwardingTargetMyMobile => 'Ponsel saya';

  @override
  String get forwardingTargetNone => 'Tidak ke mana pun, akhiri panggilan';

  @override
  String get forwardingTargetVoicemail => 'Pesan suara';

  @override
  String get forwardingTo => 'Sampai';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Sampai $at, lalu $status';
  }

  @override
  String get forwardingWhenBusy => 'Saat sibuk';

  @override
  String get forwardingWhenBusyHint => 'Saat Anda tidak menerima panggilan lagi atau menolak satu panggilan.';

  @override
  String get forwardingWhenNoAnswer => 'Saat tidak ada yang menjawab';

  @override
  String get forwardingWhenNoAnswerHint =>
      'Setelah waktu dering, atau langsung jika tidak ada perangkat yang berdering.';

  @override
  String get forwardingWhenUnregistered => 'Saat tidak ada perangkat yang online';

  @override
  String get forwardingWhenUnregisteredHint => 'Saat tidak ada telepon, aplikasi, atau telepon web Anda yang masuk.';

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
  String get sessionsEmpty => 'Tidak ada sesi.';

  @override
  String get sessionsEnd => 'Akhiri';

  @override
  String get sessionsEndFailed => 'Sesi tidak dapat diakhiri.';

  @override
  String sessionsLastSeen(String time) {
    return 'Terakhir aktif: $time';
  }

  @override
  String get sessionsLoadFailed => 'Sesi tidak dapat dimuat.';

  @override
  String get sessionsOwnNote => 'Tempat akun kamu sedang masuk sekarang.';

  @override
  String get sessionsSignOutEverywhere => 'Keluar di mana saja…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Setiap sesi akun kamu berakhir, termasuk yang ini. Setelah itu kamu masuk lagi.';

  @override
  String sessionsStartedAt(String date) {
    return 'Masuk $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Masuk $date dari $ip';
  }

  @override
  String get sessionsTitle => 'Sesi';

  @override
  String get sessionsUnknownDevice => 'Browser tidak dikenal';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get settingsAllowNotifications => 'Izinkan notifikasi';

  @override
  String get settingsAppLock => 'Kunci aplikasi';

  @override
  String get settingsAppLock15m => '15 menit';

  @override
  String get settingsAppLock1m => '1 menit';

  @override
  String get settingsAppLock30m => '30 menit';

  @override
  String get settingsAppLock5m => '5 menit';

  @override
  String get settingsAppLockAfter => 'Kunci setelah';

  @override
  String get settingsAppLockHint =>
      'Mengunci pembukaan aplikasi dengan sidik jari, pengenalan wajah, atau kunci layar ponsel dan menyembunyikan konten di pengalih aplikasi. Panggilan masuk dan notifikasi tetap muncul.';

  @override
  String get settingsAppLockImmediately => 'Segera';

  @override
  String get settingsAppLockUnavailable =>
      'Atur sidik jari, pengenalan wajah, atau kunci layar di pengaturan ponsel terlebih dahulu.';

  @override
  String get settingsAppLockedReason => 'Buka kunci NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX terkunci';

  @override
  String get settingsAppUnlock => 'Buka kunci';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get settingsCallWaiting => 'Panggilan tunggu';

  @override
  String get settingsCallWaitingHint => 'Izinkan panggilan kedua berdering saat Anda sedang menelepon.';

  @override
  String get settingsCalls => 'Panggilan';

  @override
  String get settingsClose => 'Tutup pengaturan';

  @override
  String get settingsDefaultRoute => 'Rute audio default';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Tidak ada perangkat terdaftar.';

  @override
  String get settingsDevicesHeading => 'Perangkat terdaftar';

  @override
  String get settingsDevicesNoPermission =>
      'Hanya administrator yang dapat melihat daftar perangkat di sistem telepon ini.';

  @override
  String get settingsDiagnostics => 'Simpan diagnostik';

  @override
  String get settingsDiagnosticsFailed => 'Tidak dapat menyimpan file diagnostik.';

  @override
  String get settingsDiagnosticsHint => 'Menulis file tanpa token, nomor telepon, atau nama.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostik disimpan ke $path.';
  }

  @override
  String get settingsForwarding => 'Penerusan';

  @override
  String get settingsForwardingTitle => 'Status dan penerusan';

  @override
  String get settingsGallery => 'Galeri komponen';

  @override
  String get settingsInputLevel => 'Level masukan';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsLicences => 'Lisensi';

  @override
  String get settingsLicencesNotices => 'Pemberitahuan pihak ketiga';

  @override
  String get settingsLicencesPackages => 'Paket';

  @override
  String get settingsMoveDown => 'Pindah ke bawah';

  @override
  String get settingsMoveUp => 'Pindah ke atas';

  @override
  String get settingsNoiseDefault => 'Peredam bising secara default';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsNotifyCalls => 'Panggilan masuk';

  @override
  String get settingsNotifyCallsHint => 'Selalu aktif agar Anda tidak melewatkan panggilan.';

  @override
  String get settingsNotifyMessages => 'Pesan';

  @override
  String get settingsNotifyMissed => 'Panggilan tak terjawab';

  @override
  String get settingsNotifyPermissionOff => 'Notifikasi dimatikan di pengaturan ponsel.';

  @override
  String get settingsNotifyVoicemail => 'Pesan suara';

  @override
  String get settingsOpenPhoneSettings => 'Buka pengaturan ponsel';

  @override
  String get settingsPermissionDefault => 'Belum ditanyakan';

  @override
  String get settingsPermissionDenied => 'Diblokir';

  @override
  String get settingsPermissionGranted => 'Diizinkan';

  @override
  String get settingsPhoneCallList => 'Tampilkan panggilan di daftar panggilan ponsel';

  @override
  String get settingsPhoneSystemActive => 'Papan tombol menelepon dari sini';

  @override
  String get settingsPhoneSystemName => 'Nama di ponsel ini';

  @override
  String get settingsPhoneSystemRename => 'Ubah nama';

  @override
  String get settingsPhoneSystemRenameTitle => 'Ubah nama sistem telepon';

  @override
  String get settingsPlayTone => 'Putar nada dering';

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
  String get settingsRingTone => 'Nada dering';

  @override
  String get settingsRingToneSystem => 'Default ponsel';

  @override
  String get settingsRouteBluetooth => 'Bluetooth atau headset';

  @override
  String get settingsRouteEarpiece => 'Ponsel';

  @override
  String get settingsRouteSpeaker => 'Speaker';

  @override
  String get settingsRunSetup => 'Jalankan penyiapan lagi';

  @override
  String get settingsSameAsPhone => 'Sama seperti telepon';

  @override
  String get settingsSecurity => 'Keamanan';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versi tidak tersedia';
  }

  @override
  String get settingsSessionsAndDevices => 'Sesi dan perangkat';

  @override
  String get settingsSessionsThisPhone => 'Ponsel ini';

  @override
  String get settingsSignInAgain => 'Masuk lagi';

  @override
  String get settingsSignOutPhone => 'Keluar dari ponsel ini';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Anda tidak akan menerima panggilan dari $name di ponsel ini hingga masuk kembali.';
  }

  @override
  String get settingsStopTest => 'Berhenti';

  @override
  String get settingsTestMic => 'Uji mikrofon';

  @override
  String get settingsTestSpeaker => 'Putar nada uji';

  @override
  String get settingsTextSize => 'Ukuran teks';

  @override
  String get settingsTextSizeHint => 'Mengikuti pengaturan ukuran teks ponsel.';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsToneBright => 'Cerah';

  @override
  String get settingsToneChord => 'Akor';

  @override
  String get settingsToneClassic => 'Klasik';

  @override
  String get settingsToneSoft => 'Lembut';

  @override
  String settingsVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get settingsVibration => 'Getar';

  @override
  String get setupAudioText => 'Ucapkan sesuatu. Batang bergerak saat mikrofon mendengar Anda.';

  @override
  String get setupAudioTitle => 'Uji audio Anda';

  @override
  String get setupMicAllow => 'Izinkan mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon diizinkan.';

  @override
  String get setupMicText =>
      'NeoPBX memerlukan mikrofon untuk melakukan dan menerima panggilan. Audio hanya dikirim saat panggilan berlangsung.';

  @override
  String get setupNotificationsAllowed => 'Notifikasi diizinkan.';

  @override
  String get setupNotificationsText =>
      'NeoPBX menggunakan notifikasi untuk memberi tahu panggilan masuk, pesan, dan pesan suara.';

  @override
  String get setupPlayTestSound => 'Putar suara uji';

  @override
  String get setupSkip => 'Lewati';

  @override
  String get setupStart => 'Mulai';

  @override
  String setupStep(String current, String total) {
    return 'Langkah $current dari $total';
  }

  @override
  String get setupSystemText =>
      'Panggilan dari papan tombol melalui sistem telepon ini. Anda dapat menambahkan yang lain nanti di Pengaturan.';

  @override
  String get setupSystemTitle => 'Pilih sistem telepon Anda';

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
  String get statusClear => 'Hapus status';

  @override
  String get statusCustomTime => 'Pilih waktu';

  @override
  String get statusDnd => 'Jangan ganggu';

  @override
  String get statusDndDetail => 'Panggilan masuk ke pesan suara';

  @override
  String get statusDuration1h => '1 jam';

  @override
  String get statusDuration2h => '2 jam';

  @override
  String get statusDuration30m => '30 menit';

  @override
  String get statusDuration4h => '4 jam';

  @override
  String get statusDuration8h => '8 jam';

  @override
  String get statusNoRingDetail => 'Panggilan tidak berdering di perangkat Anda';

  @override
  String get statusRevertTo => 'Lalu kembali ke';

  @override
  String get statusSave => 'Simpan';

  @override
  String get statusTitle => 'Status Anda';

  @override
  String statusUntilShort(String time) {
    return 'hingga $time';
  }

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
