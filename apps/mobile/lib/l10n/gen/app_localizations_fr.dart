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
  String get callControls => 'Commandes de l’appel';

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
  String get callWeakDelay => 'Connexion faible : votre voix arrive en retard';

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
  String get chatActionFailed => 'Cela n\'a pas fonctionné. Réessayez.';

  @override
  String get chatAddMember => 'Ajouter';

  @override
  String get chatAddPeople => 'Ajouter des personnes';

  @override
  String get chatAttach => 'Joindre des fichiers';

  @override
  String get chatAttachedFiles => 'Fichiers joints';

  @override
  String get chatBackToList => 'Retour aux conversations';

  @override
  String get chatCameraUnavailable => 'Aucune caméra disponible sur cet appareil.';

  @override
  String get chatCancelEdit => 'Arrêter la modification';

  @override
  String get chatCancelReply => 'Arrêter la réponse';

  @override
  String get chatChooseFile => 'Choisir un fichier';

  @override
  String get chatChooseMembers => 'Choisir les membres';

  @override
  String get chatChoosePerson => 'Choisir une personne';

  @override
  String get chatChoosePhoto => 'Choisir une photo';

  @override
  String get chatClose => 'Marquer comme traitée';

  @override
  String get chatCloseText =>
      'Elle quitte les listes ouvertes. Un nouveau message de la personne ouvre une nouvelle conversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Marquer $title comme traitée ?';
  }

  @override
  String get chatClosedDone => 'La conversation a été marquée comme traitée.';

  @override
  String get chatClosedNotice => 'Cette conversation a été traitée. Rouvrez-la pour répondre.';

  @override
  String get chatContactOptedOut => 'Ne souhaite plus de messages (STOP)';

  @override
  String get chatConversationActions => 'Actions de la conversation';

  @override
  String get chatConversations => 'Conversations';

  @override
  String get chatCopied => 'Copié dans le presse-papiers';

  @override
  String get chatCopy => 'Copier';

  @override
  String get chatDayToday => 'Aujourd\'hui';

  @override
  String get chatDayYesterday => 'Hier';

  @override
  String get chatDelete => 'Supprimer';

  @override
  String get chatDeleteMessage => 'Supprimer le message';

  @override
  String get chatDeleteMessageText =>
      'Tout le monde dans la conversation voit qu\'un message a été supprimé. Son texte et ses fichiers sont effacés.';

  @override
  String get chatDeleteMessageTitle => 'Supprimer ce message ?';

  @override
  String get chatDeleteText => 'Tous les messages et fichiers de la conversation sont supprimés pour tout le monde.';

  @override
  String chatDeleteTitle(String title) {
    return 'Supprimer $title ?';
  }

  @override
  String get chatDeliveryDelivered => 'Distribué';

  @override
  String get chatDeliveryFailed => 'Non distribué';

  @override
  String get chatDeliveryQueued => 'En attente d\'envoi';

  @override
  String get chatDeliverySent => 'Envoyé';

  @override
  String get chatDepartment => 'Service';

  @override
  String get chatDepartmentConversation => 'Tout le monde dans le service';

  @override
  String chatDraftPrefix(String text) {
    return 'Brouillon : $text';
  }

  @override
  String get chatEdit => 'Modifier';

  @override
  String get chatEdited => 'modifié';

  @override
  String get chatEditing => 'Modification de votre message';

  @override
  String get chatEmptyText => 'Les chats avec vos collègues et les messages de l’extérieur apparaissent ici.';

  @override
  String get chatEmptyTitle => 'Pas encore de conversations';

  @override
  String get chatExtension => 'Poste';

  @override
  String get chatFileOpenFailed => 'Le fichier n\'a pas pu être ouvert.';

  @override
  String chatFileTooLarge(String max) {
    return 'Le fichier dépasse $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Ce type de fichier n\'est pas autorisé.';

  @override
  String chatFilesCount(String count) {
    return 'Fichiers : $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Au plus $max fichiers par message.';
  }

  @override
  String get chatForbidden => 'Vous n\'avez pas l\'autorisation pour cela.';

  @override
  String get chatGroupTitle => 'Nom du groupe';

  @override
  String get chatLeave => 'Quitter';

  @override
  String get chatLeaveText => 'Vous ne verrez plus le groupe ni ses messages.';

  @override
  String chatLeaveTitle(String title) {
    return 'Quitter $title ?';
  }

  @override
  String get chatLinkOpenFailed => 'Le lien n\'a pas pu être ouvert.';

  @override
  String get chatLoadFailed => 'Le chat n\'a pas pu être chargé.';

  @override
  String get chatLoadOlder => 'Charger les messages plus anciens';

  @override
  String get chatLoadingConversations => 'Chargement des conversations.';

  @override
  String get chatLoadingMembers => 'Chargement des membres.';

  @override
  String get chatLoadingMessages => 'Chargement des messages.';

  @override
  String get chatLoadingPeople => 'Chargement des personnes.';

  @override
  String chatLost(String title) {
    return 'Vous ne voyez plus la conversation $title.';
  }

  @override
  String get chatMakeAdmin => 'Nommer administrateur';

  @override
  String get chatMakeMember => 'Nommer membre';

  @override
  String get chatMakeOwner => 'Transférer le groupe';

  @override
  String chatMemberActions(String name) {
    return 'Actions pour $name';
  }

  @override
  String get chatMembers => 'Membres';

  @override
  String chatMembersCount(String count) {
    return 'Membres : $count';
  }

  @override
  String get chatMembersFailed => 'Les membres n\'ont pas pu être chargés.';

  @override
  String chatMembersTitle(String title) {
    return 'Membres de $title';
  }

  @override
  String get chatMessageActions => 'Actions du message';

  @override
  String get chatMessageDeleted => 'Ce message a été supprimé.';

  @override
  String chatMessageTo(String title) {
    return 'Message à $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages avec $title';
  }

  @override
  String get chatMessagesMatching => 'Messages';

  @override
  String get chatMute => 'Mettre en sourdine';

  @override
  String get chatMuted => 'En sourdine. Vous n\'êtes averti que lorsqu\'un message vous mentionne.';

  @override
  String get chatNew => 'Nouvelle conversation';

  @override
  String get chatNewDirect => 'Une personne';

  @override
  String get chatNewGroup => 'Un groupe';

  @override
  String get chatNewKind => 'Conversation avec';

  @override
  String get chatNewMessage => 'Nouveau message';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nouveau message de $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nouvelle conversation';

  @override
  String get chatNoConversation => 'Aucune conversation ouverte';

  @override
  String get chatNoConversationsFiltered => 'Aucune conversation ne correspond.';

  @override
  String get chatNoMembers => 'Aucun membre.';

  @override
  String get chatNoMessages => 'Aucun message pour le moment. Écrivez le premier.';

  @override
  String get chatNoPeople => 'Il n\'y a encore personne avec qui discuter.';

  @override
  String get chatNoPeopleFound => 'Personne ne correspond.';

  @override
  String get chatNoPermission => 'Vous n’avez pas l’autorisation de faire ceci. Demandez à un administrateur.';

  @override
  String get chatNoSmsNumbers => 'Aucun de vos numéros ne reçoit encore de SMS.';

  @override
  String get chatNotificationChannel => 'Messages du chat';

  @override
  String get chatNotificationReply => 'Répondre';

  @override
  String get chatNotificationReplyHint => 'Écrire une réponse';

  @override
  String get chatNumbersFailed => 'Les numéros SMS n\'ont pas pu être chargés.';

  @override
  String get chatOffline => 'Hors ligne';

  @override
  String get chatOfflineQueued => 'En attente de connexion';

  @override
  String get chatOnline => 'En ligne';

  @override
  String get chatOpen => 'Ouvrir';

  @override
  String get chatOpenFile => 'Ouvrir le fichier';

  @override
  String get chatPeopleFailed => 'Les personnes n\'ont pas pu être chargées.';

  @override
  String chatPersonInfo(String name) {
    return 'Détails de $name';
  }

  @override
  String get chatPick => 'Choisissez une conversation dans la liste.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Réponses rapides';

  @override
  String get chatReadOnlyNotice => 'Prenez la conversation pour répondre.';

  @override
  String chatRemoveFile(String name) {
    return 'Retirer $name';
  }

  @override
  String get chatRemoveMember => 'Retirer';

  @override
  String get chatRemoveMemberText => 'Cette personne ne verra plus le groupe ni ses messages.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get chatRename => 'Renommer';

  @override
  String get chatRenameTitle => 'Renommer le groupe';

  @override
  String get chatReopen => 'Rouvrir';

  @override
  String get chatReply => 'Répondre';

  @override
  String chatReplyingTo(String name) {
    return 'Réponse à $name';
  }

  @override
  String get chatRetry => 'Réessayer';

  @override
  String get chatRoleAdmin => 'Administrateur';

  @override
  String get chatRoleMember => 'Membre';

  @override
  String get chatRoleOwner => 'Propriétaire';

  @override
  String get chatSaveEdit => 'Enregistrer';

  @override
  String get chatSaveFile => 'Enregistrer le fichier';

  @override
  String get chatSearchConversations => 'Rechercher des conversations';

  @override
  String get chatSearchPeople => 'Rechercher des personnes';

  @override
  String get chatSeen => 'Vu';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatSendFailed => 'Le message n\'a pas pu être envoyé.';

  @override
  String get chatSending => 'Envoi';

  @override
  String get chatShowAll => 'Toutes';

  @override
  String get chatShowClosed => 'Terminées';

  @override
  String get chatShowExternal => 'Clients';

  @override
  String get chatShowLabel => 'Afficher';

  @override
  String get chatShowMine => 'Les miennes';

  @override
  String get chatShowTeam => 'Équipe';

  @override
  String get chatShowWaiting => 'En attente';

  @override
  String get chatSignedOut => 'Reconnectez-vous pour lire et envoyer des messages.';

  @override
  String get chatSmsFirstMessage => 'Premier message';

  @override
  String get chatSmsFrom => 'Envoyer depuis';

  @override
  String get chatSmsTo => 'Vers le numéro';

  @override
  String get chatSmsToHint => 'Tel que vous le composez, par exemple 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS vers $number';
  }

  @override
  String get chatSomeone => 'Quelqu\'un';

  @override
  String get chatStart => 'Démarrer';

  @override
  String get chatStartFailed => 'La conversation n\'a pas pu être démarrée.';

  @override
  String get chatStateActive => 'Prise en charge';

  @override
  String get chatStateClosed => 'Terminée';

  @override
  String get chatStateWaiting => 'En attente';

  @override
  String chatSystemClosed(String name) {
    return '$name a marqué la conversation comme traitée.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Clôturée après $days jours sans message.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name souhaite de nouveau recevoir des messages.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name a demandé à ne plus recevoir de messages.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name a créé le groupe $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name a renommé le groupe en $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name a ajouté $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name a quitté le groupe.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name a retiré $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name a nommé $member administrateur.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name a nommé $member membre.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name a transféré le groupe à $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name a rouvert la conversation.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name a pris la conversation.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name a renvoyé la conversation vers $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name a transmis la conversation à $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Prendre';

  @override
  String get chatTakePhoto => 'Prendre une photo';

  @override
  String chatTakenBy(String name) {
    return 'avec $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Le message dépasse $max caractères.';
  }

  @override
  String get chatTranscriptHint => 'Laissez vide pour ne pas envoyer de courriel.';

  @override
  String get chatTranscriptTo => 'Envoyer la transcription par courriel à';

  @override
  String get chatTransfer => 'Transmettre';

  @override
  String chatTransferBack(String name) {
    return 'Retour vers $name, où le premier qui répond la prend';
  }

  @override
  String get chatTransferFailed => 'La conversation n\'a pas pu être transmise.';

  @override
  String chatTransferTitle(String title) {
    return 'Transmettre $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Personnes en train d\'écrire : $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name est en train d\'écrire.';
  }

  @override
  String get chatUnmute => 'Réactiver les notifications';

  @override
  String get chatUploadFailed => 'Le fichier n\'a pas pu être envoyé.';

  @override
  String chatUploading(String percent) {
    return 'Envoi, $percent %';
  }

  @override
  String get chatWriteMessage => 'Écrire un message';

  @override
  String get chatYou => 'Vous';

  @override
  String chatYouNamed(String name) {
    return '$name (vous)';
  }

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
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Domicile';

  @override
  String get contactKindMobile => 'Mobile';

  @override
  String get contactKindOther => 'Autre';

  @override
  String get contactKindWork => 'Travail';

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
  String get readOnlyPage => 'Vous pouvez consulter cette page, mais pas la modifier.';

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
  String teamQueueNoneWaiting(String state) {
    return '$state, personne en attente';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count en attente';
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
