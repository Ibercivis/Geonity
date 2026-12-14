import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @telegramCommunity.
  ///
  /// In es, this message translates to:
  /// **'Comunidad en Telegram'**
  String get telegramCommunity;

  /// No description provided for @telegramCommunityError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido abrir Telegram. Inténtalo de nuevo.'**
  String get telegramCommunityError;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @finish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get finish;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get reject;

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @invite.
  ///
  /// In es, this message translates to:
  /// **'Invitar'**
  String get invite;

  /// No description provided for @yes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @error.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In es, this message translates to:
  /// **'Éxito'**
  String get success;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @insert.
  ///
  /// In es, this message translates to:
  /// **'Insertar'**
  String get insert;

  /// No description provided for @qrScannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear código'**
  String get qrScannerTitle;

  /// No description provided for @qrScannerCodeDetected.
  ///
  /// In es, this message translates to:
  /// **'Código detectado'**
  String get qrScannerCodeDetected;

  /// No description provided for @qrScannerConfirmCode.
  ///
  /// In es, this message translates to:
  /// **'¿Es este el código correcto?'**
  String get qrScannerConfirmCode;

  /// No description provided for @qrScannerInstructions.
  ///
  /// In es, this message translates to:
  /// **'Apunta al código QR o código de barras'**
  String get qrScannerInstructions;

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Geonity'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Observaciones geolocalizadas'**
  String get appSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginTitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginEmailHint.
  ///
  /// In es, this message translates to:
  /// **'tu@email.com'**
  String get loginEmailHint;

  /// No description provided for @loginEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu email'**
  String get loginEmailRequired;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In es, this message translates to:
  /// **'Username/Email'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameHint.
  ///
  /// In es, this message translates to:
  /// **'usuario o email'**
  String get loginUsernameHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get loginPasswordLabel;

  /// No description provided for @loginErrorMessage.
  ///
  /// In es, this message translates to:
  /// **'Error al iniciar sesión. Verifica tus credenciales.'**
  String get loginErrorMessage;

  /// No description provided for @loginUsernameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa tu usuario o email'**
  String get loginUsernameRequired;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa tu contraseña'**
  String get loginPasswordRequired;

  /// No description provided for @loginPasswordMinLength.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get loginPasswordMinLength;

  /// No description provided for @loginNoAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? '**
  String get loginNoAccount;

  /// No description provided for @loginRegister.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get loginRegister;

  /// No description provided for @loginForgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado tu contraseña?'**
  String get loginForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordDescription.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu correo y te enviaremos un enlace para crear una contraseña nueva.'**
  String get forgotPasswordDescription;

  /// No description provided for @forgotPasswordEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get forgotPasswordEmailLabel;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordSuccess.
  ///
  /// In es, this message translates to:
  /// **'Si la dirección existe en Geonity, te hemos enviado un correo con instrucciones. Revisa tu bandeja de entrada y la carpeta de spam.'**
  String get forgotPasswordSuccess;

  /// No description provided for @forgotPasswordError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el enlace. Inténtalo de nuevo.'**
  String get forgotPasswordError;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get registerTitle;

  /// No description provided for @registerEmailHint.
  ///
  /// In es, this message translates to:
  /// **'tu@email.com'**
  String get registerEmailHint;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Email no válido'**
  String get registerEmailInvalid;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get registerPasswordLabel;

  /// No description provided for @registerPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce una contraseña'**
  String get registerPasswordRequired;

  /// No description provided for @registerPasswordMinLength.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get registerPasswordMinLength;

  /// No description provided for @registerPasswordRepeatLabel.
  ///
  /// In es, this message translates to:
  /// **'Repetir contraseña'**
  String get registerPasswordRepeatLabel;

  /// No description provided for @registerPasswordRepeatRequired.
  ///
  /// In es, this message translates to:
  /// **'Repite la contraseña'**
  String get registerPasswordRepeatRequired;

  /// No description provided for @registerPasswordMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get registerPasswordMismatch;

  /// No description provided for @registerCheckEmail.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu email para confirmar tu cuenta'**
  String get registerCheckEmail;

  /// No description provided for @registerCreateAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get registerCreateAccount;

  /// No description provided for @registerAlreadyHaveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? '**
  String get registerAlreadyHaveAccount;

  /// No description provided for @registerSignIn.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get registerSignIn;

  /// No description provided for @navProjects.
  ///
  /// In es, this message translates to:
  /// **'Proyectos'**
  String get navProjects;

  /// No description provided for @navOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones'**
  String get navOrganizations;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @createNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo'**
  String get createNewTitle;

  /// No description provided for @createNewProject.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Proyecto'**
  String get createNewProject;

  /// No description provided for @createNewOrganization.
  ///
  /// In es, this message translates to:
  /// **'Nueva Organización'**
  String get createNewOrganization;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @dangerZone.
  ///
  /// In es, this message translates to:
  /// **'Zona de peligro'**
  String get dangerZone;

  /// No description provided for @deleteAccount.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción es irreversible. Tu cuenta será eliminada permanentemente.'**
  String get deleteAccountMessage;

  /// No description provided for @deleteAccountKeepObservations.
  ///
  /// In es, this message translates to:
  /// **'Mantener mis observaciones'**
  String get deleteAccountKeepObservations;

  /// No description provided for @deleteAccountObservationsWarning.
  ///
  /// In es, this message translates to:
  /// **'Si desactivas esta opción, todas tus observaciones serán eliminadas.'**
  String get deleteAccountObservationsWarning;

  /// No description provided for @invitationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones'**
  String get invitationsTitle;

  /// No description provided for @invitationsCount.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones ({count})'**
  String invitationsCount(Object count);

  /// No description provided for @invitationsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes invitaciones pendientes'**
  String get invitationsEmpty;

  /// No description provided for @invitationAccepted.
  ///
  /// In es, this message translates to:
  /// **'¡Invitación aceptada!'**
  String get invitationAccepted;

  /// No description provided for @invitationRejected.
  ///
  /// In es, this message translates to:
  /// **'Invitación rechazada'**
  String get invitationRejected;

  /// No description provided for @invitationToProject.
  ///
  /// In es, this message translates to:
  /// **'proyecto'**
  String get invitationToProject;

  /// No description provided for @invitationToOrganization.
  ///
  /// In es, this message translates to:
  /// **'institución'**
  String get invitationToOrganization;

  /// No description provided for @searchProjects.
  ///
  /// In es, this message translates to:
  /// **'Buscar proyectos'**
  String get searchProjects;

  /// No description provided for @searchResults.
  ///
  /// In es, this message translates to:
  /// **'RESULTADOS DE BÚSQUEDA'**
  String get searchResults;

  /// No description provided for @searchResultsCount.
  ///
  /// In es, this message translates to:
  /// **'\"{query}\" - {count} resultado'**
  String searchResultsCount(Object query, Object count);

  /// No description provided for @searchResultsCountPlural.
  ///
  /// In es, this message translates to:
  /// **'\"{query}\" - {count} resultados'**
  String searchResultsCountPlural(Object query, Object count);

  /// No description provided for @myProjects.
  ///
  /// In es, this message translates to:
  /// **'Mis proyectos'**
  String get myProjects;

  /// No description provided for @exploreProjects.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get exploreProjects;

  /// No description provided for @drafts.
  ///
  /// In es, this message translates to:
  /// **'Borradores'**
  String get drafts;

  /// No description provided for @noDraftsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin borradores'**
  String get noDraftsTitle;

  /// No description provided for @noDraftsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Los proyectos que guardes como borrador aparecerán aquí'**
  String get noDraftsSubtitle;

  /// No description provided for @continueDraft.
  ///
  /// In es, this message translates to:
  /// **'Continuar editando'**
  String get continueDraft;

  /// No description provided for @noMyProjectsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin proyectos'**
  String get noMyProjectsTitle;

  /// No description provided for @noMyProjectsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Únete a un proyecto o crea el tuyo'**
  String get noMyProjectsSubtitle;

  /// No description provided for @filterByCategory.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por categoría'**
  String get filterByCategory;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @projectCreatedBy.
  ///
  /// In es, this message translates to:
  /// **'Creado por: {creator}'**
  String projectCreatedBy(Object creator);

  /// No description provided for @projectInstitutions.
  ///
  /// In es, this message translates to:
  /// **'Instituciones'**
  String get projectInstitutions;

  /// No description provided for @projectLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el proyecto'**
  String get projectLoadError;

  /// No description provided for @projectDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar proyecto?'**
  String get projectDeleteConfirmTitle;

  /// No description provided for @projectDeleteConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get projectDeleteConfirmMessage;

  /// No description provided for @projectDeleted.
  ///
  /// In es, this message translates to:
  /// **'Proyecto eliminado'**
  String get projectDeleted;

  /// No description provided for @projectDeleteError.
  ///
  /// In es, this message translates to:
  /// **'Error al eliminar el proyecto'**
  String get projectDeleteError;

  /// No description provided for @projectAvailableOffline.
  ///
  /// In es, this message translates to:
  /// **'Proyecto disponible sin conexión'**
  String get projectAvailableOffline;

  /// No description provided for @projectOfflineDeleteTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar datos offline'**
  String get projectOfflineDeleteTitle;

  /// No description provided for @projectOfflineDeleteMessage.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán los datos y el mapa descargado. Las observaciones pendientes de sincronizar no se perderán.'**
  String get projectOfflineDeleteMessage;

  /// No description provided for @projectUpdated.
  ///
  /// In es, this message translates to:
  /// **'Proyecto actualizado exitosamente'**
  String get projectUpdated;

  /// No description provided for @projectCreated.
  ///
  /// In es, this message translates to:
  /// **'Proyecto creado exitosamente'**
  String get projectCreated;

  /// No description provided for @projectUpdateError.
  ///
  /// In es, this message translates to:
  /// **'Error al actualizar el proyecto'**
  String get projectUpdateError;

  /// No description provided for @projectCreateError.
  ///
  /// In es, this message translates to:
  /// **'Error al crear el proyecto'**
  String get projectCreateError;

  /// No description provided for @editProjectTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar Proyecto'**
  String get editProjectTitle;

  /// No description provided for @newProjectTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Proyecto'**
  String get newProjectTitle;

  /// No description provided for @whatToEdit.
  ///
  /// In es, this message translates to:
  /// **'¿Qué deseas editar?'**
  String get whatToEdit;

  /// No description provided for @addCoverImage.
  ///
  /// In es, this message translates to:
  /// **'Añadir imagen de portada'**
  String get addCoverImage;

  /// No description provided for @projectDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción *'**
  String get projectDescriptionLabel;

  /// No description provided for @projectDescriptionRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa una descripción'**
  String get projectDescriptionRequired;

  /// No description provided for @globalProjectSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El proyecto está abierto a todo el mundo'**
  String get globalProjectSubtitle;

  /// No description provided for @addCountry.
  ///
  /// In es, this message translates to:
  /// **'Añadir país'**
  String get addCountry;

  /// No description provided for @projectPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña del proyecto *'**
  String get projectPasswordLabel;

  /// No description provided for @projectPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es obligatoria para proyectos privados'**
  String get projectPasswordRequired;

  /// No description provided for @offlineProjectsShown.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión — mostrando proyectos guardados offline'**
  String get offlineProjectsShown;

  /// No description provided for @organizationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones'**
  String get organizationsTitle;

  /// No description provided for @organizationLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la organización'**
  String get organizationLoadError;

  /// No description provided for @organizationDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar organización?'**
  String get organizationDeleteConfirmTitle;

  /// No description provided for @organizationDeleteConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get organizationDeleteConfirmMessage;

  /// No description provided for @organizationDeleted.
  ///
  /// In es, this message translates to:
  /// **'Organización eliminada'**
  String get organizationDeleted;

  /// No description provided for @organizationDeleteError.
  ///
  /// In es, this message translates to:
  /// **'Error al eliminar la organización'**
  String get organizationDeleteError;

  /// No description provided for @organizationLeaveConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Abandonar organización'**
  String get organizationLeaveConfirmTitle;

  /// No description provided for @organizationLeaveConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que quieres abandonar esta organización?'**
  String get organizationLeaveConfirmMessage;

  /// No description provided for @organizationLeft.
  ///
  /// In es, this message translates to:
  /// **'Has abandonado la organización'**
  String get organizationLeft;

  /// No description provided for @organizationLeaveError.
  ///
  /// In es, this message translates to:
  /// **'Error al abandonar la organización'**
  String get organizationLeaveError;

  /// No description provided for @organizationProjects.
  ///
  /// In es, this message translates to:
  /// **'Proyectos'**
  String get organizationProjects;

  /// No description provided for @organizationMembers.
  ///
  /// In es, this message translates to:
  /// **'Miembros'**
  String get organizationMembers;

  /// No description provided for @organizationRoleCreator.
  ///
  /// In es, this message translates to:
  /// **'Creador'**
  String get organizationRoleCreator;

  /// No description provided for @organizationRoleAdministrator.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get organizationRoleAdministrator;

  /// No description provided for @organizationRoleMember.
  ///
  /// In es, this message translates to:
  /// **'Miembro'**
  String get organizationRoleMember;

  /// No description provided for @createOrganizationTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear organización'**
  String get createOrganizationTitle;

  /// No description provided for @editOrganizationTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar organización'**
  String get editOrganizationTitle;

  /// No description provided for @organizationNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la organización'**
  String get organizationNameLabel;

  /// No description provided for @organizationNameHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre de la organización...'**
  String get organizationNameHint;

  /// No description provided for @organizationNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa el nombre de la organización'**
  String get organizationNameRequired;

  /// No description provided for @organizationBiographyLabel.
  ///
  /// In es, this message translates to:
  /// **'Biografía'**
  String get organizationBiographyLabel;

  /// No description provided for @organizationBiographyHint.
  ///
  /// In es, this message translates to:
  /// **'Presenta tu organización en la biografía'**
  String get organizationBiographyHint;

  /// No description provided for @organizationProfileImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen del perfil'**
  String get organizationProfileImage;

  /// No description provided for @organizationCoverImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen de portada'**
  String get organizationCoverImage;

  /// No description provided for @organizationCreated.
  ///
  /// In es, this message translates to:
  /// **'Organización creada exitosamente'**
  String get organizationCreated;

  /// No description provided for @organizationUpdated.
  ///
  /// In es, this message translates to:
  /// **'Organización actualizada exitosamente'**
  String get organizationUpdated;

  /// No description provided for @organizationCreateError.
  ///
  /// In es, this message translates to:
  /// **'Error al crear la organización'**
  String get organizationCreateError;

  /// No description provided for @organizationUpdateError.
  ///
  /// In es, this message translates to:
  /// **'Error al actualizar la organización'**
  String get organizationUpdateError;

  /// No description provided for @adminAndInvitationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Administradores e Invitaciones'**
  String get adminAndInvitationsTitle;

  /// No description provided for @administrators.
  ///
  /// In es, this message translates to:
  /// **'Administradores'**
  String get administrators;

  /// No description provided for @inviteAsAdminInstruction.
  ///
  /// In es, this message translates to:
  /// **'Invita a otros usuarios como administradores del proyecto'**
  String get inviteAsAdminInstruction;

  /// No description provided for @emailExampleHint.
  ///
  /// In es, this message translates to:
  /// **'correo@ejemplo.com'**
  String get emailExampleHint;

  /// No description provided for @creator.
  ///
  /// In es, this message translates to:
  /// **'Creador'**
  String get creator;

  /// No description provided for @administrator.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get administrator;

  /// No description provided for @inviteMemberTitle.
  ///
  /// In es, this message translates to:
  /// **'Invitar miembro'**
  String get inviteMemberTitle;

  /// No description provided for @inviteMemberEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get inviteMemberEmailLabel;

  /// No description provided for @inviteMemberEmailHint.
  ///
  /// In es, this message translates to:
  /// **'usuario@ejemplo.com'**
  String get inviteMemberEmailHint;

  /// No description provided for @inviteMemberRoleLabel.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get inviteMemberRoleLabel;

  /// No description provided for @inviteMemberEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un email válido'**
  String get inviteMemberEmailInvalid;

  /// No description provided for @invitationSent.
  ///
  /// In es, this message translates to:
  /// **'Invitación enviada correctamente'**
  String get invitationSent;

  /// No description provided for @invitationSendError.
  ///
  /// In es, this message translates to:
  /// **'Error al enviar la invitación'**
  String get invitationSendError;

  /// No description provided for @invitationSendInstruction.
  ///
  /// In es, this message translates to:
  /// **'Invita a otros usuarios a la organización'**
  String get invitationSendInstruction;

  /// No description provided for @invitationsSentLabel.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones enviadas:'**
  String get invitationsSentLabel;

  /// No description provided for @invitationsExpireInfo.
  ///
  /// In es, this message translates to:
  /// **'Las invitaciones expiran en 7 días'**
  String get invitationsExpireInfo;

  /// No description provided for @manageMembersTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestión de Miembros'**
  String get manageMembersTitle;

  /// No description provided for @currentManagement.
  ///
  /// In es, this message translates to:
  /// **'Gestión actual'**
  String get currentManagement;

  /// No description provided for @pendingInvitations.
  ///
  /// In es, this message translates to:
  /// **'Invitaciones pendientes'**
  String get pendingInvitations;

  /// No description provided for @invitedBy.
  ///
  /// In es, this message translates to:
  /// **'Invitado por {name}'**
  String invitedBy(Object name);

  /// No description provided for @expires.
  ///
  /// In es, this message translates to:
  /// **'Expira: {date}'**
  String expires(Object date);

  /// No description provided for @statusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get statusPending;

  /// No description provided for @emailRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor, introduce un correo electrónico'**
  String get emailRequired;

  /// No description provided for @emailValidRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor, introduce un correo electrónico válido'**
  String get emailValidRequired;

  /// No description provided for @emailAlreadyInvited.
  ///
  /// In es, this message translates to:
  /// **'Este correo ya ha sido invitado'**
  String get emailAlreadyInvited;

  /// No description provided for @mapTitle.
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get mapTitle;

  /// No description provided for @mapInteractive.
  ///
  /// In es, this message translates to:
  /// **'Interactive map will appear here'**
  String get mapInteractive;

  /// No description provided for @mapNoObservations.
  ///
  /// In es, this message translates to:
  /// **'Este proyecto no tiene mapa de observaciones'**
  String get mapNoObservations;

  /// No description provided for @mapNoFieldForm.
  ///
  /// In es, this message translates to:
  /// **'El proyecto no cuenta con un formulario de campo configurado para registrar observaciones.'**
  String get mapNoFieldForm;

  /// No description provided for @mapGettingLocation.
  ///
  /// In es, this message translates to:
  /// **'Obteniendo ubicación...'**
  String get mapGettingLocation;

  /// No description provided for @mapLocationServicesDisabled.
  ///
  /// In es, this message translates to:
  /// **'Los servicios de ubicación están desactivados'**
  String get mapLocationServicesDisabled;

  /// No description provided for @mapLocationPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permisos de ubicación denegados'**
  String get mapLocationPermissionDenied;

  /// No description provided for @mapLocationPermissionPermanentlyDenied.
  ///
  /// In es, this message translates to:
  /// **'Los permisos de ubicación están permanentemente denegados'**
  String get mapLocationPermissionPermanentlyDenied;

  /// No description provided for @mapLocationError.
  ///
  /// In es, this message translates to:
  /// **'Error al obtener la ubicación: {error}'**
  String mapLocationError(Object error);

  /// No description provided for @fuzzyPrivacyNote.
  ///
  /// In es, this message translates to:
  /// **'Por razones de privacidad, se muestra la zona aproximada de observación.'**
  String get fuzzyPrivacyNote;

  /// No description provided for @observationAdminValues.
  ///
  /// In es, this message translates to:
  /// **'Valores de administración'**
  String get observationAdminValues;

  /// No description provided for @offlinePendingBadge.
  ///
  /// In es, this message translates to:
  /// **'{count} obs. pendientes de envío'**
  String offlinePendingBadge(Object count);

  /// No description provided for @offlineModeBadge.
  ///
  /// In es, this message translates to:
  /// **'Modo sin conexión'**
  String get offlineModeBadge;

  /// No description provided for @observationTitle.
  ///
  /// In es, this message translates to:
  /// **'Observación #{id}'**
  String observationTitle(Object id);

  /// No description provided for @observationDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get observationDate;

  /// No description provided for @observationCoordinates.
  ///
  /// In es, this message translates to:
  /// **'Coordenadas'**
  String get observationCoordinates;

  /// No description provided for @observationUser.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get observationUser;

  /// No description provided for @observationDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get observationDescription;

  /// No description provided for @observationAdditionalData.
  ///
  /// In es, this message translates to:
  /// **'Datos adicionales'**
  String get observationAdditionalData;

  /// No description provided for @observationImages.
  ///
  /// In es, this message translates to:
  /// **'Imágenes ({count})'**
  String observationImages(Object count);

  /// No description provided for @observationCenterOnMap.
  ///
  /// In es, this message translates to:
  /// **'Centrar en el mapa'**
  String get observationCenterOnMap;

  /// No description provided for @observationImageLoadError.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar la imagen'**
  String get observationImageLoadError;

  /// No description provided for @profileObservationDefault.
  ///
  /// In es, this message translates to:
  /// **'Observación'**
  String get profileObservationDefault;

  /// No description provided for @addObservationTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva observación'**
  String get addObservationTitle;

  /// No description provided for @addObservationSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar observación'**
  String get addObservationSubmit;

  /// No description provided for @addObservationLocationError.
  ///
  /// In es, this message translates to:
  /// **'Error al obtener ubicación: {error}'**
  String addObservationLocationError(Object error);

  /// No description provided for @observationCreated.
  ///
  /// In es, this message translates to:
  /// **'Observación creada exitosamente'**
  String get observationCreated;

  /// No description provided for @observationCreateError.
  ///
  /// In es, this message translates to:
  /// **'Error al crear la observación'**
  String get observationCreateError;

  /// No description provided for @offlineObservationSaved.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión — Observación guardada, se enviará al recuperar señal'**
  String get offlineObservationSaved;

  /// No description provided for @selectAtLeastOneOption.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos una opción'**
  String get selectAtLeastOneOption;

  /// No description provided for @fieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo requerido'**
  String get fieldRequired;

  /// No description provided for @fieldEnter.
  ///
  /// In es, this message translates to:
  /// **'Ingresa {label}'**
  String fieldEnter(Object label);

  /// No description provided for @fieldSelect.
  ///
  /// In es, this message translates to:
  /// **'Selecciona {label}'**
  String fieldSelect(Object label);

  /// No description provided for @fieldSelectDate.
  ///
  /// In es, this message translates to:
  /// **'Selecciona fecha'**
  String get fieldSelectDate;

  /// No description provided for @fieldAddImage.
  ///
  /// In es, this message translates to:
  /// **'Agregar imagen'**
  String get fieldAddImage;

  /// No description provided for @fieldScanCode.
  ///
  /// In es, this message translates to:
  /// **'Escanea un código'**
  String get fieldScanCode;

  /// No description provided for @imagePickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar imagen'**
  String get imagePickerTitle;

  /// No description provided for @imagePickerTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get imagePickerTakePhoto;

  /// No description provided for @imagePickerChooseGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de galería'**
  String get imagePickerChooseGallery;

  /// No description provided for @profileEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar Perfil'**
  String get profileEditTitle;

  /// No description provided for @profileCoverImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen de portada'**
  String get profileCoverImage;

  /// No description provided for @profileCoverImageChange.
  ///
  /// In es, this message translates to:
  /// **'Toca para cambiar imagen'**
  String get profileCoverImageChange;

  /// No description provided for @profileCoverImageAdd.
  ///
  /// In es, this message translates to:
  /// **'Toca para agregar imagen de portada'**
  String get profileCoverImageAdd;

  /// No description provided for @profileFirstName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get profileFirstName;

  /// No description provided for @profileFirstNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa tu nombre'**
  String get profileFirstNameRequired;

  /// No description provided for @profileLastName.
  ///
  /// In es, this message translates to:
  /// **'Apellido'**
  String get profileLastName;

  /// No description provided for @profileLastNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa tu apellido'**
  String get profileLastNameRequired;

  /// No description provided for @profileBiography.
  ///
  /// In es, this message translates to:
  /// **'Biografía'**
  String get profileBiography;

  /// No description provided for @profileBiographyHint.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos sobre ti...'**
  String get profileBiographyHint;

  /// No description provided for @profileCountry.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get profileCountry;

  /// No description provided for @profileCountrySearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar país'**
  String get profileCountrySearch;

  /// No description provided for @profileCountrySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Empieza a escribir...'**
  String get profileCountrySearchHint;

  /// No description provided for @profileCountrySelect.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu país'**
  String get profileCountrySelect;

  /// No description provided for @profilePublic.
  ///
  /// In es, this message translates to:
  /// **'Perfil público'**
  String get profilePublic;

  /// No description provided for @profilePublicDescription.
  ///
  /// In es, this message translates to:
  /// **'Permite que otros usuarios vean tu perfil'**
  String get profilePublicDescription;

  /// No description provided for @profileSaveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get profileSaveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado exitosamente'**
  String get profileUpdated;

  /// No description provided for @profileUpdateError.
  ///
  /// In es, this message translates to:
  /// **'Error al actualizar el perfil'**
  String get profileUpdateError;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settings;

  /// No description provided for @languageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortuguese.
  ///
  /// In es, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageItalian.
  ///
  /// In es, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Idioma del sistema'**
  String get languageSystem;

  /// No description provided for @appVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get appVersion;

  /// No description provided for @whatsNew.
  ///
  /// In es, this message translates to:
  /// **'Novedades'**
  String get whatsNew;

  /// No description provided for @themeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get themeSystem;

  /// No description provided for @collaboratingOrganizations.
  ///
  /// In es, this message translates to:
  /// **'{count} organizaciones colaboradoras'**
  String collaboratingOrganizations(Object count);

  /// No description provided for @myObservations.
  ///
  /// In es, this message translates to:
  /// **'Mis Observaciones ({count})'**
  String myObservations(Object count);

  /// No description provided for @myOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Mis Organizaciones ({count})'**
  String myOrganizations(Object count);

  /// No description provided for @timeAgoMoment.
  ///
  /// In es, this message translates to:
  /// **'Hace un momento'**
  String get timeAgoMoment;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In es, this message translates to:
  /// **'Hace {minutes} min'**
  String timeAgoMinutes(Object minutes);

  /// No description provided for @timeAgoHours.
  ///
  /// In es, this message translates to:
  /// **'Hace {hours}h'**
  String timeAgoHours(Object hours);

  /// No description provided for @timeAgoDays.
  ///
  /// In es, this message translates to:
  /// **'Hace {days}d'**
  String timeAgoDays(Object days);

  /// No description provided for @timeAgoWeeks.
  ///
  /// In es, this message translates to:
  /// **'Hace {weeks} sem'**
  String timeAgoWeeks(Object weeks);

  /// No description provided for @timeAgoMonths.
  ///
  /// In es, this message translates to:
  /// **'Hace {months} mes'**
  String timeAgoMonths(Object months);

  /// No description provided for @timeAgoMonthsPlural.
  ///
  /// In es, this message translates to:
  /// **'Hace {months} meses'**
  String timeAgoMonthsPlural(Object months);

  /// No description provided for @timeAgoYears.
  ///
  /// In es, this message translates to:
  /// **'Hace {years} año'**
  String timeAgoYears(Object years);

  /// No description provided for @timeAgoYearsPlural.
  ///
  /// In es, this message translates to:
  /// **'Hace {years} años'**
  String timeAgoYearsPlural(Object years);

  /// No description provided for @roleMember.
  ///
  /// In es, this message translates to:
  /// **'Miembro'**
  String get roleMember;

  /// No description provided for @roleAdministrator.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get roleAdministrator;

  /// No description provided for @leave.
  ///
  /// In es, this message translates to:
  /// **'Abandonar'**
  String get leave;

  /// No description provided for @leaveOrganization.
  ///
  /// In es, this message translates to:
  /// **'Abandonar organización'**
  String get leaveOrganization;

  /// No description provided for @leaveOrganizationConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que quieres abandonar esta organización?'**
  String get leaveOrganizationConfirm;

  /// No description provided for @leftOrganization.
  ///
  /// In es, this message translates to:
  /// **'Has abandonado la organización'**
  String get leftOrganization;

  /// No description provided for @leaveOrganizationError.
  ///
  /// In es, this message translates to:
  /// **'Error al abandonar la organización'**
  String get leaveOrganizationError;

  /// No description provided for @inviteMember.
  ///
  /// In es, this message translates to:
  /// **'Invitar miembro'**
  String get inviteMember;

  /// No description provided for @sendInvitation.
  ///
  /// In es, this message translates to:
  /// **'Enviar invitación'**
  String get sendInvitation;

  /// No description provided for @enterValidEmail.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un email válido'**
  String get enterValidEmail;

  /// No description provided for @deleteOrganizationQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar organización?'**
  String get deleteOrganizationQuestion;

  /// No description provided for @deleteOrganizationConfirm.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer.'**
  String get deleteOrganizationConfirm;

  /// No description provided for @deleteOrganizationError.
  ///
  /// In es, this message translates to:
  /// **'Error al eliminar la organización'**
  String get deleteOrganizationError;

  /// No description provided for @errorLoadingOrganization.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la organización'**
  String get errorLoadingOrganization;

  /// No description provided for @errorLoadingProfile.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar el perfil'**
  String get errorLoadingProfile;

  /// No description provided for @gettingLocation.
  ///
  /// In es, this message translates to:
  /// **'Obteniendo ubicación...'**
  String get gettingLocation;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In es, this message translates to:
  /// **'Los servicios de ubicación están desactivados'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permisos de ubicación denegados'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedPermanently.
  ///
  /// In es, this message translates to:
  /// **'Los permisos de ubicación están permanentemente denegados'**
  String get locationPermissionDeniedPermanently;

  /// No description provided for @errorGettingLocation.
  ///
  /// In es, this message translates to:
  /// **'Error al obtener la ubicación: {error}'**
  String errorGettingLocation(Object error);

  /// No description provided for @centerOnMap.
  ///
  /// In es, this message translates to:
  /// **'Centrar en el mapa'**
  String get centerOnMap;

  /// No description provided for @selectImage.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar imagen'**
  String get selectImage;

  /// No description provided for @takePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de galería'**
  String get chooseFromGallery;

  /// No description provided for @addImage.
  ///
  /// In es, this message translates to:
  /// **'Agregar imagen'**
  String get addImage;

  /// No description provided for @tapToChangeImage.
  ///
  /// In es, this message translates to:
  /// **'Toca para cambiar imagen'**
  String get tapToChangeImage;

  /// No description provided for @tapToAddCoverImage.
  ///
  /// In es, this message translates to:
  /// **'Toca para agregar imagen de portada'**
  String get tapToAddCoverImage;

  /// No description provided for @selectLowercase.
  ///
  /// In es, this message translates to:
  /// **'Selecciona {label}'**
  String selectLowercase(Object label);

  /// No description provided for @selectTopics.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Temas'**
  String get selectTopics;

  /// No description provided for @privateProject.
  ///
  /// In es, this message translates to:
  /// **'Proyecto privado'**
  String get privateProject;

  /// No description provided for @privateProjectSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Requiere contraseña para unirse'**
  String get privateProjectSubtitle;

  /// No description provided for @privateDatabase.
  ///
  /// In es, this message translates to:
  /// **'Base de datos privada'**
  String get privateDatabase;

  /// No description provided for @privateDatabaseSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Los datos no se pueden descargar'**
  String get privateDatabaseSubtitle;

  /// No description provided for @privateProjectsRequirePassword.
  ///
  /// In es, this message translates to:
  /// **'Los proyectos privados requieren contraseña'**
  String get privateProjectsRequirePassword;

  /// No description provided for @saveBasicInfo.
  ///
  /// In es, this message translates to:
  /// **'Guardar información básica'**
  String get saveBasicInfo;

  /// No description provided for @saveBasicInfoSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Nombre, descripción, privacidad, etc.'**
  String get saveBasicInfoSubtitle;

  /// No description provided for @editFormFields.
  ///
  /// In es, this message translates to:
  /// **'Editar campos del formulario'**
  String get editFormFields;

  /// No description provided for @editFormFieldsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir, editar o eliminar campos'**
  String get editFormFieldsSubtitle;

  /// No description provided for @projectHasObservations.
  ///
  /// In es, this message translates to:
  /// **'⚠️ Este proyecto tiene {count} observaciones'**
  String projectHasObservations(Object count);

  /// No description provided for @addOption.
  ///
  /// In es, this message translates to:
  /// **'Añadir opción'**
  String get addOption;

  /// No description provided for @cannotDeleteFieldWithObservations.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar un campo que tiene observaciones'**
  String get cannotDeleteFieldWithObservations;

  /// No description provided for @noFieldTypesAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay tipos de campo disponibles'**
  String get noFieldTypesAvailable;

  /// No description provided for @cannotChangeFieldTypeWithObservations.
  ///
  /// In es, this message translates to:
  /// **'No se puede cambiar el tipo de un campo que tiene observaciones'**
  String get cannotChangeFieldTypeWithObservations;

  /// No description provided for @selectFieldType.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar tipo de campo'**
  String get selectFieldType;

  /// No description provided for @fieldMustHaveOptions.
  ///
  /// In es, this message translates to:
  /// **'El campo \"{fieldName}\" de tipo CHOICE debe tener al menos una opción'**
  String fieldMustHaveOptions(Object fieldName);

  /// No description provided for @jsonToSend.
  ///
  /// In es, this message translates to:
  /// **'JSON a enviar'**
  String get jsonToSend;

  /// No description provided for @noChanges.
  ///
  /// In es, this message translates to:
  /// **'Sin cambios'**
  String get noChanges;

  /// No description provided for @noChangesDetected.
  ///
  /// In es, this message translates to:
  /// **'No se detectaron cambios en los campos del formulario.\\n\\nNo se enviará field_form al backend.'**
  String get noChangesDetected;

  /// No description provided for @cannotChangeRequiredWithObservations.
  ///
  /// In es, this message translates to:
  /// **'No se puede cambiar el estado obligatorio de un campo que tiene observaciones'**
  String get cannotChangeRequiredWithObservations;

  /// No description provided for @newFieldsCannotBeRequiredWithObservations.
  ///
  /// In es, this message translates to:
  /// **'Los campos nuevos no pueden ser obligatorios cuando ya hay observaciones'**
  String get newFieldsCannotBeRequiredWithObservations;

  /// No description provided for @enterEmail.
  ///
  /// In es, this message translates to:
  /// **'Por favor, introduce un correo electrónico'**
  String get enterEmail;

  /// No description provided for @enterValidEmailFormat.
  ///
  /// In es, this message translates to:
  /// **'Por favor, introduce un correo electrónico válido'**
  String get enterValidEmailFormat;

  /// No description provided for @updateInstitutionsError.
  ///
  /// In es, this message translates to:
  /// **'Error al actualizar las instituciones'**
  String get updateInstitutionsError;

  /// No description provided for @institutionsUpdated.
  ///
  /// In es, this message translates to:
  /// **'Instituciones actualizadas correctamente'**
  String get institutionsUpdated;

  /// No description provided for @confirmationMessageTitle.
  ///
  /// In es, this message translates to:
  /// **'Mensaje de confirmación'**
  String get confirmationMessageTitle;

  /// No description provided for @showPostMessageLabel.
  ///
  /// In es, this message translates to:
  /// **'Mostrar mensaje tras la observación'**
  String get showPostMessageLabel;

  /// No description provided for @insertLinkTitle.
  ///
  /// In es, this message translates to:
  /// **'Insertar enlace'**
  String get insertLinkTitle;

  /// No description provided for @linkTextLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto del enlace'**
  String get linkTextLabel;

  /// No description provided for @linkUrlLabel.
  ///
  /// In es, this message translates to:
  /// **'URL'**
  String get linkUrlLabel;

  /// No description provided for @editTab.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editTab;

  /// No description provided for @previewTab.
  ///
  /// In es, this message translates to:
  /// **'Previsualizar'**
  String get previewTab;

  /// No description provided for @messageHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe el mensaje aquí...'**
  String get messageHint;

  /// No description provided for @messageEmptyPreview.
  ///
  /// In es, this message translates to:
  /// **'Sin contenido para previsualizar'**
  String get messageEmptyPreview;

  /// No description provided for @messageInfo.
  ///
  /// In es, this message translates to:
  /// **'Este mensaje aparecerá al usuario tras añadir una observación'**
  String get messageInfo;

  /// No description provided for @tooltipBold.
  ///
  /// In es, this message translates to:
  /// **'Negrita'**
  String get tooltipBold;

  /// No description provided for @tooltipItalic.
  ///
  /// In es, this message translates to:
  /// **'Cursiva'**
  String get tooltipItalic;

  /// No description provided for @tooltipLink.
  ///
  /// In es, this message translates to:
  /// **'Enlace'**
  String get tooltipLink;

  /// No description provided for @tooltipList.
  ///
  /// In es, this message translates to:
  /// **'Lista'**
  String get tooltipList;

  /// No description provided for @addLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir idioma'**
  String get addLanguageTitle;

  /// No description provided for @translationLanguageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma de traducción'**
  String get translationLanguageLabel;

  /// No description provided for @translationSelectLanguage.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un idioma'**
  String get translationSelectLanguage;

  /// No description provided for @translationSelectLanguageHint.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un idioma para ver los campos a traducir'**
  String get translationSelectLanguageHint;

  /// No description provided for @translationDescriptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get translationDescriptionLabel;

  /// No description provided for @translationPostMessageLabel.
  ///
  /// In es, this message translates to:
  /// **'Mensaje post-observación'**
  String get translationPostMessageLabel;

  /// No description provided for @translationOptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Opción: \"{key}\"'**
  String translationOptionLabel(Object key);

  /// No description provided for @translationHint.
  ///
  /// In es, this message translates to:
  /// **'Traducción en {lang}...'**
  String translationHint(Object lang);

  /// No description provided for @translationSectionProject.
  ///
  /// In es, this message translates to:
  /// **'Proyecto'**
  String get translationSectionProject;

  /// No description provided for @translationNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get translationNameLabel;

  /// No description provided for @translationSectionQuestions.
  ///
  /// In es, this message translates to:
  /// **'Preguntas del formulario'**
  String get translationSectionQuestions;

  /// No description provided for @translationQuestionHeader.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {number}'**
  String translationQuestionHeader(int number);

  /// No description provided for @translationQuestionTextLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto de la pregunta'**
  String get translationQuestionTextLabel;

  /// No description provided for @translationHelpTextLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto de ayuda'**
  String get translationHelpTextLabel;

  /// No description provided for @translationSectionOptions.
  ///
  /// In es, this message translates to:
  /// **'OPCIONES'**
  String get translationSectionOptions;

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get skip;

  /// No description provided for @update.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get update;

  /// No description provided for @create.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get create;

  /// No description provided for @projectNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del proyecto *'**
  String get projectNameLabel;

  /// No description provided for @projectNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa un nombre'**
  String get projectNameRequired;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar...'**
  String get searchHint;

  /// No description provided for @selectOrganizationsDialog.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Organizaciones'**
  String get selectOrganizationsDialog;

  /// No description provided for @topicsLabel.
  ///
  /// In es, this message translates to:
  /// **'Temas'**
  String get topicsLabel;

  /// No description provided for @organizationsLabel.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones'**
  String get organizationsLabel;

  /// No description provided for @globalLabel.
  ///
  /// In es, this message translates to:
  /// **'Global'**
  String get globalLabel;

  /// No description provided for @noTopicsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay temas disponibles'**
  String get noTopicsAvailable;

  /// No description provided for @selectTopicsAction.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar temas'**
  String get selectTopicsAction;

  /// No description provided for @noOrganizationsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay organizaciones disponibles'**
  String get noOrganizationsAvailable;

  /// No description provided for @selectOrganizationsAction.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar organizaciones'**
  String get selectOrganizationsAction;

  /// No description provided for @fuzzyGeoposition.
  ///
  /// In es, this message translates to:
  /// **'Geoposición aproximada'**
  String get fuzzyGeoposition;

  /// No description provided for @fuzzyGeopositionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las observaciones se muestran como zonas aproximadas, no como puntos exactos'**
  String get fuzzyGeopositionSubtitle;

  /// No description provided for @publicMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa público'**
  String get publicMap;

  /// No description provided for @publicMapSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Activa una página de mapa pública accesible sin inicio de sesión'**
  String get publicMapSubtitle;

  /// No description provided for @projectPublished.
  ///
  /// In es, this message translates to:
  /// **'Publicado'**
  String get projectPublished;

  /// No description provided for @projectDraftSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El proyecto está en borrador. Necesita al menos 10 observaciones para publicarse.'**
  String get projectDraftSubtitle;

  /// No description provided for @projectDraftSubtitleWithCount.
  ///
  /// In es, this message translates to:
  /// **'El proyecto está en borrador. Necesita al menos 10 observaciones para publicarse (actualmente tiene {count}).'**
  String projectDraftSubtitleWithCount(int count);

  /// No description provided for @projectPublishedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El proyecto está publicado y visible para todos.'**
  String get projectPublishedSubtitle;

  /// No description provided for @projectEnded.
  ///
  /// In es, this message translates to:
  /// **'Finalizado'**
  String get projectEnded;

  /// No description provided for @projectEndedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El proyecto ya no acepta nuevas observaciones'**
  String get projectEndedSubtitle;

  /// No description provided for @emailOnObservation.
  ///
  /// In es, this message translates to:
  /// **'Email al recibir observación'**
  String get emailOnObservation;

  /// No description provided for @emailOnObservationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Recibe un email cada vez que llegue una observación'**
  String get emailOnObservationSubtitle;

  /// No description provided for @coverImageRequired.
  ///
  /// In es, this message translates to:
  /// **'La imagen de portada es obligatoria'**
  String get coverImageRequired;

  /// No description provided for @organizationType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de organización'**
  String get organizationType;

  /// No description provided for @continueLabel.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueLabel;

  /// No description provided for @optionLabelRequired.
  ///
  /// In es, this message translates to:
  /// **'Texto *'**
  String get optionLabelRequired;

  /// No description provided for @optionLabelHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Preocupación menor'**
  String get optionLabelHint;

  /// No description provided for @optionValueLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor (opcional)'**
  String get optionValueLabel;

  /// No description provided for @optionValueHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: lc'**
  String get optionValueHint;

  /// No description provided for @optionsLabel.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get optionsLabel;

  /// No description provided for @soonExpiry.
  ///
  /// In es, this message translates to:
  /// **'Pronto'**
  String get soonExpiry;

  /// No description provided for @userFallback.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get userFallback;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @viewMap.
  ///
  /// In es, this message translates to:
  /// **'Ver mapa'**
  String get viewMap;

  /// No description provided for @adminBadge.
  ///
  /// In es, this message translates to:
  /// **'Admin'**
  String get adminBadge;

  /// No description provided for @badgeFinished.
  ///
  /// In es, this message translates to:
  /// **'Finalizado'**
  String get badgeFinished;

  /// No description provided for @badgePrivate.
  ///
  /// In es, this message translates to:
  /// **'Privado'**
  String get badgePrivate;

  /// No description provided for @badgeFuzzy.
  ///
  /// In es, this message translates to:
  /// **'Fuzzy'**
  String get badgeFuzzy;

  /// No description provided for @badgeGlobal.
  ///
  /// In es, this message translates to:
  /// **'Global'**
  String get badgeGlobal;

  /// No description provided for @downloadCsv.
  ///
  /// In es, this message translates to:
  /// **'Descargar CSV'**
  String get downloadCsv;

  /// No description provided for @projectObservationsShare.
  ///
  /// In es, this message translates to:
  /// **'Observaciones del proyecto'**
  String get projectObservationsShare;

  /// No description provided for @downloadErrorCode.
  ///
  /// In es, this message translates to:
  /// **'Error al descargar: {code}'**
  String downloadErrorCode(Object code);

  /// No description provided for @csvDownloadError.
  ///
  /// In es, this message translates to:
  /// **'Error al descargar el CSV'**
  String get csvDownloadError;

  /// No description provided for @noFieldFormError.
  ///
  /// In es, this message translates to:
  /// **'Este proyecto no tiene formulario de campo'**
  String get noFieldFormError;

  /// No description provided for @offlineDataDeleted.
  ///
  /// In es, this message translates to:
  /// **'Datos offline eliminados'**
  String get offlineDataDeleted;

  /// No description provided for @offlineDownloadError.
  ///
  /// In es, this message translates to:
  /// **'Error al descargar: {error}'**
  String offlineDownloadError(Object error);

  /// No description provided for @removeOfflineTooltip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar offline'**
  String get removeOfflineTooltip;

  /// No description provided for @makeOfflineTooltip.
  ///
  /// In es, this message translates to:
  /// **'Hacer disponible offline'**
  String get makeOfflineTooltip;

  /// No description provided for @deleteAccountError.
  ///
  /// In es, this message translates to:
  /// **'Error al eliminar la cuenta'**
  String get deleteAccountError;

  /// No description provided for @myProfile.
  ///
  /// In es, this message translates to:
  /// **'Mi Perfil'**
  String get myProfile;

  /// No description provided for @profileObservations.
  ///
  /// In es, this message translates to:
  /// **'Observaciones'**
  String get profileObservations;

  /// No description provided for @profileProjects.
  ///
  /// In es, this message translates to:
  /// **'Proyectos'**
  String get profileProjects;

  /// No description provided for @profileOrganizationsLabel.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones'**
  String get profileOrganizationsLabel;

  /// No description provided for @createdProjectsCount.
  ///
  /// In es, this message translates to:
  /// **'Proyectos Creados ({count})'**
  String createdProjectsCount(Object count);

  /// No description provided for @participatedProjectsCount.
  ///
  /// In es, this message translates to:
  /// **'Proyectos en los que Participo ({count})'**
  String participatedProjectsCount(Object count);

  /// No description provided for @likedProjectsCount.
  ///
  /// In es, this message translates to:
  /// **'Proyectos que me Gustan ({count})'**
  String likedProjectsCount(Object count);

  /// No description provided for @additionalData.
  ///
  /// In es, this message translates to:
  /// **'Datos adicionales'**
  String get additionalData;

  /// No description provided for @fieldLabelFallback.
  ///
  /// In es, this message translates to:
  /// **'Campo {key}'**
  String fieldLabelFallback(Object key);

  /// No description provided for @boolYes.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get boolYes;

  /// No description provided for @boolNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get boolNo;

  /// No description provided for @other.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get other;

  /// No description provided for @specify.
  ///
  /// In es, this message translates to:
  /// **'Especifica...'**
  String get specify;

  /// No description provided for @noOptionsDefined.
  ///
  /// In es, this message translates to:
  /// **'Sin opciones definidas'**
  String get noOptionsDefined;

  /// No description provided for @backendDown.
  ///
  /// In es, this message translates to:
  /// **'Servidor caído'**
  String get backendDown;

  /// No description provided for @noConnectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get noConnectionTitle;

  /// No description provided for @backendDownMessage.
  ///
  /// In es, this message translates to:
  /// **'El servidor no responde.\nPor favor contacte con la Fundación Ibercivis.'**
  String get backendDownMessage;

  /// No description provided for @noConnectionMessage.
  ///
  /// In es, this message translates to:
  /// **'Por favor comprueba tu conexión a internet\ne inténtalo de nuevo.'**
  String get noConnectionMessage;

  /// No description provided for @emailFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get emailFieldLabel;

  /// No description provided for @roleLabel.
  ///
  /// In es, this message translates to:
  /// **'Rol'**
  String get roleLabel;

  /// No description provided for @inviteMemberHint.
  ///
  /// In es, this message translates to:
  /// **'usuario@ejemplo.com'**
  String get inviteMemberHint;

  /// No description provided for @membersLabel.
  ///
  /// In es, this message translates to:
  /// **'Miembros'**
  String get membersLabel;

  /// No description provided for @projectsLabel.
  ///
  /// In es, this message translates to:
  /// **'Proyectos'**
  String get projectsLabel;

  /// No description provided for @observationsInZone.
  ///
  /// In es, this message translates to:
  /// **'Observaciones en esta zona'**
  String get observationsInZone;

  /// No description provided for @selectType.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar tipo'**
  String get selectType;

  /// No description provided for @more.
  ///
  /// In es, this message translates to:
  /// **'Más...'**
  String get more;

  /// No description provided for @profileImageLabel.
  ///
  /// In es, this message translates to:
  /// **'Imagen del perfil'**
  String get profileImageLabel;

  /// No description provided for @coverImageLabel.
  ///
  /// In es, this message translates to:
  /// **'Imagen de portada'**
  String get coverImageLabel;

  /// No description provided for @noName.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get noName;

  /// No description provided for @fieldNameHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre del campo'**
  String get fieldNameHint;

  /// No description provided for @noObservationMap.
  ///
  /// In es, this message translates to:
  /// **'Este proyecto no tiene mapa de observaciones'**
  String get noObservationMap;

  /// No description provided for @observationZone.
  ///
  /// In es, this message translates to:
  /// **'Zona de observaciones'**
  String get observationZone;

  /// No description provided for @helpTextHint.
  ///
  /// In es, this message translates to:
  /// **'Texto de ayuda (opcional)'**
  String get helpTextHint;

  /// No description provided for @noOptionsAdded.
  ///
  /// In es, this message translates to:
  /// **'No hay opciones. Añade al menos una opción.'**
  String get noOptionsAdded;

  /// No description provided for @projectPasswordWrong.
  ///
  /// In es, this message translates to:
  /// **'Contraseña incorrecta.'**
  String get projectPasswordWrong;

  /// No description provided for @privacyPolicy.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get privacyPolicy;

  /// No description provided for @deleteAccountWeb.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get deleteAccountWeb;

  /// No description provided for @consentTitle.
  ///
  /// In es, this message translates to:
  /// **'Términos y privacidad'**
  String get consentTitle;

  /// No description provided for @consentSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Para continuar, debes aceptar nuestros Términos de uso y Política de privacidad.'**
  String get consentSubtitle;

  /// No description provided for @consentTermsLabel.
  ///
  /// In es, this message translates to:
  /// **'Términos de uso'**
  String get consentTermsLabel;

  /// No description provided for @consentAcceptButton.
  ///
  /// In es, this message translates to:
  /// **'Acepto y continuar'**
  String get consentAcceptButton;

  /// No description provided for @consentError.
  ///
  /// In es, this message translates to:
  /// **'Error al guardar el consentimiento. Inténtalo de nuevo.'**
  String get consentError;

  /// No description provided for @registerTermsAccept.
  ///
  /// In es, this message translates to:
  /// **'Acepto los Términos de uso y la Política de privacidad'**
  String get registerTermsAccept;

  /// No description provided for @registerTermsRequired.
  ///
  /// In es, this message translates to:
  /// **'Debes aceptar los términos para registrarte'**
  String get registerTermsRequired;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get navExplore;

  /// No description provided for @navManage.
  ///
  /// In es, this message translates to:
  /// **'Gestionar'**
  String get navManage;

  /// No description provided for @homeHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Ciencia ciudadana\npara un planeta más sostenible'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descubre, participa y genera un impacto real a través de tus observaciones.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeSearchPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Buscar proyectos en Geonity'**
  String get homeSearchPlaceholder;

  /// No description provided for @homeContinueTitle.
  ///
  /// In es, this message translates to:
  /// **'Continuar participando'**
  String get homeContinueTitle;

  /// No description provided for @homeContinueSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Proyectos en los que ya has participado'**
  String get homeContinueSubtitle;

  /// No description provided for @homeDiscoverTitle.
  ///
  /// In es, this message translates to:
  /// **'Descubrir proyectos'**
  String get homeDiscoverTitle;

  /// No description provided for @homeDiscoverSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Explora proyectos de ciencia ciudadana y únete a la comunidad'**
  String get homeDiscoverSubtitle;

  /// No description provided for @homeSeeAllProjects.
  ///
  /// In es, this message translates to:
  /// **'Ver todos los proyectos'**
  String get homeSeeAllProjects;

  /// No description provided for @homeEmptyContinue.
  ///
  /// In es, this message translates to:
  /// **'Aún no has participado en ningún proyecto. ¡Explora y elige el primero!'**
  String get homeEmptyContinue;

  /// No description provided for @homeExploreCta.
  ///
  /// In es, this message translates to:
  /// **'Explorar proyectos'**
  String get homeExploreCta;

  /// No description provided for @exploreTitle.
  ///
  /// In es, this message translates to:
  /// **'Explorar proyectos'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descubre proyectos activos de ciencia ciudadana y encuentra dónde participar.'**
  String get exploreSubtitle;

  /// No description provided for @manageTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona tus proyectos'**
  String get manageTitle;

  /// No description provided for @manageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea, edita y supervisa tus proyectos de ciencia ciudadana.'**
  String get manageSubtitle;

  /// No description provided for @homeManageTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona tus proyectos'**
  String get homeManageTitle;

  /// No description provided for @exploreProtected.
  ///
  /// In es, this message translates to:
  /// **'Protegido'**
  String get exploreProtected;

  /// No description provided for @exploreClearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get exploreClearFilters;

  /// No description provided for @loginWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Entrar con Google'**
  String get loginWithGoogle;

  /// No description provided for @orgPageTitle.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones'**
  String get orgPageTitle;

  /// No description provided for @orgPageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descubre las entidades que impulsan proyectos de ciencia ciudadana.'**
  String get orgPageSubtitle;

  /// No description provided for @orgAllTitle.
  ///
  /// In es, this message translates to:
  /// **'Todas las organizaciones'**
  String get orgAllTitle;

  /// No description provided for @orgAllSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Explora todas las organizaciones que forman parte de Geonity'**
  String get orgAllSubtitle;

  /// No description provided for @projectLike.
  ///
  /// In es, this message translates to:
  /// **'Me gusta este proyecto'**
  String get projectLike;

  /// No description provided for @projectUnlike.
  ///
  /// In es, this message translates to:
  /// **'Quitar me gusta'**
  String get projectUnlike;

  /// No description provided for @discoverProjectCta.
  ///
  /// In es, this message translates to:
  /// **'Conocer proyecto'**
  String get discoverProjectCta;

  /// No description provided for @mySpace.
  ///
  /// In es, this message translates to:
  /// **'Mi espacio'**
  String get mySpace;

  /// No description provided for @spaceParticipation.
  ///
  /// In es, this message translates to:
  /// **'Participación'**
  String get spaceParticipation;

  /// No description provided for @spaceManagement.
  ///
  /// In es, this message translates to:
  /// **'Gestión'**
  String get spaceManagement;

  /// No description provided for @spaceMyObservations.
  ///
  /// In es, this message translates to:
  /// **'Mis observaciones'**
  String get spaceMyObservations;

  /// No description provided for @spaceParticipating.
  ///
  /// In es, this message translates to:
  /// **'Proyectos en los que participo'**
  String get spaceParticipating;

  /// No description provided for @spaceLiked.
  ///
  /// In es, this message translates to:
  /// **'Proyectos que me gustan'**
  String get spaceLiked;

  /// No description provided for @spaceSeeAll.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get spaceSeeAll;

  /// No description provided for @spaceSeeAllObservations.
  ///
  /// In es, this message translates to:
  /// **'Ver todas'**
  String get spaceSeeAllObservations;

  /// No description provided for @spaceNoObservations.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has realizado ninguna observación.'**
  String get spaceNoObservations;

  /// No description provided for @spaceNoParticipation.
  ///
  /// In es, this message translates to:
  /// **'Todavía no participas en ningún proyecto. Descubre uno que te interese.'**
  String get spaceNoParticipation;

  /// No description provided for @spaceNoFavorites.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes favoritos. Marca los proyectos que te gusten desde Explorar.'**
  String get spaceNoFavorites;

  /// No description provided for @spaceLoginTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu actividad en Geonity'**
  String get spaceLoginTitle;

  /// No description provided for @spaceLoginDescription.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para ver tus observaciones, participar y crear tus propios proyectos.'**
  String get spaceLoginDescription;

  /// No description provided for @spaceCreateFirst.
  ///
  /// In es, this message translates to:
  /// **'Crear mi primer proyecto'**
  String get spaceCreateFirst;

  /// No description provided for @spaceCreated.
  ///
  /// In es, this message translates to:
  /// **'Creados por mí'**
  String get spaceCreated;

  /// No description provided for @spaceManaged.
  ///
  /// In es, this message translates to:
  /// **'Administrados'**
  String get spaceManaged;

  /// No description provided for @spaceLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get spaceLoadMore;

  /// No description provided for @spaceProjectTab.
  ///
  /// In es, this message translates to:
  /// **'Proyectos'**
  String get spaceProjectTab;

  /// No description provided for @homeParticipationHeading.
  ///
  /// In es, this message translates to:
  /// **'Participa, observa y contribuye al conocimiento científico'**
  String get homeParticipationHeading;

  /// No description provided for @homeCollaboratedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Proyectos en los que ya has colaborado'**
  String get homeCollaboratedSubtitle;

  /// No description provided for @homeAddObservation.
  ///
  /// In es, this message translates to:
  /// **'Añadir observación'**
  String get homeAddObservation;

  /// No description provided for @homeNoDiscoverProjects.
  ///
  /// In es, this message translates to:
  /// **'No hay proyectos activos para descubrir en este momento.'**
  String get homeNoDiscoverProjects;

  /// No description provided for @homeParticipationUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No hemos podido cargar tu actividad. Puedes seguir descubriendo proyectos.'**
  String get homeParticipationUnavailable;

  /// Personal observations on Home
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 observación} other{{count} observaciones}}'**
  String homeObservationCount(int count);

  /// No description provided for @exploreParticipated.
  ///
  /// In es, this message translates to:
  /// **'Ya has participado'**
  String get exploreParticipated;

  /// No description provided for @exploreLikesCount.
  ///
  /// In es, this message translates to:
  /// **'{count} me gusta'**
  String exploreLikesCount(int count);

  /// No description provided for @exploreRemoveFavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get exploreRemoveFavorite;

  /// No description provided for @exploreAddFavorite.
  ///
  /// In es, this message translates to:
  /// **'Guardar en favoritos'**
  String get exploreAddFavorite;

  /// No description provided for @exploreFavoriteError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido actualizar el favorito.'**
  String get exploreFavoriteError;

  /// No description provided for @exploreActive.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get exploreActive;

  /// No description provided for @exploreAll.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get exploreAll;

  /// No description provided for @exploreRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendados'**
  String get exploreRecommended;

  /// No description provided for @exploreRelevance.
  ///
  /// In es, this message translates to:
  /// **'Relevancia'**
  String get exploreRelevance;

  /// No description provided for @exploreNewest.
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get exploreNewest;

  /// No description provided for @exploreOldest.
  ///
  /// In es, this message translates to:
  /// **'Más antiguos'**
  String get exploreOldest;

  /// No description provided for @exploreMostObservations.
  ///
  /// In es, this message translates to:
  /// **'Más observaciones'**
  String get exploreMostObservations;

  /// No description provided for @exploreNameOrder.
  ///
  /// In es, this message translates to:
  /// **'Nombre A-Z'**
  String get exploreNameOrder;

  /// No description provided for @exploreWhere.
  ///
  /// In es, this message translates to:
  /// **'Dónde participar'**
  String get exploreWhere;

  /// No description provided for @exploreAnywhere.
  ///
  /// In es, this message translates to:
  /// **'Cualquier lugar'**
  String get exploreAnywhere;

  /// No description provided for @exploreGlobalProjects.
  ///
  /// In es, this message translates to:
  /// **'Proyectos globales'**
  String get exploreGlobalProjects;

  /// No description provided for @exploreSpecificCountry.
  ///
  /// In es, this message translates to:
  /// **'Un país específico'**
  String get exploreSpecificCountry;

  /// No description provided for @exploreIncludeGlobal.
  ///
  /// In es, this message translates to:
  /// **'Incluir también proyectos globales'**
  String get exploreIncludeGlobal;

  /// No description provided for @exploreApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get exploreApply;

  /// No description provided for @exploreFilters.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get exploreFilters;

  /// No description provided for @exploreStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get exploreStatus;

  /// No description provided for @exploreSort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get exploreSort;

  /// No description provided for @exploreSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar proyectos, temas, organizaciones...'**
  String get exploreSearchHint;

  /// No description provided for @exploreIncompleteCatalog.
  ///
  /// In es, this message translates to:
  /// **'El servidor ha devuelto una parte del catálogo. La búsqueda y los filtros globales no están disponibles hasta disponer de un catálogo completo. Puedes cargar más proyectos.'**
  String get exploreIncompleteCatalog;

  /// No description provided for @exploreDiscover.
  ///
  /// In es, this message translates to:
  /// **'Descubre proyectos'**
  String get exploreDiscover;

  /// No description provided for @exploreForDiscovery.
  ///
  /// In es, this message translates to:
  /// **'Te puede interesar'**
  String get exploreForDiscovery;

  /// No description provided for @exploreNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevos'**
  String get exploreNew;

  /// No description provided for @exploreNoDiscovery.
  ///
  /// In es, this message translates to:
  /// **'No hay proyectos disponibles en esta selección.'**
  String get exploreNoDiscovery;

  /// No description provided for @exploreAllProjects.
  ///
  /// In es, this message translates to:
  /// **'Todos los proyectos'**
  String get exploreAllProjects;

  /// No description provided for @exploreCatalogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Encuentra un proyecto en el que participar'**
  String get exploreCatalogSubtitle;

  /// No description provided for @exploreResultsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 resultado} other{{count} resultados}}'**
  String exploreResultsCount(int count);

  /// No description provided for @exploreLoadedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 proyecto cargado} other{{count} proyectos cargados}}'**
  String exploreLoadedCount(int count);

  /// No description provided for @exploreNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay proyectos que coincidan. Prueba otra búsqueda o cambia los filtros.'**
  String get exploreNoResults;

  /// No description provided for @exploreLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando...'**
  String get exploreLoading;

  /// No description provided for @exploreThemes.
  ///
  /// In es, this message translates to:
  /// **'Temáticas'**
  String get exploreThemes;

  /// No description provided for @exploreSearchCompact.
  ///
  /// In es, this message translates to:
  /// **'Buscar proyectos, temas...'**
  String get exploreSearchCompact;

  /// No description provided for @spaceParticipatedSummary.
  ///
  /// In es, this message translates to:
  /// **'Proyectos participados'**
  String get spaceParticipatedSummary;

  /// No description provided for @spaceSavedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 proyecto guardado} other{{count} proyectos guardados}}'**
  String spaceSavedCount(int count);

  /// No description provided for @spaceNewProject.
  ///
  /// In es, this message translates to:
  /// **'Nuevo proyecto'**
  String get spaceNewProject;

  /// No description provided for @spaceSearchManaged.
  ///
  /// In es, this message translates to:
  /// **'Buscar en mis proyectos...'**
  String get spaceSearchManaged;

  /// No description provided for @spacePublished.
  ///
  /// In es, this message translates to:
  /// **'Publicado'**
  String get spacePublished;

  /// No description provided for @spaceNoManagedMatches.
  ///
  /// In es, this message translates to:
  /// **'No hay proyectos que coincidan con tu búsqueda.'**
  String get spaceNoManagedMatches;

  /// No description provided for @spaceProjectReference.
  ///
  /// In es, this message translates to:
  /// **'Proyecto {id}'**
  String spaceProjectReference(int id);

  /// No description provided for @spaceNoObservationDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha no disponible'**
  String get spaceNoObservationDate;

  /// No description provided for @projectStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get projectStatusActive;

  /// No description provided for @projectOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones del proyecto'**
  String get projectOptions;

  /// No description provided for @projectReadMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get projectReadMore;

  /// No description provided for @projectReadLess.
  ///
  /// In es, this message translates to:
  /// **'Ver menos'**
  String get projectReadLess;

  /// No description provided for @projectOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Organización responsable'**
  String get projectOrganizations;

  /// No description provided for @projectAllOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Todas las organizaciones'**
  String get projectAllOrganizations;

  /// No description provided for @projectMapTitle.
  ///
  /// In es, this message translates to:
  /// **'Participa desde el mapa del proyecto'**
  String get projectMapTitle;

  /// No description provided for @projectMapDescription.
  ///
  /// In es, this message translates to:
  /// **'Consulta las observaciones y añade una nueva aportación.'**
  String get projectMapDescription;

  /// No description provided for @projectMapButton.
  ///
  /// In es, this message translates to:
  /// **'Ver mapa y participar'**
  String get projectMapButton;

  /// No description provided for @projectClosedTitle.
  ///
  /// In es, this message translates to:
  /// **'Proyecto finalizado'**
  String get projectClosedTitle;

  /// No description provided for @projectClosedDescription.
  ///
  /// In es, this message translates to:
  /// **'Este proyecto ya no admite nuevas observaciones. Puedes seguir consultando las aportaciones realizadas.'**
  String get projectClosedDescription;

  /// No description provided for @projectClosedButton.
  ///
  /// In es, this message translates to:
  /// **'Consultar observaciones'**
  String get projectClosedButton;

  /// No description provided for @projectOfflineDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar para uso sin conexión'**
  String get projectOfflineDownload;

  /// No description provided for @projectEditAction.
  ///
  /// In es, this message translates to:
  /// **'Editar proyecto'**
  String get projectEditAction;

  /// No description provided for @projectInviteAction.
  ///
  /// In es, this message translates to:
  /// **'Invitar administradores'**
  String get projectInviteAction;

  /// No description provided for @projectDataDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar datos del proyecto'**
  String get projectDataDownload;

  /// No description provided for @projectDeleteNamed.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar «{name}»?'**
  String projectDeleteNamed(String name);

  /// No description provided for @projectDeleteConsequences.
  ///
  /// In es, this message translates to:
  /// **'Esta acción no se puede deshacer. Se eliminarán el proyecto y sus observaciones.'**
  String get projectDeleteConsequences;

  /// No description provided for @projectPrivateAccessDescription.
  ///
  /// In es, this message translates to:
  /// **'Introduce la contraseña del proyecto para acceder al mapa y participar.'**
  String get projectPrivateAccessDescription;

  /// No description provided for @projectCachedStatus.
  ///
  /// In es, this message translates to:
  /// **'Guardado sin conexión'**
  String get projectCachedStatus;

  /// No description provided for @projectCachedDescription.
  ///
  /// In es, this message translates to:
  /// **'Conéctate para comprobar el estado y los permisos actuales del proyecto.'**
  String get projectCachedDescription;

  /// No description provided for @projectDraftDescription.
  ///
  /// In es, this message translates to:
  /// **'Este proyecto es un borrador y todavía no está abierto a la participación.'**
  String get projectDraftDescription;

  /// No description provided for @projectShareAction.
  ///
  /// In es, this message translates to:
  /// **'Compartir proyecto'**
  String get projectShareAction;

  /// No description provided for @projectDeleteAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar proyecto'**
  String get projectDeleteAction;

  /// No description provided for @editorStart.
  ///
  /// In es, this message translates to:
  /// **'Vamos a crear tu proyecto'**
  String get editorStart;

  /// No description provided for @editorIntro.
  ///
  /// In es, this message translates to:
  /// **'Empieza con un nombre. Después podrás completar la información, configurar el formulario y publicarlo cuando esté listo.'**
  String get editorIntro;

  /// No description provided for @editorStepName.
  ///
  /// In es, this message translates to:
  /// **'Pon un nombre a tu proyecto'**
  String get editorStepName;

  /// No description provided for @editorStepConfigure.
  ///
  /// In es, this message translates to:
  /// **'Completa su configuración'**
  String get editorStepConfigure;

  /// No description provided for @editorStepPublish.
  ///
  /// In es, this message translates to:
  /// **'Revísalo y publícalo'**
  String get editorStepPublish;

  /// No description provided for @editorDraftNotice.
  ///
  /// In es, this message translates to:
  /// **'Tu proyecto comenzará como borrador. No será visible públicamente.'**
  String get editorDraftNotice;

  /// No description provided for @editorCreate.
  ///
  /// In es, this message translates to:
  /// **'Crear borrador y continuar'**
  String get editorCreate;

  /// No description provided for @editorLocalNotice.
  ///
  /// In es, this message translates to:
  /// **'Este borrador está guardado solo en este dispositivo. La sincronización de nuevos borradores necesita una actualización del servidor para garantizar que solo tú y tus administradores podáis acceder.'**
  String get editorLocalNotice;

  /// No description provided for @editorResume.
  ///
  /// In es, this message translates to:
  /// **'Continuar un borrador local'**
  String get editorResume;

  /// No description provided for @editorLocal.
  ///
  /// In es, this message translates to:
  /// **'Guardado en este dispositivo'**
  String get editorLocal;

  /// No description provided for @editorSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get editorSaving;

  /// No description provided for @editorChanged.
  ///
  /// In es, this message translates to:
  /// **'Cambios pendientes de guardar'**
  String get editorChanged;

  /// No description provided for @editorSynced.
  ///
  /// In es, this message translates to:
  /// **'Sincronizado con Geonity'**
  String get editorSynced;

  /// No description provided for @editorError.
  ///
  /// In es, this message translates to:
  /// **'Error al guardar. Tus cambios se conservan para reintentarlo.'**
  String get editorError;

  /// No description provided for @editorInfo.
  ///
  /// In es, this message translates to:
  /// **'Información del proyecto'**
  String get editorInfo;

  /// No description provided for @editorInfoHint.
  ///
  /// In es, this message translates to:
  /// **'Nombre, descripción, portada y temáticas'**
  String get editorInfoHint;

  /// No description provided for @editorForm.
  ///
  /// In es, this message translates to:
  /// **'Formulario de observaciones'**
  String get editorForm;

  /// No description provided for @editorFormHint.
  ///
  /// In es, this message translates to:
  /// **'Preguntas y tipos de respuesta'**
  String get editorFormHint;

  /// No description provided for @editorSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get editorSettings;

  /// No description provided for @editorSettingsHint.
  ///
  /// In es, this message translates to:
  /// **'Privacidad, participación y confirmación'**
  String get editorSettingsHint;

  /// No description provided for @editorMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa del proyecto'**
  String get editorMap;

  /// No description provided for @editorMapHint.
  ///
  /// In es, this message translates to:
  /// **'Vista del mapa y configuración básica'**
  String get editorMapHint;

  /// No description provided for @editorLanguages.
  ///
  /// In es, this message translates to:
  /// **'Idiomas y traducciones'**
  String get editorLanguages;

  /// No description provided for @editorReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar y publicar'**
  String get editorReview;

  /// No description provided for @editorReviewHint.
  ///
  /// In es, this message translates to:
  /// **'Comprueba los requisitos de publicación. Puedes abrir cada apartado para completarlo.'**
  String get editorReviewHint;

  /// No description provided for @editorReady.
  ///
  /// In es, this message translates to:
  /// **'Completado'**
  String get editorReady;

  /// No description provided for @editorMissing.
  ///
  /// In es, this message translates to:
  /// **'Pendiente: abre este apartado para completarlo'**
  String get editorMissing;

  /// No description provided for @editorPublish.
  ///
  /// In es, this message translates to:
  /// **'Publicar proyecto'**
  String get editorPublish;

  /// No description provided for @editorPublishQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Publicar proyecto?'**
  String get editorPublishQuestion;

  /// No description provided for @editorKeepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get editorKeepEditing;

  /// No description provided for @editorBackendPublish.
  ///
  /// In es, this message translates to:
  /// **'La publicación segura necesita una actualización del servidor. Todavía exige más de diez observaciones y no separa los registros de prueba. Tu borrador se conserva; no se publicará ni se eliminarán observaciones desde esta pantalla.'**
  String get editorBackendPublish;

  /// No description provided for @editorConsequences.
  ///
  /// In es, this message translates to:
  /// **'Al publicar se eliminarán únicamente las observaciones de prueba y la estructura del formulario quedará bloqueada.'**
  String get editorConsequences;

  /// No description provided for @editorTest.
  ///
  /// In es, this message translates to:
  /// **'Probar proyecto'**
  String get editorTest;

  /// No description provided for @editorTestingBlocked.
  ///
  /// In es, this message translates to:
  /// **'Las pruebas con observaciones necesitan aislamiento de datos y permisos en el servidor. Aún no están disponibles. Puedes configurar el borrador y consultar su mapa sin añadir registros de prueba.'**
  String get editorTestingBlocked;

  /// No description provided for @editorStructureLocked.
  ///
  /// In es, this message translates to:
  /// **'El formulario está protegido: el proyecto ya se ha publicado. Puedes consultar las preguntas, pero no modificar su estructura.'**
  String get editorStructureLocked;

  /// No description provided for @editorLegacyObservations.
  ///
  /// In es, this message translates to:
  /// **'Este borrador tiene observaciones del sistema anterior. Su formulario se conserva sin cambios hasta que el servidor permita distinguir los registros de prueba de los reales.'**
  String get editorLegacyObservations;

  /// No description provided for @editorAddQuestion.
  ///
  /// In es, this message translates to:
  /// **'Añadir pregunta'**
  String get editorAddQuestion;

  /// No description provided for @editorEditQuestion.
  ///
  /// In es, this message translates to:
  /// **'Editar pregunta'**
  String get editorEditQuestion;

  /// No description provided for @editorQuestion.
  ///
  /// In es, this message translates to:
  /// **'Pregunta'**
  String get editorQuestion;

  /// No description provided for @editorHelp.
  ///
  /// In es, this message translates to:
  /// **'Ayuda (opcional)'**
  String get editorHelp;

  /// No description provided for @editorRequired.
  ///
  /// In es, this message translates to:
  /// **'Pregunta obligatoria'**
  String get editorRequired;

  /// No description provided for @editorOptional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get editorOptional;

  /// No description provided for @editorMandatory.
  ///
  /// In es, this message translates to:
  /// **'Obligatoria'**
  String get editorMandatory;

  /// No description provided for @editorText.
  ///
  /// In es, this message translates to:
  /// **'Texto'**
  String get editorText;

  /// No description provided for @editorNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get editorNumber;

  /// No description provided for @editorDate.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get editorDate;

  /// No description provided for @editorImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get editorImage;

  /// No description provided for @editorAudio.
  ///
  /// In es, this message translates to:
  /// **'Audio'**
  String get editorAudio;

  /// No description provided for @editorSingle.
  ///
  /// In es, this message translates to:
  /// **'Selección única'**
  String get editorSingle;

  /// No description provided for @editorMultiple.
  ///
  /// In es, this message translates to:
  /// **'Selección múltiple'**
  String get editorMultiple;

  /// No description provided for @editorQr.
  ///
  /// In es, this message translates to:
  /// **'QR / Código de barras'**
  String get editorQr;

  /// No description provided for @editorQuestionInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe una pregunta. Las selecciones necesitan opciones con textos y valores únicos.'**
  String get editorQuestionInvalid;

  /// No description provided for @editorReorder.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsada una pregunta para moverla. También puedes usar su menú.'**
  String get editorReorder;

  /// No description provided for @editorDuplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get editorDuplicate;

  /// No description provided for @editorMoveUp.
  ///
  /// In es, this message translates to:
  /// **'Mover arriba'**
  String get editorMoveUp;

  /// No description provided for @editorMoveDown.
  ///
  /// In es, this message translates to:
  /// **'Mover abajo'**
  String get editorMoveDown;

  /// No description provided for @editorOptions.
  ///
  /// In es, this message translates to:
  /// **'Opciones de respuesta'**
  String get editorOptions;

  /// No description provided for @editorAddOption.
  ///
  /// In es, this message translates to:
  /// **'Añadir opción'**
  String get editorAddOption;

  /// No description provided for @editorOptionValue.
  ///
  /// In es, this message translates to:
  /// **'Valor guardado'**
  String get editorOptionValue;

  /// No description provided for @editorOptionLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto de la opción'**
  String get editorOptionLabel;

  /// No description provided for @editorAllowOther.
  ///
  /// In es, this message translates to:
  /// **'Permitir otra respuesta'**
  String get editorAllowOther;

  /// No description provided for @editorAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Configuración avanzada'**
  String get editorAdvanced;

  /// No description provided for @editorMapDesktop.
  ///
  /// In es, this message translates to:
  /// **'Las representaciones científicas se preparan como borradores locales en la web. Aún no se publican en el servidor ni se muestran en la app.'**
  String get editorMapDesktop;

  /// No description provided for @editorDefaultMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa general predeterminado. No necesitas una visualización avanzada para publicar.'**
  String get editorDefaultMap;

  /// No description provided for @editorViewMap.
  ///
  /// In es, this message translates to:
  /// **'Consultar mapa'**
  String get editorViewMap;

  /// No description provided for @editorMapPending.
  ///
  /// In es, this message translates to:
  /// **'El mapa estará disponible cuando el borrador esté sincronizado con Geonity.'**
  String get editorMapPending;

  /// No description provided for @editorTranslationsHint.
  ///
  /// In es, this message translates to:
  /// **'Un solo idioma es suficiente para publicar. Las traducciones avanzadas se gestionan en la web desde un ordenador; aquí se conservan sin completar ni activar traducciones pendientes.'**
  String get editorTranslationsHint;

  /// No description provided for @editorPrimaryLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma principal del borrador local'**
  String get editorPrimaryLanguage;

  /// No description provided for @editorRawUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El servidor devuelve este texto traducido, no el conjunto original de idiomas. Se conserva sin sobrescribirlo para proteger las traducciones.'**
  String get editorRawUnavailable;

  /// No description provided for @editorConflict.
  ///
  /// In es, this message translates to:
  /// **'Hay una versión más reciente en Geonity. Tus cambios locales se conservan; revisa ambas versiones antes de continuar.'**
  String get editorConflict;

  /// No description provided for @editorNoPermission.
  ///
  /// In es, this message translates to:
  /// **'No se han podido confirmar tus permisos de edición. No se enviarán cambios al proyecto.'**
  String get editorNoPermission;

  /// No description provided for @editorCoverRemoveBlocked.
  ///
  /// In es, this message translates to:
  /// **'El servidor permite sustituir la portada, pero todavía no eliminar una portada guardada.'**
  String get editorCoverRemoveBlocked;

  /// No description provided for @editorOrgRemoveBlocked.
  ///
  /// In es, this message translates to:
  /// **'El servidor todavía no permite quitar la última organización. Puedes sustituirla por otra a la que tengas acceso.'**
  String get editorOrgRemoveBlocked;

  /// No description provided for @editorDescription.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get editorDescription;

  /// No description provided for @editorEditDescription.
  ///
  /// In es, this message translates to:
  /// **'Editar descripción'**
  String get editorEditDescription;

  /// No description provided for @editorSaveExit.
  ///
  /// In es, this message translates to:
  /// **'Guardar y salir'**
  String get editorSaveExit;

  /// No description provided for @editorNameInvalid.
  ///
  /// In es, this message translates to:
  /// **'Introduce un nombre de entre 1 y 200 caracteres.'**
  String get editorNameInvalid;

  /// No description provided for @editorLocalOnly.
  ///
  /// In es, this message translates to:
  /// **'Borrador local'**
  String get editorLocalOnly;

  /// No description provided for @editorUnknownTranslations.
  ///
  /// In es, this message translates to:
  /// **'No hay un listado completo de traducciones disponible en esta API.'**
  String get editorUnknownTranslations;

  /// No description provided for @editorPasswordPending.
  ///
  /// In es, this message translates to:
  /// **'La contraseña no se guarda en el dispositivo. Vuelve a introducirla antes de sincronizar.'**
  String get editorPasswordPending;

  /// No description provided for @editorReload.
  ///
  /// In es, this message translates to:
  /// **'Recargar y conservar copia local'**
  String get editorReload;

  /// No description provided for @editorReloadHint.
  ///
  /// In es, this message translates to:
  /// **'Tus cambios pendientes se guardarán como otro borrador local. Después se abrirá la versión actual de Geonity. No se modificará el proyecto en el servidor.'**
  String get editorReloadHint;

  /// No description provided for @uxCreatedProjects.
  ///
  /// In es, this message translates to:
  /// **'Proyectos creados'**
  String get uxCreatedProjects;

  /// No description provided for @uxSpaceHint.
  ///
  /// In es, this message translates to:
  /// **'Consulta y gestiona tus observaciones y proyectos'**
  String get uxSpaceHint;

  /// No description provided for @uxAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get uxAccount;

  /// No description provided for @uxAccountSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración de la cuenta'**
  String get uxAccountSettings;

  /// No description provided for @uxAccountHint.
  ///
  /// In es, this message translates to:
  /// **'Acceso, idioma, apariencia y privacidad'**
  String get uxAccountHint;

  /// No description provided for @uxCommunity.
  ///
  /// In es, this message translates to:
  /// **'Comunidad'**
  String get uxCommunity;

  /// No description provided for @uxCommunityHint.
  ///
  /// In es, this message translates to:
  /// **'Únete a la comunidad de Geonity'**
  String get uxCommunityHint;

  /// No description provided for @uxBaseMap.
  ///
  /// In es, this message translates to:
  /// **'Fondo cartográfico'**
  String get uxBaseMap;

  /// No description provided for @uxBaseMapLocal.
  ///
  /// In es, this message translates to:
  /// **'El fondo se guarda solo en este dispositivo y no configura las representaciones científicas.'**
  String get uxBaseMapLocal;

  /// No description provided for @uxSatellite.
  ///
  /// In es, this message translates to:
  /// **'Satélite'**
  String get uxSatellite;

  /// No description provided for @uxStreetMap.
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get uxStreetMap;

  /// No description provided for @uxDraft.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get uxDraft;

  /// No description provided for @uxLocalDetails.
  ///
  /// In es, this message translates to:
  /// **'Información de sincronización y pruebas'**
  String get uxLocalDetails;

  /// No description provided for @uxTestingUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Pruebas no disponibles todavía'**
  String get uxTestingUnavailable;

  /// No description provided for @uxChangeCover.
  ///
  /// In es, this message translates to:
  /// **'Cambiar imagen'**
  String get uxChangeCover;

  /// No description provided for @uxRemoveCover.
  ///
  /// In es, this message translates to:
  /// **'Eliminar imagen'**
  String get uxRemoveCover;

  /// No description provided for @uxRemoveCoverQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta portada del borrador?'**
  String get uxRemoveCoverQuestion;

  /// No description provided for @uxCoverError.
  ///
  /// In es, this message translates to:
  /// **'No se puede leer esta imagen. El archivo puede estar incompleto o no ser compatible. Selecciónala de nuevo para guardar una portada válida.'**
  String get uxCoverError;

  /// No description provided for @uxSelectTopics.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar temáticas'**
  String get uxSelectTopics;

  /// No description provided for @uxPrivacyParticipation.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y participación'**
  String get uxPrivacyParticipation;

  /// No description provided for @uxGlobalHint.
  ///
  /// In es, this message translates to:
  /// **'Permite participar desde cualquier país'**
  String get uxGlobalHint;

  /// No description provided for @uxDefaultConfirmation.
  ///
  /// In es, this message translates to:
  /// **'Mensaje predeterminado · Personalización opcional'**
  String get uxDefaultConfirmation;

  /// No description provided for @uxPublicMapHint.
  ///
  /// In es, this message translates to:
  /// **'Permite consultar el mapa conforme a los permisos del proyecto'**
  String get uxPublicMapHint;

  /// No description provided for @uxSelectedOrganizations.
  ///
  /// In es, this message translates to:
  /// **'Organizaciones seleccionadas'**
  String get uxSelectedOrganizations;

  /// No description provided for @uxAddOrganization.
  ///
  /// In es, this message translates to:
  /// **'Añadir organización'**
  String get uxAddOrganization;

  /// No description provided for @uxOrganizationHint.
  ///
  /// In es, this message translates to:
  /// **'Asocia las organizaciones que impulsan tu proyecto. Este apartado es opcional.'**
  String get uxOrganizationHint;

  /// No description provided for @uxOrganizationSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar mis organizaciones…'**
  String get uxOrganizationSearch;

  /// No description provided for @uxOrganizationEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay organizaciones disponibles para asociar con tus permisos actuales. Puedes continuar sin ninguna. La gestión avanzada se realiza desde la plataforma web.'**
  String get uxOrganizationEmpty;

  /// No description provided for @uxMissingCover.
  ///
  /// In es, this message translates to:
  /// **'Falta añadir una imagen de portada.'**
  String get uxMissingCover;

  /// No description provided for @uxMissingDescription.
  ///
  /// In es, this message translates to:
  /// **'La descripción está vacía.'**
  String get uxMissingDescription;

  /// No description provided for @uxMissingTopics.
  ///
  /// In es, this message translates to:
  /// **'Debes seleccionar al menos una temática.'**
  String get uxMissingTopics;

  /// No description provided for @uxMissingQuestion.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos una pregunta válida.'**
  String get uxMissingQuestion;

  /// No description provided for @uxQuestionText.
  ///
  /// In es, this message translates to:
  /// **'Falta el enunciado de la pregunta.'**
  String get uxQuestionText;

  /// No description provided for @uxQuestionOptions.
  ///
  /// In es, this message translates to:
  /// **'Configura las opciones con texto y valores únicos no vacíos.'**
  String get uxQuestionOptions;

  /// No description provided for @uxCountryMissing.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un país o activa Global.'**
  String get uxCountryMissing;

  /// No description provided for @uxPasswordMissing.
  ///
  /// In es, this message translates to:
  /// **'Introduce la contraseña para guardar la configuración privada.'**
  String get uxPasswordMissing;

  /// No description provided for @uxServerDependencies.
  ///
  /// In es, this message translates to:
  /// **'Pendiente del servidor'**
  String get uxServerDependencies;

  /// No description provided for @uxDefaultMapReady.
  ///
  /// In es, this message translates to:
  /// **'Mapa predeterminado · Configuración avanzada opcional'**
  String get uxDefaultMapReady;

  /// No description provided for @uxCoverPickerBusy.
  ///
  /// In es, this message translates to:
  /// **'Preparando imagen…'**
  String get uxCoverPickerBusy;

  /// No description provided for @uxDiscardCoverChange.
  ///
  /// In es, this message translates to:
  /// **'Se descartará la imagen elegida y se conservará la portada que ya está en el servidor.'**
  String get uxDiscardCoverChange;

  /// No description provided for @uxPrivateDataHint.
  ///
  /// In es, this message translates to:
  /// **'Impide la descarga pública de los datos'**
  String get uxPrivateDataHint;

  /// No description provided for @uxCustomConfirmation.
  ///
  /// In es, this message translates to:
  /// **'Mensaje personalizado'**
  String get uxCustomConfirmation;

  /// No description provided for @uxObservationCountUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Observaciones no disponibles'**
  String get uxObservationCountUnavailable;

  /// No description provided for @editorDeleteLocalDraft.
  ///
  /// In es, this message translates to:
  /// **'Eliminar borrador local'**
  String get editorDeleteLocalDraft;

  /// No description provided for @editorDeleteLocalDraftHint.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará «{name}» de este dispositivo. Esta acción no se puede deshacer. No afecta a proyectos ni observaciones del servidor.'**
  String editorDeleteLocalDraftHint(String name);

  /// No description provided for @editorCopyProjectLink.
  ///
  /// In es, this message translates to:
  /// **'Copiar enlace'**
  String get editorCopyProjectLink;

  /// No description provided for @editorLinkCopied.
  ///
  /// In es, this message translates to:
  /// **'Enlace copiado'**
  String get editorLinkCopied;

  /// No description provided for @editorManageAdmins.
  ///
  /// In es, this message translates to:
  /// **'Administradores'**
  String get editorManageAdmins;

  /// No description provided for @editorShareLocalUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Compartir no está disponible: este borrador solo está en tu dispositivo.'**
  String get editorShareLocalUnavailable;

  /// No description provided for @editorShareProjectLink.
  ///
  /// In es, this message translates to:
  /// **'Compartir enlace'**
  String get editorShareProjectLink;

  /// No description provided for @editorServerDraft.
  ///
  /// In es, this message translates to:
  /// **'Borrador · En el servidor'**
  String get editorServerDraft;

  /// No description provided for @observationLocationManual.
  ///
  /// In es, this message translates to:
  /// **'Ubicación manual'**
  String get observationLocationManual;

  /// No description provided for @observationGpsSearching.
  ///
  /// In es, this message translates to:
  /// **'Buscando señal GPS…'**
  String get observationGpsSearching;

  /// No description provided for @observationGpsStale.
  ///
  /// In es, this message translates to:
  /// **'Ubicación desactualizada'**
  String get observationGpsStale;

  /// No description provided for @observationGpsUnavailable.
  ///
  /// In es, this message translates to:
  /// **'GPS no disponible'**
  String get observationGpsUnavailable;

  /// No description provided for @observationGpsUnknown.
  ///
  /// In es, this message translates to:
  /// **'Precisión GPS no disponible'**
  String get observationGpsUnknown;

  /// No description provided for @observationGpsAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión GPS: ±{meters} m'**
  String observationGpsAccuracy(int meters);

  /// No description provided for @observationGpsGood.
  ///
  /// In es, this message translates to:
  /// **'Buena'**
  String get observationGpsGood;

  /// No description provided for @observationGpsFair.
  ///
  /// In es, this message translates to:
  /// **'Moderada'**
  String get observationGpsFair;

  /// No description provided for @observationGpsLow.
  ///
  /// In es, this message translates to:
  /// **'Baja'**
  String get observationGpsLow;

  /// No description provided for @observationGpsDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'La precisión es una estimación del dispositivo, no una garantía de la posición exacta.'**
  String get observationGpsDisclaimer;

  /// No description provided for @observationAdjustLocation.
  ///
  /// In es, this message translates to:
  /// **'Ajustar ubicación'**
  String get observationAdjustLocation;

  /// No description provided for @observationRecenter.
  ///
  /// In es, this message translates to:
  /// **'Usar mi ubicación GPS'**
  String get observationRecenter;

  /// No description provided for @observationMapStyle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar mapa base'**
  String get observationMapStyle;

  /// No description provided for @observationAdjustHint.
  ///
  /// In es, this message translates to:
  /// **'Toca el mapa para elegir un punto. Usa el botón GPS para recuperar tu posición actual.'**
  String get observationAdjustHint;

  /// No description provided for @observationUseLocation.
  ///
  /// In es, this message translates to:
  /// **'Usar esta ubicación'**
  String get observationUseLocation;

  /// No description provided for @observationExpandMap.
  ///
  /// In es, this message translates to:
  /// **'Ampliar y ajustar ubicación'**
  String get observationExpandMap;

  /// No description provided for @observationManualHint.
  ///
  /// In es, this message translates to:
  /// **'Punto elegido manualmente. El GPS no modificará esta ubicación.'**
  String get observationManualHint;

  /// No description provided for @observationGpsLive.
  ///
  /// In es, this message translates to:
  /// **'Tu ubicación puede variar mientras se ajusta la señal GPS. Espera a conseguir una precisión adecuada y, cuando estés conforme, abre el mapa y pulsa “Usar esta ubicación” para fijar el punto.'**
  String get observationGpsLive;

  /// No description provided for @observationLocationReview.
  ///
  /// In es, this message translates to:
  /// **'Revisa el punto antes de enviar. Puedes ampliar el mapa y ajustarlo.'**
  String get observationLocationReview;

  /// No description provided for @observationReplaceImage.
  ///
  /// In es, this message translates to:
  /// **'Reemplazar imagen'**
  String get observationReplaceImage;

  /// No description provided for @splashStartupError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido completar el inicio. Puedes volver a intentarlo sin borrar tus datos.'**
  String get splashStartupError;

  /// No description provided for @observationLocationConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Ubicación confirmada'**
  String get observationLocationConfirmed;

  /// No description provided for @observationLocationManualConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Ubicación seleccionada manualmente'**
  String get observationLocationManualConfirmed;

  /// No description provided for @observationConfirmedAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Ubicación confirmada · Precisión estimada ±{meters} m'**
  String observationConfirmedAccuracy(int meters);

  /// No description provided for @observationConfirmedHint.
  ///
  /// In es, this message translates to:
  /// **'Ubicación confirmada. El punto permanecerá fijo hasta que decidas cambiarlo.'**
  String get observationConfirmedHint;

  /// No description provided for @observationConfirmationHint.
  ///
  /// In es, this message translates to:
  /// **'Al confirmar, el punto queda fijado aunque cambie la señal GPS. Puedes tocar el mapa o recuperar tu posición actual.'**
  String get observationConfirmationHint;

  /// No description provided for @orgMineTitle.
  ///
  /// In es, this message translates to:
  /// **'Mis organizaciones'**
  String get orgMineTitle;

  /// No description provided for @orgAllShort.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get orgAllShort;

  /// No description provided for @orgSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar organizaciones…'**
  String get orgSearchHint;

  /// No description provided for @orgTypesAll.
  ///
  /// In es, this message translates to:
  /// **'Todos los tipos'**
  String get orgTypesAll;

  /// No description provided for @orgNoResults.
  ///
  /// In es, this message translates to:
  /// **'No hay organizaciones con estos filtros.'**
  String get orgNoResults;

  /// No description provided for @orgDescriptionRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe una descripción.'**
  String get orgDescriptionRequired;

  /// No description provided for @orgTypeRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un tipo válido.'**
  String get orgTypeRequired;

  /// No description provided for @orgCountriesRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un país.'**
  String get orgCountriesRequired;

  /// No description provided for @orgContactName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de contacto'**
  String get orgContactName;

  /// No description provided for @orgPrivateContactUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Este dato no se guardará hasta disponer de protección privada.'**
  String get orgPrivateContactUnavailable;

  /// No description provided for @orgContactPublic.
  ///
  /// In es, this message translates to:
  /// **'Se mostrará en el perfil público.'**
  String get orgContactPublic;

  /// No description provided for @orgGlobalHelp.
  ///
  /// In es, this message translates to:
  /// **'Activado: no requiere países. Desactivado: selecciona al menos un país.'**
  String get orgGlobalHelp;

  /// No description provided for @orgInvalidUrl.
  ///
  /// In es, this message translates to:
  /// **'Introduce una URL válida con https:// o http://.'**
  String get orgInvalidUrl;

  /// No description provided for @orgInvalidEmail.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo electrónico válido.'**
  String get orgInvalidEmail;

  /// No description provided for @orgImageDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar imagen seleccionada'**
  String get orgImageDiscard;

  /// No description provided for @orgTypesUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se han cargado los tipos. Reintentar'**
  String get orgTypesUnavailable;

  /// No description provided for @orgMemberCountLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Miembro} other{Miembros}}'**
  String orgMemberCountLabel(int count);

  /// No description provided for @orgContactTitle.
  ///
  /// In es, this message translates to:
  /// **'Contacto'**
  String get orgContactTitle;

  /// No description provided for @orgWebsiteLabel.
  ///
  /// In es, this message translates to:
  /// **'Sitio web'**
  String get orgWebsiteLabel;

  /// No description provided for @orgEmailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get orgEmailLabel;

  /// No description provided for @orgProjectsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta organización todavía no tiene proyectos asociados.'**
  String get orgProjectsEmpty;

  /// Signed-in user observations in this project, used only by Home continuation cards.
  ///
  /// In es, this message translates to:
  /// **'Tus observaciones: {count}'**
  String homePersonalObservationCount(int count);

  /// No description provided for @onboardingTitle1.
  ///
  /// In es, this message translates to:
  /// **'La ciencia ciudadana empieza contigo'**
  String get onboardingTitle1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In es, this message translates to:
  /// **'Explora proyectos'**
  String get onboardingTitle2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In es, this message translates to:
  /// **'Registra tus observaciones'**
  String get onboardingTitle3;

  /// No description provided for @onboardingTitle4.
  ///
  /// In es, this message translates to:
  /// **'Crea tus propios proyectos'**
  String get onboardingTitle4;

  /// No description provided for @onboardingBody1.
  ///
  /// In es, this message translates to:
  /// **'Descubre cómo puedes contribuir al conocimiento científico desde cualquier lugar.'**
  String get onboardingBody1;

  /// No description provided for @onboardingBody2.
  ///
  /// In es, this message translates to:
  /// **'Encuentra iniciativas de ciencia ciudadana, descubre qué investigan y elige dónde participar.'**
  String get onboardingBody2;

  /// No description provided for @onboardingBody3.
  ///
  /// In es, this message translates to:
  /// **'Comparte fotografías, datos y ubicaciones utilizando formularios sencillos creados por cada proyecto.'**
  String get onboardingBody3;

  /// No description provided for @onboardingBody4.
  ///
  /// In es, this message translates to:
  /// **'Diseña formularios, invita a participar y reúne observaciones para desarrollar tus propias investigaciones.'**
  String get onboardingBody4;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar a explorar'**
  String get onboardingStart;

  /// No description provided for @onboardingStep.
  ///
  /// In es, this message translates to:
  /// **'Paso {step} de 4'**
  String onboardingStep(int step);

  /// No description provided for @onboardingSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido guardar. Vuelve a intentarlo.'**
  String get onboardingSaveError;

  /// No description provided for @onboardingReadError.
  ///
  /// In es, this message translates to:
  /// **'No se ha podido recuperar tu bienvenida. Inténtalo de nuevo.'**
  String get onboardingReadError;

  /// No description provided for @homeGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué puedes hacer en Geonity'**
  String get homeGuideTitle;

  /// No description provided for @homeGuideHide.
  ///
  /// In es, this message translates to:
  /// **'Ocultar'**
  String get homeGuideHide;

  /// No description provided for @homeGuideExplore.
  ///
  /// In es, this message translates to:
  /// **'Explora'**
  String get homeGuideExplore;

  /// No description provided for @homeGuideExploreBody.
  ///
  /// In es, this message translates to:
  /// **'Descubre proyectos de ciencia ciudadana.'**
  String get homeGuideExploreBody;

  /// No description provided for @homeGuideParticipate.
  ///
  /// In es, this message translates to:
  /// **'Participa'**
  String get homeGuideParticipate;

  /// No description provided for @homeGuideParticipateBody.
  ///
  /// In es, this message translates to:
  /// **'Comparte tus observaciones y contribuye a la investigación.'**
  String get homeGuideParticipateBody;

  /// No description provided for @homeGuideCreate.
  ///
  /// In es, this message translates to:
  /// **'Crea proyectos'**
  String get homeGuideCreate;

  /// No description provided for @homeGuideCreateBody.
  ///
  /// In es, this message translates to:
  /// **'Diseña tus propias iniciativas y reúne observaciones.'**
  String get homeGuideCreateBody;

  /// No description provided for @homeGuideSaveError.
  ///
  /// In es, this message translates to:
  /// **'La guía se ha ocultado, pero no se ha podido guardar tu elección.'**
  String get homeGuideSaveError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'it', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
