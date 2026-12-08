// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_record => 'Record';

  @override
  String get nav_recordings => 'Recordings';

  @override
  String get nav_projects => 'Projects';

  @override
  String get nav_profile => 'Profile';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_resume => 'Resume';

  @override
  String get common_undo => 'Undo';

  @override
  String get common_undoFailed => 'Could not undo.';

  @override
  String get common_undoKept => 'The recording is back. It is in “To save”.';

  @override
  String get common_back => 'Back';

  @override
  String get common_discard => 'Discard';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_remove => 'Remove';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_next => 'Next';

  @override
  String get common_retry => 'Retry';

  @override
  String get projectHours_noInternetDescription =>
      'The hours appear when the internet is back.';

  @override
  String get projectHours_loadFailed => 'Could not load the hours.';

  @override
  String get projectHours_title => 'Hours by subcategory';

  @override
  String get projectHours_lead =>
      'How much has been recorded in each kind of story.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'No recordings yet';

  @override
  String get common_move => 'Move';

  @override
  String get common_invite => 'Invite';

  @override
  String get common_download => 'Download';

  @override
  String get common_clear => 'Clear';

  @override
  String get common_untitled => 'Untitled';

  @override
  String get common_loading => 'Loading';

  @override
  String get common_updating => 'Updating';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Preserve voices. Share stories.';

  @override
  String get auth_welcomeBack => 'Welcome back';

  @override
  String get auth_signInSubtitle => 'Sign in to continue collecting stories.';

  @override
  String get auth_failCredentialsTitle => 'Invalid email or password.';

  @override
  String get auth_failCredentialsBody => 'Please try again.';

  @override
  String get auth_failNetworkTitle => 'Unable to reach the server.';

  @override
  String get auth_failNetworkBody =>
      'Please check your internet connection and try again.';

  @override
  String get auth_failTimeoutTitle => 'The request timed out.';

  @override
  String get auth_failTimeoutBody =>
      'Please check your connection and try again.';

  @override
  String get auth_failOtherTitle => 'Something went wrong.';

  @override
  String get auth_failOtherBody => 'Please try again later.';

  @override
  String get auth_failSignupTitle => 'We couldn\'t create your account.';

  @override
  String get auth_failSignupBody => 'Check your details and try again.';

  @override
  String get auth_failAccountExistsTitle =>
      'An account with this email already exists.';

  @override
  String get auth_signUpSubtitle => 'Join the story collectors.';

  @override
  String get auth_backToSignIn => 'Back to sign in';

  @override
  String get auth_emailLabel => 'Email';

  @override
  String get auth_emailHint => 'your@email.com';

  @override
  String get auth_emailRequired => 'Please enter your email.';

  @override
  String get auth_emailInvalid => 'Please enter a valid email.';

  @override
  String get auth_passwordLabel => 'Password';

  @override
  String get auth_passwordHint => 'At least 8 characters';

  @override
  String get auth_passwordRequired => 'Please enter your password.';

  @override
  String get auth_passwordTooShort => 'At least 8 characters.';

  @override
  String get auth_showPassword => 'Show';

  @override
  String get auth_hidePassword => 'Hide';

  @override
  String get auth_showPasswordLabel => 'Show the password';

  @override
  String get auth_hidePasswordLabel => 'Hide the password';

  @override
  String get auth_nameLabel => 'Name';

  @override
  String get auth_nameHint => 'Your name';

  @override
  String get auth_nameRequired => 'Please enter your display name.';

  @override
  String get auth_signIn => 'Sign In';

  @override
  String get auth_signingIn => 'Signing in…';

  @override
  String get auth_createAccount => 'Create account';

  @override
  String get auth_creatingAccount => 'Creating account…';

  @override
  String get auth_haveAccountSignIn => 'Have an account? Sign in';

  @override
  String get auth_forgotPassword => 'Forgot password';

  @override
  String get auth_forgotPasswordSubtitle => 'We\'ll send a link to your email.';

  @override
  String get auth_sendResetLink => 'Send link';

  @override
  String get auth_sending => 'Sending…';

  @override
  String get auth_saving => 'Saving…';

  @override
  String get auth_checkYourEmail => 'Check your email';

  @override
  String auth_resetEmailSent(String email) {
    return 'We sent a link to $email.';
  }

  @override
  String get auth_resendEmail => 'Resend';

  @override
  String get auth_newPassword => 'New password';

  @override
  String get auth_resetPasswordSubtitle =>
      'Choose the password you will use to sign in.';

  @override
  String get auth_resetPasswordButton => 'Save password';

  @override
  String get auth_resetSuccess => 'Now sign in with your new password.';

  @override
  String get auth_passwordChanged => 'Password changed';

  @override
  String get auth_invalidResetLink => 'This link is no longer valid';

  @override
  String get auth_invalidResetLinkMessage => 'It expired or was already used.';

  @override
  String get auth_requestNewLink => 'Ask for another link';

  @override
  String get auth_deadLinkSign => 'That didn\'t work';

  @override
  String get home_switchProject => 'Switch project';

  @override
  String home_switchProjectNamed(String name) {
    return 'Project $name. Switch project';
  }

  @override
  String profile_openFor(String name) {
    return 'Profile of $name';
  }

  @override
  String get home_genres => 'Genres';

  @override
  String get home_latestRecordings => 'Latest recordings';

  @override
  String get home_seeAll => 'See all';

  @override
  String get home_tableRecording => 'Recording';

  @override
  String get home_tableWhen => 'When';

  @override
  String get home_tableState => 'State';

  @override
  String get home_inviteAsMember => 'Invitation to join as a member';

  @override
  String get home_inviteAsManager => 'Invitation to join as a manager';

  @override
  String get home_needsDoing => 'To do';

  @override
  String get home_toSave => 'to save';

  @override
  String get home_notSent => 'not sent';

  @override
  String get home_notFinished => 'did not finish sending';

  @override
  String get home_resolve => 'Resolve';

  @override
  String get home_incomplete => 'without a complete record';

  @override
  String get home_complete => 'Complete';

  @override
  String get home_offline => 'No internet. What you record stays here.';

  @override
  String home_waitingInternet(int count) {
    return '$count waiting for internet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count waiting for Wi-Fi';
  }

  @override
  String get home_loadFailed => 'Could not load the project.';

  @override
  String get home_noProject => 'You are not in a project yet';

  @override
  String get home_noProjectAskInvite =>
      'Ask whoever looks after the project to invite you.';

  @override
  String get home_noProjectAcceptInvite => 'Accept the invitation to begin.';

  @override
  String get home_noProjectCreateOrAsk =>
      'Create a project or ask for an invitation.';

  @override
  String get nav_recordOffNoProject =>
      'Record, off: you are not in a project yet';

  @override
  String nav_recordingBand(String time) {
    return 'Recording · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours, ',
      one: '1 hour, ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return 'Recording, $_temp0$_temp1 and $_temp2. Back to the recording';
  }

  @override
  String get nav_recordingDiscSpoken => 'Recording. Back to the recording';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours and $minutes';
  }

  @override
  String get home_noGenres => 'This project has no genres yet.';

  @override
  String get stats_recordings => 'recordings';

  @override
  String get stats_recorded => 'recorded';

  @override
  String get stats_members => 'members';

  @override
  String get project_switchTitle => 'Switch Project';

  @override
  String get project_viewProject => 'View project';

  @override
  String get project_viewProjectHint => 'Storytellers, team and numbers';

  @override
  String get project_projects => 'Projects';

  @override
  String get project_subtitle => 'Manage your collections';

  @override
  String get project_noProjectsTitle => 'No projects yet';

  @override
  String get project_noProjectsSubtitle =>
      'Create your first project to start collecting oral stories.';

  @override
  String get project_newProject => 'New Project';

  @override
  String get project_projectNameRequired => 'Write the project name.';

  @override
  String get project_description => 'Description';

  @override
  String get project_descriptionHint => 'What this project is about';

  @override
  String get project_language => 'Language';

  @override
  String get project_selectLanguage => 'Choose the language';

  @override
  String get project_createProject => 'Create project';

  @override
  String get project_languageRequired => 'Choose the project\'s language.';

  @override
  String get project_created => 'Project created';

  @override
  String get project_selectLanguageTitle => 'Language';

  @override
  String get project_addLanguageTitle => 'New language';

  @override
  String get project_addLanguageSubtitle =>
      'Didn\'t find the language? Write the name and the code.';

  @override
  String get project_languageName => 'Name';

  @override
  String get project_languageNameRequired => 'Write the language name.';

  @override
  String get project_languageCode => 'Code';

  @override
  String get project_languageCodeHint => 'E.g.: kos';

  @override
  String get project_languageCodeHelp => '1 to 3 letters.';

  @override
  String get project_languageCodeRequired => 'Write the code.';

  @override
  String get project_languageCodeTooLong => 'The code has 1 to 3 letters.';

  @override
  String get project_addLanguage => 'Add';

  @override
  String get project_noLanguagesFound => 'No language with that name.';

  @override
  String get project_addNewLanguage => 'Add another language';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Add «$query»';
  }

  @override
  String get project_searchLanguages => 'Search language';

  @override
  String get projectSettings_updated => 'Project updated';

  @override
  String get projectSettings_edit => 'Edit';

  @override
  String get projectSettings_editTitle => 'Edit project';

  @override
  String get projectSettings_saveFailed => 'Could not save. Try again.';

  @override
  String get projectSettings_team => 'Team';

  @override
  String get projectSettings_takeOutTitle => 'Take out of the team?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name no longer sees the project.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name left the team';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'Could not take them out. Try again.';

  @override
  String get projectSettings_teamEmpty => 'There is no one in the team yet.';

  @override
  String get projectSettings_teamOffline =>
      'No internet. The team appears when you connect.';

  @override
  String get projectSettings_teamLoadFailed => 'Could not load the team.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (you)';
  }

  @override
  String get projectSettings_takeOut => 'Take out';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Take $name out of the team';
  }

  @override
  String get projectSettings_inviteSent => 'Invite sent successfully';

  @override
  String get recording_selectGenre => 'Select Genre';

  @override
  String get recording_selectRegisterSubtitle => 'Choose the speech register';

  @override
  String get recording_recordingStepSubtitle => 'Capture your story';

  @override
  String get recording_reviewStep => 'Review Recording';

  @override
  String get recording_reviewStepSubtitle => 'Listen and save';

  @override
  String get recording_noSubcategories => 'No subcategories available';

  @override
  String get recording_titleHint => 'Recording title';

  @override
  String get recording_descriptionHint => 'Describe this recording';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Please describe this recording in at least $count characters';
  }

  @override
  String get recording_titleRequired => 'Title cannot be empty';

  @override
  String get recording_title => 'Title';

  @override
  String get recording_description => 'Description';

  @override
  String get recording_editDetails => 'Edit details';

  @override
  String get recording_editAudio => 'Edit audio';

  @override
  String get recording_name => 'Name';

  @override
  String recording_narratorChange(String name) {
    return 'Storyteller: $name. Change';
  }

  @override
  String get recording_descriptionPlaceholder => 'What this recording is about';

  @override
  String get recording_nameTaken =>
      'There is already a recording with this name. Choose another.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Write a little more to send it.';

  @override
  String get recording_detailsSaved => 'Details saved';

  @override
  String get recording_saveRecording => 'Save Recording';

  @override
  String get recording_discard => 'Discard';

  @override
  String get recording_discardTitle => 'Discard Recording?';

  @override
  String get recording_discardMessage =>
      'This recording will be permanently deleted.';

  @override
  String get recording_saved => 'Recording saved';

  @override
  String get saveForm_whoTold => 'Who told it?';

  @override
  String get saveForm_discard => 'Discard recording';

  @override
  String get saveForm_discarded => 'Recording discarded';

  @override
  String get recording_newPartDiscarded => 'New part discarded';

  @override
  String get saveForm_later => 'Later';

  @override
  String get saveForm_laterSpoken => 'Later. The recording waits in «to save»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'at least $count letters';
  }

  @override
  String get saveForm_theRecording => 'The recording';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Recorded $when';
  }

  @override
  String get saveForm_saveAndSend => 'Save and send';

  @override
  String get saveForm_sendsToProject =>
      'Once saved, it goes straight to the project.';

  @override
  String get saveForm_closeTabHint =>
      'If you close the tab, you can carry on later in Recordings.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'The upload stopped at $percent%. The audio is kept in this browser.';
  }

  @override
  String get saveForm_sendDiscarded => 'Upload discarded';

  @override
  String get saveForm_savedAndSent => 'Recording saved and sent';

  @override
  String get saveForm_titleTaken =>
      'A recording with that name already exists. Choose another.';

  @override
  String get saveForm_genre => 'Genre';

  @override
  String get saveForm_speech => 'How the speech was';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Subcategory of $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Without the full classification, the recording stays in «Missing something» until you complete it.';

  @override
  String get saveForm_titleOptional => 'Title (optional)';

  @override
  String get saveForm_laterWebSpoken =>
      'Later. The recording waits in «to save», in this browser';

  @override
  String get saveForm_other => 'Other';

  @override
  String get saveForm_otherPerson => 'Choose another person';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get saveForm_recordedNow => 'recorded just now';

  @override
  String saveForm_keptWhen(String when) {
    return 'kept $when';
  }

  @override
  String get saveForm_whatAbout => 'What is it about?';

  @override
  String get saveForm_whatAboutRecording => 'What is the recording about?';

  @override
  String get saveForm_aboutExample =>
      'E.g.: Seu Joaquim remembers when the village moved.';

  @override
  String get recording_fichaComplete => 'Details complete';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Only this is missing from the details.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'What genre is it?';

  @override
  String saveForm_whatKind(String genre) {
    return 'What kind of $genre is it?';
  }

  @override
  String get saveForm_howWasSpeech => 'How was the speech?';

  @override
  String get saveForm_saved => 'Saved';

  @override
  String get saveForm_laterSavedSpoken =>
      'Later. The recording is already saved and waits in «Missing something»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'At least $count letters.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letters to go',
      one: '1 letter to go',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Uploading recording…';

  @override
  String recording_uploadFailed(String error) {
    return 'Upload failed: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Stop';

  @override
  String get recording_notFound => 'Recording not found';

  @override
  String get recording_gone => 'This recording is not here any more.';

  @override
  String get recording_seeRecordings => 'See recordings';

  @override
  String get recording_splitRecording => 'Edit Recording';

  @override
  String get recording_moveCategory => 'Move Category';

  @override
  String get recording_downloadAudio => 'Download Audio';

  @override
  String get recording_downloadAudioMessage =>
      'The audio file is not stored on this device. Would you like to download it to trim?';

  @override
  String get recording_downloadBeforeCutTitle => 'Download before cutting';

  @override
  String get recording_notOnThisDevice =>
      'This recording is not on this device.';

  @override
  String get common_notNow => 'Not now';

  @override
  String get recording_audioNotAvailable => 'Audio file not available';

  @override
  String get recording_deleteTitle => 'Delete Recording';

  @override
  String get recording_deleteMessage =>
      'This will permanently delete this recording from your device. If it has been uploaded, it will also be removed from the server. This action cannot be undone.';

  @override
  String get recording_deleteNoPermission =>
      'You do not have permission to delete this recording';

  @override
  String get recording_deleteFailed => 'Failed to delete recording';

  @override
  String get recording_deleteEverywhereTitle => 'Delete from everywhere?';

  @override
  String get recording_deleteEverywhereMessage => 'This can\'t be undone.';

  @override
  String get recording_deleted => 'Recording deleted';

  @override
  String get recording_deleteFailedLocal =>
      'Failed to delete from server. Removing locally.';

  @override
  String get recording_cleaningStatusFailed =>
      'Failed to update cleaning status on server';

  @override
  String get recording_savedOnDeviceOnly =>
      'Saved on this device — the server has not got this change yet. It will be sent on its own when the connection comes back.';

  @override
  String get recording_updateNoPermission =>
      'You do not have permission to update this recording';

  @override
  String get recording_moveNoPermission =>
      'You do not have permission to move this recording';

  @override
  String get recording_movedSuccess => 'Recording moved successfully';

  @override
  String get recording_updateFailed => 'Failed to update on server';

  @override
  String get recording_exportAudio => 'Export audio';

  @override
  String get recording_exportShareFailed => 'Failed to share audio file';

  @override
  String get recording_replaceAudio => 'Replace audio';

  @override
  String get recording_menuDownloadAudio => 'Download audio';

  @override
  String get recording_menuReplaceAudio => 'Replace audio';

  @override
  String get recording_menuMarkCleaning => 'Mark for cleaning';

  @override
  String get recording_menuUnmarkCleaning => 'Unmark cleaning';

  @override
  String get recording_downloadingAudio => 'Downloading audio';

  @override
  String get recording_downloadAudioFailed =>
      'Couldn\'t download the audio. Try again.';

  @override
  String get recording_downloadNeedsInternet =>
      'You need internet to download the audio.';

  @override
  String get recording_markedForCleaning => 'Marked for cleaning';

  @override
  String get recording_replaceTitle => 'Replace audio?';

  @override
  String get recording_replaceMessage =>
      'The current audio will be moved to a 24-hour trash and swapped for the file you pick. Only audio files with the same format as the original can be used.';

  @override
  String get recording_replaceReuploadNotice =>
      'This recording has already been uploaded. The new file will overwrite it on the server.';

  @override
  String get recording_replaceConfirm => 'Replace';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Choose a $format file, like the original.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'Could not read the selected audio file';

  @override
  String get recording_replaceSuccess => 'Audio replaced';

  @override
  String get recording_replaceForGoodTitle => 'Replace the audio?';

  @override
  String get recording_replaceForGoodMessage =>
      'The project\'s audio is replaced by the file you pick. This can\'t be undone.';

  @override
  String get recording_replaceForGoodConfirm => 'Replace';

  @override
  String get recording_replaceFailed => 'Failed to replace audio';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Replacing audio is not available on the web app';

  @override
  String get recordings_title => 'Recordings';

  @override
  String get recordings_searchHint => 'Search';

  @override
  String get recordings_importAudio => 'Import audio';

  @override
  String get recordings_filterIdle =>
      'Filter by genre, storyteller or who recorded';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter, $count filters on',
      one: 'Filter, 1 filter on',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Select a project';

  @override
  String get recordings_selectProjectSubtitle =>
      'Choose a project to view its recordings';

  @override
  String get recordings_chooseProject => 'Choose project';

  @override
  String get recordings_noRecordings => 'No recordings yet';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Tap the microphone to record your first story, or import an audio file.';

  @override
  String get recordings_import => 'Import';

  @override
  String get recordings_emptyProjectTitle =>
      'No recordings in this project yet.';

  @override
  String get recordings_emptyProjectHint =>
      'Record or drag an audio file onto this screen.';

  @override
  String get recordings_offlineFilterTitle => 'Not available offline';

  @override
  String get recordings_offlineFilterDescription =>
      'The server works out which recordings still need details. Reconnect to see them, or remove the filter to browse everything on this device.';

  @override
  String get recordings_filterErrorTitle => 'Couldn\'t check right now';

  @override
  String get recordings_filterErrorDescription =>
      'The server didn\'t answer, so we can\'t say which recordings still need details. Try again, or remove the filter to browse everything on this device.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'On the device';

  @override
  String get sendState_sending => 'Sending';

  @override
  String get sendState_sent => 'Sent';

  @override
  String get sendState_missingDetails => 'Details missing';

  @override
  String get sendState_paused => 'Paused';

  @override
  String get sendState_pausedWhileRecording => 'Paused while you record';

  @override
  String get common_moreActions => 'More actions';

  @override
  String get recordings_noStoryteller => 'No storyteller';

  @override
  String get when_now => 'now';

  @override
  String when_minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get when_today => 'today';

  @override
  String get when_yesterday => 'yesterday';

  @override
  String get sendState_needsYou => 'Needs you';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Sending $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'This recording can\'t be uploaded until you add a longer description.';

  @override
  String get recording_uploadExhaustedMessage =>
      'The upload stopped after several attempts. You can try again.';

  @override
  String get recording_uploadStoppedNoNetwork => 'There was no internet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'The project did not let it be sent.';

  @override
  String get recording_fileMissingMessage =>
      'The audio file for this recording is no longer on this device, so it can\'t be uploaded.';

  @override
  String get recording_duplicateTitleTitle => 'Name already used';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'An audio named \"$title\" already exists in this project. Choose another name.';
  }

  @override
  String get recordings_retryFailedUploads => 'Retry uploads';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings back in the upload queue',
      one: '1 recording back in the upload queue',
      zero: 'No uploads to retry',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed => 'Could not queue the uploads again';

  @override
  String get trim_title => 'Edit Recording';

  @override
  String get trim_notFound => 'Recording not found';

  @override
  String get trim_opening => 'Opening the audio';

  @override
  String get trim_openFailed => 'Could not open this recording\'s audio.';

  @override
  String get trim_leaveQuestion => 'Leave without saving?';

  @override
  String get trim_leaveBody => 'The cut you made will be lost.';

  @override
  String get trim_leaveAction => 'Leave without saving';

  @override
  String get trim_saving => 'Saving';

  @override
  String get trim_savingCut => 'Saving the cut';

  @override
  String get trim_audioUrlNotAvailable =>
      'This recording\'s audio is not available yet.';

  @override
  String get trim_localNotAvailable =>
      'Local audio file not available. Download the recording first.';

  @override
  String get trim_atLeastOneSegment => 'A part of the recording has to remain.';

  @override
  String get trim_segments => 'Segments';

  @override
  String get trim_restoreAll => 'Restore all';

  @override
  String get trim_instructions =>
      'Tap on the waveform above to place\nsplit markers and divide this recording';

  @override
  String get trim_splitting => 'Dividing';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count segments',
      one: 'Save 1 segment',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Add splits first';

  @override
  String get trim_applyBoost => 'Apply boost';

  @override
  String get trim_boostApplied => 'Volume applied';

  @override
  String trim_savedSegments(int kept, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: 's',
      one: '',
    );
    return 'Saved $kept segment$_temp0, removed $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Split into $count recordings';
  }

  @override
  String get trim_saveChoiceBody =>
      'Only \"Save as a new recording\" keeps the original.';

  @override
  String get trim_keepSegmentsSeparate => 'Keep segments separate';

  @override
  String get trim_saveAsNewRecording => 'Save as a new recording';

  @override
  String get trim_removeStretch => 'Remove stretch';

  @override
  String get trim_savedAsNewRecording => 'Saved as a new recording';

  @override
  String get trim_cutSaved => 'Cut saved';

  @override
  String get trim_volumeAdjusted => 'Volume adjusted';

  @override
  String get trim_saveCutTitle => 'Save the cut';

  @override
  String get trim_saveOver => 'Save over it';

  @override
  String get trim_saveOverMeta => 'Only what is left stays.';

  @override
  String get trim_saveAsNew => 'Save as new';

  @override
  String get trim_saveAsNewMeta => 'The original stays as it was.';

  @override
  String get trim_stretchRemoved => 'Stretch removed';

  @override
  String get trim_saveConfirmTitle => 'Save changes?';

  @override
  String get trim_copyFromPrevious => 'Copy from previous';

  @override
  String get trim_volume => 'Volume';

  @override
  String get trim_volumeQuieter => 'Quieter';

  @override
  String get trim_volumeNormal => 'Normal';

  @override
  String get trim_volumeLouder => 'Louder';

  @override
  String get trim_cutTitle => 'Cut';

  @override
  String get trim_listen => 'Listen';

  @override
  String get trim_lookCloser => 'Look closer';

  @override
  String get trim_lookCloserGroup => 'Look at the wave closer';

  @override
  String trim_cutStart(String time) {
    return 'Start $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Keeps $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Keeps $kept of $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'End $time';
  }

  @override
  String get trim_cutEndsHint =>
      'Drag the discs to take off the start or the end.';

  @override
  String get trim_cutStartDisc => 'Start: drag to take off the start';

  @override
  String get trim_cutEndDisc => 'End: drag to take off the end';

  @override
  String get trim_takeOutStretch => 'Take out a stretch';

  @override
  String get trim_divideIntoParts => 'Divide into parts';

  @override
  String trim_stretchStarts(String time) {
    return 'Starts $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Stretch of $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Ends $time';
  }

  @override
  String get trim_markStretchHint =>
      'Drag the two discs to mark the stretch that goes.';

  @override
  String get trim_takeOut => 'Take out';

  @override
  String trim_takenOut(String start, String end) {
    return 'Taken out $start to $end';
  }

  @override
  String get trim_takeOutAnother => 'Take out another stretch';

  @override
  String get trim_stretchTakenHere => 'A stretch was taken out here';

  @override
  String trim_divisionAt(String time) {
    return 'Division at $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Part $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Part $n · taken out';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Division at $time. Drag to move it';
  }

  @override
  String get trim_divideTitle => 'Where to divide?';

  @override
  String trim_divideHere(String time) {
    return 'Divide here · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Click the wave to listen from there. Drag a division to change where it falls.';

  @override
  String trim_divideAtTime(String time) {
    return 'Divide at $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions divisions',
      one: '1 division',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts parts',
      one: '1 part',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'No division';

  @override
  String get trim_undoLastDivision => 'Undo the last one';

  @override
  String get trim_partsTitle => 'The parts';

  @override
  String get trim_partsBack => 'Back to the divisions';

  @override
  String get trim_partsLead =>
      'Each part becomes a recording. Tap one to listen or change it.';

  @override
  String get trim_partSameAsRecording => 'Same as the recording';

  @override
  String get trim_backToParts => 'Back to the parts';

  @override
  String trim_sameAsPart(int n) {
    return 'Same as part $n';
  }

  @override
  String get trim_applyToAllParts => 'Apply to all the parts';

  @override
  String get trim_partDone => 'Done';

  @override
  String get trim_partTakenOut => 'Taken out: does not become a recording';

  @override
  String get trim_partsHeading => 'Parts';

  @override
  String get trim_joinAll => 'Join it all again';

  @override
  String get trim_partsHint =>
      'Click a part to give it another classification. Each part becomes a recording.';

  @override
  String trim_listenPart(int n) {
    return 'Listen to part $n';
  }

  @override
  String get trim_partTakeOut => 'Take out';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Take out part $n';
  }

  @override
  String get trim_partTakeOutThis => 'Take out this part';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seconds',
      one: '1 second',
      zero: '0 seconds',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Another classification';

  @override
  String get trim_partOtherClassificationHint =>
      'Choose the genre, subcategory and how the speech was';

  @override
  String get trim_partOut => 'Taken out';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count parts',
      one: 'Save 1 part',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Divide into $count recordings?',
      one: 'Divide into 1 recording?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The original recording goes, and the $count parts stay, each as a recording. This cannot be undone.',
      one:
          'The original recording goes, and the part stays as a recording. This cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The original recording goes, and the $count parts stay, each as a recording.',
      one: 'The original recording goes, and the part stays as a recording.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'The parts taken out are discarded.',
      one: 'The part taken out is discarded.',
    );
    return '$_temp0 $_temp1 This cannot be undone.';
  }

  @override
  String get trim_divide => 'Divide';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Divided into $count recordings',
      one: 'Divided into 1 recording',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Start of the stretch';

  @override
  String get trim_stretchEndDisc => 'End of the stretch';

  @override
  String get trim_somethingMustRemain =>
      'A piece of the recording has to remain.';

  @override
  String get trim_dividingDontClose => 'Dividing, don\'t close the tab';

  @override
  String get trim_savingDontClose => 'Saving, don\'t close the tab';

  @override
  String get trim_stillRunning =>
      'Not finished yet. The change shows up here when it is ready.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'This recording\'s alternative classification is the same as its main one. Fix it before dividing.';

  @override
  String get common_fix => 'Fix';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The original goes, and the $count parts stay as recordings. This cannot be undone.',
      one:
          'The original goes, and the part stays as a recording. This cannot be undone.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The original goes, and the $count parts stay as recordings.',
      one: 'The original goes, and the part stays as a recording.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Parts $parts are discarded.',
      one: 'Part $parts is discarded.',
    );
    return '$_temp0 $_temp1 This cannot be undone.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Save the volume?';

  @override
  String get trim_saveVolumeBody =>
      'The recording is replaced by a new one, with the volume changed. This cannot be undone.';

  @override
  String get trim_volumeSaved => 'Volume saved';

  @override
  String get trim_notSaved => 'Couldn\'t save.';

  @override
  String get common_see => 'See';

  @override
  String trim_recordedOn(String date) {
    return 'recorded on $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Import Audio';

  @override
  String get import_introTitle => 'Bring audio from this device';

  @override
  String get import_introNote => 'You fill in the details later.';

  @override
  String get import_chooseFiles => 'Choose files';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A or OGG · up to 2 GB each';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reading $count audios…',
      one: 'Reading 1 audio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Reading the audios';

  @override
  String get import_selectGenre => 'Select Genre';

  @override
  String get import_selectSubcategory => 'Select Subcategory';

  @override
  String get import_selectRegister => 'Select Register';

  @override
  String get import_confirmImport => 'Confirm Import';

  @override
  String get import_analyzing => 'Analyzing audio file...';

  @override
  String get import_selectFile => 'Select an audio file to import';

  @override
  String get import_chooseFile => 'Choose File';

  @override
  String get import_accessFailed => 'Could not access selected file';

  @override
  String get import_unknownFile => 'Unknown file';

  @override
  String get import_importAndSave => 'Import & Save';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'empty file';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios imported',
      one: '1 audio imported',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Drop audio files to import';

  @override
  String get import_dropActive => 'Release to import';

  @override
  String get import_pickFailed => 'Couldn\'t open the files.';

  @override
  String import_writeFailed(String name) {
    return '$name didn\'t go in.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files didn\'t open: $names. Use MP3, WAV, M4A or OGG.',
      one: '1 file didn\'t open: $names. Use MP3, WAV, M4A or OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files didn\'t open: $names. Save them again as a plain WAV or M4A.',
      one: '$names didn\'t open. Save it again as a plain WAV or M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were over 2 GB: $names.',
      one: '1 file was over 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Resume interrupted upload';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) didn\'t finish uploading. Continue from where it stopped.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) didn\'t finish uploading. Pick the same file again to continue.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'That\'s a different file. Select the exact same file you were uploading.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'the upload stopped at $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Choose the same file again to continue.';
  }

  @override
  String get recording_pickFileAgain => 'Choose the file';

  @override
  String import_largeFileWarning(String size) {
    return 'Large file ($size). Keep this tab open until the upload completes.';
  }

  @override
  String get import_dropTitle => 'Drag the audios here';

  @override
  String get import_needsDescription =>
      'Each audio needs a description before sending.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios to send',
      one: '1 audio to send',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Take $name off the list';
  }

  @override
  String get import_descriptionHint =>
      'What this audio is about, in at least 20 letters';

  @override
  String get import_genreField => 'Genre and subcategory';

  @override
  String get import_speechField => 'How the speech was';

  @override
  String get import_toldByField => 'Who told it';

  @override
  String get import_chooseLater => 'Choose later';

  @override
  String get import_dropMore => 'Drag more audios here';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios',
      one: '1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'Each audio needs a description. Without a genre, subcategory, how the speech was or who told it, the audio goes up and stays in «Missing something» until it is complete. When you tap «Send», the audios go up right away.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count audios',
      one: 'Send 1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Write what this audio is about, in at least 20 letters.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios have no description.',
      one: '1 audio has no description.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Done';

  @override
  String get import_withoutGenre =>
      'Without a genre, the audio goes in as «Unclassified».';

  @override
  String get import_sameForAll => 'Same genre and storyteller for all';

  @override
  String get sendState_queued => 'Queued';

  @override
  String get import_keepTabOpen => 'Don\'t close the tab while sending.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios sent',
      one: '1 audio sent',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'View';

  @override
  String get sendState_notSent => 'Not sent';

  @override
  String import_notSentName(String name) {
    return '$name wasn\'t sent.';
  }

  @override
  String get moveCategory_title => 'Move Category';

  @override
  String get moveCategory_genre => 'Genre';

  @override
  String get moveCategory_subcategory => 'Subcategory';

  @override
  String get moveCategory_selectSubcategory => 'Select subcategory';

  @override
  String get cleaning_needsCleaning => 'Needs Cleaning';

  @override
  String get cleaning_cleaning => 'Cleaning...';

  @override
  String get cleaning_cleaned => 'Cleaned';

  @override
  String get cleaning_cleanFailed => 'Clean Failed';

  @override
  String get sync_uploading => 'Uploading...';

  @override
  String sync_pending(int count) {
    return '$count pending';
  }

  @override
  String get sync_waitingForWifi =>
      'Uploads are waiting for Wi-Fi. Turn off \"Upload on Wi-Fi only\" to send over cellular data.';

  @override
  String get profile_photoUpdated => 'Profile photo updated';

  @override
  String get profile_editName => 'Edit display name';

  @override
  String get profile_nameHint => 'Your name';

  @override
  String get profile_nameUpdated => 'Name updated';

  @override
  String get profile_uploadingPhoto => 'Uploading photo';

  @override
  String get profile_photoFailed => 'Couldn\'t change the photo. Try again.';

  @override
  String profile_version(String version) {
    return 'Version $version';
  }

  @override
  String get profile_administration => 'Administration';

  @override
  String get profile_adminDashboard => 'Admin Dashboard';

  @override
  String get profile_adminSubtitle => 'Projects & cleaning';

  @override
  String get profile_account => 'Account';

  @override
  String get profile_logOut => 'Log Out';

  @override
  String get profile_deleteAccount => 'Delete account';

  @override
  String get profile_deleteAccountTitle => 'Delete your account?';

  @override
  String get profile_deleteAccountFailed =>
      'Couldn\'t delete the account. Try again.';

  @override
  String get profile_deleteAccountWarning =>
      'This action is permanent and cannot be undone. Your account will be deleted, but your uploaded recordings will be preserved for the language projects.';

  @override
  String profile_typeDelete(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get profile_clearCacheTitle => 'Free up space?';

  @override
  String get profile_clearCacheMessage =>
      'Deletes from the device the recordings that have already been sent. Those not sent yet stay here.';

  @override
  String get profile_cacheCleared => 'Space freed';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Space freed. $count recordings stayed, because they have not been sent yet.',
      one: 'Space freed. 1 recording stayed, because it has not been sent yet.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings stayed, because they have not been sent yet.',
      one: '1 recording stayed, because it has not been sent yet.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count recordings could not be deleted. That space was not freed.',
      one: '1 recording could not be deleted. That space was not freed.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Joined \"$name\" successfully';
  }

  @override
  String get profile_inviteDeclined => 'Invite declined';

  @override
  String get profile_language => 'Language';

  @override
  String profile_lastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get profile_send => 'Upload';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting to send',
      one: '$count waiting to send',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sending $count recordings',
      one: 'Sending $count recording',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'All sent';

  @override
  String get profile_syncNow => 'Sync Now';

  @override
  String get profile_wifiOnly => 'Upload on Wi-Fi only';

  @override
  String get profile_autoRemove => 'Delete from the device what has been sent';

  @override
  String get profile_clearCache => 'Free up space now';

  @override
  String get profile_device => 'Device';

  @override
  String get profile_deviceSpace => 'Space on the device';

  @override
  String profile_freeSpace(String size) {
    return '$size free';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Recordings use $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Free space';

  @override
  String get profile_cannotMeasure => 'Could not measure it now';

  @override
  String get profile_freeUp => 'Free up';

  @override
  String get profile_decline => 'Decline';

  @override
  String get profile_accept => 'Accept';

  @override
  String get admin_title => 'Administration';

  @override
  String get admin_overview => 'Overview';

  @override
  String get admin_projects => 'Projects';

  @override
  String get admin_cleaning => 'Cleaning';

  @override
  String get admin_accessRequired => 'Only for platform administrators.';

  @override
  String get admin_offline =>
      'No internet. The numbers return when it is back.';

  @override
  String get admin_statsNotLoaded =>
      'Couldn\'t load the numbers. Pull to try again.';

  @override
  String get admin_projectsNotLoaded =>
      'Couldn\'t load the projects. Pull to try again.';

  @override
  String get admin_cleaningNotLoaded =>
      'Couldn\'t load the cleaning queue. Pull to try again.';

  @override
  String get admin_statsNotLoadedWeb => 'Couldn\'t load the numbers.';

  @override
  String get admin_projectsNotLoadedWeb => 'Couldn\'t load the projects.';

  @override
  String get admin_cleaningNotLoadedWeb => 'Couldn\'t load the cleaning queue.';

  @override
  String get admin_totalProjects => 'projects';

  @override
  String get admin_languages => 'languages';

  @override
  String get admin_recordings => 'recordings';

  @override
  String get admin_totalHours => 'recorded in total';

  @override
  String get admin_activeUsers => 'active people';

  @override
  String get admin_projectName => 'Name';

  @override
  String get admin_projectColumn => 'Project';

  @override
  String get admin_projectLanguage => 'Language';

  @override
  String get admin_projectMembers => 'Members';

  @override
  String get admin_projectRecordings => 'Recordings';

  @override
  String get admin_projectDuration => 'Duration';

  @override
  String get admin_projectCreated => 'Created';

  @override
  String get admin_noProjects => 'No projects yet.';

  @override
  String get admin_unknownLanguage => 'Unknown language';

  @override
  String get admin_allProjects => 'All projects';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '1 project',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'no recordings';

  @override
  String get admin_descriptionOptional => 'Description (optional)';

  @override
  String admin_cleanSelected(int count) {
    return 'Clean Selected ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Refresh cleaning queue';

  @override
  String get admin_noCleaningRecordings => 'No recordings flagged for cleaning';

  @override
  String get admin_cleanOnComputer =>
      'Open this on a computer to clean audio. Here you see the queue.';

  @override
  String get admin_inQueue => 'In the queue';

  @override
  String get admin_cleaningTitle => 'Title';

  @override
  String get admin_cleaningDuration => 'Duration';

  @override
  String get admin_cleaningSize => 'Size';

  @override
  String get admin_cleaningFormat => 'Format';

  @override
  String get admin_cleaningRecorded => 'Recorded';

  @override
  String get admin_clean => 'Clean';

  @override
  String get admin_markAll => 'Mark all';

  @override
  String admin_markRecording(String title) {
    return 'Mark $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Clean $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count in the queue';
  }

  @override
  String admin_markedCount(int count) {
    return '$count marked';
  }

  @override
  String get admin_cleaningTriggered => 'Cleaning triggered';

  @override
  String get admin_cleaningFailed => 'Failed to trigger cleaning';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'The others did not.',
      one: 'The other did not.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Cleaning triggered for $success of $total recordings';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get genre_narrative => 'Narrative';

  @override
  String get genre_narrativeDesc =>
      'Stories, accounts, and narrative forms of oral tradition';

  @override
  String get genre_poeticSong => 'Poetic / Song';

  @override
  String get genre_poeticSongDesc =>
      'Musical and poetic oral traditions including hymns, laments, and wisdom poetry';

  @override
  String get genre_instructional => 'Instructional / Regulatory';

  @override
  String get genre_instructionalDesc =>
      'Laws, rituals, procedures, and instructional forms';

  @override
  String get genre_oralDiscourse => 'Oral Discourse';

  @override
  String get genre_oralDiscourseDesc =>
      'Speeches, teachings, prayers, and discursive oral forms';

  @override
  String get genre_narrativeShort => 'narrative';

  @override
  String get genre_poeticSongShort => 'poetry';

  @override
  String get genre_instructionalShort => 'instruction';

  @override
  String get genre_oralDiscourseShort => 'discourse';

  @override
  String get sub_historicalNarrative => 'Historical Narrative';

  @override
  String get sub_personalAccount => 'Personal Account / Testimony';

  @override
  String get sub_parable => 'Parable / Illustrative Story';

  @override
  String get sub_originStory => 'Origin / Creation Story';

  @override
  String get sub_legend => 'Legend / Hero Story';

  @override
  String get sub_visionNarrative => 'Vision or Dream Narrative';

  @override
  String get sub_genealogy => 'Genealogy';

  @override
  String get sub_eventReport => 'Recent Event Report';

  @override
  String get sub_hymn => 'Hymn / Worship Song';

  @override
  String get sub_lament => 'Lament';

  @override
  String get sub_funeralDirge => 'Funeral Dirge';

  @override
  String get sub_victorySong => 'Victory / Celebration Song';

  @override
  String get sub_loveSong => 'Love Song';

  @override
  String get sub_tauntSong => 'Mocking / Taunt Song';

  @override
  String get sub_blessing => 'Blessing';

  @override
  String get sub_curse => 'Curse';

  @override
  String get sub_wisdomPoem => 'Wisdom Poem / Proverb';

  @override
  String get sub_didacticPoetry => 'Didactic Poetry';

  @override
  String get sub_legalCode => 'Law / Legal Code';

  @override
  String get sub_ritual => 'Ritual / Liturgy';

  @override
  String get sub_procedure => 'Procedure / Instruction';

  @override
  String get sub_listInventory => 'List / Inventory';

  @override
  String get sub_propheticOracle => 'Prophetic Oracle / Speech';

  @override
  String get sub_exhortation => 'Exhortation / Sermon';

  @override
  String get sub_wisdomTeaching => 'Wisdom Teaching';

  @override
  String get sub_prayer => 'Prayer';

  @override
  String get sub_dialogue => 'Dialogue';

  @override
  String get sub_epistle => 'Epistle / Letter';

  @override
  String get sub_apocalypticDiscourse => 'Apocalyptic Discourse';

  @override
  String get sub_ceremonialSpeech => 'Ceremonial Speech';

  @override
  String get sub_communityMemory => 'Community Memory';

  @override
  String get sub_historicalNarrativeDesc =>
      'Accounts of events, wars, and key moments in history';

  @override
  String get sub_personalAccountDesc =>
      'First-person stories of personal experiences and faith';

  @override
  String get sub_parableDesc =>
      'Symbolic stories that teach moral or spiritual lessons';

  @override
  String get sub_originStoryDesc => 'Stories about how things came to be';

  @override
  String get sub_legendDesc =>
      'Tales of remarkable people and their great deeds';

  @override
  String get sub_visionNarrativeDesc =>
      'Accounts of divine visions and prophetic dreams';

  @override
  String get sub_genealogyDesc =>
      'Records of family lines and ancestral lineages';

  @override
  String get sub_eventReportDesc =>
      'Reports of recent happenings in the community';

  @override
  String get sub_hymnDesc => 'Songs of praise and worship to God';

  @override
  String get sub_lamentDesc => 'Expressions of grief, sorrow, and mourning';

  @override
  String get sub_funeralDirgeDesc =>
      'Songs performed during mourning and burial ceremonies';

  @override
  String get sub_victorySongDesc =>
      'Songs celebrating triumphs and joyful events';

  @override
  String get sub_loveSongDesc => 'Songs expressing love and devotion';

  @override
  String get sub_tauntSongDesc =>
      'Songs of ridicule aimed at enemies or the unfaithful';

  @override
  String get sub_blessingDesc => 'Words invoking divine favor and protection';

  @override
  String get sub_curseDesc =>
      'Pronouncements of judgment or divine consequence';

  @override
  String get sub_wisdomPoemDesc =>
      'Short sayings and poems conveying practical wisdom';

  @override
  String get sub_didacticPoetryDesc =>
      'Poetic compositions designed to teach and instruct';

  @override
  String get sub_legalCodeDesc => 'Rules, statutes, and covenant regulations';

  @override
  String get sub_ritualDesc =>
      'Prescribed forms of worship and sacred ceremonies';

  @override
  String get sub_procedureDesc =>
      'Step-by-step directions and practical guidelines';

  @override
  String get sub_listInventoryDesc =>
      'Catalogs, censuses, and organized records';

  @override
  String get sub_propheticOracleDesc => 'Messages delivered on behalf of God';

  @override
  String get sub_exhortationDesc =>
      'Speeches urging moral and spiritual action';

  @override
  String get sub_wisdomTeachingDesc =>
      'Instruction on living wisely and righteously';

  @override
  String get sub_prayerDesc => 'Words addressed to God in worship or petition';

  @override
  String get sub_dialogueDesc => 'Conversations and exchanges between people';

  @override
  String get sub_epistleDesc =>
      'Written messages addressed to communities or individuals';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Revelations about the end times and God\'s plan';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Formal addresses for official or sacred occasions';

  @override
  String get sub_communityMemoryDesc =>
      'Shared recollections that preserve group identity';

  @override
  String get register_intimate => 'Intimate';

  @override
  String get register_casual => 'Informal / Casual';

  @override
  String get register_consultative => 'Consultative';

  @override
  String get register_formal => 'Formal / Official';

  @override
  String get register_ceremonial => 'Ceremonial';

  @override
  String get register_elderAuthority => 'Elder / Authority';

  @override
  String get register_religiousWorship => 'Religious / Worship';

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
  String get locale_selectLanguage => 'Language';

  @override
  String get filter_all => 'All';

  @override
  String get filter_pending => 'Pending';

  @override
  String get filter_uploaded => 'Uploaded';

  @override
  String get filter_needsCleaning => 'Needs Cleaning';

  @override
  String get filter_unclassified => 'Unclassified';

  @override
  String get filter_missingDescription => 'Missing description';

  @override
  String get detail_duration => 'Duration';

  @override
  String get detail_size => 'Size';

  @override
  String get detail_cleaning => 'Cleaning';

  @override
  String get detail_retry => 'Retry';

  @override
  String get detail_notFlagged => 'Not flagged';

  @override
  String get action_flagClean => 'Flag Clean';

  @override
  String get action_clearFlag => 'Clear Flag';

  @override
  String get projectPage_recordings => 'recordings';

  @override
  String get projectPage_hoursRecorded => 'hours recorded';

  @override
  String get projectPage_incomplete => 'no record';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings without a complete record. See which',
      one: '1 recording without a complete record. See which',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Active';

  @override
  String get recording_paused => 'Paused';

  @override
  String get recording_menuKeepsRecording =>
      'You can use the menu while you record. The recording goes on.';

  @override
  String get recording_recording => 'Recording';

  @override
  String get recording_tapToRecord => 'Tap to Record';

  @override
  String get recording_sensitivity => 'Sensitivity';

  @override
  String get recording_sensitivityLow => 'Low';

  @override
  String get recording_sensitivityMed => 'Med';

  @override
  String get recording_sensitivityHigh => 'High';

  @override
  String get recording_stopRecording => 'Stop recording';

  @override
  String get recording_stop => 'Stop and save';

  @override
  String get recording_resume => 'Continue';

  @override
  String get recording_resumeSpoken => 'Continue recording';

  @override
  String get recording_minimize => 'Minimize';

  @override
  String get recording_minimizeSpoken =>
      'Minimize. The recording keeps going while you use the app';

  @override
  String get recording_pause => 'Pause';

  @override
  String get quickRecord_subtitle => 'Classify later';

  @override
  String get quickRecord_classifyLater => 'Classify later';

  @override
  String get classify_title => 'Classify Recording';

  @override
  String get classify_action => 'Classify';

  @override
  String get classify_success => 'Recording classified';

  @override
  String get classify_register => 'Register';

  @override
  String get classify_selectRegister => 'Select register';

  @override
  String get classify_predominantHeader => 'PREDOMINANT CLASSIFICATION';

  @override
  String get classify_addAlternativeTitle =>
      'Ambiguous? Add alternative classification';

  @override
  String get classify_secondaryNote =>
      'Only the predominant classification counts toward genre time totals.';

  @override
  String get classify_secondaryGenre => 'Secondary genre';

  @override
  String get classify_secondarySubcategory => 'Secondary subcategory';

  @override
  String get classify_secondaryRegister => 'Secondary register';

  @override
  String get classify_clearAlternative => 'Clear alternative';

  @override
  String get recording_removeSecondary => 'Remove alternative classification';

  @override
  String get recording_secondaryRemoved => 'Alternative classification removed';

  @override
  String get recording_secondaryCollisionBanner =>
      'This recording\'s primary and secondary classifications are the same. Clear the secondary or change the primary to sync.';

  @override
  String get recording_clearSecondary => 'Clear secondary';

  @override
  String get recording_unclassified => 'Unclassified';

  @override
  String get recording_unclassifiedDesc => 'Recordings pending classification';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Holds recordings still waiting to be classified';

  @override
  String get recording_selectMicrophone => 'Microphone';

  @override
  String get recording_builtInMicrophone => 'Device default';

  @override
  String get recording_micPermissionNeeded =>
      'Allow the microphone to see the list.';

  @override
  String get recording_micPermissionButton => 'Allow';

  @override
  String get recording_micPermissionDenied =>
      'The microphone is blocked in the device settings.';

  @override
  String get recording_noDevicesFound =>
      'No microphone found. The device default stays.';

  @override
  String get recording_storageLowWarnTitle => 'Low space';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'About $minutes minutes of recording fit.';
  }

  @override
  String get recording_storageRefuseTitle => 'No room to record';

  @override
  String get recording_storageRefuseBody =>
      'Delete from the device what was already sent.';

  @override
  String get recording_storageNotNow => 'Not now';

  @override
  String get recording_storageFree => 'Free up space';

  @override
  String get recording_storageRecord => 'Record';

  @override
  String get recording_micBlockedTitle => 'The microphone is blocked';

  @override
  String get recording_micBlockedBody =>
      'Allow the microphone in your device settings to record.';

  @override
  String get recording_micBlockedOpenSettings => 'Open settings';

  @override
  String get recording_storageBandTitle => 'Low space.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'About $minutes minutes fit.',
      one: 'About 1 minute fits.',
      zero: 'Less than 1 minute fits.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Recording stopped due to critically low storage. Your progress has been saved.';

  @override
  String recording_savedAt(String time) {
    return 'Saved at $time';
  }

  @override
  String get recording_continuedInBackground =>
      'The recording continued in the background.';

  @override
  String get recording_cancel => 'Cancel';

  @override
  String get recording_recoverTitle => 'Recover interrupted recording?';

  @override
  String recording_recoverBody(int minutes) {
    return 'We found about $minutes min of audio from an earlier session.';
  }

  @override
  String get recording_recoverButton => 'Recover';

  @override
  String get recording_recoverDiscard => 'Discard';

  @override
  String get recording_recoverFailedLastSegment =>
      'Some audio near the end could not be read and was skipped.';

  @override
  String get recording_finishFirst => 'You\'re recording. Finish first.';

  @override
  String get recording_inProgressNotificationTitle => 'Recording in progress';

  @override
  String get recording_inProgressNotificationBody => 'Tap to return to the app';

  @override
  String get recording_finalizing => 'Finalizing recording…';

  @override
  String get recording_combiningSegments => 'Combining segments…';

  @override
  String get recording_compressingAudio => 'Compressing audio…';

  @override
  String get recording_finalizationDegradedHint =>
      'Audio quality may be reduced.';

  @override
  String get recording_notSavedTitle => 'Couldn\'t save';

  @override
  String get recording_notSavedKept =>
      'The audio was kept in «To save». You can save it from there.';

  @override
  String get recording_seeKept => 'See To save';

  @override
  String get recording_nothingKept => 'No audio was kept.';

  @override
  String get recording_recordAnew => 'Record again';

  @override
  String get recording_micRefusedWeb =>
      'The browser didn\'t let us use the microphone.';

  @override
  String get recording_micRefusedWebHint =>
      'Allow the microphone in the padlock next to the address.';

  @override
  String get recording_browserCannotKeepTitle =>
      'This browser can\'t keep the recording';

  @override
  String get recording_browserCannotKeepBody =>
      'Leave the private window, free up space on the device or use another browser.';

  @override
  String get recording_finalizationFailedBody =>
      'We tried to recover the audio but no segments were available.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'We couldn\'t finish processing this recording. It is kept in your unsaved recordings.';

  @override
  String get recording_finalizationErrorBack => 'Back';

  @override
  String get recording_discardAndReturn => 'Discard and return';

  @override
  String get recording_savingRecording => 'Saving';

  @override
  String get recording_processingYourAudio => 'Processing your audio';

  @override
  String get recording_dontCloseSaveNext =>
      'Don\'t close the app. The form opens next.';

  @override
  String get recording_stageShortFinalizing => 'FINALIZING';

  @override
  String get recording_stageShortCombining => 'COMBINING';

  @override
  String get recording_stageShortCompressing => 'COMPRESSING';

  @override
  String get recording_savedQualityReduced =>
      'Saved. The sound may have lost quality.';

  @override
  String get recording_savingPleaseWait =>
      'Saving the recording. Wait a moment.';

  @override
  String get profile_defaultMicrophone => 'Microphone';

  @override
  String get profile_systemDefault => 'Device default';

  @override
  String get profile_browserDefault => 'Browser default';

  @override
  String get error_network =>
      'Unable to reach the server. Please check your internet connection and try again.';

  @override
  String get error_secureConnection =>
      'A secure connection could not be established. Please try again later.';

  @override
  String get error_timeout =>
      'The request timed out. Please check your connection and try again.';

  @override
  String get error_invalidCredentials =>
      'Invalid email or password. Please try again.';

  @override
  String get error_userNotFound => 'No account found with that email address.';

  @override
  String get error_accountExists =>
      'An account with this email already exists.';

  @override
  String get error_emailRequired => 'Please enter your email address.';

  @override
  String get error_passwordRequired => 'Please enter your password.';

  @override
  String get error_sessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get error_profileLoadFailed =>
      'Could not load your profile. Please try again.';

  @override
  String get error_profileUpdateFailed =>
      'Could not update your profile. Please try again.';

  @override
  String get error_imageUploadFailed =>
      'Could not upload the image. Please try again.';

  @override
  String get error_notAuthenticated =>
      'You are not signed in. Please log in and try again.';

  @override
  String get error_noPermission =>
      'You don\'t have permission to perform this action.';

  @override
  String get error_generic => 'Something went wrong. Please try again later.';

  @override
  String get common_close => 'Close';

  @override
  String get storyteller_title => 'Storytellers';

  @override
  String get storyteller_singular => 'Storyteller';

  @override
  String get storyteller_addNew => 'Add storyteller';

  @override
  String get storyteller_createTitle => 'New storyteller';

  @override
  String get storyteller_editTitle => 'Edit storyteller';

  @override
  String get storyteller_speakerName => 'Name';

  @override
  String get storyteller_sex => 'Sex';

  @override
  String get storyteller_sexMale => 'Male';

  @override
  String get storyteller_sexFemale => 'Female';

  @override
  String get storyteller_age => 'Age (optional)';

  @override
  String get storyteller_location => 'Place (optional)';

  @override
  String get storyteller_dialect => 'Dialect (optional)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'I confirm that the person agreed to be recorded, with a signed form or consent spoken and recorded.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Before recording, ask for the person\'s consent: a signed form, or consent spoken aloud and recorded. Keep that record with whoever looks after the project.';

  @override
  String get storyteller_createRequiresConnection =>
      'Creating a storyteller requires an internet connection.';

  @override
  String get storyteller_deleteTitle => 'Delete storyteller?';

  @override
  String storyteller_deleteMessage(String name) {
    return '$name\'s recordings will have no storyteller.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Recordings of $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
      zero: 'No recordings yet',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Delete storyteller';

  @override
  String get storyteller_deleted => 'Storyteller deleted';

  @override
  String get storyteller_deleteFailed => 'Could not delete. Try again.';

  @override
  String get storyteller_selectHint => 'Pick a storyteller';

  @override
  String get storyteller_required => 'A storyteller is required';

  @override
  String get storyteller_searchPlaceholder => 'Search storytellers';

  @override
  String get storyteller_empty => 'No storytellers yet';

  @override
  String get storyteller_emptyDescription =>
      'Create a storyteller for the project to assign to recordings.';

  @override
  String get storyteller_offlineNoCache =>
      'No internet. Storytellers appear when you connect.';

  @override
  String get storyteller_searchByNameOrPlace => 'Search by name or place';

  @override
  String get storyteller_recent => 'Recent';

  @override
  String get storyteller_all => 'Everyone';

  @override
  String get storyteller_newOne => 'New storyteller';

  @override
  String get storyteller_ageValidator => 'Write an age between 1 and 120.';

  @override
  String get storyteller_howToRecordConsent => 'How to record consent';

  @override
  String get storyteller_gotIt => 'Got it';

  @override
  String get storyteller_dialectHint => 'E.g. Kaingang from Paraná';

  @override
  String get storyteller_nameHint => 'E.g. Dona Iraci';

  @override
  String get storyteller_ageHint => 'E.g. 72';

  @override
  String get storyteller_locationHint => 'E.g. Rio das Cobras';

  @override
  String get storyteller_saved => 'Storyteller saved';

  @override
  String storyteller_ageYearsShort(int age) {
    return '${age}y';
  }

  @override
  String get filters_sheetTitle => 'Filter';

  @override
  String filters_removeFilter(String name) {
    return 'Remove the filter $name';
  }

  @override
  String get filters_sectionStatus => 'Status on this device';

  @override
  String get filters_sectionStatusHint =>
      'Narrows the recordings already on screen. Works offline.';

  @override
  String get filters_sectionGenre => 'Genre';

  @override
  String get filters_sectionStoryteller => 'Storyteller';

  @override
  String get filters_sectionUser => 'Recorded by';

  @override
  String get filters_sectionPendency => 'What the server says is missing';

  @override
  String get filters_sectionPendencyHint =>
      'Asks the server which recordings still need details. Needs a connection.';

  @override
  String get filter_apply => 'Apply';

  @override
  String get filter_reset => 'Reset';

  @override
  String get filter_clearAll => 'Clear all';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filters',
      one: '1 filter',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Any user';

  @override
  String get filter_userSearchHint => 'Search by name or email';

  @override
  String filter_userYou(String email) {
    return 'You · $email';
  }

  @override
  String get filter_storytellerAll => 'Any storyteller';

  @override
  String get filter_genreAll => 'Any genre';

  @override
  String get filter_pendencyAll => 'Any field';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Subcategory of $genre';
  }

  @override
  String get filters_anySubcategory => 'Any';

  @override
  String get filters_otherStoryteller => 'Other';

  @override
  String get filters_anyStoryteller => 'Anyone';

  @override
  String get filters_searchOtherStoryteller => 'Search for another storyteller';

  @override
  String get filters_anyone => 'Anyone';

  @override
  String get filters_onlyNeedsCleaning => 'Only the ones marked for cleaning';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count recordings',
      one: 'See 1 recording',
      zero: 'See $count recordings',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'See recordings';

  @override
  String get detail_recordedBy => 'Recorded by';

  @override
  String get detail_storyteller => 'Storyteller';

  @override
  String get recording_unknownUser => 'Unknown user';

  @override
  String get common_ok => 'OK';

  @override
  String get invite_title => 'Invite Member';

  @override
  String get invite_roleMember => 'Member';

  @override
  String get invite_roleManager => 'Manager';

  @override
  String get invite_sendInvite => 'Send Invite';

  @override
  String get invite_nameOrEmail => 'Name or email';

  @override
  String get invite_atLeastTwo => 'Type at least 2 letters.';

  @override
  String get invite_nobodyFound =>
      'Nobody with that name has an account in the app.';

  @override
  String get invite_who => 'Who';

  @override
  String get invite_change => 'Change';

  @override
  String get invite_joinsAs => 'Joins as';

  @override
  String get invite_managerCan =>
      'A manager can also invite, remove people from the team and edit the project.';

  @override
  String get invite_failed => 'Could not invite. Try again.';

  @override
  String get invite_onlyAccounts =>
      'Only people who already have an account in the app appear. Type at least 2 letters.';

  @override
  String get recording_recoveryInProgress => 'Recovering…';

  @override
  String get recording_recoveryFailed => 'Recovery failed';

  @override
  String get recording_recoverySessionNotFound => 'Session not found';

  @override
  String get recording_recoveryNoAudio => 'No audio to recover';

  @override
  String get recording_recoveryConcatFailed => 'Concatenation failed';

  @override
  String get a11y_startRecording => 'Start recording';

  @override
  String get a11y_createProject => 'Create project';

  @override
  String get a11y_playAudio => 'Play audio';

  @override
  String get a11y_pauseAudio => 'Pause audio';

  @override
  String get a11y_minimapScrubber =>
      'Audio overview. Tap or drag to navigate to a position.';

  @override
  String a11y_tabLabel(String label) {
    return '$label tab';
  }

  @override
  String get profile_adminBadge => 'Manages the platform';

  @override
  String get profile_setYourName => 'Set your name';

  @override
  String get profile_changePhoto => 'Change photo';

  @override
  String get profile_edit => 'Edit';

  @override
  String get profile_inviteAcceptFailed => 'Failed to accept invite';

  @override
  String get profile_inviteDeclineFailed => 'Failed to decline invite';

  @override
  String get profile_typeDeleteWord => 'DELETE';

  @override
  String trim_splitError(String error) {
    return 'Error splitting: $error';
  }

  @override
  String get error_serverFailure =>
      'The server could not complete the request. Please try again.';

  @override
  String get error_importNoBytes =>
      'This file is empty and cannot be imported.';

  @override
  String get error_ffmpegProcessingFailed => 'Audio processing failed.';

  @override
  String get error_downloadFailed => 'Download failed.';

  @override
  String get projectSettings_noInternet => 'No internet';

  @override
  String get projectSettings_noInternetDescription =>
      'The project opens when the internet is back.';

  @override
  String get recording_noAudioAvailable => 'No audio available';

  @override
  String get recording_noPendingUploads => 'No pending uploads';

  @override
  String get recording_uploadQueue => 'Upload Queue';

  @override
  String get recording_previewSelection => 'Preview Selection';

  @override
  String get recording_stopPreview => 'Stop Preview';

  @override
  String get recording_audioLoadFailed => 'Failed to load audio';

  @override
  String get status_offlineNotice =>
      'No internet. Sending continues when it is back.';

  @override
  String get status_noProject => 'No project assigned.';

  @override
  String get status_noProjectSubtitle =>
      'You haven\'t been added to any project yet. Please contact your administrator and wait to be assigned.';

  @override
  String get a11y_recordingInProgress => 'Recording in progress, tap to pause';

  @override
  String get a11y_recordingPaused => 'Recording paused, tap to resume';

  @override
  String get recording_audioFileNotFound => 'Audio file not found';

  @override
  String trim_segmentRemoved(int index) {
    return 'Segment $index — removed';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Segment $index of $total';
  }

  @override
  String get recovery_interruptedTitle => 'Interrupted recordings';

  @override
  String recovery_startedAt(String time) {
    return 'Started at $time';
  }

  @override
  String get recovery_resume => 'Resume';

  @override
  String get recovery_save => 'Save';

  @override
  String get recovery_discard => 'Discard';

  @override
  String get recovery_confirmDiscardTitle => 'Discard recording?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration of audio will be permanently deleted.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrupted recordings — tap to resume',
      one: '1 interrupted recording — tap to resume',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unsaved recordings',
      one: '1 unsaved recording',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Latest · $duration · $time';
  }

  @override
  String get recovery_review => 'Review';

  @override
  String get recovery_unsavedTitle => 'Unsaved recordings';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings to review',
      one: '1 recording to review',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Discard all';

  @override
  String get recovery_discardAllTitle => 'Discard all recordings?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings will be permanently deleted.',
      one: '1 recording will be permanently deleted.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'NEW';

  @override
  String get recovery_mostRecent => 'Most recent';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Recording $number';
  }

  @override
  String get format_yesterday => 'Yesterday';

  @override
  String get recovery_backToList => 'Not now';

  @override
  String get upload_inProgressNotificationTitle => 'Uploading recording';

  @override
  String get upload_inProgressNotificationBody =>
      'Sending audio in the background';

  @override
  String get upload_completeNotificationTitle => 'Upload complete';

  @override
  String get upload_failedNotificationTitle => 'Upload failed';

  @override
  String get liveActivity_recordingStatus => 'Recording';

  @override
  String get liveActivity_uploadingStatus => 'Uploading';

  @override
  String get recording_completeFicha => 'Complete details';

  @override
  String get recording_completeFichaTitle => 'Complete the details';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count details are still open. Fill them in now, or come back to them later.',
      one: '1 detail is still open. Fill it in now, or come back to it later.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Start';

  @override
  String get recording_completeFichaContinue => 'Continue';

  @override
  String get recording_pendencyClassification => 'No classification';

  @override
  String get recording_pendencyClassificationContext =>
      'Genre and register say what kind of story this is.';

  @override
  String get recording_pendencyDescription => 'Description too short';

  @override
  String get recording_pendencyDescriptionContext =>
      'A few words about what happens in the recording.';

  @override
  String get recording_pendencyStoryteller => 'No storyteller';

  @override
  String get recording_pendencyStorytellerContext => 'Who tells this story.';

  @override
  String get trim_excludeRange => 'Exclude stretch';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'The server refused the edited audio ($reason). The earlier audio is still published.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'The server refused the edited audio. The earlier audio is still published.';

  @override
  String get recording_uploadRefusedMessage =>
      'The upload was refused. You can try again.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'the audio did not reach the server';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'the audio size does not match the recorded size';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'the audio content arrived different from what was sent';

  @override
  String get recordings_viewAll => 'All';

  @override
  String get recordings_viewMissing => 'Missing something';

  @override
  String recordings_viewMissingCount(int count) {
    return 'Missing something · $count';
  }

  @override
  String get recordings_viewWaiting => 'Waiting';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Waiting · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting to be sent',
      one: '$count waiting to be sent',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Retry all';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown of $total recordings',
      one: '$shown of 1 recording',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filter on: $list. Change';
  }

  @override
  String get recordings_filterCleaning => 'marked for cleaning';

  @override
  String recordings_missingLine(String list) {
    return 'Missing: $list';
  }

  @override
  String get recordings_missingGenre => 'genre';

  @override
  String get recordings_missingRegister => 'how it was spoken';

  @override
  String get recordings_missingStoryteller => 'storyteller';

  @override
  String get recordings_missingDescription => 'description';

  @override
  String get recordings_missingOffline =>
      'You need internet to see what is missing.';

  @override
  String get recordings_missingFailed =>
      'Couldn\'t see what is missing right now.';

  @override
  String get recordings_seeAll => 'See all';

  @override
  String get recordings_missingRest => 'You need internet to see the rest.';

  @override
  String get recordings_missingFailedRest =>
      'Couldn\'t see the rest right now.';

  @override
  String get profile_leavePendingTitle =>
      'There are still recordings on this device';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count recordings have not been sent yet. They are kept here and only continue when you sign in on this device again.',
      one:
          '1 recording has not been sent yet. It is kept here and only continues when you sign in on this device again.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count recordings have not been saved yet. They are kept here and only continue when you sign in on this device again.',
      one:
          '1 recording has not been saved yet. It is kept here and only continues when you sign in on this device again.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent recordings have not been sent yet',
      one: '1 recording has not been sent yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved have not been saved',
      one: '1 has not been saved',
    );
    return '$_temp0 and $_temp1. They are kept here and only continue when you sign in on this device again.';
  }

  @override
  String get profile_leaveAnyway => 'Log out anyway';

  @override
  String get paraSalvar_mostRecent => 'most recent';

  @override
  String get paraSalvar_continue => 'Continue recording';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'To save';

  @override
  String get paraSalvar_sentence =>
      'They stay on this device until you say who told them.';

  @override
  String get paraSalvar_sentenceWeb =>
      'They stay in this browser until you say who told them.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard the $count recordings?',
      one: 'Discard the recording?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'This can\'t be undone.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings discarded',
      one: 'Recording discarded',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'About';

  @override
  String get recording_fileDetails => 'File details';

  @override
  String get recording_recordedOn => 'Recorded on';

  @override
  String get recording_part => 'Part';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index of $count';
  }

  @override
  String get recording_splitOrigin => 'Split from';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Also classified as $classification';
  }

  @override
  String get recording_secondClassification => 'Another classification';

  @override
  String get recording_secondChange => 'Change';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Besides $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Subcategory';

  @override
  String get recording_spaceKeyHint => 'Space bar: play or pause';

  @override
  String get recording_needsTitle => 'Missing';

  @override
  String get recording_needNameTaken =>
      'A recording with this name already exists.';

  @override
  String get recording_needDescriptionShort =>
      'Write a little more in the description to send it.';

  @override
  String get recording_needSendStopped =>
      'Sending stopped after several tries.';

  @override
  String get recording_needAudioRefused =>
      'The project did not accept the audio.';

  @override
  String get recording_needEditedAudioRefused =>
      'The project did not accept the edited audio. The previous one stays in the project.';

  @override
  String get recording_needAudioGone =>
      'The audio of this recording is no longer on this device.';

  @override
  String get recording_needSecondaryEqual =>
      'The other classification is the same as the main one.';

  @override
  String get recording_needDetailsNotSent =>
      'The change to the details was not sent.';

  @override
  String get recording_needRename => 'Change the name';

  @override
  String get recording_needWriteDescription => 'Write description';

  @override
  String get recording_needRemoveSecondary => 'Remove the other';

  @override
  String get recording_needEditAgain => 'Edit again';

  @override
  String get recording_fichaIncomplete => 'Details incomplete';

  @override
  String get recording_fichaSign => 'Details';
}
