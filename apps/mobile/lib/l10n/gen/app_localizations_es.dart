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
  String get commonDone => 'Listo';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String get commonNobodyMatches => 'Nadie coincide.';

  @override
  String get commonNone => 'Ninguno';

  @override
  String get commonOff => 'Desactivado';

  @override
  String get commonOn => 'Activado';

  @override
  String get commonReadOnlyPage => 'Puede ver esta página, pero no cambiarla.';

  @override
  String get commonRefresh => 'Actualizar';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get dayFriday => 'Viernes';

  @override
  String get dayMonday => 'Lunes';

  @override
  String get daySaturday => 'Sábado';

  @override
  String get daySunday => 'Domingo';

  @override
  String get dayThursday => 'Jueves';

  @override
  String get dayTuesday => 'Martes';

  @override
  String get dayWednesday => 'Miércoles';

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
  String get errorNetwork => 'No se pudo conectar con el servidor. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get errorNoPermission => 'No tiene permiso para hacer esto. Pídalo a un administrador.';

  @override
  String get errorTryAgain => 'Reintentar';

  @override
  String forwardingAllCallers(String when) {
    return '$when: todos los llamantes';
  }

  @override
  String get forwardingAllCallersShort => 'Todos los llamantes';

  @override
  String get forwardingBoxUnknown => 'Un buzón que no puedes ver';

  @override
  String get forwardingBusyNow => 'Ocupado';

  @override
  String get forwardingCallerPattern => 'Llamantes';

  @override
  String get forwardingCallerPatternHint =>
      'Un número, una extensión, anonymous, o dígitos con * al principio o al final. Vacío para todos los llamantes.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Llamantes: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Elegir un buzón';

  @override
  String get forwardingChooseExtension => 'Elige una extensión';

  @override
  String get forwardingColDays => 'Días';

  @override
  String get forwardingDaysEvery => 'Todos los días';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, de $from a $to';
  }

  @override
  String get forwardingDaysWeekdays => 'De lunes a viernes';

  @override
  String get forwardingDaysWeekend => 'Fin de semana';

  @override
  String get forwardingDid => 'Número llamado';

  @override
  String get forwardingDidHint => 'Solo llamadas a este número. Vacío para todas las llamadas.';

  @override
  String forwardingDidLine(String number) {
    return 'A $number';
  }

  @override
  String get forwardingDndNote =>
      'No molestar no hace sonar ningún dispositivo. Las llamadas van adonde dicen las reglas de abajo, o terminan.';

  @override
  String get forwardingDuration => 'Durante cuánto tiempo';

  @override
  String get forwardingDurationHint => 'Después, el estado vuelve al anterior.';

  @override
  String get forwardingDurationNone => 'Hasta que lo cambie';

  @override
  String get forwardingExceptionAdd => 'Añadir excepción';

  @override
  String get forwardingExceptionAddTitle => 'Añadir excepción';

  @override
  String get forwardingExceptionDelete => 'Eliminar';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '¿Eliminar la excepción $name? Sus llamadas vuelven a seguir las reglas del estado.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Eliminar excepción';

  @override
  String get forwardingExceptionDeleted => 'Excepción eliminada.';

  @override
  String get forwardingExceptionDestination => 'Adónde van las llamadas';

  @override
  String get forwardingExceptionEdit => 'Editar';

  @override
  String get forwardingExceptionEditTitle => 'Editar excepción';

  @override
  String get forwardingExceptionName => 'Nombre';

  @override
  String get forwardingExceptionNameHint => 'Para encontrarla de nuevo, por ejemplo Oficina de Hamburgo.';

  @override
  String get forwardingExceptionSave => 'Guardar excepción';

  @override
  String get forwardingExceptionSaved => 'Excepción guardada.';

  @override
  String get forwardingExceptionUnnamed => 'Sin nombre';

  @override
  String get forwardingExceptionsEmpty => 'No hay excepciones. Cada llamada sigue las reglas del estado.';

  @override
  String get forwardingExceptionsNote =>
      'Las excepciones van antes que las reglas del estado, en este orden. La primera que coincide con el llamante, el número y la hora toma la llamada.';

  @override
  String get forwardingExceptionsTitle => 'Excepciones';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: llamantes externos';
  }

  @override
  String get forwardingFrom => 'Desde';

  @override
  String get forwardingHoursInvalid => 'Escribe las dos horas, o ninguna, y que sean distintas.';

  @override
  String get forwardingHoursNote =>
      'Sin días, cuenta cada día. Sin horas, cuenta el día entero. Las horas van en la zona horaria del departamento.';

  @override
  String get forwardingHoursTitle => 'Días y horas';

  @override
  String get forwardingIgnoreRingGroups => 'Dejarme fuera de las llamadas a grupos de timbre';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: llamantes de esta centralita';
  }

  @override
  String get forwardingLoadFailed => 'No se pudo cargar.';

  @override
  String get forwardingMessage => 'Mensaje';

  @override
  String get forwardingMessageHint => 'Los demás lo ven junto a tu estado, por ejemplo Vuelvo a las 14:00.';

  @override
  String get forwardingMobileConfirm => 'Aceptar las llamadas en el móvil con 1';

  @override
  String get forwardingMobileConfirmHint =>
      'El móvil oye un tono y toma la llamada con 1. Si contesta el buzón del móvil, la llamada cuenta como no contestada.';

  @override
  String get forwardingMobileNumber => 'Número de móvil';

  @override
  String get forwardingMobileNumberHint =>
      'El número al que llama Mi móvil. La llamada sale como una que haces tú, con tu restricción de llamadas.';

  @override
  String get forwardingMobileTitle => 'Mi móvil';

  @override
  String get forwardingMultipleCalls => 'Aceptar más llamadas durante una llamada';

  @override
  String get forwardingMultipleCallsHint =>
      'Desactivado: mientras estás en una llamada, las nuevas siguen la regla de ocupado.';

  @override
  String get forwardingNameCustom1 => 'Nombre del primer estado propio';

  @override
  String get forwardingNameCustom2 => 'Nombre del segundo estado propio';

  @override
  String get forwardingNamesNote => 'Tus nombres para los dos estados propios. Vacío toma el nombre de la centralita.';

  @override
  String get forwardingNamesTitle => 'Nombres de los estados';

  @override
  String get forwardingNoExtension =>
      'Tu cuenta no tiene extensión, así que no tiene estado ni desvío. Pide una a un administrador.';

  @override
  String get forwardingPush => 'Avisar a las apps de las llamadas entrantes';

  @override
  String get forwardingQueues => 'Colas';

  @override
  String get forwardingQueuesHint => 'Qué hace este estado con tus sesiones en las colas.';

  @override
  String get forwardingQueuesKeep => 'Dejarlas como están';

  @override
  String get forwardingQueuesLogIn => 'Entrar en mis colas';

  @override
  String get forwardingQueuesLogOut => 'Salir de mis colas';

  @override
  String get forwardingRingDevices => 'Hacer sonar mis dispositivos';

  @override
  String get forwardingRingDevicesHint => 'Desactivado, cada llamada va enseguida a la regla de sin respuesta.';

  @override
  String get forwardingRingMobile => 'Hacer sonar mi móvil a la vez';

  @override
  String get forwardingRingMobileHint => 'Necesita un número de móvil abajo.';

  @override
  String get forwardingRingSeconds => 'Tiempo de timbre en segundos';

  @override
  String get forwardingRingSecondsHint =>
      'Cuánto suenan los dispositivos antes de que una llamada cuente como no contestada. 0 toma el tiempo de la extensión.';

  @override
  String get forwardingRingSecondsInvalid => 'El tiempo de timbre es 0 o de 5 a 600 segundos.';

  @override
  String get forwardingRulesNote =>
      'Elige un estado y di adónde van sus llamadas. Los llamantes de esta centralita y los externos pueden ir a sitios distintos.';

  @override
  String get forwardingRulesTitle => 'Desvío por estado';

  @override
  String get forwardingSameForAll => 'Igual para todos los llamantes';

  @override
  String get forwardingSave => 'Guardar desvío';

  @override
  String get forwardingSaveFailed => 'No se pudo guardar el desvío.';

  @override
  String get forwardingSaved => 'Desvío guardado.';

  @override
  String get forwardingSendTo => 'Enviar las llamadas a';

  @override
  String get forwardingStatusCustom1 => 'Almuerzo';

  @override
  String get forwardingStatusCustom2 => 'Viaje de trabajo';

  @override
  String get forwardingTargetBusy => 'Señal de ocupado';

  @override
  String get forwardingTargetExtension => 'Otra extensión';

  @override
  String get forwardingTargetExternal => 'Número externo';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'A una regla de $status le falta la extensión o el número.';
  }

  @override
  String get forwardingTargetMissing => 'Elige una extensión o escribe un número.';

  @override
  String get forwardingTargetMyMobile => 'Mi móvil';

  @override
  String get forwardingTargetNone => 'A ningún sitio, terminar la llamada';

  @override
  String get forwardingTargetVoicemail => 'Buzón de voz';

  @override
  String get forwardingTo => 'Hasta';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Hasta $at, luego $status';
  }

  @override
  String get forwardingWhenBusy => 'Si está ocupado';

  @override
  String get forwardingWhenBusyHint => 'Cuando no aceptas más llamadas o rechazas una.';

  @override
  String get forwardingWhenNoAnswer => 'Si nadie contesta';

  @override
  String get forwardingWhenNoAnswerHint => 'Tras el tiempo de timbre, o enseguida si no suena ningún dispositivo.';

  @override
  String get forwardingWhenUnregistered => 'Si no hay ningún dispositivo conectado';

  @override
  String get forwardingWhenUnregisteredHint => 'Cuando ninguno de tus teléfonos, apps o teléfonos web está conectado.';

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
  String get sessionsEmpty => 'No hay sesiones.';

  @override
  String get sessionsEnd => 'Cerrar';

  @override
  String get sessionsEndFailed => 'No se pudo cerrar la sesión.';

  @override
  String sessionsLastSeen(String time) {
    return 'Última actividad: $time';
  }

  @override
  String get sessionsLoadFailed => 'No se pudieron cargar las sesiones.';

  @override
  String get sessionsOwnNote => 'Dónde tiene sesión iniciada tu cuenta ahora.';

  @override
  String get sessionsSignOutEverywhere => 'Cerrar sesión en todas partes…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Se cierran todas las sesiones de tu cuenta, también esta. Después vuelves a iniciar sesión.';

  @override
  String sessionsStartedAt(String date) {
    return 'Inicio de sesión $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Inicio de sesión $date desde $ip';
  }

  @override
  String get sessionsTitle => 'Sesiones';

  @override
  String get sessionsUnknownDevice => 'Navegador desconocido';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsAllowNotifications => 'Permitir notificaciones';

  @override
  String get settingsAppLock => 'Bloqueo de la aplicación';

  @override
  String get settingsAppLock15m => '15 minutos';

  @override
  String get settingsAppLock1m => '1 minuto';

  @override
  String get settingsAppLock30m => '30 minutos';

  @override
  String get settingsAppLock5m => '5 minutos';

  @override
  String get settingsAppLockAfter => 'Bloquear después de';

  @override
  String get settingsAppLockHint =>
      'Bloquea la apertura de la aplicación con huella, reconocimiento facial o el bloqueo de pantalla del teléfono y oculta el contenido en el selector de aplicaciones. Las llamadas entrantes y las notificaciones siguen mostrándose.';

  @override
  String get settingsAppLockImmediately => 'De inmediato';

  @override
  String get settingsAppLockUnavailable =>
      'Configura primero la huella, el reconocimiento facial o el bloqueo de pantalla en los ajustes del teléfono.';

  @override
  String get settingsAppLockedReason => 'Desbloquear NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX está bloqueado';

  @override
  String get settingsAppUnlock => 'Desbloquear';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsCallWaiting => 'Llamada en espera';

  @override
  String get settingsCallWaitingHint => 'Permitir que suene una segunda llamada mientras estás en una llamada.';

  @override
  String get settingsCalls => 'Llamadas';

  @override
  String get settingsClose => 'Cerrar ajustes';

  @override
  String get settingsDefaultRoute => 'Salida de audio predeterminada';

  @override
  String get settingsDeviceOffline => 'Desconectado';

  @override
  String get settingsDeviceOnline => 'Conectado';

  @override
  String get settingsDevicesEmpty => 'No hay dispositivos registrados.';

  @override
  String get settingsDevicesHeading => 'Dispositivos registrados';

  @override
  String get settingsDevicesNoPermission =>
      'Solo los administradores pueden ver los dispositivos de este sistema telefónico.';

  @override
  String get settingsDiagnostics => 'Guardar diagnóstico';

  @override
  String get settingsDiagnosticsFailed => 'No se pudo guardar el archivo de diagnóstico.';

  @override
  String get settingsDiagnosticsHint => 'Escribe un archivo sin tokens, números de teléfono ni nombres.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnóstico guardado en $path.';
  }

  @override
  String get settingsForwarding => 'Desvío de llamadas';

  @override
  String get settingsForwardingTitle => 'Estado y desvío';

  @override
  String get settingsGallery => 'Galería de componentes';

  @override
  String get settingsInputLevel => 'Nivel de entrada';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLicences => 'Licencias';

  @override
  String get settingsLicencesNotices => 'Avisos de terceros';

  @override
  String get settingsLicencesPackages => 'Paquetes';

  @override
  String get settingsMoveDown => 'Bajar';

  @override
  String get settingsMoveUp => 'Subir';

  @override
  String get settingsNoiseDefault => 'Reducción de ruido por defecto';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotifyCalls => 'Llamadas entrantes';

  @override
  String get settingsNotifyCallsHint => 'Siempre activado para que no pierdas ninguna llamada.';

  @override
  String get settingsNotifyMessages => 'Mensajes';

  @override
  String get settingsNotifyMissed => 'Llamadas perdidas';

  @override
  String get settingsNotifyPermissionOff => 'Las notificaciones están desactivadas en los ajustes del teléfono.';

  @override
  String get settingsNotifyVoicemail => 'Buzón de voz';

  @override
  String get settingsOpenPhoneSettings => 'Abrir ajustes del teléfono';

  @override
  String get settingsPermissionDefault => 'Aún no se ha preguntado';

  @override
  String get settingsPermissionDenied => 'Bloqueadas';

  @override
  String get settingsPermissionGranted => 'Permitidas';

  @override
  String get settingsPhoneCallList => 'Mostrar llamadas en el historial del teléfono';

  @override
  String get settingsPhoneSystemActive => 'El teclado llama desde aquí';

  @override
  String get settingsPhoneSystemName => 'Nombre en este teléfono';

  @override
  String get settingsPhoneSystemRename => 'Cambiar nombre';

  @override
  String get settingsPhoneSystemRenameTitle => 'Cambiar nombre del sistema telefónico';

  @override
  String get settingsPlayTone => 'Reproducir el tono de llamada';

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
  String get settingsRingTone => 'Tono de llamada';

  @override
  String get settingsRingToneSystem => 'Predeterminado del teléfono';

  @override
  String get settingsRouteBluetooth => 'Bluetooth o auriculares';

  @override
  String get settingsRouteEarpiece => 'Teléfono';

  @override
  String get settingsRouteSpeaker => 'Altavoz';

  @override
  String get settingsRunSetup => 'Volver a ejecutar la configuración';

  @override
  String get settingsSameAsPhone => 'Igual que el teléfono';

  @override
  String get settingsSecurity => 'Seguridad';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: servidor $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versión no disponible';
  }

  @override
  String get settingsSessionsAndDevices => 'Sesiones y dispositivos';

  @override
  String get settingsSessionsThisPhone => 'Este teléfono';

  @override
  String get settingsSignInAgain => 'Volver a iniciar sesión';

  @override
  String get settingsSignOutPhone => 'Cerrar sesión en este teléfono';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Dejarás de recibir llamadas de $name en este teléfono hasta que vuelvas a iniciar sesión.';
  }

  @override
  String get settingsStopTest => 'Detener';

  @override
  String get settingsTestMic => 'Probar el micrófono';

  @override
  String get settingsTestSpeaker => 'Reproducir un tono de prueba';

  @override
  String get settingsTextSize => 'Tamaño del texto';

  @override
  String get settingsTextSizeHint => 'Sigue el ajuste de tamaño de texto del teléfono.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsToneBright => 'Brillante';

  @override
  String get settingsToneChord => 'Acorde';

  @override
  String get settingsToneClassic => 'Clásico';

  @override
  String get settingsToneSoft => 'Suave';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get settingsVibration => 'Vibración';

  @override
  String get setupAudioText => 'Di algo. La barra se mueve cuando el micrófono te escucha.';

  @override
  String get setupAudioTitle => 'Prueba el audio';

  @override
  String get setupMicAllow => 'Permitir micrófono';

  @override
  String get setupMicAllowed => 'Micrófono permitido.';

  @override
  String get setupMicText =>
      'NeoPBX necesita el micrófono para hacer y recibir llamadas. El audio solo se envía durante una llamada.';

  @override
  String get setupNotificationsAllowed => 'Notificaciones permitidas.';

  @override
  String get setupNotificationsText =>
      'NeoPBX usa notificaciones para avisarte de llamadas entrantes, mensajes y buzón de voz.';

  @override
  String get setupPlayTestSound => 'Reproducir sonido de prueba';

  @override
  String get setupSkip => 'Omitir';

  @override
  String get setupStart => 'Empezar';

  @override
  String setupStep(String current, String total) {
    return 'Paso $current de $total';
  }

  @override
  String get setupSystemText =>
      'Las llamadas del teclado salen por este sistema telefónico. Puedes añadir otro más tarde en Ajustes.';

  @override
  String get setupSystemTitle => 'Elige tu sistema telefónico';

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
  String get statusClear => 'Borrar estado';

  @override
  String get statusCustomTime => 'Elegir una hora';

  @override
  String get statusDnd => 'No molestar';

  @override
  String get statusDndDetail => 'Las llamadas van al buzón de voz';

  @override
  String get statusDuration1h => '1 hora';

  @override
  String get statusDuration2h => '2 horas';

  @override
  String get statusDuration30m => '30 minutos';

  @override
  String get statusDuration4h => '4 horas';

  @override
  String get statusDuration8h => '8 horas';

  @override
  String get statusNoRingDetail => 'Las llamadas no suenan en tus dispositivos';

  @override
  String get statusRevertTo => 'Luego volver a';

  @override
  String get statusSave => 'Guardar';

  @override
  String get statusTitle => 'Tu estado';

  @override
  String statusUntilShort(String time) {
    return 'hasta $time';
  }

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
