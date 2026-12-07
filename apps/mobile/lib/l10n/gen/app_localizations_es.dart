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
  String get callWeakDelay => 'Conexión débil: tu voz llega tarde';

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
  String get commonCopied => 'Copiado al portapapeles';

  @override
  String get commonDone => 'Listo';

  @override
  String get commonNobodyMatches => 'Nadie coincide.';

  @override
  String get commonRefresh => 'Actualizar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get commonToday => 'Hoy';

  @override
  String get commonYesterday => 'Ayer';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Casa';

  @override
  String get contactKindMobile => 'Móvil';

  @override
  String get contactKindOther => 'Otro';

  @override
  String get contactKindWork => 'Trabajo';

  @override
  String get decline => 'Rechazar';

  @override
  String get deleteLabel => 'Eliminar';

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
  String get queuesActionFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get queuesEndBreak => 'Terminar pausa';

  @override
  String get queuesLogInAll => 'Iniciar en todas';

  @override
  String get queuesLogOutAll => 'Cerrar en todas';

  @override
  String get queuesLoggedIn => 'Con sesión iniciada';

  @override
  String queuesLoggedInTo(String name) {
    return 'Sesión iniciada en $name';
  }

  @override
  String get queuesMineFailed => 'No se han podido cargar tus colas.';

  @override
  String get queuesOnBreakSince => 'En pausa desde';

  @override
  String get queuesStateAvailable => 'Libre';

  @override
  String get queuesStateBusy => 'En llamada';

  @override
  String get queuesStateLoggedOut => 'Sin sesión';

  @override
  String get queuesStateOnBreak => 'En pausa';

  @override
  String get queuesStateRinging => 'Sonando';

  @override
  String get queuesStateWrapUp => 'Tareas posteriores';

  @override
  String get queuesTakeBreak => 'Hacer una pausa';

  @override
  String get queuesTitle => 'Mis colas';

  @override
  String get readOnlyPage => 'Puede ver esta página, pero no cambiarla.';

  @override
  String get recentAddContact => 'Añadir a contactos';

  @override
  String get recentAll => 'Todas';

  @override
  String get recentCallBack => 'Devolver la llamada';

  @override
  String get recentContactsDenied =>
      'Permite el acceso a contactos en los ajustes del teléfono para guardar este número.';

  @override
  String get recentCopyNumber => 'Copiar número';

  @override
  String get recentDetailFailed => 'No se pudieron cargar los detalles de la llamada.';

  @override
  String get recentEarpiece => 'Auricular';

  @override
  String get recentElsewhere => 'Atendida por otra persona';

  @override
  String get recentEmptyIncoming => 'No hay llamadas entrantes.';

  @override
  String get recentEmptyMissed => 'No hay llamadas perdidas.';

  @override
  String get recentEmptyOutgoing => 'No hay llamadas salientes.';

  @override
  String get recentEmptyText => 'Aquí aparecen las llamadas que haces y recibes en cualquiera de tus dispositivos.';

  @override
  String get recentEmptyTitle => 'Aún no hay llamadas';

  @override
  String get recentFactCall => 'Llamada';

  @override
  String get recentFactDevice => 'Dispositivo';

  @override
  String get recentFactLength => 'Duración';

  @override
  String get recentFactLine => 'Línea';

  @override
  String get recentFactQuality => 'Calidad';

  @override
  String get recentFactQueue => 'Cola';

  @override
  String get recentFactWhen => 'Cuándo';

  @override
  String get recentHiddenNumber => 'Número oculto';

  @override
  String get recentIncoming => 'Entrante';

  @override
  String recentKindIncoming(String number) {
    return 'Entrante, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Entrante en $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Perdida, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Saliente, $number';
  }

  @override
  String get recentLoadFailed => 'No se pudieron cargar las llamadas.';

  @override
  String get recentLoadMore => 'Cargar más';

  @override
  String get recentMissed => 'Perdida';

  @override
  String get recentNoExtension => 'Tu cuenta todavía no tiene extensión.';

  @override
  String get recentOpenDialPad => 'Abrir el teclado';

  @override
  String get recentOutgoing => 'Saliente';

  @override
  String get recentPause => 'Pausar';

  @override
  String get recentPlay => 'Reproducir';

  @override
  String get recentPlayerFailed => 'No se pudo reproducir el audio.';

  @override
  String get recentPosition => 'Posición';

  @override
  String get recentRecordingForbidden => 'No puedes escuchar grabaciones en este servidor.';

  @override
  String get recentRecordingProcessing => 'La grabación se está preparando.';

  @override
  String get recentRecordingTitle => 'Grabación';

  @override
  String get recentSavedContact => 'Guardado en contactos';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Interlocutor $channel';
  }

  @override
  String get recentSummaryTitle => 'Resumen';

  @override
  String get recentTranscribe => 'Transcribir';

  @override
  String get recentTranscriptLoadFailed => 'No se pudo cargar la transcripción.';

  @override
  String get recentTranscriptNone => 'No hay transcripción.';

  @override
  String get recentTranscriptPending => 'Se está haciendo la transcripción.';

  @override
  String get recentTranscriptSilent => 'Nadie habló en ella.';

  @override
  String get recentTranscriptTitle => 'Transcripción';

  @override
  String get record => 'Grabar';

  @override
  String get recoveryCode => 'Código de recuperación';

  @override
  String get refresh => 'Actualizar';

  @override
  String get retry => 'Reintentar';

  @override
  String get save => 'Guardar';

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
  String get speechMakeTranscript => 'Transcribir';

  @override
  String get speechMakeTranscriptAgain => 'Transcribir de nuevo';

  @override
  String get speechSummaryPending => 'Se está escribiendo el resumen.';

  @override
  String get speechSummaryTitle => 'Resumen';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Sin transcripción: $reason';
  }

  @override
  String get speechTranscriptPending => 'Se está haciendo la transcripción.';

  @override
  String get speechTranscriptSilent => 'Nadie habló en ella.';

  @override
  String get speechTranscriptTitle => 'Transcripción';

  @override
  String get statusActive => 'Activa';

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
  String get stop => 'Detener';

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
  String tabsRecentCount(String count) {
    return 'Recientes ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Recientes, $count perdidas';
  }

  @override
  String get tabsTeam => 'Equipo';

  @override
  String get tabsVoicemail => 'Buzón de voz';

  @override
  String get teamAllDepartments => 'Todos los departamentos';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Departamento';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, extensión $number';
  }

  @override
  String get teamEmptyText => 'Aquí aparecen tus compañeros y su estado.';

  @override
  String get teamEmptyTitle => 'No hay compañeros que mostrar';

  @override
  String get teamEveryone => 'Todos';

  @override
  String teamExtensionLine(String number) {
    return 'Extensión $number';
  }

  @override
  String get teamFavourite => 'Favorito';

  @override
  String get teamFavouriteFailed => 'No se pudo guardar el favorito. Inténtalo de nuevo.';

  @override
  String get teamFavourites => 'Favoritos';

  @override
  String get teamFavouritesOnly => 'Mostrar solo favoritos';

  @override
  String get teamLoadFailed => 'No se pudieron cargar los compañeros.';

  @override
  String get teamNobodyMatches => 'Nadie del equipo coincide.';

  @override
  String get teamNumbers => 'Números';

  @override
  String get teamPresenceOffline => 'Sin conexión';

  @override
  String get teamPresenceOnCall => 'En una llamada';

  @override
  String get teamPresenceOnHold => 'En espera';

  @override
  String get teamPresenceRinging => 'Sonando';

  @override
  String get teamQueueBreak => 'En pausa';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, nadie en espera';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count en espera';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active de $total activas';
  }

  @override
  String get teamSearch => 'Buscar en el equipo';

  @override
  String get teamStatusCustom1 => 'Comida';

  @override
  String get teamStatusCustom2 => 'Viaje de trabajo';

  @override
  String get teamStatusNote => 'Estado';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get today => 'Hoy';

  @override
  String get undo => 'Deshacer';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get voicemailAccessDenied => 'No tienes permiso para ver o cambiar este buzón.';

  @override
  String get voicemailActionFailed => 'No ha funcionado. Inténtalo de nuevo.';

  @override
  String get voicemailActiveGreeting => 'Saludo activo';

  @override
  String get voicemailAudioFailed => 'No se pudo reproducir la grabación. Inténtalo de nuevo.';

  @override
  String get voicemailAudioOutput => 'Salida de audio';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Salida de audio: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Desactivado: quien llama no puede dejar mensajes';

  @override
  String get voicemailBoxPicker => 'Buzón';

  @override
  String get voicemailCallBack => 'Devolver la llamada';

  @override
  String get voicemailChatUnavailable => 'No se pudo abrir el chat con esta persona.';

  @override
  String get voicemailColCaller => 'Llamante';

  @override
  String get voicemailColLength => 'Duración';

  @override
  String get voicemailColReceived => 'Recibido';

  @override
  String get voicemailDelete => 'Eliminar mensaje';

  @override
  String get voicemailDeletedDone => 'Se ha eliminado el mensaje.';

  @override
  String get voicemailDeliveryAttach => 'Un correo con la grabación';

  @override
  String get voicemailDeliveryAttachDelete => 'Un correo con la grabación y después eliminarla';

  @override
  String get voicemailDeliveryNone => 'Sin correo';

  @override
  String get voicemailDeliveryNotify => 'Un correo con un enlace';

  @override
  String get voicemailEarpiece => 'Auricular';

  @override
  String get voicemailEmptyFiltered => 'Ningún mensaje coincide con el filtro.';

  @override
  String get voicemailEmptyText => 'Aquí aparecen los mensajes para ti y los buzones que puedes escuchar.';

  @override
  String get voicemailEmptyTitle => 'No hay mensajes';

  @override
  String get voicemailFilterAll => 'Todos';

  @override
  String get voicemailFilterHeard => 'Escuchados';

  @override
  String get voicemailFilterNew => 'Nuevos';

  @override
  String get voicemailForward => 'Reenviar';

  @override
  String get voicemailForwardHint => 'El buzón recibe una copia; este conserva el mensaje.';

  @override
  String get voicemailForwardPick => 'Elige un buzón';

  @override
  String get voicemailForwardTitle => 'Reenviar el mensaje';

  @override
  String voicemailForwardedDone(String box) {
    return 'Se ha enviado una copia a $box.';
  }

  @override
  String get voicemailGreetingBusy => 'En una llamada';

  @override
  String get voicemailGreetingBusyHint => 'Suena mientras estás en otra llamada.';

  @override
  String get voicemailGreetingByPhone => 'Grabado por teléfono';

  @override
  String get voicemailGreetingDefault => 'Locución predeterminada';

  @override
  String get voicemailGreetingDelete => 'Eliminar saludo';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return '¿Eliminar el saludo $greeting? Volverá a sonar la locución predeterminada.';
  }

  @override
  String get voicemailGreetingDeleteTitle => '¿Eliminar este saludo?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Se ha eliminado el saludo $greeting.';
  }

  @override
  String get voicemailGreetingName => 'Tu nombre';

  @override
  String get voicemailGreetingNameHint => 'Se dice en la locución predeterminada en lugar del número.';

  @override
  String get voicemailGreetingTemporary => 'Temporal';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Suena en lugar de los demás mientras está activado, por ejemplo en vacaciones.';

  @override
  String get voicemailGreetingUnavailable => 'No disponible';

  @override
  String get voicemailGreetingUnavailableHint => 'Suena cuando nadie contesta o no hay ningún teléfono conectado.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Se ha guardado el saludo $greeting.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Subido';

  @override
  String get voicemailGreetingsFailed => 'No se han podido cargar los saludos.';

  @override
  String get voicemailGreetingsIntro =>
      'Quien llama oye un saludo antes del tono. Sin uno propio suena la locución predeterminada.';

  @override
  String get voicemailGroupAdmin => 'Buzón';

  @override
  String get voicemailGroupMenu => 'Menú de acceso';

  @override
  String get voicemailGroupMenuDesc => 'Marca *97 en un teléfono o llama desde fuera e introduce el buzón y su PIN.';

  @override
  String get voicemailGroupTemporary => 'Saludo temporal';

  @override
  String get voicemailHeadphones => 'Auriculares';

  @override
  String get voicemailLanguageDe => 'Alemán';

  @override
  String get voicemailLanguageDefault => 'Como el departamento';

  @override
  String get voicemailLanguageEn => 'Inglés';

  @override
  String get voicemailListFailed => 'No se han podido cargar los mensajes.';

  @override
  String get voicemailListen => 'Escuchar';

  @override
  String get voicemailLoadFailed => 'No se han podido cargar tus buzones.';

  @override
  String get voicemailLoadMore => 'Mostrar más';

  @override
  String get voicemailLockedUntil => 'Bloqueado tras PIN incorrectos hasta';

  @override
  String get voicemailMailAddressInvalid => 'Introduce una dirección de correo válida o déjala vacía.';

  @override
  String get voicemailMarkHeard => 'Marcar como escuchado';

  @override
  String get voicemailMarkNew => 'Marcar como nuevo';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX necesita el micrófono para grabar un saludo. Activa el micrófono para NeoPBX en los ajustes del teléfono e inténtalo de nuevo.';

  @override
  String voicemailNewCount(String count) {
    return '$count nuevas';
  }

  @override
  String get voicemailNoBox => 'Tu cuenta no tiene extensión, así que no tiene buzón.';

  @override
  String get voicemailNoForwardTargets => 'No hay otro buzón disponible para reenviar.';

  @override
  String get voicemailPause => 'Pausar';

  @override
  String get voicemailPinAgain => 'El mismo PIN otra vez';

  @override
  String get voicemailPinChange => 'Cambiar PIN…';

  @override
  String get voicemailPinChoose => 'Elegir un PIN…';

  @override
  String get voicemailPinInvalid => 'Introduce entre 4 y 12 dígitos.';

  @override
  String get voicemailPinMismatch => 'Los dos PIN no son iguales.';

  @override
  String get voicemailPinNew => 'PIN nuevo';

  @override
  String get voicemailPinRules =>
      'Solo dígitos, al menos cuatro. Se rechazan los dígitos repetidos, las secuencias como 1234 y el número de la extensión.';

  @override
  String get voicemailPinSave => 'Guardar PIN';

  @override
  String get voicemailPinSaved => 'Se ha guardado el PIN.';

  @override
  String get voicemailPinSetHelp => 'El buzón tiene un PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Sin PIN, el buzón solo se abre desde sus propios teléfonos.';

  @override
  String get voicemailPlay => 'Reproducir';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Velocidad de reproducción: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Grabar de nuevo';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Grabar $greeting';
  }

  @override
  String get voicemailRecording => 'Grabando';

  @override
  String get voicemailScrubPosition => 'Posición en el mensaje';

  @override
  String get voicemailSelectMessage => 'Selecciona un mensaje para escucharlo y leer la transcripción.';

  @override
  String get voicemailSetDelivery => 'Correo sobre mensajes nuevos';

  @override
  String get voicemailSetDeliveryHelp => 'Va a la dirección de abajo o, si no hay, a la de la cuenta.';

  @override
  String get voicemailSetEnabled => 'Quien llama puede dejar mensajes';

  @override
  String get voicemailSetEnabledHelp => 'Desactivado: nadie llega al buzón y la luz de mensajes queda apagada.';

  @override
  String get voicemailSetLanguage => 'Idioma de las locuciones';

  @override
  String get voicemailSetLanguageHelp => 'Lo que oyen quienes llaman y el menú de acceso.';

  @override
  String get voicemailSetLocked => 'Bloqueo';

  @override
  String get voicemailSetMailAddress => 'Dirección de correo';

  @override
  String get voicemailSetMailAddressHelp => 'Vacía: la dirección de tu cuenta.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Decir quién llamó antes de un mensaje';

  @override
  String get voicemailSetPlayReceivedAt => 'Decir cuándo llegó un mensaje';

  @override
  String get voicemailSetSkipPin => 'Sin PIN desde mis propios teléfonos';

  @override
  String get voicemailSetSkipPinHelp => '*97 en uno de tus dispositivos abre el buzón al momento.';

  @override
  String get voicemailSetTakeUnanswered => 'Atender las llamadas que nadie contesta';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Cuando ninguna regla de desvío toma una llamada sin respuesta, ocupada o sin teléfono, termina aquí.';

  @override
  String get voicemailSetTemporary => 'Reproducir el saludo temporal';

  @override
  String get voicemailSetTemporaryHelp => 'Quien llama lo oye en lugar de los otros saludos.';

  @override
  String get voicemailSetTemporaryMissing => 'Primero graba o sube un saludo temporal.';

  @override
  String get voicemailSettingsSaved => 'Ajustes del buzón guardados.';

  @override
  String get voicemailStateHeard => 'Escuchado';

  @override
  String get voicemailStateNew => 'Nuevo';

  @override
  String get voicemailTabGreetings => 'Saludos';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Buzón de voz, $count nuevas';
  }

  @override
  String get voicemailTabSettings => 'Ajustes';

  @override
  String get voicemailUnknownCaller => 'Llamante desconocido';

  @override
  String get voicemailUnlock => 'Terminar el bloqueo';

  @override
  String get voicemailUnlocked => 'El bloqueo ha terminado.';

  @override
  String get yesterday => 'Ayer';
}
