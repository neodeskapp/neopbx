// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get addAddress => 'Adresă';

  @override
  String get addChecking => 'Se verifică adresa';

  @override
  String get addErrorCertificate => 'Certificatul acestei adrese nu este valid, așa că aplicația nu se conectează.';

  @override
  String get addErrorEmpty => 'Scrie mai întâi adresa.';

  @override
  String get addErrorHttp => 'Aplicația se conectează doar prin https.';

  @override
  String get addErrorInvalid => 'Aceasta nu este o adresă. Scrie-o ca pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adresa nu poate fi accesată. Verifică adresa și conexiunea.';

  @override
  String get addErrorNotNeopbx => 'Niciun NeoPBX nu răspunde la această adresă.';

  @override
  String get addText => 'Scrie adresa centralei tale telefonice. Administratorul ți-o poate spune.';

  @override
  String get answer => 'Răspunde';

  @override
  String get askFirst => 'Întreabă întâi';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Înapoi la apel';

  @override
  String get barSettings => 'Setări';

  @override
  String barSystem(String name) {
    return 'Centrală telefonică: $name. Schimbă';
  }

  @override
  String get call => 'Sună';

  @override
  String get callAddNow => 'Adaugă la apel';

  @override
  String get callAddPerson => 'Adaugă o persoană';

  @override
  String get callAddTitle => 'Adaugă o persoană la apel';

  @override
  String callCalledYou(String number) {
    return 'Te-a sunat de la $number';
  }

  @override
  String get callControls => 'Comenzile apelului';

  @override
  String get callFindColleague => 'Caută un coleg';

  @override
  String get callGood => 'Conexiune bună';

  @override
  String get callHangUp => 'Închide';

  @override
  String callHeldRow(String name) {
    return '$name, în așteptare. Treci la acest apel';
  }

  @override
  String get callHereNow => 'Acest apel este acum aici';

  @override
  String get callHoldAnswer => 'Pune în așteptare și răspunde';

  @override
  String callIncomingFrom(String name) {
    return 'Apel de intrare de la $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Intrare pe $line';
  }

  @override
  String get callJoin => 'Unește';

  @override
  String get callMicOpen => 'Deschide setările telefonului';

  @override
  String get callMicText =>
      'NeoPBX are nevoie de microfon ca să facă și să primească apeluri. Activează Microfon pentru NeoPBX în setările telefonului, apoi revino.';

  @override
  String get callMicTitle => 'Permite microfonul';

  @override
  String get callMove => 'Mută acest apel';

  @override
  String get callMoveBack => 'Mută înapoi pe acest telefon';

  @override
  String get callMoveCall => 'Mută apelul';

  @override
  String get callNoise => 'Reducerea zgomotului';

  @override
  String callNowOn(String device) {
    return 'Acum pe $device';
  }

  @override
  String callOnHold(String time) {
    return 'În așteptare $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Pe $line de la $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Se reconectează, $seconds s';
  }

  @override
  String get callReply => 'Răspunde cu un mesaj';

  @override
  String get callReplyBusy => 'Sunt în alt apel. Te rog lasă un mesaj.';

  @override
  String get callReplyChat => 'Îmi poți trimite un mesaj pe chat?';

  @override
  String get callReplyLater => 'Te sun înapoi în câteva minute.';

  @override
  String get callReplyOwn => 'Sau scrie propriul mesaj';

  @override
  String get callReplySend => 'Trimite și respinge';

  @override
  String callReplyTitle(String name) {
    return 'Răspunde lui $name';
  }

  @override
  String get callResume => 'Reia';

  @override
  String get callSecondCall => 'Al doilea apel';

  @override
  String get callSendNow => 'Transferă acum';

  @override
  String get callSendVoicemail => 'Trimite la mesageria vocală';

  @override
  String get callSwap => 'Comută';

  @override
  String get callTonesSent => 'Tonuri trimise';

  @override
  String get callTransfer => 'Transferă';

  @override
  String callTransferTitle(String name) {
    return 'Transferă pe $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Conexiune slabă';

  @override
  String get callWeakNote => 'Conexiune slabă: rețeaua ta pierde sunet';

  @override
  String callWith(String name) {
    return 'Apel cu $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Ai sunat la $number';
  }

  @override
  String get cancel => 'Anulează';

  @override
  String get chatEmptyText => 'Chaturile cu colegii și mesajele din afară apar aici.';

  @override
  String get chatEmptyTitle => 'Încă nu sunt conversații';

  @override
  String get close => 'Închide';

  @override
  String get commonBack => 'Înapoi';

  @override
  String get commonContinue => 'Continuă';

  @override
  String get commonCopied => 'Copiat în clipboard';

  @override
  String get commonDone => 'Gata';

  @override
  String get commonNobodyMatches => 'Nu se potrivește nimeni.';

  @override
  String get commonRefresh => 'Reîmprospătează';

  @override
  String get commonRetry => 'Încercați din nou';

  @override
  String get commonToday => 'Azi';

  @override
  String get commonYesterday => 'Ieri';

  @override
  String get decline => 'Respinge';

  @override
  String dialCallAgain(String name, String number) {
    return 'Sună din nou pe $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Sună pe $name';
  }

  @override
  String get dialErase => 'Șterge ultimul caracter';

  @override
  String dialExtension(String number) {
    return 'Interior $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Sună, completează $name';
  }

  @override
  String get dialHash => 'Diez';

  @override
  String get dialNothingTyped => 'Nimic scris';

  @override
  String get dialPad => 'Tastatură de formare';

  @override
  String get dialPlaceholder => 'Scrie un nume sau un număr';

  @override
  String get dialPlus => 'Adaugă semnul plus';

  @override
  String get dialStar => 'Stea';

  @override
  String get hold => 'Așteptare';

  @override
  String get keypad => 'Tastatură';

  @override
  String get microphone => 'Microfon';

  @override
  String get mute => 'Fără sunet';

  @override
  String get password => 'Parolă';

  @override
  String get queuesActionFailed => 'Nu a funcționat. Încearcă din nou.';

  @override
  String get queuesEndBreak => 'Încheie pauza';

  @override
  String get queuesLogInAll => 'Conectează peste tot';

  @override
  String get queuesLogOutAll => 'Deconectează peste tot';

  @override
  String get queuesLoggedIn => 'Conectat';

  @override
  String queuesLoggedInTo(String name) {
    return 'Conectat la $name';
  }

  @override
  String get queuesMineFailed => 'Cozile tale nu au putut fi încărcate.';

  @override
  String get queuesOnBreakSince => 'În pauză din';

  @override
  String get queuesStateAvailable => 'Liber';

  @override
  String get queuesStateBusy => 'În apel';

  @override
  String get queuesStateLoggedOut => 'Deconectat';

  @override
  String get queuesStateOnBreak => 'În pauză';

  @override
  String get queuesStateRinging => 'Sună';

  @override
  String get queuesStateWrapUp => 'Post-apel';

  @override
  String get queuesTakeBreak => 'Ia o pauză';

  @override
  String get queuesTitle => 'Cozile mele';

  @override
  String get recentAddContact => 'Adaugă la contacte';

  @override
  String get recentAll => 'Toate';

  @override
  String get recentCallBack => 'Sună înapoi';

  @override
  String get recentContactsDenied => 'Permite accesul la contacte în setările telefonului pentru a salva acest număr.';

  @override
  String get recentCopyNumber => 'Copiază numărul';

  @override
  String get recentDetailFailed => 'Detaliile apelului nu au putut fi încărcate.';

  @override
  String get recentEarpiece => 'Cască';

  @override
  String get recentElsewhere => 'Preluat de altcineva';

  @override
  String get recentEmptyIncoming => 'Niciun apel primit.';

  @override
  String get recentEmptyMissed => 'Niciun apel pierdut.';

  @override
  String get recentEmptyOutgoing => 'Niciun apel efectuat.';

  @override
  String get recentEmptyText =>
      'Apelurile pe care le faci și le primești pe oricare dintre dispozitivele tale apar aici.';

  @override
  String get recentEmptyTitle => 'Încă nu sunt apeluri';

  @override
  String get recentFactCall => 'Apel';

  @override
  String get recentFactDevice => 'Dispozitiv';

  @override
  String get recentFactLength => 'Durată';

  @override
  String get recentFactLine => 'Linie';

  @override
  String get recentFactQuality => 'Calitate';

  @override
  String get recentFactQueue => 'Coadă';

  @override
  String get recentFactWhen => 'Când';

  @override
  String get recentHiddenNumber => 'Număr ascuns';

  @override
  String get recentIncoming => 'Primit';

  @override
  String recentKindIncoming(String number) {
    return 'Primit, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Primit pe $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Pierdut, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Efectuat, $number';
  }

  @override
  String get recentLoadFailed => 'Apelurile nu au putut fi încărcate.';

  @override
  String get recentLoadMore => 'Încarcă mai multe';

  @override
  String get recentMissed => 'Pierdut';

  @override
  String get recentNoExtension => 'Contul tău nu are încă o extensie.';

  @override
  String get recentOpenDialPad => 'Deschide tastatura';

  @override
  String get recentOutgoing => 'Efectuat';

  @override
  String get recentPause => 'Pauză';

  @override
  String get recentPlay => 'Redă';

  @override
  String get recentPlayerFailed => 'Sunetul nu a putut fi redat.';

  @override
  String get recentPosition => 'Poziție';

  @override
  String get recentQualityFair => 'Acceptabilă';

  @override
  String get recentQualityGood => 'Bună';

  @override
  String get recentQualityPoor => 'Slabă';

  @override
  String get recentQualityReasonJitter => 'Conexiune instabilă';

  @override
  String get recentQualityReasonLatency => 'Întârziere mare';

  @override
  String get recentQualityReasonNoAudio => 'Sunet pierdut';

  @override
  String get recentQualityReasonPacketLoss => 'Pierdere de pachete';

  @override
  String get recentRecordingForbidden => 'Nu poți asculta înregistrări pe acest server.';

  @override
  String get recentRecordingProcessing => 'Înregistrarea este în curs de pregătire.';

  @override
  String get recentRecordingTitle => 'Înregistrare';

  @override
  String get recentSavedContact => 'Salvat în contacte';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Vorbitor $channel';
  }

  @override
  String get recentSummaryTitle => 'Rezumat';

  @override
  String get recentTranscribe => 'Transcrie';

  @override
  String get recentTranscriptLoadFailed => 'Transcrierea nu a putut fi încărcată.';

  @override
  String get recentTranscriptNone => 'Nu există transcriere.';

  @override
  String get recentTranscriptPending => 'Transcrierea se face acum.';

  @override
  String get recentTranscriptSilent => 'Nimeni nu a vorbit.';

  @override
  String get recentTranscriptTitle => 'Transcriere';

  @override
  String get record => 'Înregistrează';

  @override
  String get recoveryCode => 'Cod de recuperare';

  @override
  String get settingsAbout => 'Despre';

  @override
  String get settingsAppearance => 'Aspect';

  @override
  String get settingsClose => 'Închide setările';

  @override
  String get settingsGallery => 'Galeria de componente';

  @override
  String get settingsLanguage => 'Limbă';

  @override
  String get settingsLicences => 'Licențe';

  @override
  String get settingsRemove => 'Elimină de pe acest telefon';

  @override
  String get settingsRemoveText =>
      'Aplicația se deconectează și uită această centrală. O poți adăuga din nou mai târziu.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Elimini $name?';
  }

  @override
  String get settingsSameAsPhone => 'La fel ca telefonul';

  @override
  String get settingsSignInAgain => 'Conectează-te din nou';

  @override
  String get settingsTitle => 'Setări';

  @override
  String settingsVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String get signIn => 'Conectare';

  @override
  String get signInCode => 'Cod';

  @override
  String get signInCodeText =>
      'Deschide aplicația de autentificare și introdu cele șase cifre pe care le arată pentru această centrală.';

  @override
  String get signInCodeTitle => 'Introdu codul';

  @override
  String get signInErrorUnknown => 'Ceva nu a mers. Încearcă din nou.';

  @override
  String get signInMustEnrol =>
      'Centrala ta cere mai întâi un al doilea factor. Configurează-l în consola web, apoi conectează-te aici.';

  @override
  String get signInOtherAddress => 'Folosește altă adresă';

  @override
  String signInProvider(String name) {
    return 'Conectează-te cu $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Conectarea prin $name nu s-a încheiat.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Această centrală nu poate încă conecta aplicația prin $name. Conectează-te cu parola sau întreabă administratorul.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Conectează-te la $name';
  }

  @override
  String get signInUseAppCode => 'Folosește codul din aplicație';

  @override
  String get signInUseRecovery => 'Folosește un cod de recuperare';

  @override
  String get signOut => 'Deconectare';

  @override
  String get speaker => 'Difuzor';

  @override
  String get statusAvailable => 'Disponibil';

  @override
  String get statusAvailableDetail => 'Apelurile sună pe toate dispozitivele tale';

  @override
  String get statusAway => 'Plecat';

  @override
  String get statusAwayDetail => 'Apelurile încă sună, echipa vede că ești plecat';

  @override
  String statusChange(String status) {
    return 'Starea ta: $status. Schimbă starea';
  }

  @override
  String get statusDnd => 'Nu deranja';

  @override
  String get statusDndDetail => 'Apelurile merg la mesageria vocală';

  @override
  String get statusTitle => 'Starea ta';

  @override
  String get systemsAdd => 'Adaugă o centrală telefonică';

  @override
  String systemsDetail(String name, String number) {
    return '$name, interior $number';
  }

  @override
  String get systemsHeading => 'Centrale telefonice';

  @override
  String get systemsSignedOut => 'Deconectat';

  @override
  String get systemsTitle => 'Centrală telefonică';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recente';

  @override
  String tabsRecentCount(String count) {
    return 'Recente ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Recente, $count pierdute';
  }

  @override
  String get tabsTeam => 'Echipă';

  @override
  String get tabsVoicemail => 'Mesagerie vocală';

  @override
  String get teamAllDepartments => 'Toate departamentele';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Departament';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, extensia $number';
  }

  @override
  String get teamEmptyText => 'Colegii tăi și starea lor apar aici.';

  @override
  String get teamEmptyTitle => 'Niciun coleg de afișat';

  @override
  String get teamEveryone => 'Toți';

  @override
  String teamExtensionLine(String number) {
    return 'Extensia $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Favoritul nu a putut fi salvat. Încearcă din nou.';

  @override
  String get teamFavourites => 'Favorite';

  @override
  String get teamFavouritesOnly => 'Arată doar favoritele';

  @override
  String get teamLoadFailed => 'Colegii nu au putut fi încărcați.';

  @override
  String get teamNobodyMatches => 'Nimeni din echipă nu se potrivește.';

  @override
  String get teamNumbers => 'Numere';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'În apel';

  @override
  String get teamPresenceOnHold => 'În așteptare';

  @override
  String get teamPresenceRinging => 'Sună';

  @override
  String get teamQueueBreak => 'În pauză';

  @override
  String get teamQueueNoneWaiting => 'Nimeni nu așteaptă';

  @override
  String teamQueueWaiting(String count) {
    return '$count în așteptare';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active din $total active';
  }

  @override
  String get teamSearch => 'Caută în echipă';

  @override
  String get teamStatusCustom1 => 'Prânz';

  @override
  String get teamStatusCustom2 => 'Deplasare';

  @override
  String get teamStatusNote => 'Stare';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get themeLight => 'Luminos';

  @override
  String get username => 'Nume de utilizator';

  @override
  String get voicemailEmptyText => 'Mesajele pentru tine și căsuțele pe care le poți asculta apar aici.';

  @override
  String get voicemailEmptyTitle => 'Niciun mesaj';
}
