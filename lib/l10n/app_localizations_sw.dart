// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class AppLocalizationsSw extends AppLocalizations {
  AppLocalizationsSw([String locale = 'sw']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Nyumbani';

  @override
  String get nav_record => 'Rekodi';

  @override
  String get nav_recordings => 'Rekodi';

  @override
  String get nav_projects => 'Miradi';

  @override
  String get nav_profile => 'Wasifu';

  @override
  String get common_cancel => 'Ghairi';

  @override
  String get common_resume => 'Endelea';

  @override
  String get common_undo => 'Tendua';

  @override
  String get common_undoFailed => 'Imeshindwa kutendua.';

  @override
  String get common_undoKept => 'Rekodi imerudi. Iko katika «Za kuhifadhi».';

  @override
  String get common_back => 'Rudi';

  @override
  String get common_discard => 'Tupa';

  @override
  String get common_save => 'Hifadhi';

  @override
  String get common_delete => 'Futa';

  @override
  String get common_remove => 'Ondoa';

  @override
  String get common_continue => 'Endelea';

  @override
  String get common_next => 'Ifuatayo';

  @override
  String get common_retry => 'Jaribu tena';

  @override
  String get projectHours_noInternetDescription =>
      'Saa zitaonekana mtandao utakaporudi.';

  @override
  String get projectHours_loadFailed => 'Imeshindwa kupakia saa.';

  @override
  String get projectHours_title => 'Saa kwa kila kategoria ndogo';

  @override
  String get projectHours_lead =>
      'Kiasi kilichorekodiwa katika kila aina ya hadithi.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekodi $count',
      one: 'rekodi 1',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'Bado hakuna rekodi';

  @override
  String get common_move => 'Hamisha';

  @override
  String get common_invite => 'Alika';

  @override
  String get common_download => 'Pakua';

  @override
  String get common_clear => 'Futa';

  @override
  String get common_untitled => 'Bila kichwa';

  @override
  String get common_loading => 'Inapakia';

  @override
  String get common_updating => 'Inasasisha';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Hifadhi sauti. Shiriki hadithi.';

  @override
  String get auth_welcomeBack => 'Karibu tena';

  @override
  String get auth_signInSubtitle => 'Ingia ili kuendelea kukusanya hadithi.';

  @override
  String get auth_failCredentialsTitle => 'Barua pepe au nenosiri si sahihi.';

  @override
  String get auth_failCredentialsBody => 'Tafadhali jaribu tena.';

  @override
  String get auth_failNetworkTitle => 'Haiwezi kufikia seva.';

  @override
  String get auth_failNetworkBody =>
      'Tafadhali angalia muunganisho wako wa intaneti na ujaribu tena.';

  @override
  String get auth_failTimeoutTitle => 'Ombi limekwisha muda.';

  @override
  String get auth_failTimeoutBody =>
      'Tafadhali angalia muunganisho wako na ujaribu tena.';

  @override
  String get auth_failOtherTitle => 'Kuna tatizo limetokea.';

  @override
  String get auth_failOtherBody => 'Tafadhali jaribu tena baadaye.';

  @override
  String get auth_failSignupTitle => 'Hatukuweza kuunda akaunti yako.';

  @override
  String get auth_failSignupBody => 'Kagua taarifa zako kisha ujaribu tena.';

  @override
  String get auth_failAccountExistsTitle =>
      'Tayari kuna akaunti yenye barua pepe hii.';

  @override
  String get auth_signUpSubtitle => 'Jiunge na wakusanyaji wa hadithi.';

  @override
  String get auth_backToSignIn => 'Rudi kuingia';

  @override
  String get auth_emailLabel => 'Barua pepe';

  @override
  String get auth_emailHint => 'yako@barua.com';

  @override
  String get auth_emailRequired => 'Tafadhali ingiza barua pepe yako.';

  @override
  String get auth_emailInvalid => 'Tafadhali ingiza barua pepe halali.';

  @override
  String get auth_passwordLabel => 'Nenosiri';

  @override
  String get auth_passwordHint => 'Angalau herufi 8';

  @override
  String get auth_passwordRequired => 'Tafadhali ingiza nenosiri lako.';

  @override
  String get auth_passwordTooShort => 'Angalau herufi 8.';

  @override
  String get auth_showPassword => 'Onyesha';

  @override
  String get auth_hidePassword => 'Ficha';

  @override
  String get auth_showPasswordLabel => 'Onyesha nenosiri';

  @override
  String get auth_hidePasswordLabel => 'Ficha nenosiri';

  @override
  String get auth_nameLabel => 'Jina';

  @override
  String get auth_nameHint => 'Jina lako';

  @override
  String get auth_nameRequired => 'Tafadhali ingiza jina lako la kuonyesha.';

  @override
  String get auth_signIn => 'Ingia';

  @override
  String get auth_signingIn => 'Inaingia…';

  @override
  String get auth_createAccount => 'Fungua akaunti';

  @override
  String get auth_creatingAccount => 'Inaunda akaunti…';

  @override
  String get auth_haveAccountSignIn => 'Una akaunti? Ingia';

  @override
  String get auth_forgotPassword => 'Nimesahau nenosiri';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Tutakutumia kiungo kwenye barua pepe yako.';

  @override
  String get auth_sendResetLink => 'Tuma kiungo';

  @override
  String get auth_sending => 'Inatuma…';

  @override
  String get auth_saving => 'Inahifadhi…';

  @override
  String get auth_checkYourEmail => 'Angalia barua pepe yako';

  @override
  String auth_resetEmailSent(String email) {
    return 'Tumetuma kiungo kwa $email.';
  }

  @override
  String get auth_resendEmail => 'Tuma Tena';

  @override
  String get auth_newPassword => 'Nenosiri jipya';

  @override
  String get auth_resetPasswordSubtitle =>
      'Chagua nenosiri utakalotumia kuingia.';

  @override
  String get auth_resetPasswordButton => 'Hifadhi nenosiri';

  @override
  String get auth_resetSuccess => 'Sasa ingia kwa nenosiri jipya.';

  @override
  String get auth_passwordChanged => 'Nenosiri limebadilishwa';

  @override
  String get auth_invalidResetLink => 'Kiungo hiki hakifai tena';

  @override
  String get auth_invalidResetLinkMessage => 'Kimeisha muda au kimeshatumika.';

  @override
  String get auth_requestNewLink => 'Omba kiungo kingine';

  @override
  String get auth_deadLinkSign => 'Haikufanikiwa';

  @override
  String get home_switchProject => 'Badilisha mradi';

  @override
  String home_switchProjectNamed(String name) {
    return 'Mradi $name. Badilisha mradi';
  }

  @override
  String profile_openFor(String name) {
    return 'Wasifu wa $name';
  }

  @override
  String get home_genres => 'Aina';

  @override
  String get home_latestRecordings => 'Rekodi za karibuni';

  @override
  String get home_seeAll => 'Ona zote';

  @override
  String get home_tableRecording => 'Rekodi';

  @override
  String get home_tableWhen => 'Lini';

  @override
  String get home_tableState => 'Hali';

  @override
  String get home_inviteAsMember => 'Mwaliko wa kujiunga kama mwanachama';

  @override
  String get home_inviteAsManager => 'Mwaliko wa kujiunga kama meneja';

  @override
  String get home_needsDoing => 'Yanayosubiri';

  @override
  String get home_toSave => 'za kuhifadhi';

  @override
  String get home_notSent => 'haikutumwa';

  @override
  String get home_notFinished => 'haikumaliza kutumwa';

  @override
  String get home_resolve => 'Tatua';

  @override
  String get home_incomplete => 'bila taarifa kamili';

  @override
  String get home_complete => 'Kamilisha';

  @override
  String get home_offline => 'Hakuna intaneti. Unachorekodi kinabaki hapa.';

  @override
  String home_waitingInternet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinasubiri intaneti',
      one: '$count inasubiri intaneti',
    );
    return '$_temp0';
  }

  @override
  String home_waitingWifi(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinasubiri Wi-Fi',
      one: '$count inasubiri Wi-Fi',
    );
    return '$_temp0';
  }

  @override
  String get home_loadFailed => 'Imeshindwa kupakia mradi.';

  @override
  String get home_noProject => 'Bado hauko kwenye mradi';

  @override
  String get home_noProjectAskInvite => 'Mwombe anayesimamia mradi akualike.';

  @override
  String get home_noProjectAcceptInvite => 'Kubali mwaliko ili uanze.';

  @override
  String get home_noProjectCreateOrAsk => 'Unda mradi au omba mwaliko.';

  @override
  String get nav_recordOffNoProject =>
      'Rekodi, imezimwa: bado hauko kwenye mradi';

  @override
  String nav_recordingBand(String time) {
    return 'Inarekodi · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'saa $hours, ',
      zero: '',
    );
    return 'Inarekodi, ${_temp0}dakika $minutes na sekunde $seconds. Rudi kwenye rekodi';
  }

  @override
  String get nav_recordingDiscSpoken => 'Inarekodi. Rudi kwenye rekodi';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saa $count',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dakika $count',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours na $minutes';
  }

  @override
  String get home_noGenres => 'Mradi huu bado hauna aina.';

  @override
  String get stats_recordings => 'rekodi';

  @override
  String get stats_recorded => 'imerekodwa';

  @override
  String get stats_members => 'wanachama';

  @override
  String get project_switchTitle => 'Badilisha Mradi';

  @override
  String get project_viewProject => 'Tazama mradi';

  @override
  String get project_viewProjectHint => 'Wasimulizi, timu na namba';

  @override
  String get project_projects => 'Miradi';

  @override
  String get project_subtitle => 'Simamia makusanyo yako';

  @override
  String get project_noProjectsTitle => 'Hakuna miradi bado';

  @override
  String get project_noProjectsSubtitle =>
      'Unda mradi wako wa kwanza ili kuanza kukusanya hadithi za mdomo.';

  @override
  String get project_newProject => 'Mradi Mpya';

  @override
  String get project_projectNameRequired => 'Andika jina la mradi.';

  @override
  String get project_description => 'Maelezo';

  @override
  String get project_descriptionHint => 'Mradi huu unahusu nini';

  @override
  String get project_language => 'Lugha';

  @override
  String get project_selectLanguage => 'Chagua lugha';

  @override
  String get project_createProject => 'Unda Mradi';

  @override
  String get project_languageRequired => 'Chagua lugha ya mradi.';

  @override
  String get project_created => 'Mradi umeundwa';

  @override
  String get project_selectLanguageTitle => 'Lugha';

  @override
  String get project_addLanguageTitle => 'Lugha mpya';

  @override
  String get project_addLanguageSubtitle =>
      'Hukuipata lugha? Andika jina na msimbo.';

  @override
  String get project_languageName => 'Jina';

  @override
  String get project_languageNameRequired => 'Andika jina la lugha.';

  @override
  String get project_languageCode => 'Msimbo';

  @override
  String get project_languageCodeHint => 'Mf.: kos';

  @override
  String get project_languageCodeHelp => 'Herufi 1 hadi 3.';

  @override
  String get project_languageCodeRequired => 'Andika msimbo.';

  @override
  String get project_languageCodeTooLong => 'Msimbo una herufi 1 hadi 3.';

  @override
  String get project_addLanguage => 'Ongeza';

  @override
  String get project_noLanguagesFound => 'Hakuna lugha yenye jina hilo.';

  @override
  String get project_addNewLanguage => 'Ongeza lugha nyingine';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Ongeza «$query»';
  }

  @override
  String get project_searchLanguages => 'Tafuta lugha';

  @override
  String get projectSettings_updated => 'Mradi umesasishwa';

  @override
  String get projectSettings_edit => 'Hariri';

  @override
  String get projectSettings_editTitle => 'Hariri mradi';

  @override
  String get projectSettings_saveFailed => 'Imeshindwa kuhifadhi. Jaribu tena.';

  @override
  String get projectSettings_team => 'Timu';

  @override
  String get projectSettings_takeOutTitle => 'Ondoa kwenye timu?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name hataona tena mradi huu.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name ameondoka kwenye timu';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'Imeshindwa kuondoa. Jaribu tena.';

  @override
  String get projectSettings_teamEmpty => 'Bado hakuna mtu kwenye timu.';

  @override
  String get projectSettings_teamOffline =>
      'Hakuna intaneti. Timu itaonekana ukiunganishwa.';

  @override
  String get projectSettings_teamLoadFailed => 'Imeshindwa kupakia timu.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (wewe)';
  }

  @override
  String get projectSettings_takeOut => 'Ondoa';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Ondoa $name kwenye timu';
  }

  @override
  String get projectSettings_inviteSent => 'Mwaliko umetumwa';

  @override
  String get recording_selectGenre => 'Chagua Aina';

  @override
  String get recording_selectRegisterSubtitle => 'Chagua rejista ya usemi';

  @override
  String get recording_recordingStepSubtitle => 'Nasa hadithi yako';

  @override
  String get recording_reviewStep => 'Kagua Rekodi';

  @override
  String get recording_reviewStepSubtitle => 'Sikiliza na uhifadhi';

  @override
  String get recording_noSubcategories => 'Hakuna aina ndogo zinazopatikana';

  @override
  String get recording_titleHint => 'Kichwa cha rekodi';

  @override
  String get recording_descriptionHint => 'Eleza rekodi hii';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Eleza rekodi hii kwa angalau herufi $count';
  }

  @override
  String get recording_titleRequired => 'Kichwa hakiwezi kuwa tupu';

  @override
  String get recording_title => 'Kichwa';

  @override
  String get recording_description => 'Maelezo';

  @override
  String get recording_editDetails => 'Hariri maelezo';

  @override
  String get recording_editAudio => 'Hariri sauti';

  @override
  String get recording_name => 'Jina';

  @override
  String recording_narratorChange(String name) {
    return 'Msimulizi: $name. Badilisha';
  }

  @override
  String get recording_descriptionPlaceholder => 'Rekodi hii inahusu nini';

  @override
  String get recording_nameTaken =>
      'Tayari kuna rekodi yenye jina hili. Chagua jingine.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Andika zaidi kidogo ili itumwe.';

  @override
  String get recording_detailsSaved => 'Maelezo yamehifadhiwa';

  @override
  String get recording_saveRecording => 'Hifadhi Rekodi';

  @override
  String get recording_discard => 'Tupa';

  @override
  String get recording_discardTitle => 'Tupa Rekodi?';

  @override
  String get recording_discardMessage => 'Rekodi hii itafutwa kabisa.';

  @override
  String get recording_saved => 'Rekodi imehifadhiwa';

  @override
  String get saveForm_whoTold => 'Nani alisimulia?';

  @override
  String get saveForm_discard => 'Futa rekodi';

  @override
  String get saveForm_discarded => 'Rekodi imefutwa';

  @override
  String get recording_newPartDiscarded => 'Sehemu mpya imetupwa';

  @override
  String get saveForm_later => 'Baadaye';

  @override
  String get saveForm_laterSpoken =>
      'Baadaye. Rekodi itabaki kwenye «za kuhifadhi»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'angalau herufi $count';
  }

  @override
  String get saveForm_theRecording => 'Rekodi';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Imerekodiwa $when';
  }

  @override
  String get saveForm_saveAndSend => 'Hifadhi na tuma';

  @override
  String get saveForm_sendsToProject =>
      'Ikihifadhiwa, inaenda moja kwa moja kwenye mradi.';

  @override
  String get saveForm_closeTabHint =>
      'Ukifunga kichupo, utaendelea baadaye kwenye Rekodi.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'Kutuma kumesimama kwenye $percent%. Sauti imehifadhiwa kwenye kivinjari hiki.';
  }

  @override
  String get saveForm_sendDiscarded => 'Kutuma kumefutwa';

  @override
  String get saveForm_savedAndSent => 'Rekodi imehifadhiwa na kutumwa';

  @override
  String get saveForm_titleTaken =>
      'Tayari kuna rekodi yenye jina hilo. Chagua jingine.';

  @override
  String get saveForm_genre => 'Aina';

  @override
  String get saveForm_speech => 'Jinsi usemi ulivyokuwa';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Aina ndogo ya $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Bila uainishaji kamili, rekodi inabaki katika «Kinakosekana» hadi uikamilishe.';

  @override
  String get saveForm_titleOptional => 'Kichwa (si lazima)';

  @override
  String get saveForm_laterWebSpoken =>
      'Baadaye. Rekodi itabaki kwenye «za kuhifadhi», katika kivinjari hiki';

  @override
  String get saveForm_other => 'Mwingine';

  @override
  String get saveForm_otherPerson => 'Chagua mtu mwingine';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Hatua $step kati ya $total';
  }

  @override
  String get saveForm_recordedNow => 'imerekodiwa sasa hivi';

  @override
  String saveForm_keptWhen(String when) {
    return 'imehifadhiwa $when';
  }

  @override
  String get saveForm_whatAbout => 'Inahusu nini?';

  @override
  String get saveForm_whatAboutRecording => 'Rekodi inahusu nini?';

  @override
  String get saveForm_aboutExample =>
      'Mf.: Seu Joaquim anakumbuka kijiji kilivyohama.';

  @override
  String get recording_fichaComplete => 'Maelezo yamekamilika';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Ni hili tu linalokosekana kwenye maelezo.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'Ni aina gani ya utanzu?';

  @override
  String saveForm_whatKind(String genre) {
    return 'Ni aina gani ya $genre?';
  }

  @override
  String get saveForm_howWasSpeech => 'Usemi ulikuwaje?';

  @override
  String get saveForm_saved => 'Imehifadhiwa';

  @override
  String get saveForm_laterSavedSpoken =>
      'Baadaye. Rekodi imeshahifadhiwa na inasubiri kwenye «Kinakosekana»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Angalau herufi $count.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zimebaki herufi $count',
      one: 'imebaki herufi 1',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Inapakia rekodi…';

  @override
  String recording_uploadFailed(String error) {
    return 'Kupakia kumeshindikana: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Simama';

  @override
  String get recording_notFound => 'Rekodi haikupatikana';

  @override
  String get recording_gone => 'Rekodi hii haipo hapa tena.';

  @override
  String get recording_seeRecordings => 'Tazama rekodi';

  @override
  String get recording_splitRecording => 'Hariri Rekodi';

  @override
  String get recording_moveCategory => 'Hamisha Kategoria';

  @override
  String get recording_downloadAudio => 'Pakua Sauti';

  @override
  String get recording_downloadAudioMessage =>
      'Faili ya sauti haipo kwenye kifaa hiki. Ungependa kuipakua ili kuikata?';

  @override
  String get recording_downloadBeforeCutTitle => 'Pakua kabla ya kukata';

  @override
  String get recording_notOnThisDevice => 'Rekodi hii haipo kwenye kifaa hiki.';

  @override
  String get common_notNow => 'Si sasa';

  @override
  String get recording_audioNotAvailable => 'Faili ya sauti haipatikani';

  @override
  String get recording_deleteTitle => 'Futa Rekodi';

  @override
  String get recording_deleteMessage =>
      'Hii itafuta rekodi hii kabisa kutoka kifaa chako. Ikiwa imepakiwa, pia itaondolewa kwenye seva. Kitendo hiki hakiwezi kutenduliwa.';

  @override
  String get recording_deleteNoPermission => 'Huna ruhusa ya kufuta rekodi hii';

  @override
  String get recording_deleteFailed => 'Imeshindwa kufuta rekodi';

  @override
  String get recording_deleteEverywhereTitle => 'Futa kila mahali?';

  @override
  String get recording_deleteEverywhereMessage => 'Huwezi kutendua hili.';

  @override
  String get recording_deleted => 'Rekodi imefutwa';

  @override
  String get recording_deleteFailedLocal =>
      'Imeshindwa kufuta kutoka seva. Inafuta kwa ndani.';

  @override
  String get recording_cleaningStatusFailed =>
      'Imeshindwa kusasisha hali ya usafishaji kwenye seva';

  @override
  String get recording_savedOnDeviceOnly =>
      'Imehifadhiwa kwenye kifaa hiki — seva bado haijapata badiliko hili. Litatumwa lenyewe muunganisho utakaporudi.';

  @override
  String get recording_updateNoPermission =>
      'Huna ruhusa ya kusasisha rekodi hii';

  @override
  String get recording_moveNoPermission =>
      'Huna ruhusa ya kuhamisha rekodi hii';

  @override
  String get recording_movedSuccess => 'Rekodi imehamishwa';

  @override
  String get recording_updateFailed => 'Imeshindwa kusasisha kwenye seva';

  @override
  String get recording_exportAudio => 'Hamisha sauti';

  @override
  String get recording_exportShareFailed =>
      'Imeshindwa kushiriki faili ya sauti';

  @override
  String get recording_replaceAudio => 'Badilisha sauti';

  @override
  String get recording_menuDownloadAudio => 'Pakua sauti';

  @override
  String get recording_menuReplaceAudio => 'Badilisha sauti';

  @override
  String get recording_menuMarkCleaning => 'Weka alama ya kusafisha';

  @override
  String get recording_menuUnmarkCleaning => 'Ondoa alama ya kusafisha';

  @override
  String get recording_downloadingAudio => 'Inapakua sauti';

  @override
  String get recording_downloadAudioFailed =>
      'Imeshindikana kupakua sauti. Jaribu tena.';

  @override
  String get recording_downloadNeedsInternet =>
      'Unahitaji intaneti kupakua sauti.';

  @override
  String get recording_markedForCleaning => 'Imewekwa alama ya kusafisha';

  @override
  String get recording_replaceTitle => 'Badilisha sauti?';

  @override
  String get recording_replaceMessage =>
      'Sauti ya sasa itahamishiwa kwenye pipa la saa 24 na kubadilishwa na faili uliyochagua. Faili za sauti zenye umbizo sawa na asili pekee zinaweza kutumika.';

  @override
  String get recording_replaceReuploadNotice =>
      'Rekodi hii tayari imepakiwa. Faili mpya itaibadilisha kwenye seva.';

  @override
  String get recording_replaceConfirm => 'Badilisha';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Chagua faili ya $format, kama ya asili.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'Haikuweza kusoma faili ya sauti uliyochagua';

  @override
  String get recording_replaceSuccess => 'Sauti imebadilishwa';

  @override
  String get recording_replaceForGoodTitle => 'Badilisha sauti?';

  @override
  String get recording_replaceForGoodMessage =>
      'Sauti ya mradi itabadilishwa na faili utakalochagua. Huwezi kutendua hili.';

  @override
  String get recording_replaceForGoodConfirm => 'Badilisha';

  @override
  String get recording_replaceFailed => 'Imeshindwa kubadilisha sauti';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Kubadilisha sauti hakupatikani kwenye programu ya wavuti';

  @override
  String get recordings_title => 'Rekodi';

  @override
  String get recordings_searchHint => 'Tafuta';

  @override
  String get recordings_importAudio => 'Ingiza sauti';

  @override
  String get recordings_filterIdle =>
      'Chuja kwa aina, msimulizi au aliyerekodi';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chuja, vichujio $count vimewashwa',
      one: 'Chuja, kichujio 1 kimewashwa',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Chagua mradi';

  @override
  String get recordings_selectProjectSubtitle =>
      'Chagua mradi ili kuona rekodi zake';

  @override
  String get recordings_chooseProject => 'Chagua mradi';

  @override
  String get recordings_noRecordings => 'Hakuna rekodi bado';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Gusa maikrofoni ili kurekodi hadithi yako ya kwanza, au ingiza faili ya sauti.';

  @override
  String get recordings_import => 'Ingiza';

  @override
  String get recordings_emptyProjectTitle =>
      'Bado hakuna rekodi katika mradi huu.';

  @override
  String get recordings_emptyProjectHint =>
      'Rekodi au buruta sauti kwenye skrini hii.';

  @override
  String get recordings_offlineFilterTitle => 'Haipatikani nje ya mtandao';

  @override
  String get recordings_offlineFilterDescription =>
      'Seva ndiyo inayobaini rekodi zipi bado zinahitaji maelezo. Unganisha tena ili kuziona, au ondoa kichujio ili kuvinjari kila kitu kilichopo kwenye kifaa hiki.';

  @override
  String get recordings_filterErrorTitle => 'Imeshindikana kuangalia sasa';

  @override
  String get recordings_filterErrorDescription =>
      'Seva haikujibu, kwa hivyo hatuwezi kusema ni rekodi zipi bado zinahitaji maelezo. Jaribu tena, au ondoa kichujio ili kuvinjari kila kitu kilichopo kwenye kifaa hiki.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekodi $count',
      one: 'rekodi 1',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'Kwenye kifaa';

  @override
  String get sendState_sending => 'Inatumwa';

  @override
  String get sendState_sent => 'Imetumwa';

  @override
  String get sendState_missingDetails => 'Taarifa hazijakamilika';

  @override
  String get sendState_paused => 'Imesimama';

  @override
  String get sendState_pausedWhileRecording => 'Imesimama wakati unarekodi';

  @override
  String get common_moreActions => 'Vitendo zaidi';

  @override
  String get recordings_noStoryteller => 'Hakuna msimulizi';

  @override
  String get when_now => 'sasa';

  @override
  String when_minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dakika $count zilizopita',
      one: 'dakika 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String when_hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saa $count zilizopita',
      one: 'saa 1 iliyopita',
    );
    return '$_temp0';
  }

  @override
  String get when_today => 'leo';

  @override
  String get when_yesterday => 'jana';

  @override
  String get sendState_needsYou => 'Inakuhitaji';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Inatumwa $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Rekodi hii haiwezi kupakiwa hadi uongeze maelezo marefu zaidi.';

  @override
  String get recording_uploadExhaustedMessage =>
      'Upakiaji ulisimama baada ya majaribio kadhaa. Unaweza kujaribu tena.';

  @override
  String get recording_uploadStoppedNoNetwork => 'Hapakuwa na intaneti.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'Mradi haukuruhusu kutumwa.';

  @override
  String get recording_fileMissingMessage =>
      'Faili ya sauti ya rekodi hii haipo tena kwenye kifaa hiki, kwa hivyo haiwezi kupakiwa.';

  @override
  String get recording_duplicateTitleTitle => 'Jina limekwisha tumika';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Sauti yenye jina \"$title\" tayari ipo katika mradi huu. Chagua jina lingine.';
  }

  @override
  String get recordings_retryFailedUploads => 'Jaribu kupakia tena';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count zimerudi kwenye foleni ya kupakia',
      one: 'Rekodi 1 imerudi kwenye foleni ya kupakia',
      zero: 'Hakuna upakiaji wa kujaribu tena',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'Haikuwezekana kurudisha upakiaji kwenye foleni';

  @override
  String get trim_title => 'Hariri Rekodi';

  @override
  String get trim_notFound => 'Rekodi haikupatikana';

  @override
  String get trim_opening => 'Inafungua sauti';

  @override
  String get trim_openFailed => 'Imeshindwa kufungua sauti ya rekodi hii.';

  @override
  String get trim_leaveQuestion => 'Uondoke bila kuhifadhi?';

  @override
  String get trim_leaveBody => 'Ukataji uliofanya utapotea.';

  @override
  String get trim_leaveAction => 'Ondoka bila kuhifadhi';

  @override
  String get trim_saving => 'Inahifadhi';

  @override
  String get trim_savingCut => 'Inahifadhi mkato';

  @override
  String get trim_audioUrlNotAvailable =>
      'Sauti ya rekodi hii bado haipatikani.';

  @override
  String get trim_localNotAvailable =>
      'Faili ya sauti ya ndani haipatikani. Pakua rekodi kwanza.';

  @override
  String get trim_atLeastOneSegment => 'Sehemu moja ya rekodi lazima ibaki.';

  @override
  String get trim_segments => 'Sehemu';

  @override
  String get trim_restoreAll => 'Rejesha zote';

  @override
  String get trim_instructions =>
      'Gusa kwenye wimbi la sauti hapo juu ili kuweka\nalama za kugawa na kugawa rekodi hii';

  @override
  String get trim_splitting => 'Inagawanya';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hifadhi sehemu $count',
      one: 'Hifadhi sehemu 1',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Ongeza migawanyo kwanza';

  @override
  String get trim_applyBoost => 'Weka sauti';

  @override
  String get trim_boostApplied => 'Sauti imewekwa';

  @override
  String trim_savedSegments(int kept, int removed) {
    return 'Imehifadhi sehemu $kept, imeondoa $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Gawa kuwa rekodi $count';
  }

  @override
  String get trim_saveChoiceBody =>
      'Ni \"Hifadhi kama rekodi mpya\" pekee inayobakiza rekodi ya awali.';

  @override
  String get trim_keepSegmentsSeparate => 'Weka sehemu tofauti';

  @override
  String get trim_saveAsNewRecording => 'Hifadhi kama rekodi mpya';

  @override
  String get trim_removeStretch => 'Ondoa kipande';

  @override
  String get trim_savedAsNewRecording => 'Imehifadhiwa kama rekodi mpya';

  @override
  String get trim_cutSaved => 'Ukataji umehifadhiwa';

  @override
  String get trim_volumeAdjusted => 'Sauti imerekebishwa';

  @override
  String get trim_saveCutTitle => 'Hifadhi ukataji';

  @override
  String get trim_saveOver => 'Hifadhi juu yake';

  @override
  String get trim_saveOverMeta => 'Kilichobaki pekee ndicho kinakaa.';

  @override
  String get trim_saveAsNew => 'Hifadhi kama mpya';

  @override
  String get trim_saveAsNewMeta => 'Asili inabaki vilevile.';

  @override
  String get trim_stretchRemoved => 'Kipande kimeondolewa';

  @override
  String get trim_saveConfirmTitle => 'Hifadhi mabadiliko?';

  @override
  String get trim_copyFromPrevious => 'Nakili kutoka iliyotangulia';

  @override
  String get trim_volume => 'Sauti';

  @override
  String get trim_volumeQuieter => 'Chini zaidi';

  @override
  String get trim_volumeNormal => 'Kawaida';

  @override
  String get trim_volumeLouder => 'Juu zaidi';

  @override
  String get trim_cutTitle => 'Kata';

  @override
  String get trim_listen => 'Sikiliza';

  @override
  String get trim_lookCloser => 'Tazama kwa karibu';

  @override
  String get trim_lookCloserGroup => 'Tazama wimbi kwa karibu';

  @override
  String trim_cutStart(String time) {
    return 'Mwanzo $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Inabaki $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Inabaki $kept kati ya $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Mwisho $time';
  }

  @override
  String get trim_cutEndsHint => 'Buruta diski ili kuondoa mwanzo au mwisho.';

  @override
  String get trim_cutStartDisc => 'Mwanzo: buruta ili kuondoa mwanzo';

  @override
  String get trim_cutEndDisc => 'Mwisho: buruta ili kuondoa mwisho';

  @override
  String get trim_takeOutStretch => 'Ondoa kipande';

  @override
  String get trim_divideIntoParts => 'Gawanya katika sehemu';

  @override
  String trim_stretchStarts(String time) {
    return 'Inaanza $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Kipande cha $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Inaisha $time';
  }

  @override
  String get trim_markStretchHint =>
      'Buruta diski mbili kuweka alama kipande kinachoondoka.';

  @override
  String get trim_takeOut => 'Ondoa kipande';

  @override
  String trim_takenOut(String start, String end) {
    return 'Kimeondolewa $start hadi $end';
  }

  @override
  String get trim_takeOutAnother => 'Ondoa kipande kingine';

  @override
  String get trim_stretchTakenHere => 'Hapa kipande kiliondolewa';

  @override
  String trim_divisionAt(String time) {
    return 'Mgawanyo kwenye $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Sehemu ya $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Sehemu ya $n · imeondolewa';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Mgawanyo kwenye $time. Buruta kuhamisha';
  }

  @override
  String get trim_divideTitle => 'Ugawanye wapi?';

  @override
  String trim_divideHere(String time) {
    return 'Gawanya hapa · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Bofya wimbi kusikiliza kutoka hapo. Buruta mgawanyo kubadilisha mahali pake.';

  @override
  String trim_divideAtTime(String time) {
    return 'Gawanya kwenye $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: 'migawanyo $divisions',
      one: 'mgawanyo 1',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: 'sehemu $parts',
      one: 'sehemu 1',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'Hakuna mgawanyo';

  @override
  String get trim_undoLastDivision => 'Tendua wa mwisho';

  @override
  String get trim_partsTitle => 'Sehemu';

  @override
  String get trim_partsBack => 'Rudi kwenye migawanyo';

  @override
  String get trim_partsLead =>
      'Kila sehemu inakuwa rekodi. Gusa moja kuisikiliza au kuibadilisha.';

  @override
  String get trim_partSameAsRecording => 'Sawa na rekodi';

  @override
  String get trim_backToParts => 'Rudi kwenye sehemu';

  @override
  String trim_sameAsPart(int n) {
    return 'Sawa na sehemu ya $n';
  }

  @override
  String get trim_applyToAllParts => 'Tumia kwa sehemu zote';

  @override
  String get trim_partDone => 'Imekamilika';

  @override
  String get trim_partTakenOut => 'Imeondolewa: haiwi rekodi';

  @override
  String get trim_partsHeading => 'Sehemu';

  @override
  String get trim_joinAll => 'Unganisha yote tena';

  @override
  String get trim_partsHint =>
      'Bofya sehemu ili kuipa uainishaji mwingine. Kila sehemu inakuwa rekodi.';

  @override
  String trim_listenPart(int n) {
    return 'Sikiliza sehemu ya $n';
  }

  @override
  String get trim_partTakeOut => 'Ondoa';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Ondoa sehemu ya $n';
  }

  @override
  String get trim_partTakeOutThis => 'Ondoa sehemu hii';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'sekunde $n',
      one: 'sekunde 1',
      zero: 'sekunde 0',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Uainishaji mwingine';

  @override
  String get trim_partOtherClassificationHint =>
      'Chagua aina, kategoria ndogo na jinsi usemi ulivyokuwa';

  @override
  String get trim_partOut => 'Imeondolewa';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hifadhi sehemu $count',
      one: 'Hifadhi sehemu 1',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gawanya kuwa rekodi $count?',
      one: 'Gawanya kuwa rekodi 1?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi ya awali inaondoka na sehemu $count zinabaki, kila moja kama rekodi. Kitendo hiki hakiwezi kubatilishwa.',
      one:
          'Rekodi ya awali inaondoka na sehemu inabaki kama rekodi. Kitendo hiki hakiwezi kubatilishwa.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi ya awali inaondoka na sehemu $count zinabaki, kila moja kama rekodi.',
      one: 'Rekodi ya awali inaondoka na sehemu inabaki kama rekodi.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Sehemu zilizoondolewa zinatupwa.',
      one: 'Sehemu iliyoondolewa inatupwa.',
    );
    return '$_temp0 $_temp1 Kitendo hiki hakiwezi kubatilishwa.';
  }

  @override
  String get trim_divide => 'Gawanya';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imegawanywa kuwa rekodi $count',
      one: 'Imegawanywa kuwa rekodi 1',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Mwanzo wa kipande';

  @override
  String get trim_stretchEndDisc => 'Mwisho wa kipande';

  @override
  String get trim_somethingMustRemain => 'Lazima kibaki kipande cha rekodi.';

  @override
  String get trim_dividingDontClose => 'Inagawanya, usifunge kichupo';

  @override
  String get trim_savingDontClose => 'Inahifadhi, usifunge kichupo';

  @override
  String get trim_stillRunning =>
      'Bado haijaisha. Mabadiliko yataonekana hapa yakiwa tayari.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'Uainishaji mbadala wa rekodi hii ni sawa na ule mkuu. Urekebishe kabla ya kugawanya.';

  @override
  String get common_fix => 'Rekebisha';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi ya awali inaondoka, na sehemu $count zinabaki kama rekodi. Kitendo hiki hakiwezi kubatilishwa.',
      one:
          'Rekodi ya awali inaondoka, na sehemu inabaki kama rekodi. Kitendo hiki hakiwezi kubatilishwa.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi ya awali inaondoka, na sehemu $count zinabaki kama rekodi.',
      one: 'Rekodi ya awali inaondoka, na sehemu inabaki kama rekodi.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Sehemu $parts zinatupwa.',
      one: 'Sehemu $parts inatupwa.',
    );
    return '$_temp0 $_temp1 Kitendo hiki hakiwezi kubatilishwa.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Hifadhi sauti?';

  @override
  String get trim_saveVolumeBody =>
      'Rekodi inabadilishwa na mpya, yenye sauti iliyobadilishwa. Kitendo hiki hakiwezi kubatilishwa.';

  @override
  String get trim_volumeSaved => 'Sauti imehifadhiwa';

  @override
  String get trim_notSaved => 'Imeshindikana kuhifadhi.';

  @override
  String get common_see => 'Ona';

  @override
  String trim_recordedOn(String date) {
    return 'ilirekodiwa $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Ingiza Sauti';

  @override
  String get import_introTitle => 'Leta sauti kutoka kifaa';

  @override
  String get import_introNote => 'Utakamilisha maelezo baadaye.';

  @override
  String get import_chooseFiles => 'Chagua faili';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A au OGG · hadi GB 2 kila moja';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inasoma sauti $count…',
      one: 'Inasoma sauti 1…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Inasoma sauti';

  @override
  String get import_selectGenre => 'Chagua Aina';

  @override
  String get import_selectSubcategory => 'Chagua Aina Ndogo';

  @override
  String get import_selectRegister => 'Chagua Rejista';

  @override
  String get import_confirmImport => 'Thibitisha Uingizaji';

  @override
  String get import_analyzing => 'Inachambua faili ya sauti...';

  @override
  String get import_selectFile => 'Chagua faili ya sauti ya kuingiza';

  @override
  String get import_chooseFile => 'Chagua Faili';

  @override
  String get import_accessFailed => 'Haiwezi kufikia faili iliyochaguliwa';

  @override
  String get import_unknownFile => 'Faili isiyojulikana';

  @override
  String get import_importAndSave => 'Ingiza na Uhifadhi';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count',
      one: 'Faili 1',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'faili tupu';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauti $count zimeingizwa',
      one: 'Sauti 1 imeingizwa',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Dondosha faili za sauti ili kuingiza';

  @override
  String get import_dropActive => 'Achia ili kuingiza';

  @override
  String get import_pickFailed => 'Imeshindikana kufungua faili.';

  @override
  String import_writeFailed(String name) {
    return '$name haikuingia.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count hazikufunguka: $names. Tumia MP3, WAV, M4A au OGG.',
      one: 'Faili 1 haikufunguka: $names. Tumia MP3, WAV, M4A au OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Faili $count hazikufunguka: $names. Zihifadhi tena kama WAV ya kawaida au M4A.',
      one: '$names haikufunguka. Ihifadhi tena kama WAV ya kawaida au M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faili $count zilizidi GB 2: $names.',
      one: 'Faili 1 ilizidi GB 2: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Endelea upakiaji uliokatizwa';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) haikumaliza kupakiwa. Endelea kutoka mahali ilipoishia.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) haikumaliza kupakiwa. Chagua tena faili ileile ili kuendelea.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'Hiyo ni faili tofauti. Chagua faili ileile kabisa uliyokuwa ukipakia.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'kutuma kulisimama kwenye $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Chagua tena faili ileile ili kuendelea.';
  }

  @override
  String get recording_pickFileAgain => 'Chagua faili';

  @override
  String import_largeFileWarning(String size) {
    return 'Faili kubwa ($size). Acha kichupo hiki kifunguliwe hadi upakiaji ukamilike.';
  }

  @override
  String get import_dropTitle => 'Buruta sauti hapa';

  @override
  String get import_needsDescription =>
      'Kila sauti inahitaji maelezo kabla ya kutuma.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauti $count za kutuma',
      one: 'Sauti 1 ya kutuma',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Ondoa $name kwenye orodha';
  }

  @override
  String get import_descriptionHint =>
      'Sauti hii inahusu nini, kwa angalau herufi 20';

  @override
  String get import_genreField => 'Aina na kategoria ndogo';

  @override
  String get import_speechField => 'Jinsi usemi ulivyokuwa';

  @override
  String get import_toldByField => 'Aliyesimulia';

  @override
  String get import_chooseLater => 'Chagua baadaye';

  @override
  String get import_dropMore => 'Buruta sauti zaidi hapa';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauti $count',
      one: 'Sauti 1',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'Kila sauti inahitaji maelezo. Bila aina, kategoria ndogo, jinsi usemi ulivyokuwa au aliyesimulia, sauti inapakiwa na kubaki katika «Kinakosekana» hadi ikamilike. Ukigusa «Tuma», sauti zinapakiwa mara moja.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tuma sauti $count',
      one: 'Tuma sauti 1',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Andika sauti hii inahusu nini, kwa angalau herufi 20.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauti $count hazina maelezo.',
      one: 'Sauti 1 haina maelezo.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Imekamilika';

  @override
  String get import_withoutGenre =>
      'Bila aina, sauti inaingia kama «Haijainishwa».';

  @override
  String get import_sameForAll => 'Aina na msimulizi sawa kwa zote';

  @override
  String get sendState_queued => 'Kwenye foleni';

  @override
  String get import_keepTabOpen => 'Usifunge kichupo wakati wa kutuma.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauti $count zimetumwa',
      one: 'Sauti 1 imetumwa',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Ona';

  @override
  String get sendState_notSent => 'Haijatumwa';

  @override
  String import_notSentName(String name) {
    return '$name haikutumwa.';
  }

  @override
  String get moveCategory_title => 'Hamisha Kategoria';

  @override
  String get moveCategory_genre => 'Aina';

  @override
  String get moveCategory_subcategory => 'Aina Ndogo';

  @override
  String get moveCategory_selectSubcategory => 'Chagua aina ndogo';

  @override
  String get cleaning_needsCleaning => 'Inahitaji Usafishaji';

  @override
  String get cleaning_cleaning => 'Inasafisha...';

  @override
  String get cleaning_cleaned => 'Imesafishwa';

  @override
  String get cleaning_cleanFailed => 'Usafishaji Umeshindwa';

  @override
  String get sync_uploading => 'Inapakia...';

  @override
  String sync_pending(int count) {
    return '$count zinasubiri';
  }

  @override
  String get sync_waitingForWifi =>
      'Upakiaji unasubiri Wi-Fi. Zima \"Pakia kupitia Wi-Fi pekee\" ili kutuma kwa data ya simu.';

  @override
  String get profile_photoUpdated => 'Picha ya wasifu imesasishwa';

  @override
  String get profile_editName => 'Hariri jina la kuonyesha';

  @override
  String get profile_nameHint => 'Jina lako';

  @override
  String get profile_nameUpdated => 'Jina limesasishwa';

  @override
  String get profile_uploadingPhoto => 'Inatuma picha';

  @override
  String get profile_photoFailed =>
      'Imeshindikana kubadilisha picha. Jaribu tena.';

  @override
  String profile_version(String version) {
    return 'Toleo $version';
  }

  @override
  String get profile_administration => 'Utawala';

  @override
  String get profile_adminDashboard => 'Dashibodi ya Msimamizi';

  @override
  String get profile_adminSubtitle => 'Miradi na usafishaji';

  @override
  String get profile_account => 'Akaunti';

  @override
  String get profile_logOut => 'Ondoka';

  @override
  String get profile_deleteAccount => 'Futa akaunti';

  @override
  String get profile_deleteAccountTitle => 'Futa akaunti yako?';

  @override
  String get profile_deleteAccountFailed =>
      'Imeshindwa kufuta akaunti. Jaribu tena.';

  @override
  String get profile_deleteAccountWarning =>
      'Kitendo hiki ni cha kudumu na hakiwezi kutenduliwa. Akaunti yako itafutwa, lakini rekodi zako zilizopakiwa zitahifadhiwa kwa miradi ya lugha.';

  @override
  String profile_typeDelete(String word) {
    return 'Andika $word kuthibitisha';
  }

  @override
  String get profile_clearCacheTitle => 'Upate nafasi?';

  @override
  String get profile_clearCacheMessage =>
      'Hufuta kwenye kifaa rekodi zilizokwisha tumwa. Ambazo bado hazijatumwa zinabaki hapa.';

  @override
  String get profile_cacheCleared => 'Nafasi imepatikana';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nafasi imepatikana. Rekodi $count zimebaki, kwa sababu bado hazijatumwa.',
      one: 'Nafasi imepatikana. Rekodi 1 imebaki, kwa sababu bado haijatumwa.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count zimebaki, kwa sababu bado hazijatumwa.',
      one: 'Rekodi 1 imebaki, kwa sababu bado haijatumwa.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count hazikuweza kufutwa. Nafasi hiyo haikupatikana.',
      one: 'Rekodi 1 haikuweza kufutwa. Nafasi hiyo haikupatikana.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Umejiunga na \"$name\"';
  }

  @override
  String get profile_inviteDeclined => 'Mwaliko umekataliwa';

  @override
  String get profile_language => 'Lugha';

  @override
  String profile_lastSync(String time) {
    return 'Usawazishaji wa mwisho: $time';
  }

  @override
  String get profile_send => 'Utumaji';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinasubiri kutumwa',
      one: '$count inasubiri kutumwa',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inatuma rekodi $count',
      one: 'Inatuma rekodi $count',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Zote zimetumwa';

  @override
  String get profile_syncNow => 'Sawazisha Sasa';

  @override
  String get profile_wifiOnly => 'Pakia kupitia Wi-Fi pekee';

  @override
  String get profile_autoRemove => 'Futa kwenye kifaa zilizokwisha tumwa';

  @override
  String get profile_clearCache => 'Futa ili kupata nafasi sasa';

  @override
  String get profile_device => 'Kifaa';

  @override
  String get profile_deviceSpace => 'Nafasi kwenye kifaa';

  @override
  String profile_freeSpace(String size) {
    return '$size zinapatikana';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Rekodi zinatumia $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Nafasi iliyobaki';

  @override
  String get profile_cannotMeasure => 'Haikuweza kupimwa sasa';

  @override
  String get profile_freeUp => 'Futa';

  @override
  String get profile_decline => 'Kataa';

  @override
  String get profile_accept => 'Kubali';

  @override
  String get admin_title => 'Utawala';

  @override
  String get admin_overview => 'Muhtasari';

  @override
  String get admin_projects => 'Miradi';

  @override
  String get admin_cleaning => 'Usafishaji';

  @override
  String get admin_accessRequired => 'Kwa wasimamizi wa jukwaa pekee.';

  @override
  String get admin_offline =>
      'Hakuna intaneti. Nambari zitarudi intaneti ikirudi.';

  @override
  String get admin_statsNotLoaded =>
      'Imeshindwa kupakia nambari. Vuta chini ujaribu tena.';

  @override
  String get admin_projectsNotLoaded =>
      'Imeshindwa kupakia miradi. Vuta chini ujaribu tena.';

  @override
  String get admin_cleaningNotLoaded =>
      'Imeshindwa kupakia foleni ya usafishaji. Vuta chini ujaribu tena.';

  @override
  String get admin_statsNotLoadedWeb => 'Imeshindwa kupakia nambari.';

  @override
  String get admin_projectsNotLoadedWeb => 'Imeshindwa kupakia miradi.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'Imeshindwa kupakia foleni ya usafishaji.';

  @override
  String get admin_totalProjects => 'miradi';

  @override
  String get admin_languages => 'lugha';

  @override
  String get admin_recordings => 'rekodi';

  @override
  String get admin_totalHours => 'zilizorekodiwa kwa jumla';

  @override
  String get admin_activeUsers => 'watu hai';

  @override
  String get admin_projectName => 'Jina';

  @override
  String get admin_projectColumn => 'Mradi';

  @override
  String get admin_projectLanguage => 'Lugha';

  @override
  String get admin_projectMembers => 'Wanachama';

  @override
  String get admin_projectRecordings => 'Rekodi';

  @override
  String get admin_projectDuration => 'Muda';

  @override
  String get admin_projectCreated => 'Iliundwa';

  @override
  String get admin_noProjects => 'Bado hakuna miradi.';

  @override
  String get admin_unknownLanguage => 'Lugha isiyojulikana';

  @override
  String get admin_allProjects => 'Miradi yote';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'miradi $count',
      one: 'mradi 1',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'wanachama $count',
      one: 'mwanachama 1',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekodi $count',
      one: 'rekodi 1',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'hakuna rekodi';

  @override
  String get admin_descriptionOptional => 'Maelezo (si lazima)';

  @override
  String admin_cleanSelected(int count) {
    return 'Safisha Zilizochaguliwa ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Onyesha upya foleni ya usafishaji';

  @override
  String get admin_noCleaningRecordings =>
      'Hakuna rekodi zilizowekwa alama za usafishaji';

  @override
  String get admin_cleanOnComputer =>
      'Fungua kwenye kompyuta ili kusafisha sauti. Hapa unaona foleni.';

  @override
  String get admin_inQueue => 'Kwenye foleni';

  @override
  String get admin_cleaningTitle => 'Kichwa';

  @override
  String get admin_cleaningDuration => 'Muda';

  @override
  String get admin_cleaningSize => 'Ukubwa';

  @override
  String get admin_cleaningFormat => 'Muundo';

  @override
  String get admin_cleaningRecorded => 'Imerekodwa';

  @override
  String get admin_clean => 'Safisha';

  @override
  String get admin_markAll => 'Weka alama zote';

  @override
  String admin_markRecording(String title) {
    return 'Weka alama $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Safisha $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count kwenye foleni';
  }

  @override
  String admin_markedCount(int count) {
    return '$count zimewekwa alama';
  }

  @override
  String get admin_cleaningTriggered => 'Usafishaji umeanzishwa';

  @override
  String get admin_cleaningFailed => 'Imeshindwa kuanzisha usafishaji';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'Nyingine hazikuanza.',
      one: 'Nyingine haikuanza.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Usafishaji umeanzishwa kwa $success kati ya $total rekodi';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date saa $time';
  }

  @override
  String get genre_narrative => 'Simulizi';

  @override
  String get genre_narrativeDesc =>
      'Hadithi, masimulizi, na aina za kusimulia za utamaduni wa mdomo';

  @override
  String get genre_poeticSong => 'Ushairi / Wimbo';

  @override
  String get genre_poeticSongDesc =>
      'Tamaduni za mdomo za muziki na ushairi, ikiwa ni pamoja na nyimbo, maombolezo, na ushairi wa hekima';

  @override
  String get genre_instructional => 'Mafundisho / Kanuni';

  @override
  String get genre_instructionalDesc =>
      'Sheria, ibada, taratibu, na aina za mafundisho';

  @override
  String get genre_oralDiscourse => 'Hotuba ya Mdomo';

  @override
  String get genre_oralDiscourseDesc =>
      'Hotuba, mafundisho, sala, na aina za mazungumzo ya mdomo';

  @override
  String get genre_narrativeShort => 'simulizi';

  @override
  String get genre_poeticSongShort => 'ushairi';

  @override
  String get genre_instructionalShort => 'mafundisho';

  @override
  String get genre_oralDiscourseShort => 'hotuba';

  @override
  String get sub_historicalNarrative => 'Simulizi ya Kihistoria';

  @override
  String get sub_personalAccount => 'Kisa Binafsi / Ushuhuda';

  @override
  String get sub_parable => 'Mfano / Hadithi ya Kufundisha';

  @override
  String get sub_originStory => 'Hadithi ya Asili / Uumbaji';

  @override
  String get sub_legend => 'Hadithi ya Kishujaa';

  @override
  String get sub_visionNarrative => 'Simulizi ya Maono au Ndoto';

  @override
  String get sub_genealogy => 'Nasaba';

  @override
  String get sub_eventReport => 'Ripoti ya Tukio la Hivi Karibuni';

  @override
  String get sub_hymn => 'Wimbo wa Sifa / Ibada';

  @override
  String get sub_lament => 'Maombolezo';

  @override
  String get sub_funeralDirge => 'Wimbo wa Mazishi';

  @override
  String get sub_victorySong => 'Wimbo wa Ushindi / Sherehe';

  @override
  String get sub_loveSong => 'Wimbo wa Mapenzi';

  @override
  String get sub_tauntSong => 'Wimbo wa Kejeli / Dhihaka';

  @override
  String get sub_blessing => 'Baraka';

  @override
  String get sub_curse => 'Laana';

  @override
  String get sub_wisdomPoem => 'Shairi la Hekima / Methali';

  @override
  String get sub_didacticPoetry => 'Ushairi wa Kufundisha';

  @override
  String get sub_legalCode => 'Sheria / Kanuni za Kisheria';

  @override
  String get sub_ritual => 'Ibada / Liturujia';

  @override
  String get sub_procedure => 'Utaratibu / Maagizo';

  @override
  String get sub_listInventory => 'Orodha / Hesabu';

  @override
  String get sub_propheticOracle => 'Unabii / Hotuba ya Kinabii';

  @override
  String get sub_exhortation => 'Mahubiri / Hotuba';

  @override
  String get sub_wisdomTeaching => 'Mafundisho ya Hekima';

  @override
  String get sub_prayer => 'Sala';

  @override
  String get sub_dialogue => 'Mazungumzo';

  @override
  String get sub_epistle => 'Barua / Waraka';

  @override
  String get sub_apocalypticDiscourse => 'Hotuba ya Ufunuo';

  @override
  String get sub_ceremonialSpeech => 'Hotuba ya Sherehe';

  @override
  String get sub_communityMemory => 'Kumbukumbu ya Jumuiya';

  @override
  String get sub_historicalNarrativeDesc =>
      'Masimulizi ya matukio, vita, na wakati muhimu katika historia';

  @override
  String get sub_personalAccountDesc => 'Hadithi binafsi za uzoefu na imani';

  @override
  String get sub_parableDesc =>
      'Hadithi za ishara zinazofundisha masomo ya kimaadili au kiroho';

  @override
  String get sub_originStoryDesc => 'Hadithi kuhusu jinsi mambo yalivyoanza';

  @override
  String get sub_legendDesc =>
      'Masimulizi ya watu wa ajabu na matendo yao makubwa';

  @override
  String get sub_visionNarrativeDesc =>
      'Masimulizi ya maono ya kimungu na ndoto za kinabii';

  @override
  String get sub_genealogyDesc => 'Rekodi za familia na nasaba za mababu';

  @override
  String get sub_eventReportDesc =>
      'Ripoti za matukio ya hivi karibuni katika jumuiya';

  @override
  String get sub_hymnDesc => 'Nyimbo za sifa na ibada kwa Mungu';

  @override
  String get sub_lamentDesc => 'Maneno ya huzuni, maombolezo, na msiba';

  @override
  String get sub_funeralDirgeDesc =>
      'Nyimbo zinazoimbwa wakati wa msiba na mazishi';

  @override
  String get sub_victorySongDesc => 'Nyimbo za kusherehekea ushindi na furaha';

  @override
  String get sub_loveSongDesc => 'Nyimbo za kuonyesha upendo na uaminifu';

  @override
  String get sub_tauntSongDesc =>
      'Nyimbo za kejeli dhidi ya maadui au wasioamini';

  @override
  String get sub_blessingDesc =>
      'Maneno yanayoomba fadhila na ulinzi wa kimungu';

  @override
  String get sub_curseDesc => 'Matamko ya hukumu au matokeo ya kimungu';

  @override
  String get sub_wisdomPoemDesc =>
      'Methali na mashairi yanayotoa hekima ya vitendo';

  @override
  String get sub_didacticPoetryDesc =>
      'Kazi za kishairi zilizoundwa kufundisha na kuelekeza';

  @override
  String get sub_legalCodeDesc => 'Kanuni, sheria, na masharti ya agano';

  @override
  String get sub_ritualDesc => 'Aina za ibada na sherehe takatifu zilizowekwa';

  @override
  String get sub_procedureDesc => 'Maelekezo ya vitendo na hatua kwa hatua';

  @override
  String get sub_listInventoryDesc => 'Orodha, sensa, na rekodi zilizopangwa';

  @override
  String get sub_propheticOracleDesc => 'Ujumbe uliotolewa kwa jina la Mungu';

  @override
  String get sub_exhortationDesc =>
      'Hotuba zinazohimiza hatua ya kimaadili na kiroho';

  @override
  String get sub_wisdomTeachingDesc =>
      'Mafundisho kuhusu kuishi kwa hekima na haki';

  @override
  String get sub_prayerDesc =>
      'Maneno yanayoelekezwa kwa Mungu katika ibada au maombi';

  @override
  String get sub_dialogueDesc => 'Mazungumzo na mabadilishano kati ya watu';

  @override
  String get sub_epistleDesc =>
      'Ujumbe ulioandikwa kwa jumuiya au watu binafsi';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Ufunuo kuhusu nyakati za mwisho na mpango wa Mungu';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Hotuba rasmi za matukio rasmi au matakatifu';

  @override
  String get sub_communityMemoryDesc =>
      'Kumbukumbu za pamoja zinazohifadhi utambulisho wa kikundi';

  @override
  String get register_intimate => 'Wa Karibu Sana';

  @override
  String get register_casual => 'Isiyo Rasmi / Ya Kawaida';

  @override
  String get register_consultative => 'Ya Kushauriana';

  @override
  String get register_formal => 'Rasmi';

  @override
  String get register_ceremonial => 'Ya Sherehe';

  @override
  String get register_elderAuthority => 'Mzee / Mamlaka';

  @override
  String get register_religiousWorship => 'Ya Kidini / Ibada';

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
  String get locale_selectLanguage => 'Lugha';

  @override
  String get filter_all => 'Zote';

  @override
  String get filter_pending => 'Zinasubiri';

  @override
  String get filter_uploaded => 'Zimepakiwa';

  @override
  String get filter_needsCleaning => 'Zinahitaji Usafishaji';

  @override
  String get filter_unclassified => 'Haijainishwa';

  @override
  String get filter_missingDescription => 'Hakuna maelezo';

  @override
  String get detail_duration => 'Muda';

  @override
  String get detail_size => 'Ukubwa';

  @override
  String get detail_cleaning => 'Usafishaji';

  @override
  String get detail_retry => 'Jaribu tena';

  @override
  String get detail_notFlagged => 'Haijawekwa alama';

  @override
  String get action_flagClean => 'Weka Alama Usafishaji';

  @override
  String get action_clearFlag => 'Ondoa Alama';

  @override
  String get projectPage_recordings => 'rekodi';

  @override
  String get projectPage_hoursRecorded => 'saa zilizorekodiwa';

  @override
  String get projectPage_incomplete => 'bila fomu';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekodi $count bila fomu kamili',
      one: 'rekodi 1 bila fomu kamili',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Hai';

  @override
  String get recording_paused => 'Imesimamishwa';

  @override
  String get recording_menuKeepsRecording =>
      'Unaweza kutumia menyu ukiwa unarekodi. Kurekodi kunaendelea.';

  @override
  String get recording_recording => 'Inarekodi';

  @override
  String get recording_tapToRecord => 'Gusa ili Kurekodi';

  @override
  String get recording_sensitivity => 'Unyeti';

  @override
  String get recording_sensitivityLow => 'Chini';

  @override
  String get recording_sensitivityMed => 'Wastani';

  @override
  String get recording_sensitivityHigh => 'Juu';

  @override
  String get recording_stopRecording => 'Simamisha kurekodi';

  @override
  String get recording_stop => 'Simamisha na uhifadhi';

  @override
  String get recording_resume => 'Endelea';

  @override
  String get recording_resumeSpoken => 'Endelea kurekodi';

  @override
  String get recording_minimize => 'Punguza';

  @override
  String get recording_minimizeSpoken =>
      'Punguza. Rekodi inaendelea ukitumia programu';

  @override
  String get recording_pause => 'Simamisha';

  @override
  String get quickRecord_subtitle => 'Ainisha baadaye';

  @override
  String get quickRecord_classifyLater => 'Ainisha baadaye';

  @override
  String get classify_title => 'Ainisha Rekodi';

  @override
  String get classify_action => 'Ainisha';

  @override
  String get classify_success => 'Rekodi imeainishwa';

  @override
  String get classify_register => 'Rejista';

  @override
  String get classify_selectRegister => 'Chagua rejista';

  @override
  String get classify_predominantHeader => 'AINISHO KUU';

  @override
  String get classify_addAlternativeTitle => 'Si wazi? Ongeza ainisho mbadala';

  @override
  String get classify_secondaryNote =>
      'Ni ainisho kuu pekee inayohesabiwa katika jumla ya muda wa aina.';

  @override
  String get classify_secondaryGenre => 'Aina ya pili';

  @override
  String get classify_secondarySubcategory => 'Kitengo kidogo cha pili';

  @override
  String get classify_secondaryRegister => 'Rejista ya pili';

  @override
  String get classify_clearAlternative => 'Futa mbadala';

  @override
  String get recording_removeSecondary => 'Ondoa ainisho mbadala';

  @override
  String get recording_secondaryRemoved => 'Ainisho mbadala imeondolewa';

  @override
  String get recording_secondaryCollisionBanner =>
      'Rekodi hii ina uainishaji msingi na wa pili sawa. Futa wa pili au badilisha msingi ili kusawazisha.';

  @override
  String get recording_clearSecondary => 'Futa wa pili';

  @override
  String get recording_unclassified => 'Haijainishwa';

  @override
  String get recording_unclassifiedDesc => 'Rekodi zinazosubiri kuainishwa';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Huhifadhi rekodi ambazo bado zinasubiri kuainishwa';

  @override
  String get recording_selectMicrophone => 'Maikrofoni';

  @override
  String get recording_builtInMicrophone => 'Chaguomsingi cha kifaa';

  @override
  String get recording_micPermissionNeeded =>
      'Ruhusu maikrofoni ili kuona orodha.';

  @override
  String get recording_micPermissionButton => 'Ruhusu';

  @override
  String get recording_micPermissionDenied =>
      'Maikrofoni imezuiwa katika mipangilio ya kifaa.';

  @override
  String get recording_noDevicesFound =>
      'Hakuna maikrofoni iliyopatikana. Kinabaki chaguomsingi cha kifaa.';

  @override
  String get recording_storageLowWarnTitle => 'Nafasi ni ndogo';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Inatosha kurekodi takriban dakika $minutes.';
  }

  @override
  String get recording_storageRefuseTitle => 'Hakuna nafasi ya kurekodi';

  @override
  String get recording_storageRefuseBody =>
      'Futa kwenye kifaa vitu ambavyo tayari vimetumwa.';

  @override
  String get recording_storageNotNow => 'Si sasa';

  @override
  String get recording_storageFree => 'Pata nafasi';

  @override
  String get recording_storageRecord => 'Rekodi';

  @override
  String get recording_micBlockedTitle => 'Maikrofoni imezuiwa';

  @override
  String get recording_micBlockedBody =>
      'Ruhusu maikrofoni katika mipangilio ya kifaa ili kurekodi.';

  @override
  String get recording_micBlockedOpenSettings => 'Fungua mipangilio';

  @override
  String get recording_storageBandTitle => 'Nafasi ni ndogo.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Inatosha takriban dakika $minutes.',
      zero: 'Chini ya dakika 1 inatosha.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Kurekodi kumesimamishwa kwa sababu ya hifadhi. Maendeleo yako yamehifadhiwa.';

  @override
  String recording_savedAt(String time) {
    return 'Imehifadhiwa saa $time';
  }

  @override
  String get recording_continuedInBackground =>
      'Rekodi iliendelea nyuma ya pazia.';

  @override
  String get recording_cancel => 'Ghairi';

  @override
  String get recording_recoverTitle => 'Rejesha kurekodi kulikoingiliwa?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Tulipata takriban dakika $minutes za sauti kutoka kipindi cha awali.';
  }

  @override
  String get recording_recoverButton => 'Rejesha';

  @override
  String get recording_recoverDiscard => 'Tupa';

  @override
  String get recording_recoverFailedLastSegment =>
      'Sauti fulani karibu na mwisho haikuweza kusomwa na ikarukwa.';

  @override
  String get recording_finishFirst => 'Unarekodi. Maliza kwanza.';

  @override
  String get recording_inProgressNotificationTitle => 'Inarekodi';

  @override
  String get recording_inProgressNotificationBody =>
      'Bofya kurudi kwenye programu';

  @override
  String get recording_finalizing => 'Inakamilisha kurekodi…';

  @override
  String get recording_combiningSegments => 'Inaunganisha sehemu…';

  @override
  String get recording_compressingAudio => 'Inabana sauti…';

  @override
  String get recording_finalizationDegradedHint =>
      'Ubora wa sauti unaweza kupungua.';

  @override
  String get recording_notSavedTitle => 'Imeshindikana kuhifadhi';

  @override
  String get recording_notSavedKept =>
      'Sauti imebaki katika «Za kuhifadhi». Unaweza kuihifadhi kutoka huko.';

  @override
  String get recording_seeKept => 'Tazama Za kuhifadhi';

  @override
  String get recording_nothingKept => 'Hakuna sauti iliyohifadhiwa.';

  @override
  String get recording_recordAnew => 'Rekodi tena';

  @override
  String get recording_micRefusedWeb =>
      'Kivinjari hakikuruhusu kutumia maikrofoni.';

  @override
  String get recording_micRefusedWebHint =>
      'Ruhusu maikrofoni kwenye kufuli kando ya anwani.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Kivinjari hiki hakiwezi kuhifadhi rekodi';

  @override
  String get recording_browserCannotKeepBody =>
      'Ondoka kwenye dirisha la faragha, futa nafasi kwenye kifaa au tumia kivinjari kingine.';

  @override
  String get recording_finalizationFailedBody =>
      'Tulijaribu kurejesha sauti lakini hakuna sehemu zilizopatikana.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'Hatukuweza kumaliza kuchakata rekodi hii. Imehifadhiwa katika rekodi zako ambazo hazijahifadhiwa.';

  @override
  String get recording_finalizationErrorBack => 'Rudi';

  @override
  String get recording_discardAndReturn => 'Tupa na urudi';

  @override
  String get recording_savingRecording => 'Inahifadhi';

  @override
  String get recording_processingYourAudio => 'Inachakata sauti yako';

  @override
  String get recording_dontCloseSaveNext =>
      'Usifunge programu. Fomu itafunguka mara moja.';

  @override
  String get recording_stageShortFinalizing => 'KUKAMILISHA';

  @override
  String get recording_stageShortCombining => 'KUUNGANISHA';

  @override
  String get recording_stageShortCompressing => 'KUBANA';

  @override
  String get recording_savedQualityReduced =>
      'Imehifadhiwa. Huenda sauti imepoteza ubora.';

  @override
  String get recording_savingPleaseWait => 'Inahifadhi rekodi. Subiri kidogo.';

  @override
  String get profile_defaultMicrophone => 'Maikrofoni';

  @override
  String get profile_systemDefault => 'Chaguomsingi cha kifaa';

  @override
  String get profile_browserDefault => 'Chaguo-msingi la kivinjari';

  @override
  String get error_network =>
      'Haiwezi kufikia seva. Tafadhali angalia muunganisho wako wa intaneti na ujaribu tena.';

  @override
  String get error_secureConnection =>
      'Muunganisho salama haukuweza kuanzishwa. Tafadhali jaribu tena baadaye.';

  @override
  String get error_timeout =>
      'Ombi limekwisha muda. Tafadhali angalia muunganisho wako na ujaribu tena.';

  @override
  String get error_invalidCredentials =>
      'Barua pepe au nenosiri si sahihi. Tafadhali jaribu tena.';

  @override
  String get error_userNotFound =>
      'Hakuna akaunti iliyopatikana na anwani hiyo ya barua pepe.';

  @override
  String get error_accountExists => 'Akaunti yenye barua pepe hii tayari ipo.';

  @override
  String get error_emailRequired =>
      'Tafadhali ingiza anwani yako ya barua pepe.';

  @override
  String get error_passwordRequired => 'Tafadhali ingiza nenosiri lako.';

  @override
  String get error_sessionExpired =>
      'Kikao chako kimeisha muda. Tafadhali ingia tena.';

  @override
  String get error_profileLoadFailed =>
      'Haikuweza kupakia wasifu wako. Tafadhali jaribu tena.';

  @override
  String get error_profileUpdateFailed =>
      'Haikuweza kusasisha wasifu wako. Tafadhali jaribu tena.';

  @override
  String get error_imageUploadFailed =>
      'Haikuweza kupakia picha. Tafadhali jaribu tena.';

  @override
  String get error_notAuthenticated =>
      'Hujaingia. Tafadhali ingia na ujaribu tena.';

  @override
  String get error_noPermission => 'Huna ruhusa ya kufanya kitendo hiki.';

  @override
  String get error_generic =>
      'Kuna tatizo limetokea. Tafadhali jaribu tena baadaye.';

  @override
  String get common_close => 'Funga';

  @override
  String get storyteller_title => 'Wasimulizi';

  @override
  String get storyteller_singular => 'Msimulizi';

  @override
  String get storyteller_addNew => 'Ongeza msimulizi';

  @override
  String get storyteller_createTitle => 'Msimulizi mpya';

  @override
  String get storyteller_editTitle => 'Hariri msimulizi';

  @override
  String get storyteller_speakerName => 'Jina';

  @override
  String get storyteller_sex => 'Jinsia';

  @override
  String get storyteller_sexMale => 'Mwanaume';

  @override
  String get storyteller_sexFemale => 'Mwanamke';

  @override
  String get storyteller_age => 'Umri (si lazima)';

  @override
  String get storyteller_location => 'Mahali (si lazima)';

  @override
  String get storyteller_dialect => 'Lahaja (si lazima)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Ninathibitisha kwamba mtu huyu alikubali kurekodiwa, kwa fomu iliyosainiwa au kibali kilichotamkwa na kurekodiwa.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Kabla ya kurekodi, omba kibali cha mtu huyo: fomu iliyosainiwa, au kibali kilichotamkwa kwa sauti na kurekodiwa. Hifadhi rekodi hiyo kwa anayesimamia mradi.';

  @override
  String get storyteller_createRequiresConnection =>
      'Kuunda msimulizi kunahitaji muunganisho wa intaneti.';

  @override
  String get storyteller_deleteTitle => 'Futa msimulizi?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'Rekodi za $name zitabaki bila msimulizi.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Rekodi za $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rekodi $count',
      one: 'rekodi 1',
      zero: 'Bado hakuna rekodi',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Futa msimulizi';

  @override
  String get storyteller_deleted => 'Msimulizi amefutwa';

  @override
  String get storyteller_deleteFailed => 'Imeshindwa kufuta. Jaribu tena.';

  @override
  String get storyteller_selectHint => 'Chagua msimulizi';

  @override
  String get storyteller_required => 'Msimulizi anahitajika';

  @override
  String get storyteller_searchPlaceholder => 'Tafuta wasimulizi';

  @override
  String get storyteller_empty => 'Hakuna wasimulizi bado';

  @override
  String get storyteller_emptyDescription =>
      'Unda msimulizi kwa mradi ili kumpangia rekodi.';

  @override
  String get storyteller_offlineNoCache =>
      'Hakuna intaneti. Wasimulizi wataonekana ukiunganishwa.';

  @override
  String get storyteller_searchByNameOrPlace => 'Tafuta kwa jina au mahali';

  @override
  String get storyteller_recent => 'Wa hivi karibuni';

  @override
  String get storyteller_all => 'Wote';

  @override
  String get storyteller_newOne => 'Msimulizi mpya';

  @override
  String get storyteller_ageValidator => 'Andika umri kati ya 1 na 120.';

  @override
  String get storyteller_howToRecordConsent => 'Jinsi ya kurekodi kibali';

  @override
  String get storyteller_gotIt => 'Nimeelewa';

  @override
  String get storyteller_dialectHint => 'Mf.: Kaingang wa Paraná';

  @override
  String get storyteller_nameHint => 'Mf.: Dona Iraci';

  @override
  String get storyteller_ageHint => 'Mf.: 72';

  @override
  String get storyteller_locationHint => 'Mf.: Rio das Cobras';

  @override
  String get storyteller_saved => 'Msimulizi amehifadhiwa';

  @override
  String storyteller_ageYearsShort(int age) {
    return 'miaka $age';
  }

  @override
  String get filters_sheetTitle => 'Chuja';

  @override
  String filters_removeFilter(String name) {
    return 'Ondoa kichujio $name';
  }

  @override
  String get filters_sectionStatus => 'Hali kwenye kifaa hiki';

  @override
  String get filters_sectionStatusHint =>
      'Huchuja rekodi zilizo tayari kwenye skrini. Hufanya kazi bila mtandao.';

  @override
  String get filters_sectionGenre => 'Aina';

  @override
  String get filters_sectionStoryteller => 'Msimulizi';

  @override
  String get filters_sectionUser => 'Imerekodiwa na';

  @override
  String get filters_sectionPendency => 'Yanayokosekana kwa mujibu wa seva';

  @override
  String get filters_sectionPendencyHint =>
      'Huuliza seva ni rekodi zipi bado zinahitaji maelezo. Inahitaji mtandao.';

  @override
  String get filter_apply => 'Tumia';

  @override
  String get filter_reset => 'Weka upya';

  @override
  String get filter_clearAll => 'Futa zote';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vichujio $countString',
      one: 'Kichujio 1',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Mtumiaji yeyote';

  @override
  String get filter_userSearchHint => 'Tafuta kwa jina au barua pepe';

  @override
  String filter_userYou(String email) {
    return 'Wewe · $email';
  }

  @override
  String get filter_storytellerAll => 'Msimulizi yeyote';

  @override
  String get filter_genreAll => 'Aina yoyote';

  @override
  String get filter_pendencyAll => 'Sehemu yoyote';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Kategoria ndogo ya $genre';
  }

  @override
  String get filters_anySubcategory => 'Yoyote';

  @override
  String get filters_otherStoryteller => 'Mwingine';

  @override
  String get filters_anyStoryteller => 'Yeyote';

  @override
  String get filters_searchOtherStoryteller => 'Tafuta msimulizi mwingine';

  @override
  String get filters_anyone => 'Mtu yeyote';

  @override
  String get filters_onlyNeedsCleaning => 'Zilizowekwa alama ya kusafishwa tu';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ona rekodi $count',
      one: 'Ona rekodi 1',
      zero: 'Ona rekodi $count',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Ona rekodi';

  @override
  String get detail_recordedBy => 'Imerekodiwa na';

  @override
  String get detail_storyteller => 'Msimulizi';

  @override
  String get recording_unknownUser => 'Mtumiaji asiyejulikana';

  @override
  String get common_ok => 'Sawa';

  @override
  String get invite_title => 'Alika mwanachama';

  @override
  String get invite_roleMember => 'Mwanachama';

  @override
  String get invite_roleManager => 'Meneja';

  @override
  String get invite_sendInvite => 'Tuma mwaliko';

  @override
  String get invite_nameOrEmail => 'Jina au barua pepe';

  @override
  String get invite_atLeastTwo => 'Andika angalau herufi 2.';

  @override
  String get invite_nobodyFound =>
      'Hakuna mtu mwenye jina hilo aliye na akaunti kwenye programu.';

  @override
  String get invite_who => 'Nani';

  @override
  String get invite_change => 'Badilisha';

  @override
  String get invite_joinsAs => 'Anajiunga kama';

  @override
  String get invite_managerCan =>
      'Meneja pia anaweza kualika, kuondoa watu kwenye timu na kuhariri mradi.';

  @override
  String get invite_failed => 'Imeshindikana kualika. Jaribu tena.';

  @override
  String get invite_onlyAccounts =>
      'Wanaoonekana ni wenye akaunti kwenye programu tu. Andika angalau herufi 2.';

  @override
  String get recording_recoveryInProgress => 'Inarekebisha…';

  @override
  String get recording_recoveryFailed => 'Urejeshaji umeshindikana';

  @override
  String get recording_recoverySessionNotFound => 'Kipindi hakipatikani';

  @override
  String get recording_recoveryNoAudio => 'Hakuna sauti ya kurekebisha';

  @override
  String get recording_recoveryConcatFailed => 'Imeshindwa kuunganisha';

  @override
  String get a11y_startRecording => 'Anza kurekodi';

  @override
  String get a11y_createProject => 'Unda mradi';

  @override
  String get a11y_playAudio => 'Cheza sauti';

  @override
  String get a11y_pauseAudio => 'Simamisha sauti';

  @override
  String get a11y_minimapScrubber =>
      'Muhtasari wa sauti. Gusa au buruta ili kwenda mahali fulani.';

  @override
  String a11y_tabLabel(String label) {
    return 'Kichupo cha $label';
  }

  @override
  String get profile_adminBadge => 'Msimamizi wa jukwaa';

  @override
  String get profile_setYourName => 'Weka jina lako';

  @override
  String get profile_changePhoto => 'Badilisha picha';

  @override
  String get profile_edit => 'Hariri';

  @override
  String get profile_inviteAcceptFailed => 'Imeshindwa kukubali mwaliko';

  @override
  String get profile_inviteDeclineFailed => 'Imeshindwa kukataa mwaliko';

  @override
  String get profile_typeDeleteWord => 'FUTA';

  @override
  String trim_splitError(String error) {
    return 'Hitilafu katika kugawanya: $error';
  }

  @override
  String get error_serverFailure =>
      'Seva haikuweza kukamilisha ombi. Tafadhali jaribu tena.';

  @override
  String get error_importNoBytes =>
      'Faili hii haina yaliyomo na haiwezi kuagizwa.';

  @override
  String get error_ffmpegProcessingFailed =>
      'Usindikaji wa sauti umeshindikana.';

  @override
  String get error_downloadFailed => 'Upakuaji umeshindikana.';

  @override
  String get projectSettings_noInternet => 'Hakuna intaneti';

  @override
  String get projectSettings_noInternetDescription =>
      'Mradi utafunguka intaneti ikirudi.';

  @override
  String get recording_noAudioAvailable => 'Hakuna sauti inayopatikana';

  @override
  String get recording_noPendingUploads => 'Hakuna kupakia kunakosubiri';

  @override
  String get recording_uploadQueue => 'Foleni ya kupakia';

  @override
  String get recording_previewSelection => 'Hakiki uteuzi';

  @override
  String get recording_stopPreview => 'Simamisha hakiki';

  @override
  String get recording_audioLoadFailed => 'Imeshindwa kupakia sauti';

  @override
  String get status_offlineNotice =>
      'Hakuna intaneti. Kutuma kunaendelea ikirudi.';

  @override
  String get status_noProject => 'Hakuna mradi uliopangwa.';

  @override
  String get status_noProjectSubtitle =>
      'Bado haujaongezwa kwenye mradi wowote. Tafadhali wasiliana na msimamizi wako na subiri kupangwa.';

  @override
  String get a11y_recordingInProgress => 'Rekodi inaendelea, gusa kusitisha';

  @override
  String get a11y_recordingPaused => 'Rekodi imesitishwa, gusa kuendelea';

  @override
  String get recording_audioFileNotFound => 'Faili ya sauti haijapatikana';

  @override
  String trim_segmentRemoved(int index) {
    return 'Sehemu $index — imeondolewa';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Sehemu $index kati ya $total';
  }

  @override
  String get recovery_interruptedTitle => 'Rekodi zilizokatizwa';

  @override
  String recovery_startedAt(String time) {
    return 'Ilianza saa $time';
  }

  @override
  String get recovery_resume => 'Endelea';

  @override
  String get recovery_save => 'Hifadhi';

  @override
  String get recovery_discard => 'Tupa';

  @override
  String get recovery_confirmDiscardTitle => 'Tupa rekodi?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return 'Sauti ya $duration itafutwa kabisa.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count zimekatizwa — gusa ili kuendelea',
      one: 'Rekodi $count imekatizwa — gusa ili kuendelea',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count hazijahifadhiwa',
      one: 'Rekodi $count haijahifadhiwa',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Ya hivi punde · $duration · $time';
  }

  @override
  String get recovery_review => 'Kagua';

  @override
  String get recovery_unsavedTitle => 'Rekodi ambazo hazijahifadhiwa';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count za kukagua',
      one: 'Rekodi $count ya kukagua',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Tupa zote';

  @override
  String get recovery_discardAllTitle => 'Tupa rekodi zote?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count zitafutwa kabisa.',
      one: 'Rekodi $count itafutwa kabisa.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'MPYA';

  @override
  String get recovery_mostRecent => 'Ya hivi punde';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Rekodi $number';
  }

  @override
  String get format_yesterday => 'Jana';

  @override
  String get recovery_backToList => 'Si sasa';

  @override
  String get upload_inProgressNotificationTitle => 'Inapakia rekodi';

  @override
  String get upload_inProgressNotificationBody => 'Inatuma sauti chinichini';

  @override
  String get upload_completeNotificationTitle => 'Upakiaji umekamilika';

  @override
  String get upload_failedNotificationTitle => 'Upakiaji umeshindwa';

  @override
  String get liveActivity_recordingStatus => 'Inarekodi';

  @override
  String get liveActivity_uploadingStatus => 'Inapakia';

  @override
  String get recording_completeFicha => 'Kamilisha maelezo';

  @override
  String get recording_completeFichaTitle => 'Kamilisha maelezo';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sehemu $count bado hazijajazwa. Jaza sasa au urudi baadaye.',
      one: 'Sehemu 1 bado haijajazwa. Jaza sasa au urudi baadaye.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Anza';

  @override
  String get recording_completeFichaContinue => 'Endelea';

  @override
  String get recording_pendencyClassification => 'Haijainishwa';

  @override
  String get recording_pendencyClassificationContext =>
      'Aina na rejista huonyesha hii ni hadithi ya aina gani.';

  @override
  String get recording_pendencyDescription => 'Maelezo ni mafupi mno';

  @override
  String get recording_pendencyDescriptionContext =>
      'Maneno machache kuhusu kinachotokea katika rekodi.';

  @override
  String get recording_pendencyStoryteller => 'Hakuna msimulizi';

  @override
  String get recording_pendencyStorytellerContext =>
      'Ni nani anayesimulia hadithi hii.';

  @override
  String get trim_excludeRange => 'Ondoa sehemu';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'Seva imekataa sauti iliyohaririwa ($reason). Sauti ya awali bado imechapishwa.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'Seva imekataa sauti iliyohaririwa. Sauti ya awali bado imechapishwa.';

  @override
  String get recording_uploadRefusedMessage =>
      'Utumaji umekataliwa. Unaweza kujaribu tena.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'sauti haikufika kwenye seva';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'ukubwa wa sauti haulingani na uliorekodiwa';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'maudhui ya sauti yalifika tofauti na yaliyotumwa';

  @override
  String get recordings_viewAll => 'Zote';

  @override
  String get recordings_viewMissing => 'Kinakosekana';

  @override
  String recordings_viewMissingCount(int count) {
    return 'Kinakosekana · $count';
  }

  @override
  String get recordings_viewWaiting => 'Inasubiri';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Inasubiri · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinasubiri kutumwa',
      one: '$count inasubiri kutumwa',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Jaribu zote tena';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown kati ya rekodi $total',
      one: '$shown kati ya rekodi 1',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Kichujio kimewashwa: $list. Badilisha';
  }

  @override
  String get recordings_filterCleaning => 'zilizowekwa alama ya kusafishwa';

  @override
  String recordings_missingLine(String list) {
    return 'Kinakosekana: $list';
  }

  @override
  String get recordings_missingGenre => 'aina';

  @override
  String get recordings_missingRegister => 'jinsi ilivyosemwa';

  @override
  String get recordings_missingStoryteller => 'msimulizi';

  @override
  String get recordings_missingDescription => 'maelezo';

  @override
  String get recordings_missingOffline =>
      'Unahitaji intaneti kuona kinachokosekana.';

  @override
  String get recordings_missingFailed =>
      'Haikuwezekana kuona kinachokosekana sasa.';

  @override
  String get recordings_seeAll => 'Ona zote';

  @override
  String get recordings_missingRest => 'Unahitaji intaneti kuona vilivyobaki.';

  @override
  String get recordings_missingFailedRest =>
      'Haikuwezekana kuona vilivyobaki sasa.';

  @override
  String get profile_leavePendingTitle => 'Bado kuna rekodi kwenye kifaa hiki';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi $count bado hazijatumwa. Zinabaki hapa na zitaendelea tu utakapoingia tena kwenye kifaa hiki.',
      one:
          'Rekodi 1 bado haijatumwa. Inabaki hapa na itaendelea tu utakapoingia tena kwenye kifaa hiki.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekodi $count bado hazijahifadhiwa. Zinabaki hapa na zitaendelea tu utakapoingia tena kwenye kifaa hiki.',
      one:
          'Rekodi 1 bado haijahifadhiwa. Inabaki hapa na itaendelea tu utakapoingia tena kwenye kifaa hiki.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: 'Rekodi $unsent bado hazijatumwa',
      one: 'Rekodi 1 bado haijatumwa',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved hazijahifadhiwa',
      one: '1 haijahifadhiwa',
    );
    return '$_temp0 na $_temp1. Zinabaki hapa na zitaendelea tu utakapoingia tena kwenye kifaa hiki.';
  }

  @override
  String get profile_leaveAnyway => 'Ondoka hata hivyo';

  @override
  String get paraSalvar_mostRecent => 'ya hivi punde';

  @override
  String get paraSalvar_continue => 'Endelea kurekodi';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'Za kuhifadhi';

  @override
  String get paraSalvar_sentence =>
      'Zinabaki kwenye kifaa hiki hadi useme nani alizisimulia.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Zinabaki kwenye kivinjari hiki hadi useme nani alizisimulia.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tupa rekodi $count?',
      one: 'Tupa rekodi hii?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'Huwezi kutendua hili.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekodi $count zimefutwa',
      one: 'Rekodi imefutwa',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'Kuhusu';

  @override
  String get recording_fileDetails => 'Maelezo ya faili';

  @override
  String get recording_recordedOn => 'Ilirekodiwa tarehe';

  @override
  String get recording_part => 'Sehemu';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index kati ya $count';
  }

  @override
  String get recording_splitOrigin => 'Imegawanywa kutoka';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Pia imeainishwa kama $classification';
  }

  @override
  String get recording_secondClassification => 'Uainishaji mwingine';

  @override
  String get recording_secondChange => 'Badilisha';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Zaidi ya $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Kategoria ndogo';

  @override
  String get recording_spaceKeyHint => 'Kitufe cha nafasi: cheza au sitisha';

  @override
  String get recording_needsTitle => 'Kinakosekana';

  @override
  String get recording_needNameTaken => 'Tayari kuna rekodi yenye jina hili.';

  @override
  String get recording_needDescriptionShort =>
      'Andika zaidi kidogo kwenye maelezo ili kuituma.';

  @override
  String get recording_needSendStopped =>
      'Kutuma kulisimama baada ya majaribio kadhaa.';

  @override
  String get recording_needAudioRefused => 'Mradi haukukubali sauti.';

  @override
  String get recording_needEditedAudioRefused =>
      'Mradi haukukubali sauti iliyohaririwa. Ile ya awali inabaki kwenye mradi.';

  @override
  String get recording_needAudioGone =>
      'Sauti ya rekodi hii haipo tena kwenye kifaa hiki.';

  @override
  String get recording_needSecondaryEqual =>
      'Uainishaji mwingine ni sawa na ule mkuu.';

  @override
  String get recording_needDetailsNotSent =>
      'Mabadiliko ya maelezo hayakutumwa.';

  @override
  String get recording_needRename => 'Badilisha jina';

  @override
  String get recording_needWriteDescription => 'Andika maelezo';

  @override
  String get recording_needRemoveSecondary => 'Ondoa ule mwingine';

  @override
  String get recording_needEditAgain => 'Hariri tena';

  @override
  String get recording_fichaIncomplete => 'Maelezo hayajakamilika';

  @override
  String get recording_fichaSign => 'Maelezo';
}
