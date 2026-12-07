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
  String get chatActionFailed => 'Não funcionou. Tente novamente.';

  @override
  String get chatAddMember => 'Adicionar';

  @override
  String get chatAddPeople => 'Adicionar pessoas';

  @override
  String get chatAttach => 'Anexar arquivos';

  @override
  String get chatAttachedFiles => 'Ficheiros anexados';

  @override
  String get chatBackToList => 'Voltar às conversas';

  @override
  String get chatCameraUnavailable => 'Não há câmera disponível neste dispositivo.';

  @override
  String get chatCancelEdit => 'Parar de editar';

  @override
  String get chatCancelReply => 'Parar de responder';

  @override
  String get chatChooseFile => 'Escolher um arquivo';

  @override
  String get chatChooseMembers => 'Escolher os membros';

  @override
  String get chatChoosePerson => 'Escolher uma pessoa';

  @override
  String get chatChoosePhoto => 'Escolher uma foto';

  @override
  String get chatClose => 'Marcar como tratada';

  @override
  String get chatCloseText => 'Sai das listas abertas. Uma nova mensagem da pessoa inicia uma nova conversa.';

  @override
  String chatCloseTitle(String title) {
    return 'Marcar $title como tratada?';
  }

  @override
  String get chatClosedDone => 'A conversa foi marcada como tratada.';

  @override
  String get chatClosedNotice => 'Esta conversa foi tratada. Volte a abri-la para responder.';

  @override
  String get chatContactOptedOut => 'Não quer mensagens (STOP)';

  @override
  String get chatConversationActions => 'Ações da conversa';

  @override
  String get chatConversations => 'Conversas';

  @override
  String get chatCopied => 'Copiado para a área de transferência';

  @override
  String get chatCopy => 'Copiar';

  @override
  String get chatDayToday => 'Hoje';

  @override
  String get chatDayYesterday => 'Ontem';

  @override
  String get chatDelete => 'Excluir';

  @override
  String get chatDeleteMessage => 'Eliminar mensagem';

  @override
  String get chatDeleteMessageText =>
      'Todos na conversa veem que uma mensagem foi eliminada. O texto e os ficheiros desaparecem.';

  @override
  String get chatDeleteMessageTitle => 'Eliminar esta mensagem?';

  @override
  String get chatDeleteText => 'Todas as mensagens e ficheiros da conversa são eliminados para todos.';

  @override
  String chatDeleteTitle(String title) {
    return 'Eliminar $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Entregue';

  @override
  String get chatDeliveryFailed => 'Não entregue';

  @override
  String get chatDeliveryQueued => 'A aguardar envio';

  @override
  String get chatDeliverySent => 'Enviada';

  @override
  String get chatDepartment => 'Departamento';

  @override
  String get chatDepartmentConversation => 'Todos no departamento';

  @override
  String chatDraftPrefix(String text) {
    return 'Rascunho: $text';
  }

  @override
  String get chatEdit => 'Editar';

  @override
  String get chatEdited => 'editada';

  @override
  String get chatEditing => 'A editar a sua mensagem';

  @override
  String get chatEmptyText => 'Os chats com os teus colegas e as mensagens de fora aparecem aqui.';

  @override
  String get chatEmptyTitle => 'Ainda sem conversas';

  @override
  String get chatExtension => 'Ramal';

  @override
  String get chatFileOpenFailed => 'Não foi possível abrir o arquivo.';

  @override
  String chatFileTooLarge(String max) {
    return 'O arquivo é maior que $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Este tipo de arquivo não é permitido.';

  @override
  String chatFilesCount(String count) {
    return 'Ficheiros: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'No máximo $max arquivos por mensagem.';
  }

  @override
  String get chatForbidden => 'Você não tem permissão para isso.';

  @override
  String get chatGroupTitle => 'Nome do grupo';

  @override
  String get chatLeave => 'Sair';

  @override
  String get chatLeaveText => 'Deixa de ver o grupo e as suas mensagens.';

  @override
  String chatLeaveTitle(String title) {
    return 'Sair de $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Não foi possível abrir o link.';

  @override
  String get chatLoadFailed => 'Não foi possível carregar o chat.';

  @override
  String get chatLoadOlder => 'Carregar mensagens anteriores';

  @override
  String get chatLoadingConversations => 'A carregar conversas.';

  @override
  String get chatLoadingMembers => 'A carregar membros.';

  @override
  String get chatLoadingMessages => 'A carregar mensagens.';

  @override
  String get chatLoadingPeople => 'A carregar pessoas.';

  @override
  String chatLost(String title) {
    return 'Deixou de ver a conversa $title.';
  }

  @override
  String get chatMakeAdmin => 'Tornar administrador';

  @override
  String get chatMakeMember => 'Tornar membro';

  @override
  String get chatMakeOwner => 'Transferir o grupo';

  @override
  String chatMemberActions(String name) {
    return 'Ações para $name';
  }

  @override
  String get chatMembers => 'Membros';

  @override
  String chatMembersCount(String count) {
    return 'Membros: $count';
  }

  @override
  String get chatMembersFailed => 'Não foi possível carregar os membros.';

  @override
  String chatMembersTitle(String title) {
    return 'Membros de $title';
  }

  @override
  String get chatMessageActions => 'Ações da mensagem';

  @override
  String get chatMessageDeleted => 'Esta mensagem foi excluída.';

  @override
  String chatMessageTo(String title) {
    return 'Mensagem para $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Mensagens com $title';
  }

  @override
  String get chatMessagesMatching => 'Mensagens';

  @override
  String get chatMute => 'Silenciar';

  @override
  String get chatMuted => 'Silenciada. Só é avisado quando uma mensagem o menciona.';

  @override
  String get chatNew => 'Nova conversa';

  @override
  String get chatNewDirect => 'Uma pessoa';

  @override
  String get chatNewGroup => 'Um grupo';

  @override
  String get chatNewKind => 'Conversa com';

  @override
  String get chatNewMessage => 'Nova mensagem';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nova mensagem de $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nova conversa';

  @override
  String get chatNoConversation => 'Nenhuma conversa aberta';

  @override
  String get chatNoConversationsFiltered => 'Nenhuma conversa corresponde.';

  @override
  String get chatNoMembers => 'Sem membros.';

  @override
  String get chatNoMessages => 'Ainda não há mensagens. Escreva a primeira.';

  @override
  String get chatNoPeople => 'Ainda não há ninguém com quem possa conversar.';

  @override
  String get chatNoPeopleFound => 'Ninguém corresponde.';

  @override
  String get chatNoPermission => 'Não tem permissão para fazer isto. Peça a um administrador.';

  @override
  String get chatNoSmsNumbers => 'Nenhum dos seus números recebe SMS ainda.';

  @override
  String get chatNotificationChannel => 'Mensagens do chat';

  @override
  String get chatNotificationReply => 'Responder';

  @override
  String get chatNotificationReplyHint => 'Escrever uma resposta';

  @override
  String get chatNumbersFailed => 'Não foi possível carregar os números de SMS.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Aguardando conexão';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Abrir';

  @override
  String get chatOpenFile => 'Abrir arquivo';

  @override
  String get chatPeopleFailed => 'Não foi possível carregar as pessoas.';

  @override
  String chatPersonInfo(String name) {
    return 'Detalhes de $name';
  }

  @override
  String get chatPick => 'Escolha uma conversa da lista.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Respostas rápidas';

  @override
  String get chatReadOnlyNotice => 'Assuma a conversa para responder.';

  @override
  String chatRemoveFile(String name) {
    return 'Remover $name';
  }

  @override
  String get chatRemoveMember => 'Remover';

  @override
  String get chatRemoveMemberText => 'Deixa de ver o grupo e as suas mensagens.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Remover $name?';
  }

  @override
  String get chatRename => 'Mudar nome';

  @override
  String get chatRenameTitle => 'Mudar nome do grupo';

  @override
  String get chatReopen => 'Reabrir';

  @override
  String get chatReply => 'Responder';

  @override
  String chatReplyingTo(String name) {
    return 'A responder a $name';
  }

  @override
  String get chatRetry => 'Tentar novamente';

  @override
  String get chatRoleAdmin => 'Administrador';

  @override
  String get chatRoleMember => 'Membro';

  @override
  String get chatRoleOwner => 'Proprietário';

  @override
  String get chatSaveEdit => 'Guardar';

  @override
  String get chatSaveFile => 'Salvar arquivo';

  @override
  String get chatSearchConversations => 'Pesquisar conversas';

  @override
  String get chatSearchPeople => 'Pesquisar pessoas';

  @override
  String get chatSeen => 'Visto';

  @override
  String get chatSend => 'Enviar';

  @override
  String get chatSendFailed => 'Não foi possível enviar a mensagem.';

  @override
  String get chatSending => 'A enviar';

  @override
  String get chatShowAll => 'Todas';

  @override
  String get chatShowClosed => 'Encerradas';

  @override
  String get chatShowExternal => 'Clientes';

  @override
  String get chatShowLabel => 'Mostrar';

  @override
  String get chatShowMine => 'Minhas';

  @override
  String get chatShowTeam => 'Equipe';

  @override
  String get chatShowWaiting => 'Aguardando';

  @override
  String get chatSignedOut => 'Entre novamente para ler e enviar mensagens.';

  @override
  String get chatSmsFirstMessage => 'Primeira mensagem';

  @override
  String get chatSmsFrom => 'Enviar de';

  @override
  String get chatSmsTo => 'Para o número';

  @override
  String get chatSmsToHint => 'Como marca no telefone, por exemplo 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS para $number';
  }

  @override
  String get chatSomeone => 'Alguém';

  @override
  String get chatStart => 'Iniciar';

  @override
  String get chatStartFailed => 'Não foi possível iniciar a conversa.';

  @override
  String get chatStateActive => 'Assumida';

  @override
  String get chatStateClosed => 'Encerrada';

  @override
  String get chatStateWaiting => 'Aguardando';

  @override
  String chatSystemClosed(String name) {
    return '$name marcou a conversa como tratada.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Fechada após $days dias sem mensagens.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name quer voltar a receber mensagens.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name pediu para não receber mais mensagens.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name criou o grupo $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name mudou o nome do grupo para $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name adicionou $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name saiu do grupo.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name removeu $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name tornou $member administrador.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name tornou $member membro.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name transferiu o grupo para $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name voltou a abrir a conversa.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name assumiu a conversa.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name devolveu a conversa a $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name passou a conversa para $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Assumir';

  @override
  String get chatTakePhoto => 'Tirar uma foto';

  @override
  String chatTakenBy(String name) {
    return 'com $name';
  }

  @override
  String chatTooLong(String max) {
    return 'A mensagem tem mais de $max caracteres.';
  }

  @override
  String get chatTranscriptHint => 'Deixe vazio para não enviar email.';

  @override
  String get chatTranscriptTo => 'Enviar a transcrição por email para';

  @override
  String get chatTransfer => 'Passar';

  @override
  String chatTransferBack(String name) {
    return 'De volta para $name, onde o primeiro a responder a assume';
  }

  @override
  String get chatTransferFailed => 'Não foi possível passar a conversa.';

  @override
  String chatTransferTitle(String title) {
    return 'Passar $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Pessoas a escrever: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name está a escrever.';
  }

  @override
  String get chatUnmute => 'Reativar som';

  @override
  String get chatUploadFailed => 'Não foi possível carregar o ficheiro.';

  @override
  String chatUploading(String percent) {
    return 'Enviando, $percent%';
  }

  @override
  String get chatWriteMessage => 'Escrever uma mensagem';

  @override
  String get chatYou => 'Você';

  @override
  String chatYouNamed(String name) {
    return '$name (você)';
  }

  @override
  String get close => 'Fechar';

  @override
  String get commonBack => 'Voltar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonDone => 'Concluído';

  @override
  String get commonNobodyMatches => 'Ninguém corresponde.';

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
