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
  String get commonCopied => 'Copié dans le presse-papiers';

  @override
  String get commonDone => 'Terminé';

  @override
  String get commonNobodyMatches => 'Personne ne correspond.';

  @override
  String get commonRefresh => 'Actualiser';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonYesterday => 'Hier';

  @override
  String get decline => 'Refuser';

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
  String get queuesActionFailed => 'Cela n\'a pas fonctionné. Réessayez.';

  @override
  String get queuesEndBreak => 'Terminer la pause';

  @override
  String get queuesLogInAll => 'Tout connecter';

  @override
  String get queuesLogOutAll => 'Tout déconnecter';

  @override
  String get queuesLoggedIn => 'Connecté';

  @override
  String queuesLoggedInTo(String name) {
    return 'Connecté à $name';
  }

  @override
  String get queuesMineFailed => 'Vos files n\'ont pas pu être chargées.';

  @override
  String get queuesOnBreakSince => 'En pause depuis';

  @override
  String get queuesStateAvailable => 'Libre';

  @override
  String get queuesStateBusy => 'En communication';

  @override
  String get queuesStateLoggedOut => 'Déconnecté';

  @override
  String get queuesStateOnBreak => 'En pause';

  @override
  String get queuesStateRinging => 'Sonne';

  @override
  String get queuesStateWrapUp => 'Post-traitement';

  @override
  String get queuesTakeBreak => 'Faire une pause';

  @override
  String get queuesTitle => 'Mes files d\'attente';

  @override
  String get recentAddContact => 'Ajouter aux contacts';

  @override
  String get recentAll => 'Tous';

  @override
  String get recentCallBack => 'Rappeler';

  @override
  String get recentContactsDenied =>
      'Autorisez les contacts dans les réglages du téléphone pour enregistrer ce numéro.';

  @override
  String get recentCopyNumber => 'Copier le numéro';

  @override
  String get recentDetailFailed => 'Les détails de l\'appel n\'ont pas pu être chargés.';

  @override
  String get recentEarpiece => 'Écouteur';

  @override
  String get recentElsewhere => 'Pris par quelqu\'un d\'autre';

  @override
  String get recentEmptyIncoming => 'Aucun appel entrant.';

  @override
  String get recentEmptyMissed => 'Aucun appel manqué.';

  @override
  String get recentEmptyOutgoing => 'Aucun appel sortant.';

  @override
  String get recentEmptyText => 'Les appels que vous passez et recevez sur vos appareils apparaissent ici.';

  @override
  String get recentEmptyTitle => 'Pas encore d’appels';

  @override
  String get recentFactCall => 'Appel';

  @override
  String get recentFactDevice => 'Appareil';

  @override
  String get recentFactLength => 'Durée';

  @override
  String get recentFactLine => 'Ligne';

  @override
  String get recentFactQuality => 'Qualité';

  @override
  String get recentFactQueue => 'File d\'attente';

  @override
  String get recentFactWhen => 'Quand';

  @override
  String get recentHiddenNumber => 'Numéro masqué';

  @override
  String get recentIncoming => 'Entrant';

  @override
  String recentKindIncoming(String number) {
    return 'Entrant, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Entrant sur $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Manqué, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Sortant, $number';
  }

  @override
  String get recentLoadFailed => 'Les appels n\'ont pas pu être chargés.';

  @override
  String get recentLoadMore => 'Charger plus';

  @override
  String get recentMissed => 'Manqué';

  @override
  String get recentNoExtension => 'Votre compte n\'a pas encore de poste.';

  @override
  String get recentOpenDialPad => 'Ouvrir le clavier';

  @override
  String get recentOutgoing => 'Sortant';

  @override
  String get recentPause => 'Pause';

  @override
  String get recentPlay => 'Lire';

  @override
  String get recentPlayerFailed => 'Le son n\'a pas pu être lu.';

  @override
  String get recentPosition => 'Position';

  @override
  String get recentQualityFair => 'Moyenne';

  @override
  String get recentQualityGood => 'Bonne';

  @override
  String get recentQualityPoor => 'Faible';

  @override
  String get recentQualityReasonJitter => 'Connexion instable';

  @override
  String get recentQualityReasonLatency => 'Latence élevée';

  @override
  String get recentQualityReasonNoAudio => 'Son interrompu';

  @override
  String get recentQualityReasonPacketLoss => 'Perte de paquets';

  @override
  String get recentRecordingForbidden => 'Vous ne pouvez pas écouter les enregistrements sur ce serveur.';

  @override
  String get recentRecordingProcessing => 'L\'enregistrement est en cours de préparation.';

  @override
  String get recentRecordingTitle => 'Enregistrement';

  @override
  String get recentSavedContact => 'Enregistré dans les contacts';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Interlocuteur $channel';
  }

  @override
  String get recentSummaryTitle => 'Résumé';

  @override
  String get recentTranscribe => 'Transcrire';

  @override
  String get recentTranscriptLoadFailed => 'La transcription n\'a pas pu être chargée.';

  @override
  String get recentTranscriptNone => 'Il n\'y a pas de transcription.';

  @override
  String get recentTranscriptPending => 'La transcription est en cours.';

  @override
  String get recentTranscriptSilent => 'Personne n\'y a parlé.';

  @override
  String get recentTranscriptTitle => 'Transcription';

  @override
  String get record => 'Enregistrer';

  @override
  String get recoveryCode => 'Code de récupération';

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
  String tabsRecentCount(String count) {
    return 'Récents ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Récents, $count manqués';
  }

  @override
  String get tabsTeam => 'Équipe';

  @override
  String get tabsVoicemail => 'Messagerie vocale';

  @override
  String get teamAllDepartments => 'Tous les services';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Service';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, poste $number';
  }

  @override
  String get teamEmptyText => 'Vos collègues et leur statut apparaissent ici.';

  @override
  String get teamEmptyTitle => 'Aucun collègue à afficher';

  @override
  String get teamEveryone => 'Tout le monde';

  @override
  String teamExtensionLine(String number) {
    return 'Poste $number';
  }

  @override
  String get teamFavourite => 'Favori';

  @override
  String get teamFavouriteFailed => 'Impossible d\'enregistrer le favori. Réessayez.';

  @override
  String get teamFavourites => 'Favoris';

  @override
  String get teamFavouritesOnly => 'Afficher uniquement les favoris';

  @override
  String get teamLoadFailed => 'Les collègues n\'ont pas pu être chargés.';

  @override
  String get teamNobodyMatches => 'Personne dans l\'équipe ne correspond.';

  @override
  String get teamNumbers => 'Numéros';

  @override
  String get teamPresenceOffline => 'Hors ligne';

  @override
  String get teamPresenceOnCall => 'En ligne';

  @override
  String get teamPresenceOnHold => 'En attente';

  @override
  String get teamPresenceRinging => 'Sonne';

  @override
  String get teamQueueBreak => 'En pause';

  @override
  String get teamQueueNoneWaiting => 'Personne en attente';

  @override
  String teamQueueWaiting(String count) {
    return '$count en attente';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active sur $total actives';
  }

  @override
  String get teamSearch => 'Rechercher dans l\'équipe';

  @override
  String get teamStatusCustom1 => 'Déjeuner';

  @override
  String get teamStatusCustom2 => 'Déplacement';

  @override
  String get teamStatusNote => 'Statut';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get voicemailEmptyText =>
      'Les messages pour vous et les boîtes vocales que vous pouvez écouter apparaissent ici.';

  @override
  String get voicemailEmptyTitle => 'Aucun message';
}
