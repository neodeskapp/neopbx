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
  String get commonLoading => 'Chargement...';

  @override
  String get commonNobodyMatches => 'Personne ne correspond.';

  @override
  String get commonNone => 'Aucun';

  @override
  String get commonOff => 'Désactivé';

  @override
  String get commonOn => 'Activé';

  @override
  String get commonReadOnlyPage => 'Vous pouvez consulter cette page, mais pas la modifier.';

  @override
  String get commonRefresh => 'Actualiser';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get dayFriday => 'Vendredi';

  @override
  String get dayMonday => 'Lundi';

  @override
  String get daySaturday => 'Samedi';

  @override
  String get daySunday => 'Dimanche';

  @override
  String get dayThursday => 'Jeudi';

  @override
  String get dayTuesday => 'Mardi';

  @override
  String get dayWednesday => 'Mercredi';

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
  String get errorNetwork => 'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get errorNoPermission => 'Vous n’avez pas l’autorisation de faire ceci. Demandez à un administrateur.';

  @override
  String get errorTryAgain => 'Réessayer';

  @override
  String forwardingAllCallers(String when) {
    return '$when : tous les appelants';
  }

  @override
  String get forwardingAllCallersShort => 'Tous les appelants';

  @override
  String get forwardingBoxUnknown => 'Une messagerie que tu ne vois pas';

  @override
  String get forwardingBusyNow => 'Occupé';

  @override
  String get forwardingCallerPattern => 'Appelants';

  @override
  String get forwardingCallerPatternHint =>
      'Un numéro, un poste, anonymous, ou des chiffres avec * au début ou à la fin. Vide pour tous les appelants.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Appelants : $pattern';
  }

  @override
  String get forwardingChooseBox => 'Choisir une messagerie';

  @override
  String get forwardingChooseExtension => 'Choisir un poste';

  @override
  String get forwardingColDays => 'Jours';

  @override
  String get forwardingDaysEvery => 'Tous les jours';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, de $from à $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Du lundi au vendredi';

  @override
  String get forwardingDaysWeekend => 'Week-end';

  @override
  String get forwardingDid => 'Numéro appelé';

  @override
  String get forwardingDidHint => 'Seulement les appels vers ce numéro. Vide pour tous les appels.';

  @override
  String forwardingDidLine(String number) {
    return 'Vers $number';
  }

  @override
  String get forwardingDndNote =>
      'Ne pas déranger ne fait sonner aucun appareil. Les appels vont là où les règles ci-dessous l\'indiquent, ou se terminent.';

  @override
  String get forwardingDuration => 'Pendant combien de temps';

  @override
  String get forwardingDurationHint => 'Ensuite, le statut revient au précédent.';

  @override
  String get forwardingDurationNone => 'Jusqu\'à ce que je le change';

  @override
  String get forwardingExceptionAdd => 'Ajouter une exception';

  @override
  String get forwardingExceptionAddTitle => 'Ajouter une exception';

  @override
  String get forwardingExceptionDelete => 'Supprimer';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Supprimer l\'exception $name ? Ses appels suivent à nouveau les règles du statut.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Supprimer l\'exception';

  @override
  String get forwardingExceptionDeleted => 'Exception supprimée.';

  @override
  String get forwardingExceptionDestination => 'Où vont les appels';

  @override
  String get forwardingExceptionEdit => 'Modifier';

  @override
  String get forwardingExceptionEditTitle => 'Modifier l\'exception';

  @override
  String get forwardingExceptionName => 'Nom';

  @override
  String get forwardingExceptionNameHint => 'Pour la retrouver, par exemple Bureau de Hambourg.';

  @override
  String get forwardingExceptionSave => 'Enregistrer l\'exception';

  @override
  String get forwardingExceptionSaved => 'Exception enregistrée.';

  @override
  String get forwardingExceptionUnnamed => 'Sans nom';

  @override
  String get forwardingExceptionsEmpty => 'Aucune exception. Chaque appel suit les règles du statut.';

  @override
  String get forwardingExceptionsNote =>
      'Les exceptions passent avant les règles du statut, dans cet ordre. La première qui correspond à l\'appelant, au numéro et à l\'heure prend l\'appel.';

  @override
  String get forwardingExceptionsTitle => 'Exceptions';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when : appelants externes';
  }

  @override
  String get forwardingFrom => 'De';

  @override
  String get forwardingHoursInvalid => 'Saisissez les deux heures, ou aucune, et deux heures différentes.';

  @override
  String get forwardingHoursNote =>
      'Sans jours, tous les jours comptent. Sans heures, toute la journée compte. Les heures sont dans le fuseau du service.';

  @override
  String get forwardingHoursTitle => 'Jours et heures';

  @override
  String get forwardingIgnoreRingGroups => 'Ne pas me faire sonner pour les groupes d\'appel';

  @override
  String forwardingInternalCallers(String when) {
    return '$when : appelants de ce standard';
  }

  @override
  String get forwardingLoadFailed => 'Le chargement a échoué.';

  @override
  String get forwardingMessage => 'Message';

  @override
  String get forwardingMessageHint => 'Les autres le voient à côté de votre statut, par exemple De retour à 14 h.';

  @override
  String get forwardingMobileConfirm => 'Accepter les appels sur le mobile avec 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Le mobile entend un signal et prend l\'appel avec 1. Un appel pris par la messagerie du mobile compte alors comme sans réponse.';

  @override
  String get forwardingMobileNumber => 'Numéro de mobile';

  @override
  String get forwardingMobileNumberHint =>
      'Le numéro que Mon mobile appelle. L\'appel sort comme un appel que vous passez, avec votre restriction d\'appels.';

  @override
  String get forwardingMobileTitle => 'Mon mobile';

  @override
  String get forwardingMultipleCalls => 'Accepter d\'autres appels pendant une communication';

  @override
  String get forwardingMultipleCallsHint =>
      'Désactivé : pendant une communication, les nouveaux appels suivent la règle d\'occupation.';

  @override
  String get forwardingNameCustom1 => 'Nom du premier statut personnel';

  @override
  String get forwardingNameCustom2 => 'Nom du second statut personnel';

  @override
  String get forwardingNamesNote => 'Vos noms pour les deux statuts personnels. Vide reprend le nom du standard.';

  @override
  String get forwardingNamesTitle => 'Noms des statuts';

  @override
  String get forwardingNoExtension =>
      'Votre compte n\'a pas de poste, donc ni statut ni renvoi. Demandez-en un à un administrateur.';

  @override
  String get forwardingPush => 'Notifier les applications des appels entrants';

  @override
  String get forwardingQueues => 'Files d\'attente';

  @override
  String get forwardingQueuesHint => 'Ce que ce statut fait de vos connexions aux files d\'attente.';

  @override
  String get forwardingQueuesKeep => 'Ne rien changer';

  @override
  String get forwardingQueuesLogIn => 'Me connecter à mes files';

  @override
  String get forwardingQueuesLogOut => 'Me déconnecter de mes files';

  @override
  String get forwardingRingDevices => 'Faire sonner mes appareils';

  @override
  String get forwardingRingDevicesHint => 'Désactivé, chaque appel va tout de suite à la règle de non-réponse.';

  @override
  String get forwardingRingMobile => 'Faire sonner mon mobile en même temps';

  @override
  String get forwardingRingMobileHint => 'Nécessite un numéro de mobile ci-dessous.';

  @override
  String get forwardingRingSeconds => 'Durée de sonnerie en secondes';

  @override
  String get forwardingRingSecondsHint =>
      'Combien de temps les appareils sonnent avant qu\'un appel compte comme sans réponse. 0 reprend la durée du poste.';

  @override
  String get forwardingRingSecondsInvalid => 'La durée de sonnerie est 0 ou de 5 à 600 secondes.';

  @override
  String get forwardingRulesNote =>
      'Choisissez un statut, puis indiquez où vont ses appels. Les appelants de ce standard et les appelants externes peuvent aller à des endroits différents.';

  @override
  String get forwardingRulesTitle => 'Renvoi par statut';

  @override
  String get forwardingSameForAll => 'Identique pour tous les appelants';

  @override
  String get forwardingSave => 'Enregistrer le renvoi';

  @override
  String get forwardingSaveFailed => 'Le renvoi n\'a pas pu être enregistré.';

  @override
  String get forwardingSaved => 'Renvoi enregistré.';

  @override
  String get forwardingSendTo => 'Envoyer les appels vers';

  @override
  String get forwardingStatusCustom1 => 'Pause déjeuner';

  @override
  String get forwardingStatusCustom2 => 'Déplacement';

  @override
  String get forwardingTargetBusy => 'Tonalité occupée';

  @override
  String get forwardingTargetExtension => 'Un autre poste';

  @override
  String get forwardingTargetExternal => 'Numéro externe';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Une règle de $status n\'a pas de poste ou de numéro.';
  }

  @override
  String get forwardingTargetMissing => 'Choisissez un poste ou saisissez un numéro.';

  @override
  String get forwardingTargetMyMobile => 'Mon mobile';

  @override
  String get forwardingTargetNone => 'Nulle part, terminer l\'appel';

  @override
  String get forwardingTargetVoicemail => 'Messagerie vocale';

  @override
  String get forwardingTo => 'À';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Jusqu\'au $at, puis $status';
  }

  @override
  String get forwardingWhenBusy => 'Si occupé';

  @override
  String get forwardingWhenBusyHint => 'Quand vous ne prenez plus d\'appels ou en refusez un.';

  @override
  String get forwardingWhenNoAnswer => 'Si personne ne répond';

  @override
  String get forwardingWhenNoAnswerHint => 'Après la durée de sonnerie, ou tout de suite si aucun appareil ne sonne.';

  @override
  String get forwardingWhenUnregistered => 'Si aucun appareil n\'est connecté';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Quand aucun de vos téléphones, applications ou téléphones web n\'est connecté.';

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
  String get sessionsEmpty => 'Aucune session.';

  @override
  String get sessionsEnd => 'Terminer';

  @override
  String get sessionsEndFailed => 'Impossible de terminer la session.';

  @override
  String sessionsLastSeen(String time) {
    return 'Dernière activité : $time';
  }

  @override
  String get sessionsLoadFailed => 'Impossible de charger les sessions.';

  @override
  String get sessionsOwnNote => 'Où votre compte est connecté en ce moment.';

  @override
  String get sessionsSignOutEverywhere => 'Se déconnecter partout…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Chaque session de votre compte se termine, celle-ci aussi. Vous vous reconnectez ensuite.';

  @override
  String sessionsStartedAt(String date) {
    return 'Connecté le $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Connecté le $date depuis $ip';
  }

  @override
  String get sessionsTitle => 'Sessions';

  @override
  String get sessionsUnknownDevice => 'Navigateur inconnu';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsAllowNotifications => 'Autoriser les notifications';

  @override
  String get settingsAppLock => 'Verrouillage de l’application';

  @override
  String get settingsAppLock15m => '15 minutes';

  @override
  String get settingsAppLock1m => '1 minute';

  @override
  String get settingsAppLock30m => '30 minutes';

  @override
  String get settingsAppLock5m => '5 minutes';

  @override
  String get settingsAppLockAfter => 'Verrouiller après';

  @override
  String get settingsAppLockHint =>
      'Verrouille l’ouverture de l’application par empreinte digitale, reconnaissance faciale ou verrouillage d’écran du téléphone et masque le contenu dans le sélecteur d’applications. Les appels entrants et les notifications s’affichent toujours.';

  @override
  String get settingsAppLockImmediately => 'Immédiatement';

  @override
  String get settingsAppLockUnavailable =>
      'Configurez d’abord l’empreinte digitale, la reconnaissance faciale ou un verrouillage d’écran dans les réglages du téléphone.';

  @override
  String get settingsAppLockedReason => 'Déverrouiller NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX est verrouillé';

  @override
  String get settingsAppUnlock => 'Déverrouiller';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsCallWaiting => 'Double appel';

  @override
  String get settingsCallWaitingHint => 'Autoriser un second appel à sonner pendant un appel en cours.';

  @override
  String get settingsCalls => 'Appels';

  @override
  String get settingsClose => 'Fermer les paramètres';

  @override
  String get settingsDefaultRoute => 'Sortie audio par défaut';

  @override
  String get settingsDeviceOffline => 'Hors ligne';

  @override
  String get settingsDeviceOnline => 'En ligne';

  @override
  String get settingsDevicesEmpty => 'Aucun appareil enregistré.';

  @override
  String get settingsDevicesHeading => 'Appareils enregistrés';

  @override
  String get settingsDevicesNoPermission => 'Seuls les administrateurs peuvent afficher les appareils de ce standard.';

  @override
  String get settingsDiagnostics => 'Enregistrer le diagnostic';

  @override
  String get settingsDiagnosticsFailed => 'Impossible d’enregistrer le fichier de diagnostic.';

  @override
  String get settingsDiagnosticsHint => 'Écrit un fichier sans jetons, numéros de téléphone ni noms.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostic enregistré dans $path.';
  }

  @override
  String get settingsForwarding => 'Renvoi d’appel';

  @override
  String get settingsForwardingTitle => 'Statut et renvoi';

  @override
  String get settingsGallery => 'Galerie de composants';

  @override
  String get settingsInputLevel => 'Niveau d’entrée';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsLicencesNotices => 'Mentions tierces';

  @override
  String get settingsLicencesPackages => 'Paquets';

  @override
  String get settingsMoveDown => 'Descendre';

  @override
  String get settingsMoveUp => 'Monter';

  @override
  String get settingsNoiseDefault => 'Réduction du bruit par défaut';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotifyCalls => 'Appels entrants';

  @override
  String get settingsNotifyCallsHint => 'Toujours activé pour ne manquer aucun appel.';

  @override
  String get settingsNotifyMessages => 'Messages';

  @override
  String get settingsNotifyMissed => 'Appels manqués';

  @override
  String get settingsNotifyPermissionOff => 'Les notifications sont désactivées dans les réglages du téléphone.';

  @override
  String get settingsNotifyVoicemail => 'Messagerie vocale';

  @override
  String get settingsOpenPhoneSettings => 'Ouvrir les réglages du téléphone';

  @override
  String get settingsPermissionDefault => 'Pas encore demandé';

  @override
  String get settingsPermissionDenied => 'Bloquées';

  @override
  String get settingsPermissionGranted => 'Autorisées';

  @override
  String get settingsPhoneCallList => 'Afficher les appels dans le journal du téléphone';

  @override
  String get settingsPhoneSystemActive => 'Le clavier appelle depuis ce standard';

  @override
  String get settingsPhoneSystemName => 'Nom sur ce téléphone';

  @override
  String get settingsPhoneSystemRename => 'Renommer';

  @override
  String get settingsPhoneSystemRenameTitle => 'Renommer le standard';

  @override
  String get settingsPlayTone => 'Écouter la sonnerie';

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
  String get settingsRingTone => 'Sonnerie';

  @override
  String get settingsRingToneSystem => 'Par défaut du téléphone';

  @override
  String get settingsRouteBluetooth => 'Bluetooth ou casque';

  @override
  String get settingsRouteEarpiece => 'Téléphone';

  @override
  String get settingsRouteSpeaker => 'Haut-parleur';

  @override
  String get settingsRunSetup => 'Relancer la configuration';

  @override
  String get settingsSameAsPhone => 'Comme le téléphone';

  @override
  String get settingsSecurity => 'Sécurité';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name : serveur $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name : version indisponible';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessions et appareils';

  @override
  String get settingsSessionsThisPhone => 'Ce téléphone';

  @override
  String get settingsSignInAgain => 'Se reconnecter';

  @override
  String get settingsSignOutPhone => 'Se déconnecter de ce téléphone';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Vous ne recevrez plus d’appels de $name sur ce téléphone tant que vous ne vous reconnectez pas.';
  }

  @override
  String get settingsStopTest => 'Arrêter';

  @override
  String get settingsTestMic => 'Tester le microphone';

  @override
  String get settingsTestSpeaker => 'Jouer un son de test';

  @override
  String get settingsTextSize => 'Taille du texte';

  @override
  String get settingsTextSizeHint => 'Suit le réglage de taille du texte du téléphone.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsToneBright => 'Clair';

  @override
  String get settingsToneChord => 'Accord';

  @override
  String get settingsToneClassic => 'Classique';

  @override
  String get settingsToneSoft => 'Doux';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get setupAudioText => 'Dites quelque chose. La barre bouge quand le microphone vous entend.';

  @override
  String get setupAudioTitle => 'Testez votre audio';

  @override
  String get setupMicAllow => 'Autoriser le microphone';

  @override
  String get setupMicAllowed => 'Microphone autorisé.';

  @override
  String get setupMicText =>
      'NeoPBX a besoin du microphone pour passer et recevoir des appels. L’audio n’est envoyé que pendant un appel.';

  @override
  String get setupNotificationsAllowed => 'Notifications autorisées.';

  @override
  String get setupNotificationsText =>
      'NeoPBX utilise les notifications pour vous prévenir des appels entrants, messages et messages vocaux.';

  @override
  String get setupPlayTestSound => 'Lire un son de test';

  @override
  String get setupSkip => 'Ignorer';

  @override
  String get setupStart => 'Commencer';

  @override
  String setupStep(String current, String total) {
    return 'Étape $current sur $total';
  }

  @override
  String get setupSystemText =>
      'Les appels du clavier passent par ce standard. Vous pourrez en ajouter un autre plus tard dans les Paramètres.';

  @override
  String get setupSystemTitle => 'Choisissez votre standard';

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
  String get statusClear => 'Effacer le statut';

  @override
  String get statusCustomTime => 'Choisir une heure';

  @override
  String get statusDnd => 'Ne pas déranger';

  @override
  String get statusDndDetail => 'Les appels vont sur la messagerie vocale';

  @override
  String get statusDuration1h => '1 heure';

  @override
  String get statusDuration2h => '2 heures';

  @override
  String get statusDuration30m => '30 minutes';

  @override
  String get statusDuration4h => '4 heures';

  @override
  String get statusDuration8h => '8 heures';

  @override
  String get statusNoRingDetail => 'Les appels ne sonnent pas sur vos appareils';

  @override
  String get statusRevertTo => 'Puis revenir à';

  @override
  String get statusSave => 'Enregistrer';

  @override
  String get statusTitle => 'Votre statut';

  @override
  String statusUntilShort(String time) {
    return 'jusqu’à $time';
  }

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
  String get username => 'Nom d\'utilisateur';

  @override
  String get voicemailEmptyText =>
      'Les messages pour vous et les boîtes vocales que vous pouvez écouter apparaissent ici.';

  @override
  String get voicemailEmptyTitle => 'Aucun message';
}
