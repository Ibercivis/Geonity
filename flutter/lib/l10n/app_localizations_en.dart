// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get telegramCommunity => 'Telegram community';

  @override
  String get telegramCommunityError =>
      'Could not open Telegram. Please try again.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get finish => 'Finish';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get send => 'Send';

  @override
  String get invite => 'Invite';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get next => 'Next';

  @override
  String get insert => 'Insert';

  @override
  String get qrScannerTitle => 'Scan code';

  @override
  String get qrScannerCodeDetected => 'Code detected';

  @override
  String get qrScannerConfirmCode => 'Is this the correct code?';

  @override
  String get qrScannerInstructions => 'Point to QR code or barcode';

  @override
  String get appTitle => 'Geonity';

  @override
  String get appSubtitle => 'Geolocated observations';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailHint => 'your@email.com';

  @override
  String get loginEmailRequired => 'Enter your email';

  @override
  String get loginUsernameLabel => 'Username/Email';

  @override
  String get loginUsernameHint => 'username or email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginErrorMessage => 'Login error. Check your credentials.';

  @override
  String get loginUsernameRequired => 'Please enter your username or email';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String get loginPasswordMinLength => 'Password must be at least 6 characters';

  @override
  String get loginNoAccount => 'Don\'t have an account? ';

  @override
  String get loginRegister => 'Sign up';

  @override
  String get loginForgotPassword => 'Forgot your password?';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordDescription =>
      'Enter your email and we\'ll send you a link to set a new password.';

  @override
  String get forgotPasswordEmailLabel => 'Email';

  @override
  String get forgotPasswordSubmit => 'Send link';

  @override
  String get forgotPasswordSuccess =>
      'If that address exists in Geonity, we\'ve sent an email with instructions. Check your inbox and spam folder.';

  @override
  String get forgotPasswordError =>
      'We couldn\'t send the link. Please try again.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerEmailHint => 'your@email.com';

  @override
  String get registerEmailInvalid => 'Invalid email';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerPasswordRequired => 'Enter a password';

  @override
  String get registerPasswordMinLength => 'Minimum 8 characters';

  @override
  String get registerPasswordRepeatLabel => 'Repeat password';

  @override
  String get registerPasswordRepeatRequired => 'Repeat your password';

  @override
  String get registerPasswordMismatch => 'Passwords do not match';

  @override
  String get registerCheckEmail => 'Check your email to confirm your account';

  @override
  String get registerCreateAccount => 'Create account';

  @override
  String get registerAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get registerSignIn => 'Sign in';

  @override
  String get navProjects => 'Projects';

  @override
  String get navOrganizations => 'Organizations';

  @override
  String get navProfile => 'Profile';

  @override
  String get createNewTitle => 'Create new';

  @override
  String get createNewProject => 'New Project';

  @override
  String get createNewOrganization => 'New Organization';

  @override
  String get logout => 'Logout';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountMessage =>
      'This action is irreversible. Your account will be permanently deleted.';

  @override
  String get deleteAccountKeepObservations => 'Keep my observations';

  @override
  String get deleteAccountObservationsWarning =>
      'If you disable this option, all your observations will be deleted.';

  @override
  String get invitationsTitle => 'Invitations';

  @override
  String invitationsCount(Object count) {
    return 'Invitations ($count)';
  }

  @override
  String get invitationsEmpty => 'You have no pending invitations';

  @override
  String get invitationAccepted => 'Invitation accepted!';

  @override
  String get invitationRejected => 'Invitation rejected';

  @override
  String get invitationToProject => 'project';

  @override
  String get invitationToOrganization => 'institution';

  @override
  String get searchProjects => 'Search projects';

  @override
  String get searchResults => 'SEARCH RESULTS';

  @override
  String searchResultsCount(Object query, Object count) {
    return '\"$query\" - $count result';
  }

  @override
  String searchResultsCountPlural(Object query, Object count) {
    return '\"$query\" - $count results';
  }

  @override
  String get myProjects => 'My projects';

  @override
  String get exploreProjects => 'Explore';

  @override
  String get drafts => 'Drafts';

  @override
  String get noDraftsTitle => 'No drafts';

  @override
  String get noDraftsSubtitle => 'Projects you save as drafts will appear here';

  @override
  String get continueDraft => 'Continue editing';

  @override
  String get noMyProjectsTitle => 'No projects';

  @override
  String get noMyProjectsSubtitle => 'Join a project or create your own';

  @override
  String get filterByCategory => 'Filter by category';

  @override
  String get category => 'Category';

  @override
  String projectCreatedBy(Object creator) {
    return 'Created by: $creator';
  }

  @override
  String get projectInstitutions => 'Institutions';

  @override
  String get projectLoadError => 'Could not load project';

  @override
  String get projectDeleteConfirmTitle => 'Delete project?';

  @override
  String get projectDeleteConfirmMessage => 'This action cannot be undone.';

  @override
  String get projectDeleted => 'Project deleted';

  @override
  String get projectDeleteError => 'Error deleting project';

  @override
  String get projectAvailableOffline => 'Project available offline';

  @override
  String get projectOfflineDeleteTitle => 'Delete offline data';

  @override
  String get projectOfflineDeleteMessage =>
      'Downloaded data and map will be deleted. Pending observations will not be lost.';

  @override
  String get projectUpdated => 'Project updated successfully';

  @override
  String get projectCreated => 'Project created successfully';

  @override
  String get projectUpdateError => 'Error updating project';

  @override
  String get projectCreateError => 'Error creating project';

  @override
  String get editProjectTitle => 'Edit Project';

  @override
  String get newProjectTitle => 'New Project';

  @override
  String get whatToEdit => 'What do you want to edit?';

  @override
  String get addCoverImage => 'Add cover image';

  @override
  String get projectDescriptionLabel => 'Description *';

  @override
  String get projectDescriptionRequired => 'Please enter a description';

  @override
  String get globalProjectSubtitle => 'The project is open to everyone';

  @override
  String get addCountry => 'Add country';

  @override
  String get projectPasswordLabel => 'Project password *';

  @override
  String get projectPasswordRequired =>
      'Password is required for private projects';

  @override
  String get offlineProjectsShown => 'No connection — showing offline projects';

  @override
  String get organizationsTitle => 'Organizations';

  @override
  String get organizationLoadError => 'Could not load organization';

  @override
  String get organizationDeleteConfirmTitle => 'Delete organization?';

  @override
  String get organizationDeleteConfirmMessage =>
      'This action cannot be undone.';

  @override
  String get organizationDeleted => 'Organization deleted';

  @override
  String get organizationDeleteError => 'Error deleting organization';

  @override
  String get organizationLeaveConfirmTitle => 'Leave organization';

  @override
  String get organizationLeaveConfirmMessage =>
      'Are you sure you want to leave this organization?';

  @override
  String get organizationLeft => 'You have left the organization';

  @override
  String get organizationLeaveError => 'Error leaving organization';

  @override
  String get organizationProjects => 'Projects';

  @override
  String get organizationMembers => 'Members';

  @override
  String get organizationRoleCreator => 'Creator';

  @override
  String get organizationRoleAdministrator => 'Administrator';

  @override
  String get organizationRoleMember => 'Member';

  @override
  String get createOrganizationTitle => 'Create organization';

  @override
  String get editOrganizationTitle => 'Edit organization';

  @override
  String get organizationNameLabel => 'Organization name';

  @override
  String get organizationNameHint => 'Enter organization name...';

  @override
  String get organizationNameRequired => 'Please enter organization name';

  @override
  String get organizationBiographyLabel => 'Biography';

  @override
  String get organizationBiographyHint =>
      'Present your organization in the biography';

  @override
  String get organizationProfileImage => 'Profile image';

  @override
  String get organizationCoverImage => 'Cover image';

  @override
  String get organizationCreated => 'Organization created successfully';

  @override
  String get organizationUpdated => 'Organization updated successfully';

  @override
  String get organizationCreateError => 'Error creating organization';

  @override
  String get organizationUpdateError => 'Error updating organization';

  @override
  String get adminAndInvitationsTitle => 'Administrators and Invitations';

  @override
  String get administrators => 'Administrators';

  @override
  String get inviteAsAdminInstruction =>
      'Invite other users as project administrators';

  @override
  String get emailExampleHint => 'email@example.com';

  @override
  String get creator => 'Creator';

  @override
  String get administrator => 'Administrator';

  @override
  String get inviteMemberTitle => 'Invite member';

  @override
  String get inviteMemberEmailLabel => 'Email';

  @override
  String get inviteMemberEmailHint => 'user@example.com';

  @override
  String get inviteMemberRoleLabel => 'Role';

  @override
  String get inviteMemberEmailInvalid => 'Please enter a valid email';

  @override
  String get invitationSent => 'Invitation sent successfully';

  @override
  String get invitationSendError => 'Error sending invitation';

  @override
  String get invitationSendInstruction =>
      'Invite other users to the organization';

  @override
  String get invitationsSentLabel => 'Sent invitations:';

  @override
  String get invitationsExpireInfo => 'Invitations expire in 7 days';

  @override
  String get manageMembersTitle => 'Member Management';

  @override
  String get currentManagement => 'Current management';

  @override
  String get pendingInvitations => 'Pending invitations';

  @override
  String invitedBy(Object name) {
    return 'Invited by $name';
  }

  @override
  String expires(Object date) {
    return 'Expires: $date';
  }

  @override
  String get statusPending => 'Pending';

  @override
  String get emailRequired => 'Please enter an email address';

  @override
  String get emailValidRequired => 'Please enter a valid email address';

  @override
  String get emailAlreadyInvited => 'This email has already been invited';

  @override
  String get mapTitle => 'Map';

  @override
  String get mapInteractive => 'Interactive map will appear here';

  @override
  String get mapNoObservations => 'This project has no observation map';

  @override
  String get mapNoFieldForm =>
      'The project does not have a configured field form to record observations.';

  @override
  String get mapGettingLocation => 'Getting location...';

  @override
  String get mapLocationServicesDisabled => 'Location services are disabled';

  @override
  String get mapLocationPermissionDenied => 'Location permissions denied';

  @override
  String get mapLocationPermissionPermanentlyDenied =>
      'Location permissions are permanently denied';

  @override
  String mapLocationError(Object error) {
    return 'Error getting location: $error';
  }

  @override
  String get fuzzyPrivacyNote =>
      'For privacy reasons, the approximate observation area is shown.';

  @override
  String get observationAdminValues => 'Administration values';

  @override
  String offlinePendingBadge(Object count) {
    return '$count obs. pending upload';
  }

  @override
  String get offlineModeBadge => 'Offline mode';

  @override
  String observationTitle(Object id) {
    return 'Observation #$id';
  }

  @override
  String get observationDate => 'Date';

  @override
  String get observationCoordinates => 'Coordinates';

  @override
  String get observationUser => 'User';

  @override
  String get observationDescription => 'Description';

  @override
  String get observationAdditionalData => 'Additional data';

  @override
  String observationImages(Object count) {
    return 'Images ($count)';
  }

  @override
  String get observationCenterOnMap => 'Center on map';

  @override
  String get observationImageLoadError => 'Error loading image';

  @override
  String get profileObservationDefault => 'Observation';

  @override
  String get addObservationTitle => 'New observation';

  @override
  String get addObservationSubmit => 'Submit observation';

  @override
  String addObservationLocationError(Object error) {
    return 'Error getting location: $error';
  }

  @override
  String get observationCreated => 'Observation created successfully';

  @override
  String get observationCreateError => 'Error creating observation';

  @override
  String get offlineObservationSaved =>
      'No connection — Observation saved, will be sent when signal is recovered';

  @override
  String get selectAtLeastOneOption => 'Select at least one option';

  @override
  String get fieldRequired => 'Required field';

  @override
  String fieldEnter(Object label) {
    return 'Enter $label';
  }

  @override
  String fieldSelect(Object label) {
    return 'Select $label';
  }

  @override
  String get fieldSelectDate => 'Select date';

  @override
  String get fieldAddImage => 'Add image';

  @override
  String get fieldScanCode => 'Scan a code';

  @override
  String get imagePickerTitle => 'Select image';

  @override
  String get imagePickerTakePhoto => 'Take photo';

  @override
  String get imagePickerChooseGallery => 'Choose from gallery';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileCoverImage => 'Cover image';

  @override
  String get profileCoverImageChange => 'Tap to change image';

  @override
  String get profileCoverImageAdd => 'Tap to add cover image';

  @override
  String get profileFirstName => 'First name';

  @override
  String get profileFirstNameRequired => 'Please enter your first name';

  @override
  String get profileLastName => 'Last name';

  @override
  String get profileLastNameRequired => 'Please enter your last name';

  @override
  String get profileBiography => 'Biography';

  @override
  String get profileBiographyHint => 'Tell us about yourself...';

  @override
  String get profileCountry => 'Country';

  @override
  String get profileCountrySearch => 'Search country';

  @override
  String get profileCountrySearchHint => 'Start typing...';

  @override
  String get profileCountrySelect => 'Select your country';

  @override
  String get profilePublic => 'Public profile';

  @override
  String get profilePublicDescription =>
      'Allow other users to see your profile';

  @override
  String get profileSaveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get profileUpdateError => 'Error updating profile';

  @override
  String get settings => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSystem => 'System language';

  @override
  String get appVersion => 'Version';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String collaboratingOrganizations(Object count) {
    return '$count collaborating organizations';
  }

  @override
  String myObservations(Object count) {
    return 'My Observations ($count)';
  }

  @override
  String myOrganizations(Object count) {
    return 'My Organizations ($count)';
  }

  @override
  String get timeAgoMoment => 'Just now';

  @override
  String timeAgoMinutes(Object minutes) {
    return '$minutes min ago';
  }

  @override
  String timeAgoHours(Object hours) {
    return '${hours}h ago';
  }

  @override
  String timeAgoDays(Object days) {
    return '${days}d ago';
  }

  @override
  String timeAgoWeeks(Object weeks) {
    return '$weeks weeks ago';
  }

  @override
  String timeAgoMonths(Object months) {
    return '$months month ago';
  }

  @override
  String timeAgoMonthsPlural(Object months) {
    return '$months months ago';
  }

  @override
  String timeAgoYears(Object years) {
    return '$years year ago';
  }

  @override
  String timeAgoYearsPlural(Object years) {
    return '$years years ago';
  }

  @override
  String get roleMember => 'Member';

  @override
  String get roleAdministrator => 'Administrator';

  @override
  String get leave => 'Leave';

  @override
  String get leaveOrganization => 'Leave organization';

  @override
  String get leaveOrganizationConfirm =>
      'Are you sure you want to leave this organization?';

  @override
  String get leftOrganization => 'You have left the organization';

  @override
  String get leaveOrganizationError => 'Error leaving organization';

  @override
  String get inviteMember => 'Invite member';

  @override
  String get sendInvitation => 'Send invitation';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get deleteOrganizationQuestion => 'Delete organization?';

  @override
  String get deleteOrganizationConfirm => 'This action cannot be undone.';

  @override
  String get deleteOrganizationError => 'Error deleting organization';

  @override
  String get errorLoadingOrganization => 'Could not load organization';

  @override
  String get errorLoadingProfile => 'Error loading profile';

  @override
  String get gettingLocation => 'Getting location...';

  @override
  String get locationServicesDisabled => 'Location services are disabled';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get locationPermissionDeniedPermanently =>
      'Location permissions are permanently denied';

  @override
  String errorGettingLocation(Object error) {
    return 'Error getting location: $error';
  }

  @override
  String get centerOnMap => 'Center on map';

  @override
  String get selectImage => 'Select image';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get addImage => 'Add image';

  @override
  String get tapToChangeImage => 'Tap to change image';

  @override
  String get tapToAddCoverImage => 'Tap to add cover image';

  @override
  String selectLowercase(Object label) {
    return 'Select $label';
  }

  @override
  String get selectTopics => 'Select Topics';

  @override
  String get privateProject => 'Private project';

  @override
  String get privateProjectSubtitle => 'Requires password to join';

  @override
  String get privateDatabase => 'Private database';

  @override
  String get privateDatabaseSubtitle => 'Data cannot be downloaded';

  @override
  String get privateProjectsRequirePassword =>
      'Private projects require a password';

  @override
  String get saveBasicInfo => 'Save basic information';

  @override
  String get saveBasicInfoSubtitle => 'Name, description, privacy, etc.';

  @override
  String get editFormFields => 'Edit form fields';

  @override
  String get editFormFieldsSubtitle => 'Add, edit or delete fields';

  @override
  String projectHasObservations(Object count) {
    return '⚠️ This project has $count observations';
  }

  @override
  String get addOption => 'Add option';

  @override
  String get cannotDeleteFieldWithObservations =>
      'Cannot delete a field that has observations';

  @override
  String get noFieldTypesAvailable => 'No field types available';

  @override
  String get cannotChangeFieldTypeWithObservations =>
      'Cannot change the type of a field that has observations';

  @override
  String get selectFieldType => 'Select field type';

  @override
  String fieldMustHaveOptions(Object fieldName) {
    return 'Field \"$fieldName\" of type CHOICE must have at least one option';
  }

  @override
  String get jsonToSend => 'JSON to send';

  @override
  String get noChanges => 'No changes';

  @override
  String get noChangesDetected =>
      'No changes detected in form fields.\\n\\nfield_form will not be sent to backend.';

  @override
  String get cannotChangeRequiredWithObservations =>
      'Cannot change required status of a field that has observations';

  @override
  String get newFieldsCannotBeRequiredWithObservations =>
      'New fields cannot be required when there are already observations';

  @override
  String get enterEmail => 'Please enter an email address';

  @override
  String get enterValidEmailFormat => 'Please enter a valid email address';

  @override
  String get updateInstitutionsError => 'Error updating institutions';

  @override
  String get institutionsUpdated => 'Institutions updated successfully';

  @override
  String get confirmationMessageTitle => 'Confirmation message';

  @override
  String get showPostMessageLabel => 'Show message after observation';

  @override
  String get insertLinkTitle => 'Insert link';

  @override
  String get linkTextLabel => 'Link text';

  @override
  String get linkUrlLabel => 'URL';

  @override
  String get editTab => 'Edit';

  @override
  String get previewTab => 'Preview';

  @override
  String get messageHint => 'Write the message here...';

  @override
  String get messageEmptyPreview => 'No content to preview';

  @override
  String get messageInfo =>
      'This message will appear to the user after adding an observation';

  @override
  String get tooltipBold => 'Bold';

  @override
  String get tooltipItalic => 'Italic';

  @override
  String get tooltipLink => 'Link';

  @override
  String get tooltipList => 'List';

  @override
  String get addLanguageTitle => 'Add language';

  @override
  String get translationLanguageLabel => 'Translation language';

  @override
  String get translationSelectLanguage => 'Select a language';

  @override
  String get translationSelectLanguageHint =>
      'Select a language to see the fields to translate';

  @override
  String get translationDescriptionLabel => 'Description';

  @override
  String get translationPostMessageLabel => 'Post-observation message';

  @override
  String translationOptionLabel(Object key) {
    return 'Option: \"$key\"';
  }

  @override
  String translationHint(Object lang) {
    return 'Translation in $lang...';
  }

  @override
  String get translationSectionProject => 'Project';

  @override
  String get translationNameLabel => 'Name';

  @override
  String get translationSectionQuestions => 'Form questions';

  @override
  String translationQuestionHeader(int number) {
    return 'Question $number';
  }

  @override
  String get translationQuestionTextLabel => 'Question text';

  @override
  String get translationHelpTextLabel => 'Help text';

  @override
  String get translationSectionOptions => 'OPTIONS';

  @override
  String get skip => 'Skip';

  @override
  String get update => 'Update';

  @override
  String get create => 'Create';

  @override
  String get projectNameLabel => 'Project name *';

  @override
  String get projectNameRequired => 'Please enter a name';

  @override
  String get searchHint => 'Search...';

  @override
  String get selectOrganizationsDialog => 'Select Organizations';

  @override
  String get topicsLabel => 'Topics';

  @override
  String get organizationsLabel => 'Organizations';

  @override
  String get globalLabel => 'Global';

  @override
  String get noTopicsAvailable => 'No topics available';

  @override
  String get selectTopicsAction => 'Select topics';

  @override
  String get noOrganizationsAvailable => 'No organizations available';

  @override
  String get selectOrganizationsAction => 'Select organizations';

  @override
  String get fuzzyGeoposition => 'Fuzzy geoposition';

  @override
  String get fuzzyGeopositionSubtitle =>
      'Observations are shown as approximate areas, not exact points';

  @override
  String get publicMap => 'Public map';

  @override
  String get publicMapSubtitle =>
      'Enable a public map page accessible without login';

  @override
  String get projectPublished => 'Published';

  @override
  String get projectDraftSubtitle =>
      'The project is a draft. It needs at least 10 observations to be published.';

  @override
  String projectDraftSubtitleWithCount(int count) {
    return 'The project is a draft. It needs at least 10 observations to be published (currently has $count).';
  }

  @override
  String get projectPublishedSubtitle =>
      'The project is published and visible to everyone.';

  @override
  String get projectEnded => 'Ended';

  @override
  String get projectEndedSubtitle =>
      'The project no longer accepts new observations';

  @override
  String get emailOnObservation => 'Email on observation';

  @override
  String get emailOnObservationSubtitle =>
      'Receive an email each time an observation is submitted';

  @override
  String get coverImageRequired => 'Cover image is required';

  @override
  String get organizationType => 'Organization type';

  @override
  String get continueLabel => 'Continue';

  @override
  String get optionLabelRequired => 'Text *';

  @override
  String get optionLabelHint => 'E.g.: Least concern';

  @override
  String get optionValueLabel => 'Value (optional)';

  @override
  String get optionValueHint => 'E.g.: lc';

  @override
  String get optionsLabel => 'Options';

  @override
  String get soonExpiry => 'Soon';

  @override
  String get userFallback => 'User';

  @override
  String get retry => 'Retry';

  @override
  String get viewMap => 'View map';

  @override
  String get adminBadge => 'Admin';

  @override
  String get badgeFinished => 'Finished';

  @override
  String get badgePrivate => 'Private';

  @override
  String get badgeFuzzy => 'Fuzzy';

  @override
  String get badgeGlobal => 'Global';

  @override
  String get downloadCsv => 'Download CSV';

  @override
  String get projectObservationsShare => 'Project observations';

  @override
  String downloadErrorCode(Object code) {
    return 'Download error: $code';
  }

  @override
  String get csvDownloadError => 'Error downloading CSV';

  @override
  String get noFieldFormError => 'This project has no field form';

  @override
  String get offlineDataDeleted => 'Offline data deleted';

  @override
  String offlineDownloadError(Object error) {
    return 'Download error: $error';
  }

  @override
  String get removeOfflineTooltip => 'Remove offline';

  @override
  String get makeOfflineTooltip => 'Make available offline';

  @override
  String get deleteAccountError => 'Error deleting account';

  @override
  String get myProfile => 'My Profile';

  @override
  String get profileObservations => 'Observations';

  @override
  String get profileProjects => 'Projects';

  @override
  String get profileOrganizationsLabel => 'Organizations';

  @override
  String createdProjectsCount(Object count) {
    return 'Created Projects ($count)';
  }

  @override
  String participatedProjectsCount(Object count) {
    return 'Projects I Participate In ($count)';
  }

  @override
  String likedProjectsCount(Object count) {
    return 'Projects I Like ($count)';
  }

  @override
  String get additionalData => 'Additional data';

  @override
  String fieldLabelFallback(Object key) {
    return 'Field $key';
  }

  @override
  String get boolYes => 'Yes';

  @override
  String get boolNo => 'No';

  @override
  String get other => 'Other';

  @override
  String get specify => 'Specify...';

  @override
  String get noOptionsDefined => 'No options defined';

  @override
  String get backendDown => 'Backend Down';

  @override
  String get noConnectionTitle => 'No Connection';

  @override
  String get backendDownMessage =>
      'The server is not responding.\nPlease contact Ibercivis Foundation.';

  @override
  String get noConnectionMessage =>
      'Please check your internet connection\nand try again.';

  @override
  String get emailFieldLabel => 'Email';

  @override
  String get roleLabel => 'Role';

  @override
  String get inviteMemberHint => 'user@example.com';

  @override
  String get membersLabel => 'Members';

  @override
  String get projectsLabel => 'Projects';

  @override
  String get observationsInZone => 'Observations in this area';

  @override
  String get selectType => 'Select type';

  @override
  String get more => 'More...';

  @override
  String get profileImageLabel => 'Profile image';

  @override
  String get coverImageLabel => 'Cover image';

  @override
  String get noName => 'No name';

  @override
  String get fieldNameHint => 'Field name';

  @override
  String get noObservationMap => 'This project has no observation map';

  @override
  String get observationZone => 'Observation zone';

  @override
  String get helpTextHint => 'Help text (optional)';

  @override
  String get noOptionsAdded => 'No options added. Add at least one option.';

  @override
  String get projectPasswordWrong => 'Wrong password.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get deleteAccountWeb => 'Delete Account';

  @override
  String get consentTitle => 'Terms & Privacy';

  @override
  String get consentSubtitle =>
      'To continue, you must accept our Terms of Use and Privacy Policy.';

  @override
  String get consentTermsLabel => 'Terms of Use';

  @override
  String get consentAcceptButton => 'Accept and continue';

  @override
  String get consentError => 'Error saving consent. Please try again.';

  @override
  String get registerTermsAccept =>
      'I accept the Terms of Use and Privacy Policy';

  @override
  String get registerTermsRequired => 'You must accept the terms to register';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navManage => 'Manage';

  @override
  String get homeHeroTitle => 'Citizen science\nfor a more sustainable planet';

  @override
  String get homeHeroSubtitle =>
      'Discover, take part and make a real impact through your observations.';

  @override
  String get homeSearchPlaceholder => 'Search projects on Geonity';

  @override
  String get homeContinueTitle => 'Keep contributing';

  @override
  String get homeContinueSubtitle => 'Projects you have already taken part in';

  @override
  String get homeDiscoverTitle => 'Discover projects';

  @override
  String get homeDiscoverSubtitle =>
      'Explore citizen science projects and join the community';

  @override
  String get homeSeeAllProjects => 'See all projects';

  @override
  String get homeEmptyContinue =>
      'You haven\'t taken part in any project yet. Explore and pick your first one!';

  @override
  String get homeExploreCta => 'Explore projects';

  @override
  String get exploreTitle => 'Explore projects';

  @override
  String get exploreSubtitle =>
      'Discover active citizen science projects and find where to take part.';

  @override
  String get manageTitle => 'Manage your projects';

  @override
  String get manageSubtitle =>
      'Create, edit and oversee your citizen science projects.';

  @override
  String get homeManageTitle => 'Manage your projects';

  @override
  String get exploreProtected => 'Protected';

  @override
  String get exploreClearFilters => 'Clear filters';

  @override
  String get loginWithGoogle => 'Login with Google';

  @override
  String get orgPageTitle => 'Organizations';

  @override
  String get orgPageSubtitle =>
      'Discover the organisations behind citizen science projects.';

  @override
  String get orgAllTitle => 'All organizations';

  @override
  String get orgAllSubtitle =>
      'Explore every organization that is part of Geonity';

  @override
  String get projectLike => 'Like this project';

  @override
  String get projectUnlike => 'Unlike this project';

  @override
  String get discoverProjectCta => 'Explore project';

  @override
  String get mySpace => 'My space';

  @override
  String get spaceParticipation => 'Participation';

  @override
  String get spaceManagement => 'Management';

  @override
  String get spaceMyObservations => 'My observations';

  @override
  String get spaceParticipating => 'Projects I participate in';

  @override
  String get spaceLiked => 'Projects I like';

  @override
  String get spaceSeeAll => 'See all';

  @override
  String get spaceSeeAllObservations => 'See all';

  @override
  String get spaceNoObservations => 'You haven\'t made any observations yet.';

  @override
  String get spaceNoParticipation =>
      'You haven\'t joined any projects yet. Discover one that interests you.';

  @override
  String get spaceNoFavorites =>
      'You don\'t have favorites yet. Like projects from Explore.';

  @override
  String get spaceLoginTitle => 'Your activity on Geonity';

  @override
  String get spaceLoginDescription =>
      'Sign in to see your observations, participate and create your own projects.';

  @override
  String get spaceCreateFirst => 'Create my first project';

  @override
  String get spaceCreated => 'Created by me';

  @override
  String get spaceManaged => 'Managed';

  @override
  String get spaceLoadMore => 'Load more';

  @override
  String get spaceProjectTab => 'Projects';

  @override
  String get homeParticipationHeading =>
      'Participate, observe and contribute to scientific knowledge';

  @override
  String get homeCollaboratedSubtitle =>
      'Projects you have already contributed to';

  @override
  String get homeAddObservation => 'Add observation';

  @override
  String get homeNoDiscoverProjects =>
      'There are no active projects to discover right now.';

  @override
  String get homeParticipationUnavailable =>
      'We couldn\'t load your activity. You can still discover projects.';

  @override
  String homeObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count observations',
      one: '1 observation',
    );
    return '$_temp0';
  }

  @override
  String get exploreParticipated => 'You have participated';

  @override
  String exploreLikesCount(int count) {
    return '$count likes';
  }

  @override
  String get exploreRemoveFavorite => 'Remove from favorites';

  @override
  String get exploreAddFavorite => 'Save to favorites';

  @override
  String get exploreFavoriteError => 'Could not update favorite.';

  @override
  String get exploreActive => 'Active';

  @override
  String get exploreAll => 'All';

  @override
  String get exploreRecommended => 'Recommended';

  @override
  String get exploreRelevance => 'Relevance';

  @override
  String get exploreNewest => 'Newest';

  @override
  String get exploreOldest => 'Oldest';

  @override
  String get exploreMostObservations => 'Most observations';

  @override
  String get exploreNameOrder => 'Name A–Z';

  @override
  String get exploreWhere => 'Where to participate';

  @override
  String get exploreAnywhere => 'Anywhere';

  @override
  String get exploreGlobalProjects => 'Global projects';

  @override
  String get exploreSpecificCountry => 'A specific country';

  @override
  String get exploreIncludeGlobal => 'Also include global projects';

  @override
  String get exploreApply => 'Apply';

  @override
  String get exploreFilters => 'Filters';

  @override
  String get exploreStatus => 'Status';

  @override
  String get exploreSort => 'Sort';

  @override
  String get exploreSearchHint => 'Search projects, topics, organizations...';

  @override
  String get exploreIncompleteCatalog =>
      'The server returned part of the catalog. Global search and filters require a complete catalog. You can load more projects.';

  @override
  String get exploreDiscover => 'Discover projects';

  @override
  String get exploreForDiscovery => 'You might be interested';

  @override
  String get exploreNew => 'New';

  @override
  String get exploreNoDiscovery => 'No projects available in this selection.';

  @override
  String get exploreAllProjects => 'All projects';

  @override
  String get exploreCatalogSubtitle => 'Find a project to participate in';

  @override
  String exploreResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
    );
    return '$_temp0';
  }

  @override
  String exploreLoadedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects loaded',
      one: '1 project loaded',
    );
    return '$_temp0';
  }

  @override
  String get exploreNoResults =>
      'No matching projects. Try another search or change the filters.';

  @override
  String get exploreLoading => 'Loading...';

  @override
  String get exploreThemes => 'Topics';

  @override
  String get exploreSearchCompact => 'Search projects, topics...';

  @override
  String get spaceParticipatedSummary => 'Projects contributed to';

  @override
  String spaceSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved projects',
      one: '1 saved project',
    );
    return '$_temp0';
  }

  @override
  String get spaceNewProject => 'New project';

  @override
  String get spaceSearchManaged => 'Search my projects...';

  @override
  String get spacePublished => 'Published';

  @override
  String get spaceNoManagedMatches => 'No projects match your search.';

  @override
  String spaceProjectReference(int id) {
    return 'Project $id';
  }

  @override
  String get spaceNoObservationDate => 'Date unavailable';

  @override
  String get projectStatusActive => 'Active';

  @override
  String get projectOptions => 'Project options';

  @override
  String get projectReadMore => 'Show more';

  @override
  String get projectReadLess => 'Show less';

  @override
  String get projectOrganizations => 'Responsible organization';

  @override
  String get projectAllOrganizations => 'All organizations';

  @override
  String get projectMapTitle => 'Participate from the project map';

  @override
  String get projectMapDescription =>
      'Explore the observations and add a new contribution.';

  @override
  String get projectMapButton => 'View map and participate';

  @override
  String get projectClosedTitle => 'Project completed';

  @override
  String get projectClosedDescription =>
      'This project no longer accepts new observations. You can still explore the contributions already made.';

  @override
  String get projectClosedButton => 'View observations';

  @override
  String get projectOfflineDownload => 'Download for offline use';

  @override
  String get projectEditAction => 'Edit project';

  @override
  String get projectInviteAction => 'Invite administrators';

  @override
  String get projectDataDownload => 'Download project data';

  @override
  String projectDeleteNamed(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get projectDeleteConsequences =>
      'This action cannot be undone. The project and its observations will be deleted.';

  @override
  String get projectPrivateAccessDescription =>
      'Enter the project password to access its map and participate.';

  @override
  String get projectCachedStatus => 'Saved offline';

  @override
  String get projectCachedDescription =>
      'Connect to check the project\'s current status and permissions.';

  @override
  String get projectDraftDescription =>
      'This project is a draft and is not yet open for participation.';

  @override
  String get projectShareAction => 'Share project';

  @override
  String get projectDeleteAction => 'Delete project';

  @override
  String get editorStart => 'Let’s create your project';

  @override
  String get editorIntro =>
      'Start with a name. Then complete the information, configure the form and publish when ready.';

  @override
  String get editorStepName => 'Give your project a name';

  @override
  String get editorStepConfigure => 'Complete its setup';

  @override
  String get editorStepPublish => 'Review and publish';

  @override
  String get editorDraftNotice =>
      'Your project starts as a draft. It will not be publicly visible.';

  @override
  String get editorCreate => 'Create draft and continue';

  @override
  String get editorLocalNotice =>
      'This draft is saved on this device only. Syncing new drafts needs a server update to ensure only you and your administrators can access them.';

  @override
  String get editorResume => 'Continue a local draft';

  @override
  String get editorLocal => 'Saved on this device';

  @override
  String get editorSaving => 'Saving…';

  @override
  String get editorChanged => 'Unsaved changes';

  @override
  String get editorSynced => 'Synced with Geonity';

  @override
  String get editorError =>
      'Could not save. Your changes are kept so you can retry.';

  @override
  String get editorInfo => 'Project information';

  @override
  String get editorInfoHint => 'Name, description, cover and topics';

  @override
  String get editorForm => 'Observation form';

  @override
  String get editorFormHint => 'Questions and answer types';

  @override
  String get editorSettings => 'Settings';

  @override
  String get editorSettingsHint => 'Privacy, participation and confirmation';

  @override
  String get editorMap => 'Project map';

  @override
  String get editorMapHint => 'Map view and basic settings';

  @override
  String get editorLanguages => 'Languages and translations';

  @override
  String get editorReview => 'Review and publish';

  @override
  String get editorReviewHint =>
      'Check publication requirements. Open each section to complete it.';

  @override
  String get editorReady => 'Complete';

  @override
  String get editorMissing => 'Incomplete: open this section to finish it';

  @override
  String get editorPublish => 'Publish project';

  @override
  String get editorPublishQuestion => 'Publish project?';

  @override
  String get editorKeepEditing => 'Keep editing';

  @override
  String get editorBackendPublish =>
      'Safe publication needs a server update. It still requires more than ten observations and does not separate test records. Your draft is kept; this screen will not publish or delete observations.';

  @override
  String get editorConsequences =>
      'Publishing will delete test observations only and lock the form structure.';

  @override
  String get editorTest => 'Test project';

  @override
  String get editorTestingBlocked =>
      'Observation testing needs server-side data isolation and permissions. It is not available yet. You can configure the draft and view its map without adding test records.';

  @override
  String get editorStructureLocked =>
      'The form is protected because the project has been published. You can view questions but cannot change their structure.';

  @override
  String get editorLegacyObservations =>
      'This draft has observations from the previous system. Its form is preserved until the server can distinguish test records from real observations.';

  @override
  String get editorAddQuestion => 'Add question';

  @override
  String get editorEditQuestion => 'Edit question';

  @override
  String get editorQuestion => 'Question';

  @override
  String get editorHelp => 'Help (optional)';

  @override
  String get editorRequired => 'Required question';

  @override
  String get editorOptional => 'Optional';

  @override
  String get editorMandatory => 'Required';

  @override
  String get editorText => 'Text';

  @override
  String get editorNumber => 'Number';

  @override
  String get editorDate => 'Date';

  @override
  String get editorImage => 'Image';

  @override
  String get editorAudio => 'Audio';

  @override
  String get editorSingle => 'Single choice';

  @override
  String get editorMultiple => 'Multiple choice';

  @override
  String get editorQr => 'QR / Barcode';

  @override
  String get editorQuestionInvalid =>
      'Enter a question. Choice fields need options with text and unique values.';

  @override
  String get editorReorder =>
      'Long press a question to move it, or use its menu.';

  @override
  String get editorDuplicate => 'Duplicate';

  @override
  String get editorMoveUp => 'Move up';

  @override
  String get editorMoveDown => 'Move down';

  @override
  String get editorOptions => 'Answer options';

  @override
  String get editorAddOption => 'Add option';

  @override
  String get editorOptionValue => 'Stored value';

  @override
  String get editorOptionLabel => 'Option text';

  @override
  String get editorAllowOther => 'Allow another answer';

  @override
  String get editorAdvanced => 'Advanced settings';

  @override
  String get editorMapDesktop =>
      'Scientific representations can be prepared as local drafts on the web. They are not yet published on the server or displayed in the app.';

  @override
  String get editorDefaultMap =>
      'Default general map. Advanced visualization is not required for publication.';

  @override
  String get editorViewMap => 'View map';

  @override
  String get editorMapPending =>
      'The map becomes available after the draft is synced with Geonity.';

  @override
  String get editorTranslationsHint =>
      'One language is enough to publish. Manage advanced translations on the desktop website; this editor preserves them without completing or activating pending translations.';

  @override
  String get editorPrimaryLanguage => 'Local draft primary language';

  @override
  String get editorRawUnavailable =>
      'The server returns a translated text instead of the original language map. It is kept unchanged to protect translations.';

  @override
  String get editorConflict =>
      'Geonity has a newer version. Your local changes are kept; review both versions before continuing.';

  @override
  String get editorNoPermission =>
      'Editing permission could not be confirmed. No changes will be sent to the project.';

  @override
  String get editorCoverRemoveBlocked =>
      'The server supports replacing a cover, but not removing a saved cover yet.';

  @override
  String get editorOrgRemoveBlocked =>
      'The server cannot remove the last organization yet. You can replace it with another organization you can access.';

  @override
  String get editorDescription => 'Description';

  @override
  String get editorEditDescription => 'Edit description';

  @override
  String get editorSaveExit => 'Save and exit';

  @override
  String get editorNameInvalid => 'Enter a name between 1 and 200 characters.';

  @override
  String get editorLocalOnly => 'Local draft';

  @override
  String get editorUnknownTranslations =>
      'This API does not provide a complete translation list.';

  @override
  String get editorPasswordPending =>
      'The password is not stored on this device. Enter it again before syncing.';

  @override
  String get editorReload => 'Reload and keep a local copy';

  @override
  String get editorReloadHint =>
      'Your pending changes will be kept as another local draft. The current Geonity version will then open. The server project will not be modified.';

  @override
  String get uxCreatedProjects => 'Projects created';

  @override
  String get uxSpaceHint => 'View and manage your observations and projects';

  @override
  String get uxAccount => 'Account';

  @override
  String get uxAccountSettings => 'Account settings';

  @override
  String get uxAccountHint => 'Access, language, appearance and privacy';

  @override
  String get uxCommunity => 'Community';

  @override
  String get uxCommunityHint => 'Join the Geonity community';

  @override
  String get uxBaseMap => 'Base map';

  @override
  String get uxBaseMapLocal =>
      'The base map is saved only on this device and does not configure scientific representations.';

  @override
  String get uxSatellite => 'Satellite';

  @override
  String get uxStreetMap => 'Map';

  @override
  String get uxDraft => 'Draft';

  @override
  String get uxLocalDetails => 'Sync and testing information';

  @override
  String get uxTestingUnavailable => 'Testing is not available yet';

  @override
  String get uxChangeCover => 'Change image';

  @override
  String get uxRemoveCover => 'Remove image';

  @override
  String get uxRemoveCoverQuestion => 'Remove this draft cover?';

  @override
  String get uxCoverError =>
      'This image cannot be read. The file may be incomplete or unsupported. Select it again to save a valid cover.';

  @override
  String get uxSelectTopics => 'Select topics';

  @override
  String get uxPrivacyParticipation => 'Privacy and participation';

  @override
  String get uxGlobalHint => 'Participation from any country';

  @override
  String get uxDefaultConfirmation =>
      'Default message · Optional customization';

  @override
  String get uxPublicMapHint => 'View the map subject to project permissions';

  @override
  String get uxSelectedOrganizations => 'Selected organizations';

  @override
  String get uxAddOrganization => 'Add organization';

  @override
  String get uxOrganizationHint =>
      'Associate organizations supporting your project. This section is optional.';

  @override
  String get uxOrganizationSearch => 'Search my organizations…';

  @override
  String get uxOrganizationEmpty =>
      'No organizations are available with your current permissions. You can continue without one. Advanced management is on the website.';

  @override
  String get uxMissingCover => 'Add a cover image.';

  @override
  String get uxMissingDescription => 'The description is empty.';

  @override
  String get uxMissingTopics => 'Select at least one topic.';

  @override
  String get uxMissingQuestion => 'Add at least one valid question.';

  @override
  String get uxQuestionText => 'The question text is missing.';

  @override
  String get uxQuestionOptions =>
      'Configure options with text and unique non-empty values.';

  @override
  String get uxCountryMissing =>
      'Select at least one country or enable Global.';

  @override
  String get uxPasswordMissing =>
      'Enter the password to save private settings.';

  @override
  String get uxServerDependencies => 'Server dependency';

  @override
  String get uxDefaultMapReady => 'Default map · Advanced settings optional';

  @override
  String get uxCoverPickerBusy => 'Preparing image…';

  @override
  String get uxDiscardCoverChange =>
      'The selected replacement will be discarded and the server cover will be kept.';

  @override
  String get uxPrivateDataHint => 'Prevents public downloads of the data';

  @override
  String get uxCustomConfirmation => 'Custom message';

  @override
  String get uxObservationCountUnavailable => 'Observations unavailable';

  @override
  String get editorDeleteLocalDraft => 'Delete local draft';

  @override
  String editorDeleteLocalDraftHint(String name) {
    return '“$name” will be deleted from this device. This cannot be undone. Projects and observations on the server are not affected.';
  }

  @override
  String get editorCopyProjectLink => 'Copy link';

  @override
  String get editorLinkCopied => 'Link copied';

  @override
  String get editorManageAdmins => 'Administrators';

  @override
  String get editorShareLocalUnavailable =>
      'Sharing is unavailable: this draft is only on your device.';

  @override
  String get editorShareProjectLink => 'Share link';

  @override
  String get editorServerDraft => 'Draft · On the server';

  @override
  String get observationLocationManual => 'Manual location';

  @override
  String get observationGpsSearching => 'Searching for GPS…';

  @override
  String get observationGpsStale => 'Location out of date';

  @override
  String get observationGpsUnavailable => 'GPS unavailable';

  @override
  String get observationGpsUnknown => 'GPS accuracy unavailable';

  @override
  String observationGpsAccuracy(int meters) {
    return 'GPS accuracy: ±$meters m';
  }

  @override
  String get observationGpsGood => 'Good';

  @override
  String get observationGpsFair => 'Fair';

  @override
  String get observationGpsLow => 'Low';

  @override
  String get observationGpsDisclaimer =>
      'Accuracy is a device estimate, not a guarantee of the exact position.';

  @override
  String get observationAdjustLocation => 'Adjust location';

  @override
  String get observationRecenter => 'Use my GPS location';

  @override
  String get observationMapStyle => 'Change base map';

  @override
  String get observationAdjustHint =>
      'Tap the map to choose a point. Use the GPS button to return to your current location.';

  @override
  String get observationUseLocation => 'Use this location';

  @override
  String get observationExpandMap => 'Expand and adjust location';

  @override
  String get observationManualHint =>
      'Manually selected point. GPS will not move this location.';

  @override
  String get observationGpsLive =>
      'Your location may change while the GPS signal settles. Wait for suitable accuracy and, when you are satisfied, open the map and tap “Use this location” to fix the point.';

  @override
  String get observationLocationReview =>
      'Review the point before submitting. Expand the map to adjust it.';

  @override
  String get observationReplaceImage => 'Replace image';

  @override
  String get splashStartupError =>
      'Startup could not be completed. You can try again without deleting your data.';

  @override
  String get observationLocationConfirmed => 'Location confirmed';

  @override
  String get observationLocationManualConfirmed => 'Location selected manually';

  @override
  String observationConfirmedAccuracy(int meters) {
    return 'Location confirmed · Estimated accuracy ±$meters m';
  }

  @override
  String get observationConfirmedHint =>
      'Location confirmed. The point will stay fixed until you choose to change it.';

  @override
  String get observationConfirmationHint =>
      'Confirming fixes this point even if GPS changes. Tap the map or recover your current position.';

  @override
  String get orgMineTitle => 'My organizations';

  @override
  String get orgAllShort => 'All';

  @override
  String get orgSearchHint => 'Search organizations…';

  @override
  String get orgTypesAll => 'All types';

  @override
  String get orgNoResults => 'No organizations match these filters.';

  @override
  String get orgDescriptionRequired => 'Enter a description.';

  @override
  String get orgTypeRequired => 'Select at least one valid type.';

  @override
  String get orgCountriesRequired => 'Select at least one country.';

  @override
  String get orgContactName => 'Contact name';

  @override
  String get orgPrivateContactUnavailable =>
      'This information will not be saved until private storage is available.';

  @override
  String get orgContactPublic => 'Shown on the public profile.';

  @override
  String get orgGlobalHelp =>
      'On: countries are optional. Off: select at least one country.';

  @override
  String get orgInvalidUrl =>
      'Enter a valid URL starting with https:// or http://.';

  @override
  String get orgInvalidEmail => 'Enter a valid email address.';

  @override
  String get orgImageDiscard => 'Discard selected image';

  @override
  String get orgTypesUnavailable => 'Types have not loaded. Retry';

  @override
  String orgMemberCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Members',
      one: 'Member',
    );
    return '$_temp0';
  }

  @override
  String get orgContactTitle => 'Contact';

  @override
  String get orgWebsiteLabel => 'Website';

  @override
  String get orgEmailLabel => 'Email';

  @override
  String get orgProjectsEmpty =>
      'This organisation does not have any associated projects yet.';

  @override
  String homePersonalObservationCount(int count) {
    return 'Your observations: $count';
  }

  @override
  String get onboardingTitle1 => 'Citizen science starts with you';

  @override
  String get onboardingTitle2 => 'Explore projects';

  @override
  String get onboardingTitle3 => 'Record your observations';

  @override
  String get onboardingTitle4 => 'Create your own projects';

  @override
  String get onboardingBody1 =>
      'Discover how you can contribute to scientific knowledge from anywhere.';

  @override
  String get onboardingBody2 =>
      'Find citizen science initiatives, discover what they study and choose where to participate.';

  @override
  String get onboardingBody3 =>
      'Share photos, data and locations using simple forms created by each project.';

  @override
  String get onboardingBody4 =>
      'Design forms, invite others to participate and gather observations for your own research.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start exploring';

  @override
  String onboardingStep(int step) {
    return 'Step $step of 4';
  }

  @override
  String get onboardingSaveError => 'Could not save. Please try again.';

  @override
  String get onboardingReadError =>
      'Could not load your welcome preferences. Please try again.';

  @override
  String get homeGuideTitle => 'What you can do in Geonity';

  @override
  String get homeGuideHide => 'Hide';

  @override
  String get homeGuideExplore => 'Explore';

  @override
  String get homeGuideExploreBody => 'Discover citizen science projects.';

  @override
  String get homeGuideParticipate => 'Participate';

  @override
  String get homeGuideParticipateBody =>
      'Share your observations and contribute to research.';

  @override
  String get homeGuideCreate => 'Create projects';

  @override
  String get homeGuideCreateBody =>
      'Design your own initiatives and gather observations.';

  @override
  String get homeGuideSaveError =>
      'The guide is hidden, but your choice could not be saved.';
}
