// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get telegramCommunity => 'Comunidad en Telegram';

  @override
  String get telegramCommunityError =>
      'No se ha podido abrir Telegram. Inténtalo de nuevo.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Borrar';

  @override
  String get edit => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Volver';

  @override
  String get finish => 'Finalizar';

  @override
  String get accept => 'Aceptar';

  @override
  String get reject => 'Rechazar';

  @override
  String get send => 'Enviar';

  @override
  String get invite => 'Invitar';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';

  @override
  String get next => 'Siguiente';

  @override
  String get insert => 'Insertar';

  @override
  String get qrScannerTitle => 'Escanear código';

  @override
  String get qrScannerCodeDetected => 'Código detectado';

  @override
  String get qrScannerConfirmCode => '¿Es este el código correcto?';

  @override
  String get qrScannerInstructions => 'Apunta al código QR o código de barras';

  @override
  String get appTitle => 'Geonity';

  @override
  String get appSubtitle => 'Observaciones geolocalizadas';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'tu@email.com';

  @override
  String get loginEmailRequired => 'Introduce tu email';

  @override
  String get loginUsernameLabel => 'Username/Email';

  @override
  String get loginUsernameHint => 'usuario o email';

  @override
  String get loginPasswordLabel => 'Contraseña';

  @override
  String get loginErrorMessage =>
      'Error al iniciar sesión. Verifica tus credenciales.';

  @override
  String get loginUsernameRequired => 'Por favor ingresa tu usuario o email';

  @override
  String get loginPasswordRequired => 'Por favor ingresa tu contraseña';

  @override
  String get loginPasswordMinLength =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get loginNoAccount => '¿No tienes cuenta? ';

  @override
  String get loginRegister => 'Regístrate';

  @override
  String get loginForgotPassword => '¿Has olvidado tu contraseña?';

  @override
  String get forgotPasswordTitle => 'Recuperar contraseña';

  @override
  String get forgotPasswordDescription =>
      'Introduce tu correo y te enviaremos un enlace para crear una contraseña nueva.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Enviar enlace';

  @override
  String get forgotPasswordSuccess =>
      'Si la dirección existe en Geonity, te hemos enviado un correo con instrucciones. Revisa tu bandeja de entrada y la carpeta de spam.';

  @override
  String get forgotPasswordError =>
      'No se pudo enviar el enlace. Inténtalo de nuevo.';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get registerEmailHint => 'tu@email.com';

  @override
  String get registerEmailInvalid => 'Email no válido';

  @override
  String get registerPasswordLabel => 'Contraseña';

  @override
  String get registerPasswordRequired => 'Introduce una contraseña';

  @override
  String get registerPasswordMinLength => 'Mínimo 8 caracteres';

  @override
  String get registerPasswordRepeatLabel => 'Repetir contraseña';

  @override
  String get registerPasswordRepeatRequired => 'Repite la contraseña';

  @override
  String get registerPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get registerCheckEmail => 'Revisa tu email para confirmar tu cuenta';

  @override
  String get registerCreateAccount => 'Crear cuenta';

  @override
  String get registerAlreadyHaveAccount => '¿Ya tienes cuenta? ';

  @override
  String get registerSignIn => 'Inicia sesión';

  @override
  String get navProjects => 'Proyectos';

  @override
  String get navOrganizations => 'Organizaciones';

  @override
  String get navProfile => 'Perfil';

  @override
  String get createNewTitle => 'Crear nuevo';

  @override
  String get createNewProject => 'Nuevo Proyecto';

  @override
  String get createNewOrganization => 'Nueva Organización';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get dangerZone => 'Zona de peligro';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => 'Eliminar cuenta';

  @override
  String get deleteAccountMessage =>
      'Esta acción es irreversible. Tu cuenta será eliminada permanentemente.';

  @override
  String get deleteAccountKeepObservations => 'Mantener mis observaciones';

  @override
  String get deleteAccountObservationsWarning =>
      'Si desactivas esta opción, todas tus observaciones serán eliminadas.';

  @override
  String get invitationsTitle => 'Invitaciones';

  @override
  String invitationsCount(Object count) {
    return 'Invitaciones ($count)';
  }

  @override
  String get invitationsEmpty => 'No tienes invitaciones pendientes';

  @override
  String get invitationAccepted => '¡Invitación aceptada!';

  @override
  String get invitationRejected => 'Invitación rechazada';

  @override
  String get invitationToProject => 'proyecto';

  @override
  String get invitationToOrganization => 'institución';

  @override
  String get searchProjects => 'Buscar proyectos';

  @override
  String get searchResults => 'RESULTADOS DE BÚSQUEDA';

  @override
  String searchResultsCount(Object query, Object count) {
    return '\"$query\" - $count resultado';
  }

  @override
  String searchResultsCountPlural(Object query, Object count) {
    return '\"$query\" - $count resultados';
  }

  @override
  String get myProjects => 'Mis proyectos';

  @override
  String get exploreProjects => 'Explorar';

  @override
  String get drafts => 'Borradores';

  @override
  String get noDraftsTitle => 'Sin borradores';

  @override
  String get noDraftsSubtitle =>
      'Los proyectos que guardes como borrador aparecerán aquí';

  @override
  String get continueDraft => 'Continuar editando';

  @override
  String get noMyProjectsTitle => 'Sin proyectos';

  @override
  String get noMyProjectsSubtitle => 'Únete a un proyecto o crea el tuyo';

  @override
  String get filterByCategory => 'Filtrar por categoría';

  @override
  String get category => 'Categoría';

  @override
  String projectCreatedBy(Object creator) {
    return 'Creado por: $creator';
  }

  @override
  String get projectInstitutions => 'Instituciones';

  @override
  String get projectLoadError => 'No se pudo cargar el proyecto';

  @override
  String get projectDeleteConfirmTitle => '¿Borrar proyecto?';

  @override
  String get projectDeleteConfirmMessage => 'Esta acción no se puede deshacer.';

  @override
  String get projectDeleted => 'Proyecto eliminado';

  @override
  String get projectDeleteError => 'Error al eliminar el proyecto';

  @override
  String get projectAvailableOffline => 'Proyecto disponible sin conexión';

  @override
  String get projectOfflineDeleteTitle => 'Eliminar datos offline';

  @override
  String get projectOfflineDeleteMessage =>
      'Se eliminarán los datos y el mapa descargado. Las observaciones pendientes de sincronizar no se perderán.';

  @override
  String get projectUpdated => 'Proyecto actualizado exitosamente';

  @override
  String get projectCreated => 'Proyecto creado exitosamente';

  @override
  String get projectUpdateError => 'Error al actualizar el proyecto';

  @override
  String get projectCreateError => 'Error al crear el proyecto';

  @override
  String get editProjectTitle => 'Editar Proyecto';

  @override
  String get newProjectTitle => 'Nuevo Proyecto';

  @override
  String get whatToEdit => '¿Qué deseas editar?';

  @override
  String get addCoverImage => 'Añadir imagen de portada';

  @override
  String get projectDescriptionLabel => 'Descripción *';

  @override
  String get projectDescriptionRequired => 'Por favor ingresa una descripción';

  @override
  String get globalProjectSubtitle =>
      'El proyecto está abierto a todo el mundo';

  @override
  String get addCountry => 'Añadir país';

  @override
  String get projectPasswordLabel => 'Contraseña del proyecto *';

  @override
  String get projectPasswordRequired =>
      'La contraseña es obligatoria para proyectos privados';

  @override
  String get offlineProjectsShown =>
      'Sin conexión — mostrando proyectos guardados offline';

  @override
  String get organizationsTitle => 'Organizaciones';

  @override
  String get organizationLoadError => 'No se pudo cargar la organización';

  @override
  String get organizationDeleteConfirmTitle => '¿Borrar organización?';

  @override
  String get organizationDeleteConfirmMessage =>
      'Esta acción no se puede deshacer.';

  @override
  String get organizationDeleted => 'Organización eliminada';

  @override
  String get organizationDeleteError => 'Error al eliminar la organización';

  @override
  String get organizationLeaveConfirmTitle => 'Abandonar organización';

  @override
  String get organizationLeaveConfirmMessage =>
      '¿Estás seguro de que quieres abandonar esta organización?';

  @override
  String get organizationLeft => 'Has abandonado la organización';

  @override
  String get organizationLeaveError => 'Error al abandonar la organización';

  @override
  String get organizationProjects => 'Proyectos';

  @override
  String get organizationMembers => 'Miembros';

  @override
  String get organizationRoleCreator => 'Creador';

  @override
  String get organizationRoleAdministrator => 'Administrador';

  @override
  String get organizationRoleMember => 'Miembro';

  @override
  String get createOrganizationTitle => 'Crear organización';

  @override
  String get editOrganizationTitle => 'Editar organización';

  @override
  String get organizationNameLabel => 'Nombre de la organización';

  @override
  String get organizationNameHint => 'Escribe el nombre de la organización...';

  @override
  String get organizationNameRequired =>
      'Por favor ingresa el nombre de la organización';

  @override
  String get organizationBiographyLabel => 'Biografía';

  @override
  String get organizationBiographyHint =>
      'Presenta tu organización en la biografía';

  @override
  String get organizationProfileImage => 'Imagen del perfil';

  @override
  String get organizationCoverImage => 'Imagen de portada';

  @override
  String get organizationCreated => 'Organización creada exitosamente';

  @override
  String get organizationUpdated => 'Organización actualizada exitosamente';

  @override
  String get organizationCreateError => 'Error al crear la organización';

  @override
  String get organizationUpdateError => 'Error al actualizar la organización';

  @override
  String get adminAndInvitationsTitle => 'Administradores e Invitaciones';

  @override
  String get administrators => 'Administradores';

  @override
  String get inviteAsAdminInstruction =>
      'Invita a otros usuarios como administradores del proyecto';

  @override
  String get emailExampleHint => 'correo@ejemplo.com';

  @override
  String get creator => 'Creador';

  @override
  String get administrator => 'Administrador';

  @override
  String get inviteMemberTitle => 'Invitar miembro';

  @override
  String get inviteMemberEmailLabel => 'Email';

  @override
  String get inviteMemberEmailHint => 'usuario@ejemplo.com';

  @override
  String get inviteMemberRoleLabel => 'Rol';

  @override
  String get inviteMemberEmailInvalid => 'Por favor ingresa un email válido';

  @override
  String get invitationSent => 'Invitación enviada correctamente';

  @override
  String get invitationSendError => 'Error al enviar la invitación';

  @override
  String get invitationSendInstruction =>
      'Invita a otros usuarios a la organización';

  @override
  String get invitationsSentLabel => 'Invitaciones enviadas:';

  @override
  String get invitationsExpireInfo => 'Las invitaciones expiran en 7 días';

  @override
  String get manageMembersTitle => 'Gestión de Miembros';

  @override
  String get currentManagement => 'Gestión actual';

  @override
  String get pendingInvitations => 'Invitaciones pendientes';

  @override
  String invitedBy(Object name) {
    return 'Invitado por $name';
  }

  @override
  String expires(Object date) {
    return 'Expira: $date';
  }

  @override
  String get statusPending => 'Pendiente';

  @override
  String get emailRequired => 'Por favor, introduce un correo electrónico';

  @override
  String get emailValidRequired =>
      'Por favor, introduce un correo electrónico válido';

  @override
  String get emailAlreadyInvited => 'Este correo ya ha sido invitado';

  @override
  String get mapTitle => 'Mapa';

  @override
  String get mapInteractive => 'Interactive map will appear here';

  @override
  String get mapNoObservations =>
      'Este proyecto no tiene mapa de observaciones';

  @override
  String get mapNoFieldForm =>
      'El proyecto no cuenta con un formulario de campo configurado para registrar observaciones.';

  @override
  String get mapGettingLocation => 'Obteniendo ubicación...';

  @override
  String get mapLocationServicesDisabled =>
      'Los servicios de ubicación están desactivados';

  @override
  String get mapLocationPermissionDenied => 'Permisos de ubicación denegados';

  @override
  String get mapLocationPermissionPermanentlyDenied =>
      'Los permisos de ubicación están permanentemente denegados';

  @override
  String mapLocationError(Object error) {
    return 'Error al obtener la ubicación: $error';
  }

  @override
  String get fuzzyPrivacyNote =>
      'Por razones de privacidad, se muestra la zona aproximada de observación.';

  @override
  String get observationAdminValues => 'Valores de administración';

  @override
  String offlinePendingBadge(Object count) {
    return '$count obs. pendientes de envío';
  }

  @override
  String get offlineModeBadge => 'Modo sin conexión';

  @override
  String observationTitle(Object id) {
    return 'Observación #$id';
  }

  @override
  String get observationDate => 'Fecha';

  @override
  String get observationCoordinates => 'Coordenadas';

  @override
  String get observationUser => 'Usuario';

  @override
  String get observationDescription => 'Descripción';

  @override
  String get observationAdditionalData => 'Datos adicionales';

  @override
  String observationImages(Object count) {
    return 'Imágenes ($count)';
  }

  @override
  String get observationCenterOnMap => 'Centrar en el mapa';

  @override
  String get observationImageLoadError => 'Error al cargar la imagen';

  @override
  String get profileObservationDefault => 'Observación';

  @override
  String get addObservationTitle => 'Nueva observación';

  @override
  String get addObservationSubmit => 'Enviar observación';

  @override
  String addObservationLocationError(Object error) {
    return 'Error al obtener ubicación: $error';
  }

  @override
  String get observationCreated => 'Observación creada exitosamente';

  @override
  String get observationCreateError => 'Error al crear la observación';

  @override
  String get offlineObservationSaved =>
      'Sin conexión — Observación guardada, se enviará al recuperar señal';

  @override
  String get selectAtLeastOneOption => 'Selecciona al menos una opción';

  @override
  String get fieldRequired => 'Campo requerido';

  @override
  String fieldEnter(Object label) {
    return 'Ingresa $label';
  }

  @override
  String fieldSelect(Object label) {
    return 'Selecciona $label';
  }

  @override
  String get fieldSelectDate => 'Selecciona fecha';

  @override
  String get fieldAddImage => 'Agregar imagen';

  @override
  String get fieldScanCode => 'Escanea un código';

  @override
  String get imagePickerTitle => 'Seleccionar imagen';

  @override
  String get imagePickerTakePhoto => 'Tomar foto';

  @override
  String get imagePickerChooseGallery => 'Elegir de galería';

  @override
  String get profileEditTitle => 'Editar Perfil';

  @override
  String get profileCoverImage => 'Imagen de portada';

  @override
  String get profileCoverImageChange => 'Toca para cambiar imagen';

  @override
  String get profileCoverImageAdd => 'Toca para agregar imagen de portada';

  @override
  String get profileFirstName => 'Nombre';

  @override
  String get profileFirstNameRequired => 'Por favor ingresa tu nombre';

  @override
  String get profileLastName => 'Apellido';

  @override
  String get profileLastNameRequired => 'Por favor ingresa tu apellido';

  @override
  String get profileBiography => 'Biografía';

  @override
  String get profileBiographyHint => 'Cuéntanos sobre ti...';

  @override
  String get profileCountry => 'País';

  @override
  String get profileCountrySearch => 'Buscar país';

  @override
  String get profileCountrySearchHint => 'Empieza a escribir...';

  @override
  String get profileCountrySelect => 'Selecciona tu país';

  @override
  String get profilePublic => 'Perfil público';

  @override
  String get profilePublicDescription =>
      'Permite que otros usuarios vean tu perfil';

  @override
  String get profileSaveChanges => 'Guardar Cambios';

  @override
  String get profileUpdated => 'Perfil actualizado exitosamente';

  @override
  String get profileUpdateError => 'Error al actualizar el perfil';

  @override
  String get settings => 'Configuración';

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
  String get languageSystem => 'Idioma del sistema';

  @override
  String get appVersion => 'Versión';

  @override
  String get whatsNew => 'Novedades';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Automático';

  @override
  String collaboratingOrganizations(Object count) {
    return '$count organizaciones colaboradoras';
  }

  @override
  String myObservations(Object count) {
    return 'Mis Observaciones ($count)';
  }

  @override
  String myOrganizations(Object count) {
    return 'Mis Organizaciones ($count)';
  }

  @override
  String get timeAgoMoment => 'Hace un momento';

  @override
  String timeAgoMinutes(Object minutes) {
    return 'Hace $minutes min';
  }

  @override
  String timeAgoHours(Object hours) {
    return 'Hace ${hours}h';
  }

  @override
  String timeAgoDays(Object days) {
    return 'Hace ${days}d';
  }

  @override
  String timeAgoWeeks(Object weeks) {
    return 'Hace $weeks sem';
  }

  @override
  String timeAgoMonths(Object months) {
    return 'Hace $months mes';
  }

  @override
  String timeAgoMonthsPlural(Object months) {
    return 'Hace $months meses';
  }

  @override
  String timeAgoYears(Object years) {
    return 'Hace $years año';
  }

  @override
  String timeAgoYearsPlural(Object years) {
    return 'Hace $years años';
  }

  @override
  String get roleMember => 'Miembro';

  @override
  String get roleAdministrator => 'Administrador';

  @override
  String get leave => 'Abandonar';

  @override
  String get leaveOrganization => 'Abandonar organización';

  @override
  String get leaveOrganizationConfirm =>
      '¿Estás seguro de que quieres abandonar esta organización?';

  @override
  String get leftOrganization => 'Has abandonado la organización';

  @override
  String get leaveOrganizationError => 'Error al abandonar la organización';

  @override
  String get inviteMember => 'Invitar miembro';

  @override
  String get sendInvitation => 'Enviar invitación';

  @override
  String get enterValidEmail => 'Por favor ingresa un email válido';

  @override
  String get deleteOrganizationQuestion => '¿Borrar organización?';

  @override
  String get deleteOrganizationConfirm => 'Esta acción no se puede deshacer.';

  @override
  String get deleteOrganizationError => 'Error al eliminar la organización';

  @override
  String get errorLoadingOrganization => 'No se pudo cargar la organización';

  @override
  String get errorLoadingProfile => 'Error al cargar el perfil';

  @override
  String get gettingLocation => 'Obteniendo ubicación...';

  @override
  String get locationServicesDisabled =>
      'Los servicios de ubicación están desactivados';

  @override
  String get locationPermissionDenied => 'Permisos de ubicación denegados';

  @override
  String get locationPermissionDeniedPermanently =>
      'Los permisos de ubicación están permanentemente denegados';

  @override
  String errorGettingLocation(Object error) {
    return 'Error al obtener la ubicación: $error';
  }

  @override
  String get centerOnMap => 'Centrar en el mapa';

  @override
  String get selectImage => 'Seleccionar imagen';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseFromGallery => 'Elegir de galería';

  @override
  String get addImage => 'Agregar imagen';

  @override
  String get tapToChangeImage => 'Toca para cambiar imagen';

  @override
  String get tapToAddCoverImage => 'Toca para agregar imagen de portada';

  @override
  String selectLowercase(Object label) {
    return 'Selecciona $label';
  }

  @override
  String get selectTopics => 'Seleccionar Temas';

  @override
  String get privateProject => 'Proyecto privado';

  @override
  String get privateProjectSubtitle => 'Requiere contraseña para unirse';

  @override
  String get privateDatabase => 'Base de datos privada';

  @override
  String get privateDatabaseSubtitle => 'Los datos no se pueden descargar';

  @override
  String get privateProjectsRequirePassword =>
      'Los proyectos privados requieren contraseña';

  @override
  String get saveBasicInfo => 'Guardar información básica';

  @override
  String get saveBasicInfoSubtitle => 'Nombre, descripción, privacidad, etc.';

  @override
  String get editFormFields => 'Editar campos del formulario';

  @override
  String get editFormFieldsSubtitle => 'Añadir, editar o eliminar campos';

  @override
  String projectHasObservations(Object count) {
    return '⚠️ Este proyecto tiene $count observaciones';
  }

  @override
  String get addOption => 'Añadir opción';

  @override
  String get cannotDeleteFieldWithObservations =>
      'No se puede eliminar un campo que tiene observaciones';

  @override
  String get noFieldTypesAvailable => 'No hay tipos de campo disponibles';

  @override
  String get cannotChangeFieldTypeWithObservations =>
      'No se puede cambiar el tipo de un campo que tiene observaciones';

  @override
  String get selectFieldType => 'Seleccionar tipo de campo';

  @override
  String fieldMustHaveOptions(Object fieldName) {
    return 'El campo \"$fieldName\" de tipo CHOICE debe tener al menos una opción';
  }

  @override
  String get jsonToSend => 'JSON a enviar';

  @override
  String get noChanges => 'Sin cambios';

  @override
  String get noChangesDetected =>
      'No se detectaron cambios en los campos del formulario.\\n\\nNo se enviará field_form al backend.';

  @override
  String get cannotChangeRequiredWithObservations =>
      'No se puede cambiar el estado obligatorio de un campo que tiene observaciones';

  @override
  String get newFieldsCannotBeRequiredWithObservations =>
      'Los campos nuevos no pueden ser obligatorios cuando ya hay observaciones';

  @override
  String get enterEmail => 'Por favor, introduce un correo electrónico';

  @override
  String get enterValidEmailFormat =>
      'Por favor, introduce un correo electrónico válido';

  @override
  String get updateInstitutionsError => 'Error al actualizar las instituciones';

  @override
  String get institutionsUpdated => 'Instituciones actualizadas correctamente';

  @override
  String get confirmationMessageTitle => 'Mensaje de confirmación';

  @override
  String get showPostMessageLabel => 'Mostrar mensaje tras la observación';

  @override
  String get insertLinkTitle => 'Insertar enlace';

  @override
  String get linkTextLabel => 'Texto del enlace';

  @override
  String get linkUrlLabel => 'URL';

  @override
  String get editTab => 'Editar';

  @override
  String get previewTab => 'Previsualizar';

  @override
  String get messageHint => 'Escribe el mensaje aquí...';

  @override
  String get messageEmptyPreview => 'Sin contenido para previsualizar';

  @override
  String get messageInfo =>
      'Este mensaje aparecerá al usuario tras añadir una observación';

  @override
  String get tooltipBold => 'Negrita';

  @override
  String get tooltipItalic => 'Cursiva';

  @override
  String get tooltipLink => 'Enlace';

  @override
  String get tooltipList => 'Lista';

  @override
  String get addLanguageTitle => 'Añadir idioma';

  @override
  String get translationLanguageLabel => 'Idioma de traducción';

  @override
  String get translationSelectLanguage => 'Selecciona un idioma';

  @override
  String get translationSelectLanguageHint =>
      'Selecciona un idioma para ver los campos a traducir';

  @override
  String get translationDescriptionLabel => 'Descripción';

  @override
  String get translationPostMessageLabel => 'Mensaje post-observación';

  @override
  String translationOptionLabel(Object key) {
    return 'Opción: \"$key\"';
  }

  @override
  String translationHint(Object lang) {
    return 'Traducción en $lang...';
  }

  @override
  String get translationSectionProject => 'Proyecto';

  @override
  String get translationNameLabel => 'Nombre';

  @override
  String get translationSectionQuestions => 'Preguntas del formulario';

  @override
  String translationQuestionHeader(int number) {
    return 'Pregunta $number';
  }

  @override
  String get translationQuestionTextLabel => 'Texto de la pregunta';

  @override
  String get translationHelpTextLabel => 'Texto de ayuda';

  @override
  String get translationSectionOptions => 'OPCIONES';

  @override
  String get skip => 'Omitir';

  @override
  String get update => 'Actualizar';

  @override
  String get create => 'Crear';

  @override
  String get projectNameLabel => 'Nombre del proyecto *';

  @override
  String get projectNameRequired => 'Por favor ingresa un nombre';

  @override
  String get searchHint => 'Buscar...';

  @override
  String get selectOrganizationsDialog => 'Seleccionar Organizaciones';

  @override
  String get topicsLabel => 'Temas';

  @override
  String get organizationsLabel => 'Organizaciones';

  @override
  String get globalLabel => 'Global';

  @override
  String get noTopicsAvailable => 'No hay temas disponibles';

  @override
  String get selectTopicsAction => 'Seleccionar temas';

  @override
  String get noOrganizationsAvailable => 'No hay organizaciones disponibles';

  @override
  String get selectOrganizationsAction => 'Seleccionar organizaciones';

  @override
  String get fuzzyGeoposition => 'Geoposición aproximada';

  @override
  String get fuzzyGeopositionSubtitle =>
      'Las observaciones se muestran como zonas aproximadas, no como puntos exactos';

  @override
  String get publicMap => 'Mapa público';

  @override
  String get publicMapSubtitle =>
      'Activa una página de mapa pública accesible sin inicio de sesión';

  @override
  String get projectPublished => 'Publicado';

  @override
  String get projectDraftSubtitle =>
      'El proyecto está en borrador. Necesita al menos 10 observaciones para publicarse.';

  @override
  String projectDraftSubtitleWithCount(int count) {
    return 'El proyecto está en borrador. Necesita al menos 10 observaciones para publicarse (actualmente tiene $count).';
  }

  @override
  String get projectPublishedSubtitle =>
      'El proyecto está publicado y visible para todos.';

  @override
  String get projectEnded => 'Finalizado';

  @override
  String get projectEndedSubtitle =>
      'El proyecto ya no acepta nuevas observaciones';

  @override
  String get emailOnObservation => 'Email al recibir observación';

  @override
  String get emailOnObservationSubtitle =>
      'Recibe un email cada vez que llegue una observación';

  @override
  String get coverImageRequired => 'La imagen de portada es obligatoria';

  @override
  String get organizationType => 'Tipo de organización';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get optionLabelRequired => 'Texto *';

  @override
  String get optionLabelHint => 'Ej: Preocupación menor';

  @override
  String get optionValueLabel => 'Valor (opcional)';

  @override
  String get optionValueHint => 'Ej: lc';

  @override
  String get optionsLabel => 'Opciones';

  @override
  String get soonExpiry => 'Pronto';

  @override
  String get userFallback => 'Usuario';

  @override
  String get retry => 'Reintentar';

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
  String get downloadCsv => 'Descargar CSV';

  @override
  String get projectObservationsShare => 'Observaciones del proyecto';

  @override
  String downloadErrorCode(Object code) {
    return 'Error al descargar: $code';
  }

  @override
  String get csvDownloadError => 'Error al descargar el CSV';

  @override
  String get noFieldFormError => 'Este proyecto no tiene formulario de campo';

  @override
  String get offlineDataDeleted => 'Datos offline eliminados';

  @override
  String offlineDownloadError(Object error) {
    return 'Error al descargar: $error';
  }

  @override
  String get removeOfflineTooltip => 'Eliminar offline';

  @override
  String get makeOfflineTooltip => 'Hacer disponible offline';

  @override
  String get deleteAccountError => 'Error al eliminar la cuenta';

  @override
  String get myProfile => 'Mi Perfil';

  @override
  String get profileObservations => 'Observaciones';

  @override
  String get profileProjects => 'Proyectos';

  @override
  String get profileOrganizationsLabel => 'Organizaciones';

  @override
  String createdProjectsCount(Object count) {
    return 'Proyectos Creados ($count)';
  }

  @override
  String participatedProjectsCount(Object count) {
    return 'Proyectos en los que Participo ($count)';
  }

  @override
  String likedProjectsCount(Object count) {
    return 'Proyectos que me Gustan ($count)';
  }

  @override
  String get additionalData => 'Datos adicionales';

  @override
  String fieldLabelFallback(Object key) {
    return 'Campo $key';
  }

  @override
  String get boolYes => 'Sí';

  @override
  String get boolNo => 'No';

  @override
  String get other => 'Otro';

  @override
  String get specify => 'Especifica...';

  @override
  String get noOptionsDefined => 'Sin opciones definidas';

  @override
  String get backendDown => 'Servidor caído';

  @override
  String get noConnectionTitle => 'Sin conexión';

  @override
  String get backendDownMessage =>
      'El servidor no responde.\nPor favor contacte con la Fundación Ibercivis.';

  @override
  String get noConnectionMessage =>
      'Por favor comprueba tu conexión a internet\ne inténtalo de nuevo.';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get roleLabel => 'Rol';

  @override
  String get inviteMemberHint => 'usuario@ejemplo.com';

  @override
  String get membersLabel => 'Miembros';

  @override
  String get projectsLabel => 'Proyectos';

  @override
  String get observationsInZone => 'Observaciones en esta zona';

  @override
  String get selectType => 'Seleccionar tipo';

  @override
  String get more => 'Más...';

  @override
  String get profileImageLabel => 'Imagen del perfil';

  @override
  String get coverImageLabel => 'Imagen de portada';

  @override
  String get noName => 'Sin nombre';

  @override
  String get fieldNameHint => 'Nombre del campo';

  @override
  String get noObservationMap => 'Este proyecto no tiene mapa de observaciones';

  @override
  String get observationZone => 'Zona de observaciones';

  @override
  String get helpTextHint => 'Texto de ayuda (opcional)';

  @override
  String get noOptionsAdded => 'No hay opciones. Añade al menos una opción.';

  @override
  String get projectPasswordWrong => 'Contraseña incorrecta.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get deleteAccountWeb => 'Eliminar cuenta';

  @override
  String get consentTitle => 'Términos y privacidad';

  @override
  String get consentSubtitle =>
      'Para continuar, debes aceptar nuestros Términos de uso y Política de privacidad.';

  @override
  String get consentTermsLabel => 'Términos de uso';

  @override
  String get consentAcceptButton => 'Acepto y continuar';

  @override
  String get consentError =>
      'Error al guardar el consentimiento. Inténtalo de nuevo.';

  @override
  String get registerTermsAccept =>
      'Acepto los Términos de uso y la Política de privacidad';

  @override
  String get registerTermsRequired =>
      'Debes aceptar los términos para registrarte';

  @override
  String get navHome => 'Inicio';

  @override
  String get navExplore => 'Explorar';

  @override
  String get navManage => 'Gestionar';

  @override
  String get homeHeroTitle =>
      'Ciencia ciudadana\npara un planeta más sostenible';

  @override
  String get homeHeroSubtitle =>
      'Descubre, participa y genera un impacto real a través de tus observaciones.';

  @override
  String get homeSearchPlaceholder => 'Buscar proyectos en Geonity';

  @override
  String get homeContinueTitle => 'Continuar participando';

  @override
  String get homeContinueSubtitle => 'Proyectos en los que ya has participado';

  @override
  String get homeDiscoverTitle => 'Descubrir proyectos';

  @override
  String get homeDiscoverSubtitle =>
      'Explora proyectos de ciencia ciudadana y únete a la comunidad';

  @override
  String get homeSeeAllProjects => 'Ver todos los proyectos';

  @override
  String get homeEmptyContinue =>
      'Aún no has participado en ningún proyecto. ¡Explora y elige el primero!';

  @override
  String get homeExploreCta => 'Explorar proyectos';

  @override
  String get exploreTitle => 'Explorar proyectos';

  @override
  String get exploreSubtitle =>
      'Descubre proyectos activos de ciencia ciudadana y encuentra dónde participar.';

  @override
  String get manageTitle => 'Gestiona tus proyectos';

  @override
  String get manageSubtitle =>
      'Crea, edita y supervisa tus proyectos de ciencia ciudadana.';

  @override
  String get homeManageTitle => 'Gestiona tus proyectos';

  @override
  String get exploreProtected => 'Protegido';

  @override
  String get exploreClearFilters => 'Limpiar filtros';

  @override
  String get loginWithGoogle => 'Entrar con Google';

  @override
  String get orgPageTitle => 'Organizaciones';

  @override
  String get orgPageSubtitle =>
      'Descubre las entidades que impulsan proyectos de ciencia ciudadana.';

  @override
  String get orgAllTitle => 'Todas las organizaciones';

  @override
  String get orgAllSubtitle =>
      'Explora todas las organizaciones que forman parte de Geonity';

  @override
  String get projectLike => 'Me gusta este proyecto';

  @override
  String get projectUnlike => 'Quitar me gusta';

  @override
  String get discoverProjectCta => 'Conocer proyecto';

  @override
  String get mySpace => 'Mi espacio';

  @override
  String get spaceParticipation => 'Participación';

  @override
  String get spaceManagement => 'Gestión';

  @override
  String get spaceMyObservations => 'Mis observaciones';

  @override
  String get spaceParticipating => 'Proyectos en los que participo';

  @override
  String get spaceLiked => 'Proyectos que me gustan';

  @override
  String get spaceSeeAll => 'Ver todos';

  @override
  String get spaceSeeAllObservations => 'Ver todas';

  @override
  String get spaceNoObservations =>
      'Todavía no has realizado ninguna observación.';

  @override
  String get spaceNoParticipation =>
      'Todavía no participas en ningún proyecto. Descubre uno que te interese.';

  @override
  String get spaceNoFavorites =>
      'Todavía no tienes favoritos. Marca los proyectos que te gusten desde Explorar.';

  @override
  String get spaceLoginTitle => 'Tu actividad en Geonity';

  @override
  String get spaceLoginDescription =>
      'Inicia sesión para ver tus observaciones, participar y crear tus propios proyectos.';

  @override
  String get spaceCreateFirst => 'Crear mi primer proyecto';

  @override
  String get spaceCreated => 'Creados por mí';

  @override
  String get spaceManaged => 'Administrados';

  @override
  String get spaceLoadMore => 'Cargar más';

  @override
  String get spaceProjectTab => 'Proyectos';

  @override
  String get homeParticipationHeading =>
      'Participa, observa y contribuye al conocimiento científico';

  @override
  String get homeCollaboratedSubtitle =>
      'Proyectos en los que ya has colaborado';

  @override
  String get homeAddObservation => 'Añadir observación';

  @override
  String get homeNoDiscoverProjects =>
      'No hay proyectos activos para descubrir en este momento.';

  @override
  String get homeParticipationUnavailable =>
      'No hemos podido cargar tu actividad. Puedes seguir descubriendo proyectos.';

  @override
  String homeObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count observaciones',
      one: '1 observación',
    );
    return '$_temp0';
  }

  @override
  String get exploreParticipated => 'Ya has participado';

  @override
  String exploreLikesCount(int count) {
    return '$count me gusta';
  }

  @override
  String get exploreRemoveFavorite => 'Quitar de favoritos';

  @override
  String get exploreAddFavorite => 'Guardar en favoritos';

  @override
  String get exploreFavoriteError => 'No se ha podido actualizar el favorito.';

  @override
  String get exploreActive => 'Activos';

  @override
  String get exploreAll => 'Todos';

  @override
  String get exploreRecommended => 'Recomendados';

  @override
  String get exploreRelevance => 'Relevancia';

  @override
  String get exploreNewest => 'Más recientes';

  @override
  String get exploreOldest => 'Más antiguos';

  @override
  String get exploreMostObservations => 'Más observaciones';

  @override
  String get exploreNameOrder => 'Nombre A-Z';

  @override
  String get exploreWhere => 'Dónde participar';

  @override
  String get exploreAnywhere => 'Cualquier lugar';

  @override
  String get exploreGlobalProjects => 'Proyectos globales';

  @override
  String get exploreSpecificCountry => 'Un país específico';

  @override
  String get exploreIncludeGlobal => 'Incluir también proyectos globales';

  @override
  String get exploreApply => 'Aplicar';

  @override
  String get exploreFilters => 'Filtros';

  @override
  String get exploreStatus => 'Estado';

  @override
  String get exploreSort => 'Ordenar';

  @override
  String get exploreSearchHint => 'Buscar proyectos, temas, organizaciones...';

  @override
  String get exploreIncompleteCatalog =>
      'El servidor ha devuelto una parte del catálogo. La búsqueda y los filtros globales no están disponibles hasta disponer de un catálogo completo. Puedes cargar más proyectos.';

  @override
  String get exploreDiscover => 'Descubre proyectos';

  @override
  String get exploreForDiscovery => 'Te puede interesar';

  @override
  String get exploreNew => 'Nuevos';

  @override
  String get exploreNoDiscovery =>
      'No hay proyectos disponibles en esta selección.';

  @override
  String get exploreAllProjects => 'Todos los proyectos';

  @override
  String get exploreCatalogSubtitle =>
      'Encuentra un proyecto en el que participar';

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
      other: '$count proyectos cargados',
      one: '1 proyecto cargado',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResults =>
      'No hay proyectos que coincidan. Prueba otra búsqueda o cambia los filtros.';

  @override
  String get exploreLoading => 'Cargando...';

  @override
  String get exploreThemes => 'Temáticas';

  @override
  String get exploreSearchCompact => 'Buscar proyectos, temas...';

  @override
  String get spaceParticipatedSummary => 'Proyectos participados';

  @override
  String spaceSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyectos guardados',
      one: '1 proyecto guardado',
    );
    return '$_temp0';
  }

  @override
  String get spaceNewProject => 'Nuevo proyecto';

  @override
  String get spaceSearchManaged => 'Buscar en mis proyectos...';

  @override
  String get spacePublished => 'Publicado';

  @override
  String get spaceNoManagedMatches =>
      'No hay proyectos que coincidan con tu búsqueda.';

  @override
  String spaceProjectReference(int id) {
    return 'Proyecto $id';
  }

  @override
  String get spaceNoObservationDate => 'Fecha no disponible';

  @override
  String get projectStatusActive => 'Activo';

  @override
  String get projectOptions => 'Opciones del proyecto';

  @override
  String get projectReadMore => 'Ver más';

  @override
  String get projectReadLess => 'Ver menos';

  @override
  String get projectOrganizations => 'Organización responsable';

  @override
  String get projectAllOrganizations => 'Todas las organizaciones';

  @override
  String get projectMapTitle => 'Participa desde el mapa del proyecto';

  @override
  String get projectMapDescription =>
      'Consulta las observaciones y añade una nueva aportación.';

  @override
  String get projectMapButton => 'Ver mapa y participar';

  @override
  String get projectClosedTitle => 'Proyecto finalizado';

  @override
  String get projectClosedDescription =>
      'Este proyecto ya no admite nuevas observaciones. Puedes seguir consultando las aportaciones realizadas.';

  @override
  String get projectClosedButton => 'Consultar observaciones';

  @override
  String get projectOfflineDownload => 'Descargar para uso sin conexión';

  @override
  String get projectEditAction => 'Editar proyecto';

  @override
  String get projectInviteAction => 'Invitar administradores';

  @override
  String get projectDataDownload => 'Descargar datos del proyecto';

  @override
  String projectDeleteNamed(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String get projectDeleteConsequences =>
      'Esta acción no se puede deshacer. Se eliminarán el proyecto y sus observaciones.';

  @override
  String get projectPrivateAccessDescription =>
      'Introduce la contraseña del proyecto para acceder al mapa y participar.';

  @override
  String get projectCachedStatus => 'Guardado sin conexión';

  @override
  String get projectCachedDescription =>
      'Conéctate para comprobar el estado y los permisos actuales del proyecto.';

  @override
  String get projectDraftDescription =>
      'Este proyecto es un borrador y todavía no está abierto a la participación.';

  @override
  String get projectShareAction => 'Compartir proyecto';

  @override
  String get projectDeleteAction => 'Eliminar proyecto';

  @override
  String get editorStart => 'Vamos a crear tu proyecto';

  @override
  String get editorIntro =>
      'Empieza con un nombre. Después podrás completar la información, configurar el formulario y publicarlo cuando esté listo.';

  @override
  String get editorStepName => 'Pon un nombre a tu proyecto';

  @override
  String get editorStepConfigure => 'Completa su configuración';

  @override
  String get editorStepPublish => 'Revísalo y publícalo';

  @override
  String get editorDraftNotice =>
      'Tu proyecto comenzará como borrador. No será visible públicamente.';

  @override
  String get editorCreate => 'Crear borrador y continuar';

  @override
  String get editorLocalNotice =>
      'Este borrador está guardado solo en este dispositivo. La sincronización de nuevos borradores necesita una actualización del servidor para garantizar que solo tú y tus administradores podáis acceder.';

  @override
  String get editorResume => 'Continuar un borrador local';

  @override
  String get editorLocal => 'Guardado en este dispositivo';

  @override
  String get editorSaving => 'Guardando…';

  @override
  String get editorChanged => 'Cambios pendientes de guardar';

  @override
  String get editorSynced => 'Sincronizado con Geonity';

  @override
  String get editorError =>
      'Error al guardar. Tus cambios se conservan para reintentarlo.';

  @override
  String get editorInfo => 'Información del proyecto';

  @override
  String get editorInfoHint => 'Nombre, descripción, portada y temáticas';

  @override
  String get editorForm => 'Formulario de observaciones';

  @override
  String get editorFormHint => 'Preguntas y tipos de respuesta';

  @override
  String get editorSettings => 'Configuración';

  @override
  String get editorSettingsHint => 'Privacidad, participación y confirmación';

  @override
  String get editorMap => 'Mapa del proyecto';

  @override
  String get editorMapHint => 'Vista del mapa y configuración básica';

  @override
  String get editorLanguages => 'Idiomas y traducciones';

  @override
  String get editorReview => 'Revisar y publicar';

  @override
  String get editorReviewHint =>
      'Comprueba los requisitos de publicación. Puedes abrir cada apartado para completarlo.';

  @override
  String get editorReady => 'Completado';

  @override
  String get editorMissing => 'Pendiente: abre este apartado para completarlo';

  @override
  String get editorPublish => 'Publicar proyecto';

  @override
  String get editorPublishQuestion => '¿Publicar proyecto?';

  @override
  String get editorKeepEditing => 'Seguir editando';

  @override
  String get editorBackendPublish =>
      'La publicación segura necesita una actualización del servidor. Todavía exige más de diez observaciones y no separa los registros de prueba. Tu borrador se conserva; no se publicará ni se eliminarán observaciones desde esta pantalla.';

  @override
  String get editorConsequences =>
      'Al publicar se eliminarán únicamente las observaciones de prueba y la estructura del formulario quedará bloqueada.';

  @override
  String get editorTest => 'Probar proyecto';

  @override
  String get editorTestingBlocked =>
      'Las pruebas con observaciones necesitan aislamiento de datos y permisos en el servidor. Aún no están disponibles. Puedes configurar el borrador y consultar su mapa sin añadir registros de prueba.';

  @override
  String get editorStructureLocked =>
      'El formulario está protegido: el proyecto ya se ha publicado. Puedes consultar las preguntas, pero no modificar su estructura.';

  @override
  String get editorLegacyObservations =>
      'Este borrador tiene observaciones del sistema anterior. Su formulario se conserva sin cambios hasta que el servidor permita distinguir los registros de prueba de los reales.';

  @override
  String get editorAddQuestion => 'Añadir pregunta';

  @override
  String get editorEditQuestion => 'Editar pregunta';

  @override
  String get editorQuestion => 'Pregunta';

  @override
  String get editorHelp => 'Ayuda (opcional)';

  @override
  String get editorRequired => 'Pregunta obligatoria';

  @override
  String get editorOptional => 'Opcional';

  @override
  String get editorMandatory => 'Obligatoria';

  @override
  String get editorText => 'Texto';

  @override
  String get editorNumber => 'Número';

  @override
  String get editorDate => 'Fecha';

  @override
  String get editorImage => 'Imagen';

  @override
  String get editorAudio => 'Audio';

  @override
  String get editorSingle => 'Selección única';

  @override
  String get editorMultiple => 'Selección múltiple';

  @override
  String get editorQr => 'QR / Código de barras';

  @override
  String get editorQuestionInvalid =>
      'Escribe una pregunta. Las selecciones necesitan opciones con textos y valores únicos.';

  @override
  String get editorReorder =>
      'Mantén pulsada una pregunta para moverla. También puedes usar su menú.';

  @override
  String get editorDuplicate => 'Duplicar';

  @override
  String get editorMoveUp => 'Mover arriba';

  @override
  String get editorMoveDown => 'Mover abajo';

  @override
  String get editorOptions => 'Opciones de respuesta';

  @override
  String get editorAddOption => 'Añadir opción';

  @override
  String get editorOptionValue => 'Valor guardado';

  @override
  String get editorOptionLabel => 'Texto de la opción';

  @override
  String get editorAllowOther => 'Permitir otra respuesta';

  @override
  String get editorAdvanced => 'Configuración avanzada';

  @override
  String get editorMapDesktop =>
      'Las representaciones científicas se preparan como borradores locales en la web. Aún no se publican en el servidor ni se muestran en la app.';

  @override
  String get editorDefaultMap =>
      'Mapa general predeterminado. No necesitas una visualización avanzada para publicar.';

  @override
  String get editorViewMap => 'Consultar mapa';

  @override
  String get editorMapPending =>
      'El mapa estará disponible cuando el borrador esté sincronizado con Geonity.';

  @override
  String get editorTranslationsHint =>
      'Un solo idioma es suficiente para publicar. Las traducciones avanzadas se gestionan en la web desde un ordenador; aquí se conservan sin completar ni activar traducciones pendientes.';

  @override
  String get editorPrimaryLanguage => 'Idioma principal del borrador local';

  @override
  String get editorRawUnavailable =>
      'El servidor devuelve este texto traducido, no el conjunto original de idiomas. Se conserva sin sobrescribirlo para proteger las traducciones.';

  @override
  String get editorConflict =>
      'Hay una versión más reciente en Geonity. Tus cambios locales se conservan; revisa ambas versiones antes de continuar.';

  @override
  String get editorNoPermission =>
      'No se han podido confirmar tus permisos de edición. No se enviarán cambios al proyecto.';

  @override
  String get editorCoverRemoveBlocked =>
      'El servidor permite sustituir la portada, pero todavía no eliminar una portada guardada.';

  @override
  String get editorOrgRemoveBlocked =>
      'El servidor todavía no permite quitar la última organización. Puedes sustituirla por otra a la que tengas acceso.';

  @override
  String get editorDescription => 'Descripción';

  @override
  String get editorEditDescription => 'Editar descripción';

  @override
  String get editorSaveExit => 'Guardar y salir';

  @override
  String get editorNameInvalid =>
      'Introduce un nombre de entre 1 y 200 caracteres.';

  @override
  String get editorLocalOnly => 'Borrador local';

  @override
  String get editorUnknownTranslations =>
      'No hay un listado completo de traducciones disponible en esta API.';

  @override
  String get editorPasswordPending =>
      'La contraseña no se guarda en el dispositivo. Vuelve a introducirla antes de sincronizar.';

  @override
  String get editorReload => 'Recargar y conservar copia local';

  @override
  String get editorReloadHint =>
      'Tus cambios pendientes se guardarán como otro borrador local. Después se abrirá la versión actual de Geonity. No se modificará el proyecto en el servidor.';

  @override
  String get uxCreatedProjects => 'Proyectos creados';

  @override
  String get uxSpaceHint => 'Consulta y gestiona tus observaciones y proyectos';

  @override
  String get uxAccount => 'Cuenta';

  @override
  String get uxAccountSettings => 'Configuración de la cuenta';

  @override
  String get uxAccountHint => 'Acceso, idioma, apariencia y privacidad';

  @override
  String get uxCommunity => 'Comunidad';

  @override
  String get uxCommunityHint => 'Únete a la comunidad de Geonity';

  @override
  String get uxBaseMap => 'Fondo cartográfico';

  @override
  String get uxBaseMapLocal =>
      'El fondo se guarda solo en este dispositivo y no configura las representaciones científicas.';

  @override
  String get uxSatellite => 'Satélite';

  @override
  String get uxStreetMap => 'Mapa';

  @override
  String get uxDraft => 'Borrador';

  @override
  String get uxLocalDetails => 'Información de sincronización y pruebas';

  @override
  String get uxTestingUnavailable => 'Pruebas no disponibles todavía';

  @override
  String get uxChangeCover => 'Cambiar imagen';

  @override
  String get uxRemoveCover => 'Eliminar imagen';

  @override
  String get uxRemoveCoverQuestion => '¿Eliminar esta portada del borrador?';

  @override
  String get uxCoverError =>
      'No se puede leer esta imagen. El archivo puede estar incompleto o no ser compatible. Selecciónala de nuevo para guardar una portada válida.';

  @override
  String get uxSelectTopics => 'Seleccionar temáticas';

  @override
  String get uxPrivacyParticipation => 'Privacidad y participación';

  @override
  String get uxGlobalHint => 'Permite participar desde cualquier país';

  @override
  String get uxDefaultConfirmation =>
      'Mensaje predeterminado · Personalización opcional';

  @override
  String get uxPublicMapHint =>
      'Permite consultar el mapa conforme a los permisos del proyecto';

  @override
  String get uxSelectedOrganizations => 'Organizaciones seleccionadas';

  @override
  String get uxAddOrganization => 'Añadir organización';

  @override
  String get uxOrganizationHint =>
      'Asocia las organizaciones que impulsan tu proyecto. Este apartado es opcional.';

  @override
  String get uxOrganizationSearch => 'Buscar mis organizaciones…';

  @override
  String get uxOrganizationEmpty =>
      'No hay organizaciones disponibles para asociar con tus permisos actuales. Puedes continuar sin ninguna. La gestión avanzada se realiza desde la plataforma web.';

  @override
  String get uxMissingCover => 'Falta añadir una imagen de portada.';

  @override
  String get uxMissingDescription => 'La descripción está vacía.';

  @override
  String get uxMissingTopics => 'Debes seleccionar al menos una temática.';

  @override
  String get uxMissingQuestion => 'Añade al menos una pregunta válida.';

  @override
  String get uxQuestionText => 'Falta el enunciado de la pregunta.';

  @override
  String get uxQuestionOptions =>
      'Configura las opciones con texto y valores únicos no vacíos.';

  @override
  String get uxCountryMissing => 'Selecciona al menos un país o activa Global.';

  @override
  String get uxPasswordMissing =>
      'Introduce la contraseña para guardar la configuración privada.';

  @override
  String get uxServerDependencies => 'Pendiente del servidor';

  @override
  String get uxDefaultMapReady =>
      'Mapa predeterminado · Configuración avanzada opcional';

  @override
  String get uxCoverPickerBusy => 'Preparando imagen…';

  @override
  String get uxDiscardCoverChange =>
      'Se descartará la imagen elegida y se conservará la portada que ya está en el servidor.';

  @override
  String get uxPrivateDataHint => 'Impide la descarga pública de los datos';

  @override
  String get uxCustomConfirmation => 'Mensaje personalizado';

  @override
  String get uxObservationCountUnavailable => 'Observaciones no disponibles';

  @override
  String get editorDeleteLocalDraft => 'Eliminar borrador local';

  @override
  String editorDeleteLocalDraftHint(String name) {
    return 'Se eliminará «$name» de este dispositivo. Esta acción no se puede deshacer. No afecta a proyectos ni observaciones del servidor.';
  }

  @override
  String get editorCopyProjectLink => 'Copiar enlace';

  @override
  String get editorLinkCopied => 'Enlace copiado';

  @override
  String get editorManageAdmins => 'Administradores';

  @override
  String get editorShareLocalUnavailable =>
      'Compartir no está disponible: este borrador solo está en tu dispositivo.';

  @override
  String get editorShareProjectLink => 'Compartir enlace';

  @override
  String get editorServerDraft => 'Borrador · En el servidor';

  @override
  String get observationLocationManual => 'Ubicación manual';

  @override
  String get observationGpsSearching => 'Buscando señal GPS…';

  @override
  String get observationGpsStale => 'Ubicación desactualizada';

  @override
  String get observationGpsUnavailable => 'GPS no disponible';

  @override
  String get observationGpsUnknown => 'Precisión GPS no disponible';

  @override
  String observationGpsAccuracy(int meters) {
    return 'Precisión GPS: ±$meters m';
  }

  @override
  String get observationGpsGood => 'Buena';

  @override
  String get observationGpsFair => 'Moderada';

  @override
  String get observationGpsLow => 'Baja';

  @override
  String get observationGpsDisclaimer =>
      'La precisión es una estimación del dispositivo, no una garantía de la posición exacta.';

  @override
  String get observationAdjustLocation => 'Ajustar ubicación';

  @override
  String get observationRecenter => 'Usar mi ubicación GPS';

  @override
  String get observationMapStyle => 'Cambiar mapa base';

  @override
  String get observationAdjustHint =>
      'Toca el mapa para elegir un punto. Usa el botón GPS para recuperar tu posición actual.';

  @override
  String get observationUseLocation => 'Usar esta ubicación';

  @override
  String get observationExpandMap => 'Ampliar y ajustar ubicación';

  @override
  String get observationManualHint =>
      'Punto elegido manualmente. El GPS no modificará esta ubicación.';

  @override
  String get observationGpsLive =>
      'Tu ubicación puede variar mientras se ajusta la señal GPS. Espera a conseguir una precisión adecuada y, cuando estés conforme, abre el mapa y pulsa “Usar esta ubicación” para fijar el punto.';

  @override
  String get observationLocationReview =>
      'Revisa el punto antes de enviar. Puedes ampliar el mapa y ajustarlo.';

  @override
  String get observationReplaceImage => 'Reemplazar imagen';

  @override
  String get splashStartupError =>
      'No se ha podido completar el inicio. Puedes volver a intentarlo sin borrar tus datos.';

  @override
  String get observationLocationConfirmed => 'Ubicación confirmada';

  @override
  String get observationLocationManualConfirmed =>
      'Ubicación seleccionada manualmente';

  @override
  String observationConfirmedAccuracy(int meters) {
    return 'Ubicación confirmada · Precisión estimada ±$meters m';
  }

  @override
  String get observationConfirmedHint =>
      'Ubicación confirmada. El punto permanecerá fijo hasta que decidas cambiarlo.';

  @override
  String get observationConfirmationHint =>
      'Al confirmar, el punto queda fijado aunque cambie la señal GPS. Puedes tocar el mapa o recuperar tu posición actual.';

  @override
  String get orgMineTitle => 'Mis organizaciones';

  @override
  String get orgAllShort => 'Todas';

  @override
  String get orgSearchHint => 'Buscar organizaciones…';

  @override
  String get orgTypesAll => 'Todos los tipos';

  @override
  String get orgNoResults => 'No hay organizaciones con estos filtros.';

  @override
  String get orgDescriptionRequired => 'Escribe una descripción.';

  @override
  String get orgTypeRequired => 'Selecciona al menos un tipo válido.';

  @override
  String get orgCountriesRequired => 'Selecciona al menos un país.';

  @override
  String get orgContactName => 'Nombre de contacto';

  @override
  String get orgPrivateContactUnavailable =>
      'Este dato no se guardará hasta disponer de protección privada.';

  @override
  String get orgContactPublic => 'Se mostrará en el perfil público.';

  @override
  String get orgGlobalHelp =>
      'Activado: no requiere países. Desactivado: selecciona al menos un país.';

  @override
  String get orgInvalidUrl =>
      'Introduce una URL válida con https:// o http://.';

  @override
  String get orgInvalidEmail => 'Introduce un correo electrónico válido.';

  @override
  String get orgImageDiscard => 'Descartar imagen seleccionada';

  @override
  String get orgTypesUnavailable => 'No se han cargado los tipos. Reintentar';

  @override
  String orgMemberCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miembros',
      one: 'Miembro',
    );
    return '$_temp0';
  }

  @override
  String get orgContactTitle => 'Contacto';

  @override
  String get orgWebsiteLabel => 'Sitio web';

  @override
  String get orgEmailLabel => 'Correo electrónico';

  @override
  String get orgProjectsEmpty =>
      'Esta organización todavía no tiene proyectos asociados.';

  @override
  String homePersonalObservationCount(int count) {
    return 'Tus observaciones: $count';
  }

  @override
  String get onboardingTitle1 => 'La ciencia ciudadana empieza contigo';

  @override
  String get onboardingTitle2 => 'Explora proyectos';

  @override
  String get onboardingTitle3 => 'Registra tus observaciones';

  @override
  String get onboardingTitle4 => 'Crea tus propios proyectos';

  @override
  String get onboardingBody1 =>
      'Descubre cómo puedes contribuir al conocimiento científico desde cualquier lugar.';

  @override
  String get onboardingBody2 =>
      'Encuentra iniciativas de ciencia ciudadana, descubre qué investigan y elige dónde participar.';

  @override
  String get onboardingBody3 =>
      'Comparte fotografías, datos y ubicaciones utilizando formularios sencillos creados por cada proyecto.';

  @override
  String get onboardingBody4 =>
      'Diseña formularios, invita a participar y reúne observaciones para desarrollar tus propias investigaciones.';

  @override
  String get onboardingSkip => 'Saltar';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingStart => 'Empezar a explorar';

  @override
  String onboardingStep(int step) {
    return 'Paso $step de 4';
  }

  @override
  String get onboardingSaveError =>
      'No se ha podido guardar. Vuelve a intentarlo.';

  @override
  String get onboardingReadError =>
      'No se ha podido recuperar tu bienvenida. Inténtalo de nuevo.';

  @override
  String get homeGuideTitle => 'Qué puedes hacer en Geonity';

  @override
  String get homeGuideHide => 'Ocultar';

  @override
  String get homeGuideExplore => 'Explora';

  @override
  String get homeGuideExploreBody => 'Descubre proyectos de ciencia ciudadana.';

  @override
  String get homeGuideParticipate => 'Participa';

  @override
  String get homeGuideParticipateBody =>
      'Comparte tus observaciones y contribuye a la investigación.';

  @override
  String get homeGuideCreate => 'Crea proyectos';

  @override
  String get homeGuideCreateBody =>
      'Diseña tus propias iniciativas y reúne observaciones.';

  @override
  String get homeGuideSaveError =>
      'La guía se ha ocultado, pero no se ha podido guardar tu elección.';
}
