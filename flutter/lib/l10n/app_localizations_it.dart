// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get telegramCommunity => 'Community su Telegram';

  @override
  String get telegramCommunityError => 'Impossibile aprire Telegram. Riprova.';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get save => 'Salva';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get close => 'Chiudi';

  @override
  String get back => 'Indietro';

  @override
  String get finish => 'Fine';

  @override
  String get accept => 'Accetta';

  @override
  String get reject => 'Rifiuta';

  @override
  String get send => 'Invia';

  @override
  String get invite => 'Invita';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get error => 'Errore';

  @override
  String get success => 'Successo';

  @override
  String get next => 'Avanti';

  @override
  String get insert => 'Inserisci';

  @override
  String get qrScannerTitle => 'Scansiona codice';

  @override
  String get qrScannerCodeDetected => 'Codice rilevato';

  @override
  String get qrScannerConfirmCode => 'È questo il codice corretto?';

  @override
  String get qrScannerInstructions => 'Punta al codice QR o al codice a barre';

  @override
  String get appTitle => 'Geonity';

  @override
  String get appSubtitle => 'Osservazioni geolocalizzate';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'tua@email.com';

  @override
  String get loginEmailRequired => 'Inserisci la tua email';

  @override
  String get loginUsernameLabel => 'Nome utente/Email';

  @override
  String get loginUsernameHint => 'nome utente o email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginErrorMessage =>
      'Errore di accesso. Verifica le tue credenziali.';

  @override
  String get loginUsernameRequired => 'Inserisci il tuo nome utente o email';

  @override
  String get loginPasswordRequired => 'Inserisci la tua password';

  @override
  String get loginPasswordMinLength =>
      'La password deve avere almeno 6 caratteri';

  @override
  String get loginNoAccount => 'Non hai un account? ';

  @override
  String get loginRegister => 'Registrati';

  @override
  String get loginForgotPassword => 'Hai dimenticato la password?';

  @override
  String get forgotPasswordTitle => 'Recupera password';

  @override
  String get forgotPasswordDescription =>
      'Inserisci la tua email e ti invieremo un link per impostare una nuova password.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Invia link';

  @override
  String get forgotPasswordSuccess =>
      'Se l\'indirizzo esiste in Geonity, ti abbiamo inviato un\'email con le istruzioni. Controlla la posta in arrivo e la cartella spam.';

  @override
  String get forgotPasswordError => 'Impossibile inviare il link. Riprova.';

  @override
  String get registerTitle => 'Crea account';

  @override
  String get registerEmailHint => 'tua@email.com';

  @override
  String get registerEmailInvalid => 'Email non valida';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerPasswordRequired => 'Inserisci una password';

  @override
  String get registerPasswordMinLength => 'Minimo 8 caratteri';

  @override
  String get registerPasswordRepeatLabel => 'Ripeti la password';

  @override
  String get registerPasswordRepeatRequired => 'Ripeti la password';

  @override
  String get registerPasswordMismatch => 'Le password non corrispondono';

  @override
  String get registerCheckEmail =>
      'Controlla la tua email per confermare l\'account';

  @override
  String get registerCreateAccount => 'Crea account';

  @override
  String get registerAlreadyHaveAccount => 'Hai già un account? ';

  @override
  String get registerSignIn => 'Accedi';

  @override
  String get navProjects => 'Progetti';

  @override
  String get navOrganizations => 'Organizzazioni';

  @override
  String get navProfile => 'Profilo';

  @override
  String get createNewTitle => 'Crea nuovo';

  @override
  String get createNewProject => 'Nuovo Progetto';

  @override
  String get createNewOrganization => 'Nuova Organizzazione';

  @override
  String get logout => 'Disconnetti';

  @override
  String get dangerZone => 'Zona di pericolo';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountTitle => 'Elimina account';

  @override
  String get deleteAccountMessage =>
      'Questa azione è irreversibile. Il tuo account verrà eliminato definitivamente.';

  @override
  String get deleteAccountKeepObservations => 'Mantieni le mie osservazioni';

  @override
  String get deleteAccountObservationsWarning =>
      'Se disabiliti questa opzione, tutte le tue osservazioni verranno eliminate.';

  @override
  String get invitationsTitle => 'Inviti';

  @override
  String invitationsCount(Object count) {
    return 'Inviti ($count)';
  }

  @override
  String get invitationsEmpty => 'Non hai inviti in sospeso';

  @override
  String get invitationAccepted => 'Invito accettato!';

  @override
  String get invitationRejected => 'Invito rifiutato';

  @override
  String get invitationToProject => 'progetto';

  @override
  String get invitationToOrganization => 'istituzione';

  @override
  String get searchProjects => 'Cerca progetti';

  @override
  String get searchResults => 'RISULTATI DELLA RICERCA';

  @override
  String searchResultsCount(Object query, Object count) {
    return '\"$query\" - $count risultato';
  }

  @override
  String searchResultsCountPlural(Object query, Object count) {
    return '\"$query\" - $count risultati';
  }

  @override
  String get myProjects => 'I miei progetti';

  @override
  String get exploreProjects => 'Esplora';

  @override
  String get drafts => 'Bozze';

  @override
  String get noDraftsTitle => 'Nessuna bozza';

  @override
  String get noDraftsSubtitle =>
      'I progetti salvati come bozza appariranno qui';

  @override
  String get continueDraft => 'Continua a modificare';

  @override
  String get noMyProjectsTitle => 'Nessun progetto';

  @override
  String get noMyProjectsSubtitle => 'Unisciti a un progetto o creane uno';

  @override
  String get filterByCategory => 'Filtra per categoria';

  @override
  String get category => 'Categoria';

  @override
  String projectCreatedBy(Object creator) {
    return 'Creato da: $creator';
  }

  @override
  String get projectInstitutions => 'Istituzioni';

  @override
  String get projectLoadError => 'Impossibile caricare il progetto';

  @override
  String get projectDeleteConfirmTitle => 'Eliminare il progetto?';

  @override
  String get projectDeleteConfirmMessage =>
      'Questa azione non può essere annullata.';

  @override
  String get projectDeleted => 'Progetto eliminato';

  @override
  String get projectDeleteError => 'Errore nell\'eliminazione del progetto';

  @override
  String get projectAvailableOffline => 'Progetto disponibile offline';

  @override
  String get projectOfflineDeleteTitle => 'Elimina dati offline';

  @override
  String get projectOfflineDeleteMessage =>
      'I dati e la mappa scaricata verranno eliminati. Le osservazioni in attesa di sincronizzazione non andranno perse.';

  @override
  String get projectUpdated => 'Progetto aggiornato con successo';

  @override
  String get projectCreated => 'Progetto creato con successo';

  @override
  String get projectUpdateError => 'Errore nell\'aggiornamento del progetto';

  @override
  String get projectCreateError => 'Errore nella creazione del progetto';

  @override
  String get editProjectTitle => 'Modifica Progetto';

  @override
  String get newProjectTitle => 'Nuovo Progetto';

  @override
  String get whatToEdit => 'Cosa vuoi modificare?';

  @override
  String get addCoverImage => 'Aggiungi immagine di copertina';

  @override
  String get projectDescriptionLabel => 'Descrizione *';

  @override
  String get projectDescriptionRequired => 'Inserisci una descrizione';

  @override
  String get globalProjectSubtitle => 'Il progetto è aperto a tutti';

  @override
  String get addCountry => 'Aggiungi paese';

  @override
  String get projectPasswordLabel => 'Password del progetto *';

  @override
  String get projectPasswordRequired =>
      'La password è obbligatoria per i progetti privati';

  @override
  String get offlineProjectsShown =>
      'Nessuna connessione — visualizzazione dei progetti salvati offline';

  @override
  String get organizationsTitle => 'Organizzazioni';

  @override
  String get organizationLoadError => 'Impossibile caricare l\'organizzazione';

  @override
  String get organizationDeleteConfirmTitle => 'Eliminare l\'organizzazione?';

  @override
  String get organizationDeleteConfirmMessage =>
      'Questa azione non può essere annullata.';

  @override
  String get organizationDeleted => 'Organizzazione eliminata';

  @override
  String get organizationDeleteError =>
      'Errore nell\'eliminazione dell\'organizzazione';

  @override
  String get organizationLeaveConfirmTitle => 'Lascia l\'organizzazione';

  @override
  String get organizationLeaveConfirmMessage =>
      'Sei sicuro di voler lasciare questa organizzazione?';

  @override
  String get organizationLeft => 'Hai lasciato l\'organizzazione';

  @override
  String get organizationLeaveError =>
      'Errore nell\'uscita dall\'organizzazione';

  @override
  String get organizationProjects => 'Progetti';

  @override
  String get organizationMembers => 'Membri';

  @override
  String get organizationRoleCreator => 'Creatore';

  @override
  String get organizationRoleAdministrator => 'Amministratore';

  @override
  String get organizationRoleMember => 'Membro';

  @override
  String get createOrganizationTitle => 'Crea organizzazione';

  @override
  String get editOrganizationTitle => 'Modifica organizzazione';

  @override
  String get organizationNameLabel => 'Nome dell\'organizzazione';

  @override
  String get organizationNameHint => 'Scrivi il nome dell\'organizzazione...';

  @override
  String get organizationNameRequired =>
      'Inserisci il nome dell\'organizzazione';

  @override
  String get organizationBiographyLabel => 'Biografia';

  @override
  String get organizationBiographyHint =>
      'Presenta la tua organizzazione nella biografia';

  @override
  String get organizationProfileImage => 'Immagine del profilo';

  @override
  String get organizationCoverImage => 'Immagine di copertina';

  @override
  String get organizationCreated => 'Organizzazione creata con successo';

  @override
  String get organizationUpdated => 'Organizzazione aggiornata con successo';

  @override
  String get organizationCreateError =>
      'Errore nella creazione dell\'organizzazione';

  @override
  String get organizationUpdateError =>
      'Errore nell\'aggiornamento dell\'organizzazione';

  @override
  String get adminAndInvitationsTitle => 'Amministratori e Inviti';

  @override
  String get administrators => 'Amministratori';

  @override
  String get inviteAsAdminInstruction =>
      'Invita altri utenti come amministratori del progetto';

  @override
  String get emailExampleHint => 'email@esempio.com';

  @override
  String get creator => 'Creatore';

  @override
  String get administrator => 'Amministratore';

  @override
  String get inviteMemberTitle => 'Invita membro';

  @override
  String get inviteMemberEmailLabel => 'Email';

  @override
  String get inviteMemberEmailHint => 'utente@esempio.com';

  @override
  String get inviteMemberRoleLabel => 'Ruolo';

  @override
  String get inviteMemberEmailInvalid => 'Inserisci un\'email valida';

  @override
  String get invitationSent => 'Invito inviato con successo';

  @override
  String get invitationSendError => 'Errore nell\'invio dell\'invito';

  @override
  String get invitationSendInstruction =>
      'Invita altri utenti nell\'organizzazione';

  @override
  String get invitationsSentLabel => 'Inviti inviati:';

  @override
  String get invitationsExpireInfo => 'Gli inviti scadono in 7 giorni';

  @override
  String get manageMembersTitle => 'Gestione Membri';

  @override
  String get currentManagement => 'Gestione attuale';

  @override
  String get pendingInvitations => 'Inviti in sospeso';

  @override
  String invitedBy(Object name) {
    return 'Invitato da $name';
  }

  @override
  String expires(Object date) {
    return 'Scade: $date';
  }

  @override
  String get statusPending => 'In sospeso';

  @override
  String get emailRequired => 'Inserisci un indirizzo email';

  @override
  String get emailValidRequired => 'Inserisci un indirizzo email valido';

  @override
  String get emailAlreadyInvited => 'Questa email è già stata invitata';

  @override
  String get mapTitle => 'Mappa';

  @override
  String get mapInteractive => 'Interactive map will appear here';

  @override
  String get mapNoObservations =>
      'Questo progetto non ha una mappa delle osservazioni';

  @override
  String get mapNoFieldForm =>
      'Il progetto non dispone di un modulo di campo configurato per registrare le osservazioni.';

  @override
  String get mapGettingLocation => 'Recupero posizione...';

  @override
  String get mapLocationServicesDisabled =>
      'I servizi di localizzazione sono disabilitati';

  @override
  String get mapLocationPermissionDenied =>
      'Autorizzazioni di localizzazione negate';

  @override
  String get mapLocationPermissionPermanentlyDenied =>
      'Le autorizzazioni di localizzazione sono negate definitivamente';

  @override
  String mapLocationError(Object error) {
    return 'Errore nel recupero della posizione: $error';
  }

  @override
  String get fuzzyPrivacyNote =>
      'Per motivi di privacy, viene mostrata l\'area approssimativa dell\'osservazione.';

  @override
  String get observationAdminValues => 'Valori di amministrazione';

  @override
  String offlinePendingBadge(Object count) {
    return '$count oss. in attesa di invio';
  }

  @override
  String get offlineModeBadge => 'Modalità offline';

  @override
  String observationTitle(Object id) {
    return 'Osservazione #$id';
  }

  @override
  String get observationDate => 'Data';

  @override
  String get observationCoordinates => 'Coordinate';

  @override
  String get observationUser => 'Utente';

  @override
  String get observationDescription => 'Descrizione';

  @override
  String get observationAdditionalData => 'Dati aggiuntivi';

  @override
  String observationImages(Object count) {
    return 'Immagini ($count)';
  }

  @override
  String get observationCenterOnMap => 'Centra sulla mappa';

  @override
  String get observationImageLoadError =>
      'Errore nel caricamento dell\'immagine';

  @override
  String get profileObservationDefault => 'Osservazione';

  @override
  String get addObservationTitle => 'Nuova osservazione';

  @override
  String get addObservationSubmit => 'Invia osservazione';

  @override
  String addObservationLocationError(Object error) {
    return 'Errore nel recupero della posizione: $error';
  }

  @override
  String get observationCreated => 'Osservazione creata con successo';

  @override
  String get observationCreateError =>
      'Errore nella creazione dell\'osservazione';

  @override
  String get offlineObservationSaved =>
      'Nessuna connessione — Osservazione salvata, verrà inviata al recupero del segnale';

  @override
  String get selectAtLeastOneOption => 'Seleziona almeno un\'opzione';

  @override
  String get fieldRequired => 'Campo obbligatorio';

  @override
  String fieldEnter(Object label) {
    return 'Inserisci $label';
  }

  @override
  String fieldSelect(Object label) {
    return 'Seleziona $label';
  }

  @override
  String get fieldSelectDate => 'Seleziona data';

  @override
  String get fieldAddImage => 'Aggiungi immagine';

  @override
  String get fieldScanCode => 'Scansiona un codice';

  @override
  String get imagePickerTitle => 'Seleziona immagine';

  @override
  String get imagePickerTakePhoto => 'Scatta foto';

  @override
  String get imagePickerChooseGallery => 'Scegli dalla galleria';

  @override
  String get profileEditTitle => 'Modifica Profilo';

  @override
  String get profileCoverImage => 'Immagine di copertina';

  @override
  String get profileCoverImageChange => 'Tocca per cambiare immagine';

  @override
  String get profileCoverImageAdd =>
      'Tocca per aggiungere immagine di copertina';

  @override
  String get profileFirstName => 'Nome';

  @override
  String get profileFirstNameRequired => 'Inserisci il tuo nome';

  @override
  String get profileLastName => 'Cognome';

  @override
  String get profileLastNameRequired => 'Inserisci il tuo cognome';

  @override
  String get profileBiography => 'Biografia';

  @override
  String get profileBiographyHint => 'Raccontaci di te...';

  @override
  String get profileCountry => 'Paese';

  @override
  String get profileCountrySearch => 'Cerca paese';

  @override
  String get profileCountrySearchHint => 'Inizia a scrivere...';

  @override
  String get profileCountrySelect => 'Seleziona il tuo paese';

  @override
  String get profilePublic => 'Profilo pubblico';

  @override
  String get profilePublicDescription =>
      'Consenti ad altri utenti di vedere il tuo profilo';

  @override
  String get profileSaveChanges => 'Salva Modifiche';

  @override
  String get profileUpdated => 'Profilo aggiornato con successo';

  @override
  String get profileUpdateError => 'Errore nell\'aggiornamento del profilo';

  @override
  String get settings => 'Impostazioni';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSystem => 'Lingua di sistema';

  @override
  String get appVersion => 'Versione';

  @override
  String get whatsNew => 'Novità';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeSystem => 'Automatico';

  @override
  String collaboratingOrganizations(Object count) {
    return '$count organizzazioni collaboratrici';
  }

  @override
  String myObservations(Object count) {
    return 'Le mie Osservazioni ($count)';
  }

  @override
  String myOrganizations(Object count) {
    return 'Le mie Organizzazioni ($count)';
  }

  @override
  String get timeAgoMoment => 'Poco fa';

  @override
  String timeAgoMinutes(Object minutes) {
    return '$minutes min fa';
  }

  @override
  String timeAgoHours(Object hours) {
    return '${hours}h fa';
  }

  @override
  String timeAgoDays(Object days) {
    return '${days}g fa';
  }

  @override
  String timeAgoWeeks(Object weeks) {
    return '$weeks sett fa';
  }

  @override
  String timeAgoMonths(Object months) {
    return '$months mese fa';
  }

  @override
  String timeAgoMonthsPlural(Object months) {
    return '$months mesi fa';
  }

  @override
  String timeAgoYears(Object years) {
    return '$years anno fa';
  }

  @override
  String timeAgoYearsPlural(Object years) {
    return '$years anni fa';
  }

  @override
  String get roleMember => 'Membro';

  @override
  String get roleAdministrator => 'Amministratore';

  @override
  String get leave => 'Lascia';

  @override
  String get leaveOrganization => 'Lascia l\'organizzazione';

  @override
  String get leaveOrganizationConfirm =>
      'Sei sicuro di voler lasciare questa organizzazione?';

  @override
  String get leftOrganization => 'Hai lasciato l\'organizzazione';

  @override
  String get leaveOrganizationError =>
      'Errore nell\'uscita dall\'organizzazione';

  @override
  String get inviteMember => 'Invita membro';

  @override
  String get sendInvitation => 'Invia invito';

  @override
  String get enterValidEmail => 'Inserisci un\'email valida';

  @override
  String get deleteOrganizationQuestion => 'Eliminare l\'organizzazione?';

  @override
  String get deleteOrganizationConfirm =>
      'Questa azione non può essere annullata.';

  @override
  String get deleteOrganizationError =>
      'Errore nell\'eliminazione dell\'organizzazione';

  @override
  String get errorLoadingOrganization =>
      'Impossibile caricare l\'organizzazione';

  @override
  String get errorLoadingProfile => 'Errore nel caricamento del profilo';

  @override
  String get gettingLocation => 'Recupero posizione...';

  @override
  String get locationServicesDisabled =>
      'I servizi di localizzazione sono disabilitati';

  @override
  String get locationPermissionDenied =>
      'Autorizzazione di localizzazione negata';

  @override
  String get locationPermissionDeniedPermanently =>
      'Le autorizzazioni di localizzazione sono negate definitivamente';

  @override
  String errorGettingLocation(Object error) {
    return 'Errore nel recupero della posizione: $error';
  }

  @override
  String get centerOnMap => 'Centra sulla mappa';

  @override
  String get selectImage => 'Seleziona immagine';

  @override
  String get takePhoto => 'Scatta foto';

  @override
  String get chooseFromGallery => 'Scegli dalla galleria';

  @override
  String get addImage => 'Aggiungi immagine';

  @override
  String get tapToChangeImage => 'Tocca per cambiare immagine';

  @override
  String get tapToAddCoverImage => 'Tocca per aggiungere immagine di copertina';

  @override
  String selectLowercase(Object label) {
    return 'Seleziona $label';
  }

  @override
  String get selectTopics => 'Seleziona Argomenti';

  @override
  String get privateProject => 'Progetto privato';

  @override
  String get privateProjectSubtitle => 'Richiede password per aderire';

  @override
  String get privateDatabase => 'Database privato';

  @override
  String get privateDatabaseSubtitle => 'I dati non possono essere scaricati';

  @override
  String get privateProjectsRequirePassword =>
      'I progetti privati richiedono una password';

  @override
  String get saveBasicInfo => 'Salva informazioni di base';

  @override
  String get saveBasicInfoSubtitle => 'Nome, descrizione, privacy, ecc.';

  @override
  String get editFormFields => 'Modifica campi del modulo';

  @override
  String get editFormFieldsSubtitle => 'Aggiungi, modifica o elimina campi';

  @override
  String projectHasObservations(Object count) {
    return '⚠️ Questo progetto ha $count osservazioni';
  }

  @override
  String get addOption => 'Aggiungi opzione';

  @override
  String get cannotDeleteFieldWithObservations =>
      'Impossibile eliminare un campo che ha osservazioni';

  @override
  String get noFieldTypesAvailable => 'Nessun tipo di campo disponibile';

  @override
  String get cannotChangeFieldTypeWithObservations =>
      'Impossibile cambiare il tipo di un campo che ha osservazioni';

  @override
  String get selectFieldType => 'Seleziona tipo di campo';

  @override
  String fieldMustHaveOptions(Object fieldName) {
    return 'Il campo \"$fieldName\" di tipo CHOICE deve avere almeno un\'opzione';
  }

  @override
  String get jsonToSend => 'JSON da inviare';

  @override
  String get noChanges => 'Nessuna modifica';

  @override
  String get noChangesDetected =>
      'Nessuna modifica rilevata nei campi del modulo.\\n\\nfield_form non verrà inviato al backend.';

  @override
  String get cannotChangeRequiredWithObservations =>
      'Impossibile modificare lo stato obbligatorio di un campo che ha osservazioni';

  @override
  String get newFieldsCannotBeRequiredWithObservations =>
      'I nuovi campi non possono essere obbligatori quando ci sono già osservazioni';

  @override
  String get enterEmail => 'Inserisci un indirizzo email';

  @override
  String get enterValidEmailFormat => 'Inserisci un indirizzo email valido';

  @override
  String get updateInstitutionsError =>
      'Errore nell\'aggiornamento delle istituzioni';

  @override
  String get institutionsUpdated => 'Istituzioni aggiornate con successo';

  @override
  String get confirmationMessageTitle => 'Messaggio di conferma';

  @override
  String get showPostMessageLabel => 'Mostra messaggio dopo l\'osservazione';

  @override
  String get insertLinkTitle => 'Inserisci collegamento';

  @override
  String get linkTextLabel => 'Testo del collegamento';

  @override
  String get linkUrlLabel => 'URL';

  @override
  String get editTab => 'Modifica';

  @override
  String get previewTab => 'Anteprima';

  @override
  String get messageHint => 'Scrivi il messaggio qui...';

  @override
  String get messageEmptyPreview =>
      'Nessun contenuto da visualizzare in anteprima';

  @override
  String get messageInfo =>
      'Questo messaggio apparirà all\'utente dopo aver aggiunto un\'osservazione';

  @override
  String get tooltipBold => 'Grassetto';

  @override
  String get tooltipItalic => 'Corsivo';

  @override
  String get tooltipLink => 'Collegamento';

  @override
  String get tooltipList => 'Elenco';

  @override
  String get addLanguageTitle => 'Aggiungi lingua';

  @override
  String get translationLanguageLabel => 'Lingua di traduzione';

  @override
  String get translationSelectLanguage => 'Seleziona una lingua';

  @override
  String get translationSelectLanguageHint =>
      'Seleziona una lingua per vedere i campi da tradurre';

  @override
  String get translationDescriptionLabel => 'Descrizione';

  @override
  String get translationPostMessageLabel => 'Messaggio post-osservazione';

  @override
  String translationOptionLabel(Object key) {
    return 'Opzione: \"$key\"';
  }

  @override
  String translationHint(Object lang) {
    return 'Traduzione in $lang...';
  }

  @override
  String get translationSectionProject => 'Progetto';

  @override
  String get translationNameLabel => 'Nome';

  @override
  String get translationSectionQuestions => 'Domande del modulo';

  @override
  String translationQuestionHeader(int number) {
    return 'Domanda $number';
  }

  @override
  String get translationQuestionTextLabel => 'Testo della domanda';

  @override
  String get translationHelpTextLabel => 'Testo di aiuto';

  @override
  String get translationSectionOptions => 'OPZIONI';

  @override
  String get skip => 'Salta';

  @override
  String get update => 'Aggiorna';

  @override
  String get create => 'Crea';

  @override
  String get projectNameLabel => 'Nome del progetto *';

  @override
  String get projectNameRequired => 'Inserisci un nome';

  @override
  String get searchHint => 'Cerca...';

  @override
  String get selectOrganizationsDialog => 'Seleziona Organizzazioni';

  @override
  String get topicsLabel => 'Argomenti';

  @override
  String get organizationsLabel => 'Organizzazioni';

  @override
  String get globalLabel => 'Globale';

  @override
  String get noTopicsAvailable => 'Nessun argomento disponibile';

  @override
  String get selectTopicsAction => 'Seleziona argomenti';

  @override
  String get noOrganizationsAvailable => 'Nessuna organizzazione disponibile';

  @override
  String get selectOrganizationsAction => 'Seleziona organizzazioni';

  @override
  String get fuzzyGeoposition => 'Geoposizione approssimativa';

  @override
  String get fuzzyGeopositionSubtitle =>
      'Le osservazioni vengono mostrate come aree approssimative, non come punti esatti';

  @override
  String get publicMap => 'Mappa pubblica';

  @override
  String get publicMapSubtitle =>
      'Abilita una pagina mappa pubblica accessibile senza accesso';

  @override
  String get projectPublished => 'Pubblicato';

  @override
  String get projectDraftSubtitle =>
      'Il progetto è in bozza. Necessita di almeno 10 osservazioni per essere pubblicato.';

  @override
  String projectDraftSubtitleWithCount(int count) {
    return 'Il progetto è in bozza. Necessita di almeno 10 osservazioni per essere pubblicato (attualmente ne ha $count).';
  }

  @override
  String get projectPublishedSubtitle =>
      'Il progetto è pubblicato e visibile a tutti.';

  @override
  String get projectEnded => 'Concluso';

  @override
  String get projectEndedSubtitle =>
      'Il progetto non accetta più nuove osservazioni';

  @override
  String get emailOnObservation => 'Email all\'osservazione';

  @override
  String get emailOnObservationSubtitle =>
      'Ricevi un\'email ogni volta che viene inviata un\'osservazione';

  @override
  String get coverImageRequired => 'L\'immagine di copertina è obbligatoria';

  @override
  String get organizationType => 'Tipo di organizzazione';

  @override
  String get continueLabel => 'Continua';

  @override
  String get optionLabelRequired => 'Testo *';

  @override
  String get optionLabelHint => 'Es: Preoccupazione minore';

  @override
  String get optionValueLabel => 'Valore (opzionale)';

  @override
  String get optionValueHint => 'Es: lc';

  @override
  String get optionsLabel => 'Opzioni';

  @override
  String get soonExpiry => 'A breve';

  @override
  String get userFallback => 'Utente';

  @override
  String get retry => 'Riprova';

  @override
  String get viewMap => 'Vedi mappa';

  @override
  String get adminBadge => 'Admin';

  @override
  String get badgeFinished => 'Terminato';

  @override
  String get badgePrivate => 'Privato';

  @override
  String get badgeFuzzy => 'Fuzzy';

  @override
  String get badgeGlobal => 'Globale';

  @override
  String get downloadCsv => 'Scarica CSV';

  @override
  String get projectObservationsShare => 'Osservazioni del progetto';

  @override
  String downloadErrorCode(Object code) {
    return 'Errore di download: $code';
  }

  @override
  String get csvDownloadError => 'Errore nel download del CSV';

  @override
  String get noFieldFormError => 'Questo progetto non ha un modulo di campo';

  @override
  String get offlineDataDeleted => 'Dati offline eliminati';

  @override
  String offlineDownloadError(Object error) {
    return 'Errore di download: $error';
  }

  @override
  String get removeOfflineTooltip => 'Rimuovi offline';

  @override
  String get makeOfflineTooltip => 'Rendi disponibile offline';

  @override
  String get deleteAccountError => 'Errore nell\'eliminazione dell\'account';

  @override
  String get myProfile => 'Il mio Profilo';

  @override
  String get profileObservations => 'Osservazioni';

  @override
  String get profileProjects => 'Progetti';

  @override
  String get profileOrganizationsLabel => 'Organizzazioni';

  @override
  String createdProjectsCount(Object count) {
    return 'Progetti Creati ($count)';
  }

  @override
  String participatedProjectsCount(Object count) {
    return 'Progetti a cui Partecipo ($count)';
  }

  @override
  String likedProjectsCount(Object count) {
    return 'Progetti che mi Piacciono ($count)';
  }

  @override
  String get additionalData => 'Dati aggiuntivi';

  @override
  String fieldLabelFallback(Object key) {
    return 'Campo $key';
  }

  @override
  String get boolYes => 'Sì';

  @override
  String get boolNo => 'No';

  @override
  String get other => 'Altro';

  @override
  String get specify => 'Specifica...';

  @override
  String get noOptionsDefined => 'Nessuna opzione definita';

  @override
  String get backendDown => 'Server non disponibile';

  @override
  String get noConnectionTitle => 'Nessuna connessione';

  @override
  String get backendDownMessage =>
      'Il server non risponde.\nPer favore contatta la Fondazione Ibercivis.';

  @override
  String get noConnectionMessage =>
      'Controlla la tua connessione internet\ne riprova.';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get roleLabel => 'Ruolo';

  @override
  String get inviteMemberHint => 'utente@esempio.com';

  @override
  String get membersLabel => 'Membri';

  @override
  String get projectsLabel => 'Progetti';

  @override
  String get observationsInZone => 'Osservazioni in questa zona';

  @override
  String get selectType => 'Seleziona tipo';

  @override
  String get more => 'Altro...';

  @override
  String get profileImageLabel => 'Immagine del profilo';

  @override
  String get coverImageLabel => 'Immagine di copertina';

  @override
  String get noName => 'Senza nome';

  @override
  String get fieldNameHint => 'Nome del campo';

  @override
  String get noObservationMap =>
      'Questo progetto non ha una mappa delle osservazioni';

  @override
  String get observationZone => 'Zona di osservazioni';

  @override
  String get helpTextHint => 'Testo di aiuto (opzionale)';

  @override
  String get noOptionsAdded => 'Nessuna opzione. Aggiungi almeno un opzione.';

  @override
  String get projectPasswordWrong => 'Password errata.';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get deleteAccountWeb => 'Elimina account';

  @override
  String get consentTitle => 'Termini e privacy';

  @override
  String get consentSubtitle =>
      'Per continuare, devi accettare i nostri Termini di utilizzo e l\'Informativa sulla privacy.';

  @override
  String get consentTermsLabel => 'Termini di utilizzo';

  @override
  String get consentAcceptButton => 'Accetta e continua';

  @override
  String get consentError => 'Errore nel salvataggio del consenso. Riprova.';

  @override
  String get registerTermsAccept =>
      'Accetto i Termini di utilizzo e l\'Informativa sulla privacy';

  @override
  String get registerTermsRequired =>
      'Devi accettare i termini per registrarti';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Esplora';

  @override
  String get navManage => 'Gestisci';

  @override
  String get homeHeroTitle =>
      'Scienza partecipata\nper un pianeta più sostenibile';

  @override
  String get homeHeroSubtitle =>
      'Scopri, partecipa e fai la differenza con le tue osservazioni.';

  @override
  String get homeSearchPlaceholder => 'Cerca progetti su Geonity';

  @override
  String get homeContinueTitle => 'Continua a partecipare';

  @override
  String get homeContinueSubtitle => 'Progetti a cui hai già partecipato';

  @override
  String get homeDiscoverTitle => 'Scopri progetti';

  @override
  String get homeDiscoverSubtitle =>
      'Esplora progetti di scienza partecipata e unisciti alla comunità';

  @override
  String get homeSeeAllProjects => 'Vedi tutti i progetti';

  @override
  String get homeEmptyContinue =>
      'Non hai ancora partecipato a un progetto. Esplora e scegli il primo!';

  @override
  String get homeExploreCta => 'Esplora progetti';

  @override
  String get exploreTitle => 'Esplora progetti';

  @override
  String get exploreSubtitle =>
      'Scopri progetti attivi di scienza partecipata e trova dove partecipare.';

  @override
  String get manageTitle => 'Gestisci i tuoi progetti';

  @override
  String get manageSubtitle =>
      'Crea, modifica e segui i tuoi progetti di scienza partecipata.';

  @override
  String get homeManageTitle => 'Gestisci i tuoi progetti';

  @override
  String get exploreProtected => 'Protetto';

  @override
  String get exploreClearFilters => 'Cancella filtri';

  @override
  String get loginWithGoogle => 'Accedi con Google';

  @override
  String get orgPageTitle => 'Organizzazioni';

  @override
  String get orgPageSubtitle =>
      'Scopri gli enti che promuovono progetti di scienza partecipata.';

  @override
  String get orgAllTitle => 'Tutte le organizzazioni';

  @override
  String get orgAllSubtitle =>
      'Esplora le organizzazioni che fanno parte di Geonity';

  @override
  String get projectLike => 'Mi piace questo progetto';

  @override
  String get projectUnlike => 'Rimuovi Mi piace';

  @override
  String get discoverProjectCta => 'Scopri il progetto';

  @override
  String get mySpace => 'Il mio spazio';

  @override
  String get spaceParticipation => 'Partecipazione';

  @override
  String get spaceManagement => 'Gestione';

  @override
  String get spaceMyObservations => 'Le mie osservazioni';

  @override
  String get spaceParticipating => 'Progetti a cui partecipo';

  @override
  String get spaceLiked => 'Progetti che mi piacciono';

  @override
  String get spaceSeeAll => 'Vedi tutti';

  @override
  String get spaceSeeAllObservations => 'Vedi tutte';

  @override
  String get spaceNoObservations => 'Non hai ancora effettuato osservazioni.';

  @override
  String get spaceNoParticipation =>
      'Non partecipi ancora a nessun progetto. Scopri quello che ti interessa.';

  @override
  String get spaceNoFavorites =>
      'Non hai ancora preferiti. Scegli i progetti che ti piacciono in Esplora.';

  @override
  String get spaceLoginTitle => 'La tua attività su Geonity';

  @override
  String get spaceLoginDescription =>
      'Accedi per vedere le tue osservazioni, partecipare e creare i tuoi progetti.';

  @override
  String get spaceCreateFirst => 'Crea il mio primo progetto';

  @override
  String get spaceCreated => 'Creati da me';

  @override
  String get spaceManaged => 'Gestiti';

  @override
  String get spaceLoadMore => 'Carica altre';

  @override
  String get spaceProjectTab => 'Progetti';

  @override
  String get homeParticipationHeading =>
      'Partecipa, osserva e contribuisci alla conoscenza scientifica';

  @override
  String get homeCollaboratedSubtitle => 'Progetti a cui hai già contribuito';

  @override
  String get homeAddObservation => 'Aggiungi osservazione';

  @override
  String get homeNoDiscoverProjects =>
      'Al momento non ci sono progetti attivi da scoprire.';

  @override
  String get homeParticipationUnavailable =>
      'Non è stato possibile caricare la tua attività. Puoi comunque scoprire progetti.';

  @override
  String homeObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osservazioni',
      one: '1 osservazione',
    );
    return '$_temp0';
  }

  @override
  String get exploreParticipated => 'Hai già partecipato';

  @override
  String exploreLikesCount(int count) {
    return '$count mi piace';
  }

  @override
  String get exploreRemoveFavorite => 'Rimuovi dai preferiti';

  @override
  String get exploreAddFavorite => 'Salva nei preferiti';

  @override
  String get exploreFavoriteError => 'Impossibile aggiornare il preferito.';

  @override
  String get exploreActive => 'Attivi';

  @override
  String get exploreAll => 'Tutti';

  @override
  String get exploreRecommended => 'Consigliati';

  @override
  String get exploreRelevance => 'Rilevanza';

  @override
  String get exploreNewest => 'Più recenti';

  @override
  String get exploreOldest => 'Meno recenti';

  @override
  String get exploreMostObservations => 'Più osservazioni';

  @override
  String get exploreNameOrder => 'Nome A–Z';

  @override
  String get exploreWhere => 'Dove partecipare';

  @override
  String get exploreAnywhere => 'Ovunque';

  @override
  String get exploreGlobalProjects => 'Progetti globali';

  @override
  String get exploreSpecificCountry => 'Un paese specifico';

  @override
  String get exploreIncludeGlobal => 'Includi anche progetti globali';

  @override
  String get exploreApply => 'Applica';

  @override
  String get exploreFilters => 'Filtri';

  @override
  String get exploreStatus => 'Stato';

  @override
  String get exploreSort => 'Ordina';

  @override
  String get exploreSearchHint => 'Cerca progetti, temi, organizzazioni...';

  @override
  String get exploreIncompleteCatalog =>
      'Il server ha restituito parte del catalogo. Ricerca e filtri globali richiedono il catalogo completo. Puoi caricare altri progetti.';

  @override
  String get exploreDiscover => 'Scopri progetti';

  @override
  String get exploreForDiscovery => 'Potrebbe interessarti';

  @override
  String get exploreNew => 'Nuovi';

  @override
  String get exploreNoDiscovery =>
      'Nessun progetto disponibile in questa selezione.';

  @override
  String get exploreAllProjects => 'Tutti i progetti';

  @override
  String get exploreCatalogSubtitle => 'Trova un progetto a cui partecipare';

  @override
  String exploreResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati',
      one: '1 risultato',
    );
    return '$_temp0';
  }

  @override
  String exploreLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count progetti caricati',
      one: '1 progetto caricato',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResults =>
      'Nessun progetto corrispondente. Prova un’altra ricerca o cambia i filtri.';

  @override
  String get exploreLoading => 'Caricamento...';

  @override
  String get exploreThemes => 'Tematiche';

  @override
  String get exploreSearchCompact => 'Cerca progetti, temi...';

  @override
  String get spaceParticipatedSummary => 'Progetti a cui partecipo';

  @override
  String spaceSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count progetti salvati',
      one: '1 progetto salvato',
    );
    return '$_temp0';
  }

  @override
  String get spaceNewProject => 'Nuovo progetto';

  @override
  String get spaceSearchManaged => 'Cerca nei miei progetti...';

  @override
  String get spacePublished => 'Pubblicato';

  @override
  String get spaceNoManagedMatches =>
      'Nessun progetto corrisponde alla ricerca.';

  @override
  String spaceProjectReference(int id) {
    return 'Progetto $id';
  }

  @override
  String get spaceNoObservationDate => 'Data non disponibile';

  @override
  String get projectStatusActive => 'Attivo';

  @override
  String get projectOptions => 'Opzioni del progetto';

  @override
  String get projectReadMore => 'Mostra di più';

  @override
  String get projectReadLess => 'Mostra di meno';

  @override
  String get projectOrganizations => 'Organizzazione responsabile';

  @override
  String get projectAllOrganizations => 'Tutte le organizzazioni';

  @override
  String get projectMapTitle => 'Partecipa dalla mappa del progetto';

  @override
  String get projectMapDescription =>
      'Consulta le osservazioni e aggiungi un nuovo contributo.';

  @override
  String get projectMapButton => 'Vedi la mappa e partecipa';

  @override
  String get projectClosedTitle => 'Progetto concluso';

  @override
  String get projectClosedDescription =>
      'Questo progetto non accetta più nuove osservazioni. Puoi continuare a consultare i contributi già raccolti.';

  @override
  String get projectClosedButton => 'Consulta le osservazioni';

  @override
  String get projectOfflineDownload => 'Scarica per l\'uso offline';

  @override
  String get projectEditAction => 'Modifica progetto';

  @override
  String get projectInviteAction => 'Invita amministratori';

  @override
  String get projectDataDownload => 'Scarica i dati del progetto';

  @override
  String projectDeleteNamed(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String get projectDeleteConsequences =>
      'Questa azione non può essere annullata. Il progetto e le sue osservazioni verranno eliminati.';

  @override
  String get projectPrivateAccessDescription =>
      'Inserisci la password del progetto per accedere alla mappa e partecipare.';

  @override
  String get projectCachedStatus => 'Salvato offline';

  @override
  String get projectCachedDescription =>
      'Connettiti per verificare lo stato e i permessi attuali del progetto.';

  @override
  String get projectDraftDescription =>
      'Questo progetto è una bozza e non è ancora aperto alla partecipazione.';

  @override
  String get projectShareAction => 'Condividi progetto';

  @override
  String get projectDeleteAction => 'Elimina progetto';

  @override
  String get editorStart => 'Creiamo il tuo progetto';

  @override
  String get editorIntro =>
      'Inizia con un nome. Poi completa le informazioni, configura il modulo e pubblica quando è pronto.';

  @override
  String get editorStepName => 'Dai un nome al progetto';

  @override
  String get editorStepConfigure => 'Completa la configurazione';

  @override
  String get editorStepPublish => 'Controlla e pubblica';

  @override
  String get editorDraftNotice =>
      'Il progetto nasce come bozza. Non sarà visibile pubblicamente.';

  @override
  String get editorCreate => 'Crea bozza e continua';

  @override
  String get editorLocalNotice =>
      'Questa bozza è salvata solo su questo dispositivo. La sincronizzazione delle nuove bozze richiede un aggiornamento del server per limitare l’accesso a te e ai tuoi amministratori.';

  @override
  String get editorResume => 'Continua una bozza locale';

  @override
  String get editorLocal => 'Salvato sul dispositivo';

  @override
  String get editorSaving => 'Salvataggio…';

  @override
  String get editorChanged => 'Modifiche da salvare';

  @override
  String get editorSynced => 'Sincronizzato con Geonity';

  @override
  String get editorError =>
      'Salvataggio non riuscito. Le modifiche restano disponibili per riprovare.';

  @override
  String get editorInfo => 'Informazioni del progetto';

  @override
  String get editorInfoHint => 'Nome, descrizione, copertina e temi';

  @override
  String get editorForm => 'Modulo di osservazione';

  @override
  String get editorFormHint => 'Domande e tipi di risposta';

  @override
  String get editorSettings => 'Configurazione';

  @override
  String get editorSettingsHint => 'Privacy, partecipazione e conferma';

  @override
  String get editorMap => 'Mappa del progetto';

  @override
  String get editorMapHint => 'Vista della mappa e impostazioni di base';

  @override
  String get editorLanguages => 'Lingue e traduzioni';

  @override
  String get editorReview => 'Controlla e pubblica';

  @override
  String get editorReviewHint =>
      'Controlla i requisiti di pubblicazione. Apri le sezioni per completarle.';

  @override
  String get editorReady => 'Completato';

  @override
  String get editorMissing => 'Da completare: apri questa sezione';

  @override
  String get editorPublish => 'Pubblica progetto';

  @override
  String get editorPublishQuestion => 'Pubblicare il progetto?';

  @override
  String get editorKeepEditing => 'Continua a modificare';

  @override
  String get editorBackendPublish =>
      'La pubblicazione sicura richiede un aggiornamento del server: servono ancora più di dieci osservazioni e i dati di prova non sono separati. La bozza viene conservata; questa schermata non pubblica né elimina osservazioni.';

  @override
  String get editorConsequences =>
      'La pubblicazione eliminerà solo le osservazioni di prova e bloccherà la struttura del modulo.';

  @override
  String get editorTest => 'Prova progetto';

  @override
  String get editorTestingBlocked =>
      'Le prove con osservazioni richiedono isolamento dei dati e permessi sul server. Non sono ancora disponibili. Puoi configurare la bozza e consultarne la mappa senza aggiungere dati di prova.';

  @override
  String get editorStructureLocked =>
      'Il modulo è protetto perché il progetto è già stato pubblicato. Puoi consultare le domande senza modificarne la struttura.';

  @override
  String get editorLegacyObservations =>
      'Questa bozza contiene osservazioni del sistema precedente. Il modulo resta invariato finché il server non distinguerà dati reali e di prova.';

  @override
  String get editorAddQuestion => 'Aggiungi domanda';

  @override
  String get editorEditQuestion => 'Modifica domanda';

  @override
  String get editorQuestion => 'Domanda';

  @override
  String get editorHelp => 'Aiuto (facoltativo)';

  @override
  String get editorRequired => 'Domanda obbligatoria';

  @override
  String get editorOptional => 'Facoltativa';

  @override
  String get editorMandatory => 'Obbligatoria';

  @override
  String get editorText => 'Testo';

  @override
  String get editorNumber => 'Numero';

  @override
  String get editorDate => 'Data';

  @override
  String get editorImage => 'Immagine';

  @override
  String get editorAudio => 'Audio';

  @override
  String get editorSingle => 'Scelta singola';

  @override
  String get editorMultiple => 'Scelta multipla';

  @override
  String get editorQr => 'QR / Codice a barre';

  @override
  String get editorQuestionInvalid =>
      'Scrivi una domanda. Le scelte richiedono opzioni con testo e valori univoci.';

  @override
  String get editorReorder =>
      'Tieni premuta una domanda per spostarla, oppure usa il menu.';

  @override
  String get editorDuplicate => 'Duplica';

  @override
  String get editorMoveUp => 'Sposta su';

  @override
  String get editorMoveDown => 'Sposta giù';

  @override
  String get editorOptions => 'Opzioni di risposta';

  @override
  String get editorAddOption => 'Aggiungi opzione';

  @override
  String get editorOptionValue => 'Valore salvato';

  @override
  String get editorOptionLabel => 'Testo opzione';

  @override
  String get editorAllowOther => 'Consenti altra risposta';

  @override
  String get editorAdvanced => 'Impostazioni avanzate';

  @override
  String get editorMapDesktop =>
      'Le rappresentazioni scientifiche si possono preparare come bozze locali sul web. Non vengono ancora pubblicate sul server né visualizzate nell’app.';

  @override
  String get editorDefaultMap =>
      'Mappa generale predefinita. Non serve una visualizzazione avanzata per pubblicare.';

  @override
  String get editorViewMap => 'Consulta mappa';

  @override
  String get editorMapPending =>
      'La mappa sarà disponibile quando la bozza sarà sincronizzata con Geonity.';

  @override
  String get editorTranslationsHint =>
      'Per pubblicare basta una lingua. Gestisci le traduzioni avanzate sul sito da computer; l’editor le conserva senza completare né attivare quelle in sospeso.';

  @override
  String get editorPrimaryLanguage => 'Lingua principale della bozza locale';

  @override
  String get editorRawUnavailable =>
      'Il server restituisce il testo tradotto, non tutte le lingue originali. Viene conservato senza sovrascriverlo per proteggere le traduzioni.';

  @override
  String get editorConflict =>
      'Geonity contiene una versione più recente. Le modifiche locali restano disponibili: confronta entrambe le versioni prima di continuare.';

  @override
  String get editorNoPermission =>
      'Non è stato possibile verificare i permessi. Nessuna modifica sarà inviata al progetto.';

  @override
  String get editorCoverRemoveBlocked =>
      'Il server consente di sostituire la copertina, ma non di eliminare quella salvata.';

  @override
  String get editorOrgRemoveBlocked =>
      'Il server non consente ancora di rimuovere l’ultima organizzazione. Puoi sostituirla con un’altra accessibile.';

  @override
  String get editorDescription => 'Descrizione';

  @override
  String get editorEditDescription => 'Modifica descrizione';

  @override
  String get editorSaveExit => 'Salva ed esci';

  @override
  String get editorNameInvalid => 'Inserisci un nome da 1 a 200 caratteri.';

  @override
  String get editorLocalOnly => 'Bozza locale';

  @override
  String get editorUnknownTranslations =>
      'Questa API non fornisce l’elenco completo delle traduzioni.';

  @override
  String get editorPasswordPending =>
      'La password non è salvata sul dispositivo. Inseriscila di nuovo prima di sincronizzare.';

  @override
  String get editorReload => 'Ricarica e conserva una copia locale';

  @override
  String get editorReloadHint =>
      'Le modifiche in sospeso saranno conservate in un’altra bozza locale. Si aprirà poi la versione attuale di Geonity. Il progetto sul server non verrà modificato.';

  @override
  String get uxCreatedProjects => 'Progetti creati';

  @override
  String get uxSpaceHint => 'Consulta e gestisci osservazioni e progetti';

  @override
  String get uxAccount => 'Account';

  @override
  String get uxAccountSettings => 'Impostazioni account';

  @override
  String get uxAccountHint => 'Accesso, lingua, aspetto e privacy';

  @override
  String get uxCommunity => 'Comunità';

  @override
  String get uxCommunityHint => 'Unisciti alla comunità Geonity';

  @override
  String get uxBaseMap => 'Mappa di base';

  @override
  String get uxBaseMapLocal =>
      'La mappa di base viene salvata solo su questo dispositivo e non configura le rappresentazioni scientifiche.';

  @override
  String get uxSatellite => 'Satellite';

  @override
  String get uxStreetMap => 'Mappa';

  @override
  String get uxDraft => 'Bozza';

  @override
  String get uxLocalDetails => 'Informazioni su sincronizzazione e prove';

  @override
  String get uxTestingUnavailable => 'Prove non ancora disponibili';

  @override
  String get uxChangeCover => 'Cambia immagine';

  @override
  String get uxRemoveCover => 'Elimina immagine';

  @override
  String get uxRemoveCoverQuestion => 'Eliminare questa copertina dalla bozza?';

  @override
  String get uxCoverError =>
      'Impossibile leggere l’immagine. Il file potrebbe essere incompleto o non supportato. Selezionala di nuovo per salvare una copertina valida.';

  @override
  String get uxSelectTopics => 'Seleziona temi';

  @override
  String get uxPrivacyParticipation => 'Privacy e partecipazione';

  @override
  String get uxGlobalHint => 'Partecipazione da qualsiasi paese';

  @override
  String get uxDefaultConfirmation =>
      'Messaggio predefinito · Personalizzazione facoltativa';

  @override
  String get uxPublicMapHint =>
      'Consulta la mappa secondo i permessi del progetto';

  @override
  String get uxSelectedOrganizations => 'Organizzazioni selezionate';

  @override
  String get uxAddOrganization => 'Aggiungi organizzazione';

  @override
  String get uxOrganizationHint =>
      'Associa le organizzazioni che sostengono il progetto. Questa sezione è facoltativa.';

  @override
  String get uxOrganizationSearch => 'Cerca nelle mie organizzazioni…';

  @override
  String get uxOrganizationEmpty =>
      'Nessuna organizzazione disponibile con i permessi attuali. Puoi continuare senza. La gestione avanzata è sul sito web.';

  @override
  String get uxMissingCover => 'Aggiungi un’immagine di copertina.';

  @override
  String get uxMissingDescription => 'La descrizione è vuota.';

  @override
  String get uxMissingTopics => 'Seleziona almeno un tema.';

  @override
  String get uxMissingQuestion => 'Aggiungi almeno una domanda valida.';

  @override
  String get uxQuestionText => 'Manca il testo della domanda.';

  @override
  String get uxQuestionOptions =>
      'Configura opzioni con testo e valori univoci non vuoti.';

  @override
  String get uxCountryMissing => 'Seleziona almeno un paese o attiva Globale.';

  @override
  String get uxPasswordMissing =>
      'Inserisci la password per salvare le impostazioni private.';

  @override
  String get uxServerDependencies => 'Dipendenza dal server';

  @override
  String get uxDefaultMapReady =>
      'Mappa predefinita · Impostazioni avanzate facoltative';

  @override
  String get uxCoverPickerBusy => 'Preparazione immagine…';

  @override
  String get uxDiscardCoverChange =>
      'L’immagine selezionata sarà scartata e la copertina sul server sarà mantenuta.';

  @override
  String get uxPrivateDataHint => 'Impedisce il download pubblico dei dati';

  @override
  String get uxCustomConfirmation => 'Messaggio personalizzato';

  @override
  String get uxObservationCountUnavailable => 'Osservazioni non disponibili';

  @override
  String get editorDeleteLocalDraft => 'Elimina bozza locale';

  @override
  String editorDeleteLocalDraftHint(String name) {
    return '«$name» verrà eliminata da questo dispositivo. Questa azione non può essere annullata. Progetti e osservazioni sul server non sono interessati.';
  }

  @override
  String get editorCopyProjectLink => 'Copia link';

  @override
  String get editorLinkCopied => 'Link copiato';

  @override
  String get editorManageAdmins => 'Amministratori';

  @override
  String get editorShareLocalUnavailable =>
      'Condivisione non disponibile: questa bozza è solo sul tuo dispositivo.';

  @override
  String get editorShareProjectLink => 'Condividi link';

  @override
  String get editorServerDraft => 'Bozza · Sul server';

  @override
  String get observationLocationManual => 'Posizione manuale';

  @override
  String get observationGpsSearching => 'Ricerca GPS…';

  @override
  String get observationGpsStale => 'Posizione non aggiornata';

  @override
  String get observationGpsUnavailable => 'GPS non disponibile';

  @override
  String get observationGpsUnknown => 'Precisione GPS non disponibile';

  @override
  String observationGpsAccuracy(int meters) {
    return 'Precisione GPS: ±$meters m';
  }

  @override
  String get observationGpsGood => 'Buona';

  @override
  String get observationGpsFair => 'Moderata';

  @override
  String get observationGpsLow => 'Bassa';

  @override
  String get observationGpsDisclaimer =>
      'La precisione è una stima del dispositivo, non una garanzia della posizione esatta.';

  @override
  String get observationAdjustLocation => 'Regola posizione';

  @override
  String get observationRecenter => 'Usa la mia posizione GPS';

  @override
  String get observationMapStyle => 'Cambia mappa di base';

  @override
  String get observationAdjustHint =>
      'Tocca la mappa per scegliere un punto. Usa il pulsante GPS per tornare alla posizione attuale.';

  @override
  String get observationUseLocation => 'Usa questa posizione';

  @override
  String get observationExpandMap => 'Espandi e regola posizione';

  @override
  String get observationManualHint =>
      'Punto scelto manualmente. Il GPS non sposterà questa posizione.';

  @override
  String get observationGpsLive =>
      'La tua posizione può variare mentre il segnale GPS si stabilizza. Attendi una precisione adeguata e, quando sei soddisfatto, apri la mappa e tocca “Usa questa posizione” per fissare il punto.';

  @override
  String get observationLocationReview =>
      'Controlla il punto prima di inviare. Espandi la mappa per regolarlo.';

  @override
  String get observationReplaceImage => 'Sostituisci immagine';

  @override
  String get splashStartupError =>
      'Impossibile completare l’avvio. Puoi riprovare senza eliminare i tuoi dati.';

  @override
  String get observationLocationConfirmed => 'Posizione confermata';

  @override
  String get observationLocationManualConfirmed =>
      'Posizione selezionata manualmente';

  @override
  String observationConfirmedAccuracy(int meters) {
    return 'Posizione confermata · Precisione stimata ±$meters m';
  }

  @override
  String get observationConfirmedHint =>
      'Posizione confermata. Il punto rimarrà fisso finché non deciderai di cambiarlo.';

  @override
  String get observationConfirmationHint =>
      'La conferma fissa il punto anche se il GPS cambia. Tocca la mappa o recupera la posizione attuale.';

  @override
  String get orgMineTitle => 'Le mie organizzazioni';

  @override
  String get orgAllShort => 'Tutte';

  @override
  String get orgSearchHint => 'Cerca organizzazioni…';

  @override
  String get orgTypesAll => 'Tutti i tipi';

  @override
  String get orgNoResults => 'Nessuna organizzazione corrisponde ai filtri.';

  @override
  String get orgDescriptionRequired => 'Inserisci una descrizione.';

  @override
  String get orgTypeRequired => 'Seleziona almeno un tipo valido.';

  @override
  String get orgCountriesRequired => 'Seleziona almeno un paese.';

  @override
  String get orgContactName => 'Nome del contatto';

  @override
  String get orgPrivateContactUnavailable =>
      'Questo dato non sarà salvato finché non sarà disponibile una protezione privata.';

  @override
  String get orgContactPublic => 'Sarà mostrato nel profilo pubblico.';

  @override
  String get orgGlobalHelp =>
      'Attivo: paesi facoltativi. Disattivo: seleziona almeno un paese.';

  @override
  String get orgInvalidUrl => 'Inserisci un URL valido con https:// o http://.';

  @override
  String get orgInvalidEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get orgImageDiscard => 'Scarta immagine selezionata';

  @override
  String get orgTypesUnavailable => 'I tipi non sono stati caricati. Riprova';

  @override
  String orgMemberCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Membri',
      one: 'Membro',
    );
    return '$_temp0';
  }

  @override
  String get orgContactTitle => 'Contatti';

  @override
  String get orgWebsiteLabel => 'Sito web';

  @override
  String get orgEmailLabel => 'Email';

  @override
  String get orgProjectsEmpty =>
      'Questa organizzazione non ha ancora progetti associati.';

  @override
  String homePersonalObservationCount(int count) {
    return 'Le tue osservazioni: $count';
  }

  @override
  String get onboardingTitle1 => 'La scienza partecipata inizia con te';

  @override
  String get onboardingTitle2 => 'Esplora i progetti';

  @override
  String get onboardingTitle3 => 'Registra le tue osservazioni';

  @override
  String get onboardingTitle4 => 'Crea i tuoi progetti';

  @override
  String get onboardingBody1 =>
      'Scopri come contribuire alla conoscenza scientifica da qualsiasi luogo.';

  @override
  String get onboardingBody2 =>
      'Trova iniziative di scienza partecipata, scopri cosa studiano e scegli dove partecipare.';

  @override
  String get onboardingBody3 =>
      'Condividi fotografie, dati e posizioni con semplici moduli creati per ogni progetto.';

  @override
  String get onboardingBody4 =>
      'Progetta moduli, invita a partecipare e raccogli osservazioni per le tue ricerche.';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingNext => 'Avanti';

  @override
  String get onboardingStart => 'Inizia a esplorare';

  @override
  String onboardingStep(int step) {
    return 'Passaggio $step di 4';
  }

  @override
  String get onboardingSaveError => 'Impossibile salvare. Riprova.';

  @override
  String get onboardingReadError =>
      'Impossibile caricare le preferenze di benvenuto. Riprova.';

  @override
  String get homeGuideTitle => 'Cosa puoi fare in Geonity';

  @override
  String get homeGuideHide => 'Nascondi';

  @override
  String get homeGuideExplore => 'Esplora';

  @override
  String get homeGuideExploreBody => 'Scopri progetti di scienza partecipata.';

  @override
  String get homeGuideParticipate => 'Partecipa';

  @override
  String get homeGuideParticipateBody =>
      'Condividi le tue osservazioni e contribuisci alla ricerca.';

  @override
  String get homeGuideCreate => 'Crea progetti';

  @override
  String get homeGuideCreateBody =>
      'Progetta le tue iniziative e raccogli osservazioni.';

  @override
  String get homeGuideSaveError =>
      'La guida è nascosta, ma non è stato possibile salvare la scelta.';
}
