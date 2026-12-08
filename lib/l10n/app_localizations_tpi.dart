// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tok Pisin (`tpi`).
class AppLocalizationsTpi extends AppLocalizations {
  AppLocalizationsTpi([String locale = 'tpi']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Haus';

  @override
  String get nav_record => 'Rekodim';

  @override
  String get nav_recordings => 'Ol Rekoding';

  @override
  String get nav_projects => 'Ol Projek';

  @override
  String get nav_profile => 'Profail';

  @override
  String get common_cancel => 'Lusim';

  @override
  String get common_resume => 'Statim gen';

  @override
  String get common_undo => 'Rausim bek';

  @override
  String get common_undoFailed => 'I no inap bekim.';

  @override
  String get common_undoKept =>
      'Rekoding i kam bek. Em i stap long «Long seivim».';

  @override
  String get common_back => 'Go bek';

  @override
  String get common_discard => 'Rausim';

  @override
  String get common_save => 'Sevim';

  @override
  String get common_delete => 'Rausim';

  @override
  String get common_remove => 'Rausim';

  @override
  String get common_continue => 'Go het';

  @override
  String get common_next => 'Neks';

  @override
  String get common_retry => 'Traim gen';

  @override
  String get projectHours_noInternetDescription =>
      'Ol aua bai kamap taim intanet i kam bek.';

  @override
  String get projectHours_loadFailed => 'I no inap lodim ol aua.';

  @override
  String get projectHours_title => 'Aua long olgeta liklik grup';

  @override
  String get projectHours_lead =>
      'Hamas i go pinis long rekodim long olgeta kain stori.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekod',
      one: '1 rekod',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'I no gat rekod yet';

  @override
  String get common_move => 'Muvim';

  @override
  String get common_invite => 'Singautim';

  @override
  String get common_download => 'Kisim i kam daun';

  @override
  String get common_clear => 'Klinim';

  @override
  String get common_untitled => 'I no gat nem';

  @override
  String get common_loading => 'Lodim';

  @override
  String get common_updating => 'Apdetim';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Lukautim ol vois. Serim ol stori.';

  @override
  String get auth_welcomeBack => 'Welkam bek';

  @override
  String get auth_signInSubtitle => 'Sainim in bilong kisim moa stori.';

  @override
  String get auth_failCredentialsTitle => 'Imel o paswod i no stret.';

  @override
  String get auth_failCredentialsBody => 'Plis traim gen.';

  @override
  String get auth_failNetworkTitle => 'No inap painim seva.';

  @override
  String get auth_failNetworkBody =>
      'Plis sekim intanet koneksen bilong yu na traim gen.';

  @override
  String get auth_failTimeoutTitle => 'Rikwes i bin taim aut.';

  @override
  String get auth_failTimeoutBody =>
      'Plis sekim koneksen bilong yu na traim gen.';

  @override
  String get auth_failOtherTitle => 'Samting i go rong.';

  @override
  String get auth_failOtherBody => 'Plis traim gen bihain.';

  @override
  String get auth_failSignupTitle => 'Mipela i no inap mekim akaun bilong yu.';

  @override
  String get auth_failSignupBody => 'Lukim gen ol save bilong yu na traim gen.';

  @override
  String get auth_failAccountExistsTitle =>
      'Wanpela akaun i gat pinis long dispela imel.';

  @override
  String get auth_signUpSubtitle => 'Joinim ol man i bungim stori.';

  @override
  String get auth_backToSignIn => 'Go bek long sain in';

  @override
  String get auth_emailLabel => 'Imel';

  @override
  String get auth_emailHint => 'yu@imel.com';

  @override
  String get auth_emailRequired => 'Plis putim imel bilong yu.';

  @override
  String get auth_emailInvalid => 'Plis putim wanpela stretpela imel.';

  @override
  String get auth_passwordLabel => 'Paswod';

  @override
  String get auth_passwordHint => '8-pela leta o moa';

  @override
  String get auth_passwordRequired => 'Plis putim paswod bilong yu.';

  @override
  String get auth_passwordTooShort => '8-pela leta o moa.';

  @override
  String get auth_showPassword => 'Soim';

  @override
  String get auth_hidePassword => 'Haitim';

  @override
  String get auth_showPasswordLabel => 'Soim paswod';

  @override
  String get auth_hidePasswordLabel => 'Haitim paswod';

  @override
  String get auth_nameLabel => 'Nem';

  @override
  String get auth_nameHint => 'Nem bilong yu';

  @override
  String get auth_nameRequired => 'Plis putim nem bilong yu.';

  @override
  String get auth_signIn => 'Sain In';

  @override
  String get auth_signingIn => 'Sain in nau…';

  @override
  String get auth_createAccount => 'Mekim akaun';

  @override
  String get auth_creatingAccount => 'Mekim akaun nau…';

  @override
  String get auth_haveAccountSignIn => 'Yu gat akaun pinis? Go insait';

  @override
  String get auth_forgotPassword => 'Mi lusim paswod';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Bai mipela salim wanpela link long imel bilong yu.';

  @override
  String get auth_sendResetLink => 'Salim link';

  @override
  String get auth_sending => 'I salim…';

  @override
  String get auth_saving => 'I seivim…';

  @override
  String get auth_checkYourEmail => 'Lukim imel bilong yu';

  @override
  String auth_resetEmailSent(String email) {
    return 'Mipela salim wanpela link long $email.';
  }

  @override
  String get auth_resendEmail => 'Salim Gen';

  @override
  String get auth_newPassword => 'Nupela paswod';

  @override
  String get auth_resetPasswordSubtitle =>
      'Makim paswod bai yu usim long go insait.';

  @override
  String get auth_resetPasswordButton => 'Seivim paswod';

  @override
  String get auth_resetSuccess => 'Nau yu ken sain in wantaim nupela paswod.';

  @override
  String get auth_passwordChanged => 'Paswod i senis pinis';

  @override
  String get auth_invalidResetLink => 'Dispela link i no gat wok moa';

  @override
  String get auth_invalidResetLinkMessage =>
      'Taim bilong en i pinis o ol i yusim pinis.';

  @override
  String get auth_requestNewLink => 'Askim narapela link';

  @override
  String get auth_deadLinkSign => 'I no kamap';

  @override
  String get home_switchProject => 'Senisim projek';

  @override
  String home_switchProjectNamed(String name) {
    return 'Projek $name. Senisim projek';
  }

  @override
  String profile_openFor(String name) {
    return 'Profail bilong $name';
  }

  @override
  String get home_genres => 'Ol Kain';

  @override
  String get home_latestRecordings => 'Ol nupela rekoding';

  @override
  String get home_seeAll => 'Lukim olgeta';

  @override
  String get home_tableRecording => 'Rekoding';

  @override
  String get home_tableWhen => 'Wanem taim';

  @override
  String get home_tableState => 'Stetas';

  @override
  String get home_inviteAsMember => 'Invitesen long kam memba';

  @override
  String get home_inviteAsManager => 'Invitesen long kam maneja';

  @override
  String get home_needsDoing => 'Wok i stap';

  @override
  String get home_toSave => 'long sevim';

  @override
  String get home_notSent => 'i no salim';

  @override
  String get home_notFinished => 'i no pinis long salim';

  @override
  String get home_resolve => 'Stretim';

  @override
  String get home_incomplete => 'fom i no pinis';

  @override
  String get home_complete => 'Pinisim';

  @override
  String get home_offline =>
      'No gat intanet. Samting yu rekodim i stap long hia.';

  @override
  String home_waitingInternet(int count) {
    return '$count i wet long intanet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count i wet long Wi-Fi';
  }

  @override
  String get home_loadFailed => 'I no inap lodim projek.';

  @override
  String get home_noProject => 'Yu no stap long wanpela projek yet';

  @override
  String get home_noProjectAskInvite =>
      'Askim husat i lukautim projek long singautim yu.';

  @override
  String get home_noProjectAcceptInvite => 'Orait long singaut bilong stat.';

  @override
  String get home_noProjectCreateOrAsk =>
      'Mekim wanpela projek o askim long singaut.';

  @override
  String get nav_recordOffNoProject =>
      'Rekod, i of: yu no stap long wanpela projek yet';

  @override
  String nav_recordingBand(String time) {
    return 'I rekod · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours aua, ',
      zero: '',
    );
    return 'I rekod, $_temp0$minutes minit na $seconds sekon. Go bek long rekoding';
  }

