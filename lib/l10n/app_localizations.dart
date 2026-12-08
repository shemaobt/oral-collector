import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_tpi.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ko'),
    Locale('pt'),
    Locale('sw'),
    Locale('tpi'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Oral Collector'**
  String get appTitle;

  /// No description provided for @nav_home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get nav_home;

  /// No description provided for @nav_record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get nav_record;

  /// No description provided for @nav_recordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get nav_recordings;

  /// No description provided for @nav_projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get nav_projects;

  /// No description provided for @nav_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get nav_profile;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get common_resume;

  /// No description provided for @common_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get common_undo;

  /// No description provided for @common_undoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not undo.'**
  String get common_undoFailed;

  /// No description provided for @common_undoKept.
  ///
  /// In en, this message translates to:
  /// **'The recording is back. It is in “To save”.'**
  String get common_undoKept;

  /// No description provided for @common_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get common_back;

  /// No description provided for @common_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get common_discard;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get common_remove;

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// No description provided for @common_next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get common_next;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @projectHours_noInternetDescription.
  ///
  /// In en, this message translates to:
  /// **'The hours appear when the internet is back.'**
  String get projectHours_noInternetDescription;

  /// No description provided for @projectHours_loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the hours.'**
  String get projectHours_loadFailed;

  /// No description provided for @projectHours_title.
  ///
  /// In en, this message translates to:
  /// **'Hours by subcategory'**
  String get projectHours_title;

  /// No description provided for @projectHours_lead.
  ///
  /// In en, this message translates to:
  /// **'How much has been recorded in each kind of story.'**
  String get projectHours_lead;

  /// No description provided for @projectHours_recordings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording} other{{count} recordings}}'**
  String projectHours_recordings(int count);

  /// No description provided for @projectHours_none.
  ///
  /// In en, this message translates to:
  /// **'No recordings yet'**
  String get projectHours_none;

  /// No description provided for @common_move.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get common_move;

  /// No description provided for @common_invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get common_invite;

  /// No description provided for @common_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get common_download;

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @common_untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get common_untitled;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get common_loading;

  /// Spoken by screen readers when a thin line starts running over a screen that is checking the server again.
  ///
  /// In en, this message translates to:
  /// **'Updating'**
  String get common_updating;

  /// No description provided for @auth_oralCollector.
  ///
  /// In en, this message translates to:
  /// **'Oral Collector'**
  String get auth_oralCollector;

  /// No description provided for @auth_heroTagline.
  ///
  /// In en, this message translates to:
  /// **'Preserve voices. Share stories.'**
  String get auth_heroTagline;

  /// No description provided for @auth_welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get auth_welcomeBack;

  /// No description provided for @auth_signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue collecting stories.'**
  String get auth_signInSubtitle;

  /// No description provided for @auth_failCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get auth_failCredentialsTitle;

  /// No description provided for @auth_failCredentialsBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get auth_failCredentialsBody;

  /// No description provided for @auth_failNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the server.'**
  String get auth_failNetworkTitle;

  /// No description provided for @auth_failNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get auth_failNetworkBody;

  /// No description provided for @auth_failTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'The request timed out.'**
  String get auth_failTimeoutTitle;

  /// No description provided for @auth_failTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get auth_failTimeoutBody;

  /// No description provided for @auth_failOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get auth_failOtherTitle;

  /// No description provided for @auth_failOtherBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again later.'**
  String get auth_failOtherBody;

  /// No description provided for @auth_failSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create your account.'**
  String get auth_failSignupTitle;

  /// No description provided for @auth_failSignupBody.
  ///
  /// In en, this message translates to:
  /// **'Check your details and try again.'**
  String get auth_failSignupBody;

  /// No description provided for @auth_failAccountExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get auth_failAccountExistsTitle;

  /// No description provided for @auth_signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join the story collectors.'**
  String get auth_signUpSubtitle;

  /// No description provided for @auth_backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get auth_backToSignIn;

  /// No description provided for @auth_emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_emailLabel;

  /// No description provided for @auth_emailHint.
  ///
  /// In en, this message translates to:
  /// **'your@email.com'**
  String get auth_emailHint;

  /// No description provided for @auth_emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email.'**
  String get auth_emailRequired;

  /// No description provided for @auth_emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email.'**
  String get auth_emailInvalid;

  /// No description provided for @auth_passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_passwordLabel;

  /// No description provided for @auth_passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get auth_passwordHint;

  /// No description provided for @auth_passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get auth_passwordRequired;

  /// No description provided for @auth_passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get auth_passwordTooShort;

  /// No description provided for @auth_showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get auth_showPassword;

  /// No description provided for @auth_hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get auth_hidePassword;

  /// No description provided for @auth_showPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get auth_showPasswordLabel;

  /// No description provided for @auth_hidePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get auth_hidePasswordLabel;

  /// No description provided for @auth_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get auth_nameLabel;

  /// No description provided for @auth_nameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get auth_nameHint;

  /// No description provided for @auth_nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your display name.'**
  String get auth_nameRequired;

  /// No description provided for @auth_signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get auth_signIn;

  /// No description provided for @auth_signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get auth_signingIn;

  /// No description provided for @auth_createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get auth_createAccount;

  /// No description provided for @auth_creatingAccount.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get auth_creatingAccount;

  /// No description provided for @auth_haveAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Have an account? Sign in'**
  String get auth_haveAccountSignIn;

  /// No description provided for @auth_forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get auth_forgotPassword;

  /// No description provided for @auth_forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a link to your email.'**
  String get auth_forgotPasswordSubtitle;

  /// No description provided for @auth_sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get auth_sendResetLink;

  /// No description provided for @auth_sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get auth_sending;

  /// No description provided for @auth_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get auth_saving;

  /// No description provided for @auth_checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get auth_checkYourEmail;

  /// No description provided for @auth_resetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}.'**
  String auth_resetEmailSent(String email);

  /// No description provided for @auth_resendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get auth_resendEmail;

  /// No description provided for @auth_newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get auth_newPassword;

  /// No description provided for @auth_resetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the password you will use to sign in.'**
  String get auth_resetPasswordSubtitle;

  /// No description provided for @auth_resetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get auth_resetPasswordButton;

  /// No description provided for @auth_resetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Now sign in with your new password.'**
  String get auth_resetSuccess;

  /// No description provided for @auth_passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get auth_passwordChanged;

  /// No description provided for @auth_invalidResetLink.
  ///
  /// In en, this message translates to:
  /// **'This link is no longer valid'**
  String get auth_invalidResetLink;

  /// No description provided for @auth_invalidResetLinkMessage.
  ///
  /// In en, this message translates to:
  /// **'It expired or was already used.'**
  String get auth_invalidResetLinkMessage;

  /// No description provided for @auth_requestNewLink.
  ///
  /// In en, this message translates to:
  /// **'Ask for another link'**
  String get auth_requestNewLink;

  /// No description provided for @auth_deadLinkSign.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work'**
  String get auth_deadLinkSign;

  /// No description provided for @home_switchProject.
  ///
  /// In en, this message translates to:
  /// **'Switch project'**
  String get home_switchProject;

  /// No description provided for @home_switchProjectNamed.
  ///
  /// In en, this message translates to:
  /// **'Project {name}. Switch project'**
  String home_switchProjectNamed(String name);

  /// No description provided for @profile_openFor.
  ///
  /// In en, this message translates to:
  /// **'Profile of {name}'**
  String profile_openFor(String name);

  /// No description provided for @home_genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get home_genres;

  /// No description provided for @home_latestRecordings.
  ///
  /// In en, this message translates to:
  /// **'Latest recordings'**
  String get home_latestRecordings;

  /// No description provided for @home_seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get home_seeAll;

  /// No description provided for @home_tableRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get home_tableRecording;

  /// No description provided for @home_tableWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get home_tableWhen;

  /// No description provided for @home_tableState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get home_tableState;

  /// No description provided for @home_inviteAsMember.
  ///
  /// In en, this message translates to:
  /// **'Invitation to join as a member'**
  String get home_inviteAsMember;

  /// No description provided for @home_inviteAsManager.
  ///
  /// In en, this message translates to:
  /// **'Invitation to join as a manager'**
  String get home_inviteAsManager;

  /// No description provided for @home_needsDoing.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get home_needsDoing;

  /// No description provided for @home_toSave.
  ///
  /// In en, this message translates to:
  /// **'to save'**
  String get home_toSave;

  /// No description provided for @home_notSent.
  ///
  /// In en, this message translates to:
  /// **'not sent'**
  String get home_notSent;

  /// No description provided for @home_notFinished.
  ///
  /// In en, this message translates to:
  /// **'did not finish sending'**
  String get home_notFinished;

  /// No description provided for @home_resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolve'**
  String get home_resolve;

  /// No description provided for @home_incomplete.
  ///
  /// In en, this message translates to:
  /// **'without a complete record'**
  String get home_incomplete;

  /// No description provided for @home_complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get home_complete;

  /// No description provided for @home_offline.
  ///
  /// In en, this message translates to:
  /// **'No internet. What you record stays here.'**
  String get home_offline;

  /// No description provided for @home_waitingInternet.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting for internet'**
  String home_waitingInternet(int count);

  /// No description provided for @home_waitingWifi.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting for Wi-Fi'**
  String home_waitingWifi(int count);

  /// Home when nothing is held on the device and the projects could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Could not load the project.'**
  String get home_loadFailed;

  /// No description provided for @home_noProject.
  ///
  /// In en, this message translates to:
  /// **'You are not in a project yet'**
  String get home_noProject;

  /// No description provided for @home_noProjectAskInvite.
  ///
  /// In en, this message translates to:
  /// **'Ask whoever looks after the project to invite you.'**
  String get home_noProjectAskInvite;

  /// No description provided for @home_noProjectAcceptInvite.
  ///
  /// In en, this message translates to:
  /// **'Accept the invitation to begin.'**
  String get home_noProjectAcceptInvite;

  /// No description provided for @home_noProjectCreateOrAsk.
  ///
  /// In en, this message translates to:
  /// **'Create a project or ask for an invitation.'**
  String get home_noProjectCreateOrAsk;

  /// No description provided for @nav_recordOffNoProject.
  ///
  /// In en, this message translates to:
  /// **'Record, off: you are not in a project yet'**
  String get nav_recordOffNoProject;

  /// No description provided for @nav_recordingBand.
  ///
  /// In en, this message translates to:
  /// **'Recording · {time}'**
  String nav_recordingBand(String time);

  /// No description provided for @nav_recordingBandSpoken.
  ///
  /// In en, this message translates to:
  /// **'Recording, {hours, plural, =0{} =1{1 hour, } other{{hours} hours, }}{minutes, plural, =1{1 minute} other{{minutes} minutes}} and {seconds, plural, =1{1 second} other{{seconds} seconds}}. Back to the recording'**
  String nav_recordingBandSpoken(int hours, int minutes, int seconds);

  /// No description provided for @nav_recordingDiscSpoken.
  ///
  /// In en, this message translates to:
  /// **'Recording. Back to the recording'**
  String get nav_recordingDiscSpoken;

  /// No description provided for @format_spokenHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String format_spokenHours(int count);

  /// No description provided for @format_spokenMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String format_spokenMinutes(int count);

  /// No description provided for @format_spokenHoursAndMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} and {minutes}'**
  String format_spokenHoursAndMinutes(Object hours, Object minutes);

  /// No description provided for @home_noGenres.
  ///
  /// In en, this message translates to:
  /// **'This project has no genres yet.'**
  String get home_noGenres;

  /// No description provided for @stats_recordings.
  ///
  /// In en, this message translates to:
  /// **'recordings'**
  String get stats_recordings;

  /// No description provided for @stats_recorded.
  ///
  /// In en, this message translates to:
  /// **'recorded'**
  String get stats_recorded;

  /// No description provided for @stats_members.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get stats_members;

  /// No description provided for @project_switchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Project'**
  String get project_switchTitle;

  /// No description provided for @project_viewProject.
  ///
  /// In en, this message translates to:
  /// **'View project'**
  String get project_viewProject;

  /// No description provided for @project_viewProjectHint.
  ///
  /// In en, this message translates to:
  /// **'Storytellers, team and numbers'**
  String get project_viewProjectHint;

  /// No description provided for @project_projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get project_projects;

  /// No description provided for @project_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your collections'**
  String get project_subtitle;

  /// No description provided for @project_noProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get project_noProjectsTitle;

  /// No description provided for @project_noProjectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first project to start collecting oral stories.'**
  String get project_noProjectsSubtitle;

  /// No description provided for @project_newProject.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get project_newProject;

  /// No description provided for @project_projectNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the project name.'**
  String get project_projectNameRequired;

  /// No description provided for @project_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get project_description;

  /// No description provided for @project_descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What this project is about'**
  String get project_descriptionHint;

  /// No description provided for @project_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get project_language;

  /// No description provided for @project_selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose the language'**
  String get project_selectLanguage;

  /// No description provided for @project_createProject.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get project_createProject;

  /// No description provided for @project_languageRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the project\'s language.'**
  String get project_languageRequired;

  /// No description provided for @project_created.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get project_created;

  /// No description provided for @project_selectLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get project_selectLanguageTitle;

  /// No description provided for @project_addLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'New language'**
  String get project_addLanguageTitle;

  /// No description provided for @project_addLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t find the language? Write the name and the code.'**
  String get project_addLanguageSubtitle;

  /// No description provided for @project_languageName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get project_languageName;

  /// No description provided for @project_languageNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the language name.'**
  String get project_languageNameRequired;

  /// No description provided for @project_languageCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get project_languageCode;

  /// No description provided for @project_languageCodeHint.
  ///
  /// In en, this message translates to:
  /// **'E.g.: kos'**
  String get project_languageCodeHint;

  /// No description provided for @project_languageCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'1 to 3 letters.'**
  String get project_languageCodeHelp;

  /// No description provided for @project_languageCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the code.'**
  String get project_languageCodeRequired;

  /// No description provided for @project_languageCodeTooLong.
  ///
  /// In en, this message translates to:
  /// **'The code has 1 to 3 letters.'**
  String get project_languageCodeTooLong;

  /// No description provided for @project_addLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get project_addLanguage;

  /// No description provided for @project_noLanguagesFound.
  ///
  /// In en, this message translates to:
  /// **'No language with that name.'**
  String get project_noLanguagesFound;

  /// No description provided for @project_addNewLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add another language'**
  String get project_addNewLanguage;

  /// No description provided for @project_addAsNewLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add «{query}»'**
  String project_addAsNewLanguage(String query);

  /// No description provided for @project_searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search language'**
  String get project_searchLanguages;

  /// No description provided for @projectSettings_updated.
  ///
  /// In en, this message translates to:
  /// **'Project updated'**
  String get projectSettings_updated;

  /// No description provided for @projectSettings_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get projectSettings_edit;

  /// No description provided for @projectSettings_editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit project'**
  String get projectSettings_editTitle;

  /// No description provided for @projectSettings_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get projectSettings_saveFailed;

  /// No description provided for @projectSettings_team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get projectSettings_team;

  /// No description provided for @projectSettings_takeOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Take out of the team?'**
  String get projectSettings_takeOutTitle;

  /// No description provided for @projectSettings_takeOutMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer sees the project.'**
  String projectSettings_takeOutMessage(String name);

  /// No description provided for @projectSettings_memberLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left the team'**
  String projectSettings_memberLeft(String name);

  /// No description provided for @projectSettings_takeOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not take them out. Try again.'**
  String get projectSettings_takeOutFailed;

  /// No description provided for @projectSettings_teamEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no one in the team yet.'**
  String get projectSettings_teamEmpty;

  /// No description provided for @projectSettings_teamOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet. The team appears when you connect.'**
  String get projectSettings_teamOffline;

  /// No description provided for @projectSettings_teamLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the team.'**
  String get projectSettings_teamLoadFailed;

  /// No description provided for @projectSettings_memberYou.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String projectSettings_memberYou(String name);

  /// No description provided for @projectSettings_takeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get projectSettings_takeOut;

  /// No description provided for @projectSettings_takeOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Take {name} out of the team'**
  String projectSettings_takeOutLabel(String name);

  /// No description provided for @projectSettings_inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invite sent successfully'**
  String get projectSettings_inviteSent;

  /// No description provided for @recording_selectGenre.
  ///
  /// In en, this message translates to:
  /// **'Select Genre'**
  String get recording_selectGenre;

  /// No description provided for @recording_selectRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the speech register'**
  String get recording_selectRegisterSubtitle;

  /// No description provided for @recording_recordingStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Capture your story'**
  String get recording_recordingStepSubtitle;

  /// No description provided for @recording_reviewStep.
  ///
  /// In en, this message translates to:
  /// **'Review Recording'**
  String get recording_reviewStep;

  /// No description provided for @recording_reviewStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen and save'**
  String get recording_reviewStepSubtitle;

  /// No description provided for @recording_noSubcategories.
  ///
  /// In en, this message translates to:
  /// **'No subcategories available'**
  String get recording_noSubcategories;

  /// No description provided for @recording_titleHint.
  ///
  /// In en, this message translates to:
  /// **'Recording title'**
  String get recording_titleHint;

  /// No description provided for @recording_descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe this recording'**
  String get recording_descriptionHint;

  /// No description provided for @recording_descriptionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please describe this recording in at least {count} characters'**
  String recording_descriptionTooShort(int count);

  /// No description provided for @recording_titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Title cannot be empty'**
  String get recording_titleRequired;

  /// No description provided for @recording_title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recording_title;

  /// No description provided for @recording_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get recording_description;

  /// No description provided for @recording_editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get recording_editDetails;

  /// No description provided for @recording_editAudio.
  ///
  /// In en, this message translates to:
  /// **'Edit audio'**
  String get recording_editAudio;

  /// No description provided for @recording_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get recording_name;

  /// No description provided for @recording_narratorChange.
  ///
  /// In en, this message translates to:
  /// **'Storyteller: {name}. Change'**
  String recording_narratorChange(String name);

  /// No description provided for @recording_descriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What this recording is about'**
  String get recording_descriptionPlaceholder;

  /// No description provided for @recording_nameTaken.
  ///
  /// In en, this message translates to:
  /// **'There is already a recording with this name. Choose another.'**
  String get recording_nameTaken;

  /// No description provided for @recording_descriptionTooShortToSend.
  ///
  /// In en, this message translates to:
  /// **'Write a little more to send it.'**
  String get recording_descriptionTooShortToSend;

  /// No description provided for @recording_detailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Details saved'**
  String get recording_detailsSaved;

  /// No description provided for @recording_saveRecording.
  ///
  /// In en, this message translates to:
  /// **'Save Recording'**
  String get recording_saveRecording;

  /// No description provided for @recording_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recording_discard;

  /// No description provided for @recording_discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard Recording?'**
  String get recording_discardTitle;

  /// No description provided for @recording_discardMessage.
  ///
  /// In en, this message translates to:
  /// **'This recording will be permanently deleted.'**
  String get recording_discardMessage;

  /// No description provided for @recording_saved.
  ///
  /// In en, this message translates to:
  /// **'Recording saved'**
  String get recording_saved;

  /// No description provided for @saveForm_whoTold.
  ///
  /// In en, this message translates to:
  /// **'Who told it?'**
  String get saveForm_whoTold;

  /// No description provided for @saveForm_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard recording'**
  String get saveForm_discard;

  /// No description provided for @saveForm_discarded.
  ///
  /// In en, this message translates to:
  /// **'Recording discarded'**
  String get saveForm_discarded;

  /// No description provided for @recording_newPartDiscarded.
  ///
  /// In en, this message translates to:
  /// **'New part discarded'**
  String get recording_newPartDiscarded;

  /// No description provided for @saveForm_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get saveForm_later;

  /// No description provided for @saveForm_laterSpoken.
  ///
  /// In en, this message translates to:
  /// **'Later. The recording waits in «to save»'**
  String get saveForm_laterSpoken;

  /// Shown at the end of the description label on the web save page.
  ///
  /// In en, this message translates to:
  /// **'at least {count} letters'**
  String saveForm_descriptionHint(int count);

  /// No description provided for @saveForm_theRecording.
  ///
  /// In en, this message translates to:
  /// **'The recording'**
  String get saveForm_theRecording;

  /// Under the player on the web save page, e.g. «Gravada hoje, 14:32».
  ///
  /// In en, this message translates to:
  /// **'Recorded {when}'**
  String saveForm_recordedWhen(String when);

  /// No description provided for @saveForm_saveAndSend.
  ///
  /// In en, this message translates to:
  /// **'Save and send'**
  String get saveForm_saveAndSend;

  /// No description provided for @saveForm_sendsToProject.
  ///
  /// In en, this message translates to:
  /// **'Once saved, it goes straight to the project.'**
  String get saveForm_sendsToProject;

  /// No description provided for @saveForm_closeTabHint.
  ///
  /// In en, this message translates to:
  /// **'If you close the tab, you can carry on later in Recordings.'**
  String get saveForm_closeTabHint;

  /// No description provided for @saveForm_sendStopped.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped at {percent}%. The audio is kept in this browser.'**
  String saveForm_sendStopped(int percent);

  /// No description provided for @saveForm_sendDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Upload discarded'**
  String get saveForm_sendDiscarded;

  /// No description provided for @saveForm_savedAndSent.
  ///
  /// In en, this message translates to:
  /// **'Recording saved and sent'**
  String get saveForm_savedAndSent;

  /// No description provided for @saveForm_titleTaken.
  ///
  /// In en, this message translates to:
  /// **'A recording with that name already exists. Choose another.'**
  String get saveForm_titleTaken;

  /// No description provided for @saveForm_genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get saveForm_genre;

  /// No description provided for @saveForm_speech.
  ///
  /// In en, this message translates to:
  /// **'How the speech was'**
  String get saveForm_speech;

  /// No description provided for @saveForm_subcategoryOf.
  ///
  /// In en, this message translates to:
  /// **'Subcategory of {genre}'**
  String saveForm_subcategoryOf(String genre);

  /// No description provided for @saveForm_incompleteNote.
  ///
  /// In en, this message translates to:
  /// **'Without the full classification, the recording stays in «Missing something» until you complete it.'**
  String get saveForm_incompleteNote;

  /// No description provided for @saveForm_titleOptional.
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get saveForm_titleOptional;

  /// No description provided for @saveForm_laterWebSpoken.
  ///
  /// In en, this message translates to:
  /// **'Later. The recording waits in «to save», in this browser'**
  String get saveForm_laterWebSpoken;

  /// No description provided for @saveForm_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get saveForm_other;

  /// No description provided for @saveForm_otherPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose another person'**
  String get saveForm_otherPerson;

  /// No description provided for @saveForm_stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String saveForm_stepOf(int step, int total);

  /// No description provided for @saveForm_recordedNow.
  ///
  /// In en, this message translates to:
  /// **'recorded just now'**
  String get saveForm_recordedNow;

  /// No description provided for @saveForm_keptWhen.
  ///
  /// In en, this message translates to:
  /// **'kept {when}'**
  String saveForm_keptWhen(String when);

  /// No description provided for @saveForm_whatAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get saveForm_whatAbout;

  /// No description provided for @saveForm_whatAboutRecording.
  ///
  /// In en, this message translates to:
  /// **'What is the recording about?'**
  String get saveForm_whatAboutRecording;

  /// No description provided for @saveForm_aboutExample.
  ///
  /// In en, this message translates to:
  /// **'E.g.: Seu Joaquim remembers when the village moved.'**
  String get saveForm_aboutExample;

  /// No description provided for @recording_fichaComplete.
  ///
  /// In en, this message translates to:
  /// **'Details complete'**
  String get recording_fichaComplete;

  /// No description provided for @recording_fichaOnlyThisLeft.
  ///
  /// In en, this message translates to:
  /// **'{recording}. Only this is missing from the details.'**
  String recording_fichaOnlyThisLeft(String recording);

  /// No description provided for @recording_fichaOf.
  ///
  /// In en, this message translates to:
  /// **'{recording}.'**
  String recording_fichaOf(String recording);

  /// No description provided for @saveForm_whatGenre.
  ///
  /// In en, this message translates to:
  /// **'What genre is it?'**
  String get saveForm_whatGenre;

  /// No description provided for @saveForm_whatKind.
  ///
  /// In en, this message translates to:
  /// **'What kind of {genre} is it?'**
  String saveForm_whatKind(String genre);

  /// No description provided for @saveForm_howWasSpeech.
  ///
  /// In en, this message translates to:
  /// **'How was the speech?'**
  String get saveForm_howWasSpeech;

  /// No description provided for @saveForm_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saveForm_saved;

  /// No description provided for @saveForm_laterSavedSpoken.
  ///
  /// In en, this message translates to:
  /// **'Later. The recording is already saved and waits in «Missing something»'**
  String get saveForm_laterSavedSpoken;

  /// No description provided for @saveForm_atLeastLetters.
  ///
  /// In en, this message translates to:
  /// **'At least {count} letters.'**
  String saveForm_atLeastLetters(int count);

  /// No description provided for @saveForm_lettersMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 letter to go} other{{count} letters to go}}'**
  String saveForm_lettersMissing(int count);

  /// No description provided for @recording_uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading recording…'**
  String get recording_uploading;

  /// No description provided for @recording_uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String recording_uploadFailed(String error);

  /// No description provided for @recording_serviceNotificationStopAction.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get recording_serviceNotificationStopAction;

  /// No description provided for @recording_notFound.
  ///
  /// In en, this message translates to:
  /// **'Recording not found'**
  String get recording_notFound;

  /// The recording's page when the recording was deleted, for example on another phone
  ///
  /// In en, this message translates to:
  /// **'This recording is not here any more.'**
  String get recording_gone;

  /// No description provided for @recording_seeRecordings.
  ///
  /// In en, this message translates to:
  /// **'See recordings'**
  String get recording_seeRecordings;

  /// No description provided for @recording_splitRecording.
  ///
  /// In en, this message translates to:
  /// **'Edit Recording'**
  String get recording_splitRecording;

  /// No description provided for @recording_moveCategory.
  ///
  /// In en, this message translates to:
  /// **'Move Category'**
  String get recording_moveCategory;

  /// No description provided for @recording_downloadAudio.
  ///
  /// In en, this message translates to:
  /// **'Download Audio'**
  String get recording_downloadAudio;

  /// No description provided for @recording_downloadAudioMessage.
  ///
  /// In en, this message translates to:
  /// **'The audio file is not stored on this device. Would you like to download it to trim?'**
  String get recording_downloadAudioMessage;

  /// No description provided for @recording_downloadBeforeCutTitle.
  ///
  /// In en, this message translates to:
  /// **'Download before cutting'**
  String get recording_downloadBeforeCutTitle;

  /// No description provided for @recording_notOnThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This recording is not on this device.'**
  String get recording_notOnThisDevice;

  /// No description provided for @common_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get common_notNow;

  /// No description provided for @recording_audioNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Audio file not available'**
  String get recording_audioNotAvailable;

  /// No description provided for @recording_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Recording'**
  String get recording_deleteTitle;

  /// No description provided for @recording_deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this recording from your device. If it has been uploaded, it will also be removed from the server. This action cannot be undone.'**
  String get recording_deleteMessage;

  /// No description provided for @recording_deleteNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to delete this recording'**
  String get recording_deleteNoPermission;

  /// No description provided for @recording_deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete recording'**
  String get recording_deleteFailed;

  /// Question before deleting a recording that is already in the project: it leaves the project and this phone.
  ///
  /// In en, this message translates to:
  /// **'Delete from everywhere?'**
  String get recording_deleteEverywhereTitle;

  /// Under the question that deletes a recording from the project: the delete is final.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get recording_deleteEverywhereMessage;

  /// Quick notice after a recording that was only on this phone is deleted; it comes with Undo.
  ///
  /// In en, this message translates to:
  /// **'Recording deleted'**
  String get recording_deleted;

  /// No description provided for @recording_deleteFailedLocal.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete from server. Removing locally.'**
  String get recording_deleteFailedLocal;

  /// No description provided for @recording_cleaningStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update cleaning status on server'**
  String get recording_cleaningStatusFailed;

  /// Snackbar after a metadata edit the server could not be told about (offline or unreachable). The edit is kept locally and the metadata outbox resends it on reconnect, so the user is told to expect that rather than to redo it (ENG-403, replacing the redo instruction from ENG-399).
  ///
  /// In en, this message translates to:
  /// **'Saved on this device — the server has not got this change yet. It will be sent on its own when the connection comes back.'**
  String get recording_savedOnDeviceOnly;

  /// No description provided for @recording_updateNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to update this recording'**
  String get recording_updateNoPermission;

  /// No description provided for @recording_moveNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to move this recording'**
  String get recording_moveNoPermission;

  /// No description provided for @recording_movedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recording moved successfully'**
  String get recording_movedSuccess;

  /// No description provided for @recording_updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update on server'**
  String get recording_updateFailed;

  /// No description provided for @recording_exportAudio.
  ///
  /// In en, this message translates to:
  /// **'Export audio'**
  String get recording_exportAudio;

  /// No description provided for @recording_exportShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share audio file'**
  String get recording_exportShareFailed;

  /// No description provided for @recording_replaceAudio.
  ///
  /// In en, this message translates to:
  /// **'Replace audio'**
  String get recording_replaceAudio;

  /// No description provided for @recording_menuDownloadAudio.
  ///
  /// In en, this message translates to:
  /// **'Download audio'**
  String get recording_menuDownloadAudio;

  /// No description provided for @recording_menuReplaceAudio.
  ///
  /// In en, this message translates to:
  /// **'Replace audio'**
  String get recording_menuReplaceAudio;

  /// No description provided for @recording_menuMarkCleaning.
  ///
  /// In en, this message translates to:
  /// **'Mark for cleaning'**
  String get recording_menuMarkCleaning;

  /// No description provided for @recording_menuUnmarkCleaning.
  ///
  /// In en, this message translates to:
  /// **'Unmark cleaning'**
  String get recording_menuUnmarkCleaning;

  /// No description provided for @recording_downloadingAudio.
  ///
  /// In en, this message translates to:
  /// **'Downloading audio'**
  String get recording_downloadingAudio;

  /// No description provided for @recording_downloadAudioFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the audio. Try again.'**
  String get recording_downloadAudioFailed;

  /// No description provided for @recording_downloadNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'You need internet to download the audio.'**
  String get recording_downloadNeedsInternet;

  /// No description provided for @recording_markedForCleaning.
  ///
  /// In en, this message translates to:
  /// **'Marked for cleaning'**
  String get recording_markedForCleaning;

  /// No description provided for @recording_replaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace audio?'**
  String get recording_replaceTitle;

  /// No description provided for @recording_replaceMessage.
  ///
  /// In en, this message translates to:
  /// **'The current audio will be moved to a 24-hour trash and swapped for the file you pick. Only audio files with the same format as the original can be used.'**
  String get recording_replaceMessage;

  /// No description provided for @recording_replaceReuploadNotice.
  ///
  /// In en, this message translates to:
  /// **'This recording has already been uploaded. The new file will overwrite it on the server.'**
  String get recording_replaceReuploadNotice;

  /// No description provided for @recording_replaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get recording_replaceConfirm;

  /// No description provided for @recording_replaceFormatMismatch.
  ///
  /// In en, this message translates to:
  /// **'Choose a {format} file, like the original.'**
  String recording_replaceFormatMismatch(String format);

  /// No description provided for @recording_replaceInvalidAudio.
  ///
  /// In en, this message translates to:
  /// **'Could not read the selected audio file'**
  String get recording_replaceInvalidAudio;

  /// No description provided for @recording_replaceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Audio replaced'**
  String get recording_replaceSuccess;

  /// No description provided for @recording_replaceForGoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the audio?'**
  String get recording_replaceForGoodTitle;

  /// No description provided for @recording_replaceForGoodMessage.
  ///
  /// In en, this message translates to:
  /// **'The project\'s audio is replaced by the file you pick. This can\'t be undone.'**
  String get recording_replaceForGoodMessage;

  /// No description provided for @recording_replaceForGoodConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get recording_replaceForGoodConfirm;

  /// No description provided for @recording_replaceFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to replace audio'**
  String get recording_replaceFailed;

  /// No description provided for @recording_replaceNotAvailableWeb.
  ///
  /// In en, this message translates to:
  /// **'Replacing audio is not available on the web app'**
  String get recording_replaceNotAvailableWeb;

  /// No description provided for @recordings_title.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get recordings_title;

  /// No description provided for @recordings_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get recordings_searchHint;

  /// No description provided for @recordings_importAudio.
  ///
  /// In en, this message translates to:
  /// **'Import audio'**
  String get recordings_importAudio;

  /// No description provided for @recordings_filterIdle.
  ///
  /// In en, this message translates to:
  /// **'Filter by genre, storyteller or who recorded'**
  String get recordings_filterIdle;

  /// No description provided for @recordings_filterOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Filter, 1 filter on} other{Filter, {count} filters on}}'**
  String recordings_filterOn(int count);

  /// No description provided for @recordings_selectProject.
  ///
  /// In en, this message translates to:
  /// **'Select a project'**
  String get recordings_selectProject;

  /// No description provided for @recordings_selectProjectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a project to view its recordings'**
  String get recordings_selectProjectSubtitle;

  /// No description provided for @recordings_chooseProject.
  ///
  /// In en, this message translates to:
  /// **'Choose project'**
  String get recordings_chooseProject;

  /// No description provided for @recordings_noRecordings.
  ///
  /// In en, this message translates to:
  /// **'No recordings yet'**
  String get recordings_noRecordings;

  /// No description provided for @recordings_noRecordingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone to record your first story, or import an audio file.'**
  String get recordings_noRecordingsSubtitle;

  /// No description provided for @recordings_import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get recordings_import;

  /// No description provided for @recordings_emptyProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'No recordings in this project yet.'**
  String get recordings_emptyProjectTitle;

  /// No description provided for @recordings_emptyProjectHint.
  ///
  /// In en, this message translates to:
  /// **'Record or drag an audio file onto this screen.'**
  String get recordings_emptyProjectHint;

  /// Empty-state title when a review-flag filter is applied but the device is offline; the filter is server-computed and has no local equivalent (ENG-381).
  ///
  /// In en, this message translates to:
  /// **'Not available offline'**
  String get recordings_offlineFilterTitle;

  /// No description provided for @recordings_offlineFilterDescription.
  ///
  /// In en, this message translates to:
  /// **'The server works out which recordings still need details. Reconnect to see them, or remove the filter to browse everything on this device.'**
  String get recordings_offlineFilterDescription;

  /// Empty-state title when a review-flag filter is applied and the last fetch failed; an empty list here would otherwise read as 'nothing left to do' (ENG-381).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check right now'**
  String get recordings_filterErrorTitle;

  /// No description provided for @recordings_filterErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t answer, so we can\'t say which recordings still need details. Try again, or remove the filter to browse everything on this device.'**
  String get recordings_filterErrorDescription;

  /// No description provided for @recordings_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording} other{{count} recordings}}'**
  String recordings_count(int count);

  /// No description provided for @sendState_onDevice.
  ///
  /// In en, this message translates to:
  /// **'On the device'**
  String get sendState_onDevice;

  /// No description provided for @sendState_sending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendState_sending;

  /// No description provided for @sendState_sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sendState_sent;

  /// No description provided for @sendState_missingDetails.
  ///
  /// In en, this message translates to:
  /// **'Details missing'**
  String get sendState_missingDetails;

  /// No description provided for @sendState_paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get sendState_paused;

  /// No description provided for @sendState_pausedWhileRecording.
  ///
  /// In en, this message translates to:
  /// **'Paused while you record'**
  String get sendState_pausedWhileRecording;

  /// No description provided for @common_moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get common_moreActions;

  /// No description provided for @recordings_noStoryteller.
  ///
  /// In en, this message translates to:
  /// **'No storyteller'**
  String get recordings_noStoryteller;

  /// No description provided for @when_now.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get when_now;

  /// No description provided for @when_minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String when_minutesAgo(int count);

  /// No description provided for @when_hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String when_hoursAgo(int count);

  /// No description provided for @when_today.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get when_today;

  /// No description provided for @when_yesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get when_yesterday;

  /// No description provided for @sendState_needsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get sendState_needsYou;

  /// No description provided for @sendState_sendingPercent.
  ///
  /// In en, this message translates to:
  /// **'Sending {percent}%'**
  String sendState_sendingPercent(int percent);

  /// No description provided for @recording_descriptionGapMessage.
  ///
  /// In en, this message translates to:
  /// **'This recording can\'t be uploaded until you add a longer description.'**
  String get recording_descriptionGapMessage;

  /// No description provided for @recording_uploadExhaustedMessage.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped after several attempts. You can try again.'**
  String get recording_uploadExhaustedMessage;

  /// No description provided for @recording_uploadStoppedNoNetwork.
  ///
  /// In en, this message translates to:
  /// **'There was no internet.'**
  String get recording_uploadStoppedNoNetwork;

  /// No description provided for @recording_uploadStoppedProjectRefused.
  ///
  /// In en, this message translates to:
  /// **'The project did not let it be sent.'**
  String get recording_uploadStoppedProjectRefused;

  /// No description provided for @recording_fileMissingMessage.
  ///
  /// In en, this message translates to:
  /// **'The audio file for this recording is no longer on this device, so it can\'t be uploaded.'**
  String get recording_fileMissingMessage;

  /// No description provided for @recording_duplicateTitleTitle.
  ///
  /// In en, this message translates to:
  /// **'Name already used'**
  String get recording_duplicateTitleTitle;

  /// No description provided for @recording_duplicateTitleMessage.
  ///
  /// In en, this message translates to:
  /// **'An audio named \"{title}\" already exists in this project. Choose another name.'**
  String recording_duplicateTitleMessage(String title);

  /// No description provided for @recordings_retryFailedUploads.
  ///
  /// In en, this message translates to:
  /// **'Retry uploads'**
  String get recordings_retryFailedUploads;

  /// No description provided for @recordings_retryQueuedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No uploads to retry} =1{1 recording back in the upload queue} other{{count} recordings back in the upload queue}}'**
  String recordings_retryQueuedCount(int count);

  /// No description provided for @recordings_retryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not queue the uploads again'**
  String get recordings_retryFailed;

  /// No description provided for @trim_title.
  ///
  /// In en, this message translates to:
  /// **'Edit Recording'**
  String get trim_title;

  /// No description provided for @trim_notFound.
  ///
  /// In en, this message translates to:
  /// **'Recording not found'**
  String get trim_notFound;

  /// No description provided for @trim_opening.
  ///
  /// In en, this message translates to:
  /// **'Opening the audio'**
  String get trim_opening;

  /// No description provided for @trim_openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this recording\'s audio.'**
  String get trim_openFailed;

  /// No description provided for @trim_leaveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get trim_leaveQuestion;

  /// No description provided for @trim_leaveBody.
  ///
  /// In en, this message translates to:
  /// **'The cut you made will be lost.'**
  String get trim_leaveBody;

  /// No description provided for @trim_leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving'**
  String get trim_leaveAction;

  /// No description provided for @trim_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get trim_saving;

  /// No description provided for @trim_savingCut.
  ///
  /// In en, this message translates to:
  /// **'Saving the cut'**
  String get trim_savingCut;

  /// No description provided for @trim_audioUrlNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This recording\'s audio is not available yet.'**
  String get trim_audioUrlNotAvailable;

  /// No description provided for @trim_localNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Local audio file not available. Download the recording first.'**
  String get trim_localNotAvailable;

  /// No description provided for @trim_atLeastOneSegment.
  ///
  /// In en, this message translates to:
  /// **'A part of the recording has to remain.'**
  String get trim_atLeastOneSegment;

  /// No description provided for @trim_segments.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get trim_segments;

  /// No description provided for @trim_restoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore all'**
  String get trim_restoreAll;

  /// No description provided for @trim_instructions.
  ///
  /// In en, this message translates to:
  /// **'Tap on the waveform above to place\nsplit markers and divide this recording'**
  String get trim_instructions;

  /// No description provided for @trim_splitting.
  ///
  /// In en, this message translates to:
  /// **'Dividing'**
  String get trim_splitting;

  /// No description provided for @trim_saveSegments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save 1 segment} other{Save {count} segments}}'**
  String trim_saveSegments(int count);

  /// No description provided for @trim_addSplitsFirst.
  ///
  /// In en, this message translates to:
  /// **'Add splits first'**
  String get trim_addSplitsFirst;

  /// No description provided for @trim_applyBoost.
  ///
  /// In en, this message translates to:
  /// **'Apply boost'**
  String get trim_applyBoost;

  /// No description provided for @trim_boostApplied.
  ///
  /// In en, this message translates to:
  /// **'Volume applied'**
  String get trim_boostApplied;

  /// No description provided for @trim_savedSegments.
  ///
  /// In en, this message translates to:
  /// **'Saved {kept} segment{kept, plural, =1{} other{s}}, removed {removed}'**
  String trim_savedSegments(int kept, int removed);

  /// No description provided for @trim_splitInto.
  ///
  /// In en, this message translates to:
  /// **'Split into {count} recordings'**
  String trim_splitInto(int count);

  /// No description provided for @trim_saveChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Only \"Save as a new recording\" keeps the original.'**
  String get trim_saveChoiceBody;

  /// No description provided for @trim_keepSegmentsSeparate.
  ///
  /// In en, this message translates to:
  /// **'Keep segments separate'**
  String get trim_keepSegmentsSeparate;

  /// No description provided for @trim_saveAsNewRecording.
  ///
  /// In en, this message translates to:
  /// **'Save as a new recording'**
  String get trim_saveAsNewRecording;

  /// No description provided for @trim_removeStretch.
  ///
  /// In en, this message translates to:
  /// **'Remove stretch'**
  String get trim_removeStretch;

  /// No description provided for @trim_savedAsNewRecording.
  ///
  /// In en, this message translates to:
  /// **'Saved as a new recording'**
  String get trim_savedAsNewRecording;

  /// No description provided for @trim_cutSaved.
  ///
  /// In en, this message translates to:
  /// **'Cut saved'**
  String get trim_cutSaved;

  /// No description provided for @trim_volumeAdjusted.
  ///
  /// In en, this message translates to:
  /// **'Volume adjusted'**
  String get trim_volumeAdjusted;

  /// No description provided for @trim_saveCutTitle.
  ///
  /// In en, this message translates to:
  /// **'Save the cut'**
  String get trim_saveCutTitle;

  /// No description provided for @trim_saveOver.
  ///
  /// In en, this message translates to:
  /// **'Save over it'**
  String get trim_saveOver;

  /// No description provided for @trim_saveOverMeta.
  ///
  /// In en, this message translates to:
  /// **'Only what is left stays.'**
  String get trim_saveOverMeta;

  /// No description provided for @trim_saveAsNew.
  ///
  /// In en, this message translates to:
  /// **'Save as new'**
  String get trim_saveAsNew;

  /// No description provided for @trim_saveAsNewMeta.
  ///
  /// In en, this message translates to:
  /// **'The original stays as it was.'**
  String get trim_saveAsNewMeta;

  /// No description provided for @trim_stretchRemoved.
  ///
  /// In en, this message translates to:
  /// **'Stretch removed'**
  String get trim_stretchRemoved;

  /// No description provided for @trim_saveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Save changes?'**
  String get trim_saveConfirmTitle;

  /// No description provided for @trim_copyFromPrevious.
  ///
  /// In en, this message translates to:
  /// **'Copy from previous'**
  String get trim_copyFromPrevious;

  /// No description provided for @trim_volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get trim_volume;

  /// No description provided for @trim_volumeQuieter.
  ///
  /// In en, this message translates to:
  /// **'Quieter'**
  String get trim_volumeQuieter;

  /// No description provided for @trim_volumeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get trim_volumeNormal;

  /// No description provided for @trim_volumeLouder.
  ///
  /// In en, this message translates to:
  /// **'Louder'**
  String get trim_volumeLouder;

  /// No description provided for @trim_cutTitle.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get trim_cutTitle;

  /// No description provided for @trim_listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get trim_listen;

  /// No description provided for @trim_lookCloser.
  ///
  /// In en, this message translates to:
  /// **'Look closer'**
  String get trim_lookCloser;

  /// No description provided for @trim_lookCloserGroup.
  ///
  /// In en, this message translates to:
  /// **'Look at the wave closer'**
  String get trim_lookCloserGroup;

  /// No description provided for @trim_cutStart.
  ///
  /// In en, this message translates to:
  /// **'Start {time}'**
  String trim_cutStart(String time);

  /// No description provided for @trim_cutKeeps.
  ///
  /// In en, this message translates to:
  /// **'Keeps {time}'**
  String trim_cutKeeps(String time);

  /// No description provided for @trim_keptOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Keeps {kept} of {total}'**
  String trim_keptOfTotal(String kept, String total);

  /// No description provided for @trim_cutEnd.
  ///
  /// In en, this message translates to:
  /// **'End {time}'**
  String trim_cutEnd(String time);

  /// No description provided for @trim_cutEndsHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the discs to take off the start or the end.'**
  String get trim_cutEndsHint;

  /// No description provided for @trim_cutStartDisc.
  ///
  /// In en, this message translates to:
  /// **'Start: drag to take off the start'**
  String get trim_cutStartDisc;

  /// No description provided for @trim_cutEndDisc.
  ///
  /// In en, this message translates to:
  /// **'End: drag to take off the end'**
  String get trim_cutEndDisc;

  /// No description provided for @trim_takeOutStretch.
  ///
  /// In en, this message translates to:
  /// **'Take out a stretch'**
  String get trim_takeOutStretch;

  /// No description provided for @trim_divideIntoParts.
  ///
  /// In en, this message translates to:
  /// **'Divide into parts'**
  String get trim_divideIntoParts;

  /// No description provided for @trim_stretchStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts {time}'**
  String trim_stretchStarts(String time);

  /// No description provided for @trim_stretchLength.
  ///
  /// In en, this message translates to:
  /// **'Stretch of {time}'**
  String trim_stretchLength(String time);

  /// No description provided for @trim_stretchEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {time}'**
  String trim_stretchEnds(String time);

  /// No description provided for @trim_markStretchHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the two discs to mark the stretch that goes.'**
  String get trim_markStretchHint;

  /// No description provided for @trim_takeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get trim_takeOut;

  /// No description provided for @trim_takenOut.
  ///
  /// In en, this message translates to:
  /// **'Taken out {start} to {end}'**
  String trim_takenOut(String start, String end);

  /// No description provided for @trim_takeOutAnother.
  ///
  /// In en, this message translates to:
  /// **'Take out another stretch'**
  String get trim_takeOutAnother;

  /// No description provided for @trim_stretchTakenHere.
  ///
  /// In en, this message translates to:
  /// **'A stretch was taken out here'**
  String get trim_stretchTakenHere;

  /// No description provided for @trim_divisionAt.
  ///
  /// In en, this message translates to:
  /// **'Division at {time}'**
  String trim_divisionAt(String time);

  /// No description provided for @trim_partNumber.
  ///
  /// In en, this message translates to:
  /// **'Part {n}'**
  String trim_partNumber(int n);

  /// No description provided for @trim_partNumberOut.
  ///
  /// In en, this message translates to:
  /// **'Part {n} · taken out'**
  String trim_partNumberOut(int n);

  /// No description provided for @trim_divisionDrag.
  ///
  /// In en, this message translates to:
  /// **'Division at {time}. Drag to move it'**
  String trim_divisionDrag(String time);

  /// No description provided for @trim_divideTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to divide?'**
  String get trim_divideTitle;

  /// No description provided for @trim_divideHere.
  ///
  /// In en, this message translates to:
  /// **'Divide here · {time}'**
  String trim_divideHere(String time);

  /// No description provided for @trim_webWaveHint.
  ///
  /// In en, this message translates to:
  /// **'Click the wave to listen from there. Drag a division to change where it falls.'**
  String get trim_webWaveHint;

  /// No description provided for @trim_divideAtTime.
  ///
  /// In en, this message translates to:
  /// **'Divide at {time}'**
  String trim_divideAtTime(String time);

  /// No description provided for @trim_divisionCount.
  ///
  /// In en, this message translates to:
  /// **'{divisions, plural, =1{1 division} other{{divisions} divisions}} · {parts, plural, =1{1 part} other{{parts} parts}}'**
  String trim_divisionCount(int divisions, int parts);

  /// No description provided for @trim_noDivision.
  ///
  /// In en, this message translates to:
  /// **'No division'**
  String get trim_noDivision;

  /// No description provided for @trim_undoLastDivision.
  ///
  /// In en, this message translates to:
  /// **'Undo the last one'**
  String get trim_undoLastDivision;

  /// No description provided for @trim_partsTitle.
  ///
  /// In en, this message translates to:
  /// **'The parts'**
  String get trim_partsTitle;

  /// No description provided for @trim_partsBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the divisions'**
  String get trim_partsBack;

  /// No description provided for @trim_partsLead.
  ///
  /// In en, this message translates to:
  /// **'Each part becomes a recording. Tap one to listen or change it.'**
  String get trim_partsLead;

  /// No description provided for @trim_partSameAsRecording.
  ///
  /// In en, this message translates to:
  /// **'Same as the recording'**
  String get trim_partSameAsRecording;

  /// No description provided for @trim_backToParts.
  ///
  /// In en, this message translates to:
  /// **'Back to the parts'**
  String get trim_backToParts;

  /// No description provided for @trim_sameAsPart.
  ///
  /// In en, this message translates to:
  /// **'Same as part {n}'**
  String trim_sameAsPart(int n);

  /// No description provided for @trim_applyToAllParts.
  ///
  /// In en, this message translates to:
  /// **'Apply to all the parts'**
  String get trim_applyToAllParts;

  /// No description provided for @trim_partDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trim_partDone;

  /// No description provided for @trim_partTakenOut.
  ///
  /// In en, this message translates to:
  /// **'Taken out: does not become a recording'**
  String get trim_partTakenOut;

  /// No description provided for @trim_partsHeading.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get trim_partsHeading;

  /// No description provided for @trim_joinAll.
  ///
  /// In en, this message translates to:
  /// **'Join it all again'**
  String get trim_joinAll;

  /// No description provided for @trim_partsHint.
  ///
  /// In en, this message translates to:
  /// **'Click a part to give it another classification. Each part becomes a recording.'**
  String get trim_partsHint;

  /// No description provided for @trim_listenPart.
  ///
  /// In en, this message translates to:
  /// **'Listen to part {n}'**
  String trim_listenPart(int n);

  /// No description provided for @trim_partTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get trim_partTakeOut;

  /// No description provided for @trim_partTakeOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Take out part {n}'**
  String trim_partTakeOutLabel(int n);

  /// No description provided for @trim_partTakeOutThis.
  ///
  /// In en, this message translates to:
  /// **'Take out this part'**
  String get trim_partTakeOutThis;

  /// No description provided for @trim_partSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{0 seconds} =1{1 second} other{{n} seconds}}'**
  String trim_partSeconds(int n);

  /// No description provided for @trim_partOtherClassification.
  ///
  /// In en, this message translates to:
  /// **'Another classification'**
  String get trim_partOtherClassification;

  /// No description provided for @trim_partOtherClassificationHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the genre, subcategory and how the speech was'**
  String get trim_partOtherClassificationHint;

  /// No description provided for @trim_partOut.
  ///
  /// In en, this message translates to:
  /// **'Taken out'**
  String get trim_partOut;

  /// No description provided for @trim_saveParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save 1 part} other{Save {count} parts}}'**
  String trim_saveParts(int count);

  /// No description provided for @trim_divideQuestion.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Divide into 1 recording?} other{Divide into {count} recordings?}}'**
  String trim_divideQuestion(int count);

  /// No description provided for @trim_divideBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The original recording goes, and the part stays as a recording. This cannot be undone.} other{The original recording goes, and the {count} parts stay, each as a recording. This cannot be undone.}}'**
  String trim_divideBody(int count);

  /// No description provided for @trim_divideBodyTakenOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The original recording goes, and the part stays as a recording.} other{The original recording goes, and the {count} parts stay, each as a recording.}} {out, plural, =1{The part taken out is discarded.} other{The parts taken out are discarded.}} This cannot be undone.'**
  String trim_divideBodyTakenOut(int count, int out);

  /// No description provided for @trim_divide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get trim_divide;

  /// No description provided for @trim_dividedInto.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Divided into 1 recording} other{Divided into {count} recordings}}'**
  String trim_dividedInto(int count);

  /// No description provided for @trim_stretchStartDisc.
  ///
  /// In en, this message translates to:
  /// **'Start of the stretch'**
  String get trim_stretchStartDisc;

  /// No description provided for @trim_stretchEndDisc.
  ///
  /// In en, this message translates to:
  /// **'End of the stretch'**
  String get trim_stretchEndDisc;

  /// No description provided for @trim_somethingMustRemain.
  ///
  /// In en, this message translates to:
  /// **'A piece of the recording has to remain.'**
  String get trim_somethingMustRemain;

  /// No description provided for @trim_dividingDontClose.
  ///
  /// In en, this message translates to:
  /// **'Dividing, don\'t close the tab'**
  String get trim_dividingDontClose;

  /// No description provided for @trim_savingDontClose.
  ///
  /// In en, this message translates to:
  /// **'Saving, don\'t close the tab'**
  String get trim_savingDontClose;

  /// No description provided for @trim_stillRunning.
  ///
  /// In en, this message translates to:
  /// **'Not finished yet. The change shows up here when it is ready.'**
  String get trim_stillRunning;

  /// No description provided for @trim_secondaryEqualsPrimary.
  ///
  /// In en, this message translates to:
  /// **'This recording\'s alternative classification is the same as its main one. Fix it before dividing.'**
  String get trim_secondaryEqualsPrimary;

  /// No description provided for @common_fix.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get common_fix;

  /// No description provided for @trim_webDivideBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The original goes, and the part stays as a recording. This cannot be undone.} other{The original goes, and the {count} parts stay as recordings. This cannot be undone.}}'**
  String trim_webDivideBody(int count);

  /// No description provided for @trim_webDivideBodyTakenOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The original goes, and the part stays as a recording.} other{The original goes, and the {count} parts stay as recordings.}} {out, plural, =1{Part {parts} is discarded.} other{Parts {parts} are discarded.}} This cannot be undone.'**
  String trim_webDivideBodyTakenOut(int count, int out, String parts);

  /// No description provided for @trim_saveVolumeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Save the volume?'**
  String get trim_saveVolumeQuestion;

  /// No description provided for @trim_saveVolumeBody.
  ///
  /// In en, this message translates to:
  /// **'The recording is replaced by a new one, with the volume changed. This cannot be undone.'**
  String get trim_saveVolumeBody;

  /// No description provided for @trim_volumeSaved.
  ///
  /// In en, this message translates to:
  /// **'Volume saved'**
  String get trim_volumeSaved;

  /// No description provided for @trim_notSaved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save.'**
  String get trim_notSaved;

  /// No description provided for @common_see.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get common_see;

  /// No description provided for @trim_recordedOn.
  ///
  /// In en, this message translates to:
  /// **'recorded on {date}'**
  String trim_recordedOn(String date);

  /// No description provided for @trim_zoomLevel.
  ///
  /// In en, this message translates to:
  /// **'{level}×'**
  String trim_zoomLevel(int level);

  /// No description provided for @import_title.
  ///
  /// In en, this message translates to:
  /// **'Import Audio'**
  String get import_title;

  /// No description provided for @import_introTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring audio from this device'**
  String get import_introTitle;

  /// No description provided for @import_introNote.
  ///
  /// In en, this message translates to:
  /// **'You fill in the details later.'**
  String get import_introNote;

  /// No description provided for @import_chooseFiles.
  ///
  /// In en, this message translates to:
  /// **'Choose files'**
  String get import_chooseFiles;

  /// No description provided for @import_formatsLine.
  ///
  /// In en, this message translates to:
  /// **'MP3, WAV, M4A or OGG · up to 2 GB each'**
  String get import_formatsLine;

  /// No description provided for @import_reading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reading 1 audio…} other{Reading {count} audios…}}'**
  String import_reading(int count);

  /// No description provided for @import_readingLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading the audios'**
  String get import_readingLabel;

  /// No description provided for @import_selectGenre.
  ///
  /// In en, this message translates to:
  /// **'Select Genre'**
  String get import_selectGenre;

  /// No description provided for @import_selectSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Select Subcategory'**
  String get import_selectSubcategory;

  /// No description provided for @import_selectRegister.
  ///
  /// In en, this message translates to:
  /// **'Select Register'**
  String get import_selectRegister;

  /// No description provided for @import_confirmImport.
  ///
  /// In en, this message translates to:
  /// **'Confirm Import'**
  String get import_confirmImport;

  /// No description provided for @import_analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing audio file...'**
  String get import_analyzing;

  /// No description provided for @import_selectFile.
  ///
  /// In en, this message translates to:
  /// **'Select an audio file to import'**
  String get import_selectFile;

  /// No description provided for @import_chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get import_chooseFile;

  /// No description provided for @import_accessFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not access selected file'**
  String get import_accessFailed;

  /// No description provided for @import_unknownFile.
  ///
  /// In en, this message translates to:
  /// **'Unknown file'**
  String get import_unknownFile;

  /// No description provided for @import_importAndSave.
  ///
  /// In en, this message translates to:
  /// **'Import & Save'**
  String get import_importAndSave;

  /// No description provided for @import_countFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String import_countFiles(int count);

  /// No description provided for @import_emptyFile.
  ///
  /// In en, this message translates to:
  /// **'empty file'**
  String get import_emptyFile;

  /// No description provided for @import_importedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 audio imported} other{{count} audios imported}}'**
  String import_importedCount(int count);

  /// No description provided for @import_dropHint.
  ///
  /// In en, this message translates to:
  /// **'Drop audio files to import'**
  String get import_dropHint;

  /// No description provided for @import_dropActive.
  ///
  /// In en, this message translates to:
  /// **'Release to import'**
  String get import_dropActive;

  /// No description provided for @import_pickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the files.'**
  String get import_pickFailed;

  /// No description provided for @import_writeFailed.
  ///
  /// In en, this message translates to:
  /// **'{name} didn\'t go in.'**
  String import_writeFailed(String name);

  /// No description provided for @import_didNotOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file didn\'t open: {names}. Use MP3, WAV, M4A or OGG.} other{{count} files didn\'t open: {names}. Use MP3, WAV, M4A or OGG.}}'**
  String import_didNotOpen(int count, String names);

  /// No description provided for @import_cannotPlay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{names} didn\'t open. Save it again as a plain WAV or M4A.} other{{count} files didn\'t open: {names}. Save them again as a plain WAV or M4A.}}'**
  String import_cannotPlay(int count, String names);

  /// No description provided for @import_tooLarge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file was over 2 GB: {names}.} other{{count} files were over 2 GB: {names}.}}'**
  String import_tooLarge(int count, String names);

  /// No description provided for @recording_resumePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume interrupted upload'**
  String get recording_resumePromptTitle;

  /// No description provided for @recording_resumePromptBodyStored.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" ({size}) didn\'t finish uploading. Continue from where it stopped.'**
  String recording_resumePromptBodyStored(String name, String size);

  /// No description provided for @recording_resumePromptBodyPickFile.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" ({size}) didn\'t finish uploading. Pick the same file again to continue.'**
  String recording_resumePromptBodyPickFile(String name, String size);

  /// No description provided for @recording_resumeSizeMismatch.
  ///
  /// In en, this message translates to:
  /// **'That\'s a different file. Select the exact same file you were uploading.'**
  String get recording_resumeSizeMismatch;

  /// No description provided for @recording_sendStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'the upload stopped at {percent}%'**
  String recording_sendStoppedAt(int percent);

  /// No description provided for @recording_stoppedPickFile.
  ///
  /// In en, this message translates to:
  /// **'{name} · {duration}. Choose the same file again to continue.'**
  String recording_stoppedPickFile(String name, String duration);

  /// No description provided for @recording_pickFileAgain.
  ///
  /// In en, this message translates to:
  /// **'Choose the file'**
  String get recording_pickFileAgain;

  /// No description provided for @import_largeFileWarning.
  ///
  /// In en, this message translates to:
  /// **'Large file ({size}). Keep this tab open until the upload completes.'**
  String import_largeFileWarning(String size);

  /// No description provided for @import_dropTitle.
  ///
  /// In en, this message translates to:
  /// **'Drag the audios here'**
  String get import_dropTitle;

  /// No description provided for @import_needsDescription.
  ///
  /// In en, this message translates to:
  /// **'Each audio needs a description before sending.'**
  String get import_needsDescription;

  /// No description provided for @import_toSend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 audio to send} other{{count} audios to send}}'**
  String import_toSend(int count);

  /// No description provided for @import_takeOff.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off the list'**
  String import_takeOff(String name);

  /// No description provided for @import_descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What this audio is about, in at least 20 letters'**
  String get import_descriptionHint;

  /// No description provided for @import_genreField.
  ///
  /// In en, this message translates to:
  /// **'Genre and subcategory'**
  String get import_genreField;

  /// No description provided for @import_speechField.
  ///
  /// In en, this message translates to:
  /// **'How the speech was'**
  String get import_speechField;

  /// No description provided for @import_toldByField.
  ///
  /// In en, this message translates to:
  /// **'Who told it'**
  String get import_toldByField;

  /// No description provided for @import_chooseLater.
  ///
  /// In en, this message translates to:
  /// **'Choose later'**
  String get import_chooseLater;

  /// No description provided for @import_dropMore.
  ///
  /// In en, this message translates to:
  /// **'Drag more audios here'**
  String get import_dropMore;

  /// No description provided for @import_audioCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 audio} other{{count} audios}}'**
  String import_audioCount(int count);

  /// No description provided for @import_sendSummary.
  ///
  /// In en, this message translates to:
  /// **'Each audio needs a description. Without a genre, subcategory, how the speech was or who told it, the audio goes up and stays in «Missing something» until it is complete. When you tap «Send», the audios go up right away.'**
  String get import_sendSummary;

  /// No description provided for @import_sendCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 audio} other{Send {count} audios}}'**
  String import_sendCount(int count);

  /// No description provided for @import_describeIt.
  ///
  /// In en, this message translates to:
  /// **'Write what this audio is about, in at least 20 letters.'**
  String get import_describeIt;

  /// No description provided for @import_undescribed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 audio has no description.} other{{count} audios have no description.}}'**
  String import_undescribed(int count);

  /// No description provided for @import_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get import_done;

  /// No description provided for @import_withoutGenre.
  ///
  /// In en, this message translates to:
  /// **'Without a genre, the audio goes in as «Unclassified».'**
  String get import_withoutGenre;

  /// No description provided for @import_sameForAll.
  ///
  /// In en, this message translates to:
  /// **'Same genre and storyteller for all'**
  String get import_sameForAll;

  /// No description provided for @sendState_queued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get sendState_queued;

  /// No description provided for @import_keepTabOpen.
  ///
  /// In en, this message translates to:
  /// **'Don\'t close the tab while sending.'**
  String get import_keepTabOpen;

  /// No description provided for @import_sentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 audio sent} other{{count} audios sent}}'**
  String import_sentCount(int count);

  /// No description provided for @import_view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get import_view;

  /// No description provided for @sendState_notSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get sendState_notSent;

  /// No description provided for @import_notSentName.
  ///
  /// In en, this message translates to:
  /// **'{name} wasn\'t sent.'**
  String import_notSentName(String name);

  /// No description provided for @moveCategory_title.
  ///
  /// In en, this message translates to:
  /// **'Move Category'**
  String get moveCategory_title;

  /// No description provided for @moveCategory_genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get moveCategory_genre;

  /// No description provided for @moveCategory_subcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get moveCategory_subcategory;

  /// No description provided for @moveCategory_selectSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Select subcategory'**
  String get moveCategory_selectSubcategory;

  /// No description provided for @cleaning_needsCleaning.
  ///
  /// In en, this message translates to:
  /// **'Needs Cleaning'**
  String get cleaning_needsCleaning;

  /// No description provided for @cleaning_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning...'**
  String get cleaning_cleaning;

  /// No description provided for @cleaning_cleaned.
  ///
  /// In en, this message translates to:
  /// **'Cleaned'**
  String get cleaning_cleaned;

  /// No description provided for @cleaning_cleanFailed.
  ///
  /// In en, this message translates to:
  /// **'Clean Failed'**
  String get cleaning_cleanFailed;

  /// No description provided for @sync_uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get sync_uploading;

  /// No description provided for @sync_pending.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String sync_pending(int count);

  /// No description provided for @sync_waitingForWifi.
  ///
  /// In en, this message translates to:
  /// **'Uploads are waiting for Wi-Fi. Turn off \"Upload on Wi-Fi only\" to send over cellular data.'**
  String get sync_waitingForWifi;

  /// No description provided for @profile_photoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profile_photoUpdated;

  /// No description provided for @profile_editName.
  ///
  /// In en, this message translates to:
  /// **'Edit display name'**
  String get profile_editName;

  /// No description provided for @profile_nameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get profile_nameHint;

  /// No description provided for @profile_nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get profile_nameUpdated;

  /// No description provided for @profile_uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get profile_uploadingPhoto;

  /// No description provided for @profile_photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the photo. Try again.'**
  String get profile_photoFailed;

  /// No description provided for @profile_version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String profile_version(String version);

  /// No description provided for @profile_administration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get profile_administration;

  /// No description provided for @profile_adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get profile_adminDashboard;

  /// No description provided for @profile_adminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Projects & cleaning'**
  String get profile_adminSubtitle;

  /// No description provided for @profile_account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profile_account;

  /// No description provided for @profile_logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get profile_logOut;

  /// No description provided for @profile_deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profile_deleteAccount;

  /// No description provided for @profile_deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get profile_deleteAccountTitle;

  /// No description provided for @profile_deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the account. Try again.'**
  String get profile_deleteAccountFailed;

  /// No description provided for @profile_deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and cannot be undone. Your account will be deleted, but your uploaded recordings will be preserved for the language projects.'**
  String get profile_deleteAccountWarning;

  /// No description provided for @profile_typeDelete.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String profile_typeDelete(String word);

  /// No description provided for @profile_clearCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Free up space?'**
  String get profile_clearCacheTitle;

  /// No description provided for @profile_clearCacheMessage.
  ///
  /// In en, this message translates to:
  /// **'Deletes from the device the recordings that have already been sent. Those not sent yet stay here.'**
  String get profile_clearCacheMessage;

  /// No description provided for @profile_cacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Space freed'**
  String get profile_cacheCleared;

  /// No description provided for @profile_cacheClearedKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Space freed. 1 recording stayed, because it has not been sent yet.} other{Space freed. {count} recordings stayed, because they have not been sent yet.}}'**
  String profile_cacheClearedKept(int count);

  /// Pairs with profile_cacheNotFreed. Says the same as profile_cacheClearedKept without claiming the cache was cleared, which would contradict a delete that failed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording stayed, because it has not been sent yet.} other{{count} recordings stayed, because they have not been sent yet.}}'**
  String profile_cacheKeptUnsent(int count);

  /// Shown when the clear kept a recording because its file would not delete, which is space the user asked for and did not get.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording could not be deleted. That space was not freed.} other{{count} recordings could not be deleted. That space was not freed.}}'**
  String profile_cacheNotFreed(int count);

  /// No description provided for @profile_joinedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined \"{name}\" successfully'**
  String profile_joinedSuccess(String name);

  /// No description provided for @profile_inviteDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invite declined'**
  String get profile_inviteDeclined;

  /// No description provided for @profile_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profile_language;

  /// No description provided for @profile_lastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String profile_lastSync(String time);

  /// No description provided for @profile_send.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get profile_send;

  /// No description provided for @profile_waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} waiting to send} other{{count} waiting to send}}'**
  String profile_waitingToSend(int count);

  /// No description provided for @profile_sendingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Sending {count} recording} other{Sending {count} recordings}}'**
  String profile_sendingCount(int count);

  /// No description provided for @profile_allSent.
  ///
  /// In en, this message translates to:
  /// **'All sent'**
  String get profile_allSent;

  /// No description provided for @profile_syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get profile_syncNow;

  /// No description provided for @profile_wifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Upload on Wi-Fi only'**
  String get profile_wifiOnly;

  /// No description provided for @profile_autoRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete from the device what has been sent'**
  String get profile_autoRemove;

  /// No description provided for @profile_clearCache.
  ///
  /// In en, this message translates to:
  /// **'Free up space now'**
  String get profile_clearCache;

  /// No description provided for @profile_device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get profile_device;

  /// No description provided for @profile_deviceSpace.
  ///
  /// In en, this message translates to:
  /// **'Space on the device'**
  String get profile_deviceSpace;

  /// No description provided for @profile_freeSpace.
  ///
  /// In en, this message translates to:
  /// **'{size} free'**
  String profile_freeSpace(String size);

  /// No description provided for @profile_recordingsUse.
  ///
  /// In en, this message translates to:
  /// **'Recordings use {size}'**
  String profile_recordingsUse(String size);

  /// No description provided for @profile_freeSpaceUnknown.
  ///
  /// In en, this message translates to:
  /// **'Free space'**
  String get profile_freeSpaceUnknown;

  /// No description provided for @profile_cannotMeasure.
  ///
  /// In en, this message translates to:
  /// **'Could not measure it now'**
  String get profile_cannotMeasure;

  /// No description provided for @profile_freeUp.
  ///
  /// In en, this message translates to:
  /// **'Free up'**
  String get profile_freeUp;

  /// No description provided for @profile_decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get profile_decline;

  /// No description provided for @profile_accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get profile_accept;

  /// No description provided for @admin_title.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get admin_title;

  /// No description provided for @admin_overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get admin_overview;

  /// No description provided for @admin_projects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get admin_projects;

  /// No description provided for @admin_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get admin_cleaning;

  /// No description provided for @admin_accessRequired.
  ///
  /// In en, this message translates to:
  /// **'Only for platform administrators.'**
  String get admin_accessRequired;

  /// No description provided for @admin_offline.
  ///
  /// In en, this message translates to:
  /// **'No internet. The numbers return when it is back.'**
  String get admin_offline;

  /// No description provided for @admin_statsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the numbers. Pull to try again.'**
  String get admin_statsNotLoaded;

  /// No description provided for @admin_projectsNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the projects. Pull to try again.'**
  String get admin_projectsNotLoaded;

  /// No description provided for @admin_cleaningNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cleaning queue. Pull to try again.'**
  String get admin_cleaningNotLoaded;

  /// No description provided for @admin_statsNotLoadedWeb.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the numbers.'**
  String get admin_statsNotLoadedWeb;

  /// No description provided for @admin_projectsNotLoadedWeb.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the projects.'**
  String get admin_projectsNotLoadedWeb;

  /// No description provided for @admin_cleaningNotLoadedWeb.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the cleaning queue.'**
  String get admin_cleaningNotLoadedWeb;

  /// No description provided for @admin_totalProjects.
  ///
  /// In en, this message translates to:
  /// **'projects'**
  String get admin_totalProjects;

  /// No description provided for @admin_languages.
  ///
  /// In en, this message translates to:
  /// **'languages'**
  String get admin_languages;

  /// No description provided for @admin_recordings.
  ///
  /// In en, this message translates to:
  /// **'recordings'**
  String get admin_recordings;

  /// No description provided for @admin_totalHours.
  ///
  /// In en, this message translates to:
  /// **'recorded in total'**
  String get admin_totalHours;

  /// No description provided for @admin_activeUsers.
  ///
  /// In en, this message translates to:
  /// **'active people'**
  String get admin_activeUsers;

  /// No description provided for @admin_projectName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get admin_projectName;

  /// No description provided for @admin_projectColumn.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get admin_projectColumn;

  /// No description provided for @admin_projectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get admin_projectLanguage;

  /// No description provided for @admin_projectMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get admin_projectMembers;

  /// No description provided for @admin_projectRecordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get admin_projectRecordings;

  /// No description provided for @admin_projectDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get admin_projectDuration;

  /// No description provided for @admin_projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get admin_projectCreated;

  /// No description provided for @admin_noProjects.
  ///
  /// In en, this message translates to:
  /// **'No projects yet.'**
  String get admin_noProjects;

  /// No description provided for @admin_unknownLanguage.
  ///
  /// In en, this message translates to:
  /// **'Unknown language'**
  String get admin_unknownLanguage;

  /// No description provided for @admin_allProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get admin_allProjects;

  /// No description provided for @admin_projectCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 project} other{{count} projects}}'**
  String admin_projectCount(int count);

  /// No description provided for @admin_memberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String admin_memberCount(int count);

  /// No description provided for @admin_recordingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording} other{{count} recordings}}'**
  String admin_recordingCount(int count);

  /// No description provided for @admin_noRecordings.
  ///
  /// In en, this message translates to:
  /// **'no recordings'**
  String get admin_noRecordings;

  /// No description provided for @admin_descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get admin_descriptionOptional;

  /// No description provided for @admin_cleanSelected.
  ///
  /// In en, this message translates to:
  /// **'Clean Selected ({count})'**
  String admin_cleanSelected(int count);

  /// No description provided for @admin_refreshCleaning.
  ///
  /// In en, this message translates to:
  /// **'Refresh cleaning queue'**
  String get admin_refreshCleaning;

  /// No description provided for @admin_noCleaningRecordings.
  ///
  /// In en, this message translates to:
  /// **'No recordings flagged for cleaning'**
  String get admin_noCleaningRecordings;

  /// No description provided for @admin_cleanOnComputer.
  ///
  /// In en, this message translates to:
  /// **'Open this on a computer to clean audio. Here you see the queue.'**
  String get admin_cleanOnComputer;

  /// No description provided for @admin_inQueue.
  ///
  /// In en, this message translates to:
  /// **'In the queue'**
  String get admin_inQueue;

  /// No description provided for @admin_cleaningTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get admin_cleaningTitle;

  /// No description provided for @admin_cleaningDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get admin_cleaningDuration;

  /// No description provided for @admin_cleaningSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get admin_cleaningSize;

  /// No description provided for @admin_cleaningFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get admin_cleaningFormat;

  /// No description provided for @admin_cleaningRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get admin_cleaningRecorded;

  /// No description provided for @admin_clean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get admin_clean;

  /// No description provided for @admin_markAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all'**
  String get admin_markAll;

  /// No description provided for @admin_markRecording.
  ///
  /// In en, this message translates to:
  /// **'Mark {title}'**
  String admin_markRecording(String title);

  /// No description provided for @admin_cleanRecording.
  ///
  /// In en, this message translates to:
  /// **'Clean {title}'**
  String admin_cleanRecording(String title);

  /// No description provided for @admin_inQueueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in the queue'**
  String admin_inQueueCount(int count);

  /// No description provided for @admin_markedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} marked'**
  String admin_markedCount(int count);

  /// No description provided for @admin_cleaningTriggered.
  ///
  /// In en, this message translates to:
  /// **'Cleaning triggered'**
  String get admin_cleaningTriggered;

  /// No description provided for @admin_cleaningFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to trigger cleaning'**
  String get admin_cleaningFailed;

  /// No description provided for @admin_cleaningOthersNot.
  ///
  /// In en, this message translates to:
  /// **'{started}. {missed, plural, =1{The other did not.} other{The others did not.}}'**
  String admin_cleaningOthersNot(String started, int missed);

  /// No description provided for @admin_cleaningPartial.
  ///
  /// In en, this message translates to:
  /// **'Cleaning triggered for {success} of {total} recordings'**
  String admin_cleaningPartial(int success, int total);

  /// No description provided for @format_dateAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String format_dateAt(String date, String time);

  /// No description provided for @genre_narrative.
  ///
  /// In en, this message translates to:
  /// **'Narrative'**
  String get genre_narrative;

  /// No description provided for @genre_narrativeDesc.
  ///
  /// In en, this message translates to:
  /// **'Stories, accounts, and narrative forms of oral tradition'**
  String get genre_narrativeDesc;

  /// No description provided for @genre_poeticSong.
  ///
  /// In en, this message translates to:
  /// **'Poetic / Song'**
  String get genre_poeticSong;

  /// No description provided for @genre_poeticSongDesc.
  ///
  /// In en, this message translates to:
  /// **'Musical and poetic oral traditions including hymns, laments, and wisdom poetry'**
  String get genre_poeticSongDesc;

  /// No description provided for @genre_instructional.
  ///
  /// In en, this message translates to:
  /// **'Instructional / Regulatory'**
  String get genre_instructional;

  /// No description provided for @genre_instructionalDesc.
  ///
  /// In en, this message translates to:
  /// **'Laws, rituals, procedures, and instructional forms'**
  String get genre_instructionalDesc;

  /// No description provided for @genre_oralDiscourse.
  ///
  /// In en, this message translates to:
  /// **'Oral Discourse'**
  String get genre_oralDiscourse;

  /// No description provided for @genre_oralDiscourseDesc.
  ///
  /// In en, this message translates to:
  /// **'Speeches, teachings, prayers, and discursive oral forms'**
  String get genre_oralDiscourseDesc;

  /// One lower-case word for the genre, read inside saveForm_whatKind.
  ///
  /// In en, this message translates to:
  /// **'narrative'**
  String get genre_narrativeShort;

  /// No description provided for @genre_poeticSongShort.
  ///
  /// In en, this message translates to:
  /// **'poetry'**
  String get genre_poeticSongShort;

  /// No description provided for @genre_instructionalShort.
  ///
  /// In en, this message translates to:
  /// **'instruction'**
  String get genre_instructionalShort;

  /// No description provided for @genre_oralDiscourseShort.
  ///
  /// In en, this message translates to:
  /// **'discourse'**
  String get genre_oralDiscourseShort;

  /// No description provided for @sub_historicalNarrative.
  ///
  /// In en, this message translates to:
  /// **'Historical Narrative'**
  String get sub_historicalNarrative;

  /// No description provided for @sub_personalAccount.
  ///
  /// In en, this message translates to:
  /// **'Personal Account / Testimony'**
  String get sub_personalAccount;

  /// No description provided for @sub_parable.
  ///
  /// In en, this message translates to:
  /// **'Parable / Illustrative Story'**
  String get sub_parable;

  /// No description provided for @sub_originStory.
  ///
  /// In en, this message translates to:
  /// **'Origin / Creation Story'**
  String get sub_originStory;

  /// No description provided for @sub_legend.
  ///
  /// In en, this message translates to:
  /// **'Legend / Hero Story'**
  String get sub_legend;

  /// No description provided for @sub_visionNarrative.
  ///
  /// In en, this message translates to:
  /// **'Vision or Dream Narrative'**
  String get sub_visionNarrative;

  /// No description provided for @sub_genealogy.
  ///
  /// In en, this message translates to:
  /// **'Genealogy'**
  String get sub_genealogy;

  /// No description provided for @sub_eventReport.
  ///
  /// In en, this message translates to:
  /// **'Recent Event Report'**
  String get sub_eventReport;

  /// No description provided for @sub_hymn.
  ///
  /// In en, this message translates to:
  /// **'Hymn / Worship Song'**
  String get sub_hymn;

  /// No description provided for @sub_lament.
  ///
  /// In en, this message translates to:
  /// **'Lament'**
  String get sub_lament;

  /// No description provided for @sub_funeralDirge.
  ///
  /// In en, this message translates to:
  /// **'Funeral Dirge'**
  String get sub_funeralDirge;

  /// No description provided for @sub_victorySong.
  ///
  /// In en, this message translates to:
  /// **'Victory / Celebration Song'**
  String get sub_victorySong;

  /// No description provided for @sub_loveSong.
  ///
  /// In en, this message translates to:
  /// **'Love Song'**
  String get sub_loveSong;

  /// No description provided for @sub_tauntSong.
  ///
  /// In en, this message translates to:
  /// **'Mocking / Taunt Song'**
  String get sub_tauntSong;

  /// No description provided for @sub_blessing.
  ///
  /// In en, this message translates to:
  /// **'Blessing'**
  String get sub_blessing;

  /// No description provided for @sub_curse.
  ///
  /// In en, this message translates to:
  /// **'Curse'**
  String get sub_curse;

  /// No description provided for @sub_wisdomPoem.
  ///
  /// In en, this message translates to:
  /// **'Wisdom Poem / Proverb'**
  String get sub_wisdomPoem;

  /// No description provided for @sub_didacticPoetry.
  ///
  /// In en, this message translates to:
  /// **'Didactic Poetry'**
  String get sub_didacticPoetry;

  /// No description provided for @sub_legalCode.
  ///
  /// In en, this message translates to:
  /// **'Law / Legal Code'**
  String get sub_legalCode;

  /// No description provided for @sub_ritual.
  ///
  /// In en, this message translates to:
  /// **'Ritual / Liturgy'**
  String get sub_ritual;

  /// No description provided for @sub_procedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure / Instruction'**
  String get sub_procedure;

  /// No description provided for @sub_listInventory.
  ///
  /// In en, this message translates to:
  /// **'List / Inventory'**
  String get sub_listInventory;

  /// No description provided for @sub_propheticOracle.
  ///
  /// In en, this message translates to:
  /// **'Prophetic Oracle / Speech'**
  String get sub_propheticOracle;

  /// No description provided for @sub_exhortation.
  ///
  /// In en, this message translates to:
  /// **'Exhortation / Sermon'**
  String get sub_exhortation;

  /// No description provided for @sub_wisdomTeaching.
  ///
  /// In en, this message translates to:
  /// **'Wisdom Teaching'**
  String get sub_wisdomTeaching;

  /// No description provided for @sub_prayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get sub_prayer;

  /// No description provided for @sub_dialogue.
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get sub_dialogue;

  /// No description provided for @sub_epistle.
  ///
  /// In en, this message translates to:
  /// **'Epistle / Letter'**
  String get sub_epistle;

  /// No description provided for @sub_apocalypticDiscourse.
  ///
  /// In en, this message translates to:
  /// **'Apocalyptic Discourse'**
  String get sub_apocalypticDiscourse;

  /// No description provided for @sub_ceremonialSpeech.
  ///
  /// In en, this message translates to:
  /// **'Ceremonial Speech'**
  String get sub_ceremonialSpeech;

  /// No description provided for @sub_communityMemory.
  ///
  /// In en, this message translates to:
  /// **'Community Memory'**
  String get sub_communityMemory;

  /// No description provided for @sub_historicalNarrativeDesc.
  ///
  /// In en, this message translates to:
  /// **'Accounts of events, wars, and key moments in history'**
  String get sub_historicalNarrativeDesc;

  /// No description provided for @sub_personalAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'First-person stories of personal experiences and faith'**
  String get sub_personalAccountDesc;

  /// No description provided for @sub_parableDesc.
  ///
  /// In en, this message translates to:
  /// **'Symbolic stories that teach moral or spiritual lessons'**
  String get sub_parableDesc;

  /// No description provided for @sub_originStoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Stories about how things came to be'**
  String get sub_originStoryDesc;

  /// No description provided for @sub_legendDesc.
  ///
  /// In en, this message translates to:
  /// **'Tales of remarkable people and their great deeds'**
  String get sub_legendDesc;

  /// No description provided for @sub_visionNarrativeDesc.
  ///
  /// In en, this message translates to:
  /// **'Accounts of divine visions and prophetic dreams'**
  String get sub_visionNarrativeDesc;

  /// No description provided for @sub_genealogyDesc.
  ///
  /// In en, this message translates to:
  /// **'Records of family lines and ancestral lineages'**
  String get sub_genealogyDesc;

  /// No description provided for @sub_eventReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Reports of recent happenings in the community'**
  String get sub_eventReportDesc;

  /// No description provided for @sub_hymnDesc.
  ///
  /// In en, this message translates to:
  /// **'Songs of praise and worship to God'**
  String get sub_hymnDesc;

  /// No description provided for @sub_lamentDesc.
  ///
  /// In en, this message translates to:
  /// **'Expressions of grief, sorrow, and mourning'**
  String get sub_lamentDesc;

  /// No description provided for @sub_funeralDirgeDesc.
  ///
  /// In en, this message translates to:
  /// **'Songs performed during mourning and burial ceremonies'**
  String get sub_funeralDirgeDesc;

  /// No description provided for @sub_victorySongDesc.
  ///
  /// In en, this message translates to:
  /// **'Songs celebrating triumphs and joyful events'**
  String get sub_victorySongDesc;

  /// No description provided for @sub_loveSongDesc.
  ///
  /// In en, this message translates to:
  /// **'Songs expressing love and devotion'**
  String get sub_loveSongDesc;

  /// No description provided for @sub_tauntSongDesc.
  ///
  /// In en, this message translates to:
  /// **'Songs of ridicule aimed at enemies or the unfaithful'**
  String get sub_tauntSongDesc;

  /// No description provided for @sub_blessingDesc.
  ///
  /// In en, this message translates to:
  /// **'Words invoking divine favor and protection'**
  String get sub_blessingDesc;

  /// No description provided for @sub_curseDesc.
  ///
  /// In en, this message translates to:
  /// **'Pronouncements of judgment or divine consequence'**
  String get sub_curseDesc;

  /// No description provided for @sub_wisdomPoemDesc.
  ///
  /// In en, this message translates to:
  /// **'Short sayings and poems conveying practical wisdom'**
  String get sub_wisdomPoemDesc;

  /// No description provided for @sub_didacticPoetryDesc.
  ///
  /// In en, this message translates to:
  /// **'Poetic compositions designed to teach and instruct'**
  String get sub_didacticPoetryDesc;

  /// No description provided for @sub_legalCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Rules, statutes, and covenant regulations'**
  String get sub_legalCodeDesc;

  /// No description provided for @sub_ritualDesc.
  ///
  /// In en, this message translates to:
  /// **'Prescribed forms of worship and sacred ceremonies'**
  String get sub_ritualDesc;

  /// No description provided for @sub_procedureDesc.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step directions and practical guidelines'**
  String get sub_procedureDesc;

  /// No description provided for @sub_listInventoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Catalogs, censuses, and organized records'**
  String get sub_listInventoryDesc;

  /// No description provided for @sub_propheticOracleDesc.
  ///
  /// In en, this message translates to:
  /// **'Messages delivered on behalf of God'**
  String get sub_propheticOracleDesc;

  /// No description provided for @sub_exhortationDesc.
  ///
  /// In en, this message translates to:
  /// **'Speeches urging moral and spiritual action'**
  String get sub_exhortationDesc;

  /// No description provided for @sub_wisdomTeachingDesc.
  ///
  /// In en, this message translates to:
  /// **'Instruction on living wisely and righteously'**
  String get sub_wisdomTeachingDesc;

  /// No description provided for @sub_prayerDesc.
  ///
  /// In en, this message translates to:
  /// **'Words addressed to God in worship or petition'**
  String get sub_prayerDesc;

  /// No description provided for @sub_dialogueDesc.
  ///
  /// In en, this message translates to:
  /// **'Conversations and exchanges between people'**
  String get sub_dialogueDesc;

  /// No description provided for @sub_epistleDesc.
  ///
  /// In en, this message translates to:
  /// **'Written messages addressed to communities or individuals'**
  String get sub_epistleDesc;

  /// No description provided for @sub_apocalypticDiscourseDesc.
  ///
  /// In en, this message translates to:
  /// **'Revelations about the end times and God\'s plan'**
  String get sub_apocalypticDiscourseDesc;

  /// No description provided for @sub_ceremonialSpeechDesc.
  ///
  /// In en, this message translates to:
  /// **'Formal addresses for official or sacred occasions'**
  String get sub_ceremonialSpeechDesc;

  /// No description provided for @sub_communityMemoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Shared recollections that preserve group identity'**
  String get sub_communityMemoryDesc;

  /// No description provided for @register_intimate.
  ///
  /// In en, this message translates to:
  /// **'Intimate'**
  String get register_intimate;

  /// No description provided for @register_casual.
  ///
  /// In en, this message translates to:
  /// **'Informal / Casual'**
  String get register_casual;

  /// No description provided for @register_consultative.
  ///
  /// In en, this message translates to:
  /// **'Consultative'**
  String get register_consultative;

  /// No description provided for @register_formal.
  ///
  /// In en, this message translates to:
  /// **'Formal / Official'**
  String get register_formal;

  /// No description provided for @register_ceremonial.
  ///
  /// In en, this message translates to:
  /// **'Ceremonial'**
  String get register_ceremonial;

  /// No description provided for @register_elderAuthority.
  ///
  /// In en, this message translates to:
  /// **'Elder / Authority'**
  String get register_elderAuthority;

  /// No description provided for @register_religiousWorship.
  ///
  /// In en, this message translates to:
  /// **'Religious / Worship'**
  String get register_religiousWorship;

  /// No description provided for @locale_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get locale_english;

  /// No description provided for @locale_portuguese.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get locale_portuguese;

  /// No description provided for @locale_hindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get locale_hindi;

  /// No description provided for @locale_korean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get locale_korean;

  /// No description provided for @locale_spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get locale_spanish;

  /// No description provided for @locale_bahasa.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get locale_bahasa;

  /// No description provided for @locale_french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get locale_french;

  /// No description provided for @locale_tokPisin.
  ///
  /// In en, this message translates to:
  /// **'Tok Pisin'**
  String get locale_tokPisin;

  /// No description provided for @locale_swahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get locale_swahili;

  /// No description provided for @locale_arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get locale_arabic;

  /// No description provided for @locale_chinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get locale_chinese;

  /// No description provided for @locale_selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get locale_selectLanguage;

  /// No description provided for @filter_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filter_all;

  /// No description provided for @filter_pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filter_pending;

  /// No description provided for @filter_uploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get filter_uploaded;

  /// No description provided for @filter_needsCleaning.
  ///
  /// In en, this message translates to:
  /// **'Needs Cleaning'**
  String get filter_needsCleaning;

  /// No description provided for @filter_unclassified.
  ///
  /// In en, this message translates to:
  /// **'Unclassified'**
  String get filter_unclassified;

  /// No description provided for @filter_missingDescription.
  ///
  /// In en, this message translates to:
  /// **'Missing description'**
  String get filter_missingDescription;

  /// No description provided for @detail_duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get detail_duration;

  /// No description provided for @detail_size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get detail_size;

  /// No description provided for @detail_cleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get detail_cleaning;

  /// No description provided for @detail_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get detail_retry;

  /// No description provided for @detail_notFlagged.
  ///
  /// In en, this message translates to:
  /// **'Not flagged'**
  String get detail_notFlagged;

  /// No description provided for @action_flagClean.
  ///
  /// In en, this message translates to:
  /// **'Flag Clean'**
  String get action_flagClean;

  /// No description provided for @action_clearFlag.
  ///
  /// In en, this message translates to:
  /// **'Clear Flag'**
  String get action_clearFlag;

  /// No description provided for @projectPage_recordings.
  ///
  /// In en, this message translates to:
  /// **'recordings'**
  String get projectPage_recordings;

  /// No description provided for @projectPage_hoursRecorded.
  ///
  /// In en, this message translates to:
  /// **'hours recorded'**
  String get projectPage_hoursRecorded;

  /// No description provided for @projectPage_incomplete.
  ///
  /// In en, this message translates to:
  /// **'no record'**
  String get projectPage_incomplete;

  /// No description provided for @projectPage_incompleteSpoken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording without a complete record. See which} other{{count} recordings without a complete record. See which}}'**
  String projectPage_incompleteSpoken(int count);

  /// No description provided for @project_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get project_active;

  /// No description provided for @recording_paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recording_paused;

  /// Under the controls of the recording screen on a wide window, beside the menu
  ///
  /// In en, this message translates to:
  /// **'You can use the menu while you record. The recording goes on.'**
  String get recording_menuKeepsRecording;

  /// No description provided for @recording_recording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recording_recording;

  /// No description provided for @recording_tapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to Record'**
  String get recording_tapToRecord;

  /// No description provided for @recording_sensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get recording_sensitivity;

  /// No description provided for @recording_sensitivityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get recording_sensitivityLow;

  /// No description provided for @recording_sensitivityMed.
  ///
  /// In en, this message translates to:
  /// **'Med'**
  String get recording_sensitivityMed;

  /// No description provided for @recording_sensitivityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get recording_sensitivityHigh;

  /// No description provided for @recording_stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recording_stopRecording;

  /// No description provided for @recording_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get recording_stop;

  /// No description provided for @recording_resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get recording_resume;

  /// No description provided for @recording_resumeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Continue recording'**
  String get recording_resumeSpoken;

  /// No description provided for @recording_minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get recording_minimize;

  /// No description provided for @recording_minimizeSpoken.
  ///
  /// In en, this message translates to:
  /// **'Minimize. The recording keeps going while you use the app'**
  String get recording_minimizeSpoken;

  /// No description provided for @recording_pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recording_pause;

  /// No description provided for @quickRecord_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Classify later'**
  String get quickRecord_subtitle;

  /// No description provided for @quickRecord_classifyLater.
  ///
  /// In en, this message translates to:
  /// **'Classify later'**
  String get quickRecord_classifyLater;

  /// No description provided for @classify_title.
  ///
  /// In en, this message translates to:
  /// **'Classify Recording'**
  String get classify_title;

  /// No description provided for @classify_action.
  ///
  /// In en, this message translates to:
  /// **'Classify'**
  String get classify_action;

  /// No description provided for @classify_success.
  ///
  /// In en, this message translates to:
  /// **'Recording classified'**
  String get classify_success;

  /// No description provided for @classify_register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get classify_register;

  /// No description provided for @classify_selectRegister.
  ///
  /// In en, this message translates to:
  /// **'Select register'**
  String get classify_selectRegister;

  /// No description provided for @classify_predominantHeader.
  ///
  /// In en, this message translates to:
  /// **'PREDOMINANT CLASSIFICATION'**
  String get classify_predominantHeader;

  /// No description provided for @classify_addAlternativeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ambiguous? Add alternative classification'**
  String get classify_addAlternativeTitle;

  /// No description provided for @classify_secondaryNote.
  ///
  /// In en, this message translates to:
  /// **'Only the predominant classification counts toward genre time totals.'**
  String get classify_secondaryNote;

  /// No description provided for @classify_secondaryGenre.
  ///
  /// In en, this message translates to:
  /// **'Secondary genre'**
  String get classify_secondaryGenre;

  /// No description provided for @classify_secondarySubcategory.
  ///
  /// In en, this message translates to:
  /// **'Secondary subcategory'**
  String get classify_secondarySubcategory;

  /// No description provided for @classify_secondaryRegister.
  ///
  /// In en, this message translates to:
  /// **'Secondary register'**
  String get classify_secondaryRegister;

  /// No description provided for @classify_clearAlternative.
  ///
  /// In en, this message translates to:
  /// **'Clear alternative'**
  String get classify_clearAlternative;

  /// No description provided for @recording_removeSecondary.
  ///
  /// In en, this message translates to:
  /// **'Remove alternative classification'**
  String get recording_removeSecondary;

  /// No description provided for @recording_secondaryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Alternative classification removed'**
  String get recording_secondaryRemoved;

  /// No description provided for @recording_secondaryCollisionBanner.
  ///
  /// In en, this message translates to:
  /// **'This recording\'s primary and secondary classifications are the same. Clear the secondary or change the primary to sync.'**
  String get recording_secondaryCollisionBanner;

  /// No description provided for @recording_clearSecondary.
  ///
  /// In en, this message translates to:
  /// **'Clear secondary'**
  String get recording_clearSecondary;

  /// No description provided for @recording_unclassified.
  ///
  /// In en, this message translates to:
  /// **'Unclassified'**
  String get recording_unclassified;

  /// No description provided for @recording_unclassifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Recordings pending classification'**
  String get recording_unclassifiedDesc;

  /// No description provided for @recording_unclassifiedSubcategoryDesc.
  ///
  /// In en, this message translates to:
  /// **'Holds recordings still waiting to be classified'**
  String get recording_unclassifiedSubcategoryDesc;

  /// No description provided for @recording_selectMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get recording_selectMicrophone;

  /// No description provided for @recording_builtInMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get recording_builtInMicrophone;

  /// No description provided for @recording_micPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone to see the list.'**
  String get recording_micPermissionNeeded;

  /// No description provided for @recording_micPermissionButton.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get recording_micPermissionButton;

  /// No description provided for @recording_micPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone is blocked in the device settings.'**
  String get recording_micPermissionDenied;

  /// No description provided for @recording_noDevicesFound.
  ///
  /// In en, this message translates to:
  /// **'No microphone found. The device default stays.'**
  String get recording_noDevicesFound;

  /// No description provided for @recording_storageLowWarnTitle.
  ///
  /// In en, this message translates to:
  /// **'Low space'**
  String get recording_storageLowWarnTitle;

  /// No description provided for @recording_storageLowWarnBody.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} minutes of recording fit.'**
  String recording_storageLowWarnBody(int minutes);

  /// No description provided for @recording_storageRefuseTitle.
  ///
  /// In en, this message translates to:
  /// **'No room to record'**
  String get recording_storageRefuseTitle;

  /// No description provided for @recording_storageRefuseBody.
  ///
  /// In en, this message translates to:
  /// **'Delete from the device what was already sent.'**
  String get recording_storageRefuseBody;

  /// No description provided for @recording_storageNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get recording_storageNotNow;

  /// No description provided for @recording_storageFree.
  ///
  /// In en, this message translates to:
  /// **'Free up space'**
  String get recording_storageFree;

  /// No description provided for @recording_storageRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recording_storageRecord;

  /// No description provided for @recording_micBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The microphone is blocked'**
  String get recording_micBlockedTitle;

  /// No description provided for @recording_micBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in your device settings to record.'**
  String get recording_micBlockedBody;

  /// No description provided for @recording_micBlockedOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get recording_micBlockedOpenSettings;

  /// No description provided for @recording_storageBandTitle.
  ///
  /// In en, this message translates to:
  /// **'Low space.'**
  String get recording_storageBandTitle;

  /// No description provided for @recording_storageBandBody.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Less than 1 minute fits.} =1{About 1 minute fits.} other{About {minutes} minutes fit.}}'**
  String recording_storageBandBody(int minutes);

  /// No description provided for @recording_storageForceStopped.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped due to critically low storage. Your progress has been saved.'**
  String get recording_storageForceStopped;

  /// No description provided for @recording_savedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved at {time}'**
  String recording_savedAt(String time);

  /// No description provided for @recording_continuedInBackground.
  ///
  /// In en, this message translates to:
  /// **'The recording continued in the background.'**
  String get recording_continuedInBackground;

  /// No description provided for @recording_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get recording_cancel;

  /// No description provided for @recording_recoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Recover interrupted recording?'**
  String get recording_recoverTitle;

  /// No description provided for @recording_recoverBody.
  ///
  /// In en, this message translates to:
  /// **'We found about {minutes} min of audio from an earlier session.'**
  String recording_recoverBody(int minutes);

  /// No description provided for @recording_recoverButton.
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get recording_recoverButton;

  /// No description provided for @recording_recoverDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recording_recoverDiscard;

  /// No description provided for @recording_recoverFailedLastSegment.
  ///
  /// In en, this message translates to:
  /// **'Some audio near the end could not be read and was skipped.'**
  String get recording_recoverFailedLastSegment;

  /// Quick notice when a door is refused because a recording is in course or paused
  ///
  /// In en, this message translates to:
  /// **'You\'re recording. Finish first.'**
  String get recording_finishFirst;

  /// No description provided for @recording_inProgressNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording in progress'**
  String get recording_inProgressNotificationTitle;

  /// No description provided for @recording_inProgressNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to return to the app'**
  String get recording_inProgressNotificationBody;

  /// No description provided for @recording_finalizing.
  ///
  /// In en, this message translates to:
  /// **'Finalizing recording…'**
  String get recording_finalizing;

  /// No description provided for @recording_combiningSegments.
  ///
  /// In en, this message translates to:
  /// **'Combining segments…'**
  String get recording_combiningSegments;

  /// No description provided for @recording_compressingAudio.
  ///
  /// In en, this message translates to:
  /// **'Compressing audio…'**
  String get recording_compressingAudio;

  /// No description provided for @recording_finalizationDegradedHint.
  ///
  /// In en, this message translates to:
  /// **'Audio quality may be reduced.'**
  String get recording_finalizationDegradedHint;

  /// No description provided for @recording_notSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get recording_notSavedTitle;

  /// No description provided for @recording_notSavedKept.
  ///
  /// In en, this message translates to:
  /// **'The audio was kept in «To save». You can save it from there.'**
  String get recording_notSavedKept;

  /// No description provided for @recording_seeKept.
  ///
  /// In en, this message translates to:
  /// **'See To save'**
  String get recording_seeKept;

  /// No description provided for @recording_nothingKept.
  ///
  /// In en, this message translates to:
  /// **'No audio was kept.'**
  String get recording_nothingKept;

  /// No description provided for @recording_recordAnew.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recording_recordAnew;

  /// No description provided for @recording_micRefusedWeb.
  ///
  /// In en, this message translates to:
  /// **'The browser didn\'t let us use the microphone.'**
  String get recording_micRefusedWeb;

  /// No description provided for @recording_micRefusedWebHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone in the padlock next to the address.'**
  String get recording_micRefusedWebHint;

  /// No description provided for @recording_browserCannotKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'This browser can\'t keep the recording'**
  String get recording_browserCannotKeepTitle;

  /// No description provided for @recording_browserCannotKeepBody.
  ///
  /// In en, this message translates to:
  /// **'Leave the private window, free up space on the device or use another browser.'**
  String get recording_browserCannotKeepBody;

  /// No description provided for @recording_finalizationFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We tried to recover the audio but no segments were available.'**
  String get recording_finalizationFailedBody;

  /// No description provided for @recording_finalizationFailedBodyPipeline.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t finish processing this recording. It is kept in your unsaved recordings.'**
  String get recording_finalizationFailedBodyPipeline;

  /// No description provided for @recording_finalizationErrorBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get recording_finalizationErrorBack;

  /// No description provided for @recording_discardAndReturn.
  ///
  /// In en, this message translates to:
  /// **'Discard and return'**
  String get recording_discardAndReturn;

  /// Headline shown under the timer while audio is being finalized after stop
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get recording_savingRecording;

  /// Title of the inline status card shown in place of pause/stop controls during finalization
  ///
  /// In en, this message translates to:
  /// **'Processing your audio'**
  String get recording_processingYourAudio;

  /// Body copy reassuring the user that the save screen will appear automatically
  ///
  /// In en, this message translates to:
  /// **'Don\'t close the app. The form opens next.'**
  String get recording_dontCloseSaveNext;

  /// Short uppercase tag shown on the right of the inline finalization card
  ///
  /// In en, this message translates to:
  /// **'FINALIZING'**
  String get recording_stageShortFinalizing;

  /// Short uppercase tag — combining segments stage
  ///
  /// In en, this message translates to:
  /// **'COMBINING'**
  String get recording_stageShortCombining;

  /// Short uppercase tag — compressing audio stage
  ///
  /// In en, this message translates to:
  /// **'COMPRESSING'**
  String get recording_stageShortCompressing;

  /// Quick notice when a stopped recording was saved with reduced sound quality
  ///
  /// In en, this message translates to:
  /// **'Saved. The sound may have lost quality.'**
  String get recording_savedQualityReduced;

  /// Snackbar shown when the user taps a navigation tab while audio is being finalized
  ///
  /// In en, this message translates to:
  /// **'Saving the recording. Wait a moment.'**
  String get recording_savingPleaseWait;

  /// No description provided for @profile_defaultMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get profile_defaultMicrophone;

  /// No description provided for @profile_systemDefault.
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get profile_systemDefault;

  /// The microphone nobody chose, in a web browser
  ///
  /// In en, this message translates to:
  /// **'Browser default'**
  String get profile_browserDefault;

  /// No description provided for @error_network.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the server. Please check your internet connection and try again.'**
  String get error_network;

  /// No description provided for @error_secureConnection.
  ///
  /// In en, this message translates to:
  /// **'A secure connection could not be established. Please try again later.'**
  String get error_secureConnection;

  /// No description provided for @error_timeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please check your connection and try again.'**
  String get error_timeout;

  /// No description provided for @error_invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please try again.'**
  String get error_invalidCredentials;

  /// No description provided for @error_userNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with that email address.'**
  String get error_userNotFound;

  /// No description provided for @error_accountExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get error_accountExists;

  /// No description provided for @error_emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get error_emailRequired;

  /// No description provided for @error_passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get error_passwordRequired;

  /// No description provided for @error_sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get error_sessionExpired;

  /// No description provided for @error_profileLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile. Please try again.'**
  String get error_profileLoadFailed;

  /// No description provided for @error_profileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update your profile. Please try again.'**
  String get error_profileUpdateFailed;

  /// No description provided for @error_imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not upload the image. Please try again.'**
  String get error_imageUploadFailed;

  /// No description provided for @error_notAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in. Please log in and try again.'**
  String get error_notAuthenticated;

  /// No description provided for @error_noPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to perform this action.'**
  String get error_noPermission;

  /// No description provided for @error_generic.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get error_generic;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @storyteller_title.
  ///
  /// In en, this message translates to:
  /// **'Storytellers'**
  String get storyteller_title;

  /// No description provided for @storyteller_singular.
  ///
  /// In en, this message translates to:
  /// **'Storyteller'**
  String get storyteller_singular;

  /// No description provided for @storyteller_addNew.
  ///
  /// In en, this message translates to:
  /// **'Add storyteller'**
  String get storyteller_addNew;

  /// No description provided for @storyteller_createTitle.
  ///
  /// In en, this message translates to:
  /// **'New storyteller'**
  String get storyteller_createTitle;

  /// No description provided for @storyteller_editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit storyteller'**
  String get storyteller_editTitle;

  /// No description provided for @storyteller_speakerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get storyteller_speakerName;

  /// No description provided for @storyteller_sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get storyteller_sex;

  /// No description provided for @storyteller_sexMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get storyteller_sexMale;

  /// No description provided for @storyteller_sexFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get storyteller_sexFemale;

  /// No description provided for @storyteller_age.
  ///
  /// In en, this message translates to:
  /// **'Age (optional)'**
  String get storyteller_age;

  /// No description provided for @storyteller_location.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get storyteller_location;

  /// No description provided for @storyteller_dialect.
  ///
  /// In en, this message translates to:
  /// **'Dialect (optional)'**
  String get storyteller_dialect;

  /// No description provided for @storyteller_externalAcceptanceDescription.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the person agreed to be recorded, with a signed form or consent spoken and recorded.'**
  String get storyteller_externalAcceptanceDescription;

  /// No description provided for @storyteller_externalAcceptanceInfo.
  ///
  /// In en, this message translates to:
  /// **'Before recording, ask for the person\'s consent: a signed form, or consent spoken aloud and recorded. Keep that record with whoever looks after the project.'**
  String get storyteller_externalAcceptanceInfo;

  /// No description provided for @storyteller_createRequiresConnection.
  ///
  /// In en, this message translates to:
  /// **'Creating a storyteller requires an internet connection.'**
  String get storyteller_createRequiresConnection;

  /// No description provided for @storyteller_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete storyteller?'**
  String get storyteller_deleteTitle;

  /// No description provided for @storyteller_deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s recordings will have no storyteller.'**
  String storyteller_deleteMessage(String name);

  /// No description provided for @storyteller_recordingsDoor.
  ///
  /// In en, this message translates to:
  /// **'Recordings of {name}'**
  String storyteller_recordingsDoor(String name);

  /// No description provided for @storyteller_recordingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recordings yet} =1{1 recording} other{{count} recordings}}'**
  String storyteller_recordingCount(int count);

  /// No description provided for @storyteller_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete storyteller'**
  String get storyteller_delete;

  /// No description provided for @storyteller_deleted.
  ///
  /// In en, this message translates to:
  /// **'Storyteller deleted'**
  String get storyteller_deleted;

  /// No description provided for @storyteller_deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Try again.'**
  String get storyteller_deleteFailed;

  /// No description provided for @storyteller_selectHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a storyteller'**
  String get storyteller_selectHint;

  /// No description provided for @storyteller_required.
  ///
  /// In en, this message translates to:
  /// **'A storyteller is required'**
  String get storyteller_required;

  /// No description provided for @storyteller_searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search storytellers'**
  String get storyteller_searchPlaceholder;

  /// No description provided for @storyteller_empty.
  ///
  /// In en, this message translates to:
  /// **'No storytellers yet'**
  String get storyteller_empty;

  /// No description provided for @storyteller_emptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a storyteller for the project to assign to recordings.'**
  String get storyteller_emptyDescription;

  /// No description provided for @storyteller_offlineNoCache.
  ///
  /// In en, this message translates to:
  /// **'No internet. Storytellers appear when you connect.'**
  String get storyteller_offlineNoCache;

  /// No description provided for @storyteller_searchByNameOrPlace.
  ///
  /// In en, this message translates to:
  /// **'Search by name or place'**
  String get storyteller_searchByNameOrPlace;

  /// No description provided for @storyteller_recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get storyteller_recent;

  /// No description provided for @storyteller_all.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get storyteller_all;

  /// No description provided for @storyteller_newOne.
  ///
  /// In en, this message translates to:
  /// **'New storyteller'**
  String get storyteller_newOne;

  /// No description provided for @storyteller_ageValidator.
  ///
  /// In en, this message translates to:
  /// **'Write an age between 1 and 120.'**
  String get storyteller_ageValidator;

  /// No description provided for @storyteller_howToRecordConsent.
  ///
  /// In en, this message translates to:
  /// **'How to record consent'**
  String get storyteller_howToRecordConsent;

  /// No description provided for @storyteller_gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get storyteller_gotIt;

  /// No description provided for @storyteller_dialectHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Kaingang from Paraná'**
  String get storyteller_dialectHint;

  /// No description provided for @storyteller_nameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Dona Iraci'**
  String get storyteller_nameHint;

  /// No description provided for @storyteller_ageHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. 72'**
  String get storyteller_ageHint;

  /// No description provided for @storyteller_locationHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Rio das Cobras'**
  String get storyteller_locationHint;

  /// No description provided for @storyteller_saved.
  ///
  /// In en, this message translates to:
  /// **'Storyteller saved'**
  String get storyteller_saved;

  /// No description provided for @storyteller_ageYearsShort.
  ///
  /// In en, this message translates to:
  /// **'{age}y'**
  String storyteller_ageYearsShort(int age);

  /// No description provided for @filters_sheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filters_sheetTitle;

  /// No description provided for @filters_removeFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove the filter {name}'**
  String filters_removeFilter(String name);

  /// Section header in the recordings filter sheet for the on-device status chips. Names the device because two of its chips (unclassified, missing description) read almost identically to the pendency chips below, and where the answer comes from is the only difference (ENG-383).
  ///
  /// In en, this message translates to:
  /// **'Status on this device'**
  String get filters_sectionStatus;

  /// Supporting line under the status section header in the recordings filter sheet (ENG-383).
  ///
  /// In en, this message translates to:
  /// **'Narrows the recordings already on screen. Works offline.'**
  String get filters_sectionStatusHint;

  /// No description provided for @filters_sectionGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get filters_sectionGenre;

  /// No description provided for @filters_sectionStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Storyteller'**
  String get filters_sectionStoryteller;

  /// No description provided for @filters_sectionUser.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get filters_sectionUser;

  /// Section header in the recordings filter sheet for the review-pendency filter. Names the server because the chips below repeat the wording of the status chips above in several languages (ENG-383).
  ///
  /// In en, this message translates to:
  /// **'What the server says is missing'**
  String get filters_sectionPendency;

  /// Supporting line under the pendency section header in the recordings filter sheet (ENG-383).
  ///
  /// In en, this message translates to:
  /// **'Asks the server which recordings still need details. Needs a connection.'**
  String get filters_sectionPendencyHint;

  /// No description provided for @filter_apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get filter_apply;

  /// No description provided for @filter_reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get filter_reset;

  /// No description provided for @filter_clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get filter_clearAll;

  /// No description provided for @filter_countActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 filter} other{{count} filters}}'**
  String filter_countActive(num count);

  /// No description provided for @filter_userAll.
  ///
  /// In en, this message translates to:
  /// **'Any user'**
  String get filter_userAll;

  /// No description provided for @filter_userSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get filter_userSearchHint;

  /// No description provided for @filter_userYou.
  ///
  /// In en, this message translates to:
  /// **'You · {email}'**
  String filter_userYou(String email);

  /// No description provided for @filter_storytellerAll.
  ///
  /// In en, this message translates to:
  /// **'Any storyteller'**
  String get filter_storytellerAll;

  /// No description provided for @filter_genreAll.
  ///
  /// In en, this message translates to:
  /// **'Any genre'**
  String get filter_genreAll;

  /// No description provided for @filter_pendencyAll.
  ///
  /// In en, this message translates to:
  /// **'Any field'**
  String get filter_pendencyAll;

  /// No description provided for @filters_subcategoryOf.
  ///
  /// In en, this message translates to:
  /// **'Subcategory of {genre}'**
  String filters_subcategoryOf(String genre);

  /// No description provided for @filters_anySubcategory.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filters_anySubcategory;

  /// No description provided for @filters_otherStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get filters_otherStoryteller;

  /// No description provided for @filters_anyStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get filters_anyStoryteller;

  /// No description provided for @filters_searchOtherStoryteller.
  ///
  /// In en, this message translates to:
  /// **'Search for another storyteller'**
  String get filters_searchOtherStoryteller;

  /// No description provided for @filters_anyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get filters_anyone;

  /// No description provided for @filters_onlyNeedsCleaning.
  ///
  /// In en, this message translates to:
  /// **'Only the ones marked for cleaning'**
  String get filters_onlyNeedsCleaning;

  /// No description provided for @filters_show.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{See {count} recordings} =1{See 1 recording} other{See {count} recordings}}'**
  String filters_show(int count);

  /// No description provided for @filters_showAny.
  ///
  /// In en, this message translates to:
  /// **'See recordings'**
  String get filters_showAny;

  /// No description provided for @detail_recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get detail_recordedBy;

  /// No description provided for @detail_storyteller.
  ///
  /// In en, this message translates to:
  /// **'Storyteller'**
  String get detail_storyteller;

  /// No description provided for @recording_unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get recording_unknownUser;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @invite_title.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get invite_title;

  /// No description provided for @invite_roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get invite_roleMember;

  /// No description provided for @invite_roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get invite_roleManager;

  /// No description provided for @invite_sendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send Invite'**
  String get invite_sendInvite;

  /// No description provided for @invite_nameOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Name or email'**
  String get invite_nameOrEmail;

  /// No description provided for @invite_atLeastTwo.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 letters.'**
  String get invite_atLeastTwo;

  /// No description provided for @invite_nobodyFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody with that name has an account in the app.'**
  String get invite_nobodyFound;

  /// No description provided for @invite_who.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get invite_who;

  /// No description provided for @invite_change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get invite_change;

  /// No description provided for @invite_joinsAs.
  ///
  /// In en, this message translates to:
  /// **'Joins as'**
  String get invite_joinsAs;

  /// No description provided for @invite_managerCan.
  ///
  /// In en, this message translates to:
  /// **'A manager can also invite, remove people from the team and edit the project.'**
  String get invite_managerCan;

  /// No description provided for @invite_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not invite. Try again.'**
  String get invite_failed;

  /// No description provided for @invite_onlyAccounts.
  ///
  /// In en, this message translates to:
  /// **'Only people who already have an account in the app appear. Type at least 2 letters.'**
  String get invite_onlyAccounts;

  /// No description provided for @recording_recoveryInProgress.
  ///
  /// In en, this message translates to:
  /// **'Recovering…'**
  String get recording_recoveryInProgress;

  /// No description provided for @recording_recoveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Recovery failed'**
  String get recording_recoveryFailed;

  /// No description provided for @recording_recoverySessionNotFound.
  ///
  /// In en, this message translates to:
  /// **'Session not found'**
  String get recording_recoverySessionNotFound;

  /// No description provided for @recording_recoveryNoAudio.
  ///
  /// In en, this message translates to:
  /// **'No audio to recover'**
  String get recording_recoveryNoAudio;

  /// No description provided for @recording_recoveryConcatFailed.
  ///
  /// In en, this message translates to:
  /// **'Concatenation failed'**
  String get recording_recoveryConcatFailed;

  /// No description provided for @a11y_startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get a11y_startRecording;

  /// No description provided for @a11y_createProject.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get a11y_createProject;

  /// No description provided for @a11y_playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play audio'**
  String get a11y_playAudio;

  /// No description provided for @a11y_pauseAudio.
  ///
  /// In en, this message translates to:
  /// **'Pause audio'**
  String get a11y_pauseAudio;

  /// No description provided for @a11y_minimapScrubber.
  ///
  /// In en, this message translates to:
  /// **'Audio overview. Tap or drag to navigate to a position.'**
  String get a11y_minimapScrubber;

  /// No description provided for @a11y_tabLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} tab'**
  String a11y_tabLabel(String label);

  /// No description provided for @profile_adminBadge.
  ///
  /// In en, this message translates to:
  /// **'Manages the platform'**
  String get profile_adminBadge;

  /// No description provided for @profile_setYourName.
  ///
  /// In en, this message translates to:
  /// **'Set your name'**
  String get profile_setYourName;

  /// No description provided for @profile_changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profile_changePhoto;

  /// No description provided for @profile_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profile_edit;

  /// No description provided for @profile_inviteAcceptFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to accept invite'**
  String get profile_inviteAcceptFailed;

  /// No description provided for @profile_inviteDeclineFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to decline invite'**
  String get profile_inviteDeclineFailed;

  /// No description provided for @profile_typeDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get profile_typeDeleteWord;

  /// No description provided for @trim_splitError.
  ///
  /// In en, this message translates to:
  /// **'Error splitting: {error}'**
  String trim_splitError(String error);

  /// No description provided for @error_serverFailure.
  ///
  /// In en, this message translates to:
  /// **'The server could not complete the request. Please try again.'**
  String get error_serverFailure;

  /// No description provided for @error_importNoBytes.
  ///
  /// In en, this message translates to:
  /// **'This file is empty and cannot be imported.'**
  String get error_importNoBytes;

  /// No description provided for @error_ffmpegProcessingFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio processing failed.'**
  String get error_ffmpegProcessingFailed;

  /// No description provided for @error_downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed.'**
  String get error_downloadFailed;

  /// No description provided for @projectSettings_noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get projectSettings_noInternet;

  /// No description provided for @projectSettings_noInternetDescription.
  ///
  /// In en, this message translates to:
  /// **'The project opens when the internet is back.'**
  String get projectSettings_noInternetDescription;

  /// No description provided for @recording_noAudioAvailable.
  ///
  /// In en, this message translates to:
  /// **'No audio available'**
  String get recording_noAudioAvailable;

  /// No description provided for @recording_noPendingUploads.
  ///
  /// In en, this message translates to:
  /// **'No pending uploads'**
  String get recording_noPendingUploads;

  /// No description provided for @recording_uploadQueue.
  ///
  /// In en, this message translates to:
  /// **'Upload Queue'**
  String get recording_uploadQueue;

  /// No description provided for @recording_previewSelection.
  ///
  /// In en, this message translates to:
  /// **'Preview Selection'**
  String get recording_previewSelection;

  /// No description provided for @recording_stopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop Preview'**
  String get recording_stopPreview;

  /// No description provided for @recording_audioLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load audio'**
  String get recording_audioLoadFailed;

  /// No description provided for @status_offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'No internet. Sending continues when it is back.'**
  String get status_offlineNotice;

  /// No description provided for @status_noProject.
  ///
  /// In en, this message translates to:
  /// **'No project assigned.'**
  String get status_noProject;

  /// No description provided for @status_noProjectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t been added to any project yet. Please contact your administrator and wait to be assigned.'**
  String get status_noProjectSubtitle;

  /// No description provided for @a11y_recordingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Recording in progress, tap to pause'**
  String get a11y_recordingInProgress;

  /// No description provided for @a11y_recordingPaused.
  ///
  /// In en, this message translates to:
  /// **'Recording paused, tap to resume'**
  String get a11y_recordingPaused;

  /// No description provided for @recording_audioFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Audio file not found'**
  String get recording_audioFileNotFound;

  /// No description provided for @trim_segmentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Segment {index} — removed'**
  String trim_segmentRemoved(int index);

  /// No description provided for @trim_segmentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Segment {index} of {total}'**
  String trim_segmentOfTotal(int index, int total);

  /// No description provided for @recovery_interruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Interrupted recordings'**
  String get recovery_interruptedTitle;

  /// No description provided for @recovery_startedAt.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}'**
  String recovery_startedAt(String time);

  /// No description provided for @recovery_resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recovery_resume;

  /// No description provided for @recovery_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get recovery_save;

  /// No description provided for @recovery_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recovery_discard;

  /// No description provided for @recovery_confirmDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard recording?'**
  String get recovery_confirmDiscardTitle;

  /// No description provided for @recovery_confirmDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'{duration} of audio will be permanently deleted.'**
  String recovery_confirmDiscardBody(String duration);

  /// No description provided for @recovery_homeBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 interrupted recording — tap to resume} other{{count} interrupted recordings — tap to resume}}'**
  String recovery_homeBanner(int count);

  /// No description provided for @recovery_unsavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unsaved recording} other{{count} unsaved recordings}}'**
  String recovery_unsavedCount(int count);

  /// No description provided for @recovery_latestSummary.
  ///
  /// In en, this message translates to:
  /// **'Latest · {duration} · {time}'**
  String recovery_latestSummary(String duration, String time);

  /// No description provided for @recovery_review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get recovery_review;

  /// No description provided for @recovery_unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved recordings'**
  String get recovery_unsavedTitle;

  /// No description provided for @recovery_unsavedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording to review} other{{count} recordings to review}}'**
  String recovery_unsavedSubtitle(int count);

  /// No description provided for @recovery_discardAll.
  ///
  /// In en, this message translates to:
  /// **'Discard all'**
  String get recovery_discardAll;

  /// No description provided for @recovery_discardAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard all recordings?'**
  String get recovery_discardAllTitle;

  /// No description provided for @recovery_discardAllBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording will be permanently deleted.} other{{count} recordings will be permanently deleted.}}'**
  String recovery_discardAllBody(int count);

  /// No description provided for @recovery_newBadge.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get recovery_newBadge;

  /// No description provided for @recovery_mostRecent.
  ///
  /// In en, this message translates to:
  /// **'Most recent'**
  String get recovery_mostRecent;

  /// No description provided for @recovery_recordingNumbered.
  ///
  /// In en, this message translates to:
  /// **'Recording {number}'**
  String recovery_recordingNumbered(int number);

  /// No description provided for @format_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get format_yesterday;

  /// No description provided for @recovery_backToList.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get recovery_backToList;

  /// No description provided for @upload_inProgressNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploading recording'**
  String get upload_inProgressNotificationTitle;

  /// No description provided for @upload_inProgressNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Sending audio in the background'**
  String get upload_inProgressNotificationBody;

  /// No description provided for @upload_completeNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload complete'**
  String get upload_completeNotificationTitle;

  /// No description provided for @upload_failedNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get upload_failedNotificationTitle;

  /// Live Activity (iOS) lock-screen status while a recording session is active.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get liveActivity_recordingStatus;

  /// Live Activity (iOS) lock-screen and Dynamic Island short status while an upload is running.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get liveActivity_uploadingStatus;

  /// Label on the pill that opens the guided completion flow for a recording's ficha (ENG-374).
  ///
  /// In en, this message translates to:
  /// **'Complete details'**
  String get recording_completeFicha;

  /// Title of the guided completion sheet (ENG-374).
  ///
  /// In en, this message translates to:
  /// **'Complete the details'**
  String get recording_completeFichaTitle;

  /// Subtitle of the guided completion sheet: how many steps it holds, plus the reassurance that the user may leave and return.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 detail is still open. Fill it in now, or come back to it later.} other{{count} details are still open. Fill them in now, or come back to them later.}}'**
  String recording_completeFichaSubtitle(int count);

  /// Primary action of the completion sheet when no step has been resolved yet.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get recording_completeFichaStart;

  /// Primary action of the completion sheet once at least one step has been resolved.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get recording_completeFichaContinue;

  /// Step title: the recording has no genre/register yet. Names the gap, never blames the user.
  ///
  /// In en, this message translates to:
  /// **'No classification'**
  String get recording_pendencyClassification;

  /// Step context line explaining why the classification matters.
  ///
  /// In en, this message translates to:
  /// **'Genre and register say what kind of story this is.'**
  String get recording_pendencyClassificationContext;

  /// Step title: the recording's description does not meet the minimum.
  ///
  /// In en, this message translates to:
  /// **'Description too short'**
  String get recording_pendencyDescription;

  /// Step context line explaining what the description should contain.
  ///
  /// In en, this message translates to:
  /// **'A few words about what happens in the recording.'**
  String get recording_pendencyDescriptionContext;

  /// Step title: no storyteller is assigned to the recording.
  ///
  /// In en, this message translates to:
  /// **'No storyteller'**
  String get recording_pendencyStoryteller;

  /// Step context line explaining what the storyteller field is for.
  ///
  /// In en, this message translates to:
  /// **'Who tells this story.'**
  String get recording_pendencyStorytellerContext;

  /// No description provided for @trim_excludeRange.
  ///
  /// In en, this message translates to:
  /// **'Exclude stretch'**
  String get trim_excludeRange;

  /// No description provided for @recording_uploadRefusedEditMessage.
  ///
  /// In en, this message translates to:
  /// **'The server refused the edited audio ({reason}). The earlier audio is still published.'**
  String recording_uploadRefusedEditMessage(String reason);

  /// No description provided for @recording_uploadRefusedEditNoReasonMessage.
  ///
  /// In en, this message translates to:
  /// **'The server refused the edited audio. The earlier audio is still published.'**
  String get recording_uploadRefusedEditNoReasonMessage;

  /// No description provided for @recording_uploadRefusedMessage.
  ///
  /// In en, this message translates to:
  /// **'The upload was refused. You can try again.'**
  String get recording_uploadRefusedMessage;

  /// No description provided for @recording_uploadRefusalObjectMissing.
  ///
  /// In en, this message translates to:
  /// **'the audio did not reach the server'**
  String get recording_uploadRefusalObjectMissing;

  /// No description provided for @recording_uploadRefusalSizeMismatch.
  ///
  /// In en, this message translates to:
  /// **'the audio size does not match the recorded size'**
  String get recording_uploadRefusalSizeMismatch;

  /// No description provided for @recording_uploadRefusalChecksumMismatch.
  ///
  /// In en, this message translates to:
  /// **'the audio content arrived different from what was sent'**
  String get recording_uploadRefusalChecksumMismatch;

  /// No description provided for @recordings_viewAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordings_viewAll;

  /// No description provided for @recordings_viewMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing something'**
  String get recordings_viewMissing;

  /// No description provided for @recordings_viewMissingCount.
  ///
  /// In en, this message translates to:
  /// **'Missing something · {count}'**
  String recordings_viewMissingCount(int count);

  /// No description provided for @recordings_viewWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get recordings_viewWaiting;

  /// No description provided for @recordings_viewWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting · {count}'**
  String recordings_viewWaitingCount(int count);

  /// No description provided for @recordings_waitingLine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} waiting to be sent} other{{count} waiting to be sent}}'**
  String recordings_waitingLine(int count);

  /// No description provided for @recordings_retryAll.
  ///
  /// In en, this message translates to:
  /// **'Retry all'**
  String get recordings_retryAll;

  /// No description provided for @recordings_shownOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{shown} of 1 recording} other{{shown} of {total} recordings}}'**
  String recordings_shownOfTotal(String shown, int total);

  /// No description provided for @recordings_activeFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter on: {list}. Change'**
  String recordings_activeFilter(String list);

  /// No description provided for @recordings_filterCleaning.
  ///
  /// In en, this message translates to:
  /// **'marked for cleaning'**
  String get recordings_filterCleaning;

  /// No description provided for @recordings_missingLine.
  ///
  /// In en, this message translates to:
  /// **'Missing: {list}'**
  String recordings_missingLine(String list);

  /// No description provided for @recordings_missingGenre.
  ///
  /// In en, this message translates to:
  /// **'genre'**
  String get recordings_missingGenre;

  /// No description provided for @recordings_missingRegister.
  ///
  /// In en, this message translates to:
  /// **'how it was spoken'**
  String get recordings_missingRegister;

  /// No description provided for @recordings_missingStoryteller.
  ///
  /// In en, this message translates to:
  /// **'storyteller'**
  String get recordings_missingStoryteller;

  /// No description provided for @recordings_missingDescription.
  ///
  /// In en, this message translates to:
  /// **'description'**
  String get recordings_missingDescription;

  /// No description provided for @recordings_missingOffline.
  ///
  /// In en, this message translates to:
  /// **'You need internet to see what is missing.'**
  String get recordings_missingOffline;

  /// No description provided for @recordings_missingFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t see what is missing right now.'**
  String get recordings_missingFailed;

  /// No description provided for @recordings_seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get recordings_seeAll;

  /// No description provided for @recordings_missingRest.
  ///
  /// In en, this message translates to:
  /// **'You need internet to see the rest.'**
  String get recordings_missingRest;

  /// No description provided for @recordings_missingFailedRest.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t see the rest right now.'**
  String get recordings_missingFailedRest;

  /// Title of the window «Sair» shows when the person's recordings stay on this device
  ///
  /// In en, this message translates to:
  /// **'There are still recordings on this device'**
  String get profile_leavePendingTitle;

  /// Body of that window when only recordings not sent stay
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording has not been sent yet. It is kept here and only continues when you sign in on this device again.} other{{count} recordings have not been sent yet. They are kept here and only continue when you sign in on this device again.}}'**
  String profile_leavePendingUnsent(int count);

  /// Body of that window when only recordings not saved stay
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recording has not been saved yet. It is kept here and only continues when you sign in on this device again.} other{{count} recordings have not been saved yet. They are kept here and only continue when you sign in on this device again.}}'**
  String profile_leavePendingUnsaved(int count);

  /// Body of that window when recordings not sent and not saved stay
  ///
  /// In en, this message translates to:
  /// **'{unsent, plural, =1{1 recording has not been sent yet} other{{unsent} recordings have not been sent yet}} and {unsaved, plural, =1{1 has not been saved} other{{unsaved} have not been saved}}. They are kept here and only continue when you sign in on this device again.'**
  String profile_leavePendingBoth(int unsent, int unsaved);

  /// Button that signs out and keeps the recordings on this device
  ///
  /// In en, this message translates to:
  /// **'Log out anyway'**
  String get profile_leaveAnyway;

  /// No description provided for @paraSalvar_mostRecent.
  ///
  /// In en, this message translates to:
  /// **'most recent'**
  String get paraSalvar_mostRecent;

  /// No description provided for @paraSalvar_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue recording'**
  String get paraSalvar_continue;

  /// No description provided for @paraSalvar_when.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String paraSalvar_when(String day, String time);

  /// No description provided for @paraSalvar_title.
  ///
  /// In en, this message translates to:
  /// **'To save'**
  String get paraSalvar_title;

  /// No description provided for @paraSalvar_sentence.
  ///
  /// In en, this message translates to:
  /// **'They stay on this device until you say who told them.'**
  String get paraSalvar_sentence;

  /// No description provided for @paraSalvar_sentenceWeb.
  ///
  /// In en, this message translates to:
  /// **'They stay in this browser until you say who told them.'**
  String get paraSalvar_sentenceWeb;

  /// No description provided for @paraSalvar_discardAllTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard the recording?} other{Discard the {count} recordings?}}'**
  String paraSalvar_discardAllTitle(int count);

  /// No description provided for @paraSalvar_cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get paraSalvar_cannotUndo;

  /// No description provided for @paraSalvar_discarded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recording discarded} other{{count} recordings discarded}}'**
  String paraSalvar_discarded(int count);

  /// No description provided for @recording_aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get recording_aboutTitle;

  /// No description provided for @recording_fileDetails.
  ///
  /// In en, this message translates to:
  /// **'File details'**
  String get recording_fileDetails;

  /// No description provided for @recording_recordedOn.
  ///
  /// In en, this message translates to:
  /// **'Recorded on'**
  String get recording_recordedOn;

  /// No description provided for @recording_part.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get recording_part;

  /// No description provided for @recording_partOfCount.
  ///
  /// In en, this message translates to:
  /// **'{index} of {count}'**
  String recording_partOfCount(int index, int count);

  /// No description provided for @recording_splitOrigin.
  ///
  /// In en, this message translates to:
  /// **'Split from'**
  String get recording_splitOrigin;

  /// No description provided for @recording_alsoClassifiedAsLine.
  ///
  /// In en, this message translates to:
  /// **'Also classified as {classification}'**
  String recording_alsoClassifiedAsLine(String classification);

  /// No description provided for @recording_secondClassification.
  ///
  /// In en, this message translates to:
  /// **'Another classification'**
  String get recording_secondClassification;

  /// No description provided for @recording_secondChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get recording_secondChange;

  /// No description provided for @recording_secondBesides.
  ///
  /// In en, this message translates to:
  /// **'{title}. Besides {classification}.'**
  String recording_secondBesides(String title, String classification);

  /// No description provided for @recording_secondSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get recording_secondSubcategory;

  /// No description provided for @recording_spaceKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Space bar: play or pause'**
  String get recording_spaceKeyHint;

  /// No description provided for @recording_needsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get recording_needsTitle;

  /// No description provided for @recording_needNameTaken.
  ///
  /// In en, this message translates to:
  /// **'A recording with this name already exists.'**
  String get recording_needNameTaken;

  /// No description provided for @recording_needDescriptionShort.
  ///
  /// In en, this message translates to:
  /// **'Write a little more in the description to send it.'**
  String get recording_needDescriptionShort;

  /// No description provided for @recording_needSendStopped.
  ///
  /// In en, this message translates to:
  /// **'Sending stopped after several tries.'**
  String get recording_needSendStopped;

  /// No description provided for @recording_needAudioRefused.
  ///
  /// In en, this message translates to:
  /// **'The project did not accept the audio.'**
  String get recording_needAudioRefused;

  /// No description provided for @recording_needEditedAudioRefused.
  ///
  /// In en, this message translates to:
  /// **'The project did not accept the edited audio. The previous one stays in the project.'**
  String get recording_needEditedAudioRefused;

  /// No description provided for @recording_needAudioGone.
  ///
  /// In en, this message translates to:
  /// **'The audio of this recording is no longer on this device.'**
  String get recording_needAudioGone;

  /// No description provided for @recording_needSecondaryEqual.
  ///
  /// In en, this message translates to:
  /// **'The other classification is the same as the main one.'**
  String get recording_needSecondaryEqual;

  /// No description provided for @recording_needDetailsNotSent.
  ///
  /// In en, this message translates to:
  /// **'The change to the details was not sent.'**
  String get recording_needDetailsNotSent;

  /// No description provided for @recording_needRename.
  ///
  /// In en, this message translates to:
  /// **'Change the name'**
  String get recording_needRename;

  /// No description provided for @recording_needWriteDescription.
  ///
  /// In en, this message translates to:
  /// **'Write description'**
  String get recording_needWriteDescription;

  /// No description provided for @recording_needRemoveSecondary.
  ///
  /// In en, this message translates to:
  /// **'Remove the other'**
  String get recording_needRemoveSecondary;

  /// No description provided for @recording_needEditAgain.
  ///
  /// In en, this message translates to:
  /// **'Edit again'**
  String get recording_needEditAgain;

  /// No description provided for @recording_fichaIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Details incomplete'**
  String get recording_fichaIncomplete;

  /// No description provided for @recording_fichaSign.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get recording_fichaSign;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'ko',
    'pt',
    'sw',
    'tpi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'sw':
      return AppLocalizationsSw();
    case 'tpi':
      return AppLocalizationsTpi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
