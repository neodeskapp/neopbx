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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Joindre des fichiers';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Aucune caméra disponible sur cet appareil.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Choisir un fichier';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Choisir une photo';

  @override
  String get chatClose => 'Mark dealt with';

  @override
  String get chatCloseText => 'It leaves the open lists. A new message of the person starts a new conversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Mark $title dealt with?';
  }

  @override
  String get chatClosedDone => 'The conversation was marked dealt with.';

  @override
  String get chatClosedNotice => 'This conversation was dealt with. Open it again to answer.';

  @override
  String get chatContactOptedOut => 'Does not want messages (STOP)';

  @override
  String get chatConversationActions => 'Conversation actions';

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
  String get chatDeleteMessage => 'Delete message';

  @override
  String get chatDeleteMessageText =>
      'Everyone in the conversation sees that a message was deleted. Its text and files are gone.';

  @override
  String get chatDeleteMessageTitle => 'Delete this message?';

  @override
  String get chatDeleteText => 'Every message and file of the conversation is deleted for everyone.';

  @override
  String chatDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Distribué';

  @override
  String get chatDeliveryFailed => 'Non distribué';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Envoyé';

  @override
  String get chatDepartment => 'Service';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Brouillon : $text';
  }

  @override
  String get chatEdit => 'Modifier';

  @override
  String get chatEdited => 'modifié';

  @override
  String get chatEditing => 'Editing your message';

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
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Au plus $max fichiers par message.';
  }

  @override
  String get chatForbidden => 'Vous n\'avez pas l\'autorisation pour cela.';

  @override
  String get chatGroupTitle => 'Name of the group';

  @override
  String get chatLeave => 'Leave';

  @override
  String get chatLeaveText => 'You no longer see the group and its messages.';

  @override
  String chatLeaveTitle(String title) {
    return 'Leave $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Le lien n\'a pas pu être ouvert.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Charger les messages plus anciens';

  @override
  String get chatLoadingConversations => 'Loading conversations.';

  @override
  String get chatLoadingMembers => 'Loading members.';

  @override
  String get chatLoadingMessages => 'Loading messages.';

  @override
  String get chatLoadingPeople => 'Loading people.';

  @override
  String chatLost(String title) {
    return 'You no longer see the conversation $title.';
  }

  @override
  String get chatMakeAdmin => 'Make admin';

  @override
  String get chatMakeMember => 'Make member';

  @override
  String get chatMakeOwner => 'Hand the group on';

  @override
  String chatMemberActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get chatMembers => 'Membres';

  @override
  String chatMembersCount(String count) {
    return 'Members: $count';
  }

  @override
  String get chatMembersFailed => 'The members could not be loaded.';

  @override
  String chatMembersTitle(String title) {
    return 'Members of $title';
  }

  @override
  String get chatMessageActions => 'Message actions';

  @override
  String get chatMessageDeleted => 'Ce message a été supprimé.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Messages';

  @override
  String get chatMute => 'Mettre en sourdine';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Nouvelle conversation';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Nouveau message';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nouvelle conversation';

  @override
  String get chatNoConversation => 'No conversation open';

  @override
  String get chatNoConversationsFiltered => 'No conversation matches.';

  @override
  String get chatNoMembers => 'No members.';

  @override
  String get chatNoMessages => 'No messages yet. Write the first one.';

  @override
  String get chatNoPeople => 'There is nobody you can chat with yet.';

  @override
  String get chatNoPeopleFound => 'Nobody matches.';

  @override
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => 'Messages du chat';

  @override
  String get chatNotificationReply => 'Répondre';

  @override
  String get chatNotificationReplyHint => 'Écrire une réponse';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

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
  String get chatPeopleFailed => 'The people could not be loaded.';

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
  String get chatReadOnlyNotice => 'Take the conversation to answer.';

  @override
  String chatRemoveFile(String name) {
    return 'Remove $name';
  }

  @override
  String get chatRemoveMember => 'Remove';

  @override
  String get chatRemoveMemberText => 'They no longer see the group and its messages.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get chatRename => 'Rename';

  @override
  String get chatRenameTitle => 'Rename the group';

  @override
  String get chatReopen => 'Rouvrir';

  @override
  String get chatReply => 'Répondre';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Réessayer';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Enregistrer le fichier';

  @override
  String get chatSearchConversations => 'Rechercher des conversations';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Vu';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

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
  String get chatSmsFirstMessage => 'First message';

  @override
  String get chatSmsFrom => 'Send from';

  @override
  String get chatSmsTo => 'To number';

  @override
  String get chatSmsToHint => 'As you dial it, such as 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS to $number';
  }

  @override
  String get chatSomeone => 'Someone';

  @override
  String get chatStart => 'Démarrer';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Prise en charge';

  @override
  String get chatStateClosed => 'Terminée';

  @override
  String get chatStateWaiting => 'En attente';

  @override
  String chatSystemClosed(String name) {
    return '$name marked the conversation dealt with.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Closed after $days days without a message.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name wants messages again.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name asked for no more messages.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name started the group $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name renamed the group to $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name added $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name left the group.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name removed $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name made $member an admin.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name made $member a member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name handed the group to $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name opened the conversation again.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name took the conversation.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sent the conversation back to $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name handed the conversation to $to.';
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
    return 'with $name';
  }

  @override
  String chatTooLong(String max) {
    return 'The message is longer than $max characters.';
  }

  @override
  String get chatTranscriptHint => 'Leave it empty to send no mail.';

  @override
  String get chatTranscriptTo => 'Mail the transcript to';

  @override
  String get chatTransfer => 'Hand on';

  @override
  String chatTransferBack(String name) {
    return 'Back to $name, where the first who answers takes it';
  }

  @override
  String get chatTransferFailed => 'The conversation could not be handed on.';

  @override
  String chatTransferTitle(String title) {
    return 'Hand on $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'People typing: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name is typing.';
  }

  @override
  String get chatUnmute => 'Réactiver les notifications';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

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
    return '$name (you)';
  }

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
