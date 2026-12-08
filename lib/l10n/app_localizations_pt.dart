// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Início';

  @override
  String get nav_record => 'Gravar';

  @override
  String get nav_recordings => 'Gravações';

  @override
  String get nav_projects => 'Projetos';

  @override
  String get nav_profile => 'Perfil';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_resume => 'Retomar';

  @override
  String get common_undo => 'Desfazer';

  @override
  String get common_undoFailed => 'Não deu para desfazer.';

  @override
  String get common_undoKept => 'A gravação voltou. Está em «para salvar».';

  @override
  String get common_back => 'Voltar';

  @override
  String get common_discard => 'Descartar';

  @override
  String get common_save => 'Salvar';

  @override
  String get common_delete => 'Excluir';

  @override
  String get common_remove => 'Remover';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_next => 'Próximo';

  @override
  String get common_retry => 'Tentar de novo';

  @override
  String get projectHours_noInternetDescription =>
      'As horas aparecem quando a internet voltar.';

  @override
  String get projectHours_loadFailed => 'Não deu para carregar as horas.';

  @override
  String get projectHours_title => 'Horas por subcategoria';

  @override
  String get projectHours_lead =>
      'Quanto já foi gravado em cada tipo de história.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'Nenhuma gravação ainda';

  @override
  String get common_move => 'Mover';

  @override
  String get common_invite => 'Convidar';

  @override
  String get common_download => 'Baixar';

  @override
  String get common_clear => 'Limpar';

  @override
  String get common_untitled => 'Sem título';

  @override
  String get common_loading => 'Carregando';

  @override
  String get common_updating => 'Atualizando';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Preserve vozes. Compartilhe histórias.';

  @override
  String get auth_welcomeBack => 'Bem-vindo de volta';

  @override
  String get auth_signInSubtitle => 'Entre para continuar coletando histórias.';

  @override
  String get auth_failCredentialsTitle => 'E-mail ou senha inválidos.';

  @override
  String get auth_failCredentialsBody => 'Tente novamente.';

  @override
  String get auth_failNetworkTitle => 'Não foi possível acessar o servidor.';

  @override
  String get auth_failNetworkBody =>
      'Verifique sua conexão com a internet e tente novamente.';

  @override
  String get auth_failTimeoutTitle => 'A solicitação expirou.';

  @override
  String get auth_failTimeoutBody => 'Verifique sua conexão e tente novamente.';

  @override
  String get auth_failOtherTitle => 'Algo deu errado.';

  @override
  String get auth_failOtherBody => 'Tente novamente mais tarde.';

  @override
  String get auth_failSignupTitle => 'Não foi possível criar sua conta.';

  @override
  String get auth_failSignupBody => 'Verifique seus dados e tente novamente.';

  @override
  String get auth_failAccountExistsTitle =>
      'Já existe uma conta com este e-mail.';

  @override
  String get auth_signUpSubtitle => 'Junte-se aos coletores de histórias.';

  @override
  String get auth_backToSignIn => 'Voltar para entrar';

  @override
  String get auth_emailLabel => 'E-mail';

  @override
  String get auth_emailHint => 'seu@email.com';

  @override
  String get auth_emailRequired => 'Por favor, insira seu e-mail.';

  @override
  String get auth_emailInvalid => 'Por favor, insira um e-mail válido.';

  @override
  String get auth_passwordLabel => 'Senha';

  @override
  String get auth_passwordHint => 'Pelo menos 8 caracteres';

  @override
  String get auth_passwordRequired => 'Por favor, insira sua senha.';

  @override
  String get auth_passwordTooShort => 'Pelo menos 8 caracteres.';

  @override
  String get auth_showPassword => 'Mostrar';

  @override
  String get auth_hidePassword => 'Ocultar';

  @override
  String get auth_showPasswordLabel => 'Mostrar a senha';

  @override
  String get auth_hidePasswordLabel => 'Ocultar a senha';

  @override
  String get auth_nameLabel => 'Nome';

  @override
  String get auth_nameHint => 'Seu nome';

  @override
  String get auth_nameRequired => 'Por favor, insira seu nome de exibição.';

  @override
  String get auth_signIn => 'Entrar';

  @override
  String get auth_signingIn => 'Entrando…';

  @override
  String get auth_createAccount => 'Criar conta';

  @override
  String get auth_creatingAccount => 'Criando conta…';

  @override
  String get auth_haveAccountSignIn => 'Já tem conta? Entrar';

  @override
  String get auth_forgotPassword => 'Esqueci a senha';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Vamos mandar um link para o seu e-mail.';

  @override
  String get auth_sendResetLink => 'Enviar link';

  @override
  String get auth_sending => 'Enviando…';

  @override
  String get auth_saving => 'Salvando…';

  @override
  String get auth_checkYourEmail => 'Veja seu e-mail';

  @override
  String auth_resetEmailSent(String email) {
    return 'Enviamos um link para $email.';
  }

  @override
  String get auth_resendEmail => 'Reenviar';

  @override
  String get auth_newPassword => 'Nova senha';

  @override
  String get auth_resetPasswordSubtitle =>
      'Escolha a senha que você vai usar para entrar.';

  @override
  String get auth_resetPasswordButton => 'Salvar senha';

  @override
  String get auth_resetSuccess => 'Agora entre com a nova senha.';

  @override
  String get auth_passwordChanged => 'Senha trocada';

  @override
  String get auth_invalidResetLink => 'Este link não vale mais';

  @override
  String get auth_invalidResetLinkMessage => 'Ele venceu ou já foi usado.';

  @override
  String get auth_requestNewLink => 'Pedir outro link';

  @override
  String get auth_deadLinkSign => 'Não deu certo';

  @override
  String get home_switchProject => 'Trocar projeto';

  @override
  String home_switchProjectNamed(String name) {
    return 'Projeto $name. Trocar de projeto';
  }

  @override
  String profile_openFor(String name) {
    return 'Perfil de $name';
  }

  @override
  String get home_genres => 'Gêneros';

  @override
  String get home_latestRecordings => 'Últimas gravações';

  @override
  String get home_seeAll => 'Ver todas';

  @override
  String get home_tableRecording => 'Gravação';

  @override
  String get home_tableWhen => 'Quando';

  @override
  String get home_tableState => 'Estado';

  @override
  String get home_inviteAsMember => 'Convite para entrar como membro';

  @override
  String get home_inviteAsManager => 'Convite para entrar como gerente';

  @override
  String get home_needsDoing => 'Falta fazer';

  @override
  String get home_toSave => 'para salvar';

  @override
  String get home_notSent => 'não enviou';

  @override
  String get home_notFinished => 'não terminou de enviar';

  @override
  String get home_resolve => 'Resolver';

  @override
  String get home_incomplete => 'sem ficha completa';

  @override
  String get home_complete => 'Completar';

  @override
  String get home_offline =>
      'Sem internet. O que você gravar fica guardado aqui.';

  @override
  String home_waitingInternet(int count) {
    return '$count esperando internet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count esperando Wi-Fi';
  }

  @override
  String get home_loadFailed => 'Não deu para carregar o projeto.';

  @override
  String get home_noProject => 'Você ainda não está em um projeto';

  @override
  String get home_noProjectAskInvite =>
      'Peça a quem cuida do projeto para te convidar.';

  @override
  String get home_noProjectAcceptInvite => 'Aceite o convite para começar.';

  @override
  String get home_noProjectCreateOrAsk => 'Crie um projeto ou peça um convite.';

  @override
  String get nav_recordOffNoProject =>
      'Gravar, desligado: você ainda não está em um projeto';

  @override
  String nav_recordingBand(String time) {
    return 'Gravando · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas, ',
      one: '1 hora, ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
      zero: '0 minutos',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
      zero: '0 segundos',
    );
    return 'Gravando, $_temp0$_temp1 e $_temp2. Voltar para a gravação';
  }

  @override
  String get nav_recordingDiscSpoken => 'Gravando. Voltar para a gravação';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
      zero: '0 horas',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
      zero: '0 minutos',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours e $minutes';
  }

  @override
  String get home_noGenres => 'Este projeto ainda não tem gêneros.';

  @override
  String get stats_recordings => 'gravações';

  @override
  String get stats_recorded => 'gravado';

  @override
  String get stats_members => 'membros';

  @override
  String get project_switchTitle => 'Trocar projeto';

  @override
  String get project_viewProject => 'Ver o projeto';

  @override
  String get project_viewProjectHint => 'Narradores, equipe e números';

  @override
  String get project_projects => 'Projetos';

  @override
  String get project_subtitle => 'Gerencie suas coleções';

  @override
  String get project_noProjectsTitle => 'Nenhum projeto ainda';

  @override
  String get project_noProjectsSubtitle =>
      'Crie seu primeiro projeto para começar a coletar histórias orais.';

  @override
  String get project_newProject => 'Novo projeto';

  @override
  String get project_projectNameRequired => 'Escreva o nome do projeto.';

  @override
  String get project_description => 'Descrição';

  @override
  String get project_descriptionHint => 'Do que trata este projeto';

  @override
  String get project_language => 'Idioma';

  @override
  String get project_selectLanguage => 'Escolher o idioma';

  @override
  String get project_createProject => 'Criar projeto';

  @override
  String get project_languageRequired => 'Escolha o idioma do projeto.';

  @override
  String get project_created => 'Projeto criado';

  @override
  String get project_selectLanguageTitle => 'Idioma';

  @override
  String get project_addLanguageTitle => 'Novo idioma';

  @override
  String get project_addLanguageSubtitle =>
      'Não achou o idioma? Escreva o nome e o código.';

  @override
  String get project_languageName => 'Nome';

  @override
  String get project_languageNameRequired => 'Escreva o nome do idioma.';

  @override
  String get project_languageCode => 'Código';

  @override
  String get project_languageCodeHint => 'Ex.: kos';

  @override
  String get project_languageCodeHelp => 'De 1 a 3 letras.';

  @override
  String get project_languageCodeRequired => 'Escreva o código.';

  @override
  String get project_languageCodeTooLong => 'O código tem de 1 a 3 letras.';

  @override
  String get project_addLanguage => 'Adicionar';

  @override
  String get project_noLanguagesFound => 'Nenhum idioma com esse nome.';

  @override
  String get project_addNewLanguage => 'Adicionar outro idioma';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Adicionar «$query»';
  }

  @override
  String get project_searchLanguages => 'Buscar idioma';

  @override
  String get projectSettings_updated => 'Projeto atualizado';

  @override
  String get projectSettings_edit => 'Editar';

  @override
  String get projectSettings_editTitle => 'Editar projeto';

  @override
  String get projectSettings_saveFailed =>
      'Não deu para salvar. Tente de novo.';

  @override
  String get projectSettings_team => 'Equipe';

  @override
  String get projectSettings_takeOutTitle => 'Tirar da equipe?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name deixa de ver o projeto.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name saiu da equipe';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'Não deu para tirar. Tente de novo.';

  @override
  String get projectSettings_teamEmpty => 'Ainda não há ninguém na equipe.';

  @override
  String get projectSettings_teamOffline =>
      'Sem internet. A equipe aparece quando você conectar.';

  @override
  String get projectSettings_teamLoadFailed =>
      'Não deu para carregar a equipe.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (você)';
  }

  @override
  String get projectSettings_takeOut => 'Tirar';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Tirar $name da equipe';
  }

  @override
  String get projectSettings_inviteSent => 'Convite enviado';

  @override
  String get recording_selectGenre => 'Selecionar Gênero';

  @override
  String get recording_selectRegisterSubtitle => 'Escolha o registro de fala';

  @override
  String get recording_recordingStepSubtitle => 'Capture sua história';

  @override
  String get recording_reviewStep => 'Revisar Gravação';

  @override
  String get recording_reviewStepSubtitle => 'Ouça e salve';

  @override
  String get recording_noSubcategories => 'Nenhuma subcategoria disponível';

  @override
  String get recording_titleHint => 'Título da gravação';

  @override
  String get recording_descriptionHint => 'Descreva esta gravação';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Descreva esta gravação com pelo menos $count caracteres';
  }

  @override
  String get recording_titleRequired => 'O título não pode ficar vazio';

  @override
  String get recording_title => 'Título';

  @override
  String get recording_description => 'Descrição';

  @override
  String get recording_editDetails => 'Editar detalhes';

  @override
  String get recording_editAudio => 'Editar áudio';

  @override
  String get recording_name => 'Nome';

  @override
  String recording_narratorChange(String name) {
    return 'Narrador: $name. Trocar';
  }

  @override
  String get recording_descriptionPlaceholder => 'Do que fala esta gravação';

  @override
  String get recording_nameTaken =>
      'Já existe uma gravação com esse nome. Escolha outro.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Escreva um pouco mais para enviar.';

  @override
  String get recording_detailsSaved => 'Detalhes salvos';

  @override
  String get recording_saveRecording => 'Salvar Gravação';

  @override
  String get recording_discard => 'Descartar';

  @override
  String get recording_discardTitle => 'Descartar Gravação?';

  @override
  String get recording_discardMessage =>
      'Esta gravação será excluída permanentemente.';

  @override
  String get recording_saved => 'Gravação salva';

  @override
  String get saveForm_whoTold => 'Quem contou?';

  @override
  String get saveForm_discard => 'Descartar gravação';

  @override
  String get saveForm_discarded => 'Gravação descartada';

  @override
  String get recording_newPartDiscarded => 'Trecho novo descartado';

  @override
  String get saveForm_later => 'Depois';

  @override
  String get saveForm_laterSpoken => 'Depois. A gravação fica em «para salvar»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'pelo menos $count letras';
  }

  @override
  String get saveForm_theRecording => 'A gravação';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Gravada $when';
  }

  @override
  String get saveForm_saveAndSend => 'Salvar e enviar';

  @override
  String get saveForm_sendsToProject =>
      'Ao salvar, ela vai direto para o projeto.';

  @override
  String get saveForm_closeTabHint =>
      'Se fechar a aba, você continua depois em Gravações.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'O envio parou em $percent%. O áudio está guardado neste navegador.';
  }

  @override
  String get saveForm_sendDiscarded => 'Envio descartado';

  @override
  String get saveForm_savedAndSent => 'Gravação salva e enviada';

  @override
  String get saveForm_titleTaken =>
      'Já existe uma gravação com esse nome. Escolha outro.';

  @override
  String get saveForm_genre => 'Gênero';

  @override
  String get saveForm_speech => 'Como foi a fala';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Subcategoria de $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Sem a classificação completa, a gravação fica em «Falta algo» até você completar.';

  @override
  String get saveForm_titleOptional => 'Título (opcional)';

  @override
  String get saveForm_laterWebSpoken =>
      'Depois. A gravação fica em «para salvar», neste navegador';

  @override
  String get saveForm_other => 'Outro';

  @override
  String get saveForm_otherPerson => 'Escolher outra pessoa';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get saveForm_recordedNow => 'gravada agora';

  @override
  String saveForm_keptWhen(String when) {
    return 'guardada $when';
  }

  @override
  String get saveForm_whatAbout => 'Do que fala?';

  @override
  String get saveForm_whatAboutRecording => 'Do que fala a gravação?';

  @override
  String get saveForm_aboutExample =>
      'Ex.: Seu Joaquim lembra a mudança da aldeia.';

  @override
  String get recording_fichaComplete => 'Ficha completa';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Só falta isto na ficha.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'Que gênero é?';

  @override
  String saveForm_whatKind(String genre) {
    return 'Que tipo de $genre é?';
  }

  @override
  String get saveForm_howWasSpeech => 'Como foi a fala?';

  @override
  String get saveForm_saved => 'Salva';

  @override
  String get saveForm_laterSavedSpoken =>
      'Depois. A gravação já está salva e espera em «Falta algo»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Pelo menos $count letras.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltam $count letras',
      one: 'falta 1 letra',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Enviando gravação…';

  @override
  String recording_uploadFailed(String error) {
    return 'Falha no envio: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Parar';

  @override
  String get recording_notFound => 'Gravação não encontrada';

  @override
  String get recording_gone => 'Esta gravação não está mais aqui.';

  @override
  String get recording_seeRecordings => 'Ver as gravações';

  @override
  String get recording_splitRecording => 'Editar Gravação';

  @override
  String get recording_moveCategory => 'Mover Categoria';

  @override
  String get recording_downloadAudio => 'Baixar Áudio';

  @override
  String get recording_downloadAudioMessage =>
      'O arquivo de áudio não está armazenado neste dispositivo. Deseja baixá-lo para cortar?';

  @override
  String get recording_downloadBeforeCutTitle => 'Baixe antes de cortar';

  @override
  String get recording_notOnThisDevice =>
      'Esta gravação não está neste aparelho.';

  @override
  String get common_notNow => 'Agora não';

  @override
  String get recording_audioNotAvailable => 'Arquivo de áudio não disponível';

  @override
  String get recording_deleteTitle => 'Excluir Gravação';

  @override
  String get recording_deleteMessage =>
      'Isso excluirá permanentemente esta gravação do seu dispositivo. Se ela já foi enviada, também será removida do servidor. Esta ação não pode ser desfeita.';

  @override
  String get recording_deleteNoPermission =>
      'Você não tem permissão para excluir esta gravação';

  @override
  String get recording_deleteFailed => 'Falha ao excluir gravação';

  @override
  String get recording_deleteEverywhereTitle => 'Excluir de todos os lugares?';

  @override
  String get recording_deleteEverywhereMessage => 'Não dá para desfazer.';

  @override
  String get recording_deleted => 'Gravação excluída';

  @override
  String get recording_deleteFailedLocal =>
      'Falha ao excluir do servidor. Removendo localmente.';

  @override
  String get recording_cleaningStatusFailed =>
      'Falha ao atualizar status de limpeza no servidor';

  @override
  String get recording_savedOnDeviceOnly =>
      'Salvo neste aparelho. Vai para o projeto quando a internet voltar.';

  @override
  String get recording_updateNoPermission =>
      'Você não tem permissão para atualizar esta gravação';

  @override
  String get recording_moveNoPermission =>
      'Você não tem permissão para mover esta gravação';

  @override
  String get recording_movedSuccess => 'Gravação movida com sucesso';

  @override
  String get recording_updateFailed => 'Falha ao atualizar no servidor';

  @override
  String get recording_exportAudio => 'Exportar áudio';

  @override
  String get recording_exportShareFailed =>
      'Falha ao compartilhar o arquivo de áudio';

  @override
  String get recording_replaceAudio => 'Substituir áudio';

  @override
  String get recording_menuDownloadAudio => 'Baixar o áudio';

  @override
  String get recording_menuReplaceAudio => 'Trocar o áudio';

  @override
  String get recording_menuMarkCleaning => 'Marcar para limpeza';

  @override
  String get recording_menuUnmarkCleaning => 'Desmarcar limpeza';

  @override
  String get recording_downloadingAudio => 'Baixando o áudio';

  @override
  String get recording_downloadAudioFailed =>
      'Não deu para baixar o áudio. Tente de novo.';

  @override
  String get recording_downloadNeedsInternet =>
      'Precisa de internet para baixar o áudio.';

  @override
  String get recording_markedForCleaning => 'Marcada para limpeza';

  @override
  String get recording_replaceTitle => 'Substituir áudio?';

  @override
  String get recording_replaceMessage =>
      'O áudio atual será movido para uma lixeira de 24 horas e trocado pelo arquivo que você escolher. Apenas arquivos de áudio no mesmo formato do original podem ser usados.';

  @override
  String get recording_replaceReuploadNotice =>
      'Esta gravação já foi enviada. O novo arquivo irá sobrescrevê-la no servidor.';

  @override
  String get recording_replaceConfirm => 'Substituir';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Escolha um arquivo $format, como o original.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'Não foi possível ler o arquivo de áudio selecionado';

  @override
  String get recording_replaceSuccess => 'Áudio trocado';

  @override
  String get recording_replaceForGoodTitle => 'Trocar o áudio?';

  @override
  String get recording_replaceForGoodMessage =>
      'O áudio do projeto é trocado pelo arquivo que você escolher. Não dá para desfazer.';

  @override
  String get recording_replaceForGoodConfirm => 'Trocar';

  @override
  String get recording_replaceFailed => 'Falha ao substituir o áudio';

  @override
  String get recording_replaceNotAvailableWeb =>
      'A substituição de áudio não está disponível no aplicativo web';

  @override
  String get recordings_title => 'Gravações';

  @override
  String get recordings_searchHint => 'Buscar';

  @override
  String get recordings_importAudio => 'Importar áudio';

  @override
  String get recordings_filterIdle =>
      'Filtrar por gênero, narrador ou quem gravou';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrar, $count filtros ligados',
      one: 'Filtrar, 1 filtro ligado',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Você ainda não está em um projeto';

  @override
  String get recordings_selectProjectSubtitle =>
      'Escolha um projeto para ver as gravações.';

  @override
  String get recordings_chooseProject => 'Escolher projeto';

  @override
  String get recordings_noRecordings => 'Ainda não tem gravações';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Toque no microfone para gravar a primeira história, ou importe um áudio.';

  @override
  String get recordings_import => 'Importar';

  @override
  String get recordings_emptyProjectTitle =>
      'Ainda não tem gravações neste projeto.';

  @override
  String get recordings_emptyProjectHint =>
      'Grave ou arraste um áudio para esta tela.';

  @override
  String get recordings_offlineFilterTitle => 'Indisponível offline';

  @override
  String get recordings_offlineFilterDescription =>
      'O servidor é quem define quais gravações ainda precisam de detalhes. Reconecte-se para vê-las ou remova o filtro para ver tudo o que está neste aparelho.';

  @override
  String get recordings_filterErrorTitle => 'Não deu para verificar agora';

  @override
  String get recordings_filterErrorDescription =>
      'O servidor não respondeu, então não dá para dizer quais gravações ainda precisam de detalhes. Tente de novo ou remova o filtro para ver tudo o que está neste aparelho.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
      zero: 'Nenhuma gravação',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'No aparelho';

  @override
  String get sendState_sending => 'Enviando';

  @override
  String get sendState_sent => 'Enviada';

  @override
  String get sendState_missingDetails => 'Falta ficha';

  @override
  String get sendState_paused => 'Parado';

  @override
  String get sendState_pausedWhileRecording => 'Parado enquanto você grava';

  @override
  String get common_moreActions => 'Mais ações';

  @override
  String get recordings_noStoryteller => 'Sem narrador';

  @override
  String get when_now => 'agora';

  @override
  String when_minutesAgo(int count) {
    return 'há $count min';
  }

  @override
  String when_hoursAgo(int count) {
    return 'há $count h';
  }

  @override
  String get when_today => 'hoje';

  @override
  String get when_yesterday => 'ontem';

  @override
  String get sendState_needsYou => 'Precisa de você';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Enviando $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Esta gravação não pode ser enviada até você adicionar uma descrição mais longa.';

  @override
  String get recording_uploadExhaustedMessage =>
      'O envio parou após várias tentativas. Você pode tentar de novo.';

  @override
  String get recording_uploadStoppedNoNetwork => 'Faltou internet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'O projeto não deixou enviar.';

  @override
  String get recording_fileMissingMessage =>
      'O arquivo de áudio desta gravação não está mais neste aparelho, então ela não pode ser enviada.';

  @override
  String get recording_duplicateTitleTitle => 'Nome já utilizado';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Já existe um áudio chamado \"$title\" neste projeto. Escolha outro nome.';
  }

  @override
  String get recordings_retryFailedUploads => 'Tentar de novo';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações de volta na fila de envio',
      one: '1 gravação de volta na fila de envio',
      zero: 'Nenhum envio para tentar de novo',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'Não foi possível recolocar os envios na fila';

  @override
  String get trim_title => 'Editar Gravação';

  @override
  String get trim_notFound => 'Gravação não encontrada';

  @override
  String get trim_opening => 'Abrindo o áudio';

  @override
  String get trim_openFailed => 'Não deu para abrir o áudio desta gravação.';

  @override
  String get trim_leaveQuestion => 'Sair sem salvar?';

  @override
  String get trim_leaveBody => 'O corte que você fez se perde.';

  @override
  String get trim_leaveAction => 'Sair sem salvar';

  @override
  String get trim_saving => 'Salvando';

  @override
  String get trim_savingCut => 'Salvando o corte';

  @override
  String get trim_audioUrlNotAvailable =>
      'O áudio desta gravação ainda não está disponível.';

  @override
  String get trim_localNotAvailable =>
      'Arquivo de áudio local não disponível. Baixe a gravação primeiro.';

  @override
  String get trim_atLeastOneSegment => 'Precisa sobrar uma parte da gravação.';

  @override
  String get trim_segments => 'Segmentos';

  @override
  String get trim_restoreAll => 'Restaurar todos';

  @override
  String get trim_instructions =>
      'Toque na forma de onda acima para posicionar\nmarcadores de divisão e dividir esta gravação';

  @override
  String get trim_splitting => 'Dividindo';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvar $count segmentos',
      one: 'Salvar 1 segmento',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Adicione divisões primeiro';

  @override
  String get trim_applyBoost => 'Aplicar volume';

  @override
  String get trim_boostApplied => 'Volume aplicado';

  @override
  String trim_savedSegments(int kept, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: 's',
      one: '',
    );
    return 'Salvou $kept segmento$_temp0, removeu $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Dividir em $count gravações';
  }

  @override
  String get trim_saveChoiceBody =>
      'A gravação original só é mantida em \"Salvar como nova gravação\".';

  @override
  String get trim_keepSegmentsSeparate => 'Manter segmentos separados';

  @override
  String get trim_saveAsNewRecording => 'Salvar como nova gravação';

  @override
  String get trim_removeStretch => 'Remover trecho';

  @override
  String get trim_savedAsNewRecording => 'Salva como nova gravação';

  @override
  String get trim_cutSaved => 'Corte salvo';

  @override
  String get trim_volumeAdjusted => 'Volume ajustado';

  @override
  String get trim_saveCutTitle => 'Salvar o corte';

  @override
  String get trim_saveOver => 'Salvar por cima';

  @override
  String get trim_saveOverMeta => 'Fica só o que sobrou.';

  @override
  String get trim_saveAsNew => 'Salvar como nova';

  @override
  String get trim_saveAsNewMeta => 'A original continua igual.';

  @override
  String get trim_stretchRemoved => 'Trecho removido';

  @override
  String get trim_saveConfirmTitle => 'Salvar alterações?';

  @override
  String get trim_copyFromPrevious => 'Copiar do anterior';

  @override
  String get trim_volume => 'Volume';

  @override
  String get trim_volumeQuieter => 'Mais baixo';

  @override
  String get trim_volumeNormal => 'Normal';

  @override
  String get trim_volumeLouder => 'Mais alto';

  @override
  String get trim_cutTitle => 'Cortar';

  @override
  String get trim_listen => 'Ouvir';

  @override
  String get trim_lookCloser => 'Ver de perto';

  @override
  String get trim_lookCloserGroup => 'Ver a onda de perto';

  @override
  String trim_cutStart(String time) {
    return 'Começo $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Fica com $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Fica com $kept de $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Fim $time';
  }

  @override
  String get trim_cutEndsHint =>
      'Arraste os discos para tirar o começo ou o fim.';

  @override
  String get trim_cutStartDisc => 'Começo: arraste para tirar o começo';

  @override
  String get trim_cutEndDisc => 'Fim: arraste para tirar o fim';

  @override
  String get trim_takeOutStretch => 'Tirar um trecho';

  @override
  String get trim_divideIntoParts => 'Dividir em partes';

  @override
  String trim_stretchStarts(String time) {
    return 'Começa $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Trecho de $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Acaba $time';
  }

  @override
  String get trim_markStretchHint =>
      'Arraste os dois discos para marcar o trecho que sai.';

  @override
  String get trim_takeOut => 'Tirar trecho';

  @override
  String trim_takenOut(String start, String end) {
    return 'Tirado $start a $end';
  }

  @override
  String get trim_takeOutAnother => 'Tirar outro trecho';

  @override
  String get trim_stretchTakenHere => 'Aqui um trecho foi tirado';

  @override
  String trim_divisionAt(String time) {
    return 'Divisão em $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Parte $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Parte $n · tirada';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Divisão em $time. Arraste para mudar';
  }

  @override
  String get trim_divideTitle => 'Onde divide?';

  @override
  String trim_divideHere(String time) {
    return 'Dividir aqui · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Clique na onda para ouvir dali. Arraste uma divisão para mudar onde ela fica.';

  @override
  String trim_divideAtTime(String time) {
    return 'Dividir em $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions divisões',
      one: '1 divisão',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts partes',
      one: '1 parte',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'Nenhuma divisão';

  @override
  String get trim_undoLastDivision => 'Desfazer a última';

  @override
  String get trim_partsTitle => 'As partes';

  @override
  String get trim_partsBack => 'Voltar para as divisões';

  @override
  String get trim_partsLead =>
      'Cada parte vira uma gravação. Toque numa para ouvir ou mudar.';

  @override
  String get trim_partSameAsRecording => 'Igual à gravação';

  @override
  String get trim_backToParts => 'Voltar para as partes';

  @override
  String trim_sameAsPart(int n) {
    return 'Igual à parte $n';
  }

  @override
  String get trim_applyToAllParts => 'Aplicar a todas as partes';

  @override
  String get trim_partDone => 'Pronto';

  @override
  String get trim_partTakenOut => 'Tirada: não vira gravação';

  @override
  String get trim_partsHeading => 'Partes';

  @override
  String get trim_joinAll => 'Juntar tudo de novo';

  @override
  String get trim_partsHint =>
      'Clique numa parte para dar outra classificação. Cada parte vira uma gravação.';

  @override
  String trim_listenPart(int n) {
    return 'Ouvir a parte $n';
  }

  @override
  String get trim_partTakeOut => 'Tirar';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Tirar a parte $n';
  }

  @override
  String get trim_partTakeOutThis => 'Tirar esta parte';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n segundos',
      one: '1 segundo',
      zero: '0 segundos',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Outra classificação';

  @override
  String get trim_partOtherClassificationHint =>
      'Escolher gênero, subcategoria e como foi a fala';

  @override
  String get trim_partOut => 'Tirada';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvar $count partes',
      one: 'Salvar 1 parte',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dividir em $count gravações?',
      one: 'Dividir em 1 gravação?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A gravação original sai e ficam as $count partes, cada uma como uma gravação. Não dá para desfazer.',
      one:
          'A gravação original sai e fica a parte, como uma gravação. Não dá para desfazer.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A gravação original sai e ficam as $count partes, cada uma como uma gravação.',
      one: 'A gravação original sai e fica a parte, como uma gravação.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'As partes tiradas são descartadas.',
      one: 'A parte tirada é descartada.',
    );
    return '$_temp0 $_temp1 Não dá para desfazer.';
  }

  @override
  String get trim_divide => 'Dividir';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dividida em $count gravações',
      one: 'Dividida em 1 gravação',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Começo do trecho';

  @override
  String get trim_stretchEndDisc => 'Fim do trecho';

  @override
  String get trim_somethingMustRemain =>
      'Precisa sobrar um pedaço da gravação.';

  @override
  String get trim_dividingDontClose => 'Dividindo, não feche a aba';

  @override
  String get trim_savingDontClose => 'Salvando, não feche a aba';

  @override
  String get trim_stillRunning =>
      'Ainda não terminou. A mudança aparece aqui quando ficar pronta.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'A classificação alternativa desta gravação está igual à principal. Corrija antes de dividir.';

  @override
  String get common_fix => 'Corrigir';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A original sai, e ficam as $count partes como gravações. Não dá para desfazer.',
      one:
          'A original sai, e fica a parte como gravação. Não dá para desfazer.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A original sai, e ficam as $count partes como gravações.',
      one: 'A original sai, e fica a parte como gravação.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'As partes $parts são descartadas.',
      one: 'A parte $parts é descartada.',
    );
    return '$_temp0 $_temp1 Não dá para desfazer.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Salvar o volume?';

  @override
  String get trim_saveVolumeBody =>
      'A gravação é trocada por uma nova, com o volume mudado. Não dá para desfazer.';

  @override
  String get trim_volumeSaved => 'Volume salvo';

  @override
  String get trim_notSaved => 'Não deu para salvar.';

  @override
  String get common_see => 'Ver';

  @override
  String trim_recordedOn(String date) {
    return 'gravada em $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Importar';

  @override
  String get import_introTitle => 'Trazer áudios do aparelho';

  @override
  String get import_introNote => 'A ficha você completa depois.';

  @override
  String get import_chooseFiles => 'Escolher arquivos';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A ou OGG · até 2 GB cada';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lendo $count áudios…',
      one: 'Lendo 1 áudio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Lendo os áudios';

  @override
  String get import_selectGenre => 'Selecionar Gênero';

  @override
  String get import_selectSubcategory => 'Selecionar Subcategoria';

  @override
  String get import_selectRegister => 'Selecionar Registro';

  @override
  String get import_confirmImport => 'Confirmar Importação';

  @override
  String get import_analyzing => 'Analisando arquivo de áudio...';

  @override
  String get import_selectFile => 'Selecione um arquivo de áudio para importar';

  @override
  String get import_chooseFile => 'Escolher Arquivo';

  @override
  String get import_accessFailed =>
      'Não foi possível acessar o arquivo selecionado';

  @override
  String get import_unknownFile => 'Arquivo desconhecido';

  @override
  String get import_importAndSave => 'Importar e Salvar';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'arquivo vazio';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios importados',
      one: '1 áudio importado',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Solte arquivos de áudio para importar';

  @override
  String get import_dropActive => 'Solte para importar';

  @override
  String get import_pickFailed => 'Não deu para abrir os arquivos.';

  @override
  String import_writeFailed(String name) {
    return '$name não entrou.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não abriram: $names. Use MP3, WAV, M4A ou OGG.',
      one: '1 arquivo não abriu: $names. Use MP3, WAV, M4A ou OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count arquivos não abriram: $names. Salve de novo como WAV comum ou M4A.',
      one: '$names não abriu. Salve de novo como WAV comum ou M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos passaram de 2 GB: $names.',
      one: '1 arquivo passou de 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Retomar envio interrompido';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) não terminou de subir. Continue de onde parou.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) não terminou de subir. Escolha o mesmo arquivo de novo para continuar.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'Esse não é o mesmo arquivo. Escolha o que você estava enviando.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'o envio parou em $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Escolha de novo o mesmo arquivo para continuar.';
  }

  @override
  String get recording_pickFileAgain => 'Escolher o arquivo';

  @override
  String import_largeFileWarning(String size) {
    return 'Arquivo grande ($size). Mantenha esta aba aberta até o envio terminar.';
  }

  @override
  String get import_dropTitle => 'Arraste os áudios para cá';

  @override
  String get import_needsDescription =>
      'Cada áudio precisa de uma descrição antes de enviar.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios para enviar',
      one: '1 áudio para enviar',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Tirar $name da lista';
  }

  @override
  String get import_descriptionHint =>
      'Do que trata este áudio, em pelo menos 20 letras';

  @override
  String get import_genreField => 'Gênero e subcategoria';

  @override
  String get import_speechField => 'Como foi a fala';

  @override
  String get import_toldByField => 'Quem contou';

  @override
  String get import_chooseLater => 'Escolher depois';

  @override
  String get import_dropMore => 'Arraste mais áudios para cá';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios',
      one: '1 áudio',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'Cada áudio precisa de uma descrição. Sem gênero, subcategoria, como foi a fala ou quem contou, o áudio sobe e fica em «Falta algo» até completar. Ao tocar em «Enviar», os áudios sobem na hora.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count áudios',
      one: 'Enviar 1 áudio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Escreva do que trata este áudio, em pelo menos 20 letras.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios estão sem descrição.',
      one: '1 áudio está sem descrição.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Pronto';

  @override
  String get import_withoutGenre =>
      'Sem gênero, o áudio entra como «Não classificado».';

  @override
  String get import_sameForAll => 'Mesmo gênero e narrador para todos';

  @override
  String get sendState_queued => 'Na fila';

  @override
  String get import_keepTabOpen => 'Não feche a aba enquanto envia.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áudios enviados',
      one: '1 áudio enviado',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Ver';

  @override
  String get sendState_notSent => 'Não enviada';

  @override
  String import_notSentName(String name) {
    return '$name não foi enviado.';
  }

  @override
  String get moveCategory_title => 'Mover Categoria';

  @override
  String get moveCategory_genre => 'Gênero';

  @override
  String get moveCategory_subcategory => 'Subcategoria';

  @override
  String get moveCategory_selectSubcategory => 'Selecionar subcategoria';

  @override
  String get cleaning_needsCleaning => 'Na fila';

  @override
  String get cleaning_cleaning => 'Limpando';

  @override
  String get cleaning_cleaned => 'Limpa';

  @override
  String get cleaning_cleanFailed => 'A limpeza falhou';

  @override
  String get sync_uploading => 'Enviando...';

  @override
  String sync_pending(int count) {
    return '$count pendente(s)';
  }

  @override
  String get sync_waitingForWifi =>
      'Os envios estão esperando Wi-Fi. Desative \"Enviar apenas por Wi-Fi\" para enviar por dados móveis.';

  @override
  String get profile_photoUpdated => 'Foto atualizada';

  @override
  String get profile_editName => 'Seu nome';

  @override
  String get profile_nameHint => 'Seu nome';

  @override
  String get profile_nameUpdated => 'Nome atualizado';

  @override
  String get profile_uploadingPhoto => 'Enviando a foto';

  @override
  String get profile_photoFailed =>
      'Não deu para trocar a foto. Tente de novo.';

  @override
  String profile_version(String version) {
    return 'Versão $version';
  }

  @override
  String get profile_administration => 'Administração';

  @override
  String get profile_adminDashboard => 'Painel de administração';

  @override
  String get profile_adminSubtitle => 'Projetos e limpeza';

  @override
  String get profile_account => 'Conta';

  @override
  String get profile_logOut => 'Sair';

  @override
  String get profile_deleteAccount => 'Excluir conta';

  @override
  String get profile_deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get profile_deleteAccountFailed =>
      'Não deu para excluir a conta. Tente de novo.';

  @override
  String get profile_deleteAccountWarning =>
      'Não dá para desfazer. Sua conta some, mas as gravações que você já enviou ficam nos projetos.';

  @override
  String profile_typeDelete(String word) {
    return 'Digite $word para confirmar';
  }

  @override
  String get profile_clearCacheTitle => 'Liberar espaço?';

  @override
  String get profile_clearCacheMessage =>
      'Apaga do aparelho as gravações que já foram enviadas. As que ainda não foram enviadas ficam aqui.';

  @override
  String get profile_cacheCleared => 'Espaço liberado';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Espaço liberado. $count gravações ficaram, porque ainda não foram enviadas.',
      one: 'Espaço liberado. 1 gravação ficou, porque ainda não foi enviada.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações ficaram, porque ainda não foram enviadas.',
      one: '1 gravação ficou, porque ainda não foi enviada.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gravações não puderam ser apagadas. Esse espaço não foi liberado.',
      one: '1 gravação não pôde ser apagada. Esse espaço não foi liberado.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Você entrou em $name';
  }

  @override
  String get profile_inviteDeclined => 'Convite recusado';

  @override
  String get profile_language => 'Idioma';

  @override
  String profile_lastSync(String time) {
    return 'Último envio $time';
  }

  @override
  String get profile_send => 'Envio';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando envio',
      one: '$count esperando envio',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviando $count gravações',
      one: 'Enviando $count gravação',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Tudo enviado';

  @override
  String get profile_syncNow => 'Enviar agora';

  @override
  String get profile_wifiOnly => 'Enviar só no Wi-Fi';

  @override
  String get profile_autoRemove => 'Apagar do aparelho o que já foi enviado';

  @override
  String get profile_clearCache => 'Liberar espaço agora';

  @override
  String get profile_device => 'Aparelho';

  @override
  String get profile_deviceSpace => 'Espaço no aparelho';

  @override
  String profile_freeSpace(String size) {
    return '$size livres';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'As gravações usam $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Espaço livre';

  @override
  String get profile_cannotMeasure => 'Não deu para medir agora';

  @override
  String get profile_freeUp => 'Liberar';

  @override
  String get profile_decline => 'Recusar';

  @override
  String get profile_accept => 'Aceitar';

  @override
  String get admin_title => 'Administração';

  @override
  String get admin_overview => 'Visão geral';

  @override
  String get admin_projects => 'Projetos';

  @override
  String get admin_cleaning => 'Limpeza';

  @override
  String get admin_accessRequired => 'Só para quem administra a plataforma.';

  @override
  String get admin_offline =>
      'Sem internet. Os números voltam quando a internet voltar.';

  @override
  String get admin_statsNotLoaded =>
      'Não deu para carregar os números. Puxe para tentar de novo.';

  @override
  String get admin_projectsNotLoaded =>
      'Não deu para carregar os projetos. Puxe para tentar de novo.';

  @override
  String get admin_cleaningNotLoaded =>
      'Não deu para carregar a fila de limpeza. Puxe para tentar de novo.';

  @override
  String get admin_statsNotLoadedWeb => 'Não deu para carregar os números.';

  @override
  String get admin_projectsNotLoadedWeb => 'Não deu para carregar os projetos.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'Não deu para carregar a fila de limpeza.';

  @override
  String get admin_totalProjects => 'projetos';

  @override
  String get admin_languages => 'idiomas';

  @override
  String get admin_recordings => 'gravações';

  @override
  String get admin_totalHours => 'gravados ao todo';

  @override
  String get admin_activeUsers => 'pessoas ativas';

  @override
  String get admin_projectName => 'Nome';

  @override
  String get admin_projectColumn => 'Projeto';

  @override
  String get admin_projectLanguage => 'Idioma';

  @override
  String get admin_projectMembers => 'Membros';

  @override
  String get admin_projectRecordings => 'Gravações';

  @override
  String get admin_projectDuration => 'Duração';

  @override
  String get admin_projectCreated => 'Criado em';

  @override
  String get admin_noProjects => 'Ainda não há projetos.';

  @override
  String get admin_unknownLanguage => 'Idioma desconhecido';

  @override
  String get admin_allProjects => 'Todos os projetos';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos',
      one: '1 projeto',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '1 membro',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'nenhuma gravação';

  @override
  String get admin_descriptionOptional => 'Descrição (opcional)';

  @override
  String admin_cleanSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Limpar $count marcadas',
      one: 'Limpar 1 marcada',
    );
    return '$_temp0';
  }

  @override
  String get admin_refreshCleaning => 'Atualizar';

  @override
  String get admin_noCleaningRecordings =>
      'Nenhuma gravação na fila de limpeza.';

  @override
  String get admin_cleanOnComputer =>
      'Abra no computador para limpar áudio. Aqui você vê a fila.';

  @override
  String get admin_inQueue => 'Na fila';

  @override
  String get admin_cleaningTitle => 'Gravação';

  @override
  String get admin_cleaningDuration => 'Duração';

  @override
  String get admin_cleaningSize => 'Tamanho';

  @override
  String get admin_cleaningFormat => 'Formato';

  @override
  String get admin_cleaningRecorded => 'Gravada em';

  @override
  String get admin_clean => 'Limpar';

  @override
  String get admin_markAll => 'Marcar todas';

  @override
  String admin_markRecording(String title) {
    return 'Marcar $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Limpar $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count na fila';
  }

  @override
  String admin_markedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marcadas',
      one: '1 marcada',
    );
    return '$_temp0';
  }

  @override
  String get admin_cleaningTriggered => 'Limpeza começou';

  @override
  String get admin_cleaningFailed => 'A limpeza não começou.';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'As outras não.',
      one: 'A outra não.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Limpeza começou em $success de $total gravações';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date às $time';
  }

  @override
  String get genre_narrative => 'Narrativa';

  @override
  String get genre_narrativeDesc =>
      'Histórias, relatos e formas narrativas da tradição oral';

  @override
  String get genre_poeticSong => 'Poético / Canção';

  @override
  String get genre_poeticSongDesc =>
      'Tradições orais musicais e poéticas, incluindo hinos, lamentos e poesia sapiencial';

  @override
  String get genre_instructional => 'Instrucional / Regulatório';

  @override
  String get genre_instructionalDesc =>
      'Leis, rituais, procedimentos e formas instrucionais';

  @override
  String get genre_oralDiscourse => 'Discurso Oral';

  @override
  String get genre_oralDiscourseDesc =>
      'Discursos, ensinamentos, orações e formas discursivas orais';

  @override
  String get genre_narrativeShort => 'narrativa';

  @override
  String get genre_poeticSongShort => 'poético';

  @override
  String get genre_instructionalShort => 'instrucional';

  @override
  String get genre_oralDiscourseShort => 'discurso';

  @override
  String get sub_historicalNarrative => 'Narrativa Histórica';

  @override
  String get sub_personalAccount => 'Relato Pessoal / Testemunho';

  @override
  String get sub_parable => 'Parábola / História Ilustrativa';

  @override
  String get sub_originStory => 'História de Origem / Criação';

  @override
  String get sub_legend => 'Lenda / História de Herói';

  @override
  String get sub_visionNarrative => 'Narrativa de Visão ou Sonho';

  @override
  String get sub_genealogy => 'Genealogia';

  @override
  String get sub_eventReport => 'Relato de Evento Recente';

  @override
  String get sub_hymn => 'Hino / Cântico de Adoração';

  @override
  String get sub_lament => 'Lamento';

  @override
  String get sub_funeralDirge => 'Canto Fúnebre';

  @override
  String get sub_victorySong => 'Cântico de Vitória / Celebração';

  @override
  String get sub_loveSong => 'Cântico de Amor';

  @override
  String get sub_tauntSong => 'Cântico de Escárnio / Zombaria';

  @override
  String get sub_blessing => 'Bênção';

  @override
  String get sub_curse => 'Maldição';

  @override
  String get sub_wisdomPoem => 'Poema Sapiencial / Provérbio';

  @override
  String get sub_didacticPoetry => 'Poesia Didática';

  @override
  String get sub_legalCode => 'Lei / Código Legal';

  @override
  String get sub_ritual => 'Ritual / Liturgia';

  @override
  String get sub_procedure => 'Procedimento / Instrução';

  @override
  String get sub_listInventory => 'Lista / Inventário';

  @override
  String get sub_propheticOracle => 'Oráculo Profético / Discurso';

  @override
  String get sub_exhortation => 'Exortação / Sermão';

  @override
  String get sub_wisdomTeaching => 'Ensino Sapiencial';

  @override
  String get sub_prayer => 'Oração';

  @override
  String get sub_dialogue => 'Diálogo';

  @override
  String get sub_epistle => 'Epístola / Carta';

  @override
  String get sub_apocalypticDiscourse => 'Discurso Apocalíptico';

  @override
  String get sub_ceremonialSpeech => 'Discurso Cerimonial';

  @override
  String get sub_communityMemory => 'Memória Comunitária';

  @override
  String get sub_historicalNarrativeDesc =>
      'Relatos de acontecimentos, guerras e momentos-chave da história';

  @override
  String get sub_personalAccountDesc =>
      'Histórias pessoais de experiências vividas e de fé';

  @override
  String get sub_parableDesc =>
      'Histórias simbólicas que ensinam lições morais ou espirituais';

  @override
  String get sub_originStoryDesc => 'Histórias sobre como as coisas surgiram';

  @override
  String get sub_legendDesc =>
      'Relatos de pessoas notáveis e seus grandes feitos';

  @override
  String get sub_visionNarrativeDesc =>
      'Relatos de visões divinas e sonhos proféticos';

  @override
  String get sub_genealogyDesc =>
      'Registros de linhas familiares e linhagens ancestrais';

  @override
  String get sub_eventReportDesc =>
      'Relatos de acontecimentos recentes na comunidade';

  @override
  String get sub_hymnDesc => 'Cânticos de louvor e adoração a Deus';

  @override
  String get sub_lamentDesc => 'Expressões de dor, tristeza e luto';

  @override
  String get sub_funeralDirgeDesc =>
      'Cânticos realizados durante cerimônias de luto e sepultamento';

  @override
  String get sub_victorySongDesc =>
      'Cânticos que celebram triunfos e eventos alegres';

  @override
  String get sub_loveSongDesc => 'Cânticos que expressam amor e devoção';

  @override
  String get sub_tauntSongDesc =>
      'Cânticos de escárnio dirigidos a inimigos ou infiéis';

  @override
  String get sub_blessingDesc => 'Palavras que invocam favor e proteção divina';

  @override
  String get sub_curseDesc =>
      'Pronunciamentos de julgamento ou consequência divina';

  @override
  String get sub_wisdomPoemDesc =>
      'Ditados e poemas que transmitem sabedoria prática';

  @override
  String get sub_didacticPoetryDesc =>
      'Composições poéticas destinadas a ensinar e instruir';

  @override
  String get sub_legalCodeDesc => 'Regras, estatutos e regulamentos de aliança';

  @override
  String get sub_ritualDesc =>
      'Formas prescritas de adoração e cerimônias sagradas';

  @override
  String get sub_procedureDesc =>
      'Orientações práticas e direções passo a passo';

  @override
  String get sub_listInventoryDesc =>
      'Catálogos, censos e registros organizados';

  @override
  String get sub_propheticOracleDesc => 'Mensagens entregues em nome de Deus';

  @override
  String get sub_exhortationDesc =>
      'Discursos que exortam à ação moral e espiritual';

  @override
  String get sub_wisdomTeachingDesc =>
      'Instrução sobre viver com sabedoria e retidão';

  @override
  String get sub_prayerDesc =>
      'Palavras dirigidas a Deus em adoração ou petição';

  @override
  String get sub_dialogueDesc => 'Conversas e trocas entre pessoas';

  @override
  String get sub_epistleDesc =>
      'Mensagens escritas dirigidas a comunidades ou indivíduos';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Revelações sobre os últimos tempos e o plano de Deus';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Discursos formais para ocasiões oficiais ou sagradas';

  @override
  String get sub_communityMemoryDesc =>
      'Recordações compartilhadas que preservam a identidade do grupo';

  @override
  String get register_intimate => 'Íntimo';

  @override
  String get register_casual => 'Informal';

  @override
  String get register_consultative => 'Consultivo';

  @override
  String get register_formal => 'Formal / Oficial';

  @override
  String get register_ceremonial => 'Cerimonial';

  @override
  String get register_elderAuthority => 'Ancião / Autoridade';

  @override
  String get register_religiousWorship => 'Religioso / Culto';

  @override
  String get locale_english => 'English';

  @override
  String get locale_portuguese => 'Português';

  @override
  String get locale_hindi => 'हिन्दी';

  @override
  String get locale_korean => '한국어';

  @override
  String get locale_spanish => 'Español';

  @override
  String get locale_bahasa => 'Bahasa Indonesia';

  @override
  String get locale_french => 'Français';

  @override
  String get locale_tokPisin => 'Tok Pisin';

  @override
  String get locale_swahili => 'Kiswahili';

  @override
  String get locale_arabic => 'العربية';

  @override
  String get locale_chinese => '中文';

  @override
  String get locale_selectLanguage => 'Idioma';

  @override
  String get filter_all => 'Todos';

  @override
  String get filter_pending => 'Pendentes';

  @override
  String get filter_uploaded => 'Enviados';

  @override
  String get filter_needsCleaning => 'Precisa de Limpeza';

  @override
  String get filter_unclassified => 'Não Classificado';

  @override
  String get filter_missingDescription => 'Sem descrição';

  @override
  String get detail_duration => 'Duração';

  @override
  String get detail_size => 'Tamanho';

  @override
  String get detail_cleaning => 'Limpeza';

  @override
  String get detail_retry => 'Tentar novamente';

  @override
  String get detail_notFlagged => 'Não marcado';

  @override
  String get action_flagClean => 'Marcar para Limpeza';

  @override
  String get action_clearFlag => 'Remover Marcação';

  @override
  String get projectPage_recordings => 'gravações';

  @override
  String get projectPage_hoursRecorded => 'horas gravadas';

  @override
  String get projectPage_incomplete => 'sem ficha';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações sem ficha completa. Ver quais',
      one: '1 gravação sem ficha completa. Ver quais',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Ativo';

  @override
  String get recording_paused => 'Pausado';

  @override
  String get recording_menuKeepsRecording =>
      'Você pode usar o menu enquanto grava. A gravação continua.';

  @override
  String get recording_recording => 'Gravando';

  @override
  String get recording_tapToRecord => 'Toque para Gravar';

  @override
  String get recording_sensitivity => 'Sensibilidade';

  @override
  String get recording_sensitivityLow => 'Baixa';

  @override
  String get recording_sensitivityMed => 'Média';

  @override
  String get recording_sensitivityHigh => 'Alta';

  @override
  String get recording_stopRecording => 'Parar gravação';

  @override
  String get recording_stop => 'Parar e salvar';

  @override
  String get recording_resume => 'Continuar';

  @override
  String get recording_resumeSpoken => 'Continuar gravando';

  @override
  String get recording_minimize => 'Minimizar';

  @override
  String get recording_minimizeSpoken =>
      'Minimizar. A gravação continua enquanto você usa o app';

  @override
  String get recording_pause => 'Pausar';

  @override
  String get quickRecord_subtitle => 'Classificar depois';

  @override
  String get quickRecord_classifyLater => 'Classificar depois';

  @override
  String get classify_title => 'Classificar Gravação';

  @override
  String get classify_action => 'Classificar';

  @override
  String get classify_success => 'Gravação classificada';

  @override
  String get classify_register => 'Registro';

  @override
  String get classify_selectRegister => 'Selecionar registro';

  @override
  String get classify_predominantHeader => 'CLASSIFICAÇÃO PREDOMINANTE';

  @override
  String get classify_addAlternativeTitle =>
      'Ambíguo? Adicionar classificação alternativa';

  @override
  String get classify_secondaryNote =>
      'Apenas a classificação predominante conta para os totais de tempo por gênero.';

  @override
  String get classify_secondaryGenre => 'Gênero secundário';

  @override
  String get classify_secondarySubcategory => 'Subcategoria secundária';

  @override
  String get classify_secondaryRegister => 'Registro secundário';

  @override
  String get classify_clearAlternative => 'Limpar alternativa';

  @override
  String get recording_removeSecondary => 'Remover classificação alternativa';

  @override
  String get recording_secondaryRemoved => 'Classificação alternativa removida';

  @override
  String get recording_secondaryCollisionBanner =>
      'Esta gravação tem as classificações primária e secundária iguais. Limpe a secundária ou altere a primária para sincronizar.';

  @override
  String get recording_clearSecondary => 'Limpar secundária';

  @override
  String get recording_unclassified => 'Não Classificado';

  @override
  String get recording_unclassifiedDesc => 'Gravações aguardando classificação';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Guarda gravações ainda aguardando classificação';

  @override
  String get recording_selectMicrophone => 'Microfone';

  @override
  String get recording_builtInMicrophone => 'Padrão do aparelho';

  @override
  String get recording_micPermissionNeeded =>
      'Permita o microfone para ver a lista.';

  @override
  String get recording_micPermissionButton => 'Permitir';

  @override
  String get recording_micPermissionDenied =>
      'O microfone está bloqueado nos ajustes do aparelho.';

  @override
  String get recording_noDevicesFound =>
      'Nenhum microfone encontrado. Fica o padrão do aparelho.';

  @override
  String get recording_storageLowWarnTitle => 'Pouco espaço';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Cabem cerca de $minutes minutos de gravação.';
  }

  @override
  String get recording_storageRefuseTitle => 'Sem espaço para gravar';

  @override
  String get recording_storageRefuseBody =>
      'Apague do aparelho o que já foi enviado.';

  @override
  String get recording_storageNotNow => 'Agora não';

  @override
  String get recording_storageFree => 'Liberar espaço';

  @override
  String get recording_storageRecord => 'Gravar';

  @override
  String get recording_micBlockedTitle => 'O microfone está bloqueado';

  @override
  String get recording_micBlockedBody =>
      'Libere o microfone nos ajustes do aparelho para gravar.';

  @override
  String get recording_micBlockedOpenSettings => 'Abrir ajustes';

  @override
  String get recording_storageBandTitle => 'Pouco espaço.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Cabem cerca de $minutes minutos.',
      one: 'Cabe cerca de 1 minuto.',
      zero: 'Cabe menos de 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Gravação interrompida por falta de armazenamento. Seu progresso foi salvo.';

  @override
  String recording_savedAt(String time) {
    return 'Salvo em $time';
  }

  @override
  String get recording_continuedInBackground =>
      'A gravação continuou em segundo plano.';

  @override
  String get recording_cancel => 'Cancelar';

  @override
  String get recording_recoverTitle => 'Recuperar gravação interrompida?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Encontramos cerca de $minutes min de áudio de uma sessão anterior.';
  }

  @override
  String get recording_recoverButton => 'Recuperar';

  @override
  String get recording_recoverDiscard => 'Descartar';

  @override
  String get recording_recoverFailedLastSegment =>
      'Algum áudio próximo ao fim não pôde ser lido e foi ignorado.';

  @override
  String get recording_finishFirst => 'Você está gravando. Termine antes.';

  @override
  String get recording_inProgressNotificationTitle => 'Gravação em andamento';

  @override
  String get recording_inProgressNotificationBody => 'Toque para voltar ao app';

  @override
  String get recording_finalizing => 'Finalizando gravação…';

  @override
  String get recording_combiningSegments => 'Combinando segmentos…';

  @override
  String get recording_compressingAudio => 'Comprimindo áudio…';

  @override
  String get recording_finalizationDegradedHint =>
      'A qualidade do áudio pode estar reduzida.';

  @override
  String get recording_notSavedTitle => 'Não deu para salvar';

  @override
  String get recording_notSavedKept =>
      'O áudio ficou guardado em «para salvar». Você pode salvar de lá.';

  @override
  String get recording_seeKept => 'Ver para salvar';

  @override
  String get recording_nothingKept => 'Nenhum áudio foi guardado.';

  @override
  String get recording_recordAnew => 'Gravar de novo';

  @override
  String get recording_micRefusedWeb =>
      'O navegador não deixou usar o microfone.';

  @override
  String get recording_micRefusedWebHint =>
      'Permita o microfone no cadeado ao lado do endereço.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Este navegador não consegue guardar a gravação';

  @override
  String get recording_browserCannotKeepBody =>
      'Saia da janela anônima, libere espaço no aparelho ou use outro navegador.';

  @override
  String get recording_finalizationFailedBody =>
      'Tentamos recuperar o áudio, mas nenhum segmento estava disponível.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'Não foi possível terminar de processar esta gravação. Ela está guardada nas suas gravações não salvas.';

  @override
  String get recording_finalizationErrorBack => 'Voltar';

  @override
  String get recording_discardAndReturn => 'Descartar e voltar';

  @override
  String get recording_savingRecording => 'Salvando';

  @override
  String get recording_processingYourAudio => 'Processando seu áudio';

  @override
  String get recording_dontCloseSaveNext =>
      'Não feche o app. A ficha abre em seguida.';

  @override
  String get recording_stageShortFinalizing => 'FINALIZANDO';

  @override
  String get recording_stageShortCombining => 'COMBINANDO';

  @override
  String get recording_stageShortCompressing => 'COMPRIMINDO';

  @override
  String get recording_savedQualityReduced =>
      'Salva. O som pode ter perdido qualidade.';

  @override
  String get recording_savingPleaseWait =>
      'Salvando a gravação. Espere um pouco.';

  @override
  String get profile_defaultMicrophone => 'Microfone';

  @override
  String get profile_systemDefault => 'Padrão do aparelho';

  @override
  String get profile_browserDefault => 'Padrão do navegador';

  @override
  String get error_network =>
      'Não foi possível acessar o servidor. Verifique sua conexão com a internet e tente novamente.';

  @override
  String get error_secureConnection =>
      'Não foi possível estabelecer uma conexão segura. Tente novamente mais tarde.';

  @override
  String get error_timeout =>
      'A solicitação expirou. Verifique sua conexão e tente novamente.';

  @override
  String get error_invalidCredentials =>
      'E-mail ou senha inválidos. Tente novamente.';

  @override
  String get error_userNotFound =>
      'Nenhuma conta encontrada com esse endereço de e-mail.';

  @override
  String get error_accountExists => 'Já existe uma conta com este e-mail.';

  @override
  String get error_emailRequired => 'Por favor, insira seu endereço de e-mail.';

  @override
  String get error_passwordRequired => 'Por favor, insira sua senha.';

  @override
  String get error_sessionExpired =>
      'Sua sessão expirou. Faça login novamente.';

  @override
  String get error_profileLoadFailed =>
      'Não foi possível carregar seu perfil. Tente novamente.';

  @override
  String get error_profileUpdateFailed =>
      'Não foi possível atualizar seu perfil. Tente novamente.';

  @override
  String get error_imageUploadFailed =>
      'Não foi possível enviar a imagem. Tente novamente.';

  @override
  String get error_notAuthenticated =>
      'Você não está conectado. Faça login e tente novamente.';

  @override
  String get error_noPermission =>
      'Você não tem permissão para realizar esta ação.';

  @override
  String get error_generic => 'Algo deu errado. Tente novamente mais tarde.';

  @override
  String get common_close => 'Fechar';

  @override
  String get storyteller_title => 'Narradores';

  @override
  String get storyteller_singular => 'Narrador';

  @override
  String get storyteller_addNew => 'Adicionar narrador';

  @override
  String get storyteller_createTitle => 'Novo narrador';

  @override
  String get storyteller_editTitle => 'Editar narrador';

  @override
  String get storyteller_speakerName => 'Nome';

  @override
  String get storyteller_sex => 'Sexo';

  @override
  String get storyteller_sexMale => 'Masculino';

  @override
  String get storyteller_sexFemale => 'Feminino';

  @override
  String get storyteller_age => 'Idade (opcional)';

  @override
  String get storyteller_location => 'Lugar (opcional)';

  @override
  String get storyteller_dialect => 'Dialeto (opcional)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Confirmo que a pessoa aceitou ser gravada, com um termo assinado ou o aceite dito e gravado.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Antes de gravar, peça o aceite da pessoa: um termo assinado, ou o aceite dito em voz alta e gravado. Guarde esse registro com quem cuida do projeto.';

  @override
  String get storyteller_createRequiresConnection =>
      'Criar um narrador requer conexão com a internet.';

  @override
  String get storyteller_deleteTitle => 'Excluir narrador?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'As gravações de $name ficam sem narrador.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Gravações de $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
      zero: 'Nenhuma gravação ainda',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Excluir narrador';

  @override
  String get storyteller_deleted => 'Narrador excluído';

  @override
  String get storyteller_deleteFailed => 'Não deu para excluir. Tente de novo.';

  @override
  String get storyteller_selectHint => 'Escolha um narrador';

  @override
  String get storyteller_required => 'Um narrador é obrigatório';

  @override
  String get storyteller_searchPlaceholder => 'Buscar narradores';

  @override
  String get storyteller_empty => 'Ainda não há narradores';

  @override
  String get storyteller_emptyDescription =>
      'Crie um narrador para dizer quem contou cada gravação.';

  @override
  String get storyteller_offlineNoCache =>
      'Sem internet. Os narradores aparecem quando você conectar.';

  @override
  String get storyteller_searchByNameOrPlace => 'Buscar por nome ou lugar';

  @override
  String get storyteller_recent => 'Recentes';

  @override
  String get storyteller_all => 'Todos';

  @override
  String get storyteller_newOne => 'Novo narrador';

  @override
  String get storyteller_ageValidator => 'Escreva uma idade entre 1 e 120.';

  @override
  String get storyteller_howToRecordConsent => 'Como registrar o aceite';

  @override
  String get storyteller_gotIt => 'Entendi';

  @override
  String get storyteller_dialectHint => 'Ex.: Kaingang do Paraná';

  @override
  String get storyteller_nameHint => 'Ex.: Dona Iraci';

  @override
  String get storyteller_ageHint => 'Ex.: 72';

  @override
  String get storyteller_locationHint => 'Ex.: Rio das Cobras';

  @override
  String get storyteller_saved => 'Narrador salvo';

  @override
  String storyteller_ageYearsShort(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String get filters_sheetTitle => 'Filtrar';

  @override
  String filters_removeFilter(String name) {
    return 'Tirar o filtro $name';
  }

  @override
  String get filters_sectionStatus => 'Situação neste aparelho';

  @override
  String get filters_sectionStatusHint =>
      'Filtra as gravações que já estão na tela. Funciona offline.';

  @override
  String get filters_sectionGenre => 'Gênero';

  @override
  String get filters_sectionStoryteller => 'Narrador';

  @override
  String get filters_sectionUser => 'Gravado por';

  @override
  String get filters_sectionPendency => 'O que o servidor diz que falta';

  @override
  String get filters_sectionPendencyHint =>
      'Pergunta ao servidor quais gravações ainda precisam de detalhes. Requer conexão.';

  @override
  String get filter_apply => 'Aplicar';

  @override
  String get filter_reset => 'Redefinir';

  @override
  String get filter_clearAll => 'Limpar tudo';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filtros',
      one: '1 filtro',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Qualquer pessoa';

  @override
  String get filter_userSearchHint => 'Buscar por nome ou e-mail';

  @override
  String filter_userYou(String email) {
    return 'Você · $email';
  }

  @override
  String get filter_storytellerAll => 'Qualquer narrador';

  @override
  String get filter_genreAll => 'Qualquer gênero';

  @override
  String get filter_pendencyAll => 'Qualquer campo';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Subcategoria de $genre';
  }

  @override
  String get filters_anySubcategory => 'Qualquer uma';

  @override
  String get filters_otherStoryteller => 'Outro';

  @override
  String get filters_anyStoryteller => 'Qualquer um';

  @override
  String get filters_searchOtherStoryteller => 'Buscar outro narrador';

  @override
  String get filters_anyone => 'Qualquer pessoa';

  @override
  String get filters_onlyNeedsCleaning => 'Só as marcadas para limpeza';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count gravações',
      one: 'Ver 1 gravação',
      zero: 'Ver $count gravações',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Ver gravações';

  @override
  String get detail_recordedBy => 'Gravado por';

  @override
  String get detail_storyteller => 'Narrador';

  @override
  String get recording_unknownUser => 'Usuário desconhecido';

  @override
  String get common_ok => 'OK';

  @override
  String get invite_title => 'Convidar';

  @override
  String get invite_roleMember => 'Membro';

  @override
  String get invite_roleManager => 'Gestor';

  @override
  String get invite_sendInvite => 'Enviar convite';

  @override
  String get invite_nameOrEmail => 'Nome ou e-mail';

  @override
  String get invite_atLeastTwo => 'Escreva pelo menos 2 letras.';

  @override
  String get invite_nobodyFound => 'Ninguém com esse nome tem conta no app.';

  @override
  String get invite_who => 'Quem';

  @override
  String get invite_change => 'Trocar';

  @override
  String get invite_joinsAs => 'Entra como';

  @override
  String get invite_managerCan =>
      'O gestor também convida, tira da equipe e edita o projeto.';

  @override
  String get invite_failed => 'Não deu para convidar. Tente de novo.';

  @override
  String get invite_onlyAccounts =>
      'Só aparece quem já tem conta no app. Escreva pelo menos 2 letras.';

  @override
  String get recording_recoveryInProgress => 'Recuperando…';

  @override
  String get recording_recoveryFailed => 'Falha na recuperação';

  @override
  String get recording_recoverySessionNotFound => 'Sessão não encontrada';

  @override
  String get recording_recoveryNoAudio => 'Sem áudio para recuperar';

  @override
  String get recording_recoveryConcatFailed => 'Falha ao unir os segmentos';

  @override
  String get a11y_startRecording => 'Iniciar gravação';

  @override
  String get a11y_createProject => 'Criar projeto';

  @override
  String get a11y_playAudio => 'Reproduzir áudio';

  @override
  String get a11y_pauseAudio => 'Pausar áudio';

  @override
  String get a11y_minimapScrubber =>
      'Visão geral do áudio. Toque ou arraste para navegar até uma posição.';

  @override
  String a11y_tabLabel(String label) {
    return 'Guia $label';
  }

  @override
  String get profile_adminBadge => 'Administra a plataforma';

  @override
  String get profile_setYourName => 'Defina seu nome';

  @override
  String get profile_changePhoto => 'Trocar a foto';

  @override
  String get profile_edit => 'Editar';

  @override
  String get profile_inviteAcceptFailed => 'Falha ao aceitar convite';

  @override
  String get profile_inviteDeclineFailed => 'Falha ao recusar convite';

  @override
  String get profile_typeDeleteWord => 'EXCLUIR';

  @override
  String trim_splitError(String error) {
    return 'Erro ao dividir: $error';
  }

  @override
  String get error_serverFailure =>
      'O servidor não pôde concluir a solicitação. Tente novamente.';

  @override
  String get error_importNoBytes =>
      'Este arquivo está vazio e não pode ser importado.';

  @override
  String get error_ffmpegProcessingFailed => 'Falha no processamento do áudio.';

  @override
  String get error_downloadFailed => 'Falha no download.';

  @override
  String get projectSettings_noInternet => 'Sem internet';

  @override
  String get projectSettings_noInternetDescription =>
      'O projeto abre quando a internet voltar.';

  @override
  String get recording_noAudioAvailable => 'Nenhum áudio disponível';

  @override
  String get recording_noPendingUploads => 'Sem envios pendentes';

  @override
  String get recording_uploadQueue => 'Fila de envio';

  @override
  String get recording_previewSelection => 'Pré-visualizar seleção';

  @override
  String get recording_stopPreview => 'Parar pré-visualização';

  @override
  String get recording_audioLoadFailed => 'Falha ao carregar o áudio';

  @override
  String get status_offlineNotice =>
      'Sem internet. O envio continua quando voltar.';

  @override
  String get status_noProject => 'Nenhum projeto atribuído.';

  @override
  String get status_noProjectSubtitle =>
      'Você ainda não foi adicionado a nenhum projeto. Contate seu administrador e aguarde a atribuição.';

  @override
  String get a11y_recordingInProgress =>
      'Gravação em andamento, toque para pausar';

  @override
  String get a11y_recordingPaused => 'Gravação pausada, toque para retomar';

  @override
  String get recording_audioFileNotFound => 'Arquivo de áudio não encontrado';

  @override
  String trim_segmentRemoved(int index) {
    return 'Segmento $index — removido';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Segmento $index de $total';
  }

  @override
  String get recovery_interruptedTitle => 'Gravações interrompidas';

  @override
  String recovery_startedAt(String time) {
    return 'Iniciada às $time';
  }

  @override
  String get recovery_resume => 'Continuar';

  @override
  String get recovery_save => 'Salvar';

  @override
  String get recovery_discard => 'Descartar';

  @override
  String get recovery_confirmDiscardTitle => 'Descartar gravação?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration de áudio serão apagados permanentemente.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações interrompidas — toque para continuar',
      one: '1 gravação interrompida — toque para continuar',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações não salvas',
      one: '1 gravação não salva',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Última · $duration · $time';
  }

  @override
  String get recovery_review => 'Revisar';

  @override
  String get recovery_unsavedTitle => 'Gravações não salvas';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações para revisar',
      one: '1 gravação para revisar',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Descartar todas';

  @override
  String get recovery_discardAllTitle => 'Descartar todas as gravações?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações serão apagadas permanentemente.',
      one: '1 gravação será apagada permanentemente.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'NOVO';

  @override
  String get recovery_mostRecent => 'Mais recente';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Gravação $number';
  }

  @override
  String get format_yesterday => 'Ontem';

  @override
  String get recovery_backToList => 'Agora não';

  @override
  String get upload_inProgressNotificationTitle => 'Enviando gravação';

  @override
  String get upload_inProgressNotificationBody =>
      'Enviando áudio em segundo plano';

  @override
  String get upload_completeNotificationTitle => 'Envio concluído';

  @override
  String get upload_failedNotificationTitle => 'Falha no envio';

  @override
  String get liveActivity_recordingStatus => 'Gravando';

  @override
  String get liveActivity_uploadingStatus => 'Enviando';

  @override
  String get recording_completeFicha => 'Completar ficha';

  @override
  String get recording_completeFichaTitle => 'Complete a ficha';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campos ainda em aberto. Preencha agora ou volte depois.',
      one: '1 campo ainda em aberto. Preencha agora ou volte depois.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Começar';

  @override
  String get recording_completeFichaContinue => 'Continuar';

  @override
  String get recording_pendencyClassification => 'Sem classificação';

  @override
  String get recording_pendencyClassificationContext =>
      'Gênero e registro dizem que tipo de história é esta.';

  @override
  String get recording_pendencyDescription => 'Descrição insuficiente';

  @override
  String get recording_pendencyDescriptionContext =>
      'Algumas palavras sobre o que acontece na gravação.';

  @override
  String get recording_pendencyStoryteller => 'Sem narrador';

  @override
  String get recording_pendencyStorytellerContext =>
      'Quem conta esta história.';

  @override
  String get trim_excludeRange => 'Excluir trecho';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'O servidor recusou o áudio editado ($reason). O áudio anterior continua publicado.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'O servidor recusou o áudio editado. O áudio anterior continua publicado.';

  @override
  String get recording_uploadRefusedMessage =>
      'O envio foi recusado. Você pode tentar de novo.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'o áudio não chegou ao servidor';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'o tamanho do áudio não confere com o registrado';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'o conteúdo do áudio chegou diferente do enviado';

  @override
  String get recordings_viewAll => 'Tudo';

  @override
  String get recordings_viewMissing => 'Falta algo';

  @override
  String recordings_viewMissingCount(int count) {
    return 'Falta algo · $count';
  }

  @override
  String get recordings_viewWaiting => 'Esperando';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Esperando · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando envio',
      one: '$count esperando envio',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Tentar todos de novo';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown de $total gravações',
      one: '$shown de 1 gravação',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filtro ligado: $list. Mudar';
  }

  @override
  String get recordings_filterCleaning => 'marcadas para limpeza';

  @override
  String recordings_missingLine(String list) {
    return 'Falta: $list';
  }

  @override
  String get recordings_missingGenre => 'gênero';

  @override
  String get recordings_missingRegister => 'como foi a fala';

  @override
  String get recordings_missingStoryteller => 'narrador';

  @override
  String get recordings_missingDescription => 'descrição';

  @override
  String get recordings_missingOffline =>
      'Precisa de internet para ver o que falta.';

  @override
  String get recordings_missingFailed => 'Não deu para ver o que falta agora.';

  @override
  String get recordings_seeAll => 'Ver tudo';

  @override
  String get recordings_missingRest => 'Precisa de internet para ver o resto.';

  @override
  String get recordings_missingFailedRest => 'Não deu para ver o resto agora.';

  @override
  String get profile_leavePendingTitle => 'Ainda há gravações neste aparelho';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gravações ainda não foram enviadas. Elas ficam guardadas aqui e só seguem quando você entrar de novo neste aparelho.',
      one:
          '1 gravação ainda não foi enviada. Ela fica guardada aqui e só segue quando você entrar de novo neste aparelho.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gravações ainda não foram salvas. Elas ficam guardadas aqui e só seguem quando você entrar de novo neste aparelho.',
      one:
          '1 gravação ainda não foi salva. Ela fica guardada aqui e só segue quando você entrar de novo neste aparelho.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent gravações ainda não foram enviadas',
      one: '1 gravação ainda não foi enviada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved não foram salvas',
      one: '1 não foi salva',
    );
    return '$_temp0 e $_temp1. Elas ficam guardadas aqui e só seguem quando você entrar de novo neste aparelho.';
  }

  @override
  String get profile_leaveAnyway => 'Sair mesmo assim';

  @override
  String get paraSalvar_mostRecent => 'a mais recente';

  @override
  String get paraSalvar_continue => 'Continuar gravando';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'Para salvar';

  @override
  String get paraSalvar_sentence =>
      'Ficam guardadas neste aparelho até você dizer quem contou.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Ficam guardadas neste navegador até você dizer quem contou.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descartar as $count gravações?',
      one: 'Descartar a gravação?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'Não dá para desfazer.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações descartadas',
      one: 'Gravação descartada',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'Sobre';

  @override
  String get recording_fileDetails => 'Detalhes do arquivo';

  @override
  String get recording_recordedOn => 'Gravado em';

  @override
  String get recording_part => 'Parte';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index de $count';
  }

  @override
  String get recording_splitOrigin => 'Dividida de';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Também classificada como $classification';
  }

  @override
  String get recording_secondClassification => 'Outra classificação';

  @override
  String get recording_secondChange => 'Mudar';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Além de $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Subcategoria';

  @override
  String get recording_spaceKeyHint => 'Tecla espaço: ouvir ou pausar';

  @override
  String get recording_needsTitle => 'Falta';

  @override
  String get recording_needNameTaken => 'Já existe uma gravação com esse nome.';

  @override
  String get recording_needDescriptionShort =>
      'Escreva um pouco mais na descrição para enviar.';

  @override
  String get recording_needSendStopped =>
      'O envio parou depois de várias tentativas.';

  @override
  String get recording_needAudioRefused => 'O projeto não aceitou o áudio.';

  @override
  String get recording_needEditedAudioRefused =>
      'O projeto não aceitou o áudio editado. O anterior continua no projeto.';

  @override
  String get recording_needAudioGone =>
      'O áudio desta gravação não está mais neste aparelho.';

  @override
  String get recording_needSecondaryEqual =>
      'A outra classificação é igual à principal.';

  @override
  String get recording_needDetailsNotSent =>
      'A mudança nos detalhes não foi enviada.';

  @override
  String get recording_needRename => 'Trocar o nome';

  @override
  String get recording_needWriteDescription => 'Escrever descrição';

  @override
  String get recording_needRemoveSecondary => 'Tirar a outra';

  @override
  String get recording_needEditAgain => 'Editar de novo';

  @override
  String get recording_fichaIncomplete => 'Ficha incompleta';

  @override
  String get recording_fichaSign => 'Ficha';
}
