// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get telegramCommunity => 'Comunidade no Telegram';

  @override
  String get telegramCommunityError =>
      'Não foi possível abrir o Telegram. Tente novamente.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Fechar';

  @override
  String get back => 'Voltar';

  @override
  String get finish => 'Finalizar';

  @override
  String get accept => 'Aceitar';

  @override
  String get reject => 'Rejeitar';

  @override
  String get send => 'Enviar';

  @override
  String get invite => 'Convidar';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get error => 'Erro';

  @override
  String get success => 'Sucesso';

  @override
  String get next => 'Próximo';

  @override
  String get insert => 'Inserir';

  @override
  String get qrScannerTitle => 'Escanear código';

  @override
  String get qrScannerCodeDetected => 'Código detectado';

  @override
  String get qrScannerConfirmCode => 'Este é o código correto?';

  @override
  String get qrScannerInstructions =>
      'Aponte para o código QR ou código de barras';

  @override
  String get appTitle => 'Geonity';

  @override
  String get appSubtitle => 'Observações geolocalizadas';

  @override
  String get loginTitle => 'Entrar';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'seu@email.com';

  @override
  String get loginEmailRequired => 'Insira o seu email';

  @override
  String get loginUsernameLabel => 'Utilizador/Email';

  @override
  String get loginUsernameHint => 'utilizador ou email';

  @override
  String get loginPasswordLabel => 'Palavra-passe';

  @override
  String get loginErrorMessage =>
      'Erro ao entrar. Verifique as suas credenciais.';

  @override
  String get loginUsernameRequired =>
      'Por favor insira o seu utilizador ou email';

  @override
  String get loginPasswordRequired => 'Por favor insira a sua palavra-passe';

  @override
  String get loginPasswordMinLength =>
      'A palavra-passe deve ter pelo menos 6 caracteres';

  @override
  String get loginNoAccount => 'Não tem conta? ';

  @override
  String get loginRegister => 'Registar';

  @override
  String get loginForgotPassword => 'Esqueceu-se da palavra-passe?';

  @override
  String get forgotPasswordTitle => 'Recuperar palavra-passe';

  @override
  String get forgotPasswordDescription =>
      'Insira o seu email e enviaremos um link para definir uma nova palavra-passe.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Enviar link';

  @override
  String get forgotPasswordSuccess =>
      'Se o endereço existir no Geonity, enviámos um email com instruções. Verifique a caixa de entrada e a pasta de spam.';

  @override
  String get forgotPasswordError =>
      'Não foi possível enviar o link. Tente novamente.';

  @override
  String get registerTitle => 'Criar conta';

  @override
  String get registerEmailHint => 'seu@email.com';

  @override
  String get registerEmailInvalid => 'Email inválido';

  @override
  String get registerPasswordLabel => 'Palavra-passe';

  @override
  String get registerPasswordRequired => 'Insira uma palavra-passe';

  @override
  String get registerPasswordMinLength => 'Mínimo 8 caracteres';

  @override
  String get registerPasswordRepeatLabel => 'Repetir palavra-passe';

  @override
  String get registerPasswordRepeatRequired => 'Repita a palavra-passe';

  @override
  String get registerPasswordMismatch => 'As palavras-passe não coincidem';

  @override
  String get registerCheckEmail =>
      'Verifique o seu email para confirmar a conta';

  @override
  String get registerCreateAccount => 'Criar conta';

  @override
  String get registerAlreadyHaveAccount => 'Já tem conta? ';

  @override
  String get registerSignIn => 'Entrar';

  @override
  String get navProjects => 'Projetos';

  @override
  String get navOrganizations => 'Organizações';

  @override
  String get navProfile => 'Perfil';

  @override
  String get createNewTitle => 'Criar novo';

  @override
  String get createNewProject => 'Novo Projeto';

  @override
  String get createNewOrganization => 'Nova Organização';

  @override
  String get logout => 'Terminar sessão';

  @override
  String get dangerZone => 'Zona de perigo';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountTitle => 'Eliminar conta';

  @override
  String get deleteAccountMessage =>
      'Esta ação é irreversível. A sua conta será eliminada permanentemente.';

  @override
  String get deleteAccountKeepObservations => 'Manter as minhas observações';

  @override
  String get deleteAccountObservationsWarning =>
      'Se desativar esta opção, todas as suas observações serão eliminadas.';

  @override
  String get invitationsTitle => 'Convites';

  @override
  String invitationsCount(Object count) {
    return 'Convites ($count)';
  }

  @override
  String get invitationsEmpty => 'Não tem convites pendentes';

  @override
  String get invitationAccepted => 'Convite aceite!';

  @override
  String get invitationRejected => 'Convite rejeitado';

  @override
  String get invitationToProject => 'projeto';

  @override
  String get invitationToOrganization => 'instituição';

  @override
  String get searchProjects => 'Pesquisar projetos';

  @override
  String get searchResults => 'RESULTADOS DA PESQUISA';

  @override
  String searchResultsCount(Object query, Object count) {
    return '\"$query\" - $count resultado';
  }

  @override
  String searchResultsCountPlural(Object query, Object count) {
    return '\"$query\" - $count resultados';
  }

  @override
  String get myProjects => 'Os meus projetos';

  @override
  String get exploreProjects => 'Explorar';

  @override
  String get drafts => 'Rascunhos';

  @override
  String get noDraftsTitle => 'Sem rascunhos';

  @override
  String get noDraftsSubtitle =>
      'Os projetos guardados como rascunho aparecerão aqui';

  @override
  String get continueDraft => 'Continuar a editar';

  @override
  String get noMyProjectsTitle => 'Sem projetos';

  @override
  String get noMyProjectsSubtitle => 'Junte-se a um projeto ou crie o seu';

  @override
  String get filterByCategory => 'Filtrar por categoria';

  @override
  String get category => 'Categoria';

  @override
  String projectCreatedBy(Object creator) {
    return 'Criado por: $creator';
  }

  @override
  String get projectInstitutions => 'Instituições';

  @override
  String get projectLoadError => 'Não foi possível carregar o projeto';

  @override
  String get projectDeleteConfirmTitle => 'Eliminar projeto?';

  @override
  String get projectDeleteConfirmMessage => 'Esta ação não pode ser desfeita.';

  @override
  String get projectDeleted => 'Projeto eliminado';

  @override
  String get projectDeleteError => 'Erro ao eliminar o projeto';

  @override
  String get projectAvailableOffline => 'Projeto disponível offline';

  @override
  String get projectOfflineDeleteTitle => 'Eliminar dados offline';

  @override
  String get projectOfflineDeleteMessage =>
      'Os dados e o mapa descarregado serão eliminados. As observações pendentes de sincronização não serão perdidas.';

  @override
  String get projectUpdated => 'Projeto atualizado com sucesso';

  @override
  String get projectCreated => 'Projeto criado com sucesso';

  @override
  String get projectUpdateError => 'Erro ao atualizar o projeto';

  @override
  String get projectCreateError => 'Erro ao criar o projeto';

  @override
  String get editProjectTitle => 'Editar Projeto';

  @override
  String get newProjectTitle => 'Novo Projeto';

  @override
  String get whatToEdit => 'O que deseja editar?';

  @override
  String get addCoverImage => 'Adicionar imagem de capa';

  @override
  String get projectDescriptionLabel => 'Descrição *';

  @override
  String get projectDescriptionRequired => 'Por favor insira uma descrição';

  @override
  String get globalProjectSubtitle => 'O projeto está aberto a toda a gente';

  @override
  String get addCountry => 'Adicionar país';

  @override
  String get projectPasswordLabel => 'Palavra-passe do projeto *';

  @override
  String get projectPasswordRequired =>
      'A palavra-passe é obrigatória para projetos privados';

  @override
  String get offlineProjectsShown =>
      'Sem ligação — a mostrar projetos guardados offline';

  @override
  String get organizationsTitle => 'Organizações';

  @override
  String get organizationLoadError => 'Não foi possível carregar a organização';

  @override
  String get organizationDeleteConfirmTitle => 'Eliminar organização?';

  @override
  String get organizationDeleteConfirmMessage =>
      'Esta ação não pode ser desfeita.';

  @override
  String get organizationDeleted => 'Organização eliminada';

  @override
  String get organizationDeleteError => 'Erro ao eliminar a organização';

  @override
  String get organizationLeaveConfirmTitle => 'Sair da organização';

  @override
  String get organizationLeaveConfirmMessage =>
      'Tem a certeza de que quer sair desta organização?';

  @override
  String get organizationLeft => 'Saiu da organização';

  @override
  String get organizationLeaveError => 'Erro ao sair da organização';

  @override
  String get organizationProjects => 'Projetos';

  @override
  String get organizationMembers => 'Membros';

  @override
  String get organizationRoleCreator => 'Criador';

  @override
  String get organizationRoleAdministrator => 'Administrador';

  @override
  String get organizationRoleMember => 'Membro';

  @override
  String get createOrganizationTitle => 'Criar organização';

  @override
  String get editOrganizationTitle => 'Editar organização';

  @override
  String get organizationNameLabel => 'Nome da organização';

  @override
  String get organizationNameHint => 'Escreva o nome da organização...';

  @override
  String get organizationNameRequired =>
      'Por favor insira o nome da organização';

  @override
  String get organizationBiographyLabel => 'Biografia';

  @override
  String get organizationBiographyHint =>
      'Apresente a sua organização na biografia';

  @override
  String get organizationProfileImage => 'Imagem de perfil';

  @override
  String get organizationCoverImage => 'Imagem de capa';

  @override
  String get organizationCreated => 'Organização criada com sucesso';

  @override
  String get organizationUpdated => 'Organização atualizada com sucesso';

  @override
  String get organizationCreateError => 'Erro ao criar a organização';

  @override
  String get organizationUpdateError => 'Erro ao atualizar a organização';

  @override
  String get adminAndInvitationsTitle => 'Administradores e Convites';

  @override
  String get administrators => 'Administradores';

  @override
  String get inviteAsAdminInstruction =>
      'Convide outros utilizadores como administradores do projeto';

  @override
  String get emailExampleHint => 'email@exemplo.com';

  @override
  String get creator => 'Criador';

  @override
  String get administrator => 'Administrador';

  @override
  String get inviteMemberTitle => 'Convidar membro';

  @override
  String get inviteMemberEmailLabel => 'Email';

  @override
  String get inviteMemberEmailHint => 'utilizador@exemplo.com';

  @override
  String get inviteMemberRoleLabel => 'Função';

  @override
  String get inviteMemberEmailInvalid => 'Por favor insira um email válido';

  @override
  String get invitationSent => 'Convite enviado com sucesso';

  @override
  String get invitationSendError => 'Erro ao enviar o convite';

  @override
  String get invitationSendInstruction =>
      'Convide outros utilizadores para a organização';

  @override
  String get invitationsSentLabel => 'Convites enviados:';

  @override
  String get invitationsExpireInfo => 'Os convites expiram em 7 dias';

  @override
  String get manageMembersTitle => 'Gestão de Membros';

  @override
  String get currentManagement => 'Gestão atual';

  @override
  String get pendingInvitations => 'Convites pendentes';

  @override
  String invitedBy(Object name) {
    return 'Convidado por $name';
  }

  @override
  String expires(Object date) {
    return 'Expira: $date';
  }

  @override
  String get statusPending => 'Pendente';

  @override
  String get emailRequired => 'Por favor, insira um endereço de email';

  @override
  String get emailValidRequired =>
      'Por favor, insira um endereço de email válido';

  @override
  String get emailAlreadyInvited => 'Este email já foi convidado';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapInteractive => 'Interactive map will appear here';

  @override
  String get mapNoObservations => 'Este projeto não tem mapa de observações';

  @override
  String get mapNoFieldForm =>
      'O projeto não tem um formulário de campo configurado para registar observações.';

  @override
  String get mapGettingLocation => 'A obter localização...';

  @override
  String get mapLocationServicesDisabled =>
      'Os serviços de localização estão desativados';

  @override
  String get mapLocationPermissionDenied => 'Permissões de localização negadas';

  @override
  String get mapLocationPermissionPermanentlyDenied =>
      'As permissões de localização estão permanentemente negadas';

  @override
  String mapLocationError(Object error) {
    return 'Erro ao obter a localização: $error';
  }

  @override
  String get fuzzyPrivacyNote =>
      'Por razões de privacidade, é mostrada a área aproximada de observação.';

  @override
  String get observationAdminValues => 'Valores de administração';

  @override
  String offlinePendingBadge(Object count) {
    return '$count obs. pendentes de envio';
  }

  @override
  String get offlineModeBadge => 'Modo offline';

  @override
  String observationTitle(Object id) {
    return 'Observação #$id';
  }

  @override
  String get observationDate => 'Data';

  @override
  String get observationCoordinates => 'Coordenadas';

  @override
  String get observationUser => 'Utilizador';

  @override
  String get observationDescription => 'Descrição';

  @override
  String get observationAdditionalData => 'Dados adicionais';

  @override
  String observationImages(Object count) {
    return 'Imagens ($count)';
  }

  @override
  String get observationCenterOnMap => 'Centrar no mapa';

  @override
  String get observationImageLoadError => 'Erro ao carregar a imagem';

  @override
  String get profileObservationDefault => 'Observação';

  @override
  String get addObservationTitle => 'Nova observação';

  @override
  String get addObservationSubmit => 'Enviar observação';

  @override
  String addObservationLocationError(Object error) {
    return 'Erro ao obter a localização: $error';
  }

  @override
  String get observationCreated => 'Observação criada com sucesso';

  @override
  String get observationCreateError => 'Erro ao criar a observação';

  @override
  String get offlineObservationSaved =>
      'Sem ligação — Observação guardada, será enviada quando houver sinal';

  @override
  String get selectAtLeastOneOption => 'Selecione pelo menos uma opção';

  @override
  String get fieldRequired => 'Campo obrigatório';

  @override
  String fieldEnter(Object label) {
    return 'Insira $label';
  }

  @override
  String fieldSelect(Object label) {
    return 'Selecione $label';
  }

  @override
  String get fieldSelectDate => 'Selecione data';

  @override
  String get fieldAddImage => 'Adicionar imagem';

  @override
  String get fieldScanCode => 'Escanear um código';

  @override
  String get imagePickerTitle => 'Selecionar imagem';

  @override
  String get imagePickerTakePhoto => 'Tirar foto';

  @override
  String get imagePickerChooseGallery => 'Escolher da galeria';

  @override
  String get profileEditTitle => 'Editar Perfil';

  @override
  String get profileCoverImage => 'Imagem de capa';

  @override
  String get profileCoverImageChange => 'Toque para alterar imagem';

  @override
  String get profileCoverImageAdd => 'Toque para adicionar imagem de capa';

  @override
  String get profileFirstName => 'Nome';

  @override
  String get profileFirstNameRequired => 'Por favor insira o seu nome';

  @override
  String get profileLastName => 'Apelido';

  @override
  String get profileLastNameRequired => 'Por favor insira o seu apelido';

  @override
  String get profileBiography => 'Biografia';

  @override
  String get profileBiographyHint => 'Fale-nos sobre si...';

  @override
  String get profileCountry => 'País';

  @override
  String get profileCountrySearch => 'Pesquisar país';

  @override
  String get profileCountrySearchHint => 'Comece a escrever...';

  @override
  String get profileCountrySelect => 'Selecione o seu país';

  @override
  String get profilePublic => 'Perfil público';

  @override
  String get profilePublicDescription =>
      'Permitir que outros utilizadores vejam o seu perfil';

  @override
  String get profileSaveChanges => 'Guardar Alterações';

  @override
  String get profileUpdated => 'Perfil atualizado com sucesso';

  @override
  String get profileUpdateError => 'Erro ao atualizar o perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSystem => 'Idioma do sistema';

  @override
  String get appVersion => 'Versão';

  @override
  String get whatsNew => 'Novidades';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Automático';

  @override
  String collaboratingOrganizations(Object count) {
    return '$count organizações colaboradoras';
  }

  @override
  String myObservations(Object count) {
    return 'As minhas Observações ($count)';
  }

  @override
  String myOrganizations(Object count) {
    return 'As minhas Organizações ($count)';
  }

  @override
  String get timeAgoMoment => 'Há um momento';

  @override
  String timeAgoMinutes(Object minutes) {
    return 'Há $minutes min';
  }

  @override
  String timeAgoHours(Object hours) {
    return 'Há ${hours}h';
  }

  @override
  String timeAgoDays(Object days) {
    return 'Há ${days}d';
  }

  @override
  String timeAgoWeeks(Object weeks) {
    return 'Há $weeks sem';
  }

  @override
  String timeAgoMonths(Object months) {
    return 'Há $months mês';
  }

  @override
  String timeAgoMonthsPlural(Object months) {
    return 'Há $months meses';
  }

  @override
  String timeAgoYears(Object years) {
    return 'Há $years ano';
  }

  @override
  String timeAgoYearsPlural(Object years) {
    return 'Há $years anos';
  }

  @override
  String get roleMember => 'Membro';

  @override
  String get roleAdministrator => 'Administrador';

  @override
  String get leave => 'Sair';

  @override
  String get leaveOrganization => 'Sair da organização';

  @override
  String get leaveOrganizationConfirm =>
      'Tem a certeza de que quer sair desta organização?';

  @override
  String get leftOrganization => 'Saiu da organização';

  @override
  String get leaveOrganizationError => 'Erro ao sair da organização';

  @override
  String get inviteMember => 'Convidar membro';

  @override
  String get sendInvitation => 'Enviar convite';

  @override
  String get enterValidEmail => 'Por favor insira um email válido';

  @override
  String get deleteOrganizationQuestion => 'Eliminar organização?';

  @override
  String get deleteOrganizationConfirm => 'Esta ação não pode ser desfeita.';

  @override
  String get deleteOrganizationError => 'Erro ao eliminar a organização';

  @override
  String get errorLoadingOrganization =>
      'Não foi possível carregar a organização';

  @override
  String get errorLoadingProfile => 'Erro ao carregar o perfil';

  @override
  String get gettingLocation => 'A obter localização...';

  @override
  String get locationServicesDisabled =>
      'Os serviços de localização estão desativados';

  @override
  String get locationPermissionDenied => 'Permissão de localização negada';

  @override
  String get locationPermissionDeniedPermanently =>
      'As permissões de localização estão permanentemente negadas';

  @override
  String errorGettingLocation(Object error) {
    return 'Erro ao obter a localização: $error';
  }

  @override
  String get centerOnMap => 'Centrar no mapa';

  @override
  String get selectImage => 'Selecionar imagem';

  @override
  String get takePhoto => 'Tirar foto';

  @override
  String get chooseFromGallery => 'Escolher da galeria';

  @override
  String get addImage => 'Adicionar imagem';

  @override
  String get tapToChangeImage => 'Toque para alterar imagem';

  @override
  String get tapToAddCoverImage => 'Toque para adicionar imagem de capa';

  @override
  String selectLowercase(Object label) {
    return 'Selecione $label';
  }

  @override
  String get selectTopics => 'Selecionar Temas';

  @override
  String get privateProject => 'Projeto privado';

  @override
  String get privateProjectSubtitle => 'Requer palavra-passe para aderir';

  @override
  String get privateDatabase => 'Base de dados privada';

  @override
  String get privateDatabaseSubtitle => 'Os dados não podem ser descarregados';

  @override
  String get privateProjectsRequirePassword =>
      'Os projetos privados requerem palavra-passe';

  @override
  String get saveBasicInfo => 'Guardar informação básica';

  @override
  String get saveBasicInfoSubtitle => 'Nome, descrição, privacidade, etc.';

  @override
  String get editFormFields => 'Editar campos do formulário';

  @override
  String get editFormFieldsSubtitle => 'Adicionar, editar ou eliminar campos';

  @override
  String projectHasObservations(Object count) {
    return '⚠️ Este projeto tem $count observações';
  }

  @override
  String get addOption => 'Adicionar opção';

  @override
  String get cannotDeleteFieldWithObservations =>
      'Não é possível eliminar um campo que tem observações';

  @override
  String get noFieldTypesAvailable => 'Não há tipos de campo disponíveis';

  @override
  String get cannotChangeFieldTypeWithObservations =>
      'Não é possível alterar o tipo de um campo que tem observações';

  @override
  String get selectFieldType => 'Selecionar tipo de campo';

  @override
  String fieldMustHaveOptions(Object fieldName) {
    return 'O campo \"$fieldName\" do tipo CHOICE deve ter pelo menos uma opção';
  }

  @override
  String get jsonToSend => 'JSON a enviar';

  @override
  String get noChanges => 'Sem alterações';

  @override
  String get noChangesDetected =>
      'Não foram detetadas alterações nos campos do formulário.\\n\\nNão será enviado field_form ao backend.';

  @override
  String get cannotChangeRequiredWithObservations =>
      'Não é possível alterar o estado obrigatório de um campo que tem observações';

  @override
  String get newFieldsCannotBeRequiredWithObservations =>
      'Os campos novos não podem ser obrigatórios quando já existem observações';

  @override
  String get enterEmail => 'Por favor, insira um endereço de email';

  @override
  String get enterValidEmailFormat =>
      'Por favor, insira um endereço de email válido';

  @override
  String get updateInstitutionsError => 'Erro ao atualizar as instituições';

  @override
  String get institutionsUpdated => 'Instituições atualizadas com sucesso';

  @override
  String get confirmationMessageTitle => 'Mensagem de confirmação';

  @override
  String get showPostMessageLabel => 'Mostrar mensagem após a observação';

  @override
  String get insertLinkTitle => 'Inserir ligação';

  @override
  String get linkTextLabel => 'Texto da ligação';

  @override
  String get linkUrlLabel => 'URL';

  @override
  String get editTab => 'Editar';

  @override
  String get previewTab => 'Pré-visualizar';

  @override
  String get messageHint => 'Escreva a mensagem aqui...';

  @override
  String get messageEmptyPreview => 'Sem conteúdo para pré-visualizar';

  @override
  String get messageInfo =>
      'Esta mensagem aparecerá ao utilizador após adicionar uma observação';

  @override
  String get tooltipBold => 'Negrito';

  @override
  String get tooltipItalic => 'Itálico';

  @override
  String get tooltipLink => 'Ligação';

  @override
  String get tooltipList => 'Lista';

  @override
  String get addLanguageTitle => 'Adicionar idioma';

  @override
  String get translationLanguageLabel => 'Idioma de tradução';

  @override
  String get translationSelectLanguage => 'Selecione um idioma';

  @override
  String get translationSelectLanguageHint =>
      'Selecione um idioma para ver os campos a traduzir';

  @override
  String get translationDescriptionLabel => 'Descrição';

  @override
  String get translationPostMessageLabel => 'Mensagem pós-observação';

  @override
  String translationOptionLabel(Object key) {
    return 'Opção: \"$key\"';
  }

  @override
  String translationHint(Object lang) {
    return 'Tradução em $lang...';
  }

  @override
  String get translationSectionProject => 'Projeto';

  @override
  String get translationNameLabel => 'Nome';

  @override
  String get translationSectionQuestions => 'Perguntas do formulário';

  @override
  String translationQuestionHeader(int number) {
    return 'Pergunta $number';
  }

  @override
  String get translationQuestionTextLabel => 'Texto da pergunta';

  @override
  String get translationHelpTextLabel => 'Texto de ajuda';

  @override
  String get translationSectionOptions => 'OPÇÕES';

  @override
  String get skip => 'Saltar';

  @override
  String get update => 'Atualizar';

  @override
  String get create => 'Criar';

  @override
  String get projectNameLabel => 'Nome do projeto *';

  @override
  String get projectNameRequired => 'Por favor insira um nome';

  @override
  String get searchHint => 'Pesquisar...';

  @override
  String get selectOrganizationsDialog => 'Selecionar Organizações';

  @override
  String get topicsLabel => 'Temas';

  @override
  String get organizationsLabel => 'Organizações';

  @override
  String get globalLabel => 'Global';

  @override
  String get noTopicsAvailable => 'Não há temas disponíveis';

  @override
  String get selectTopicsAction => 'Selecionar temas';

  @override
  String get noOrganizationsAvailable => 'Não há organizações disponíveis';

  @override
  String get selectOrganizationsAction => 'Selecionar organizações';

  @override
  String get fuzzyGeoposition => 'Geoposição aproximada';

  @override
  String get fuzzyGeopositionSubtitle =>
      'As observações são mostradas como áreas aproximadas, não como pontos exatos';

  @override
  String get publicMap => 'Mapa público';

  @override
  String get publicMapSubtitle =>
      'Ativa uma página de mapa pública acessível sem login';

  @override
  String get projectPublished => 'Publicado';

  @override
  String get projectDraftSubtitle =>
      'O projeto está em rascunho. Precisa de pelo menos 10 observações para ser publicado.';

  @override
  String projectDraftSubtitleWithCount(int count) {
    return 'O projeto está em rascunho. Precisa de pelo menos 10 observações para ser publicado (atualmente tem $count).';
  }

  @override
  String get projectPublishedSubtitle =>
      'O projeto está publicado e visível para todos.';

  @override
  String get projectEnded => 'Encerrado';

  @override
  String get projectEndedSubtitle =>
      'O projeto não aceita mais novas observações';

  @override
  String get emailOnObservation => 'Email ao receber observação';

  @override
  String get emailOnObservationSubtitle =>
      'Receba um email cada vez que uma observação for enviada';

  @override
  String get coverImageRequired => 'A imagem de capa é obrigatória';

  @override
  String get organizationType => 'Tipo de organização';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get optionLabelRequired => 'Texto *';

  @override
  String get optionLabelHint => 'Ex: Pouco preocupante';

  @override
  String get optionValueLabel => 'Valor (opcional)';

  @override
  String get optionValueHint => 'Ex: lc';

  @override
  String get optionsLabel => 'Opções';

  @override
  String get soonExpiry => 'Em breve';

  @override
  String get userFallback => 'Utilizador';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get viewMap => 'Ver mapa';

  @override
  String get adminBadge => 'Admin';

  @override
  String get badgeFinished => 'Finalizado';

  @override
  String get badgePrivate => 'Privado';

  @override
  String get badgeFuzzy => 'Fuzzy';

  @override
  String get badgeGlobal => 'Global';

  @override
  String get downloadCsv => 'Descarregar CSV';

  @override
  String get projectObservationsShare => 'Observações do projeto';

  @override
  String downloadErrorCode(Object code) {
    return 'Erro ao descarregar: $code';
  }

  @override
  String get csvDownloadError => 'Erro ao descarregar o CSV';

  @override
  String get noFieldFormError => 'Este projeto não tem formulário de campo';

  @override
  String get offlineDataDeleted => 'Dados offline eliminados';

  @override
  String offlineDownloadError(Object error) {
    return 'Erro ao descarregar: $error';
  }

  @override
  String get removeOfflineTooltip => 'Remover offline';

  @override
  String get makeOfflineTooltip => 'Disponibilizar offline';

  @override
  String get deleteAccountError => 'Erro ao eliminar a conta';

  @override
  String get myProfile => 'O meu Perfil';

  @override
  String get profileObservations => 'Observações';

  @override
  String get profileProjects => 'Projetos';

  @override
  String get profileOrganizationsLabel => 'Organizações';

  @override
  String createdProjectsCount(Object count) {
    return 'Projetos Criados ($count)';
  }

  @override
  String participatedProjectsCount(Object count) {
    return 'Projetos em que Participo ($count)';
  }

  @override
  String likedProjectsCount(Object count) {
    return 'Projetos que Gosto ($count)';
  }

  @override
  String get additionalData => 'Dados adicionais';

  @override
  String fieldLabelFallback(Object key) {
    return 'Campo $key';
  }

  @override
  String get boolYes => 'Sim';

  @override
  String get boolNo => 'Não';

  @override
  String get other => 'Outro';

  @override
  String get specify => 'Especifique...';

  @override
  String get noOptionsDefined => 'Sem opções definidas';

  @override
  String get backendDown => 'Servidor indisponível';

  @override
  String get noConnectionTitle => 'Sem ligação';

  @override
  String get backendDownMessage =>
      'O servidor não está a responder.\nPor favor contacte a Fundação Ibercivis.';

  @override
  String get noConnectionMessage =>
      'Por favor verifique a sua ligação à internet\ne tente novamente.';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get roleLabel => 'Função';

  @override
  String get inviteMemberHint => 'utilizador@exemplo.com';

  @override
  String get membersLabel => 'Membros';

  @override
  String get projectsLabel => 'Projetos';

  @override
  String get observationsInZone => 'Observações nesta zona';

  @override
  String get selectType => 'Selecionar tipo';

  @override
  String get more => 'Mais...';

  @override
  String get profileImageLabel => 'Imagem de perfil';

  @override
  String get coverImageLabel => 'Imagem de capa';

  @override
  String get noName => 'Sem nome';

  @override
  String get fieldNameHint => 'Nome do campo';

  @override
  String get noObservationMap => 'Este projeto não tem mapa de observações';

  @override
  String get observationZone => 'Zona de observações';

  @override
  String get helpTextHint => 'Texto de ajuda (opcional)';

  @override
  String get noOptionsAdded => 'Não há opções. Adicione pelo menos uma opção.';

  @override
  String get projectPasswordWrong => 'Palavra-passe incorreta.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get deleteAccountWeb => 'Eliminar conta';

  @override
  String get consentTitle => 'Termos e privacidade';

  @override
  String get consentSubtitle =>
      'Para continuar, deves aceitar os nossos Termos de utilização e Política de privacidade.';

  @override
  String get consentTermsLabel => 'Termos de utilização';

  @override
  String get consentAcceptButton => 'Aceitar e continuar';

  @override
  String get consentError =>
      'Erro ao guardar o consentimento. Tenta novamente.';

  @override
  String get registerTermsAccept =>
      'Aceito os Termos de utilização e a Política de privacidade';

  @override
  String get registerTermsRequired =>
      'Deves aceitar os termos para te registares';

  @override
  String get navHome => 'Início';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navManage => 'Gerir';

  @override
  String get homeHeroTitle =>
      'Ciência cidadã\npara um planeta mais sustentável';

  @override
  String get homeHeroSubtitle =>
      'Descobre, participa e gera um impacto real através das tuas observações.';

  @override
  String get homeSearchPlaceholder => 'Pesquisar projetos no Geonity';

  @override
  String get homeContinueTitle => 'Continuar a participar';

  @override
  String get homeContinueSubtitle => 'Projetos em que já participaste';

  @override
  String get homeDiscoverTitle => 'Descobrir projetos';

  @override
  String get homeDiscoverSubtitle =>
      'Explora projetos de ciência cidadã e junta-te à comunidade';

  @override
  String get homeSeeAllProjects => 'Ver todos os projetos';

  @override
  String get homeEmptyContinue =>
      'Ainda não participaste em nenhum projeto. Explora e escolhe o primeiro!';

  @override
  String get homeExploreCta => 'Explorar projetos';

  @override
  String get exploreTitle => 'Explorar projetos';

  @override
  String get exploreSubtitle =>
      'Descobre projetos ativos de ciência cidadã e encontra onde participar.';

  @override
  String get manageTitle => 'Gere os teus projetos';

  @override
  String get manageSubtitle =>
      'Cria, edita e acompanha os teus projetos de ciência cidadã.';

  @override
  String get homeManageTitle => 'Gere os teus projetos';

  @override
  String get exploreProtected => 'Protegido';

  @override
  String get exploreClearFilters => 'Limpar filtros';

  @override
  String get loginWithGoogle => 'Entrar com Google';

  @override
  String get orgPageTitle => 'Organizações';

  @override
  String get orgPageSubtitle =>
      'Descobre as entidades que promovem projetos de ciência cidadã.';

  @override
  String get orgAllTitle => 'Todas as organizações';

  @override
  String get orgAllSubtitle =>
      'Explora as organizações que fazem parte do Geonity';

  @override
  String get projectLike => 'Gosto deste projeto';

  @override
  String get projectUnlike => 'Remover gosto';

  @override
  String get discoverProjectCta => 'Conhecer projeto';

  @override
  String get mySpace => 'O meu espaço';

  @override
  String get spaceParticipation => 'Participação';

  @override
  String get spaceManagement => 'Gestão';

  @override
  String get spaceMyObservations => 'As minhas observações';

  @override
  String get spaceParticipating => 'Projetos em que participo';

  @override
  String get spaceLiked => 'Projetos de que gosto';

  @override
  String get spaceSeeAll => 'Ver todos';

  @override
  String get spaceSeeAllObservations => 'Ver todas';

  @override
  String get spaceNoObservations => 'Ainda não fizeste nenhuma observação.';

  @override
  String get spaceNoParticipation =>
      'Ainda não participas em nenhum projeto. Descobre um que te interesse.';

  @override
  String get spaceNoFavorites =>
      'Ainda não tens favoritos. Marca os projetos de que gostas em Explorar.';

  @override
  String get spaceLoginTitle => 'A tua atividade no Geonity';

  @override
  String get spaceLoginDescription =>
      'Inicia sessão para ver as tuas observações, participar e criar os teus projetos.';

  @override
  String get spaceCreateFirst => 'Criar o meu primeiro projeto';

  @override
  String get spaceCreated => 'Criados por mim';

  @override
  String get spaceManaged => 'Administrados';

  @override
  String get spaceLoadMore => 'Carregar mais';

  @override
  String get spaceProjectTab => 'Projetos';

  @override
  String get homeParticipationHeading =>
      'Participa, observa e contribui para o conhecimento científico';

  @override
  String get homeCollaboratedSubtitle =>
      'Projetos para os quais já contribuíste';

  @override
  String get homeAddObservation => 'Adicionar observação';

  @override
  String get homeNoDiscoverProjects =>
      'Não há projetos ativos para descobrir neste momento.';

  @override
  String get homeParticipationUnavailable =>
      'Não foi possível carregar a tua atividade. Podes continuar a descobrir projetos.';

  @override
  String homeObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count observações',
      one: '1 observação',
    );
    return '$_temp0';
  }

  @override
  String get exploreParticipated => 'Já participou';

  @override
  String exploreLikesCount(int count) {
    return '$count gostos';
  }

  @override
  String get exploreRemoveFavorite => 'Remover dos favoritos';

  @override
  String get exploreAddFavorite => 'Guardar nos favoritos';

  @override
  String get exploreFavoriteError => 'Não foi possível atualizar o favorito.';

  @override
  String get exploreActive => 'Ativos';

  @override
  String get exploreAll => 'Todos';

  @override
  String get exploreRecommended => 'Recomendados';

  @override
  String get exploreRelevance => 'Relevância';

  @override
  String get exploreNewest => 'Mais recentes';

  @override
  String get exploreOldest => 'Mais antigos';

  @override
  String get exploreMostObservations => 'Mais observações';

  @override
  String get exploreNameOrder => 'Nome A–Z';

  @override
  String get exploreWhere => 'Onde participar';

  @override
  String get exploreAnywhere => 'Qualquer lugar';

  @override
  String get exploreGlobalProjects => 'Projetos globais';

  @override
  String get exploreSpecificCountry => 'Um país específico';

  @override
  String get exploreIncludeGlobal => 'Incluir também projetos globais';

  @override
  String get exploreApply => 'Aplicar';

  @override
  String get exploreFilters => 'Filtros';

  @override
  String get exploreStatus => 'Estado';

  @override
  String get exploreSort => 'Ordenar';

  @override
  String get exploreSearchHint => 'Pesquisar projetos, temas, organizações...';

  @override
  String get exploreIncompleteCatalog =>
      'O servidor devolveu parte do catálogo. A pesquisa e os filtros globais exigem o catálogo completo. Pode carregar mais projetos.';

  @override
  String get exploreDiscover => 'Descubra projetos';

  @override
  String get exploreForDiscovery => 'Pode interessar-te';

  @override
  String get exploreNew => 'Novos';

  @override
  String get exploreNoDiscovery => 'Não há projetos disponíveis nesta seleção.';

  @override
  String get exploreAllProjects => 'Todos os projetos';

  @override
  String get exploreCatalogSubtitle => 'Encontre um projeto em que participar';

  @override
  String exploreResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados',
      one: '1 resultado',
    );
    return '$_temp0';
  }

  @override
  String exploreLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos carregados',
      one: '1 projeto carregado',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResults =>
      'Não há projetos correspondentes. Tente outra pesquisa ou altere os filtros.';

  @override
  String get exploreLoading => 'A carregar...';

  @override
  String get exploreThemes => 'Temáticas';

  @override
  String get exploreSearchCompact => 'Pesquisar projetos, temas...';

  @override
  String get spaceParticipatedSummary => 'Projetos em que participei';

  @override
  String spaceSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos guardados',
      one: '1 projeto guardado',
    );
    return '$_temp0';
  }

  @override
  String get spaceNewProject => 'Novo projeto';

  @override
  String get spaceSearchManaged => 'Pesquisar nos meus projetos...';

  @override
  String get spacePublished => 'Publicado';

  @override
  String get spaceNoManagedMatches => 'Nenhum projeto corresponde à pesquisa.';

  @override
  String spaceProjectReference(int id) {
    return 'Projeto $id';
  }

  @override
  String get spaceNoObservationDate => 'Data indisponível';

  @override
  String get projectStatusActive => 'Ativo';

  @override
  String get projectOptions => 'Opções do projeto';

  @override
  String get projectReadMore => 'Ver mais';

  @override
  String get projectReadLess => 'Ver menos';

  @override
  String get projectOrganizations => 'Organização responsável';

  @override
  String get projectAllOrganizations => 'Todas as organizações';

  @override
  String get projectMapTitle => 'Participa a partir do mapa do projeto';

  @override
  String get projectMapDescription =>
      'Consulta as observações e adiciona uma nova contribuição.';

  @override
  String get projectMapButton => 'Ver mapa e participar';

  @override
  String get projectClosedTitle => 'Projeto terminado';

  @override
  String get projectClosedDescription =>
      'Este projeto já não aceita novas observações. Podes continuar a consultar as contribuições realizadas.';

  @override
  String get projectClosedButton => 'Consultar observações';

  @override
  String get projectOfflineDownload => 'Descarregar para utilização offline';

  @override
  String get projectEditAction => 'Editar projeto';

  @override
  String get projectInviteAction => 'Convidar administradores';

  @override
  String get projectDataDownload => 'Descarregar dados do projeto';

  @override
  String projectDeleteNamed(String name) {
    return 'Eliminar «$name»?';
  }

  @override
  String get projectDeleteConsequences =>
      'Esta ação não pode ser anulada. O projeto e as suas observações serão eliminados.';

  @override
  String get projectPrivateAccessDescription =>
      'Introduz a palavra-passe do projeto para aceder ao mapa e participar.';

  @override
  String get projectCachedStatus => 'Guardado offline';

  @override
  String get projectCachedDescription =>
      'Liga-te para verificar o estado e as permissões atuais do projeto.';

  @override
  String get projectDraftDescription =>
      'Este projeto é um rascunho e ainda não está aberto à participação.';

  @override
  String get projectShareAction => 'Partilhar projeto';

  @override
  String get projectDeleteAction => 'Eliminar projeto';

  @override
  String get editorStart => 'Vamos criar o teu projeto';

  @override
  String get editorIntro =>
      'Começa com um nome. Depois completa a informação, configura o formulário e publica quando estiver pronto.';

  @override
  String get editorStepName => 'Dá um nome ao teu projeto';

  @override
  String get editorStepConfigure => 'Completa a configuração';

  @override
  String get editorStepPublish => 'Revê e publica';

  @override
  String get editorDraftNotice =>
      'O projeto começa como rascunho. Não será visível publicamente.';

  @override
  String get editorCreate => 'Criar rascunho e continuar';

  @override
  String get editorLocalNotice =>
      'Este rascunho está guardado apenas neste dispositivo. A sincronização de novos rascunhos precisa de uma atualização do servidor para limitar o acesso a ti e aos teus administradores.';

  @override
  String get editorResume => 'Continuar um rascunho local';

  @override
  String get editorLocal => 'Guardado neste dispositivo';

  @override
  String get editorSaving => 'A guardar…';

  @override
  String get editorChanged => 'Alterações por guardar';

  @override
  String get editorSynced => 'Sincronizado com Geonity';

  @override
  String get editorError =>
      'Erro ao guardar. As alterações são mantidas para tentares novamente.';

  @override
  String get editorInfo => 'Informação do projeto';

  @override
  String get editorInfoHint => 'Nome, descrição, capa e temas';

  @override
  String get editorForm => 'Formulário de observações';

  @override
  String get editorFormHint => 'Perguntas e tipos de resposta';

  @override
  String get editorSettings => 'Configuração';

  @override
  String get editorSettingsHint => 'Privacidade, participação e confirmação';

  @override
  String get editorMap => 'Mapa do projeto';

  @override
  String get editorMapHint => 'Vista do mapa e configuração básica';

  @override
  String get editorLanguages => 'Idiomas e traduções';

  @override
  String get editorReview => 'Rever e publicar';

  @override
  String get editorReviewHint =>
      'Verifica os requisitos de publicação. Abre cada secção para a completar.';

  @override
  String get editorReady => 'Completo';

  @override
  String get editorMissing => 'Pendente: abre esta secção para a completar';

  @override
  String get editorPublish => 'Publicar projeto';

  @override
  String get editorPublishQuestion => 'Publicar projeto?';

  @override
  String get editorKeepEditing => 'Continuar a editar';

  @override
  String get editorBackendPublish =>
      'A publicação segura precisa de uma atualização do servidor: ainda exige mais de dez observações e não separa dados de teste. O rascunho é mantido; este ecrã não publica nem elimina observações.';

  @override
  String get editorConsequences =>
      'A publicação elimina apenas observações de teste e bloqueia a estrutura do formulário.';

  @override
  String get editorTest => 'Testar projeto';

  @override
  String get editorTestingBlocked =>
      'Os testes com observações precisam de isolamento de dados e permissões no servidor. Ainda não estão disponíveis. Podes configurar o rascunho e consultar o mapa sem adicionar dados de teste.';

  @override
  String get editorStructureLocked =>
      'O formulário está protegido porque o projeto já foi publicado. Podes consultar as perguntas sem alterar a estrutura.';

  @override
  String get editorLegacyObservations =>
      'Este rascunho tem observações do sistema anterior. O formulário é preservado até o servidor distinguir dados reais e de teste.';

  @override
  String get editorAddQuestion => 'Adicionar pergunta';

  @override
  String get editorEditQuestion => 'Editar pergunta';

  @override
  String get editorQuestion => 'Pergunta';

  @override
  String get editorHelp => 'Ajuda (opcional)';

  @override
  String get editorRequired => 'Pergunta obrigatória';

  @override
  String get editorOptional => 'Opcional';

  @override
  String get editorMandatory => 'Obrigatória';

  @override
  String get editorText => 'Texto';

  @override
  String get editorNumber => 'Número';

  @override
  String get editorDate => 'Data';

  @override
  String get editorImage => 'Imagem';

  @override
  String get editorAudio => 'Áudio';

  @override
  String get editorSingle => 'Escolha única';

  @override
  String get editorMultiple => 'Escolha múltipla';

  @override
  String get editorQr => 'QR / Código de barras';

  @override
  String get editorQuestionInvalid =>
      'Escreve uma pergunta. As escolhas precisam de opções com texto e valores únicos.';

  @override
  String get editorReorder =>
      'Mantém uma pergunta premida para a mover, ou usa o menu.';

  @override
  String get editorDuplicate => 'Duplicar';

  @override
  String get editorMoveUp => 'Mover para cima';

  @override
  String get editorMoveDown => 'Mover para baixo';

  @override
  String get editorOptions => 'Opções de resposta';

  @override
  String get editorAddOption => 'Adicionar opção';

  @override
  String get editorOptionValue => 'Valor guardado';

  @override
  String get editorOptionLabel => 'Texto da opção';

  @override
  String get editorAllowOther => 'Permitir outra resposta';

  @override
  String get editorAdvanced => 'Configuração avançada';

  @override
  String get editorMapDesktop =>
      'As representações científicas podem ser preparadas como rascunhos locais na web. Ainda não são publicadas no servidor nem apresentadas na app.';

  @override
  String get editorDefaultMap =>
      'Mapa geral predefinido. Não precisas de uma visualização avançada para publicar.';

  @override
  String get editorViewMap => 'Consultar mapa';

  @override
  String get editorMapPending =>
      'O mapa fica disponível depois de sincronizar o rascunho com Geonity.';

  @override
  String get editorTranslationsHint =>
      'Um idioma basta para publicar. Gere traduções avançadas no site num computador; o editor preserva-as sem completar nem ativar traduções pendentes.';

  @override
  String get editorPrimaryLanguage => 'Idioma principal do rascunho local';

  @override
  String get editorRawUnavailable =>
      'O servidor devolve texto traduzido, não o conjunto original de idiomas. É preservado sem o substituir para proteger traduções.';

  @override
  String get editorConflict =>
      'Existe uma versão mais recente em Geonity. As alterações locais são mantidas: revê ambas antes de continuar.';

  @override
  String get editorNoPermission =>
      'Não foi possível confirmar as permissões. Não serão enviadas alterações ao projeto.';

  @override
  String get editorCoverRemoveBlocked =>
      'O servidor permite substituir a capa, mas ainda não remover uma capa guardada.';

  @override
  String get editorOrgRemoveBlocked =>
      'O servidor ainda não permite remover a última organização. Podes substituí-la por outra a que tenhas acesso.';

  @override
  String get editorDescription => 'Descrição';

  @override
  String get editorEditDescription => 'Editar descrição';

  @override
  String get editorSaveExit => 'Guardar e sair';

  @override
  String get editorNameInvalid => 'Introduz um nome entre 1 e 200 caracteres.';

  @override
  String get editorLocalOnly => 'Rascunho local';

  @override
  String get editorUnknownTranslations =>
      'Esta API não fornece uma lista completa de traduções.';

  @override
  String get editorPasswordPending =>
      'A palavra-passe não é guardada neste dispositivo. Introduz novamente antes de sincronizar.';

  @override
  String get editorReload => 'Recarregar e manter cópia local';

  @override
  String get editorReloadHint =>
      'As alterações pendentes serão guardadas noutro rascunho local. Depois abrirá a versão atual de Geonity. O projeto no servidor não será alterado.';

  @override
  String get uxCreatedProjects => 'Projetos criados';

  @override
  String get uxSpaceHint => 'Consulta e gere observações e projetos';

  @override
  String get uxAccount => 'Conta';

  @override
  String get uxAccountSettings => 'Definições da conta';

  @override
  String get uxAccountHint => 'Acesso, idioma, aparência e privacidade';

  @override
  String get uxCommunity => 'Comunidade';

  @override
  String get uxCommunityHint => 'Junta-te à comunidade Geonity';

  @override
  String get uxBaseMap => 'Mapa de base';

  @override
  String get uxBaseMapLocal =>
      'O mapa de base é guardado apenas neste dispositivo e não configura as representações científicas.';

  @override
  String get uxSatellite => 'Satélite';

  @override
  String get uxStreetMap => 'Mapa';

  @override
  String get uxDraft => 'Rascunho';

  @override
  String get uxLocalDetails => 'Informação de sincronização e testes';

  @override
  String get uxTestingUnavailable => 'Testes ainda indisponíveis';

  @override
  String get uxChangeCover => 'Alterar imagem';

  @override
  String get uxRemoveCover => 'Remover imagem';

  @override
  String get uxRemoveCoverQuestion => 'Remover esta capa do rascunho?';

  @override
  String get uxCoverError =>
      'Não é possível ler esta imagem. O ficheiro pode estar incompleto ou ser incompatível. Seleciona novamente para guardar uma capa válida.';

  @override
  String get uxSelectTopics => 'Selecionar temas';

  @override
  String get uxPrivacyParticipation => 'Privacidade e participação';

  @override
  String get uxGlobalHint => 'Participação a partir de qualquer país';

  @override
  String get uxDefaultConfirmation =>
      'Mensagem predefinida · Personalização opcional';

  @override
  String get uxPublicMapHint =>
      'Consulta o mapa conforme as permissões do projeto';

  @override
  String get uxSelectedOrganizations => 'Organizações selecionadas';

  @override
  String get uxAddOrganization => 'Adicionar organização';

  @override
  String get uxOrganizationHint =>
      'Associa as organizações que apoiam o projeto. Esta secção é opcional.';

  @override
  String get uxOrganizationSearch => 'Pesquisar as minhas organizações…';

  @override
  String get uxOrganizationEmpty =>
      'Não há organizações disponíveis com as permissões atuais. Podes continuar sem nenhuma. A gestão avançada está no site.';

  @override
  String get uxMissingCover => 'Adiciona uma imagem de capa.';

  @override
  String get uxMissingDescription => 'A descrição está vazia.';

  @override
  String get uxMissingTopics => 'Seleciona pelo menos um tema.';

  @override
  String get uxMissingQuestion => 'Adiciona pelo menos uma pergunta válida.';

  @override
  String get uxQuestionText => 'Falta o enunciado da pergunta.';

  @override
  String get uxQuestionOptions =>
      'Configura opções com texto e valores únicos não vazios.';

  @override
  String get uxCountryMissing =>
      'Seleciona pelo menos um país ou ativa Global.';

  @override
  String get uxPasswordMissing =>
      'Introduz a palavra-passe para guardar as definições privadas.';

  @override
  String get uxServerDependencies => 'Dependência do servidor';

  @override
  String get uxDefaultMapReady =>
      'Mapa predefinido · Definições avançadas opcionais';

  @override
  String get uxCoverPickerBusy => 'A preparar imagem…';

  @override
  String get uxDiscardCoverChange =>
      'A imagem selecionada será descartada e a capa no servidor será mantida.';

  @override
  String get uxPrivateDataHint => 'Impede a transferência pública dos dados';

  @override
  String get uxCustomConfirmation => 'Mensagem personalizada';

  @override
  String get uxObservationCountUnavailable => 'Observações indisponíveis';

  @override
  String get editorDeleteLocalDraft => 'Eliminar rascunho local';

  @override
  String editorDeleteLocalDraftHint(String name) {
    return '«$name» será eliminado deste dispositivo. Esta ação não pode ser anulada. Não afeta projetos nem observações do servidor.';
  }

  @override
  String get editorCopyProjectLink => 'Copiar ligação';

  @override
  String get editorLinkCopied => 'Ligação copiada';

  @override
  String get editorManageAdmins => 'Administradores';

  @override
  String get editorShareLocalUnavailable =>
      'Partilha indisponível: este rascunho está apenas no teu dispositivo.';

  @override
  String get editorShareProjectLink => 'Partilhar ligação';

  @override
  String get editorServerDraft => 'Rascunho · No servidor';

  @override
  String get observationLocationManual => 'Localização manual';

  @override
  String get observationGpsSearching => 'A procurar GPS…';

  @override
  String get observationGpsStale => 'Localização desatualizada';

  @override
  String get observationGpsUnavailable => 'GPS indisponível';

  @override
  String get observationGpsUnknown => 'Precisão GPS indisponível';

  @override
  String observationGpsAccuracy(int meters) {
    return 'Precisão GPS: ±$meters m';
  }

  @override
  String get observationGpsGood => 'Boa';

  @override
  String get observationGpsFair => 'Moderada';

  @override
  String get observationGpsLow => 'Baixa';

  @override
  String get observationGpsDisclaimer =>
      'A precisão é uma estimativa do dispositivo, não uma garantia da posição exata.';

  @override
  String get observationAdjustLocation => 'Ajustar localização';

  @override
  String get observationRecenter => 'Usar a minha localização GPS';

  @override
  String get observationMapStyle => 'Alterar mapa base';

  @override
  String get observationAdjustHint =>
      'Toque no mapa para escolher um ponto. Use o botão GPS para voltar à sua posição atual.';

  @override
  String get observationUseLocation => 'Usar esta localização';

  @override
  String get observationExpandMap => 'Ampliar e ajustar localização';

  @override
  String get observationManualHint =>
      'Ponto escolhido manualmente. O GPS não alterará esta localização.';

  @override
  String get observationGpsLive =>
      'A tua localização pode variar enquanto o sinal GPS se ajusta. Espera por uma precisão adequada e, quando estiveres satisfeito, abre o mapa e toca em “Usar esta localização” para fixar o ponto.';

  @override
  String get observationLocationReview =>
      'Reveja o ponto antes de enviar. Amplie o mapa para o ajustar.';

  @override
  String get observationReplaceImage => 'Substituir imagem';

  @override
  String get splashStartupError =>
      'Não foi possível concluir o início. Pode tentar novamente sem apagar os seus dados.';

  @override
  String get observationLocationConfirmed => 'Localização confirmada';

  @override
  String get observationLocationManualConfirmed =>
      'Localização selecionada manualmente';

  @override
  String observationConfirmedAccuracy(int meters) {
    return 'Localização confirmada · Precisão estimada ±$meters m';
  }

  @override
  String get observationConfirmedHint =>
      'Localização confirmada. O ponto permanecerá fixo até decidires alterá-lo.';

  @override
  String get observationConfirmationHint =>
      'Ao confirmar, o ponto fica fixo mesmo que o GPS mude. Toque no mapa ou recupere a posição atual.';

  @override
  String get orgMineTitle => 'As minhas organizações';

  @override
  String get orgAllShort => 'Todas';

  @override
  String get orgSearchHint => 'Pesquisar organizações…';

  @override
  String get orgTypesAll => 'Todos os tipos';

  @override
  String get orgNoResults => 'Nenhuma organização corresponde aos filtros.';

  @override
  String get orgDescriptionRequired => 'Escreva uma descrição.';

  @override
  String get orgTypeRequired => 'Selecione pelo menos um tipo válido.';

  @override
  String get orgCountriesRequired => 'Selecione pelo menos um país.';

  @override
  String get orgContactName => 'Nome de contacto';

  @override
  String get orgPrivateContactUnavailable =>
      'Este dado não será guardado até existir proteção privada.';

  @override
  String get orgContactPublic => 'Será apresentado no perfil público.';

  @override
  String get orgGlobalHelp =>
      'Ativo: países opcionais. Inativo: selecione pelo menos um país.';

  @override
  String get orgInvalidUrl =>
      'Introduza um URL válido com https:// ou http://.';

  @override
  String get orgInvalidEmail => 'Introduza um email válido.';

  @override
  String get orgImageDiscard => 'Descartar imagem selecionada';

  @override
  String get orgTypesUnavailable =>
      'Os tipos não foram carregados. Tentar novamente';

  @override
  String orgMemberCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Membros',
      one: 'Membro',
    );
    return '$_temp0';
  }

  @override
  String get orgContactTitle => 'Contacto';

  @override
  String get orgWebsiteLabel => 'Site';

  @override
  String get orgEmailLabel => 'Correio eletrónico';

  @override
  String get orgProjectsEmpty =>
      'Esta organização ainda não tem projetos associados.';

  @override
  String homePersonalObservationCount(int count) {
    return 'As tuas observações: $count';
  }

  @override
  String get onboardingTitle1 => 'A ciência cidadã começa contigo';

  @override
  String get onboardingTitle2 => 'Explora projetos';

  @override
  String get onboardingTitle3 => 'Regista as tuas observações';

  @override
  String get onboardingTitle4 => 'Cria os teus próprios projetos';

  @override
  String get onboardingBody1 =>
      'Descobre como podes contribuir para o conhecimento científico a partir de qualquer lugar.';

  @override
  String get onboardingBody2 =>
      'Encontra iniciativas de ciência cidadã, descobre o que investigam e escolhe onde participar.';

  @override
  String get onboardingBody3 =>
      'Partilha fotografias, dados e localizações através de formulários simples criados por cada projeto.';

  @override
  String get onboardingBody4 =>
      'Cria formulários, convida à participação e reúne observações para as tuas próprias investigações.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Seguinte';

  @override
  String get onboardingStart => 'Começar a explorar';

  @override
  String onboardingStep(int step) {
    return 'Passo $step de 4';
  }

  @override
  String get onboardingSaveError =>
      'Não foi possível guardar. Tenta novamente.';

  @override
  String get onboardingReadError =>
      'Não foi possível carregar as preferências de boas-vindas. Tenta novamente.';

  @override
  String get homeGuideTitle => 'O que podes fazer no Geonity';

  @override
  String get homeGuideHide => 'Ocultar';

  @override
  String get homeGuideExplore => 'Explora';

  @override
  String get homeGuideExploreBody => 'Descobre projetos de ciência cidadã.';

  @override
  String get homeGuideParticipate => 'Participa';

  @override
  String get homeGuideParticipateBody =>
      'Partilha as tuas observações e contribui para a investigação.';

  @override
  String get homeGuideCreate => 'Cria projetos';

  @override
  String get homeGuideCreateBody =>
      'Cria as tuas iniciativas e reúne observações.';

  @override
  String get homeGuideSaveError =>
      'A guia foi ocultada, mas não foi possível guardar a tua escolha.';
}
