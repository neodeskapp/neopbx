// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get addAddress => 'Endereço';

  @override
  String get addChecking => 'A verificar o endereço';

  @override
  String get addErrorCertificate => 'O certificado deste endereço não é válido, por isso a app não se liga.';

  @override
  String get addErrorEmpty => 'Escreve primeiro o endereço.';

  @override
  String get addErrorHttp => 'A app só se liga por https.';

  @override
  String get addErrorInvalid => 'Isto não é um endereço. Escreve-o como pbx.example.com.';

  @override
  String get addErrorNetwork => 'Não é possível chegar ao endereço. Verifica-o e verifica a ligação.';

  @override
  String get addErrorNotNeopbx => 'Nenhum NeoPBX responde neste endereço.';

  @override
  String get addText => 'Escreve o endereço da tua central telefónica. O teu administrador pode dizer-te qual é.';

  @override
  String get answer => 'Atender';

  @override
  String get askFirst => 'Perguntar primeiro';

  @override
  String get audio => 'Áudio';

  @override
  String get backToCall => 'Voltar à chamada';

  @override
  String get barSettings => 'Definições';

  @override
  String barSystem(String name) {
    return 'Central telefónica: $name. Mudar';
  }

  @override
  String get call => 'Ligar';

  @override
  String get callAddNow => 'Adicionar à chamada';

  @override
  String get callAddPerson => 'Adicionar pessoa';

  @override
  String get callAddTitle => 'Adicionar uma pessoa à chamada';

  @override
  String callCalledYou(String number) {
    return 'Ligou-te de $number';
  }

  @override
  String get callControls => 'Controlos da chamada';

  @override
  String get callFindColleague => 'Procurar um colega';

  @override
  String get callGood => 'Boa ligação';

  @override
  String get callHangUp => 'Desligar';

  @override
  String callHeldRow(String name) {
    return '$name, em espera. Mudar para esta chamada';
  }

  @override
  String get callHereNow => 'Esta chamada está agora aqui';

  @override
  String get callHoldAnswer => 'Pôr em espera e atender';

  @override
  String callIncomingFrom(String name) {
    return 'Chamada recebida de $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'A entrar em $line';
  }

  @override
  String get callJoin => 'Juntar';

  @override
  String get callMicOpen => 'Abrir as definições do telefone';

  @override
  String get callMicText =>
      'O NeoPBX precisa do microfone para fazer e atender chamadas. Ativa Microfone para o NeoPBX nas definições do telefone e volta.';

  @override
  String get callMicTitle => 'Permitir o microfone';

  @override
  String get callMove => 'Mover esta chamada';

  @override
  String get callMoveBack => 'Trazer de volta para este telefone';

  @override
  String get callMoveCall => 'Mover chamada';

  @override
  String get callNoise => 'Supressão de ruído';

  @override
  String callNowOn(String device) {
    return 'Agora em $device';
  }

  @override
  String callOnHold(String time) {
    return 'Em espera $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Em $line de $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'A ligar de novo, $seconds s';
  }

  @override
  String get callReply => 'Responder com uma mensagem';

  @override
  String get callReplyBusy => 'Estou noutra chamada. Deixa uma mensagem, por favor.';

  @override
  String get callReplyChat => 'Podes enviar-me uma mensagem no chat?';

  @override
  String get callReplyLater => 'Ligo-te daqui a uns minutos.';

  @override
  String get callReplyOwn => 'Ou escreve a tua própria';

  @override
  String get callReplySend => 'Enviar e recusar';

  @override
  String callReplyTitle(String name) {
    return 'Responder a $name';
  }

  @override
  String get callResume => 'Retomar';

  @override
  String get callSecondCall => 'Segunda chamada';

  @override
  String get callSendNow => 'Transferir agora';

  @override
  String get callSendVoicemail => 'Enviar para o correio de voz';

  @override
  String get callSwap => 'Alternar';

  @override
  String get callTonesSent => 'Tons enviados';

  @override
  String get callTransfer => 'Transferir';

  @override
  String callTransferTitle(String name) {
    return 'Transferir $name';
  }

  @override
  String get callVideo => 'Vídeo';

  @override
  String get callWeak => 'Ligação fraca';

  @override
  String get callWeakNote => 'Ligação fraca: a tua rede está a perder áudio';

  @override
  String callWith(String name) {
    return 'Chamada com $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Ligaste a $number';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get chatEmptyText => 'Os chats com os teus colegas e as mensagens de fora aparecem aqui.';

  @override
  String get chatEmptyTitle => 'Ainda sem conversas';

  @override
  String get close => 'Fechar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonLoading => 'Carregando...';

  @override
  String get commonNobodyMatches => 'Ninguém corresponde.';

  @override
  String get commonNone => 'Nenhum';

  @override
  String get commonOff => 'Desativado';

  @override
  String get commonOn => 'Ativado';

  @override
  String get commonReadOnlyPage => 'Pode ver esta página, mas não a pode alterar.';

  @override
  String get commonRefresh => 'Atualizar';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get dayFriday => 'Sexta-feira';

  @override
  String get dayMonday => 'Segunda-feira';

  @override
  String get daySaturday => 'Sábado';

  @override
  String get daySunday => 'Domingo';

  @override
  String get dayThursday => 'Quinta-feira';

  @override
  String get dayTuesday => 'Terça-feira';

  @override
  String get dayWednesday => 'Quarta-feira';

  @override
  String get decline => 'Recusar';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ligar de novo a $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ligar a $name';
  }

  @override
  String get dialErase => 'Apagar o último carácter';

  @override
  String dialExtension(String number) {
    return 'Extensão $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ligar, preenche $name';
  }

  @override
  String get dialHash => 'Cardinal';

  @override
  String get dialNothingTyped => 'Nada escrito';

  @override
  String get dialPad => 'Teclado de marcação';

  @override
  String get dialPlaceholder => 'Escreve um nome ou número';

  @override
  String get dialPlus => 'Adicionar um sinal de mais';

  @override
  String get dialStar => 'Asterisco';

  @override
  String get errorNetwork => 'Não foi possível contactar o servidor. Verifique a ligação e tente novamente.';

  @override
  String get errorNoPermission => 'Não tem permissão para fazer isto. Peça a um administrador.';

  @override
  String get errorTryAgain => 'Tentar novamente';

  @override
  String forwardingAllCallers(String when) {
    return '$when: todos os chamadores';
  }

  @override
  String get forwardingAllCallersShort => 'Todos os chamadores';

  @override
  String get forwardingBoxUnknown => 'Uma caixa postal que você não pode ver';

  @override
  String get forwardingBusyNow => 'Ocupado';

  @override
  String get forwardingCallerPattern => 'Chamadores';

  @override
  String get forwardingCallerPatternHint =>
      'Um número, um ramal, anonymous, ou dígitos com * no início ou no fim. Vazio para todos os chamadores.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Chamadores: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Escolher uma caixa postal';

  @override
  String get forwardingChooseExtension => 'Escolha um ramal';

  @override
  String get forwardingColDays => 'Dias';

  @override
  String get forwardingDaysEvery => 'Todos os dias';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, das $from às $to';
  }

  @override
  String get forwardingDaysWeekdays => 'De segunda a sexta';

  @override
  String get forwardingDaysWeekend => 'Fim de semana';

  @override
  String get forwardingDid => 'Número chamado';

  @override
  String get forwardingDidHint => 'Só chamadas para este número. Vazio para todas as chamadas.';

  @override
  String forwardingDidLine(String number) {
    return 'Para $number';
  }

  @override
  String get forwardingDndNote =>
      'Não incomodar não faz tocar nenhum dispositivo. As chamadas vão para onde as regras abaixo dizem, ou terminam.';

  @override
  String get forwardingDuration => 'Durante quanto tempo';

  @override
  String get forwardingDurationHint => 'Depois deste tempo o status volta ao anterior.';

  @override
  String get forwardingDurationNone => 'Até eu o mudar';

  @override
  String get forwardingExceptionAdd => 'Adicionar exceção';

  @override
  String get forwardingExceptionAddTitle => 'Adicionar exceção';

  @override
  String get forwardingExceptionDelete => 'Eliminar';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Eliminar a exceção $name? As suas chamadas voltam a seguir as regras do status.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Eliminar exceção';

  @override
  String get forwardingExceptionDeleted => 'Exceção eliminada.';

  @override
  String get forwardingExceptionDestination => 'Para onde vão as chamadas';

  @override
  String get forwardingExceptionEdit => 'Editar';

  @override
  String get forwardingExceptionEditTitle => 'Editar exceção';

  @override
  String get forwardingExceptionName => 'Nome';

  @override
  String get forwardingExceptionNameHint => 'Para a encontrar de novo, por exemplo Escritório de Hamburgo.';

  @override
  String get forwardingExceptionSave => 'Guardar exceção';

  @override
  String get forwardingExceptionSaved => 'Exceção guardada.';

  @override
  String get forwardingExceptionUnnamed => 'Sem nome';

  @override
  String get forwardingExceptionsEmpty => 'Sem exceções. Cada chamada segue as regras do status.';

  @override
  String get forwardingExceptionsNote =>
      'As exceções vêm antes das regras do status, por esta ordem. A primeira que corresponde ao chamador, ao número e à hora fica com a chamada.';

  @override
  String get forwardingExceptionsTitle => 'Exceções';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: chamadores externos';
  }

  @override
  String get forwardingFrom => 'Das';

  @override
  String get forwardingHoursInvalid => 'Indique as duas horas, ou nenhuma, e duas horas diferentes.';

  @override
  String get forwardingHoursNote =>
      'Sem dias, conta todos os dias. Sem horas, conta o dia inteiro. As horas estão no fuso horário do departamento.';

  @override
  String get forwardingHoursTitle => 'Dias e horas';

  @override
  String get forwardingIgnoreRingGroups => 'Deixar-me fora das chamadas para grupos de toque';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: chamadores desta central';
  }

  @override
  String get forwardingLoadFailed => 'Não foi possível carregar.';

  @override
  String get forwardingMessage => 'Mensagem';

  @override
  String get forwardingMessageHint => 'Os outros veem-na junto ao seu status, por exemplo Volto às 14h.';

  @override
  String get forwardingMobileConfirm => 'Aceitar chamadas no telemóvel com 1';

  @override
  String get forwardingMobileConfirmHint =>
      'O telemóvel ouve um tom e aceita a chamada com 1. Se o correio de voz do telemóvel atender, a chamada conta como não atendida.';

  @override
  String get forwardingMobileNumber => 'Número de telemóvel';

  @override
  String get forwardingMobileNumberHint =>
      'O número para que O meu telemóvel liga. A chamada sai como uma que você faz, com o seu bloqueio de chamadas.';

  @override
  String get forwardingMobileTitle => 'O meu telemóvel';

  @override
  String get forwardingMultipleCalls => 'Aceitar mais chamadas durante uma chamada';

  @override
  String get forwardingMultipleCallsHint =>
      'Desligado: enquanto está numa chamada, as novas seguem a regra de ocupado.';

  @override
  String get forwardingNameCustom1 => 'Nome do primeiro status próprio';

  @override
  String get forwardingNameCustom2 => 'Nome do segundo status próprio';

  @override
  String get forwardingNamesNote => 'Os seus nomes para os dois status próprios. Vazio usa o nome da central.';

  @override
  String get forwardingNamesTitle => 'Nomes dos status';

  @override
  String get forwardingNoExtension =>
      'A sua conta não tem ramal, por isso não tem status nem reencaminhamento. Peça um a um administrador.';

  @override
  String get forwardingPush => 'Avisar as apps de chamadas recebidas';

  @override
  String get forwardingQueues => 'Filas';

  @override
  String get forwardingQueuesHint => 'O que este status faz às suas entradas nas filas.';

  @override
  String get forwardingQueuesKeep => 'Deixar como estão';

  @override
  String get forwardingQueuesLogIn => 'Entrar nas minhas filas';

  @override
  String get forwardingQueuesLogOut => 'Sair das minhas filas';

  @override
  String get forwardingRingDevices => 'Fazer tocar os meus dispositivos';

  @override
  String get forwardingRingDevicesHint => 'Desligado, cada chamada vai logo para a regra de sem resposta.';

  @override
  String get forwardingRingMobile => 'Fazer tocar o meu telemóvel ao mesmo tempo';

  @override
  String get forwardingRingMobileHint => 'Precisa de um número de telemóvel abaixo.';

  @override
  String get forwardingRingSeconds => 'Tempo de toque em segundos';

  @override
  String get forwardingRingSecondsHint =>
      'Quanto tempo os dispositivos tocam antes de uma chamada contar como não atendida. 0 usa o tempo do ramal.';

  @override
  String get forwardingRingSecondsInvalid => 'O tempo de toque é 0 ou de 5 a 600 segundos.';

  @override
  String get forwardingRulesNote =>
      'Escolha um status e diga para onde vão as suas chamadas. Os chamadores desta central e os externos podem ir para sítios diferentes.';

  @override
  String get forwardingRulesTitle => 'Reencaminhamento por status';

  @override
  String get forwardingSameForAll => 'Igual para todos os chamadores';

  @override
  String get forwardingSave => 'Guardar reencaminhamento';

  @override
  String get forwardingSaveFailed => 'Não foi possível guardar o reencaminhamento.';

  @override
  String get forwardingSaved => 'Reencaminhamento guardado.';

  @override
  String get forwardingSendTo => 'Enviar as chamadas para';

  @override
  String get forwardingStatusCustom1 => 'Almoço';

  @override
  String get forwardingStatusCustom2 => 'Viagem de trabalho';

  @override
  String get forwardingTargetBusy => 'Sinal de ocupado';

  @override
  String get forwardingTargetExtension => 'Outro ramal';

  @override
  String get forwardingTargetExternal => 'Número externo';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Falta o ramal ou o número numa regra de $status.';
  }

  @override
  String get forwardingTargetMissing => 'Escolha um ramal ou indique um número.';

  @override
  String get forwardingTargetMyMobile => 'O meu telemóvel';

  @override
  String get forwardingTargetNone => 'Para nenhum lado, terminar a chamada';

  @override
  String get forwardingTargetVoicemail => 'Correio de voz';

  @override
  String get forwardingTo => 'Às';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Até $at, depois $status';
  }

  @override
  String get forwardingWhenBusy => 'Se ocupado';

  @override
  String get forwardingWhenBusyHint => 'Quando não aceita mais chamadas ou recusa uma.';

  @override
  String get forwardingWhenNoAnswer => 'Se ninguém atender';

  @override
  String get forwardingWhenNoAnswerHint => 'Depois do tempo de toque, ou logo se nenhum dispositivo tocar.';

  @override
  String get forwardingWhenUnregistered => 'Se nenhum dispositivo estiver ligado';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Quando nenhum dos seus telefones, apps ou telefones web tem sessão iniciada.';

  @override
  String get hold => 'Em espera';

  @override
  String get keypad => 'Teclado';

  @override
  String get microphone => 'Microfone';

  @override
  String get mute => 'Silenciar';

  @override
  String get password => 'Palavra-passe';

  @override
  String get recentEmptyText => 'As chamadas que fazes e atendes em qualquer dos teus dispositivos aparecem aqui.';

  @override
  String get recentEmptyTitle => 'Ainda sem chamadas';

  @override
  String get recentOpenDialPad => 'Abrir o teclado';

  @override
  String get record => 'Gravar';

  @override
  String get recoveryCode => 'Código de recuperação';

  @override
  String get sessionsEmpty => 'Não há sessões.';

  @override
  String get sessionsEnd => 'Terminar';

  @override
  String get sessionsEndFailed => 'Não foi possível terminar a sessão.';

  @override
  String sessionsLastSeen(String time) {
    return 'Última atividade: $time';
  }

  @override
  String get sessionsLoadFailed => 'Não foi possível carregar as sessões.';

  @override
  String get sessionsOwnNote => 'Onde a sua conta tem sessão iniciada agora.';

  @override
  String get sessionsSignOutEverywhere => 'Terminar sessão em todo o lado…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Todas as sessões da sua conta terminam, também esta. Depois inicia sessão novamente.';

  @override
  String sessionsStartedAt(String date) {
    return 'Sessão iniciada $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Sessão iniciada $date a partir de $ip';
  }

  @override
  String get sessionsTitle => 'Sessões';

  @override
  String get sessionsUnknownDevice => 'Navegador desconhecido';

  @override
  String get settingsAbout => 'Acerca';

  @override
  String get settingsAllowNotifications => 'Permitir notificações';

  @override
  String get settingsAppLock => 'Bloqueio da aplicação';

  @override
  String get settingsAppLock15m => '15 minutos';

  @override
  String get settingsAppLock1m => '1 minuto';

  @override
  String get settingsAppLock30m => '30 minutos';

  @override
  String get settingsAppLock5m => '5 minutos';

  @override
  String get settingsAppLockAfter => 'Bloquear após';

  @override
  String get settingsAppLockHint =>
      'Bloqueia a abertura da aplicação com impressão digital, reconhecimento facial ou o bloqueio de ecrã do telefone e oculta o conteúdo no alternador de aplicações. As chamadas recebidas e as notificações continuam a aparecer.';

  @override
  String get settingsAppLockImmediately => 'Imediatamente';

  @override
  String get settingsAppLockUnavailable =>
      'Configura primeiro a impressão digital, o reconhecimento facial ou o bloqueio de ecrã nas definições do telefone.';

  @override
  String get settingsAppLockedReason => 'Desbloquear o NeoPBX';

  @override
  String get settingsAppLockedTitle => 'O NeoPBX está bloqueado';

  @override
  String get settingsAppUnlock => 'Desbloquear';

  @override
  String get settingsAppearance => 'Aspeto';

  @override
  String get settingsCallWaiting => 'Chamada em espera';

  @override
  String get settingsCallWaitingHint => 'Permitir que uma segunda chamada toque durante uma chamada.';

  @override
  String get settingsCalls => 'Chamadas';

  @override
  String get settingsClose => 'Fechar definições';

  @override
  String get settingsDefaultRoute => 'Saída de áudio predefinida';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Sem dispositivos registados.';

  @override
  String get settingsDevicesHeading => 'Dispositivos registados';

  @override
  String get settingsDevicesNoPermission =>
      'Apenas administradores podem ver os dispositivos deste sistema telefónico.';

  @override
  String get settingsDiagnostics => 'Guardar diagnóstico';

  @override
  String get settingsDiagnosticsFailed => 'Não foi possível guardar o ficheiro de diagnóstico.';

  @override
  String get settingsDiagnosticsHint => 'Escreve um ficheiro sem tokens, números de telefone nem nomes.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnóstico guardado em $path.';
  }

  @override
  String get settingsForwarding => 'Reencaminhamento';

  @override
  String get settingsForwardingTitle => 'Estado e reencaminhamento';

  @override
  String get settingsGallery => 'Galeria de componentes';

  @override
  String get settingsInputLevel => 'Nível de entrada';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLicences => 'Licenças';

  @override
  String get settingsLicencesNotices => 'Avisos de terceiros';

  @override
  String get settingsLicencesPackages => 'Pacotes';

  @override
  String get settingsMoveDown => 'Mover para baixo';

  @override
  String get settingsMoveUp => 'Mover para cima';

  @override
  String get settingsNoiseDefault => 'Redução de ruído por predefinição';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsNotifyCalls => 'Chamadas recebidas';

  @override
  String get settingsNotifyCallsHint => 'Sempre ativo para não perderes nenhuma chamada.';

  @override
  String get settingsNotifyMessages => 'Mensagens';

  @override
  String get settingsNotifyMissed => 'Chamadas não atendidas';

  @override
  String get settingsNotifyPermissionOff => 'As notificações estão desativadas nas definições do telefone.';

  @override
  String get settingsNotifyVoicemail => 'Correio de voz';

  @override
  String get settingsOpenPhoneSettings => 'Abrir definições do telefone';

  @override
  String get settingsPermissionDefault => 'Ainda não perguntado';

  @override
  String get settingsPermissionDenied => 'Bloqueadas';

  @override
  String get settingsPermissionGranted => 'Permitidas';

  @override
  String get settingsPhoneCallList => 'Mostrar chamadas no histórico do telefone';

  @override
  String get settingsPhoneSystemActive => 'O teclado liga a partir daqui';

  @override
  String get settingsPhoneSystemName => 'Nome neste telefone';

  @override
  String get settingsPhoneSystemRename => 'Renomear';

  @override
  String get settingsPhoneSystemRenameTitle => 'Renomear sistema telefónico';

  @override
  String get settingsPlayTone => 'Reproduzir o toque';

  @override
  String get settingsRemove => 'Remover deste telefone';

  @override
  String get settingsRemoveText =>
      'A app termina a sessão e esquece esta central. Podes adicioná-la de novo mais tarde.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get settingsRingTone => 'Toque';

  @override
  String get settingsRingToneSystem => 'Predefinição do telefone';

  @override
  String get settingsRouteBluetooth => 'Bluetooth ou auscultadores';

  @override
  String get settingsRouteEarpiece => 'Telefone';

  @override
  String get settingsRouteSpeaker => 'Altifalante';

  @override
  String get settingsRunSetup => 'Executar configuração novamente';

  @override
  String get settingsSameAsPhone => 'Igual ao telefone';

  @override
  String get settingsSecurity => 'Segurança';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: servidor $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versão indisponível';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessões e dispositivos';

  @override
  String get settingsSessionsThisPhone => 'Este telefone';

  @override
  String get settingsSignInAgain => 'Iniciar sessão de novo';

  @override
  String get settingsSignOutPhone => 'Terminar sessão neste telefone';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Deixas de receber chamadas de $name neste telefone até iniciares sessão novamente.';
  }

  @override
  String get settingsStopTest => 'Parar';

  @override
  String get settingsTestMic => 'Testar o microfone';

  @override
  String get settingsTestSpeaker => 'Reproduzir um som de teste';

  @override
  String get settingsTextSize => 'Tamanho do texto';

  @override
  String get settingsTextSizeHint => 'Segue a definição de tamanho de texto do telefone.';

  @override
  String get settingsTitle => 'Definições';

  @override
  String get settingsToneBright => 'Vivo';

  @override
  String get settingsToneChord => 'Acorde';

  @override
  String get settingsToneClassic => 'Clássico';

  @override
  String get settingsToneSoft => 'Suave';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get settingsVibration => 'Vibração';

  @override
  String get setupAudioText => 'Diz algo. A barra move-se quando o microfone te ouve.';

  @override
  String get setupAudioTitle => 'Testa o áudio';

  @override
  String get setupMicAllow => 'Permitir microfone';

  @override
  String get setupMicAllowed => 'Microfone permitido.';

  @override
  String get setupMicText =>
      'O NeoPBX precisa do microfone para fazer e atender chamadas. O áudio só é enviado durante uma chamada.';

  @override
  String get setupNotificationsAllowed => 'Notificações permitidas.';

  @override
  String get setupNotificationsText =>
      'O NeoPBX usa notificações para te avisar de chamadas recebidas, mensagens e correio de voz.';

  @override
  String get setupPlayTestSound => 'Reproduzir som de teste';

  @override
  String get setupSkip => 'Ignorar';

  @override
  String get setupStart => 'Começar';

  @override
  String setupStep(String current, String total) {
    return 'Passo $current de $total';
  }

  @override
  String get setupSystemText =>
      'As chamadas do teclado passam por este sistema telefónico. Podes adicionar outro mais tarde nas Definições.';

  @override
  String get setupSystemTitle => 'Escolhe o teu sistema telefónico';

  @override
  String get signIn => 'Entrar';

  @override
  String get signInCode => 'Código';

  @override
  String get signInCodeText =>
      'Abre a tua app de autenticação e introduz os seis dígitos que ela mostra para esta central.';

  @override
  String get signInCodeTitle => 'Introduz o código';

  @override
  String get signInErrorUnknown => 'Algo correu mal. Tenta de novo.';

  @override
  String get signInMustEnrol =>
      'A tua central pede primeiro um segundo fator. Configura-o na consola web e depois inicia sessão aqui.';

  @override
  String get signInOtherAddress => 'Usar outro endereço';

  @override
  String signInProvider(String name) {
    return 'Iniciar sessão com $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'O início de sessão através de $name não terminou.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Esta central ainda não consegue iniciar a sessão da app através de $name. Inicia sessão com a tua palavra-passe ou fala com o teu administrador.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Iniciar sessão em $name';
  }

  @override
  String get signInUseAppCode => 'Usar o código da app';

  @override
  String get signInUseRecovery => 'Usar um código de recuperação';

  @override
  String get signOut => 'Terminar sessão';

  @override
  String get speaker => 'Altifalante';

  @override
  String get statusAvailable => 'Disponível';

  @override
  String get statusAvailableDetail => 'As chamadas tocam em todos os teus dispositivos';

  @override
  String get statusAway => 'Ausente';

  @override
  String get statusAwayDetail => 'As chamadas continuam a tocar, a equipa vê que estás ausente';

  @override
  String statusChange(String status) {
    return 'O teu estado: $status. Mudar estado';
  }

  @override
  String get statusClear => 'Limpar estado';

  @override
  String get statusCustomTime => 'Escolher hora';

  @override
  String get statusDnd => 'Não incomodar';

  @override
  String get statusDndDetail => 'As chamadas vão para o correio de voz';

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
  String get statusNoRingDetail => 'As chamadas não tocam nos teus dispositivos';

  @override
  String get statusRevertTo => 'Depois voltar para';

  @override
  String get statusSave => 'Guardar';

  @override
  String get statusTitle => 'O teu estado';

  @override
  String statusUntilShort(String time) {
    return 'até $time';
  }

  @override
  String get systemsAdd => 'Adicionar uma central telefónica';

  @override
  String systemsDetail(String name, String number) {
    return '$name, extensão $number';
  }

  @override
  String get systemsHeading => 'Centrais telefónicas';

  @override
  String get systemsSignedOut => 'Sessão terminada';

  @override
  String get systemsTitle => 'Central telefónica';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recentes';

  @override
  String get tabsTeam => 'Equipa';

  @override
  String get tabsVoicemail => 'Correio de voz';

  @override
  String get teamEmptyText => 'Os teus colegas e o estado deles aparecem aqui.';

  @override
  String get teamEmptyTitle => 'Sem colegas para mostrar';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get voicemailEmptyText => 'As mensagens para ti e as caixas que podes ouvir aparecem aqui.';

  @override
  String get voicemailEmptyTitle => 'Sem mensagens';
}
