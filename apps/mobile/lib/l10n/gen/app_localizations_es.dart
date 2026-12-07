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
  String get chatEmptyText => 'Aquí aparecen los chats con tus compañeros y los mensajes de fuera.';

  @override
  String get chatEmptyTitle => 'Aún no hay conversaciones';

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
  String get recentQualityFair => 'Aceptable';

  @override
  String get recentQualityGood => 'Buena';

  @override
  String get recentQualityPoor => 'Baja';

  @override
  String get recentQualityReasonJitter => 'Conexión inestable';

  @override
  String get recentQualityReasonLatency => 'Retardo alto';

  @override
  String get recentQualityReasonNoAudio => 'Audio perdido';

  @override
  String get recentQualityReasonPacketLoss => 'Pérdida de paquetes';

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
  String get teamQueueNoneWaiting => 'Nadie en espera';

  @override
  String teamQueueWaiting(String count) {
    return '$count en espera';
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
  String get username => 'Nombre de usuario';

  @override
  String get voicemailEmptyText => 'Aquí aparecen los mensajes para ti y los buzones que puedes escuchar.';

  @override
  String get voicemailEmptyTitle => 'No hay mensajes';
}
