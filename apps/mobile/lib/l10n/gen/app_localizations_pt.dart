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
  String get commonCopied => 'Copiado para a área de transferência';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonNobodyMatches => 'Ninguém corresponde.';

  @override
  String get commonRefresh => 'Atualizar';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonToday => 'Hoje';

  @override
  String get commonYesterday => 'Ontem';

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
  String get queuesActionFailed => 'Não funcionou. Tente novamente.';

  @override
  String get queuesEndBreak => 'Terminar pausa';

  @override
  String get queuesLogInAll => 'Iniciar em todas';

  @override
  String get queuesLogOutAll => 'Terminar em todas';

  @override
  String get queuesLoggedIn => 'Com sessão iniciada';

  @override
  String queuesLoggedInTo(String name) {
    return 'Sessão iniciada em $name';
  }

  @override
  String get queuesMineFailed => 'Não foi possível carregar as suas filas.';

  @override
  String get queuesOnBreakSince => 'Em pausa desde';

  @override
  String get queuesStateAvailable => 'Livre';

  @override
  String get queuesStateBusy => 'Em chamada';

  @override
  String get queuesStateLoggedOut => 'Sem sessão';

  @override
  String get queuesStateOnBreak => 'Em pausa';

  @override
  String get queuesStateRinging => 'A tocar';

  @override
  String get queuesStateWrapUp => 'Pós-atendimento';

  @override
  String get queuesTakeBreak => 'Fazer uma pausa';

  @override
  String get queuesTitle => 'As minhas filas';

  @override
  String get recentAddContact => 'Adicionar aos contatos';

  @override
  String get recentAll => 'Todas';

  @override
  String get recentCallBack => 'Ligar de volta';

  @override
  String get recentContactsDenied =>
      'Permita o acesso aos contatos nas definições do telefone para guardar este número.';

  @override
  String get recentCopyNumber => 'Copiar número';

  @override
  String get recentDetailFailed => 'Não foi possível carregar os detalhes da chamada.';

  @override
  String get recentEarpiece => 'Auscultador';

  @override
  String get recentElsewhere => 'Atendida por outra pessoa';

  @override
  String get recentEmptyIncoming => 'Sem chamadas recebidas.';

  @override
  String get recentEmptyMissed => 'Sem chamadas perdidas.';

  @override
  String get recentEmptyOutgoing => 'Sem chamadas efetuadas.';

  @override
  String get recentEmptyText => 'As chamadas que fazes e atendes em qualquer dos teus dispositivos aparecem aqui.';

  @override
  String get recentEmptyTitle => 'Ainda sem chamadas';

  @override
  String get recentFactCall => 'Chamada';

  @override
  String get recentFactDevice => 'Dispositivo';

  @override
  String get recentFactLength => 'Duração';

  @override
  String get recentFactLine => 'Linha';

  @override
  String get recentFactQuality => 'Qualidade';

  @override
  String get recentFactQueue => 'Fila';

  @override
  String get recentFactWhen => 'Quando';

  @override
  String get recentHiddenNumber => 'Número oculto';

  @override
  String get recentIncoming => 'Recebida';

  @override
  String recentKindIncoming(String number) {
    return 'Recebida, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Recebida em $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Perdida, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Efetuada, $number';
  }

  @override
  String get recentLoadFailed => 'Não foi possível carregar as chamadas.';

  @override
  String get recentLoadMore => 'Carregar mais';

  @override
  String get recentMissed => 'Perdida';

  @override
  String get recentNoExtension => 'A sua conta ainda não tem extensão.';

  @override
  String get recentOpenDialPad => 'Abrir o teclado';

  @override
  String get recentOutgoing => 'Efetuada';

  @override
  String get recentPause => 'Pausar';

  @override
  String get recentPlay => 'Reproduzir';

  @override
  String get recentPlayerFailed => 'Não foi possível tocar o áudio.';

  @override
  String get recentPosition => 'Posição';

  @override
  String get recentQualityFair => 'Razoável';

  @override
  String get recentQualityGood => 'Boa';

  @override
  String get recentQualityPoor => 'Fraca';

  @override
  String get recentQualityReasonJitter => 'Ligação instável';

  @override
  String get recentQualityReasonLatency => 'Atraso elevado';

  @override
  String get recentQualityReasonNoAudio => 'Áudio perdido';

  @override
  String get recentQualityReasonPacketLoss => 'Perda de pacotes';

  @override
  String get recentRecordingForbidden => 'Não pode ouvir gravações neste servidor.';

  @override
  String get recentRecordingProcessing => 'A gravação está a ser preparada.';

  @override
  String get recentRecordingTitle => 'Gravação';

  @override
  String get recentSavedContact => 'Guardado nos contatos';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Interlocutor $channel';
  }

  @override
  String get recentSummaryTitle => 'Resumo';

  @override
  String get recentTranscribe => 'Transcrever';

  @override
  String get recentTranscriptLoadFailed => 'Não foi possível carregar a transcrição.';

  @override
  String get recentTranscriptNone => 'Não há transcrição.';

  @override
  String get recentTranscriptPending => 'A transcrição está a ser feita.';

  @override
  String get recentTranscriptSilent => 'Ninguém falou.';

  @override
  String get recentTranscriptTitle => 'Transcrição';

  @override
  String get record => 'Gravar';

  @override
  String get recoveryCode => 'Código de recuperação';

  @override
  String get settingsAbout => 'Acerca';

  @override
  String get settingsAppearance => 'Aspeto';

  @override
  String get settingsClose => 'Fechar definições';

  @override
  String get settingsGallery => 'Galeria de componentes';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLicences => 'Licenças';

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
  String get settingsSameAsPhone => 'Igual ao telefone';

  @override
  String get settingsSignInAgain => 'Iniciar sessão de novo';

  @override
  String get settingsTitle => 'Definições';

  @override
  String settingsVersion(String version) {
    return 'Versão $version';
  }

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
  String get statusDnd => 'Não incomodar';

  @override
  String get statusDndDetail => 'As chamadas vão para o correio de voz';

  @override
  String get statusTitle => 'O teu estado';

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
  String tabsRecentCount(String count) {
    return 'Recentes ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Recentes, $count perdidas';
  }

  @override
  String get tabsTeam => 'Equipa';

  @override
  String get tabsVoicemail => 'Correio de voz';

  @override
  String get teamAllDepartments => 'Todos os departamentos';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Departamento';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, extensão $number';
  }

  @override
  String get teamEmptyText => 'Os teus colegas e o estado deles aparecem aqui.';

  @override
  String get teamEmptyTitle => 'Sem colegas para mostrar';

  @override
  String get teamEveryone => 'Todos';

  @override
  String teamExtensionLine(String number) {
    return 'Extensão $number';
  }

  @override
  String get teamFavourite => 'Favorito';

  @override
  String get teamFavouriteFailed => 'Não foi possível guardar o favorito. Tente novamente.';

  @override
  String get teamFavourites => 'Favoritos';

  @override
  String get teamFavouritesOnly => 'Mostrar apenas favoritos';

  @override
  String get teamLoadFailed => 'Não foi possível carregar os colegas.';

  @override
  String get teamNobodyMatches => 'Ninguém na equipa corresponde.';

  @override
  String get teamNumbers => 'Números';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Em chamada';

  @override
  String get teamPresenceOnHold => 'Em espera';

  @override
  String get teamPresenceRinging => 'A tocar';

  @override
  String get teamQueueBreak => 'Em pausa';

  @override
  String get teamQueueNoneWaiting => 'Ninguém em espera';

  @override
  String teamQueueWaiting(String count) {
    return '$count em espera';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active de $total ativas';
  }

  @override
  String get teamSearch => 'Pesquisar na equipa';

  @override
  String get teamStatusCustom1 => 'Almoço';

  @override
  String get teamStatusCustom2 => 'Viagem de trabalho';

  @override
  String get teamStatusNote => 'Estado';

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