  @override
  String get nav_recordingDiscSpoken => 'I rekod. Go bek long rekoding';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aua',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minit',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours na $minutes';
  }

  @override
  String get home_noGenres => 'Dispela projek i no gat kain yet.';

  @override
  String get stats_recordings => 'ol rekoding';

  @override
  String get stats_recorded => 'rekodim pinis';

  @override
  String get stats_members => 'ol memba';

  @override
  String get project_switchTitle => 'Senisim Projek';

  @override
  String get project_viewProject => 'Lukim projek';

  @override
  String get project_viewProjectHint => 'Ol stori man, tim na namba';

  @override
  String get project_projects => 'Ol Projek';

  @override
  String get project_subtitle => 'Lukautim ol koleksen bilong yu';

  @override
  String get project_noProjectsTitle => 'I no gat projek yet';

  @override
  String get project_noProjectsSubtitle =>
      'Wokim fes projek bilong yu bilong stat bungim ol stori.';

  @override
  String get project_newProject => 'Nupela Projek';

  @override
  String get project_projectNameRequired => 'Raitim nem bilong projek.';

  @override
  String get project_description => 'Tok piksa';

  @override
  String get project_descriptionHint => 'Projek ia i toktok long wanem samting';

  @override
  String get project_language => 'Tokples';

  @override
  String get project_selectLanguage => 'Makim tokples';

  @override
  String get project_createProject => 'Wokim Projek';

  @override
  String get project_languageRequired => 'Makim tokples bilong projek.';

  @override
  String get project_created => 'Projek i kamap';

  @override
  String get project_selectLanguageTitle => 'Tokples';

  @override
  String get project_addLanguageTitle => 'Nupela tokples';

  @override
  String get project_addLanguageSubtitle =>
      'Yu no painim tokples? Raitim nem na kod.';

  @override
  String get project_languageName => 'Nem';

  @override
  String get project_languageNameRequired => 'Raitim nem bilong tokples.';

  @override
  String get project_languageCode => 'Kod';

  @override
  String get project_languageCodeHint => 'Olsem: kos';

  @override
  String get project_languageCodeHelp => '1 inap 3 leta.';

  @override
  String get project_languageCodeRequired => 'Raitim kod.';

  @override
  String get project_languageCodeTooLong => 'Kod i gat 1 inap 3 leta.';

  @override
  String get project_addLanguage => 'Putim';

  @override
  String get project_noLanguagesFound =>
      'I no gat tokples wantaim dispela nem.';

  @override
  String get project_addNewLanguage => 'Putim narapela tokples';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Putim «$query»';
  }

  @override
  String get project_searchLanguages => 'Painim tokples';

  @override
  String get projectSettings_updated => 'Projek i apdet pinis';

  @override
  String get projectSettings_edit => 'Editim';

  @override
  String get projectSettings_editTitle => 'Editim projek';

  @override
  String get projectSettings_saveFailed => 'I no inap sevim. Traim gen.';

  @override
  String get projectSettings_team => 'Tim';

  @override
  String get projectSettings_takeOutTitle => 'Rausim long tim?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name bai i no lukim projek moa.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name i lusim tim pinis';
  }

  @override
  String get projectSettings_takeOutFailed => 'I no inap rausim. Traim gen.';

  @override
  String get projectSettings_teamEmpty => 'I no gat man yet long tim.';

  @override
  String get projectSettings_teamOffline =>
      'Nogat intanet. Tim bai kamap taim yu konek.';

  @override
  String get projectSettings_teamLoadFailed => 'I no inap lodim tim.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (yu)';
  }

  @override
  String get projectSettings_takeOut => 'Rausim';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Rausim $name long tim';
  }

  @override
  String get projectSettings_inviteSent => 'Invitesen i salim pinis';

  @override
  String get recording_selectGenre => 'Makim Kain';

  @override
  String get recording_selectRegisterSubtitle => 'Makim pasin bilong toktok';

  @override
  String get recording_recordingStepSubtitle => 'Rekodim stori bilong yu';

  @override
  String get recording_reviewStep => 'Lukim Rekoding';

  @override
  String get recording_reviewStepSubtitle => 'Harim na sevim';

  @override
  String get recording_noSubcategories => 'I no gat sabkategori i stap';

  @override
  String get recording_titleHint => 'Nem bilong rekoding';

  @override
  String get recording_descriptionHint => 'Raitim stori bilong dispela rekod';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Raitim stori bilong dispela rekod, i mas gat $count leta o moa';
  }

  @override
  String get recording_titleRequired => 'Nem i no inap stap emti';

  @override
  String get recording_title => 'Nem';

  @override
  String get recording_description => 'Stori';

  @override
  String get recording_editDetails => 'Senisim ol detail';

  @override
  String get recording_editAudio => 'Senisim audio';

  @override
  String get recording_name => 'Nem';

  @override
  String recording_narratorChange(String name) {
    return 'Stori man: $name. Senisim';
  }

  @override
  String get recording_descriptionPlaceholder =>
      'Dispela rekod i toktok long wanem';

  @override
  String get recording_nameTaken =>
      'Wanpela rekod i gat dispela nem pinis. Makim narapela nem.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Raitim liklik moa bilong salim.';

  @override
  String get recording_detailsSaved => 'Ol toksave i stap seif pinis';

  @override
  String get recording_saveRecording => 'Sevim Rekoding';

  @override
  String get recording_discard => 'Tromoi';

  @override
  String get recording_discardTitle => 'Tromoi Rekoding?';

  @override
  String get recording_discardMessage => 'Dispela rekoding bai lus olgeta.';

  @override
  String get recording_saved => 'Rekoding i sev pinis';

  @override
  String get saveForm_whoTold => 'Husat i stori?';

  @override
  String get saveForm_discard => 'Rausim rekoding';

  @override
  String get saveForm_discarded => 'Rekoding i go pinis';

  @override
  String get recording_newPartDiscarded => 'Nupela hap i rausim pinis';

  @override
  String get saveForm_later => 'Bihain';

  @override
  String get saveForm_laterSpoken =>
      'Bihain. Rekoding i stap long «long sevim»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'liklik $count leta';
  }

  @override
  String get saveForm_theRecording => 'Rekoding';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Rekodim $when';
  }

  @override
  String get saveForm_saveAndSend => 'Sevim na salim';

  @override
  String get saveForm_sendsToProject =>
      'Taim yu sevim, em i go stret long projek.';

  @override
  String get saveForm_closeTabHint =>
      'Sapos yu pasim tab, yu ken go het bihain long Ol Rekoding.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'Salim i stop long $percent%. Odio i stap long dispela brausa.';
  }

  @override
  String get saveForm_sendDiscarded => 'Salim i go pinis';

  @override
  String get saveForm_savedAndSent => 'Rekoding i sev na i go pinis';

  @override
  String get saveForm_titleTaken =>
      'I gat rekoding wantaim dispela nem pinis. Makim narapela.';

  @override
  String get saveForm_genre => 'Kain';

  @override
  String get saveForm_speech => 'Tok i bin olsem wanem';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Sabkategori bilong $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Sapos klasifikesen i no pinis, rekoding bai stap long «I no pinis» inap yu pinisim.';

  @override
  String get saveForm_titleOptional => 'Nem (sapos yu laik)';

  @override
  String get saveForm_laterWebSpoken =>
      'Bihain. Rekoding i stap long «long sevim», long dispela brausa';

  @override
  String get saveForm_other => 'Narapela';

  @override
  String get saveForm_otherPerson => 'Makim narapela man';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Step $step long $total';
  }

  @override
  String get saveForm_recordedNow => 'yu rekodim nau tasol';

  @override
  String saveForm_keptWhen(String when) {
    return 'yu holim $when';
  }

  @override
  String get saveForm_whatAbout => 'Em i toktok long wanem?';

  @override
  String get saveForm_whatAboutRecording => 'Rekod i toktok long wanem?';

  @override
  String get saveForm_aboutExample =>
      'Olsem: Seu Joaquim i tingim taim ples i muv.';

  @override
  String get recording_fichaComplete => 'Ol samting i pulap pinis';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Dispela tasol i stap yet long pinisim.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'Em i wanem kain?';

  @override
  String saveForm_whatKind(String genre) {
    return 'Em i wanem kain $genre?';
  }

  @override
  String get saveForm_howWasSpeech => 'Toktok i bin olsem wanem?';

  @override
  String get saveForm_saved => 'Sevim pinis';

  @override
  String get saveForm_laterSavedSpoken =>
      'Bihain. Rekoding i sevim pinis na i wet long «I no pinis»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Liklik $count leta.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count leta i stap yet',
      one: '1 leta i stap yet',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Wok long aplotim rekoding…';

  @override
  String recording_uploadFailed(String error) {
    return 'Aplot i bagarap: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Stopim';

  @override
  String get recording_notFound => 'Rekoding i no stap';

  @override
  String get recording_gone => 'Dispela rekoding i no stap hia moa.';

  @override
  String get recording_seeRecordings => 'Lukim ol rekoding';

  @override
  String get recording_splitRecording => 'Stretim Rekoding';

  @override
  String get recording_moveCategory => 'Muvim Kategori';

  @override
  String get recording_downloadAudio => 'Kisim Audio i Kam Daun';

  @override
  String get recording_downloadAudioMessage =>
      'Audio fail i no stap long dispela divais. Yu laik kisim i kam daun bilong katim?';

  @override
  String get recording_downloadBeforeCutTitle => 'Daunlodim pastaim long katim';

  @override
  String get recording_notOnThisDevice =>
      'Dispela rekoding i no stap long dispela divais.';

  @override
  String get common_notNow => 'Nogat nau';

  @override
  String get recording_audioNotAvailable => 'Audio fail i no stap';

  @override
  String get recording_deleteTitle => 'Rausim Rekoding';

  @override
  String get recording_deleteMessage =>
      'Dispela bai rausim dispela rekoding olgeta long divais bilong yu. Sapos em i go antap pinis, em bai lus long seva tu. Dispela aksen i no inap senisim bek.';

  @override
  String get recording_deleteNoPermission =>
      'Yu no gat pemisin bilong rausim dispela rekoding';

  @override
  String get recording_deleteFailed => 'No inap rausim rekoding';

  @override
  String get recording_deleteEverywhereTitle => 'Rausim long olgeta hap?';

  @override
  String get recording_deleteEverywhereMessage => 'Yu no inap senisim bek.';

  @override
  String get recording_deleted => 'Rekoding i raus pinis';

  @override
  String get recording_deleteFailedLocal =>
      'No inap rausim long seva. Rausim long lokal.';

  @override
  String get recording_cleaningStatusFailed =>
      'No inap apdet klining stetas long seva';

  @override
  String get recording_savedOnDeviceOnly =>
      'I stap long dispela masin — seva i no kisim dispela senis yet. Em bai go em yet taim koneksen i kam bek.';

  @override
  String get recording_updateNoPermission =>
      'Yu no gat pemisin bilong apdet dispela rekoding';

  @override
  String get recording_moveNoPermission =>
      'Yu no gat pemisin bilong muvim dispela rekoding';

  @override
  String get recording_movedSuccess => 'Rekoding i muv pinis';

  @override
  String get recording_updateFailed => 'No inap apdet long seva';

  @override
  String get recording_exportAudio => 'Eksport sat';

  @override
  String get recording_exportShareFailed => 'I no inap serim sat fail';

  @override
  String get recording_replaceAudio => 'Senisim sat';

  @override
  String get recording_menuDownloadAudio => 'Daunlodim sat';

  @override
  String get recording_menuReplaceAudio => 'Senisim sat';

  @override
  String get recording_menuMarkCleaning => 'Makim long klinim';

  @override
  String get recording_menuUnmarkCleaning => 'Rausim mak bilong klinim';

  @override
  String get recording_downloadingAudio => 'Daunlodim sat nau';

  @override
  String get recording_downloadAudioFailed =>
      'I no inap daunim audio. Traim gen.';

  @override
  String get recording_downloadNeedsInternet =>
      'Yu mas gat intanet long daunlodim sat.';

  @override
  String get recording_markedForCleaning => 'Makim pinis long klinim';

  @override
  String get recording_replaceTitle => 'Senisim sat?';

  @override
  String get recording_replaceMessage =>
      'Sat yumi gat nau bai i go long 24-aua rabis na senisim long fail yu makim. Tasol sat fail wantaim wanpela kain fomet olsem asua i ken yusim.';

  @override
  String get recording_replaceReuploadNotice =>
      'Dispela rekoding i aplot pinis. Nupela fail bai kisim ples long seva.';

  @override
  String get recording_replaceConfirm => 'Senisim';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Makim wanpela fail $format, wankain olsem namba wan.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'I no inap ritim sat fail yu makim';

  @override
  String get recording_replaceSuccess => 'Sat i senis pinis';

  @override
  String get recording_replaceForGoodTitle => 'Senisim sat?';

  @override
  String get recording_replaceForGoodMessage =>
      'Sat bilong projek bai senis long fail yu makim. Yu no inap senisim bek.';

  @override
  String get recording_replaceForGoodConfirm => 'Senisim';

  @override
  String get recording_replaceFailed => 'I no inap senisim sat';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Yu no ken senisim sat long web app';

  @override
  String get recordings_title => 'Ol Rekoding';

  @override
  String get recordings_searchHint => 'Painim';

  @override
  String get recordings_importAudio => 'Importim audio';

  @override
  String get recordings_filterIdle =>
      'Skelim long kain, man bilong stori o man i rekodim';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skelim, $count filta i op',
      one: 'Skelim, 1 filta i op',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Makim wanpela projek';

  @override
  String get recordings_selectProjectSubtitle =>
      'Makim wanpela projek bilong lukim ol rekoding';

  @override
  String get recordings_chooseProject => 'Makim projek';

  @override
  String get recordings_noRecordings => 'I no gat rekoding yet';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Presim maikorofon bilong rekodim fes stori bilong yu, o importim wanpela audio fail.';

  @override
  String get recordings_import => 'Importim';

  @override
  String get recordings_emptyProjectTitle =>
      'I no gat rekoding long dispela projek yet.';

  @override
  String get recordings_emptyProjectHint =>
      'Rekodim o pulim wanpela audio i kam long dispela skrin.';

  @override
  String get recordings_offlineFilterTitle => 'I no stap taim yu no gat net';

  @override
  String get recordings_offlineFilterDescription =>
      'Sever i save makim wanem ol rekoding i sot yet long ol tok. Konektim gen bilong lukim ol, o rausim filta bilong lukim olgeta samting i stap long dispela masin.';

  @override
  String get recordings_filterErrorTitle => 'I no inap sekim nau';

  @override
  String get recordings_filterErrorDescription =>
      'Sever i no bekim, olsem na mipela i no inap tokim yu wanem ol rekoding i sot yet long ol tok. Traim gen, o rausim filta bilong lukim olgeta samting i stap long dispela masin.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding',
      one: '1 rekoding',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'Long fon';

  @override
  String get sendState_sending => 'I salim nau';

  @override
  String get sendState_sent => 'Salim pinis';

  @override
  String get sendState_missingDetails => 'Sampela save i no stap';

  @override
  String get sendState_paused => 'I stap';

  @override
  String get sendState_pausedWhileRecording => 'I stap taim yu rekodim';

  @override
  String get common_moreActions => 'Moa samting';

  @override
  String get recordings_noStoryteller => 'I no gat stori man';

  @override
  String get when_now => 'nau';

  @override
  String when_minutesAgo(int count) {
    return '$count minit i go pinis';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count aua i go pinis';
  }

  @override
  String get when_today => 'tude';

  @override
  String get when_yesterday => 'asde';

  @override
  String get sendState_needsYou => 'Yu mas mekim';

  @override
  String sendState_sendingPercent(int percent) {
    return 'I salim nau $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Yu no inap salim dispela rekod inap yu putim wanpela longpela stori.';

  @override
  String get recording_uploadExhaustedMessage =>
      'Salim i stop bihain long planti traim. Yu inap traim gen.';

  @override
  String get recording_uploadStoppedNoNetwork => 'I no gat intanet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'Projek i no larim yu salim.';

  @override
  String get recording_fileMissingMessage =>
      'Odio fail bilong dispela rekod i no stap moa long dispela masin, olsem na yu no inap salim.';

  @override
  String get recording_duplicateTitleTitle => 'Nem i stap pinis';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Wanpela odio wantaim nem \"$title\" i stap pinis long dispela projek. Makim narapela nem.';
  }

  @override
  String get recordings_retryFailedUploads => 'Traim salim gen';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i go bek long lain bilong salim',
      one: '1 rekoding i go bek long lain bilong salim',
      zero: 'I nogat samting bilong traim gen',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'I no inap putim ol samting bek long lain bilong salim';

  @override
  String get trim_title => 'Stretim Rekoding';

  @override
  String get trim_notFound => 'Rekoding i no stap';

  @override
  String get trim_opening => 'Opim odio';

  @override
  String get trim_openFailed =>
      'Mipela no inap opim odio bilong dispela rekoding.';

  @override
  String get trim_leaveQuestion => 'Lusim na no ken sevim?';

  @override
  String get trim_leaveBody => 'Katim yu bin mekim bai lus.';

  @override
  String get trim_leaveAction => 'Lusim na no ken sevim';

  @override
  String get trim_saving => 'Sevim i go';

  @override
  String get trim_savingCut => 'Sevim katim i go';

  @override
  String get trim_audioUrlNotAvailable =>
      'Odio bilong dispela rekoding i no redi yet.';

  @override
  String get trim_localNotAvailable =>
      'Lokal audio fail i no stap. Kisim rekoding i kam daun pastaim.';

  @override
  String get trim_atLeastOneSegment =>
      'Wanpela hap bilong rekoding i mas stap.';

  @override
  String get trim_segments => 'Ol Segment';

  @override
  String get trim_restoreAll => 'Stretim bek olgeta';

  @override
  String get trim_instructions =>
      'Presim long wevfom antap bilong putim\nol maka bilong brukim dispela rekoding';

  @override
  String get trim_splitting => 'Brukim i go long hap';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sevim $count segment',
      one: 'Sevim 1 segment',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Putim ol brukim pastaim';

  @override
  String get trim_applyBoost => 'Putim volium';

  @override
  String get trim_boostApplied => 'Volium i senis pinis';

  @override
  String trim_savedSegments(int kept, int removed) {
    return 'Sevim $kept segment, rausim $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Brukim i go long $count rekoding';
  }

  @override
  String get trim_saveChoiceBody =>
      'Long \"Seivim olsem nupela rekoding\" tasol, orijinel rekoding i stap yet.';

  @override
  String get trim_keepSegmentsSeparate => 'Holim ol hap i stap wan wan';

  @override
  String get trim_saveAsNewRecording => 'Seivim olsem nupela rekoding';

  @override
  String get trim_removeStretch => 'Rausim hap';

  @override
  String get trim_savedAsNewRecording => 'Seivim pinis olsem nupela rekoding';

  @override
  String get trim_cutSaved => 'Kat i seiv pinis';

  @override
  String get trim_volumeAdjusted => 'Volium i stret pinis';

  @override
  String get trim_saveCutTitle => 'Seivim kat';

  @override
  String get trim_saveOver => 'Seivim antap';

  @override
  String get trim_saveOverMeta => 'Hap i stap yet tasol i stap.';

  @override
  String get trim_saveAsNew => 'Seivim olsem nupela';

  @override
  String get trim_saveAsNewMeta => 'Orijinal i stap olsem bipo.';

  @override
  String get trim_stretchRemoved => 'Hap i raus pinis';

  @override
  String get trim_saveConfirmTitle => 'Sevim senis?';

  @override
  String get trim_copyFromPrevious => 'Kopim long paslain';

  @override
  String get trim_volume => 'Volium';

  @override
  String get trim_volumeQuieter => 'Daun liklik';

  @override
  String get trim_volumeNormal => 'Nomol';

  @override
  String get trim_volumeLouder => 'Antap liklik';

  @override
  String get trim_cutTitle => 'Katim';

  @override
  String get trim_listen => 'Harim';

  @override
  String get trim_lookCloser => 'Lukim klostu';

  @override
  String get trim_lookCloserGroup => 'Lukim wev klostu';

  @override
  String trim_cutStart(String time) {
    return 'Stat $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'I stap $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'I stap $kept long $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Pinis $time';
  }

  @override
  String get trim_cutEndsHint =>
      'Pulim ol raun samting long rausim stat o pinis.';

  @override
  String get trim_cutStartDisc => 'Stat: pulim long rausim stat';

  @override
  String get trim_cutEndDisc => 'Pinis: pulim long rausim pinis';

  @override
  String get trim_takeOutStretch => 'Rausim wanpela hap';

  @override
  String get trim_divideIntoParts => 'Brukim long ol hap';

  @override
  String trim_stretchStarts(String time) {
    return 'I stat $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Hap i longpela $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'I pinis $time';
  }

  @override
  String get trim_markStretchHint =>
      'Pulim tupela raun samting long makim hap i go.';

  @override
  String get trim_takeOut => 'Rausim hap';

  @override
  String trim_takenOut(String start, String end) {
    return 'Rausim $start i go $end';
  }

  @override
  String get trim_takeOutAnother => 'Rausim narapela hap';

  @override
  String get trim_stretchTakenHere => 'Long hia wanpela hap i go pinis';

  @override
  String trim_divisionAt(String time) {
    return 'Brukim long $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Hap $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Hap $n · rausim pinis';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Brukim long $time. Pulim bai yu senisim ples';
  }

  @override
  String get trim_divideTitle => 'Bai yu brukim we?';

  @override
  String trim_divideHere(String time) {
    return 'Brukim hia · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Klikim wev bilong harim stat long dispela hap. Pulim wanpela mak bai yu senisim ples.';

  @override
  String trim_divideAtTime(String time) {
    return 'Brukim long $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions bruk',
      one: '1 bruk',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts hap',
      one: '1 hap',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'I no gat bruk';

  @override
  String get trim_undoLastDivision => 'Rausim las bruk';

  @override
  String get trim_partsTitle => 'Ol hap';

  @override
  String get trim_partsBack => 'Go bek long ol bruk';

  @override
  String get trim_partsLead =>
      'Olgeta hap i kamap wanpela rekoding. Presim wanpela long harim o senisim.';

  @override
  String get trim_partSameAsRecording => 'Wankain olsem rekoding';

  @override
  String get trim_backToParts => 'Go bek long ol hap';

  @override
  String trim_sameAsPart(int n) {
    return 'Wankain olsem hap $n';
  }

  @override
  String get trim_applyToAllParts => 'Putim long olgeta hap';

  @override
  String get trim_partDone => 'Pinis';

  @override
  String get trim_partTakenOut => 'Rausim pinis: i no kamap rekoding';

  @override
  String get trim_partsHeading => 'Ol hap';

  @override
  String get trim_joinAll => 'Joinim olgeta gen';

  @override
  String get trim_partsHint =>
      'Klikim wanpela hap long givim narapela klasifikesen. Olgeta hap i kamap wanpela rekoding.';

  @override
  String trim_listenPart(int n) {
    return 'Harim hap $n';
  }

  @override
  String get trim_partTakeOut => 'Rausim';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Rausim hap $n';
  }

  @override
  String get trim_partTakeOutThis => 'Rausim dispela hap';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sekon',
      one: '1 sekon',
      zero: '0 sekon',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Narapela kain';

  @override
  String get trim_partOtherClassificationHint =>
      'Makim kain, liklik kain na pasin bilong toktok';

  @override
  String get trim_partOut => 'Rausim pinis';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sevim $count hap',
      one: 'Sevim 1 hap',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brukim i go long $count rekoding?',
      one: 'Brukim i go long 1 rekoding?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Orijinel rekoding i go na $count hap i stap, wanwan olsem rekoding. Yu no inap tanim bek.',
      one:
          'Orijinel rekoding i go na hap i stap olsem wanpela rekoding. Yu no inap tanim bek.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Orijinel rekoding i go na $count hap i stap, wanwan olsem rekoding.',
      one: 'Orijinel rekoding i go na hap i stap olsem wanpela rekoding.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Ol hap yu rausim i lus olgeta.',
      one: 'Hap yu rausim i lus olgeta.',
    );
    return '$_temp0 $_temp1 Yu no inap tanim bek.';
  }

  @override
  String get trim_divide => 'Brukim';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Brukim i go long $count rekoding',
      one: 'Brukim i go long 1 rekoding',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Stat bilong hap';

  @override
  String get trim_stretchEndDisc => 'Pinis bilong hap';

  @override
  String get trim_somethingMustRemain =>
      'Sampela hap bilong rekoding i mas stap.';

  @override
  String get trim_dividingDontClose => 'Brukim i go long hap, no ken pasim tab';

  @override
  String get trim_savingDontClose => 'Sevim i wok, no ken pasim tab';

  @override
  String get trim_stillRunning =>
      'I no pinis yet. Senis bai i kamap hia taim em i redi.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'Narapela klasifikesen bilong dispela rekoding i wankain olsem namba wan. Stretim pastaim long brukim.';

  @override
  String get common_fix => 'Stretim';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Orijinel i go, na $count hap i stap olsem rekoding. Yu no inap tanim bek.',
      one: 'Orijinel i go, na hap i stap olsem rekoding. Yu no inap tanim bek.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Orijinel i go, na $count hap i stap olsem rekoding.',
      one: 'Orijinel i go, na hap i stap olsem rekoding.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Hap $parts i go long rabis.',
    );
    return '$_temp0 $_temp1 Yu no inap tanim bek.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Sevim volium?';

  @override
  String get trim_saveVolumeBody =>
      'Rekoding i senis i go long nupela, wantaim volium i senis. Yu no inap tanim bek.';

  @override
  String get trim_volumeSaved => 'Volium i sev pinis';

  @override
  String get trim_notSaved => 'I no inap sevim.';

  @override
  String get common_see => 'Lukim';

  @override
  String trim_recordedOn(String date) {
    return 'i rekodim long $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Importim Audio';

  @override
  String get import_introTitle => 'Kisim ol audio long dispela masin';

  @override
  String get import_introNote => 'Yu inap pulim olgeta tok bihain.';

  @override
  String get import_chooseFiles => 'Makim ol fail';

  @override
  String get import_formatsLine =>
      'MP3, WAV, M4A o OGG · inap 2 GB long wanwan';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mi ritim $count audio…',
      one: 'Mi ritim 1 audio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Mi ritim ol audio';

  @override
  String get import_selectGenre => 'Makim Kain';

  @override
  String get import_selectSubcategory => 'Makim Sabkategori';

  @override
  String get import_selectRegister => 'Makim Rejista';

  @override
  String get import_confirmImport => 'Konfemim Import';

  @override
  String get import_analyzing => 'Lukluk gut long audio fail...';

  @override
  String get import_selectFile => 'Makim wanpela audio fail bilong importim';

  @override
  String get import_chooseFile => 'Makim Fail';

  @override
  String get import_accessFailed => 'No inap opim fail yu makim';

  @override
  String get import_unknownFile => 'Fail i no save';

  @override
  String get import_importAndSave => 'Importim na Sevim';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fail',
      one: '1 fail',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'fail i emti';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odio i kam insait',
      one: '1 odio i kam insait',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Drop ol audio fail bilong imotim';

  @override
  String get import_dropActive => 'Lusim na imotim';

  @override
  String get import_pickFailed => 'Mipela i no inap opim ol fail.';

  @override
  String import_writeFailed(String name) {
    return '$name i no go insait.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fail i no op: $names. Yusim MP3, WAV, M4A o OGG.',
      one: '1 fail i no op: $names. Yusim MP3, WAV, M4A o OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fail i no op: $names. Sevim ol gen olsem WAV nating o M4A.',
      one: '$names i no op. Sevim gen olsem WAV nating o M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fail i winim 2 GB: $names.',
      one: '1 fail i winim 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Statim gen aplotim i no pinis';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) i no pinis long aplotim. Em bai go het long ples em i bin stop.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) i no pinis long aplotim. Makim gen wankain fail bilong go het.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'Em narapela fail. Makim stret wankain fail yu bin aplotim.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'salim i bin pas long $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Makim wankain fail gen bilong go het.';
  }

  @override
  String get recording_pickFileAgain => 'Makim fail';

  @override
  String import_largeFileWarning(String size) {
    return 'Bikpela fail ($size). Larim dispela tab i op inap long aplotim i pinis.';
  }

  @override
  String get import_dropTitle => 'Pulim ol audio i kam hia';

  @override
  String get import_needsDescription =>
      'Olgeta audio i mas i gat stori bilong en pastaim long salim.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio long salim',
      one: '1 audio long salim',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Rausim $name long lis';
  }

  @override
  String get import_descriptionHint =>
      'Dispela audio i toktok long wanem, long 20 leta o moa';

  @override
  String get import_genreField => 'Kain na liklik kain';

  @override
  String get import_speechField => 'Tok i bin olsem wanem';

  @override
  String get import_toldByField => 'Husat i stori';

  @override
  String get import_chooseLater => 'Makim bihain';

  @override
  String get import_dropMore => 'Pulim moa audio i kam hia';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio',
      one: '1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'Olgeta audio i mas i gat stori bilong en. Sapos i no gat kain, liklik kain, tok i bin olsem wanem o husat i stori, audio i go antap na i stap long «I no pinis» inap yu pinisim. Taim yu presim «Salim», ol audio i go antap kwiktaim.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salim $count audio',
      one: 'Salim 1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Raitim dispela audio i toktok long wanem, long 20 leta o moa.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio i no gat stori bilong en.',
      one: '1 audio i no gat stori bilong en.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Pinis';

  @override
  String get import_withoutGenre =>
      'Sapos i no gat kain, audio i go insait olsem «I no makim kain yet».';

  @override
  String get import_sameForAll => 'Wankain kain na man i stori long olgeta';

  @override
  String get sendState_queued => 'I wet long lain';

  @override
  String get import_keepTabOpen => 'No ken pasim tab taim em i salim.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odio i go pinis',
      one: '1 odio i go pinis',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Lukim';

  @override
  String get sendState_notSent => 'I no go';

  @override
  String import_notSentName(String name) {
    return '$name i no go.';
  }

  @override
  String get moveCategory_title => 'Muvim Kategori';

  @override
  String get moveCategory_genre => 'Kain';

  @override
  String get moveCategory_subcategory => 'Sabkategori';

  @override
  String get moveCategory_selectSubcategory => 'Makim sabkategori';

  @override
  String get cleaning_needsCleaning => 'I Nidim Klining';

  @override
  String get cleaning_cleaning => 'Klinim...';

  @override
  String get cleaning_cleaned => 'Klin pinis';

  @override
  String get cleaning_cleanFailed => 'Klining i pundaun';

  @override
  String get sync_uploading => 'I go antap...';

  @override
  String sync_pending(int count) {
    return '$count i wet';
  }

  @override
  String get sync_waitingForWifi =>
      'Ol samting i wet long Wi-Fi. Rausim \"Salim long Wi-Fi tasol\" bilong salim wantaim mobail data.';

  @override
  String get profile_photoUpdated => 'Profail foto i apdet pinis';

  @override
  String get profile_editName => 'Senisim nem bilong yu';

  @override
  String get profile_nameHint => 'Nem bilong yu';

  @override
  String get profile_nameUpdated => 'Nem i apdet pinis';

  @override
  String get profile_uploadingPhoto => 'Salim piksa i go';

  @override
  String get profile_photoFailed => 'I no inap senisim piksa. Traim gen.';

  @override
  String profile_version(String version) {
    return 'Vesen $version';
  }

  @override
  String get profile_administration => 'Administresen';

  @override
  String get profile_adminDashboard => 'Admin Dasbot';

  @override
  String get profile_adminSubtitle => 'Ol projek na klining';

  @override
  String get profile_account => 'Akaun';

  @override
  String get profile_logOut => 'Lusim';

  @override
  String get profile_deleteAccount => 'Rausim akaun';

  @override
  String get profile_deleteAccountTitle => 'Rausim akaun bilong yu?';

  @override
  String get profile_deleteAccountFailed =>
      'I no inap rausim akaun. Traim gen.';

  @override
  String get profile_deleteAccountWarning =>
      'Dispela samting i stap oltaim na yu no inap senisim bek. Akaun bilong yu bai lus, tasol ol rekoding yu bin salim bai stap yet long ol projek bilong tok ples.';

  @override
  String profile_typeDelete(String word) {
    return 'Taitim $word bilong orait';
  }

  @override
  String get profile_clearCacheTitle => 'Mekim spes?';

  @override
  String get profile_clearCacheMessage =>
      'Dispela i rausim long masin ol rekoding i go pinis. Ol i no go yet bai i stap hia.';

  @override
  String get profile_cacheCleared => 'Spes i op pinis';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Spes i op pinis. $count rekoding i stap yet, long wanem ol i no go yet.',
      one: 'Spes i op pinis. 1 rekoding i stap yet, long wanem em i no go yet.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i stap yet, long wanem ol i no go yet.',
      one: '1 rekoding i stap yet, long wanem em i no go yet.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i no inap rausim. Dispela spes i no kamap fri.',
      one: '1 rekoding i no inap rausim. Dispela spes i no kamap fri.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Join long \"$name\" pinis';
  }

  @override
  String get profile_inviteDeclined => 'Invitesen i no orait';

  @override
  String get profile_language => 'Tokples';

  @override
  String profile_lastSync(String time) {
    return 'Las singk: $time';
  }

  @override
  String get profile_send => 'Salim';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count i wet long salim',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I salim $count rekod',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Olgeta i go pinis';

  @override
  String get profile_syncNow => 'Singkim Nau';

  @override
  String get profile_wifiOnly => 'Salim long Wi-Fi tasol';

  @override
  String get profile_autoRemove => 'Rausim long masin ol samting i go pinis';

  @override
  String get profile_clearCache => 'Mekim spes nau';

  @override
  String get profile_device => 'Masin';

  @override
  String get profile_deviceSpace => 'Spes long masin';

  @override
  String profile_freeSpace(String size) {
    return '$size i stap fri';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Ol rekoding i yusim $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Fri spes';

  @override
  String get profile_cannotMeasure => 'I no inap skelim nau';

  @override
  String get profile_freeUp => 'Mekim spes';

  @override
  String get profile_decline => 'No laik';

  @override
  String get profile_accept => 'Orait';

  @override
  String get admin_title => 'Administresen';

  @override
  String get admin_overview => 'Ova Viu';

  @override
  String get admin_projects => 'Ol Projek';

  @override
  String get admin_cleaning => 'Klining';

  @override
  String get admin_accessRequired => 'Bilong ol admin bilong platfom tasol.';

  @override
  String get admin_offline =>
      'Nogat internet. Ol namba bai kam bek taim internet i kam bek.';

  @override
  String get admin_statsNotLoaded =>
      'I no inap lodim ol namba. Pulim i go daun na traim gen.';

  @override
  String get admin_projectsNotLoaded =>
      'I no inap lodim ol projek. Pulim i go daun na traim gen.';

  @override
  String get admin_cleaningNotLoaded =>
      'I no inap lodim lain bilong klining. Pulim i go daun na traim gen.';

  @override
  String get admin_statsNotLoadedWeb => 'I no inap lodim ol namba.';

  @override
  String get admin_projectsNotLoadedWeb => 'I no inap lodim ol projek.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'I no inap lodim lain bilong klining.';

  @override
  String get admin_totalProjects => 'ol projek';

  @override
  String get admin_languages => 'ol tokples';

  @override
  String get admin_recordings => 'ol rekoding';

  @override
  String get admin_totalHours => 'rekodim olgeta';

  @override
  String get admin_activeUsers => 'ol aktiv manmeri';

  @override
  String get admin_projectName => 'Nem';

  @override
  String get admin_projectColumn => 'Projek';

  @override
  String get admin_projectLanguage => 'Tokples';

  @override
  String get admin_projectMembers => 'Ol Memba';

  @override
  String get admin_projectRecordings => 'Ol Rekoding';

  @override
  String get admin_projectDuration => 'Hamas longpela taim';

  @override
  String get admin_projectCreated => 'Wokim long';

  @override
  String get admin_noProjects => 'I no gat projek yet.';

  @override
  String get admin_unknownLanguage => 'Tokples i no save';

  @override
  String get admin_allProjects => 'Olgeta projek';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projek',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memba',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'i no gat rekoding';

  @override
  String get admin_descriptionOptional => 'Tok piksa (sapos yu laik)';

  @override
  String admin_cleanSelected(int count) {
    return 'Klinim Ol i Makim ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Rifresim klu bilong klining';

  @override
  String get admin_noCleaningRecordings =>
      'I no gat rekoding i makim bilong klining';

  @override
  String get admin_cleanOnComputer =>
      'Opim long kompyuta bilong klinim audio. Long hia yu lukim lain.';

  @override
  String get admin_inQueue => 'I stap long lain';

  @override
  String get admin_cleaningTitle => 'Nem';

  @override
  String get admin_cleaningDuration => 'Hamas longpela taim';

  @override
  String get admin_cleaningSize => 'Sais';

  @override
  String get admin_cleaningFormat => 'Fomet';

  @override
  String get admin_cleaningRecorded => 'Rekodim long';

  @override
  String get admin_clean => 'Klinim';

  @override
  String get admin_markAll => 'Makim olgeta';

  @override
  String admin_markRecording(String title) {
    return 'Makim $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Klinim $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count i wet long lain';
  }

  @override
  String admin_markedCount(int count) {
    return '$count i gat mak';
  }

  @override
  String get admin_cleaningTriggered => 'Klining i stat';

  @override
  String get admin_cleaningFailed => 'Klining i no inap stat';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'Ol narapela i no stat.',
      one: 'Narapela i no stat.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Klining i stat long $success bilong $total rekoding';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date long $time';
  }

  @override
  String get genre_narrative => 'Stori';

  @override
  String get genre_narrativeDesc =>
      'Ol stori, tok save, na ol pasin bilong tokim stori long maus';

  @override
  String get genre_poeticSong => 'Poem / Singsing';

  @override
  String get genre_poeticSongDesc =>
      'Ol singsing na poem bilong maus, olsem ol him, singsing sori, na tok piksa bilong save';

  @override
  String get genre_instructional => 'Skulim / Lo';

  @override
  String get genre_instructionalDesc =>
      'Ol lo, pasin bilong lotu, wei bilong mekim, na ol skulim';

  @override
  String get genre_oralDiscourse => 'Tok bilong Maus';

  @override
  String get genre_oralDiscourseDesc =>
      'Ol toktok, skulim, beten, na ol kain tok bilong maus';

  @override
  String get genre_narrativeShort => 'stori';

  @override
  String get genre_poeticSongShort => 'singsing';

  @override
  String get genre_instructionalShort => 'lo';

  @override
  String get genre_oralDiscourseShort => 'tok';

  @override
  String get sub_historicalNarrative => 'Stori bilong Bipo';

  @override
  String get sub_personalAccount => 'Stori bilong Mi Yet / Witnes';

  @override
  String get sub_parable => 'Tok Piksa / Stori bilong Skulim';

  @override
  String get sub_originStory => 'Stori bilong Stat / Kamapim';

  @override
  String get sub_legend => 'Stori bilong Bikman';

  @override
  String get sub_visionNarrative => 'Stori bilong Visen o Driman';

  @override
  String get sub_genealogy => 'Lain bilong Tumbuna';

  @override
  String get sub_eventReport => 'Ripot bilong Samting i Kamap';

  @override
  String get sub_hymn => 'Him / Singsing bilong Lotu';

  @override
  String get sub_lament => 'Singsing Sori';

  @override
  String get sub_funeralDirge => 'Singsing bilong Man i Dai';

  @override
  String get sub_victorySong => 'Singsing bilong Win / Amamas';

  @override
  String get sub_loveSong => 'Singsing bilong Laikim';

  @override
  String get sub_tauntSong => 'Singsing bilong Tok Bilas';

  @override
  String get sub_blessing => 'Blesing';

  @override
  String get sub_curse => 'Tok Nogut';

  @override
  String get sub_wisdomPoem => 'Poem bilong Save / Tok Piksa';

  @override
  String get sub_didacticPoetry => 'Poem bilong Skulim';

  @override
  String get sub_legalCode => 'Lo / Rul';

  @override
  String get sub_ritual => 'Pasin bilong Lotu';

  @override
  String get sub_procedure => 'Wei bilong Mekim';

  @override
  String get sub_listInventory => 'Lis / Kaunim';

  @override
  String get sub_propheticOracle => 'Tok Profet / Toktok';

  @override
  String get sub_exhortation => 'Tok Strongim / Tok Save';

  @override
  String get sub_wisdomTeaching => 'Skulim bilong Save';

  @override
  String get sub_prayer => 'Beten';

  @override
  String get sub_dialogue => 'Toktok';

  @override
  String get sub_epistle => 'Pas / Leta';

  @override
  String get sub_apocalypticDiscourse => 'Tok bilong Las De';

  @override
  String get sub_ceremonialSpeech => 'Tok bilong Seremoni';

  @override
  String get sub_communityMemory => 'Tingting bilong Komuniti';

  @override
  String get sub_historicalNarrativeDesc =>
      'Ol stori bilong ol samting i kamap bipo, ol pait, na ol bikpela taim';

  @override
  String get sub_personalAccountDesc =>
      'Ol stori bilong laip bilong mi yet na bilip';

  @override
  String get sub_parableDesc => 'Ol tok piksa bilong skulim gutpela pasin';

  @override
  String get sub_originStoryDesc =>
      'Ol stori bilong olsem wanem ol samting i kamap';

  @override
  String get sub_legendDesc =>
      'Ol stori bilong ol bikman na ol bikpela wok bilong ol';

  @override
  String get sub_visionNarrativeDesc =>
      'Ol stori bilong ol visen na driman bilong God';

  @override
  String get sub_genealogyDesc =>
      'Ol rekod bilong lain bilong famili na tumbuna';

  @override
  String get sub_eventReportDesc =>
      'Ol ripot bilong ol samting i kamap nau tasol long komuniti';

  @override
  String get sub_hymnDesc => 'Ol singsing bilong litimapim na lotu long God';

  @override
  String get sub_lamentDesc => 'Ol tok bilong sori, bel hevi, na krai';

  @override
  String get sub_funeralDirgeDesc =>
      'Ol singsing bilong taim bilong krai na planim man i dai';

  @override
  String get sub_victorySongDesc => 'Ol singsing bilong amamas na win';

  @override
  String get sub_loveSongDesc => 'Ol singsing bilong soim laikim';

  @override
  String get sub_tauntSongDesc => 'Ol singsing bilong tok bilas long ol birua';

  @override
  String get sub_blessingDesc =>
      'Ol tok bilong askim God long gutpela pasin na lukautim';

  @override
  String get sub_curseDesc => 'Ol tok bilong jajmen na hevi bilong God';

  @override
  String get sub_wisdomPoemDesc => 'Ol sotpela tok na poem bilong givim save';

  @override
  String get sub_didacticPoetryDesc =>
      'Ol poem i wokim bilong skulim na givim save';

  @override
  String get sub_legalCodeDesc => 'Ol rul, lo, na ol tok bilong kontrak';

  @override
  String get sub_ritualDesc => 'Ol pasin bilong lotu na ol seremoni bilong God';

  @override
  String get sub_procedureDesc =>
      'Ol stret tok na wei bilong mekim step balong step';

  @override
  String get sub_listInventoryDesc => 'Ol lis, kaunim man, na ol rekod';

  @override
  String get sub_propheticOracleDesc => 'Ol tok i kam long nem bilong God';

  @override
  String get sub_exhortationDesc =>
      'Ol toktok bilong strongim man long gutpela pasin';

  @override
  String get sub_wisdomTeachingDesc =>
      'Skulim bilong sindaun gut na stretpela laip';

  @override
  String get sub_prayerDesc => 'Ol tok i go long God long lotu o askim';

  @override
  String get sub_dialogueDesc => 'Ol toktok namel long ol man';

  @override
  String get sub_epistleDesc => 'Ol pas i go long ol komuniti o wan wan man';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Ol tok i soim las taim na plen bilong God';

  @override
  String get sub_ceremonialSpeechDesc => 'Ol bikpela tok bilong ol seremoni';

  @override
  String get sub_communityMemoryDesc =>
      'Ol tingting bilong komuniti i lukautim hu ol i stap';

  @override
  String get register_intimate => 'Klostu tru';

  @override
  String get register_casual => 'Nating nating';

  @override
  String get register_consultative => 'Askim tingting';

  @override
  String get register_formal => 'Fomol';

  @override
  String get register_ceremonial => 'Bilong Seremoni';

  @override
  String get register_elderAuthority => 'Bikman / Hetman';

  @override
  String get register_religiousWorship => 'Bilong Lotu';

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
  String get locale_selectLanguage => 'Tokples';

  @override
  String get filter_all => 'Olgeta';

  @override
  String get filter_pending => 'I wet';

  @override
  String get filter_uploaded => 'Go antap pinis';

  @override
  String get filter_needsCleaning => 'I Nidim Klining';

  @override
  String get filter_unclassified => 'I no makim kain yet';

  @override
  String get filter_missingDescription => 'I no gat stori';

  @override
  String get detail_duration => 'Hamas longpela taim';

  @override
  String get detail_size => 'Sais';

  @override
  String get detail_cleaning => 'Klining';

  @override
  String get detail_retry => 'Traim gen';

  @override
  String get detail_notFlagged => 'I no makim';

  @override
  String get action_flagClean => 'Makim Klinim';

  @override
  String get action_clearFlag => 'Rausim Makim';

  @override
  String get projectPage_recordings => 'rekording';

  @override
  String get projectPage_hoursRecorded => 'aua i rekodim pinis';

  @override
  String get projectPage_incomplete => 'nogat pepa';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekording nogat pepa i pinis',
      one: '1 rekording nogat pepa i pinis',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Aktiv';

  @override
  String get recording_paused => 'I stop';

  @override
  String get recording_menuKeepsRecording =>
      'Yu ken yusim menu taim yu rekodim. Rekoding i wok yet.';

  @override
  String get recording_recording => 'Rekodim';

  @override
  String get recording_tapToRecord => 'Presim bilong Rekodim';

  @override
  String get recording_sensitivity => 'Sensitiviti';

  @override
  String get recording_sensitivityLow => 'Lo';

  @override
  String get recording_sensitivityMed => 'Namel';

  @override
  String get recording_sensitivityHigh => 'Antap';

  @override
  String get recording_stopRecording => 'Stopim rekodim';

  @override
  String get recording_stop => 'Stopim na sevim';

  @override
  String get recording_resume => 'Go het';

  @override
  String get recording_resumeSpoken => 'Go het long rekodim';

  @override
  String get recording_minimize => 'Smolim';

  @override
  String get recording_minimizeSpoken =>
      'Smolim. Rekod i go het taim yu yusim app';

  @override
  String get recording_pause => 'Stopim liklik';

  @override
  String get quickRecord_subtitle => 'Makim kain bihain';

  @override
  String get quickRecord_classifyLater => 'Makim kain bihain';

  @override
  String get classify_title => 'Makim Kain bilong Rekoding';

  @override
  String get classify_action => 'Makim Kain';

  @override
  String get classify_success => 'Rekoding i gat kain pinis';

  @override
  String get classify_register => 'Rejista';

  @override
  String get classify_selectRegister => 'Makim rejista';

  @override
  String get classify_predominantHeader => 'NAMBAWAN KLASIFIKESEN';

  @override
  String get classify_addAlternativeTitle =>
      'Tupela mining? Putim narapela klasifikesen';

  @override
  String get classify_secondaryNote =>
      'Nambawan klasifikesen tasol i kaunim long taim bilong senre.';

  @override
  String get classify_secondaryGenre => 'Namba tu senre';

  @override
  String get classify_secondarySubcategory => 'Namba tu liklik klas';

  @override
  String get classify_secondaryRegister => 'Namba tu rejista';

  @override
  String get classify_clearAlternative => 'Rausim narapela';

  @override
  String get recording_removeSecondary => 'Rausim narapela klasifikesen';

  @override
  String get recording_secondaryRemoved => 'Rausim pinis narapela klasifikesen';

  @override
  String get recording_secondaryCollisionBanner =>
      'Dispela rekoding i gat wankain primary na sekondari klasifikesen. Klinim sekondari o senisim primary bilong sinkronaisim.';

  @override
  String get recording_clearSecondary => 'Klinim sekondari';

  @override
  String get recording_unclassified => 'I no makim kain yet';

  @override
  String get recording_unclassifiedDesc =>
      'Ol rekoding i wet long makim kain bilong ol';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'I holim ol rekoding i wet yet long makim kain bilong ol';

  @override
  String get recording_selectMicrophone => 'Maikrofon';

  @override
  String get recording_builtInMicrophone => 'Defolt bilong divais';

  @override
  String get recording_micPermissionNeeded =>
      'Larim maikrofon bai yu lukim lista.';

  @override
  String get recording_micPermissionButton => 'Larim';

  @override
  String get recording_micPermissionDenied =>
      'Maikrofon i pas long ol setting bilong divais.';

  @override
  String get recording_noDevicesFound =>
      'I no gat maikrofon. Defolt bilong divais i stap.';

  @override
  String get recording_storageLowWarnTitle => 'Spes i liklik';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Inap long rekodim klostu $minutes minit.';
  }

  @override
  String get recording_storageRefuseTitle => 'Nogat spes bilong rekodim';

  @override
  String get recording_storageRefuseBody =>
      'Rausim long fon ol samting yu bin salim pinis.';

  @override
  String get recording_storageNotNow => 'Nogat nau';

  @override
  String get recording_storageFree => 'Mekim spes';

  @override
  String get recording_storageRecord => 'Rekodim';

  @override
  String get recording_micBlockedTitle => 'Maikrofon i pas';

  @override
  String get recording_micBlockedBody =>
      'Larim maikrofon long ol seting bilong foun bilong rekodim.';

  @override
  String get recording_micBlockedOpenSettings => 'Opim ol seting';

  @override
  String get recording_storageBandTitle => 'Spes i liklik.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Inap klostu $minutes minit.',
      zero: 'Les long wanpela minit tasol.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Rekodim i stap pinis bikos spes i pinis. Wok bilong yu i sef pinis.';

  @override
  String recording_savedAt(String time) {
    return 'Sef long $time';
  }

  @override
  String get recording_continuedInBackground => 'Rekod i go het long baksait.';

  @override
  String get recording_cancel => 'Kanselim';

  @override
  String get recording_recoverTitle => 'Bringim bek rekodim i stop?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Mipela painim klostu $minutes minit bilong audio long bipo sesin.';
  }

  @override
  String get recording_recoverButton => 'Bringim bek';

  @override
  String get recording_recoverDiscard => 'Rausim';

  @override
  String get recording_recoverFailedLastSegment =>
      'Sampela audio klostu long pinis ino inap rid na mipela skipim.';

  @override
  String get recording_finishFirst => 'Yu wok long rekodim. Pinisim pastaim.';

  @override
  String get recording_inProgressNotificationTitle => 'Rekodim i wok';

  @override
  String get recording_inProgressNotificationBody =>
      'Tasim bilong go bek long ap';

  @override
  String get recording_finalizing => 'I pinisim rekoding…';

  @override
  String get recording_combiningSegments => 'I bungim ol hap…';

  @override
  String get recording_compressingAudio => 'I sotim audio…';

  @override
  String get recording_finalizationDegradedHint =>
      'Audio kuality inap kamap liklik.';

  @override
  String get recording_notSavedTitle => 'I no inap sevim';

  @override
  String get recording_notSavedKept =>
      'Saun i stap yet long «Long seivim». Yu ken sevim long hap.';

  @override
  String get recording_seeKept => 'Lukim Long seivim';

  @override
  String get recording_nothingKept => 'Nogat saun i stap.';

  @override
  String get recording_recordAnew => 'Rekodim gen';

  @override
  String get recording_micRefusedWeb =>
      'Brausa i no larim yumi yusim maikrofon.';

  @override
  String get recording_micRefusedWebHint =>
      'Larim maikrofon long lok klostu long adres.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Dispela brausa i no inap holim rekoding';

  @override
  String get recording_browserCannotKeepBody =>
      'Lusim praivet windo, mekim spes long fon o yusim narapela brausa.';

  @override
  String get recording_finalizationFailedBody =>
      'Mipela traim long kisim bek audio tasol i nogat ol hap.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'Mipela i no inap pinisim wok long dispela rekoding. Em i stap long ol rekoding yu no bin sevim.';

  @override
  String get recording_finalizationErrorBack => 'Go bek';

  @override
  String get recording_discardAndReturn => 'Lusim na go bek';

  @override
  String get recording_savingRecording => 'I sevim';

  @override
  String get recording_processingYourAudio =>
      'Wok long stretim audio bilong yu';

  @override
  String get recording_dontCloseSaveNext =>
      'Noken pasim ep. Pom bai i op bihain liklik.';

  @override
  String get recording_stageShortFinalizing => 'PINISIM';

  @override
  String get recording_stageShortCombining => 'BUNGIM';

  @override
  String get recording_stageShortCompressing => 'PRESIM';

  @override
  String get recording_savedQualityReduced =>
      'Em i sevim pinis. Ating saun i no gutpela olsem bipo.';

  @override
  String get recording_savingPleaseWait =>
      'Mipela i sevim rekoding. Wet liklik.';

  @override
  String get profile_defaultMicrophone => 'Maikrofon';

  @override
  String get profile_systemDefault => 'Defolt bilong masin';

  @override
  String get profile_browserDefault => 'Difolt bilong brausa';

  @override
  String get error_network =>
      'No inap painim seva. Plis sekim intanet koneksen bilong yu na traim gen.';

  @override
  String get error_secureConnection =>
      'No inap wokim sekyua koneksen. Plis traim gen bihain.';

  @override
  String get error_timeout =>
      'Rikwes i bin taim aut. Plis sekim koneksen bilong yu na traim gen.';

  @override
  String get error_invalidCredentials =>
      'Imel o paswod i no stret. Plis traim gen.';

  @override
  String get error_userNotFound =>
      'I no gat akaunt wantaim dispela imel adres.';

  @override
  String get error_accountExists => 'Akaunt wantaim dispela imel i stap pinis.';

  @override
  String get error_emailRequired => 'Plis putim imel adres bilong yu.';

  @override
  String get error_passwordRequired => 'Plis putim paswod bilong yu.';

  @override
  String get error_sessionExpired => 'Taim bilong yu i pinis. Plis log in gen.';

  @override
  String get error_profileLoadFailed =>
      'No inap lodim profail bilong yu. Plis traim gen.';

  @override
  String get error_profileUpdateFailed =>
      'No inap apdetim profail bilong yu. Plis traim gen.';

  @override
  String get error_imageUploadFailed =>
      'No inap aplodim piksa. Plis traim gen.';

  @override
  String get error_notAuthenticated =>
      'Yu no log in. Plis log in na traim gen.';

  @override
  String get error_noPermission =>
      'Yu no gat pemisin bilong mekim dispela aksen.';

  @override
  String get error_generic => 'Samting i go rong. Plis traim gen bihain.';

  @override
  String get common_close => 'Pasim';

  @override
  String get storyteller_title => 'Ol stori man';

  @override
  String get storyteller_singular => 'Stori man';

  @override
  String get storyteller_addNew => 'Putim stori man';

  @override
  String get storyteller_createTitle => 'Nupela stori man';

  @override
  String get storyteller_editTitle => 'Senisim stori man';

  @override
  String get storyteller_speakerName => 'Nem';

  @override
  String get storyteller_sex => 'Man o meri';

  @override
  String get storyteller_sexMale => 'Man';

  @override
  String get storyteller_sexFemale => 'Meri';

  @override
  String get storyteller_age => 'Krismas (sapos yu laik)';

  @override
  String get storyteller_location => 'Hap (sapos yu laik)';

  @override
  String get storyteller_dialect => 'Tok ples (sapos yu laik)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Mi tok tru olsem dispela man o meri i tok orait long ol i rekotim em, long wanpela fom em i sainim o tok orait em i tokim na ol i rekotim.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Paslain long rekot, askim tok orait bilong dispela man o meri: wanpela fom em i sainim, o tok orait em i tokim strong na ol i rekotim. Holim dispela rekot wantaim man o meri i lukautim projek.';

  @override
  String get storyteller_createRequiresConnection =>
      'Wokim stori man i nidim intenet.';

  @override
  String get storyteller_deleteTitle => 'Rausim stori man?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'Ol rekoding bilong $name bai i stap nating, i no gat stori man.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Ol rekoding bilong $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding',
      one: '1 rekoding',
      zero: 'I no gat rekoding yet',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Rausim stori man';

  @override
  String get storyteller_deleted => 'Stori man i raus pinis';

  @override
  String get storyteller_deleteFailed => 'I no inap rausim. Traim gen.';

  @override
  String get storyteller_selectHint => 'Makim wanpela stori man';

  @override
  String get storyteller_required => 'I mas gat wanpela stori man';

  @override
  String get storyteller_searchPlaceholder => 'Painim ol stori man';

  @override
  String get storyteller_empty => 'I no gat stori man yet';

  @override
  String get storyteller_emptyDescription =>
      'Wokim wanpela stori man bilong projek bai yu ken makim em long ol rekoding.';

  @override
  String get storyteller_offlineNoCache =>
      'Nogat intanet. Ol man bilong stori bai kamap taim yu konek.';

  @override
  String get storyteller_searchByNameOrPlace => 'Painim long nem o ples';

  @override
  String get storyteller_recent => 'Nupela';

  @override
  String get storyteller_all => 'Olgeta';

  @override
  String get storyteller_newOne => 'Nupela man bilong stori';

  @override
  String get storyteller_ageValidator => 'Raitim krismas namel long 1 na 120.';

  @override
  String get storyteller_howToRecordConsent =>
      'Olsem wanem long rekotim tok orait';

  @override
  String get storyteller_gotIt => 'Mi save pinis';

  @override
  String get storyteller_dialectHint => 'Olsem: Kaingang bilong Paraná';

  @override
  String get storyteller_nameHint => 'Olsem: Dona Iraci';

  @override
  String get storyteller_ageHint => 'Olsem: 72';

  @override
  String get storyteller_locationHint => 'Olsem: Rio das Cobras';

  @override
  String get storyteller_saved => 'Stori man i stap seif pinis';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age krismas';
  }

  @override
  String get filters_sheetTitle => 'Skelim';

  @override
  String filters_removeFilter(String name) {
    return 'Rausim filta $name';
  }

  @override
  String get filters_sectionStatus => 'Stetas long dispela masin';

  @override
  String get filters_sectionStatusHint =>
      'Em i filtaim ol rekoding i stap pinis long skrin. Em i wok tu taim i no gat net.';

  @override
  String get filters_sectionGenre => 'Kain stori';

  @override
  String get filters_sectionStoryteller => 'Stori man';

  @override
  String get filters_sectionUser => 'Husat i rekodim';

  @override
  String get filters_sectionPendency => 'Wanem samting Sever i tok i sot yet';

  @override
  String get filters_sectionPendencyHint =>
      'Em i askim Sever long wanem ol rekoding i sot yet long ol tok. Yu mas gat net.';

  @override
  String get filter_apply => 'Wokim';

  @override
  String get filter_reset => 'Stretim gen';

  @override
  String get filter_clearAll => 'Klinim olgeta';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filta',
      one: '1 filta',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Wanem yusa';

  @override
  String get filter_userSearchHint => 'Painim long nem o imel';

  @override
  String filter_userYou(String email) {
    return 'Yu · $email';
  }

  @override
  String get filter_storytellerAll => 'Wanem stori man';

  @override
  String get filter_genreAll => 'Wanem kain stori';

  @override
  String get filter_pendencyAll => 'Wanem samting';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Liklik kain bilong $genre';
  }

  @override
  String get filters_anySubcategory => 'Olgeta';

  @override
  String get filters_otherStoryteller => 'Narapela';

  @override
  String get filters_anyStoryteller => 'Olgeta man';

  @override
  String get filters_searchOtherStoryteller => 'Painim narapela stori man';

  @override
  String get filters_anyone => 'Olgeta man';

  @override
  String get filters_onlyNeedsCleaning => 'Ol i gat mak bilong klinim tasol';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lukim $count rekoding',
      one: 'Lukim 1 rekoding',
      zero: 'Lukim $count rekoding',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Lukim ol rekoding';

  @override
  String get detail_recordedBy => 'Husat i rekodim';

  @override
  String get detail_storyteller => 'Stori man';

  @override
  String get recording_unknownUser => 'Yusa yumi no save';

  @override
  String get common_ok => 'Orait';

  @override
  String get invite_title => 'Singautim wanwok';

  @override
  String get invite_roleMember => 'Wanwok';

  @override
  String get invite_roleManager => 'Bosmanmeri';

  @override
  String get invite_sendInvite => 'Salim singaut';

  @override
  String get invite_nameOrEmail => 'Nem o imel';

  @override
  String get invite_atLeastTwo => 'Raitim 2 leta o moa.';

  @override
  String get invite_nobodyFound =>
      'I no gat man o meri wantaim dispela nem i gat akaun long app.';

  @override
  String get invite_who => 'Husat';

  @override
  String get invite_change => 'Senisim';

  @override
  String get invite_joinsAs => 'Bai kam insait olsem';

  @override
  String get invite_managerCan =>
      'Maneja tu inap singautim, rausim man long tim na senisim projek.';

  @override
  String get invite_failed => 'I no inap singautim. Traim gen.';

  @override
  String get invite_onlyAccounts =>
      'Ol man i gat akaun long app pinis tasol bai kamap. Raitim 2 leta o moa.';

  @override
  String get recording_recoveryInProgress => 'Wok long kamap bek…';

  @override
  String get recording_recoveryFailed => 'Kamap bek i bagarap';

  @override
  String get recording_recoverySessionNotFound => 'I no lukim sesen';

  @override
  String get recording_recoveryNoAudio => 'I no gat sat long kamap bek';

  @override
  String get recording_recoveryConcatFailed => 'I no inap bungim ol pisis';

  @override
  String get a11y_startRecording => 'Kirapim rekoding';

  @override
  String get a11y_createProject => 'Wokim projek';

  @override
  String get a11y_playAudio => 'Plei sat';

  @override
  String get a11y_pauseAudio => 'Holim sat';

  @override
  String get a11y_minimapScrubber =>
      'Piksa bilong olgeta sat. Klikim o pulim bilong go long wanpela hap.';

  @override
  String a11y_tabLabel(String label) {
    return 'Tab $label';
  }

  @override
  String get profile_adminBadge => 'Bosim platfom';

  @override
  String get profile_setYourName => 'Raitim nem bilong yu';

  @override
  String get profile_changePhoto => 'Senisim piksa';

  @override
  String get profile_edit => 'Editim';

  @override
  String get profile_inviteAcceptFailed => 'I no inap tok yes long singaut';

  @override
  String get profile_inviteDeclineFailed => 'I no inap tok nogat long singaut';

  @override
  String get profile_typeDeleteWord => 'REMOVIM';

  @override
  String trim_splitError(String error) {
    return 'Rong long brukim: $error';
  }

  @override
  String get error_serverFailure =>
      'Seva i no inap mekim dispela wok. Tray gen.';

  @override
  String get error_importNoBytes =>
      'Dispela fail i emti na i no ken kam insait.';

  @override
  String get error_ffmpegProcessingFailed => 'Wok long sat i bagarap.';

  @override
  String get error_downloadFailed => 'Daunlot i bagarap.';

  @override
  String get projectSettings_noInternet => 'No gat intanet';

  @override
  String get projectSettings_noInternetDescription =>
      'Projek bai op taim intanet i kam bek.';

  @override
  String get recording_noAudioAvailable => 'I no gat sat i stap';

  @override
  String get recording_noPendingUploads => 'I no gat aplot i wet';

  @override
  String get recording_uploadQueue => 'Lain bilong aplot';

  @override
  String get recording_previewSelection => 'Lukim ol makim pastaim';

  @override
  String get recording_stopPreview => 'Pinisim lukim pastaim';

  @override
  String get recording_audioLoadFailed => 'I no inap lodim sat';

  @override
  String get status_offlineNotice =>
      'Nogat internet. Salim bai i go moa taim internet i kam bek.';

  @override
  String get status_noProject => 'I no gat projek.';

  @override
  String get status_noProjectSubtitle =>
      'Ol i no putim yu long wanpela projek yet. Toktok wantaim bosmanmeri na wet bai ol i putim yu.';

  @override
  String get a11y_recordingInProgress => 'Rekoding i wok, klikim bai yu holim';

  @override
  String get a11y_recordingPaused =>
      'Rekoding i stap holim, klikim bai yu stat gen';

  @override
  String get recording_audioFileNotFound => 'I no lukim sat fail';

  @override
  String trim_segmentRemoved(int index) {
    return 'Pisis $index — rausim';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Pisis $index bilong $total';
  }

  @override
  String get recovery_interruptedTitle => 'Ol rekoding i bruk';

  @override
  String recovery_startedAt(String time) {
    return 'I stat long $time';
  }

  @override
  String get recovery_resume => 'Statim gen';

  @override
  String get recovery_save => 'Sevim';

  @override
  String get recovery_discard => 'Rausim';

  @override
  String get recovery_confirmDiscardTitle => 'Rausim rekoding?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration bilong audio bai lus olgeta.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i bruk — tasim bilong statim gen',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i no sevim yet',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Nupela tru · $duration · $time';
  }

  @override
  String get recovery_review => 'Skelim';

  @override
  String get recovery_unsavedTitle => 'Ol rekoding i no sevim yet';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding bilong skelim',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Rausim olgeta';

  @override
  String get recovery_discardAllTitle => 'Rausim olgeta rekoding?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding bai lus olgeta.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'NUPELA';

  @override
  String get recovery_mostRecent => 'Nupela tru';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Rekoding $number';
  }

  @override
  String get format_yesterday => 'Asde';

  @override
  String get recovery_backToList => 'I no nau';

  @override
  String get upload_inProgressNotificationTitle => 'Aplotim rekod';

  @override
  String get upload_inProgressNotificationBody => 'Salim odio long baksait';

  @override
  String get upload_completeNotificationTitle => 'Aplotim i pinis';

  @override
  String get upload_failedNotificationTitle => 'Aplotim i fel';

  @override
  String get liveActivity_recordingStatus => 'Rekodim';

  @override
  String get liveActivity_uploadingStatus => 'Aplotim';

  @override
  String get recording_completeFicha => 'Pinisim ol samting';

  @override
  String get recording_completeFichaTitle => 'Pinisim ol samting';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samting i no stap yet. Yu ken putim nau o kam bek bihain.',
      one: '1 samting i no stap yet. Yu ken putim nau o kam bek bihain.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Statim';

  @override
  String get recording_completeFichaContinue => 'Go het';

  @override
  String get recording_pendencyClassification => 'I no makim kain yet';

  @override
  String get recording_pendencyClassificationContext =>
      'Kain na rejista i soim wanem kain stori dispela i stap.';

  @override
  String get recording_pendencyDescription => 'Stori i sotpela tumas';

  @override
  String get recording_pendencyDescriptionContext =>
      'Sampela toktok long wanem samting i kamap long rekoding.';

  @override
  String get recording_pendencyStoryteller => 'I no gat stori man';

  @override
  String get recording_pendencyStorytellerContext =>
      'Husat i tokim dispela stori.';

  @override
  String get trim_excludeRange => 'Rausim wanpela hap';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'Server i no laikim edited audio ($reason). Audio bipo yet i stap pablis.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'Server i no laikim edited audio. Audio bipo yet i stap pablis.';

  @override
  String get recording_uploadRefusedMessage =>
      'Server i no laikim dispela send. Yu ken traim gen.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'audio i no kamap long server';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'bikpela bilong audio i no stret long dispela i stap long rekod';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'samting insait long audio i kamap narapela kain long wanem i go';

  @override
  String get recordings_viewAll => 'Olgeta';

  @override
  String get recordings_viewMissing => 'I no pinis';

  @override
  String recordings_viewMissingCount(int count) {
    return 'I no pinis · $count';
  }

  @override
  String get recordings_viewWaiting => 'Wet';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Wet · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count i wet long salim',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Traim olgeta gen';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown long $total rekoding',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filta i op: $list. Senisim';
  }

  @override
  String get recordings_filterCleaning => 'ol i gat mak bilong klinim';

  @override
  String recordings_missingLine(String list) {
    return 'I sot: $list';
  }

  @override
  String get recordings_missingGenre => 'kain stori';

  @override
  String get recordings_missingRegister => 'pasin bilong toktok';

  @override
  String get recordings_missingStoryteller => 'man i stori';

  @override
  String get recordings_missingDescription => 'tok save';

  @override
  String get recordings_missingOffline =>
      'Yu mas gat intanet long lukim wanem i sot.';

  @override
  String get recordings_missingFailed => 'Nau i no inap lukim wanem i sot.';

  @override
  String get recordings_seeAll => 'Lukim olgeta';

  @override
  String get recordings_missingRest =>
      'Yu mas gat intanet long lukim ol narapela.';

  @override
  String get recordings_missingFailedRest => 'Nau i no inap lukim ol narapela.';

  @override
  String get profile_leavePendingTitle =>
      'I gat sampela rekoding yet long dispela fon';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rekoding i no salim i go yet. Ol i stap hia na bai ol i go tasol taim yu login gen long dispela fon.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rekoding i no seivim yet. Ol i stap hia na bai ol i go tasol taim yu login gen long dispela fon.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent rekoding i no salim i go yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved i no seivim yet',
    );
    return '$_temp0 na $_temp1. Ol i stap hia na bai ol i go tasol taim yu login gen long dispela fon.';
  }

  @override
  String get profile_leaveAnyway => 'Go aut tasol';

  @override
  String get paraSalvar_mostRecent => 'nupela tru';

  @override
  String get paraSalvar_continue => 'Go het long rekodim';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'Long seivim';

  @override
  String get paraSalvar_sentence =>
      'Ol i stap long dispela masin inap yu tok husat i stori.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Ol i stap long dispela brausa inap yu tok husat i stori.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rausim $count rekoding?',
      one: 'Rausim dispela rekoding?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'Yu no inap senisim bek.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekoding i go pinis',
      one: 'Rekoding i go pinis',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'Toktok long en';

  @override
  String get recording_fileDetails => 'Ol samting bilong fail';

  @override
  String get recording_recordedOn => 'Rekodim long';

  @override
  String get recording_part => 'Hap';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index bilong $count';
  }

  @override
  String get recording_splitOrigin => 'Brukim long';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Tu ol i klasifaim olsem $classification';
  }

  @override
  String get recording_secondClassification => 'Narapela grup';

  @override
  String get recording_secondChange => 'Senisim';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Antap long $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Liklik grup';

  @override
  String get recording_spaceKeyHint => 'Spes ki: pilai o pasim liklik';

  @override
  String get recording_needsTitle => 'I sot';

  @override
  String get recording_needNameTaken =>
      'Wanpela rekoding i gat dispela nem pinis.';

  @override
  String get recording_needDescriptionShort =>
      'Raitim liklik moa long stori bilong salim.';

  @override
  String get recording_needSendStopped =>
      'Salim i stop bihain long planti traim.';

  @override
  String get recording_needAudioRefused => 'Projek i no kisim odio.';

  @override
  String get recording_needEditedAudioRefused =>
      'Projek i no kisim odio yu bin senisim. Odio bipo i stap yet long projek.';

  @override
  String get recording_needAudioGone =>
      'Odio bilong dispela rekoding i no stap moa long dispela masin.';

  @override
  String get recording_needSecondaryEqual =>
      'Narapela kain i wankain olsem namba wan kain.';

  @override
  String get recording_needDetailsNotSent => 'Senis long ol save i no go.';

  @override
  String get recording_needRename => 'Senisim nem';

  @override
  String get recording_needWriteDescription => 'Raitim stori';

  @override
  String get recording_needRemoveSecondary => 'Rausim narapela';

  @override
  String get recording_needEditAgain => 'Senisim gen';

  @override
  String get recording_fichaIncomplete => 'Ol samting i no pinis';

  @override
  String get recording_fichaSign => 'Ol samting';
}
