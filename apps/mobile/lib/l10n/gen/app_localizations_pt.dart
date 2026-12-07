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
  String get callControls => 'Controles da chamada';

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
  String get callWeakDelay => 'Conexão fraca: sua voz chega atrasada';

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
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Casa';

  @override
  String get contactKindMobile => 'Telemóvel';

  @override
  String get contactKindOther => 'Outro';

  @override
  String get contactKindWork => 'Trabalho';

  @override
  String get decline => 'Recusar';

  @override
  String get deleteLabel => 'Excluir';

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
  String get dialPad => 'Teclado de discagem';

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
  String get mute => 'Mudo';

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
  String get readOnlyPage => 'Pode ver esta página, mas não a pode alterar.';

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
  String get refresh => 'Atualizar';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get save => 'Guardar';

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
  String get speechMakeTranscript => 'Transcrever';

  @override
  String get speechMakeTranscriptAgain => 'Transcrever de novo';

  @override
  String get speechSummaryPending => 'O resumo está a ser escrito.';

  @override
  String get speechSummaryTitle => 'Resumo';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Sem transcrição: $reason';
  }

  @override
  String get speechTranscriptPending => 'A transcrição está a ser feita.';

  @override
  String get speechTranscriptSilent => 'Ninguém falou.';

  @override
  String get speechTranscriptTitle => 'Transcrição';

  @override
  String get statusActive => 'Ativa';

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
  String get stop => 'Parar';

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
  String teamQueueNoneWaiting(String state) {
    return '$state, ninguém em espera';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count em espera';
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
  String get today => 'Hoje';

  @override
  String get undo => 'Anular';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get voicemailAccessDenied => 'Não tens permissão para ver ou alterar esta caixa de correio de voz.';

  @override
  String get voicemailActionFailed => 'Não funcionou. Tente de novo.';

  @override
  String get voicemailActiveGreeting => 'Saudação ativa';

  @override
  String get voicemailAudioFailed => 'Não foi possível reproduzir a gravação. Tenta novamente.';

  @override
  String get voicemailAudioOutput => 'Saída de áudio';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Saída de áudio: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Desligada: quem liga não pode deixar mensagens';

  @override
  String get voicemailBoxPicker => 'Caixa postal';

  @override
  String get voicemailCallBack => 'Retornar a ligação';

  @override
  String get voicemailChatUnavailable => 'Não foi possível abrir o chat com este colega.';

  @override
  String get voicemailColCaller => 'Quem ligou';

  @override
  String get voicemailColLength => 'Duração';

  @override
  String get voicemailColReceived => 'Recebida';

  @override
  String get voicemailDelete => 'Excluir mensagem';

  @override
  String get voicemailDeletedDone => 'A mensagem foi excluída.';

  @override
  String get voicemailDeliveryAttach => 'Um e-mail com a gravação';

  @override
  String get voicemailDeliveryAttachDelete => 'Um e-mail com a gravação e depois excluí-la';

  @override
  String get voicemailDeliveryNone => 'Nenhum e-mail';

  @override
  String get voicemailDeliveryNotify => 'Um e-mail com um link';

  @override
  String get voicemailEarpiece => 'Auscultador';

  @override
  String get voicemailEmptyFiltered => 'Nenhuma mensagem corresponde ao filtro.';

  @override
  String get voicemailEmptyText => 'As mensagens para ti e as caixas que podes ouvir aparecem aqui.';

  @override
  String get voicemailEmptyTitle => 'Sem mensagens';

  @override
  String get voicemailFilterAll => 'Todas';

  @override
  String get voicemailFilterHeard => 'Ouvidas';

  @override
  String get voicemailFilterNew => 'Novas';

  @override
  String get voicemailForward => 'Encaminhar';

  @override
  String get voicemailForwardHint => 'A caixa postal recebe uma cópia; esta mantém a mensagem.';

  @override
  String get voicemailForwardPick => 'Escolha uma caixa postal';

  @override
  String get voicemailForwardTitle => 'Encaminhar a mensagem';

  @override
  String voicemailForwardedDone(String box) {
    return 'Uma cópia foi para $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Em ligação';

  @override
  String get voicemailGreetingBusyHint => 'Toca enquanto você está em outra ligação.';

  @override
  String get voicemailGreetingByPhone => 'Gravada pelo telefone';

  @override
  String get voicemailGreetingDefault => 'Mensagem padrão';

  @override
  String get voicemailGreetingDelete => 'Excluir saudação';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Excluir a saudação $greeting? A mensagem padrão volta a tocar.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Excluir esta saudação?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'A saudação $greeting foi excluída.';
  }

  @override
  String get voicemailGreetingName => 'Seu nome';

  @override
  String get voicemailGreetingNameHint => 'Falado na mensagem padrão no lugar do número.';

  @override
  String get voicemailGreetingTemporary => 'Temporária';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Toca no lugar das outras enquanto estiver ligada, por exemplo nas férias.';

  @override
  String get voicemailGreetingUnavailable => 'Indisponível';

  @override
  String get voicemailGreetingUnavailableHint => 'Toca quando ninguém atende ou nenhum telefone está online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'A saudação $greeting foi salva.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Enviada';

  @override
  String get voicemailGreetingsFailed => 'Não foi possível carregar as saudações.';

  @override
  String get voicemailGreetingsIntro =>
      'Quem liga ouve uma saudação antes do sinal. Sem uma sua, toca a mensagem padrão.';

  @override
  String get voicemailGroupAdmin => 'Caixa postal';

  @override
  String get voicemailGroupMenu => 'Menu de acesso';

  @override
  String get voicemailGroupMenuDesc => 'Disque *97 num telefone, ou ligue de fora e informe a caixa postal e o PIN.';

  @override
  String get voicemailGroupTemporary => 'Saudação temporária';

  @override
  String get voicemailHeadphones => 'Auscultadores';

  @override
  String get voicemailLanguageDe => 'Alemão';

  @override
  String get voicemailLanguageDefault => 'Como o departamento';

  @override
  String get voicemailLanguageEn => 'Inglês';

  @override
  String get voicemailListFailed => 'Não foi possível carregar as mensagens.';

  @override
  String get voicemailListen => 'Ouvir';

  @override
  String get voicemailLoadFailed => 'Não foi possível carregar suas caixas postais.';

  @override
  String get voicemailLoadMore => 'Mostrar mais';

  @override
  String get voicemailLockedUntil => 'Bloqueada após PINs errados até';

  @override
  String get voicemailMailAddressInvalid => 'Introduz um endereço de e-mail válido ou deixa em branco.';

  @override
  String get voicemailMarkHeard => 'Marcar como ouvida';

  @override
  String get voicemailMarkNew => 'Marcar como nova';

  @override
  String get voicemailMicDeniedText =>
      'O NeoPBX precisa do microfone para gravar uma saudação. Ativa o Microfone para o NeoPBX nas definições do telefone e tenta novamente.';

  @override
  String voicemailNewCount(String count) {
    return '$count novas';
  }

  @override
  String get voicemailNoBox => 'Sua conta não tem ramal, então não tem caixa postal.';

  @override
  String get voicemailNoForwardTargets => 'Não há outra caixa disponível para reencaminhar.';

  @override
  String get voicemailPause => 'Pausar';

  @override
  String get voicemailPinAgain => 'O mesmo PIN de novo';

  @override
  String get voicemailPinChange => 'Alterar PIN…';

  @override
  String get voicemailPinChoose => 'Escolher um PIN…';

  @override
  String get voicemailPinInvalid => 'Introduz entre 4 e 12 dígitos.';

  @override
  String get voicemailPinMismatch => 'Os dois PINs não são iguais.';

  @override
  String get voicemailPinNew => 'Novo PIN';

  @override
  String get voicemailPinRules =>
      'Só dígitos, pelo menos quatro. Dígitos repetidos, sequências como 1234 e o número do ramal são recusados.';

  @override
  String get voicemailPinSave => 'Salvar PIN';

  @override
  String get voicemailPinSaved => 'O PIN foi salvo.';

  @override
  String get voicemailPinSetHelp => 'A caixa postal tem um PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Sem PIN, a caixa postal só abre a partir dos seus próprios telefones.';

  @override
  String get voicemailPlay => 'Reproduzir';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Velocidade de reprodução: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Gravar novamente';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Gravar $greeting';
  }

  @override
  String get voicemailRecording => 'A gravar';

  @override
  String get voicemailScrubPosition => 'Posição na mensagem';

  @override
  String get voicemailSelectMessage => 'Seleciona uma mensagem para ouvir e ler a transcrição.';

  @override
  String get voicemailSetDelivery => 'E-mail sobre novas mensagens';

  @override
  String get voicemailSetDeliveryHelp => 'Vai para o endereço abaixo, senão para o endereço da conta.';

  @override
  String get voicemailSetEnabled => 'Quem liga pode deixar mensagens';

  @override
  String get voicemailSetEnabledHelp => 'Desligado: ninguém chega à caixa postal e a luz de mensagem fica apagada.';

  @override
  String get voicemailSetLanguage => 'Idioma das mensagens faladas';

  @override
  String get voicemailSetLanguageHelp => 'O que quem liga e o menu de acesso ouvem.';

  @override
  String get voicemailSetLocked => 'Bloqueio';

  @override
  String get voicemailSetMailAddress => 'Endereço de e-mail';

  @override
  String get voicemailSetMailAddressHelp => 'Vazio: o endereço da sua conta.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Dizer quem ligou antes de uma mensagem';

  @override
  String get voicemailSetPlayReceivedAt => 'Dizer quando uma mensagem chegou';

  @override
  String get voicemailSetSkipPin => 'Sem PIN nos meus próprios telefones';

  @override
  String get voicemailSetSkipPinHelp => '*97 num dos seus dispositivos abre a caixa postal na hora.';

  @override
  String get voicemailSetTakeUnanswered => 'Receber ligações não atendidas';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Quando nenhuma regra de desvio pega uma ligação não atendida, ocupada ou sem telefone, ela termina aqui.';

  @override
  String get voicemailSetTemporary => 'Tocar a saudação temporária';

  @override
  String get voicemailSetTemporaryHelp => 'Quem liga a ouve no lugar das outras saudações.';

  @override
  String get voicemailSetTemporaryMissing => 'Primeiro grave ou envie uma saudação temporária.';

  @override
  String get voicemailSettingsSaved => 'Definições da caixa guardadas.';

  @override
  String get voicemailStateHeard => 'Ouvida';

  @override
  String get voicemailStateNew => 'Nova';

  @override
  String get voicemailTabGreetings => 'Saudações';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Correio de voz, $count novas';
  }

  @override
  String get voicemailTabSettings => 'Configurações';

  @override
  String get voicemailUnknownCaller => 'Chamador desconhecido';

  @override
  String get voicemailUnlock => 'Encerrar bloqueio';

  @override
  String get voicemailUnlocked => 'O bloqueio foi encerrado.';

  @override
  String get yesterday => 'Ontem';
}
