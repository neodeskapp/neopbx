// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Vérification de l’adresse';

  @override
  String get addErrorCertificate =>
      'Le certificat de cette adresse n’est pas valide, l’application ne se connecte donc pas.';

  @override
  String get addErrorEmpty => 'Saisissez d’abord l’adresse.';

  @override
  String get addErrorHttp => 'L’application se connecte uniquement en https.';

  @override
  String get addErrorInvalid => 'Ce n’est pas une adresse. Saisissez-la comme pbx.example.com.';

  @override
  String get addErrorNetwork => 'L’adresse est injoignable. Vérifiez-la ainsi que la connexion.';

  @override
  String get addErrorNotNeopbx => 'Aucun NeoPBX ne répond à cette adresse.';

  @override
  String get addText => 'Saisissez l’adresse de votre standard téléphonique. Votre administrateur peut vous la donner.';

  @override
  String get answer => 'Répondre';

  @override
  String get askFirst => 'Demander d\'abord';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Retour à l\'appel';

  @override
  String get barSettings => 'Paramètres';

  @override
  String barSystem(String name) {
    return 'Standard téléphonique : $name. Changer';
  }

  @override
  String get call => 'Appeler';

  @override
  String get callAddNow => 'Ajouter à l’appel';

  @override
  String get callAddPerson => 'Ajouter une personne';

  @override
  String get callAddTitle => 'Ajouter une personne à l’appel';

  @override
  String callCalledYou(String number) {
    return 'Vous a appelé depuis $number';
  }

  @override
  String get callControls => 'Commandes de l\'appel';

  @override
  String get callFindColleague => 'Chercher un collègue';

  @override
  String get callGood => 'Bonne connexion';

  @override
  String get callHangUp => 'Raccrocher';

  @override
  String callHeldRow(String name) {
    return '$name, en attente. Passer à cet appel';
  }

  @override
  String get callHereNow => 'Cet appel est ici maintenant';

  @override
  String get callHoldAnswer => 'Mettre en attente et répondre';

  @override
  String callIncomingFrom(String name) {
    return 'Appel entrant de $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Entrant sur $line';
  }

  @override
  String get callJoin => 'Réunir';

  @override
  String get callMicOpen => 'Ouvrir les réglages du téléphone';

  @override
  String get callMicText =>
      'NeoPBX a besoin du microphone pour passer et recevoir des appels. Activez Microphone pour NeoPBX dans les réglages du téléphone, puis revenez.';

  @override
  String get callMicTitle => 'Autoriser le microphone';

  @override
  String get callMove => 'Déplacer cet appel';

  @override
  String get callMoveBack => 'Ramener sur ce téléphone';

  @override
  String get callMoveCall => 'Déplacer l’appel';

  @override
  String get callNoise => 'Réduction du bruit';

  @override
  String callNowOn(String device) {
    return 'Maintenant sur $device';
  }

  @override
  String callOnHold(String time) {
    return 'En attente $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Sur $line depuis $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Reconnexion, $seconds s';
  }

  @override
  String get callReply => 'Répondre par un message';

  @override
  String get callReplyBusy => 'Je suis sur un autre appel. Merci de laisser un message.';

  @override
  String get callReplyChat => 'Pouvez-vous m’envoyer un message de chat ?';

  @override
  String get callReplyLater => 'Je vous rappelle dans quelques minutes.';

  @override
  String get callReplyOwn => 'Ou écrivez votre propre message';

  @override
  String get callReplySend => 'Envoyer et refuser';

  @override
  String callReplyTitle(String name) {
    return 'Répondre à $name';
  }

  @override
  String get callResume => 'Reprendre';

  @override
  String get callSecondCall => 'Deuxième appel';

  @override
  String get callSendNow => 'Transférer maintenant';

  @override
  String get callSendVoicemail => 'Vers la messagerie vocale';

  @override
  String get callSwap => 'Basculer';

  @override
  String get callTonesSent => 'Tonalités envoyées';

  @override
  String get callTransfer => 'Transférer';

  @override
  String callTransferTitle(String name) {
    return 'Transférer $name';
  }

  @override
  String get callVideo => 'Vidéo';

  @override
  String get callWeak => 'Connexion faible';

  @override
  String get callWeakNote => 'Connexion faible : votre réseau perd du son';

  @override
  String callWith(String name) {
    return 'Appel avec $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Vous avez appelé $number';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get chatEmptyText => 'Les chats avec vos collègues et les messages de l’extérieur apparaissent ici.';

  @override
  String get chatEmptyTitle => 'Pas encore de conversations';

  @override
  String get close => 'Fermer';

  @override
  String get commonBack => 'Retour';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonNobodyMatches => 'Personne ne correspond.';

  @override
  String get decline => 'Refuser';

  @override
  String get deleteLabel => 'Supprimer';

  @override
  String dialCallAgain(String name, String number) {
    return 'Rappeler $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Appeler $name';
  }

  @override
  String get dialErase => 'Effacer le dernier caractère';

  @override
  String dialExtension(String number) {
    return 'Poste $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Appeler, remplit $name';
  }

  @override
  String get dialHash => 'Dièse';

  @override
  String get dialNothingTyped => 'Rien de saisi';

  @override
  String get dialPad => 'Clavier de numérotation';

  @override
  String get dialPlaceholder => 'Saisissez un nom ou un numéro';

  @override
  String get dialPlus => 'Ajouter un signe plus';

  @override
  String get dialStar => 'Étoile';

  @override
  String get hold => 'Attente';

  @override
  String get keypad => 'Clavier';

  @override
  String get microphone => 'Microphone';

  @override
  String get mute => 'Muet';

  @override
  String get password => 'Mot de passe';

  @override
  String get readOnlyPage => 'Vous pouvez consulter cette page, mais pas la modifier.';

  @override
  String get recentEmptyText => 'Les appels que vous passez et recevez sur vos appareils apparaissent ici.';

  @override
  String get recentEmptyTitle => 'Pas encore d’appels';

  @override
  String get recentOpenDialPad => 'Ouvrir le clavier';

  @override
  String get record => 'Enregistrer';

  @override
  String get recoveryCode => 'Code de récupération';

  @override
  String get refresh => 'Actualiser';

  @override
  String get retry => 'Réessayer';

  @override
  String get save => 'Enregistrer';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsClose => 'Fermer les paramètres';

  @override
  String get settingsGallery => 'Galerie de composants';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsRemove => 'Retirer de ce téléphone';

  @override
  String get settingsRemoveText =>
      'L’application se déconnecte et oublie ce standard. Vous pourrez l’ajouter de nouveau plus tard.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get settingsSameAsPhone => 'Comme le téléphone';

  @override
  String get settingsSignInAgain => 'Se reconnecter';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Se connecter';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText =>
      'Ouvrez votre application d’authentification et saisissez les six chiffres qu’elle affiche pour ce standard.';

  @override
  String get signInCodeTitle => 'Saisissez le code';

  @override
  String get signInErrorUnknown => 'Une erreur s’est produite. Réessayez.';

  @override
  String get signInMustEnrol =>
      'Votre standard demande d’abord un second facteur. Configurez-le dans la console web, puis connectez-vous ici.';

  @override
  String get signInOtherAddress => 'Utiliser une autre adresse';

  @override
  String signInProvider(String name) {
    return 'Se connecter avec $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'La connexion via $name n’est pas allée au bout.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Ce standard ne peut pas encore connecter l’application via $name. Connectez-vous avec votre mot de passe ou demandez à votre administrateur.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Se connecter à $name';
  }

  @override
  String get signInUseAppCode => 'Utiliser le code de l’application';

  @override
  String get signInUseRecovery => 'Utiliser un code de récupération';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get speaker => 'Haut-parleur';

  @override
  String get speechMakeTranscript => 'Transcrire';

  @override
  String get speechMakeTranscriptAgain => 'Transcrire à nouveau';

  @override
  String get speechSummaryPending => 'Le résumé est en cours de rédaction.';

  @override
  String get speechSummaryTitle => 'Résumé';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Pas de transcription : $reason';
  }

  @override
  String get speechTranscriptPending => 'La transcription est en cours.';

  @override
  String get speechTranscriptSilent => 'Personne n\'y a parlé.';

  @override
  String get speechTranscriptTitle => 'Transcription';

  @override
  String get statusActive => 'Actif';

  @override
  String get statusAvailable => 'Disponible';

  @override
  String get statusAvailableDetail => 'Les appels sonnent sur tous vos appareils';

  @override
  String get statusAway => 'Absent';

  @override
  String get statusAwayDetail => 'Les appels sonnent toujours, l’équipe voit que vous êtes absent';

  @override
  String statusChange(String status) {
    return 'Votre statut : $status. Changer de statut';
  }

  @override
  String get statusDnd => 'Ne pas déranger';

  @override
  String get statusDndDetail => 'Les appels vont sur la messagerie vocale';

  @override
  String get statusTitle => 'Votre statut';

  @override
  String get stop => 'Arrêter';

  @override
  String get systemsAdd => 'Ajouter un standard téléphonique';

  @override
  String systemsDetail(String name, String number) {
    return '$name, poste $number';
  }

  @override
  String get systemsHeading => 'Standards téléphoniques';

  @override
  String get systemsSignedOut => 'Déconnecté';

  @override
  String get systemsTitle => 'Standard téléphonique';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Récents';

  @override
  String get tabsTeam => 'Équipe';

  @override
  String get tabsVoicemail => 'Messagerie vocale';

  @override
  String get teamEmptyText => 'Vos collègues et leur statut apparaissent ici.';

  @override
  String get teamEmptyTitle => 'Aucun collègue à afficher';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get undo => 'Annuler';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get voicemailAccessDenied => 'Vous ne pouvez pas consulter ou modifier cette messagerie.';

  @override
  String get voicemailActionFailed => 'Cela n\'a pas fonctionné. Réessaie.';

  @override
  String get voicemailActiveGreeting => 'Annonce active';

  @override
  String get voicemailAudioFailed => 'Impossible de lire l’enregistrement. Réessayez.';

  @override
  String get voicemailAudioOutput => 'Sortie audio';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Sortie audio : $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Désactivée : les appelants ne peuvent pas laisser de message';

  @override
  String get voicemailBoxPicker => 'Messagerie';

  @override
  String get voicemailCallBack => 'Rappeler';

  @override
  String get voicemailChatUnavailable => 'Impossible d’ouvrir la discussion avec ce collègue.';

  @override
  String get voicemailColCaller => 'Appelant';

  @override
  String get voicemailColLength => 'Durée';

  @override
  String get voicemailColReceived => 'Reçu';

  @override
  String get voicemailDelete => 'Supprimer le message';

  @override
  String get voicemailDeletedDone => 'Le message a été supprimé.';

  @override
  String get voicemailDeliveryAttach => 'Un e-mail avec l\'enregistrement';

  @override
  String get voicemailDeliveryAttachDelete => 'Un e-mail avec l\'enregistrement, puis suppression';

  @override
  String get voicemailDeliveryNone => 'Pas d\'e-mail';

  @override
  String get voicemailDeliveryNotify => 'Un e-mail avec un lien';

  @override
  String get voicemailEarpiece => 'Écouteur';

  @override
  String get voicemailEmptyFiltered => 'Aucun message ne correspond au filtre.';

  @override
  String get voicemailEmptyText =>
      'Les messages pour vous et les boîtes vocales que vous pouvez écouter apparaissent ici.';

  @override
  String get voicemailEmptyTitle => 'Aucun message';

  @override
  String get voicemailFilterAll => 'Tous';

  @override
  String get voicemailFilterHeard => 'Écoutés';

  @override
  String get voicemailFilterNew => 'Nouveaux';

  @override
  String get voicemailForward => 'Transférer';

  @override
  String get voicemailForwardHint => 'La messagerie reçoit une copie ; celle-ci garde le message.';

  @override
  String get voicemailForwardPick => 'Choisis une messagerie';

  @override
  String get voicemailForwardTitle => 'Transférer le message';

  @override
  String voicemailForwardedDone(String box) {
    return 'Une copie a été envoyée à $box.';
  }

  @override
  String get voicemailGreetingBusy => 'En communication';

  @override
  String get voicemailGreetingBusyHint => 'Diffusée pendant que tu es déjà en ligne.';

  @override
  String get voicemailGreetingByPhone => 'Enregistrée par téléphone';

  @override
  String get voicemailGreetingDefault => 'Annonce par défaut';

  @override
  String get voicemailGreetingDelete => 'Supprimer l\'annonce';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Supprimer l\'annonce $greeting ? L\'annonce par défaut sera de nouveau diffusée.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Supprimer cette annonce ?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'L\'annonce $greeting a été supprimée.';
  }

  @override
  String get voicemailGreetingName => 'Ton nom';

  @override
  String get voicemailGreetingNameHint => 'Dit dans l\'annonce par défaut à la place du numéro.';

  @override
  String get voicemailGreetingTemporary => 'Temporaire';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Diffusée à la place des autres tant qu\'elle est activée, par exemple pendant les vacances.';

  @override
  String get voicemailGreetingUnavailable => 'Indisponible';

  @override
  String get voicemailGreetingUnavailableHint =>
      'Diffusée quand personne ne répond ou qu\'aucun téléphone n\'est en ligne.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'L\'annonce $greeting a été enregistrée.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Téléversée';

  @override
  String get voicemailGreetingsFailed => 'Les annonces n\'ont pas pu être chargées.';

  @override
  String get voicemailGreetingsIntro =>
      'Les appelants entendent une annonce avant le bip. Sans annonce personnelle, l\'annonce par défaut est diffusée.';

  @override
  String get voicemailGroupAdmin => 'Messagerie';

  @override
  String get voicemailGroupMenu => 'Menu d\'accès';

  @override
  String get voicemailGroupMenuDesc =>
      'Compose *97 sur un téléphone, ou appelle de l\'extérieur et saisis la messagerie et son code PIN.';

  @override
  String get voicemailGroupTemporary => 'Annonce temporaire';

  @override
  String get voicemailHeadphones => 'Casque';

  @override
  String get voicemailLanguageDe => 'Allemand';

  @override
  String get voicemailLanguageDefault => 'Comme le service';

  @override
  String get voicemailLanguageEn => 'Anglais';

  @override
  String get voicemailListFailed => 'Les messages n\'ont pas pu être chargés.';

  @override
  String get voicemailListen => 'Écouter';

  @override
  String get voicemailLoadFailed => 'Tes messageries n\'ont pas pu être chargées.';

  @override
  String get voicemailLoadMore => 'Afficher plus';

  @override
  String get voicemailLockedUntil => 'Bloquée après des codes PIN erronés jusqu\'à';

  @override
  String get voicemailMailAddressInvalid => 'Saisissez une adresse e-mail valide ou laissez le champ vide.';

  @override
  String get voicemailMarkHeard => 'Marquer comme écouté';

  @override
  String get voicemailMarkNew => 'Marquer comme nouveau';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX a besoin du microphone pour enregistrer une annonce. Activez le microphone pour NeoPBX dans les réglages du téléphone, puis réessayez.';

  @override
  String voicemailNewCount(String count) {
    return '$count nouveaux';
  }

  @override
  String get voicemailNoBox => 'Ton compte n\'a pas de poste, il n\'a donc pas de messagerie.';

  @override
  String get voicemailNoForwardTargets => 'Aucune autre messagerie n’est disponible pour transférer.';

  @override
  String get voicemailPause => 'Pause';

  @override
  String get voicemailPinAgain => 'Le même code PIN encore une fois';

  @override
  String get voicemailPinChange => 'Changer le code PIN…';

  @override
  String get voicemailPinChoose => 'Choisir un code PIN…';

  @override
  String get voicemailPinInvalid => 'Saisissez entre 4 et 12 chiffres.';

  @override
  String get voicemailPinMismatch => 'Les deux codes PIN ne sont pas identiques.';

  @override
  String get voicemailPinNew => 'Nouveau code PIN';

  @override
  String get voicemailPinRules =>
      'Uniquement des chiffres, au moins quatre. Les chiffres répétés, les suites comme 1234 et le numéro du poste sont refusés.';

  @override
  String get voicemailPinSave => 'Enregistrer le code PIN';

  @override
  String get voicemailPinSaved => 'Le code PIN a été enregistré.';

  @override
  String get voicemailPinSetHelp => 'La messagerie a un code PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Sans code PIN, la messagerie ne s\'ouvre que depuis ses propres téléphones.';

  @override
  String get voicemailPlay => 'Lire';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Vitesse de lecture : $speed';
  }

  @override
  String get voicemailRecordAgain => 'Enregistrer à nouveau';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Enregistrer $greeting';
  }

  @override
  String get voicemailRecording => 'Enregistrement';

  @override
  String get voicemailScrubPosition => 'Position dans le message';

  @override
  String get voicemailSelectMessage => 'Sélectionnez un message pour l’écouter et lire sa transcription.';

  @override
  String get voicemailSetDelivery => 'E-mail pour les nouveaux messages';

  @override
  String get voicemailSetDeliveryHelp => 'Envoyé à l\'adresse ci-dessous, sinon à l\'adresse du compte.';

  @override
  String get voicemailSetEnabled => 'Les appelants peuvent laisser des messages';

  @override
  String get voicemailSetEnabledHelp =>
      'Désactivé : personne n\'atteint la messagerie et le voyant de message reste éteint.';

  @override
  String get voicemailSetLanguage => 'Langue des annonces';

  @override
  String get voicemailSetLanguageHelp => 'Ce qu\'entendent les appelants et le menu d\'accès.';

  @override
  String get voicemailSetLocked => 'Blocage';

  @override
  String get voicemailSetMailAddress => 'Adresse e-mail';

  @override
  String get voicemailSetMailAddressHelp => 'Vide : l\'adresse de ton compte.';

  @override
  String get voicemailSetPin => 'Code PIN';

  @override
  String get voicemailSetPlayCallerId => 'Dire qui a appelé avant un message';

  @override
  String get voicemailSetPlayReceivedAt => 'Dire quand un message est arrivé';

  @override
  String get voicemailSetSkipPin => 'Pas de code PIN depuis mes propres téléphones';

  @override
  String get voicemailSetSkipPinHelp => '*97 sur l\'un de tes appareils ouvre la messagerie tout de suite.';

  @override
  String get voicemailSetTakeUnanswered => 'Prendre les appels sans réponse';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Quand aucune règle de renvoi ne prend un appel sans réponse, occupé ou sans téléphone, il arrive ici.';

  @override
  String get voicemailSetTemporary => 'Diffuser l\'annonce temporaire';

  @override
  String get voicemailSetTemporaryHelp => 'Les appelants l\'entendent à la place des autres annonces.';

  @override
  String get voicemailSetTemporaryMissing => 'Enregistre ou téléverse d\'abord une annonce temporaire.';

  @override
  String get voicemailSettingsSaved => 'Paramètres de la messagerie enregistrés.';

  @override
  String get voicemailStateHeard => 'Écouté';

  @override
  String get voicemailStateNew => 'Nouveau';

  @override
  String get voicemailTabGreetings => 'Annonces';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Messagerie vocale, $count nouveaux';
  }

  @override
  String get voicemailTabSettings => 'Paramètres';

  @override
  String get voicemailUnknownCaller => 'Appelant inconnu';

  @override
  String get voicemailUnlock => 'Lever le blocage';

  @override
  String get voicemailUnlocked => 'Le blocage a été levé.';

  @override
  String get yesterday => 'Hier';
}
