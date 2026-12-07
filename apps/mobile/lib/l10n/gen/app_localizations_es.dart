// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get addAddress => 'Dirección';

  @override
  String get addChecking => 'Comprobando la dirección';

  @override
  String get addErrorCertificate => 'El certificado de esta dirección no es válido, así que la app no se conecta.';

  @override
  String get addErrorEmpty => 'Escribe primero la dirección.';

  @override
  String get addErrorHttp => 'La app solo se conecta por https.';

  @override
  String get addErrorInvalid => 'Esto no es una dirección. Escríbela como pbx.example.com.';

  @override
  String get addErrorNetwork => 'No se puede acceder a la dirección. Revísala y revisa la conexión.';

  @override
  String get addErrorNotNeopbx => 'Ningún NeoPBX responde en esta dirección.';

  @override
  String get addText => 'Escribe la dirección de tu centralita. Tu administrador puede decírtela.';

  @override
  String get answer => 'Contestar';

  @override
  String get askFirst => 'Preguntar antes';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Volver a la llamada';

  @override
  String get barSettings => 'Ajustes';

  @override
  String barSystem(String name) {
    return 'Centralita: $name. Cambiar';
  }

  @override
  String get call => 'Llamar';

  @override
  String get callAddNow => 'Añadir a la llamada';

  @override
  String get callAddPerson => 'Añadir persona';

  @override
  String get callAddTitle => 'Añadir una persona a la llamada';

  @override
  String callCalledYou(String number) {
    return 'Te llamó desde $number';
  }

  @override
  String get callControls => 'Controles de la llamada';

  @override
  String get callFindColleague => 'Buscar un compañero';

  @override
  String get callGood => 'Buena conexión';

  @override
  String get callHangUp => 'Colgar';

  @override
  String callHeldRow(String name) {
    return '$name, en espera. Cambiar a esta llamada';
  }

  @override
  String get callHereNow => 'Esta llamada está aquí ahora';

  @override
  String get callHoldAnswer => 'Poner en espera y responder';

  @override
  String callIncomingFrom(String name) {
    return 'Llamada entrante de $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Entrante en $line';
  }

  @override
  String get callJoin => 'Unir';

  @override
  String get callMicOpen => 'Abrir los ajustes del teléfono';

  @override
  String get callMicText =>
      'NeoPBX necesita el micrófono para hacer y recibir llamadas. Activa Micrófono para NeoPBX en los ajustes del teléfono y vuelve.';

  @override
  String get callMicTitle => 'Permitir el micrófono';

  @override
  String get callMove => 'Mover esta llamada';

  @override
  String get callMoveBack => 'Volver a este teléfono';

  @override
  String get callMoveCall => 'Mover llamada';

  @override
  String get callNoise => 'Supresión de ruido';

  @override
  String callNowOn(String device) {
    return 'Ahora en $device';
  }

  @override
  String callOnHold(String time) {
    return 'En espera $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'En $line desde $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Reconectando, $seconds s';
  }

  @override
  String get callReply => 'Responder con un mensaje';

  @override
  String get callReplyBusy => 'Estoy en otra llamada. Deja un mensaje, por favor.';

  @override
  String get callReplyChat => '¿Me puedes enviar un mensaje de chat?';

  @override
  String get callReplyLater => 'Te llamo en unos minutos.';

  @override
  String get callReplyOwn => 'O escribe tu propio mensaje';

  @override
  String get callReplySend => 'Enviar y rechazar';

  @override
  String callReplyTitle(String name) {
    return 'Responder a $name';
  }

  @override
  String get callResume => 'Reanudar';

  @override
  String get callSecondCall => 'Segunda llamada';

  @override
  String get callSendNow => 'Transferir ahora';

  @override
  String get callSendVoicemail => 'Enviar al buzón de voz';

  @override
  String get callSwap => 'Alternar';

  @override
  String get callTonesSent => 'Tonos enviados';

  @override
  String get callTransfer => 'Transferir';

  @override
  String callTransferTitle(String name) {
    return 'Transferir a $name';
  }

  @override
  String get callVideo => 'Vídeo';

  @override
  String get callWeak => 'Conexión débil';

  @override
  String get callWeakNote => 'Conexión débil: tu red está perdiendo audio';

  @override
  String callWith(String name) {
    return 'Llamada con $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Llamaste a $number';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get chatActionFailed => 'No funcionó. Inténtalo de nuevo.';

  @override
  String get chatAddMember => 'Añadir';

  @override
  String get chatAddPeople => 'Añadir personas';

  @override
  String get chatAttach => 'Adjuntar archivos';

  @override
  String get chatAttachedFiles => 'Archivos adjuntos';

  @override
  String get chatBackToList => 'Volver a las conversaciones';

  @override
  String get chatCameraUnavailable => 'No hay cámara disponible en este dispositivo.';

  @override
  String get chatCancelEdit => 'Dejar de editar';

  @override
  String get chatCancelReply => 'Dejar de responder';

  @override
  String get chatChooseFile => 'Elegir un archivo';

  @override
  String get chatChooseMembers => 'Elige los miembros';

  @override
  String get chatChoosePerson => 'Elige una persona';

  @override
  String get chatChoosePhoto => 'Elegir una foto';

  @override
  String get chatClose => 'Marcar como atendida';

  @override
  String get chatCloseText => 'Sale de las listas abiertas. Un mensaje nuevo de la persona inicia otra conversación.';

  @override
  String chatCloseTitle(String title) {
    return '¿Marcar $title como atendida?';
  }

  @override
  String get chatClosedDone => 'Conversación marcada como atendida.';

  @override
  String get chatClosedNotice => 'Esta conversación se marcó como atendida. Vuelve a abrirla para responder.';

  @override
  String get chatContactOptedOut => 'No quiere mensajes (STOP)';

  @override
  String get chatConversationActions => 'Acciones de la conversación';

  @override
  String get chatConversations => 'Conversaciones';

  @override
  String get chatCopied => 'Copiado al portapapeles';

  @override
  String get chatCopy => 'Copiar';

  @override
  String get chatDayToday => 'Hoy';

  @override
  String get chatDayYesterday => 'Ayer';

  @override
  String get chatDelete => 'Eliminar';

  @override
  String get chatDeleteMessage => 'Eliminar mensaje';

  @override
  String get chatDeleteMessageText =>
      'Todos en la conversación ven que se eliminó un mensaje. Su texto y archivos desaparecen.';

  @override
  String get chatDeleteMessageTitle => '¿Eliminar este mensaje?';

  @override
  String get chatDeleteText => 'Todos los mensajes y archivos de la conversación se eliminan para todos.';

  @override
  String chatDeleteTitle(String title) {
    return '¿Eliminar $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Entregado';

  @override
  String get chatDeliveryFailed => 'No entregado';

  @override
  String get chatDeliveryQueued => 'En espera de envío';

  @override
  String get chatDeliverySent => 'Enviado';

  @override
  String get chatDepartment => 'Departamento';

  @override
  String get chatDepartmentConversation => 'Todos en el departamento';

  @override
  String chatDraftPrefix(String text) {
    return 'Borrador: $text';
  }

  @override
  String get chatEdit => 'Editar';

  @override
  String get chatEdited => 'editado';

  @override
  String get chatEditing => 'Editando tu mensaje';

  @override
  String get chatEmptyText => 'Aquí aparecen los chats con tus compañeros y los mensajes de fuera.';

  @override
  String get chatEmptyTitle => 'Aún no hay conversaciones';

  @override
  String get chatExtension => 'Extensión';

  @override
  String get chatFileOpenFailed => 'No se pudo abrir el archivo.';

  @override
  String chatFileTooLarge(String max) {
    return 'El archivo supera $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Este tipo de archivo no está permitido.';

  @override
  String chatFilesCount(String count) {
    return 'Archivos: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Como máximo $max archivos por mensaje.';
  }

  @override
  String get chatForbidden => 'No tienes permiso para esto.';

  @override
  String get chatGroupTitle => 'Nombre del grupo';

  @override
  String get chatLeave => 'Salir';

  @override
  String get chatLeaveText => 'Dejarás de ver el grupo y sus mensajes.';

  @override
  String chatLeaveTitle(String title) {
    return '¿Salir de $title?';
  }

  @override
  String get chatLinkOpenFailed => 'No se pudo abrir el enlace.';

  @override
  String get chatLoadFailed => 'No se pudo cargar el chat.';

  @override
  String get chatLoadOlder => 'Cargar mensajes anteriores';

  @override
  String get chatLoadingConversations => 'Cargando conversaciones.';

  @override
  String get chatLoadingMembers => 'Cargando miembros.';

  @override
  String get chatLoadingMessages => 'Cargando mensajes.';

  @override
  String get chatLoadingPeople => 'Cargando personas.';

  @override
  String chatLost(String title) {
    return 'Ya no tienes acceso a la conversación $title.';
  }

  @override
  String get chatMakeAdmin => 'Hacer administrador';

  @override
  String get chatMakeMember => 'Hacer miembro';

  @override
  String get chatMakeOwner => 'Ceder el grupo';

  @override
  String chatMemberActions(String name) {
    return 'Acciones para $name';
  }

  @override
  String get chatMembers => 'Miembros';

  @override
  String chatMembersCount(String count) {
    return 'Miembros: $count';
  }

  @override
  String get chatMembersFailed => 'No se pudieron cargar los miembros.';

  @override
  String chatMembersTitle(String title) {
    return 'Miembros de $title';
  }

  @override
  String get chatMessageActions => 'Acciones del mensaje';

  @override
  String get chatMessageDeleted => 'Este mensaje se eliminó.';

  @override
  String chatMessageTo(String title) {
    return 'Mensaje para $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Mensajes con $title';
  }

  @override
  String get chatMessagesMatching => 'Mensajes';

  @override
  String get chatMute => 'Silenciar';

  @override
  String get chatMuted => 'Silenciada. Solo recibes avisos cuando un mensaje te menciona.';

  @override
  String get chatNew => 'Nueva conversación';

  @override
  String get chatNewDirect => 'Una persona';

  @override
  String get chatNewGroup => 'Un grupo';

  @override
  String get chatNewKind => 'Conversación con';

  @override
  String get chatNewMessage => 'Mensaje nuevo';

  @override
  String chatNewMessageFrom(String name) {
    return 'Mensaje nuevo de $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nueva conversación';

  @override
  String get chatNoConversation => 'Ninguna conversación abierta';

  @override
  String get chatNoConversationsFiltered => 'Ninguna conversación coincide.';

  @override
  String get chatNoMembers => 'Sin miembros.';

  @override
  String get chatNoMessages => 'Todavía no hay mensajes. Escribe el primero.';

  @override
  String get chatNoPeople => 'Todavía no hay nadie con quien chatear.';

  @override
  String get chatNoPeopleFound => 'Nadie coincide.';

  @override
  String get chatNoPermission => 'No tiene permiso para hacer esto. Pídalo a un administrador.';

  @override
  String get chatNoSmsNumbers => 'Ninguno de tus números recibe SMS todavía.';

  @override
  String get chatNotificationChannel => 'Mensajes de chat';

  @override
  String get chatNotificationReply => 'Responder';

  @override
  String get chatNotificationReplyHint => 'Escribir una respuesta';

  @override
  String get chatNumbersFailed => 'No se pudieron cargar los números de SMS.';

  @override
  String get chatOffline => 'Desconectado';

  @override
  String get chatOfflineQueued => 'Esperando conexión';

  @override
  String get chatOnline => 'En línea';

  @override
  String get chatOpen => 'Abrir';

  @override
  String get chatOpenFile => 'Abrir archivo';

  @override
  String get chatPeopleFailed => 'No se pudieron cargar las personas.';

  @override
  String chatPersonInfo(String name) {
    return 'Detalles de $name';
  }

  @override
  String get chatPick => 'Elige una conversación de la lista.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Respuestas rápidas';

  @override
  String get chatReadOnlyNotice => 'Toma la conversación para responder.';

  @override
  String chatRemoveFile(String name) {
    return 'Quitar $name';
  }

  @override
  String get chatRemoveMember => 'Quitar';

  @override
  String get chatRemoveMemberText => 'Dejará de ver el grupo y sus mensajes.';

  @override
  String chatRemoveMemberTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get chatRename => 'Cambiar nombre';

  @override
  String get chatRenameTitle => 'Cambiar nombre del grupo';

  @override
  String get chatReopen => 'Volver a abrir';

  @override
  String get chatReply => 'Responder';

  @override
  String chatReplyingTo(String name) {
    return 'Respondiendo a $name';
  }

  @override
  String get chatRetry => 'Intentar de nuevo';

  @override
  String get chatRoleAdmin => 'Administrador';

  @override
  String get chatRoleMember => 'Miembro';

  @override
  String get chatRoleOwner => 'Propietario';

  @override
  String get chatSaveEdit => 'Guardar';

  @override
  String get chatSaveFile => 'Guardar archivo';

  @override
  String get chatSearchConversations => 'Buscar conversaciones';

  @override
  String get chatSearchPeople => 'Buscar personas';

  @override
  String get chatSeen => 'Visto';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatSendFailed => 'No se pudo enviar el mensaje.';

  @override
  String get chatSending => 'Enviando';

  @override
  String get chatShowAll => 'Todas';

  @override
  String get chatShowClosed => 'Cerradas';

  @override
  String get chatShowExternal => 'Clientes';

  @override
  String get chatShowLabel => 'Mostrar';

  @override
  String get chatShowMine => 'Mías';

  @override
  String get chatShowTeam => 'Equipo';

  @override
  String get chatShowWaiting => 'En espera';

  @override
  String get chatSignedOut => 'Vuelve a iniciar sesión para leer y enviar mensajes.';

  @override
  String get chatSmsFirstMessage => 'Primer mensaje';

  @override
  String get chatSmsFrom => 'Enviar desde';

  @override
  String get chatSmsTo => 'Al número';

  @override
  String get chatSmsToHint => 'Tal como lo marcas, por ejemplo 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS a $number';
  }

  @override
  String get chatSomeone => 'Alguien';

  @override
  String get chatStart => 'Iniciar';

  @override
  String get chatStartFailed => 'No se pudo iniciar la conversación.';

  @override
  String get chatStateActive => 'Atendida';

  @override
  String get chatStateClosed => 'Cerrada';

  @override
  String get chatStateWaiting => 'En espera';

  @override
  String chatSystemClosed(String name) {
    return '$name marcó la conversación como atendida.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Cerrada tras $days días sin mensajes.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name quiere volver a recibir mensajes.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name pidió no recibir más mensajes.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name creó el grupo $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name cambió el nombre del grupo a $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name añadió a $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name salió del grupo.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name quitó a $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name hizo administrador a $member.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name hizo miembro a $member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name cedió el grupo a $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name volvió a abrir la conversación.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name tomó la conversación.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name devolvió la conversación a $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name cedió la conversación a $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Atender';

  @override
  String get chatTakePhoto => 'Hacer una foto';

  @override
  String chatTakenBy(String name) {
    return 'con $name';
  }

  @override
  String chatTooLong(String max) {
    return 'El mensaje supera los $max caracteres.';
  }

  @override
  String get chatTranscriptHint => 'Déjalo vacío para no enviar correo.';

  @override
  String get chatTranscriptTo => 'Enviar la transcripción por correo a';

  @override
  String get chatTransfer => 'Ceder';

  @override
  String chatTransferBack(String name) {
    return 'Devolver a $name, donde la toma la primera persona que responda';
  }

  @override
  String get chatTransferFailed => 'No se pudo ceder la conversación.';

  @override
  String chatTransferTitle(String title) {
    return 'Ceder $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Personas escribiendo: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name está escribiendo.';
  }

  @override
  String get chatUnmute => 'Quitar silencio';

  @override
  String get chatUploadFailed => 'No se pudo subir el archivo.';

  @override
  String chatUploading(String percent) {
    return 'Subiendo, $percent %';
  }

  @override
  String get chatWriteMessage => 'Escribir un mensaje';

  @override
  String get chatYou => 'Tú';

  @override
  String chatYouNamed(String name) {
    return '$name (tú)';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get commonBack => 'Atrás';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonNobodyMatches => 'Nadie coincide.';

  @override
  String get decline => 'Rechazar';

  @override
  String dialCallAgain(String name, String number) {
    return 'Volver a llamar a $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Llamar a $name';
  }

  @override
  String get dialErase => 'Borrar el último carácter';

  @override
  String dialExtension(String number) {
    return 'Extensión $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Llamar, rellena $name';
  }

  @override
  String get dialHash => 'Almohadilla';

  @override
  String get dialNothingTyped => 'Nada escrito';

  @override
  String get dialPad => 'Teclado de marcación';

  @override
  String get dialPlaceholder => 'Escribe un nombre o número';

  @override
  String get dialPlus => 'Añadir un signo más';

  @override
  String get dialStar => 'Asterisco';

  @override
  String get hold => 'Retener';

  @override
  String get keypad => 'Teclado';

  @override
  String get microphone => 'Micrófono';

  @override
  String get mute => 'Silenciar';

  @override
  String get password => 'Contraseña';

  @override
  String get recentEmptyText => 'Aquí aparecen las llamadas que haces y recibes en cualquiera de tus dispositivos.';

  @override
  String get recentEmptyTitle => 'Aún no hay llamadas';

  @override
  String get recentOpenDialPad => 'Abrir el teclado';

  @override
  String get record => 'Grabar';

  @override
  String get recoveryCode => 'Código de recuperación';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsClose => 'Cerrar ajustes';

  @override
  String get settingsGallery => 'Galería de componentes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLicences => 'Licencias';

  @override
  String get settingsRemove => 'Quitar de este teléfono';

  @override
  String get settingsRemoveText =>
      'La app cierra la sesión y olvida esta centralita. Puedes volver a añadirla más tarde.';

  @override
  String settingsRemoveTitle(String name) {
    return '¿Quitar $name?';
  }

  @override
  String get settingsSameAsPhone => 'Igual que el teléfono';

  @override
  String get settingsSignInAgain => 'Volver a iniciar sesión';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get signInCode => 'Código';

  @override
  String get signInCodeText =>
      'Abre tu app de autenticación y escribe los seis dígitos que muestra para esta centralita.';

  @override
  String get signInCodeTitle => 'Escribe el código';

  @override
  String get signInErrorUnknown => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get signInMustEnrol =>
      'Tu centralita pide primero un segundo factor. Configúralo en la consola web y luego inicia sesión aquí.';

  @override
  String get signInOtherAddress => 'Usar otra dirección';

  @override
  String signInProvider(String name) {
    return 'Iniciar sesión con $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'El inicio de sesión con $name no terminó.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Esta centralita aún no puede iniciar la sesión de la app con $name. Inicia sesión con tu contraseña o pregunta a tu administrador.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Iniciar sesión en $name';
  }

  @override
  String get signInUseAppCode => 'Usar el código de la app';

  @override
  String get signInUseRecovery => 'Usar un código de recuperación';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get speaker => 'Altavoz';

  @override
  String get statusAvailable => 'Disponible';

  @override
  String get statusAvailableDetail => 'Las llamadas suenan en todos tus dispositivos';

  @override
  String get statusAway => 'Ausente';

  @override
  String get statusAwayDetail => 'Las llamadas siguen sonando, el equipo ve que estás ausente';

  @override
  String statusChange(String status) {
    return 'Tu estado: $status. Cambiar estado';
  }

  @override
  String get statusDnd => 'No molestar';

  @override
  String get statusDndDetail => 'Las llamadas van al buzón de voz';

  @override
  String get statusTitle => 'Tu estado';

  @override
  String get systemsAdd => 'Añadir una centralita';

  @override
  String systemsDetail(String name, String number) {
    return '$name, extensión $number';
  }

  @override
  String get systemsHeading => 'Centralitas';

  @override
  String get systemsSignedOut => 'Sesión cerrada';

  @override
  String get systemsTitle => 'Centralita';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recientes';

  @override
  String get tabsTeam => 'Equipo';

  @override
  String get tabsVoicemail => 'Buzón de voz';

  @override
  String get teamEmptyText => 'Aquí aparecen tus compañeros y su estado.';

  @override
  String get teamEmptyTitle => 'No hay compañeros que mostrar';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get voicemailEmptyText => 'Aquí aparecen los mensajes para ti y los buzones que puedes escuchar.';

  @override
  String get voicemailEmptyTitle => 'No hay mensajes';
}
