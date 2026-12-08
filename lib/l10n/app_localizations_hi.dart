// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'होम';

  @override
  String get nav_record => 'रिकॉर्ड';

  @override
  String get nav_recordings => 'रिकॉर्डिंग्स';

  @override
  String get nav_projects => 'प्रोजेक्ट्स';

  @override
  String get nav_profile => 'प्रोफ़ाइल';

  @override
  String get common_cancel => 'रद्द करें';

  @override
  String get common_resume => 'जारी रखें';

  @override
  String get common_undo => 'पूर्ववत करें';

  @override
  String get common_undoFailed => 'पूर्ववत नहीं हो सका।';

  @override
  String get common_undoKept =>
      'रिकॉर्डिंग वापस आ गई। वह «सहेजने के लिए» में है।';

  @override
  String get common_back => 'वापस';

  @override
  String get common_discard => 'हटाएँ';

  @override
  String get common_save => 'सहेजें';

  @override
  String get common_delete => 'हटाएँ';

  @override
  String get common_remove => 'निकालें';

  @override
  String get common_continue => 'जारी रखें';

  @override
  String get common_next => 'अगला';

  @override
  String get common_retry => 'पुनः प्रयास';

  @override
  String get projectHours_noInternetDescription =>
      'इंटरनेट लौटने पर घंटे दिखाई देंगे।';

  @override
  String get projectHours_loadFailed => 'घंटे लोड नहीं हो सके।';

  @override
  String get projectHours_title => 'उपश्रेणी के अनुसार घंटे';

  @override
  String get projectHours_lead =>
      'हर तरह की कहानी में अब तक कितना रिकॉर्ड हुआ है।';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग',
      one: '1 रिकॉर्डिंग',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'अभी कोई रिकॉर्डिंग नहीं';

  @override
  String get common_move => 'स्थानांतरित करें';

  @override
  String get common_invite => 'आमंत्रित करें';

  @override
  String get common_download => 'डाउनलोड';

  @override
  String get common_clear => 'साफ़ करें';

  @override
  String get common_untitled => 'शीर्षकहीन';

  @override
  String get common_loading => 'लोड हो रहा है';

  @override
  String get common_updating => 'अपडेट हो रहा है';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'आवाज़ें सहेजें। कहानियाँ साझा करें।';

  @override
  String get auth_welcomeBack => 'वापसी पर स्वागत है';

  @override
  String get auth_signInSubtitle =>
      'कहानियाँ संग्रह करना जारी रखने के लिए साइन इन करें।';

  @override
  String get auth_failCredentialsTitle => 'अमान्य ईमेल या पासवर्ड।';

  @override
  String get auth_failCredentialsBody => 'कृपया पुनः प्रयास करें।';

  @override
  String get auth_failNetworkTitle => 'सर्वर तक नहीं पहुँचा जा सका।';

  @override
  String get auth_failNetworkBody =>
      'कृपया अपना इंटरनेट कनेक्शन जाँचें और पुनः प्रयास करें।';

  @override
  String get auth_failTimeoutTitle => 'अनुरोध का समय समाप्त हो गया।';

  @override
  String get auth_failTimeoutBody =>
      'कृपया अपना कनेक्शन जाँचें और पुनः प्रयास करें।';

  @override
  String get auth_failOtherTitle => 'कुछ गड़बड़ हो गई।';

  @override
  String get auth_failOtherBody => 'कृपया बाद में पुनः प्रयास करें।';

  @override
  String get auth_failSignupTitle => 'आपका खाता नहीं बनाया जा सका।';

  @override
  String get auth_failSignupBody => 'अपना विवरण जाँचें और फिर से कोशिश करें।';

  @override
  String get auth_failAccountExistsTitle =>
      'इस ईमेल से एक खाता पहले से मौजूद है।';

  @override
  String get auth_signUpSubtitle => 'कहानी संग्रहकर्ताओं से जुड़ें।';

  @override
  String get auth_backToSignIn => 'साइन इन पर वापस जाएँ';

  @override
  String get auth_emailLabel => 'ईमेल';

  @override
  String get auth_emailHint => 'आपका@ईमेल.com';

  @override
  String get auth_emailRequired => 'कृपया अपना ईमेल दर्ज करें।';

  @override
  String get auth_emailInvalid => 'कृपया एक वैध ईमेल दर्ज करें।';

  @override
  String get auth_passwordLabel => 'पासवर्ड';

  @override
  String get auth_passwordHint => 'कम से कम 8 अक्षर';

  @override
  String get auth_passwordRequired => 'कृपया अपना पासवर्ड दर्ज करें।';

  @override
  String get auth_passwordTooShort => 'कम से कम 8 अक्षर।';

  @override
  String get auth_showPassword => 'दिखाएँ';

  @override
  String get auth_hidePassword => 'छिपाएँ';

  @override
  String get auth_showPasswordLabel => 'पासवर्ड दिखाएँ';

  @override
  String get auth_hidePasswordLabel => 'पासवर्ड छिपाएँ';

  @override
  String get auth_nameLabel => 'नाम';

  @override
  String get auth_nameHint => 'आपका नाम';

  @override
  String get auth_nameRequired => 'कृपया अपना प्रदर्शन नाम दर्ज करें।';

  @override
  String get auth_signIn => 'साइन इन';

  @override
  String get auth_signingIn => 'साइन इन हो रहा है…';

  @override
  String get auth_createAccount => 'खाता बनाएँ';

  @override
  String get auth_creatingAccount => 'खाता बनाया जा रहा है…';

  @override
  String get auth_haveAccountSignIn => 'पहले से खाता है? साइन इन करें';

  @override
  String get auth_forgotPassword => 'पासवर्ड भूल गए';

  @override
  String get auth_forgotPasswordSubtitle => 'हम आपके ईमेल पर एक लिंक भेजेंगे।';

  @override
  String get auth_sendResetLink => 'लिंक भेजें';

  @override
  String get auth_sending => 'भेज रहे हैं…';

  @override
  String get auth_saving => 'सहेज रहे हैं…';

  @override
  String get auth_checkYourEmail => 'अपना ईमेल देखें';

  @override
  String auth_resetEmailSent(String email) {
    return 'हमने $email पर एक लिंक भेजा है।';
  }

  @override
  String get auth_resendEmail => 'पुनः भेजें';

  @override
  String get auth_newPassword => 'नया पासवर्ड';

  @override
  String get auth_resetPasswordSubtitle =>
      'वह पासवर्ड चुनें जिससे आप साइन इन करेंगे।';

  @override
  String get auth_resetPasswordButton => 'पासवर्ड सहेजें';

  @override
  String get auth_resetSuccess => 'अब नए पासवर्ड से साइन इन करें।';

  @override
  String get auth_passwordChanged => 'पासवर्ड बदल गया';

  @override
  String get auth_invalidResetLink => 'यह लिंक अब मान्य नहीं है';

  @override
  String get auth_invalidResetLinkMessage =>
      'यह समाप्त हो गया या पहले ही इस्तेमाल हो चुका है।';

  @override
  String get auth_requestNewLink => 'दूसरा लिंक मांगें';

  @override
  String get auth_deadLinkSign => 'यह काम नहीं किया';

  @override
  String get home_switchProject => 'प्रोजेक्ट बदलें';

  @override
  String home_switchProjectNamed(String name) {
    return 'प्रोजेक्ट $name। प्रोजेक्ट बदलें';
  }

  @override
  String profile_openFor(String name) {
    return '$name की प्रोफ़ाइल';
  }

  @override
  String get home_genres => 'विधाएँ';

  @override
  String get home_latestRecordings => 'हाल की रिकॉर्डिंग';

  @override
  String get home_seeAll => 'सभी देखें';

  @override
  String get home_tableRecording => 'रिकॉर्डिंग';

  @override
  String get home_tableWhen => 'कब';

  @override
  String get home_tableState => 'स्थिति';

  @override
  String get home_inviteAsMember => 'सदस्य के रूप में जुड़ने का निमंत्रण';

  @override
  String get home_inviteAsManager => 'प्रबंधक के रूप में जुड़ने का निमंत्रण';

  @override
  String get home_needsDoing => 'करना बाकी';

  @override
  String get home_toSave => 'सहेजने के लिए';

  @override
  String get home_notSent => 'नहीं भेजा गया';

  @override
  String get home_notFinished => 'भेजना पूरा नहीं हुआ';

  @override
  String get home_resolve => 'हल करें';

  @override
  String get home_incomplete => 'अधूरी जानकारी';

  @override
  String get home_complete => 'पूरा करें';

  @override
  String get home_offline =>
      'इंटरनेट नहीं है। आप जो रिकॉर्ड करेंगे, वह यहीं सुरक्षित रहेगा।';

  @override
  String home_waitingInternet(int count) {
    return '$count इंटरनेट की प्रतीक्षा में';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count Wi-Fi की प्रतीक्षा में';
  }

  @override
  String get home_loadFailed => 'प्रोजेक्ट लोड नहीं हो सका।';

  @override
  String get home_noProject => 'आप अभी किसी प्रोजेक्ट में नहीं हैं';

  @override
  String get home_noProjectAskInvite =>
      'प्रोजेक्ट संभालने वाले व्यक्ति से आपको आमंत्रित करने को कहें।';

  @override
  String get home_noProjectAcceptInvite =>
      'शुरू करने के लिए आमंत्रण स्वीकार करें।';

  @override
  String get home_noProjectCreateOrAsk => 'प्रोजेक्ट बनाएँ या आमंत्रण माँगें।';

  @override
  String get nav_recordOffNoProject =>
      'रिकॉर्ड, बंद: आप अभी किसी प्रोजेक्ट में नहीं हैं';

  @override
  String nav_recordingBand(String time) {
    return 'रिकॉर्ड हो रहा है · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours घंटे, ',
      zero: '',
    );
    return 'रिकॉर्ड हो रहा है, $_temp0$minutes मिनट और $seconds सेकंड। रिकॉर्डिंग पर वापस जाएँ';
  }

  @override
  String get nav_recordingDiscSpoken =>
      'रिकॉर्ड हो रहा है। रिकॉर्डिंग पर वापस जाएँ';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे',
      one: '$count घंटा',
      zero: '0 घंटे',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours और $minutes';
  }

  @override
  String get home_noGenres => 'इस परियोजना में अभी कोई विधा नहीं है।';

  @override
  String get stats_recordings => 'रिकॉर्डिंग्स';

  @override
  String get stats_recorded => 'रिकॉर्ड किया';

  @override
  String get stats_members => 'सदस्य';

  @override
  String get project_switchTitle => 'प्रोजेक्ट बदलें';

  @override
  String get project_viewProject => 'प्रोजेक्ट देखें';

  @override
  String get project_viewProjectHint => 'कथावाचक, टीम और आँकड़े';

  @override
  String get project_projects => 'प्रोजेक्ट्स';

  @override
  String get project_subtitle => 'अपने संग्रह प्रबंधित करें';

  @override
  String get project_noProjectsTitle => 'अभी कोई प्रोजेक्ट नहीं';

  @override
  String get project_noProjectsSubtitle =>
      'मौखिक कहानियाँ संग्रह करना शुरू करने के लिए अपना पहला प्रोजेक्ट बनाएँ।';

  @override
  String get project_newProject => 'नया प्रोजेक्ट';

  @override
  String get project_projectNameRequired => 'प्रोजेक्ट का नाम लिखें।';

  @override
  String get project_description => 'विवरण';

  @override
  String get project_descriptionHint => 'यह प्रोजेक्ट किस बारे में है';

  @override
  String get project_language => 'भाषा';

  @override
  String get project_selectLanguage => 'भाषा चुनें';

  @override
  String get project_createProject => 'प्रोजेक्ट बनाएँ';

  @override
  String get project_languageRequired => 'प्रोजेक्ट की भाषा चुनें।';

  @override
  String get project_created => 'प्रोजेक्ट बन गया';

  @override
  String get project_selectLanguageTitle => 'भाषा';

  @override
  String get project_addLanguageTitle => 'नई भाषा';

  @override
  String get project_addLanguageSubtitle => 'भाषा नहीं मिली? नाम और कोड लिखें।';

  @override
  String get project_languageName => 'नाम';

  @override
  String get project_languageNameRequired => 'भाषा का नाम लिखें।';

  @override
  String get project_languageCode => 'कोड';

  @override
  String get project_languageCodeHint => 'जैसे: kos';

  @override
  String get project_languageCodeHelp => '1 से 3 अक्षर।';

  @override
  String get project_languageCodeRequired => 'कोड लिखें।';

  @override
  String get project_languageCodeTooLong => 'कोड 1 से 3 अक्षरों का होता है।';

  @override
  String get project_addLanguage => 'जोड़ें';

  @override
  String get project_noLanguagesFound => 'इस नाम की कोई भाषा नहीं।';

  @override
  String get project_addNewLanguage => 'दूसरी भाषा जोड़ें';

  @override
  String project_addAsNewLanguage(String query) {
    return '«$query» जोड़ें';
  }

  @override
  String get project_searchLanguages => 'भाषा खोजें';

  @override
  String get projectSettings_updated => 'प्रोजेक्ट अपडेट हुआ';

  @override
  String get projectSettings_edit => 'संपादित करें';

  @override
  String get projectSettings_editTitle => 'प्रोजेक्ट संपादित करें';

  @override
  String get projectSettings_saveFailed =>
      'सहेजा नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get projectSettings_team => 'टीम';

  @override
  String get projectSettings_takeOutTitle => 'टीम से हटाएँ?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name को अब यह प्रोजेक्ट नहीं दिखेगा।';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name टीम से बाहर हो गए';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'हटाया नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get projectSettings_teamEmpty => 'टीम में अभी कोई नहीं है।';

  @override
  String get projectSettings_teamOffline =>
      'इंटरनेट नहीं है। जुड़ने पर टीम दिखेगी।';

  @override
  String get projectSettings_teamLoadFailed => 'टीम लोड नहीं हो सकी।';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (आप)';
  }

  @override
  String get projectSettings_takeOut => 'हटाएँ';

  @override
  String projectSettings_takeOutLabel(String name) {
    return '$name को टीम से हटाएँ';
  }

  @override
  String get projectSettings_inviteSent => 'आमंत्रण सफलतापूर्वक भेजा गया';

  @override
  String get recording_selectGenre => 'विधा चुनें';

  @override
  String get recording_selectRegisterSubtitle => 'बोलने की शैली चुनें';

  @override
  String get recording_recordingStepSubtitle => 'अपनी कहानी रिकॉर्ड करें';

  @override
  String get recording_reviewStep => 'रिकॉर्डिंग की समीक्षा';

  @override
  String get recording_reviewStepSubtitle => 'सुनें और सहेजें';

  @override
  String get recording_noSubcategories => 'कोई उपश्रेणी उपलब्ध नहीं';

  @override
  String get recording_titleHint => 'रिकॉर्डिंग का शीर्षक';

  @override
  String get recording_descriptionHint => 'इस रिकॉर्डिंग का वर्णन करें';

  @override
  String recording_descriptionTooShort(int count) {
    return 'कृपया इस रिकॉर्डिंग का वर्णन कम से कम $count अक्षरों में करें';
  }

  @override
  String get recording_titleRequired => 'शीर्षक खाली नहीं हो सकता';

  @override
  String get recording_title => 'शीर्षक';

  @override
  String get recording_description => 'विवरण';

  @override
  String get recording_editDetails => 'विवरण संपादित करें';

  @override
  String get recording_editAudio => 'ऑडियो संपादित करें';

  @override
  String get recording_name => 'नाम';

  @override
  String recording_narratorChange(String name) {
    return 'कथाकार: $name। बदलें';
  }

  @override
  String get recording_descriptionPlaceholder =>
      'यह रिकॉर्डिंग किस बारे में है';

  @override
  String get recording_nameTaken =>
      'इस नाम की रिकॉर्डिंग पहले से है। कोई दूसरा नाम चुनें।';

  @override
  String get recording_descriptionTooShortToSend =>
      'भेजने के लिए थोड़ा और लिखें।';

  @override
  String get recording_detailsSaved => 'विवरण सहेजे गए';

  @override
  String get recording_saveRecording => 'रिकॉर्डिंग सहेजें';

  @override
  String get recording_discard => 'छोड़ दें';

  @override
  String get recording_discardTitle => 'रिकॉर्डिंग छोड़ दें?';

  @override
  String get recording_discardMessage =>
      'यह रिकॉर्डिंग स्थायी रूप से हटा दी जाएगी।';

  @override
  String get recording_saved => 'रिकॉर्डिंग सहेजी गई';

  @override
  String get saveForm_whoTold => 'किसने सुनाया?';

  @override
  String get saveForm_discard => 'रिकॉर्डिंग हटाएँ';

  @override
  String get saveForm_discarded => 'रिकॉर्डिंग हटाई गई';

  @override
  String get recording_newPartDiscarded => 'नया हिस्सा हटा दिया गया';

  @override
  String get saveForm_later => 'बाद में';

  @override
  String get saveForm_laterSpoken =>
      'बाद में। रिकॉर्डिंग «सहेजने के लिए» में रहेगी';

  @override
  String saveForm_descriptionHint(int count) {
    return 'कम से कम $count अक्षर';
  }

  @override
  String get saveForm_theRecording => 'रिकॉर्डिंग';

  @override
  String saveForm_recordedWhen(String when) {
    return 'रिकॉर्ड की गई $when';
  }

  @override
  String get saveForm_saveAndSend => 'सहेजें और भेजें';

  @override
  String get saveForm_sendsToProject =>
      'सहेजते ही यह सीधे प्रोजेक्ट में जाएगी।';

  @override
  String get saveForm_closeTabHint =>
      'टैब बंद करने पर आप बाद में रिकॉर्डिंग्स में जारी रख सकते हैं।';

  @override
  String saveForm_sendStopped(int percent) {
    return 'भेजना $percent% पर रुक गया। ऑडियो इसी ब्राउज़र में रखा है।';
  }

  @override
  String get saveForm_sendDiscarded => 'भेजना हटाया गया';

  @override
  String get saveForm_savedAndSent => 'रिकॉर्डिंग सहेजी और भेजी गई';

  @override
  String get saveForm_titleTaken =>
      'इस नाम की रिकॉर्डिंग पहले से है। कोई दूसरा नाम चुनें।';

  @override
  String get saveForm_genre => 'विधा';

  @override
  String get saveForm_speech => 'बोली कैसी थी';

  @override
  String saveForm_subcategoryOf(String genre) {
    return '$genre की उपश्रेणी';
  }

  @override
  String get saveForm_incompleteNote =>
      'पूरे वर्गीकरण के बिना, रिकॉर्डिंग आपके पूरा करने तक «कुछ बाकी» में रहती है।';

  @override
  String get saveForm_titleOptional => 'शीर्षक (वैकल्पिक)';

  @override
  String get saveForm_laterWebSpoken =>
      'बाद में। रिकॉर्डिंग इस ब्राउज़र में «सहेजने के लिए» में रहेगी';

  @override
  String get saveForm_other => 'अन्य';

  @override
  String get saveForm_otherPerson => 'कोई और व्यक्ति चुनें';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get saveForm_recordedNow => 'अभी रिकॉर्ड की गई';

  @override
  String saveForm_keptWhen(String when) {
    return '$when रखी गई';
  }

  @override
  String get saveForm_whatAbout => 'यह किस बारे में है?';

  @override
  String get saveForm_whatAboutRecording => 'रिकॉर्डिंग किस बारे में है?';

  @override
  String get saveForm_aboutExample =>
      'जैसे: सेउ जोआकिम को गाँव का स्थानांतरण याद है।';

  @override
  String get recording_fichaComplete => 'विवरण पूरा हुआ';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording। विवरण में बस यही बाकी है।';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording।';
  }

  @override
  String get saveForm_whatGenre => 'कौन सी विधा है?';

  @override
  String saveForm_whatKind(String genre) {
    return '$genre का प्रकार कौन सा है?';
  }

  @override
  String get saveForm_howWasSpeech => 'बोलने का ढंग कैसा था?';

  @override
  String get saveForm_saved => 'सहेजी गई';

  @override
  String get saveForm_laterSavedSpoken =>
      'बाद में। रिकॉर्डिंग पहले ही सहेजी जा चुकी है और «कुछ बाकी» में प्रतीक्षा कर रही है';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'कम से कम $count अक्षर।';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अक्षर बाकी',
      one: '1 अक्षर बाकी',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'रिकॉर्डिंग अपलोड की जा रही है…';

  @override
  String recording_uploadFailed(String error) {
    return 'अपलोड विफल: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'बंद करें';

  @override
  String get recording_notFound => 'रिकॉर्डिंग नहीं मिली';

  @override
  String get recording_gone => 'यह रिकॉर्डिंग अब यहाँ नहीं है।';

  @override
  String get recording_seeRecordings => 'रिकॉर्डिंग देखें';

  @override
  String get recording_splitRecording => 'रिकॉर्डिंग संपादित करें';

  @override
  String get recording_moveCategory => 'श्रेणी बदलें';

  @override
  String get recording_downloadAudio => 'ऑडियो डाउनलोड करें';

  @override
  String get recording_downloadAudioMessage =>
      'ऑडियो फ़ाइल इस डिवाइस पर संग्रहीत नहीं है। क्या आप इसे ट्रिम करने के लिए डाउनलोड करना चाहते हैं?';

  @override
  String get recording_downloadBeforeCutTitle => 'काटने से पहले डाउनलोड करें';

  @override
  String get recording_notOnThisDevice => 'यह रिकॉर्डिंग इस डिवाइस पर नहीं है।';

  @override
  String get common_notNow => 'अभी नहीं';

  @override
  String get recording_audioNotAvailable => 'ऑडियो फ़ाइल उपलब्ध नहीं है';

  @override
  String get recording_deleteTitle => 'रिकॉर्डिंग हटाएँ';

  @override
  String get recording_deleteMessage =>
      'यह रिकॉर्डिंग आपके डिवाइस से स्थायी रूप से हटा दी जाएगी। यदि यह अपलोड की गई है, तो इसे सर्वर से भी हटा दिया जाएगा। यह क्रिया पूर्ववत नहीं की जा सकती।';

  @override
  String get recording_deleteNoPermission =>
      'आपको यह रिकॉर्डिंग हटाने की अनुमति नहीं है';

  @override
  String get recording_deleteFailed => 'रिकॉर्डिंग हटाने में विफल';

  @override
  String get recording_deleteEverywhereTitle => 'हर जगह से हटाएँ?';

  @override
  String get recording_deleteEverywhereMessage =>
      'इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get recording_deleted => 'रिकॉर्डिंग हटा दी गई';

  @override
  String get recording_deleteFailedLocal =>
      'सर्वर से हटाने में विफल। स्थानीय रूप से हटाया जा रहा है।';

  @override
  String get recording_cleaningStatusFailed =>
      'सर्वर पर सफ़ाई स्थिति अपडेट करने में विफल';

  @override
  String get recording_savedOnDeviceOnly =>
      'इस डिवाइस पर सहेजा गया — सर्वर को यह बदलाव अभी तक नहीं मिला है। कनेक्शन लौटने पर यह अपने आप भेज दिया जाएगा।';

  @override
  String get recording_updateNoPermission =>
      'आपको यह रिकॉर्डिंग अपडेट करने की अनुमति नहीं है';

  @override
  String get recording_moveNoPermission =>
      'आपको यह रिकॉर्डिंग स्थानांतरित करने की अनुमति नहीं है';

  @override
  String get recording_movedSuccess =>
      'रिकॉर्डिंग सफलतापूर्वक स्थानांतरित की गई';

  @override
  String get recording_updateFailed => 'सर्वर पर अपडेट करने में विफल';

  @override
  String get recording_exportAudio => 'ऑडियो निर्यात करें';

  @override
  String get recording_exportShareFailed => 'ऑडियो फ़ाइल साझा करने में विफल';

  @override
  String get recording_replaceAudio => 'ऑडियो बदलें';

  @override
  String get recording_menuDownloadAudio => 'ऑडियो डाउनलोड करें';

  @override
  String get recording_menuReplaceAudio => 'ऑडियो बदलें';

  @override
  String get recording_menuMarkCleaning => 'सफ़ाई के लिए चिह्नित करें';

  @override
  String get recording_menuUnmarkCleaning => 'सफ़ाई का चिह्न हटाएँ';

  @override
  String get recording_downloadingAudio => 'ऑडियो डाउनलोड हो रहा है';

  @override
  String get recording_downloadAudioFailed =>
      'ऑडियो डाउनलोड नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get recording_downloadNeedsInternet =>
      'ऑडियो डाउनलोड करने के लिए इंटरनेट चाहिए।';

  @override
  String get recording_markedForCleaning => 'सफ़ाई के लिए चिह्नित';

  @override
  String get recording_replaceTitle => 'ऑडियो बदलें?';

  @override
  String get recording_replaceMessage =>
      'वर्तमान ऑडियो को 24 घंटे के लिए ट्रैश में ले जाया जाएगा और आपके द्वारा चुनी गई फ़ाइल से बदला जाएगा। केवल वही ऑडियो फ़ाइलें उपयोग की जा सकती हैं जिनका प्रारूप मूल से मेल खाता हो।';

  @override
  String get recording_replaceReuploadNotice =>
      'यह रिकॉर्डिंग पहले ही अपलोड हो चुकी है। नई फ़ाइल सर्वर पर इसे बदल देगी।';

  @override
  String get recording_replaceConfirm => 'बदलें';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'मूल फ़ाइल की तरह, एक $format फ़ाइल चुनें।';
  }

  @override
  String get recording_replaceInvalidAudio => 'चयनित ऑडियो फ़ाइल पढ़ नहीं सके';

  @override
  String get recording_replaceSuccess => 'ऑडियो बदल दिया गया';

  @override
  String get recording_replaceForGoodTitle => 'ऑडियो बदलें?';

  @override
  String get recording_replaceForGoodMessage =>
      'प्रोजेक्ट का ऑडियो आपकी चुनी हुई फ़ाइल से बदल दिया जाएगा। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get recording_replaceForGoodConfirm => 'बदलें';

  @override
  String get recording_replaceFailed => 'ऑडियो बदलने में विफल';

  @override
  String get recording_replaceNotAvailableWeb =>
      'ऑडियो बदलने की सुविधा वेब ऐप पर उपलब्ध नहीं है';

  @override
  String get recordings_title => 'रिकॉर्डिंग्स';

  @override
  String get recordings_searchHint => 'खोजें';

  @override
  String get recordings_importAudio => 'ऑडियो आयात करें';

  @override
  String get recordings_filterIdle =>
      'शैली, कथावाचक या रिकॉर्ड करने वाले से फ़िल्टर करें';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़िल्टर, $count फ़िल्टर चालू',
      one: 'फ़िल्टर, 1 फ़िल्टर चालू',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'एक प्रोजेक्ट चुनें';

  @override
  String get recordings_selectProjectSubtitle =>
      'रिकॉर्डिंग्स देखने के लिए एक प्रोजेक्ट चुनें';

  @override
  String get recordings_chooseProject => 'प्रोजेक्ट चुनें';

  @override
  String get recordings_noRecordings => 'अभी कोई रिकॉर्डिंग नहीं';

  @override
  String get recordings_noRecordingsSubtitle =>
      'अपनी पहली कहानी रिकॉर्ड करने के लिए माइक्रोफ़ोन पर टैप करें, या एक ऑडियो फ़ाइल आयात करें।';

  @override
  String get recordings_import => 'आयात करें';

  @override
  String get recordings_emptyProjectTitle =>
      'इस प्रोजेक्ट में अभी कोई रिकॉर्डिंग नहीं है।';

  @override
  String get recordings_emptyProjectHint =>
      'रिकॉर्ड करें या कोई ऑडियो इस स्क्रीन पर खींचें।';

  @override
  String get recordings_offlineFilterTitle => 'ऑफ़लाइन उपलब्ध नहीं';

  @override
  String get recordings_offlineFilterDescription =>
      'कौन-सी रिकॉर्डिंग में अब भी विवरण बाकी हैं, यह सर्वर तय करता है। उन्हें देखने के लिए फिर से कनेक्ट करें, या इस डिवाइस की सारी रिकॉर्डिंग देखने के लिए फ़िल्टर हटाएँ।';

  @override
  String get recordings_filterErrorTitle => 'अभी जाँच नहीं हो सकी';

  @override
  String get recordings_filterErrorDescription =>
      'सर्वर से जवाब नहीं मिला, इसलिए यह नहीं बताया जा सकता कि किन रिकॉर्डिंग में अब भी विवरण बाकी हैं। फिर से कोशिश करें, या इस डिवाइस की सारी रिकॉर्डिंग देखने के लिए फ़िल्टर हटाएँ।';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स',
      one: '1 रिकॉर्डिंग',
      zero: 'कोई रिकॉर्डिंग नहीं',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'डिवाइस पर';

  @override
  String get sendState_sending => 'भेजा जा रहा है';

  @override
  String get sendState_sent => 'भेजी गई';

  @override
  String get sendState_missingDetails => 'विवरण बाकी';

  @override
  String get sendState_paused => 'रुका हुआ';

  @override
  String get sendState_pausedWhileRecording => 'आपके रिकॉर्ड करते समय रुका';

  @override
  String get common_moreActions => 'और कार्रवाइयाँ';

  @override
  String get recordings_noStoryteller => 'कथावाचक नहीं';

  @override
  String get when_now => 'अभी';

  @override
  String when_minutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count घंटे पहले';
  }

  @override
  String get when_today => 'आज';

  @override
  String get when_yesterday => 'कल';

  @override
  String get sendState_needsYou => 'आपकी ज़रूरत है';

  @override
  String sendState_sendingPercent(int percent) {
    return 'भेजा जा रहा है $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'इस रिकॉर्डिंग को अपलोड नहीं किया जा सकता जब तक आप एक लंबा विवरण नहीं जोड़ते।';

  @override
  String get recording_uploadExhaustedMessage =>
      'कई प्रयासों के बाद अपलोड रुक गया। आप फिर से कोशिश कर सकते हैं।';

  @override
  String get recording_uploadStoppedNoNetwork => 'इंटरनेट नहीं था।';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'प्रोजेक्ट ने इसे भेजने नहीं दिया।';

  @override
  String get recording_fileMissingMessage =>
      'इस रिकॉर्डिंग की ऑडियो फ़ाइल अब इस डिवाइस पर नहीं है, इसलिए इसे अपलोड नहीं किया जा सकता।';

  @override
  String get recording_duplicateTitleTitle => 'नाम पहले से उपयोग में है';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'इस प्रोजेक्ट में \"$title\" नाम का ऑडियो पहले से मौजूद है। दूसरा नाम चुनें।';
  }

  @override
  String get recordings_retryFailedUploads => 'अपलोड फिर से आज़माएँ';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स फिर से अपलोड कतार में',
      one: '1 रिकॉर्डिंग फिर से अपलोड कतार में',
      zero: 'फिर से आज़माने के लिए कोई अपलोड नहीं',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'अपलोड को फिर से कतार में नहीं डाला जा सका';

  @override
  String get trim_title => 'रिकॉर्डिंग संपादित करें';

  @override
  String get trim_notFound => 'रिकॉर्डिंग नहीं मिली';

  @override
  String get trim_opening => 'ऑडियो खुल रहा है';

  @override
  String get trim_openFailed => 'इस रिकॉर्डिंग का ऑडियो नहीं खुल सका।';

  @override
  String get trim_leaveQuestion => 'बिना सहेजे बाहर निकलें?';

  @override
  String get trim_leaveBody => 'आपका किया गया कट खो जाएगा।';

  @override
  String get trim_leaveAction => 'बिना सहेजे बाहर निकलें';

  @override
  String get trim_saving => 'सहेजा जा रहा है';

  @override
  String get trim_savingCut => 'कट सहेजा जा रहा है';

  @override
  String get trim_audioUrlNotAvailable =>
      'इस रिकॉर्डिंग का ऑडियो अभी उपलब्ध नहीं है।';

  @override
  String get trim_localNotAvailable =>
      'स्थानीय ऑडियो फ़ाइल उपलब्ध नहीं है। पहले रिकॉर्डिंग डाउनलोड करें।';

  @override
  String get trim_atLeastOneSegment => 'रिकॉर्डिंग का एक भाग बचा रहना चाहिए।';

  @override
  String get trim_segments => 'खंड';

  @override
  String get trim_restoreAll => 'सभी पुनर्स्थापित करें';

  @override
  String get trim_instructions =>
      'विभाजन चिह्न लगाने और इस रिकॉर्डिंग\nको विभाजित करने के लिए ऊपर तरंग पर टैप करें';

  @override
  String get trim_splitting => 'बाँटा जा रहा है';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खंड सहेजें',
      one: '1 खंड सहेजें',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'पहले विभाजन जोड़ें';

  @override
  String get trim_applyBoost => 'आवाज़ लागू करें';

  @override
  String get trim_boostApplied => 'आवाज़ लागू की गई';

  @override
  String trim_savedSegments(int kept, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: 'े',
      one: 'ा',
    );
    String _temp1 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: 'े',
      one: 'ा',
    );
    return '$kept खंड सहेज$_temp0, $removed हटाय$_temp1';
  }

  @override
  String trim_splitInto(int count) {
    return '$count रिकॉर्डिंग्स में विभाजित करें';
  }

  @override
  String get trim_saveChoiceBody =>
      'केवल \"नई रिकॉर्डिंग के रूप में सहेजें\" मूल रिकॉर्डिंग को बनाए रखता है।';

  @override
  String get trim_keepSegmentsSeparate => 'खंडों को अलग रखें';

  @override
  String get trim_saveAsNewRecording => 'नई रिकॉर्डिंग के रूप में सहेजें';

  @override
  String get trim_removeStretch => 'अंश हटाएँ';

  @override
  String get trim_savedAsNewRecording => 'नई रिकॉर्डिंग के रूप में सहेजा गया';

  @override
  String get trim_cutSaved => 'कट सहेजा गया';

  @override
  String get trim_volumeAdjusted => 'आवाज़ ठीक की गई';

  @override
  String get trim_saveCutTitle => 'कट सहेजें';

  @override
  String get trim_saveOver => 'ऊपर ही सहेजें';

  @override
  String get trim_saveOverMeta => 'सिर्फ़ बचा हुआ हिस्सा रहेगा।';

  @override
  String get trim_saveAsNew => 'नई के रूप में सहेजें';

  @override
  String get trim_saveAsNewMeta => 'मूल वैसी ही रहेगी।';

  @override
  String get trim_stretchRemoved => 'अंश हटाया गया';

  @override
  String get trim_saveConfirmTitle => 'परिवर्तन सहेजें?';

  @override
  String get trim_copyFromPrevious => 'पिछले से कॉपी करें';

  @override
  String get trim_volume => 'आवाज़';

  @override
  String get trim_volumeQuieter => 'धीमा';

  @override
  String get trim_volumeNormal => 'सामान्य';

  @override
  String get trim_volumeLouder => 'तेज़';

  @override
  String get trim_cutTitle => 'काटें';

  @override
  String get trim_listen => 'सुनें';

  @override
  String get trim_lookCloser => 'पास से देखें';

  @override
  String get trim_lookCloserGroup => 'तरंग को पास से देखें';

  @override
  String trim_cutStart(String time) {
    return 'शुरुआत $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'बचा $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return '$total में से $kept बचा';
  }

  @override
  String trim_cutEnd(String time) {
    return 'अंत $time';
  }

  @override
  String get trim_cutEndsHint => 'शुरुआत या अंत हटाने के लिए डिस्क खींचें।';

  @override
  String get trim_cutStartDisc => 'शुरुआत: शुरुआत हटाने के लिए खींचें';

  @override
  String get trim_cutEndDisc => 'अंत: अंत हटाने के लिए खींचें';

  @override
  String get trim_takeOutStretch => 'एक अंश हटाएँ';

  @override
  String get trim_divideIntoParts => 'हिस्सों में बाँटें';

  @override
  String trim_stretchStarts(String time) {
    return 'शुरू $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'अंश $time का';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'ख़त्म $time';
  }

  @override
  String get trim_markStretchHint =>
      'हटने वाला अंश चिह्नित करने के लिए दोनों डिस्क खींचें।';

  @override
  String get trim_takeOut => 'अंश हटाएँ';

  @override
  String trim_takenOut(String start, String end) {
    return '$start से $end तक हटाया';
  }

  @override
  String get trim_takeOutAnother => 'एक और अंश हटाएँ';

  @override
  String get trim_stretchTakenHere => 'यहाँ एक अंश हटाया गया';

  @override
  String trim_divisionAt(String time) {
    return '$time पर विभाजन';
  }

  @override
  String trim_partNumber(int n) {
    return 'भाग $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'भाग $n · निकाला गया';
  }

  @override
  String trim_divisionDrag(String time) {
    return '$time पर विभाजन। बदलने के लिए खींचें';
  }

  @override
  String get trim_divideTitle => 'कहाँ बाँटें?';

  @override
  String trim_divideHere(String time) {
    return 'यहाँ बाँटें · $time';
  }

  @override
  String get trim_webWaveHint =>
      'वहाँ से सुनने के लिए तरंग पर क्लिक करें। विभाजन की जगह बदलने के लिए उसे खींचें।';

  @override
  String trim_divideAtTime(String time) {
    return '$time पर बाँटें';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions विभाजन',
      one: '1 विभाजन',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts भाग',
      one: '1 भाग',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'कोई विभाजन नहीं';

  @override
  String get trim_undoLastDivision => 'आख़िरी वाला वापस लें';

  @override
  String get trim_partsTitle => 'भाग';

  @override
  String get trim_partsBack => 'विभाजनों पर वापस';

  @override
  String get trim_partsLead =>
      'हर भाग एक रिकॉर्डिंग बनता है। सुनने या बदलने के लिए किसी एक पर टैप करें।';

  @override
  String get trim_partSameAsRecording => 'रिकॉर्डिंग जैसा ही';

  @override
  String get trim_backToParts => 'भागों पर वापस जाएँ';

  @override
  String trim_sameAsPart(int n) {
    return 'भाग $n जैसा ही';
  }

  @override
  String get trim_applyToAllParts => 'सभी भागों पर लागू करें';

  @override
  String get trim_partDone => 'हो गया';

  @override
  String get trim_partTakenOut => 'निकाला गया: रिकॉर्डिंग नहीं बनेगा';

  @override
  String get trim_partsHeading => 'भाग';

  @override
  String get trim_joinAll => 'सब फिर से जोड़ें';

  @override
  String get trim_partsHint =>
      'किसी भाग को दूसरा वर्गीकरण देने के लिए उस पर क्लिक करें। हर भाग एक रिकॉर्डिंग बनता है।';

  @override
  String trim_listenPart(int n) {
    return 'भाग $n सुनें';
  }

  @override
  String get trim_partTakeOut => 'निकालें';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'भाग $n निकालें';
  }

  @override
  String get trim_partTakeOutThis => 'यह भाग निकालें';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n सेकंड',
      one: '1 सेकंड',
      zero: '0 सेकंड',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'दूसरा वर्गीकरण';

  @override
  String get trim_partOtherClassificationHint =>
      'शैली, उपश्रेणी और बोलने का ढंग चुनें';

  @override
  String get trim_partOut => 'निकाला गया';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भाग सहेजें',
      one: '1 भाग सहेजें',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग में बाँटें?',
      one: '1 रिकॉर्डिंग में बाँटें?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'मूल रिकॉर्डिंग हट जाती है और $count भाग रहते हैं, हर एक अलग रिकॉर्डिंग के रूप में। इसे पूर्ववत नहीं किया जा सकता।',
      one:
          'मूल रिकॉर्डिंग हट जाती है और भाग एक रिकॉर्डिंग के रूप में रहता है। इसे पूर्ववत नहीं किया जा सकता।',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'मूल रिकॉर्डिंग हट जाती है और $count भाग रहते हैं, हर एक अलग रिकॉर्डिंग के रूप में।',
      one: 'मूल रिकॉर्डिंग हट जाती है और भाग एक रिकॉर्डिंग के रूप में रहता है।',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'निकाले गए भाग हटा दिए जाते हैं।',
      one: 'निकाला गया भाग हटा दिया जाता है।',
    );
    return '$_temp0 $_temp1 इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get trim_divide => 'बाँटें';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग में बाँटी गई',
      one: '1 रिकॉर्डिंग में बाँटी गई',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'अंश की शुरुआत';

  @override
  String get trim_stretchEndDisc => 'अंश का अंत';

  @override
  String get trim_somethingMustRemain => 'रिकॉर्डिंग का कुछ हिस्सा बचना चाहिए।';

  @override
  String get trim_dividingDontClose => 'बाँटा जा रहा है, टैब बंद न करें';

  @override
  String get trim_savingDontClose => 'सहेजा जा रहा है, टैब बंद न करें';

  @override
  String get trim_stillRunning =>
      'अभी पूरा नहीं हुआ। बदलाव तैयार होने पर यहाँ दिखेगा।';

  @override
  String get trim_secondaryEqualsPrimary =>
      'इस रिकॉर्डिंग का वैकल्पिक वर्गीकरण मुख्य जैसा ही है। बाँटने से पहले इसे ठीक करें।';

  @override
  String get common_fix => 'ठीक करें';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'मूल हट जाती है, और $count भाग रिकॉर्डिंग के रूप में रहते हैं। इसे पूर्ववत नहीं किया जा सकता।',
      one:
          'मूल हट जाती है, और भाग एक रिकॉर्डिंग के रूप में रहता है। इसे पूर्ववत नहीं किया जा सकता।',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मूल हट जाती है, और $count भाग रिकॉर्डिंग के रूप में रहते हैं।',
      one: 'मूल हट जाती है, और भाग एक रिकॉर्डिंग के रूप में रहता है।',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'भाग $parts हटा दिए जाते हैं।',
      one: 'भाग $parts हटा दिया जाता है।',
    );
    return '$_temp0 $_temp1 इसे पूर्ववत नहीं किया जा सकता।';
  }

  @override
  String get trim_saveVolumeQuestion => 'आवाज़ सहेजें?';

  @override
  String get trim_saveVolumeBody =>
      'रिकॉर्डिंग की जगह बदली हुई आवाज़ वाली एक नई रिकॉर्डिंग आ जाती है। इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String get trim_volumeSaved => 'आवाज़ सहेजी गई';

  @override
  String get trim_notSaved => 'सहेजा नहीं जा सका।';

  @override
  String get common_see => 'देखें';

  @override
  String trim_recordedOn(String date) {
    return '$date को रिकॉर्ड की गई';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'ऑडियो आयात';

  @override
  String get import_introTitle => 'डिवाइस से ऑडियो लाएँ';

  @override
  String get import_introNote => 'विवरण आप बाद में भरेंगे।';

  @override
  String get import_chooseFiles => 'फ़ाइलें चुनें';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A या OGG · प्रत्येक 2 GB तक';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो पढ़े जा रहे हैं…',
      one: '1 ऑडियो पढ़ा जा रहा है…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'ऑडियो पढ़े जा रहे हैं';

  @override
  String get import_selectGenre => 'विधा चुनें';

  @override
  String get import_selectSubcategory => 'उपश्रेणी चुनें';

  @override
  String get import_selectRegister => 'भाषा शैली चुनें';

  @override
  String get import_confirmImport => 'आयात की पुष्टि करें';

  @override
  String get import_analyzing => 'ऑडियो फ़ाइल का विश्लेषण हो रहा है...';

  @override
  String get import_selectFile => 'आयात करने के लिए एक ऑडियो फ़ाइल चुनें';

  @override
  String get import_chooseFile => 'फ़ाइल चुनें';

  @override
  String get import_accessFailed => 'चयनित फ़ाइल तक पहुँच नहीं हो सकी';

  @override
  String get import_unknownFile => 'अज्ञात फ़ाइल';

  @override
  String get import_importAndSave => 'आयात करें और सहेजें';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें',
      one: '1 फ़ाइल',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'खाली फ़ाइल';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो इम्पोर्ट हुए',
      one: '1 ऑडियो इम्पोर्ट हुआ',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'आयात करने के लिए ऑडियो फ़ाइलें छोड़ें';

  @override
  String get import_dropActive => 'आयात के लिए छोड़ें';

  @override
  String get import_pickFailed => 'फ़ाइलें नहीं खुल सकीं।';

  @override
  String import_writeFailed(String name) {
    return '$name शामिल नहीं हुई।';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count फ़ाइलें नहीं खुलीं: $names. MP3, WAV, M4A या OGG इस्तेमाल करें।',
      one: '1 फ़ाइल नहीं खुली: $names. MP3, WAV, M4A या OGG इस्तेमाल करें।',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count फ़ाइलें नहीं खुलीं: $names. इन्हें सामान्य WAV या M4A के रूप में फिर से सहेजें।',
      one: '$names नहीं खुली। इसे सामान्य WAV या M4A के रूप में फिर से सहेजें।',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ाइलें 2 GB से बड़ी थीं: $names.',
      one: '1 फ़ाइल 2 GB से बड़ी थी: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'रुका हुआ अपलोड फिर से शुरू करें';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) का अपलोड पूरा नहीं हुआ। जहाँ रुका था वहीं से जारी रखें।';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) का अपलोड पूरा नहीं हुआ। जारी रखने के लिए वही फ़ाइल फिर से चुनें।';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'यह एक अलग फ़ाइल है। ठीक वही फ़ाइल चुनें जिसे आप अपलोड कर रहे थे।';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'भेजना $percent% पर रुक गया';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. जारी रखने के लिए वही फ़ाइल फिर से चुनें।';
  }

  @override
  String get recording_pickFileAgain => 'फ़ाइल चुनें';

  @override
  String import_largeFileWarning(String size) {
    return 'बड़ी फ़ाइल ($size)। अपलोड पूरा होने तक यह टैब खुला रखें।';
  }

  @override
  String get import_dropTitle => 'ऑडियो यहाँ खींचकर लाएँ';

  @override
  String get import_needsDescription =>
      'भेजने से पहले हर ऑडियो का विवरण ज़रूरी है।';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'भेजने के लिए $count ऑडियो',
      one: 'भेजने के लिए 1 ऑडियो',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return '$name को सूची से हटाएँ';
  }

  @override
  String get import_descriptionHint =>
      'यह ऑडियो किस बारे में है, कम से कम 20 अक्षरों में';

  @override
  String get import_genreField => 'शैली और उपश्रेणी';

  @override
  String get import_speechField => 'बोली कैसी थी';

  @override
  String get import_toldByField => 'किसने सुनाया';

  @override
  String get import_chooseLater => 'बाद में चुनें';

  @override
  String get import_dropMore => 'और ऑडियो यहाँ खींचकर लाएँ';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो',
      one: '1 ऑडियो',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'हर ऑडियो का विवरण ज़रूरी है। शैली, उपश्रेणी, बोली कैसी थी या किसने सुनाया — इनके बिना ऑडियो अपलोड होकर पूरा होने तक «कुछ बाकी» में रहता है। «भेजें» दबाते ही ऑडियो तुरंत अपलोड होते हैं।';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो भेजें',
      one: '1 ऑडियो भेजें',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'लिखें कि यह ऑडियो किस बारे में है, कम से कम 20 अक्षरों में।';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो का विवरण नहीं है।',
      one: '1 ऑडियो का विवरण नहीं है।',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'हो गया';

  @override
  String get import_withoutGenre =>
      'शैली के बिना ऑडियो «अवर्गीकृत» के रूप में जाता है।';

  @override
  String get import_sameForAll => 'सभी के लिए वही शैली और कथावाचक';

  @override
  String get sendState_queued => 'कतार में';

  @override
  String get import_keepTabOpen => 'भेजते समय टैब बंद न करें।';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ऑडियो भेजे गए',
      one: '1 ऑडियो भेजा गया',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'देखें';

  @override
  String get sendState_notSent => 'नहीं भेजा गया';

  @override
  String import_notSentName(String name) {
    return '$name नहीं भेजा गया।';
  }

  @override
  String get moveCategory_title => 'श्रेणी बदलें';

  @override
  String get moveCategory_genre => 'विधा';

  @override
  String get moveCategory_subcategory => 'उपश्रेणी';

  @override
  String get moveCategory_selectSubcategory => 'उपश्रेणी चुनें';

  @override
  String get cleaning_needsCleaning => 'सफ़ाई आवश्यक';

  @override
  String get cleaning_cleaning => 'सफ़ाई हो रही है...';

  @override
  String get cleaning_cleaned => 'सफ़ाई हो गई';

  @override
  String get cleaning_cleanFailed => 'सफ़ाई विफल';

  @override
  String get sync_uploading => 'अपलोड हो रहा है...';

  @override
  String sync_pending(int count) {
    return '$count लंबित';
  }

  @override
  String get sync_waitingForWifi =>
      'अपलोड Wi-Fi का इंतज़ार कर रहे हैं। मोबाइल डेटा से भेजने के लिए \"केवल Wi-Fi पर अपलोड करें\" बंद करें।';

  @override
  String get profile_photoUpdated => 'प्रोफ़ाइल फ़ोटो अपडेट हुई';

  @override
  String get profile_editName => 'प्रदर्शन नाम संपादित करें';

  @override
  String get profile_nameHint => 'आपका नाम';

  @override
  String get profile_nameUpdated => 'नाम अपडेट हुआ';

  @override
  String get profile_uploadingPhoto => 'फ़ोटो भेजी जा रही है';

  @override
  String get profile_photoFailed =>
      'फ़ोटो बदली नहीं जा सकी। फिर से कोशिश करें।';

  @override
  String profile_version(String version) {
    return 'संस्करण $version';
  }

  @override
  String get profile_administration => 'प्रशासन';

  @override
  String get profile_adminDashboard => 'एडमिन डैशबोर्ड';

  @override
  String get profile_adminSubtitle => 'प्रोजेक्ट और सफ़ाई';

  @override
  String get profile_account => 'खाता';

  @override
  String get profile_logOut => 'लॉग आउट';

  @override
  String get profile_deleteAccount => 'खाता हटाएं';

  @override
  String get profile_deleteAccountTitle => 'अपना खाता हटाएं?';

  @override
  String get profile_deleteAccountFailed =>
      'खाता नहीं हटाया जा सका। फिर से कोशिश करें।';

  @override
  String get profile_deleteAccountWarning =>
      'यह क्रिया स्थायी है और इसे पूर्ववत नहीं किया जा सकता। आपका खाता हटा दिया जाएगा, लेकिन आपकी अपलोड की गई रिकॉर्डिंग भाषा परियोजनाओं के लिए संरक्षित रहेंगी।';

  @override
  String profile_typeDelete(String word) {
    return 'पुष्टि के लिए $word टाइप करें';
  }

  @override
  String get profile_clearCacheTitle => 'जगह खाली करें?';

  @override
  String get profile_clearCacheMessage =>
      'भेजी जा चुकी रिकॉर्डिंग्स डिवाइस से हट जाएँगी। जो अभी तक नहीं भेजी गईं, वे यहीं रहेंगी।';

  @override
  String get profile_cacheCleared => 'जगह खाली हो गई';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'जगह खाली हो गई। $count रिकॉर्डिंग्स रह गईं, क्योंकि वे अभी तक नहीं भेजी गई हैं।',
      one:
          'जगह खाली हो गई। 1 रिकॉर्डिंग रह गई, क्योंकि वह अभी तक नहीं भेजी गई है।',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स रह गईं, क्योंकि वे अभी तक नहीं भेजी गई हैं।',
      one: '1 रिकॉर्डिंग रह गई, क्योंकि वह अभी तक नहीं भेजी गई है।',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स हटाई नहीं जा सकीं। वह जगह खाली नहीं हुई।',
      one: '1 रिकॉर्डिंग हटाई नहीं जा सकी। वह जगह खाली नहीं हुई।',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return '\"$name\" में सफलतापूर्वक शामिल हुए';
  }

  @override
  String get profile_inviteDeclined => 'आमंत्रण अस्वीकार किया गया';

  @override
  String get profile_language => 'भाषा';

  @override
  String profile_lastSync(String time) {
    return 'अंतिम सिंक: $time';
  }

  @override
  String get profile_send => 'भेजना';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भेजे जाने की प्रतीक्षा में',
      one: '$count भेजे जाने की प्रतीक्षा में',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग भेजी जा रही हैं',
      one: '$count रिकॉर्डिंग भेजी जा रही है',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'सब भेज दिया गया';

  @override
  String get profile_syncNow => 'अभी सिंक करें';

  @override
  String get profile_wifiOnly => 'केवल Wi-Fi पर अपलोड करें';

  @override
  String get profile_autoRemove => 'भेजी जा चुकी रिकॉर्डिंग डिवाइस से हटाएँ';

  @override
  String get profile_clearCache => 'अभी जगह खाली करें';

  @override
  String get profile_device => 'डिवाइस';

  @override
  String get profile_deviceSpace => 'डिवाइस में जगह';

  @override
  String profile_freeSpace(String size) {
    return '$size खाली';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'रिकॉर्डिंग्स $size जगह लेती हैं';
  }

  @override
  String get profile_freeSpaceUnknown => 'खाली जगह';

  @override
  String get profile_cannotMeasure => 'अभी नापा नहीं जा सका';

  @override
  String get profile_freeUp => 'खाली करें';

  @override
  String get profile_decline => 'अस्वीकार';

  @override
  String get profile_accept => 'स्वीकार';

  @override
  String get admin_title => 'प्रशासन';

  @override
  String get admin_overview => 'अवलोकन';

  @override
  String get admin_projects => 'प्रोजेक्ट्स';

  @override
  String get admin_cleaning => 'सफ़ाई';

  @override
  String get admin_accessRequired => 'केवल प्लेटफ़ॉर्म एडमिन के लिए।';

  @override
  String get admin_offline =>
      'इंटरनेट नहीं है। इंटरनेट लौटने पर आँकड़े लौट आएँगे।';

  @override
  String get admin_statsNotLoaded =>
      'आँकड़े लोड नहीं हो सके। दोबारा कोशिश करने के लिए नीचे खींचें।';

  @override
  String get admin_projectsNotLoaded =>
      'प्रोजेक्ट लोड नहीं हो सके। दोबारा कोशिश करने के लिए नीचे खींचें।';

  @override
  String get admin_cleaningNotLoaded =>
      'सफ़ाई की कतार लोड नहीं हो सकी। दोबारा कोशिश करने के लिए नीचे खींचें।';

  @override
  String get admin_statsNotLoadedWeb => 'आँकड़े लोड नहीं हो सके।';

  @override
  String get admin_projectsNotLoadedWeb => 'प्रोजेक्ट लोड नहीं हो सके।';

  @override
  String get admin_cleaningNotLoadedWeb => 'सफ़ाई की कतार लोड नहीं हो सकी।';

  @override
  String get admin_totalProjects => 'प्रोजेक्ट';

  @override
  String get admin_languages => 'भाषाएँ';

  @override
  String get admin_recordings => 'रिकॉर्डिंग';

  @override
  String get admin_totalHours => 'कुल रिकॉर्ड किया गया';

  @override
  String get admin_activeUsers => 'सक्रिय लोग';

  @override
  String get admin_projectName => 'नाम';

  @override
  String get admin_projectColumn => 'प्रोजेक्ट';

  @override
  String get admin_projectLanguage => 'भाषा';

  @override
  String get admin_projectMembers => 'सदस्य';

  @override
  String get admin_projectRecordings => 'रिकॉर्डिंग्स';

  @override
  String get admin_projectDuration => 'अवधि';

  @override
  String get admin_projectCreated => 'बनाया गया';

  @override
  String get admin_noProjects => 'अभी कोई प्रोजेक्ट नहीं है।';

  @override
  String get admin_unknownLanguage => 'अज्ञात भाषा';

  @override
  String get admin_allProjects => 'सभी प्रोजेक्ट';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रोजेक्ट',
      one: '1 प्रोजेक्ट',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सदस्य',
      one: '1 सदस्य',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग',
      one: '1 रिकॉर्डिंग',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'कोई रिकॉर्डिंग नहीं';

  @override
  String get admin_descriptionOptional => 'विवरण (वैकल्पिक)';

  @override
  String admin_cleanSelected(int count) {
    return 'चयनित साफ़ करें ($count)';
  }

  @override
  String get admin_refreshCleaning => 'सफ़ाई कतार रीफ़्रेश करें';

  @override
  String get admin_noCleaningRecordings =>
      'सफ़ाई के लिए चिह्नित कोई रिकॉर्डिंग नहीं';

  @override
  String get admin_cleanOnComputer =>
      'ऑडियो साफ़ करने के लिए कंप्यूटर पर खोलें। यहाँ आप कतार देखते हैं।';

  @override
  String get admin_inQueue => 'कतार में';

  @override
  String get admin_cleaningTitle => 'शीर्षक';

  @override
  String get admin_cleaningDuration => 'अवधि';

  @override
  String get admin_cleaningSize => 'आकार';

  @override
  String get admin_cleaningFormat => 'प्रारूप';

  @override
  String get admin_cleaningRecorded => 'रिकॉर्ड किया गया';

  @override
  String get admin_clean => 'साफ़ करें';

  @override
  String get admin_markAll => 'सभी चुनें';

  @override
  String admin_markRecording(String title) {
    return '$title चुनें';
  }

  @override
  String admin_cleanRecording(String title) {
    return '$title साफ़ करें';
  }

  @override
  String admin_inQueueCount(int count) {
    return 'कतार में $count';
  }

  @override
  String admin_markedCount(int count) {
    return '$count चुनी गईं';
  }

  @override
  String get admin_cleaningTriggered => 'सफ़ाई शुरू की गई';

  @override
  String get admin_cleaningFailed => 'सफ़ाई शुरू करने में विफल';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'बाकी नहीं।',
      one: 'दूसरी नहीं।',
    );
    return '$started। $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return '$total में से $success रिकॉर्डिंग्स के लिए सफ़ाई शुरू की गई';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date को $time बजे';
  }

  @override
  String get genre_narrative => 'कथा';

  @override
  String get genre_narrativeDesc =>
      'मौखिक परंपरा की कहानियाँ, वृत्तांत और कथात्मक रूप';

  @override
  String get genre_poeticSong => 'काव्य / गीत';

  @override
  String get genre_poeticSongDesc =>
      'भजन, विलाप और ज्ञान काव्य सहित संगीतमय और काव्यात्मक मौखिक परंपराएँ';

  @override
  String get genre_instructional => 'शिक्षाप्रद / नियामक';

  @override
  String get genre_instructionalDesc =>
      'कानून, अनुष्ठान, प्रक्रियाएँ और शिक्षाप्रद रूप';

  @override
  String get genre_oralDiscourse => 'मौखिक प्रवचन';

  @override
  String get genre_oralDiscourseDesc =>
      'भाषण, शिक्षाएँ, प्रार्थनाएँ और विमर्शात्मक मौखिक रूप';

  @override
  String get genre_narrativeShort => 'कथा';

  @override
  String get genre_poeticSongShort => 'काव्य';

  @override
  String get genre_instructionalShort => 'निर्देश';

  @override
  String get genre_oralDiscourseShort => 'प्रवचन';

  @override
  String get sub_historicalNarrative => 'ऐतिहासिक कथा';

  @override
  String get sub_personalAccount => 'व्यक्तिगत वृत्तांत / गवाही';

  @override
  String get sub_parable => 'दृष्टांत कथा / शिक्षाप्रद कहानी';

  @override
  String get sub_originStory => 'उत्पत्ति / सृष्टि कथा';

  @override
  String get sub_legend => 'किंवदंती / वीर कथा';

  @override
  String get sub_visionNarrative => 'दर्शन या स्वप्न कथा';

  @override
  String get sub_genealogy => 'वंशावली';

  @override
  String get sub_eventReport => 'हाल की घटना का विवरण';

  @override
  String get sub_hymn => 'भजन / आराधना गीत';

  @override
  String get sub_lament => 'विलाप';

  @override
  String get sub_funeralDirge => 'शोक गीत';

  @override
  String get sub_victorySong => 'विजय / उत्सव गीत';

  @override
  String get sub_loveSong => 'प्रेम गीत';

  @override
  String get sub_tauntSong => 'उपहास / ताना गीत';

  @override
  String get sub_blessing => 'आशीर्वाद';

  @override
  String get sub_curse => 'शाप';

  @override
  String get sub_wisdomPoem => 'ज्ञान काव्य / कहावत';

  @override
  String get sub_didacticPoetry => 'शिक्षाप्रद काव्य';

  @override
  String get sub_legalCode => 'कानून / विधि संहिता';

  @override
  String get sub_ritual => 'अनुष्ठान / उपासना विधि';

  @override
  String get sub_procedure => 'प्रक्रिया / निर्देश';

  @override
  String get sub_listInventory => 'सूची / वस्तु-सूचि';

  @override
  String get sub_propheticOracle => 'भविष्यवाणी / नबी का वचन';

  @override
  String get sub_exhortation => 'उपदेश / धर्मोपदेश';

  @override
  String get sub_wisdomTeaching => 'ज्ञान शिक्षा';

  @override
  String get sub_prayer => 'प्रार्थना';

  @override
  String get sub_dialogue => 'संवाद';

  @override
  String get sub_epistle => 'पत्र / पत्री';

  @override
  String get sub_apocalypticDiscourse => 'प्रकाशितवाक्य प्रवचन';

  @override
  String get sub_ceremonialSpeech => 'अनुष्ठानिक भाषण';

  @override
  String get sub_communityMemory => 'सामुदायिक स्मृति';

  @override
  String get sub_historicalNarrativeDesc =>
      'इतिहास की घटनाओं, युद्धों और प्रमुख क्षणों के वृत्तांत';

  @override
  String get sub_personalAccountDesc =>
      'व्यक्तिगत अनुभवों और विश्वास की प्रथम-पुरुष कहानियाँ';

  @override
  String get sub_parableDesc =>
      'नैतिक या आध्यात्मिक शिक्षा देने वाली प्रतीकात्मक कहानियाँ';

  @override
  String get sub_originStoryDesc => 'चीज़ों की उत्पत्ति के बारे में कहानियाँ';

  @override
  String get sub_legendDesc => 'उल्लेखनीय लोगों और उनके महान कार्यों की कथाएँ';

  @override
  String get sub_visionNarrativeDesc =>
      'दिव्य दर्शनों और भविष्यवाणी स्वप्नों के वृत्तांत';

  @override
  String get sub_genealogyDesc =>
      'पारिवारिक वंश और पूर्वजों की वंशावली के अभिलेख';

  @override
  String get sub_eventReportDesc => 'समुदाय में हाल की घटनाओं की रिपोर्ट';

  @override
  String get sub_hymnDesc => 'परमेश्वर की स्तुति और आराधना के गीत';

  @override
  String get sub_lamentDesc => 'दुख, शोक और विलाप की अभिव्यक्तियाँ';

  @override
  String get sub_funeralDirgeDesc =>
      'शोक और अंत्येष्टि समारोहों में गाए जाने वाले गीत';

  @override
  String get sub_victorySongDesc => 'विजय और आनंदपूर्ण अवसरों का उत्सव गीत';

  @override
  String get sub_loveSongDesc => 'प्रेम और भक्ति व्यक्त करने वाले गीत';

  @override
  String get sub_tauntSongDesc => 'शत्रुओं या अविश्वासियों पर उपहास के गीत';

  @override
  String get sub_blessingDesc =>
      'दिव्य कृपा और सुरक्षा का आह्वान करने वाले वचन';

  @override
  String get sub_curseDesc => 'न्याय या दिव्य परिणाम की घोषणाएँ';

  @override
  String get sub_wisdomPoemDesc =>
      'व्यावहारिक ज्ञान व्यक्त करने वाली कहावतें और कविताएँ';

  @override
  String get sub_didacticPoetryDesc =>
      'शिक्षा और निर्देश के लिए रची गई काव्य रचनाएँ';

  @override
  String get sub_legalCodeDesc => 'नियम, विधियाँ और वाचा के विनियम';

  @override
  String get sub_ritualDesc => 'उपासना और पवित्र समारोहों के निर्धारित रूप';

  @override
  String get sub_procedureDesc =>
      'चरण-दर-चरण निर्देश और व्यावहारिक दिशानिर्देश';

  @override
  String get sub_listInventoryDesc => 'सूचियाँ, जनगणना और व्यवस्थित अभिलेख';

  @override
  String get sub_propheticOracleDesc => 'परमेश्वर की ओर से दिए गए संदेश';

  @override
  String get sub_exhortationDesc =>
      'नैतिक और आध्यात्मिक कार्रवाई के लिए प्रेरक भाषण';

  @override
  String get sub_wisdomTeachingDesc =>
      'बुद्धिमानी और धार्मिकता से जीने की शिक्षा';

  @override
  String get sub_prayerDesc => 'आराधना या याचना में परमेश्वर को संबोधित वचन';

  @override
  String get sub_dialogueDesc => 'लोगों के बीच बातचीत और संवाद';

  @override
  String get sub_epistleDesc => 'समुदायों या व्यक्तियों को संबोधित लिखित संदेश';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'अंत समय और परमेश्वर की योजना के बारे में प्रकाशन';

  @override
  String get sub_ceremonialSpeechDesc =>
      'आधिकारिक या पवित्र अवसरों के लिए औपचारिक भाषण';

  @override
  String get sub_communityMemoryDesc =>
      'समूह पहचान को संरक्षित करने वाली साझा स्मृतियाँ';

  @override
  String get register_intimate => 'अंतरंग';

  @override
  String get register_casual => 'अनौपचारिक';

  @override
  String get register_consultative => 'परामर्शी';

  @override
  String get register_formal => 'औपचारिक';

  @override
  String get register_ceremonial => 'अनुष्ठानिक';

  @override
  String get register_elderAuthority => 'बुज़ुर्ग/अधिकारी';

  @override
  String get register_religiousWorship => 'धार्मिक/पूजा';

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
  String get locale_selectLanguage => 'भाषा';

  @override
  String get filter_all => 'सभी';

  @override
  String get filter_pending => 'लंबित';

  @override
  String get filter_uploaded => 'अपलोड हो गया';

  @override
  String get filter_needsCleaning => 'सफ़ाई आवश्यक';

  @override
  String get filter_unclassified => 'अवर्गीकृत';

  @override
  String get filter_missingDescription => 'विवरण नहीं है';

  @override
  String get detail_duration => 'अवधि';

  @override
  String get detail_size => 'आकार';

  @override
  String get detail_cleaning => 'सफ़ाई';

  @override
  String get detail_retry => 'पुनः प्रयास';

  @override
  String get detail_notFlagged => 'चिह्नित नहीं';

  @override
  String get action_flagClean => 'सफ़ाई चिह्नित करें';

  @override
  String get action_clearFlag => 'चिह्न हटाएँ';

  @override
  String get projectPage_recordings => 'रिकॉर्डिंग';

  @override
  String get projectPage_hoursRecorded => 'घंटे रिकॉर्ड किए गए';

  @override
  String get projectPage_incomplete => 'बिना विवरण';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग बिना पूरे विवरण के',
      one: '1 रिकॉर्डिंग बिना पूरे विवरण के',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'सक्रिय';

  @override
  String get recording_paused => 'रुका हुआ';

  @override
  String get recording_menuKeepsRecording =>
      'रिकॉर्ड करते हुए आप मेन्यू का उपयोग कर सकते हैं। रिकॉर्डिंग चलती रहती है।';

  @override
  String get recording_recording => 'रिकॉर्डिंग';

  @override
  String get recording_tapToRecord => 'रिकॉर्ड करने के लिए टैप करें';

  @override
  String get recording_sensitivity => 'संवेदनशीलता';

  @override
  String get recording_sensitivityLow => 'कम';

  @override
  String get recording_sensitivityMed => 'मध्यम';

  @override
  String get recording_sensitivityHigh => 'उच्च';

  @override
  String get recording_stopRecording => 'रिकॉर्डिंग बंद करें';

  @override
  String get recording_stop => 'रोकें और सहेजें';

  @override
  String get recording_resume => 'जारी रखें';

  @override
  String get recording_resumeSpoken => 'रिकॉर्डिंग जारी रखें';

  @override
  String get recording_minimize => 'छोटा करें';

  @override
  String get recording_minimizeSpoken =>
      'छोटा करें। ऐप इस्तेमाल करते समय रिकॉर्डिंग चलती रहती है';

  @override
  String get recording_pause => 'रोकें';

  @override
  String get quickRecord_subtitle => 'बाद में वर्गीकृत करें';

  @override
  String get quickRecord_classifyLater => 'बाद में वर्गीकृत करें';

  @override
  String get classify_title => 'रिकॉर्डिंग वर्गीकृत करें';

  @override
  String get classify_action => 'वर्गीकृत करें';

  @override
  String get classify_success => 'रिकॉर्डिंग वर्गीकृत हो गई';

  @override
  String get classify_register => 'रजिस्टर';

  @override
  String get classify_selectRegister => 'रजिस्टर चुनें';

  @override
  String get classify_predominantHeader => 'प्रमुख वर्गीकरण';

  @override
  String get classify_addAlternativeTitle =>
      'अस्पष्ट है? वैकल्पिक वर्गीकरण जोड़ें';

  @override
  String get classify_secondaryNote =>
      'शैली समय योग में केवल प्रमुख वर्गीकरण ही गिना जाता है।';

  @override
  String get classify_secondaryGenre => 'द्वितीयक शैली';

  @override
  String get classify_secondarySubcategory => 'द्वितीयक उपश्रेणी';

  @override
  String get classify_secondaryRegister => 'द्वितीयक रजिस्टर';

  @override
  String get classify_clearAlternative => 'वैकल्पिक साफ़ करें';

  @override
  String get recording_removeSecondary => 'वैकल्पिक वर्गीकरण हटाएँ';

  @override
  String get recording_secondaryRemoved => 'वैकल्पिक वर्गीकरण हटा दिया गया';

  @override
  String get recording_secondaryCollisionBanner =>
      'इस रिकॉर्डिंग की प्राथमिक और द्वितीयक वर्गीकरण समान हैं। समन्वयित करने के लिए द्वितीयक को साफ करें या प्राथमिक को बदलें।';

  @override
  String get recording_clearSecondary => 'द्वितीयक साफ करें';

  @override
  String get recording_unclassified => 'अवर्गीकृत';

  @override
  String get recording_unclassifiedDesc =>
      'वर्गीकरण की प्रतीक्षा में रिकॉर्डिंग्स';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'उन रिकॉर्डिंग्स को रखता है जो अब भी वर्गीकरण की प्रतीक्षा में हैं';

  @override
  String get recording_selectMicrophone => 'माइक्रोफ़ोन';

  @override
  String get recording_builtInMicrophone => 'डिवाइस डिफ़ॉल्ट';

  @override
  String get recording_micPermissionNeeded =>
      'सूची देखने के लिए माइक्रोफ़ोन की अनुमति दें।';

  @override
  String get recording_micPermissionButton => 'अनुमति दें';

  @override
  String get recording_micPermissionDenied =>
      'माइक्रोफ़ोन डिवाइस की सेटिंग्स में अवरुद्ध है।';

  @override
  String get recording_noDevicesFound =>
      'कोई माइक्रोफ़ोन नहीं मिला। डिवाइस का डिफ़ॉल्ट ही रहेगा।';

  @override
  String get recording_storageLowWarnTitle => 'जगह कम है';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'लगभग $minutes मिनट की रिकॉर्डिंग आ सकती है।';
  }

  @override
  String get recording_storageRefuseTitle => 'रिकॉर्ड करने की जगह नहीं है';

  @override
  String get recording_storageRefuseBody =>
      'डिवाइस से वह हटाएँ जो पहले ही भेजा जा चुका है।';

  @override
  String get recording_storageNotNow => 'अभी नहीं';

  @override
  String get recording_storageFree => 'जगह खाली करें';

  @override
  String get recording_storageRecord => 'रिकॉर्ड करें';

  @override
  String get recording_micBlockedTitle => 'माइक्रोफ़ोन बंद है';

  @override
  String get recording_micBlockedBody =>
      'रिकॉर्ड करने के लिए डिवाइस की सेटिंग में माइक्रोफ़ोन की अनुमति दें।';

  @override
  String get recording_micBlockedOpenSettings => 'सेटिंग खोलें';

  @override
  String get recording_storageBandTitle => 'जगह कम है।';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'लगभग $minutes मिनट आ सकते हैं।',
      zero: '1 मिनट से कम आ सकता है।',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'स्टोरेज समाप्त होने के कारण रिकॉर्डिंग रुकी। आपकी प्रगति सहेज ली गई है।';

  @override
  String recording_savedAt(String time) {
    return '$time पर सहेजा गया';
  }

  @override
  String get recording_continuedInBackground =>
      'रिकॉर्डिंग पृष्ठभूमि में जारी रही।';

  @override
  String get recording_cancel => 'रद्द करें';

  @override
  String get recording_recoverTitle => 'बाधित रिकॉर्डिंग पुनर्प्राप्त करें?';

  @override
  String recording_recoverBody(int minutes) {
    return 'हमें पिछले सत्र से लगभग $minutes मिनट का ऑडियो मिला।';
  }

  @override
  String get recording_recoverButton => 'पुनर्प्राप्त करें';

  @override
  String get recording_recoverDiscard => 'हटाएँ';

  @override
  String get recording_recoverFailedLastSegment =>
      'अंत के निकट का कुछ ऑडियो पढ़ा नहीं जा सका और छोड़ दिया गया।';

  @override
  String get recording_finishFirst =>
      'आप रिकॉर्ड कर रहे हैं। पहले इसे पूरा करें।';

  @override
  String get recording_inProgressNotificationTitle => 'रिकॉर्डिंग जारी है';

  @override
  String get recording_inProgressNotificationBody =>
      'ऐप पर लौटने के लिए टैप करें';

  @override
  String get recording_finalizing => 'रिकॉर्डिंग समाप्त की जा रही है…';

  @override
  String get recording_combiningSegments => 'खंडों को मिलाया जा रहा है…';

  @override
  String get recording_compressingAudio => 'ऑडियो संपीड़ित किया जा रहा है…';

  @override
  String get recording_finalizationDegradedHint =>
      'ऑडियो गुणवत्ता कम हो सकती है।';

  @override
  String get recording_notSavedTitle => 'सहेजा नहीं जा सका';

  @override
  String get recording_notSavedKept =>
      'ऑडियो «सहेजने के लिए» में रखा है। आप इसे वहाँ से सहेज सकते हैं।';

  @override
  String get recording_seeKept => '«सहेजने के लिए» देखें';

  @override
  String get recording_nothingKept => 'कोई ऑडियो नहीं रखा गया।';

  @override
  String get recording_recordAnew => 'फिर से रिकॉर्ड करें';

  @override
  String get recording_micRefusedWeb =>
      'ब्राउज़र ने माइक्रोफ़ोन इस्तेमाल नहीं करने दिया।';

  @override
  String get recording_micRefusedWebHint =>
      'पते के पास बने ताले में माइक्रोफ़ोन की अनुमति दें।';

  @override
  String get recording_browserCannotKeepTitle =>
      'यह ब्राउज़र रिकॉर्डिंग सहेज नहीं सकता';

  @override
  String get recording_browserCannotKeepBody =>
      'निजी विंडो से बाहर आएँ, डिवाइस में जगह खाली करें या कोई दूसरा ब्राउज़र इस्तेमाल करें।';

  @override
  String get recording_finalizationFailedBody =>
      'हमने ऑडियो पुनर्प्राप्त करने का प्रयास किया लेकिन कोई खंड उपलब्ध नहीं था।';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'हम इस रिकॉर्डिंग की प्रोसेसिंग पूरी नहीं कर सके। यह आपकी बिना सहेजी रिकॉर्डिंग में रखी है।';

  @override
  String get recording_finalizationErrorBack => 'वापस';

  @override
  String get recording_discardAndReturn => 'त्यागें और लौटें';

  @override
  String get recording_savingRecording => 'सहेजा जा रहा है';

  @override
  String get recording_processingYourAudio => 'आपका ऑडियो प्रोसेस हो रहा है';

  @override
  String get recording_dontCloseSaveNext =>
      'ऐप बंद न करें। इसके बाद फ़ॉर्म खुलेगा।';

  @override
  String get recording_stageShortFinalizing => 'समापन';

  @override
  String get recording_stageShortCombining => 'संयोजन';

  @override
  String get recording_stageShortCompressing => 'संपीड़न';

  @override
  String get recording_savedQualityReduced =>
      'सहेज ली गई। हो सकता है आवाज़ की गुणवत्ता घट गई हो।';

  @override
  String get recording_savingPleaseWait =>
      'रिकॉर्डिंग सहेजी जा रही है। थोड़ा रुकें।';

  @override
  String get profile_defaultMicrophone => 'माइक्रोफ़ोन';

  @override
  String get profile_systemDefault => 'डिवाइस डिफ़ॉल्ट';

  @override
  String get profile_browserDefault => 'ब्राउज़र डिफ़ॉल्ट';

  @override
  String get error_network =>
      'सर्वर तक नहीं पहुँचा जा सका। कृपया अपना इंटरनेट कनेक्शन जाँचें और पुनः प्रयास करें।';

  @override
  String get error_secureConnection =>
      'सुरक्षित कनेक्शन स्थापित नहीं हो सका। कृपया बाद में पुनः प्रयास करें।';

  @override
  String get error_timeout =>
      'अनुरोध का समय समाप्त हो गया। कृपया अपना कनेक्शन जाँचें और पुनः प्रयास करें।';

  @override
  String get error_invalidCredentials =>
      'अमान्य ईमेल या पासवर्ड। कृपया पुनः प्रयास करें।';

  @override
  String get error_userNotFound => 'इस ईमेल पते से कोई खाता नहीं मिला।';

  @override
  String get error_accountExists => 'इस ईमेल से पहले से एक खाता मौजूद है।';

  @override
  String get error_emailRequired => 'कृपया अपना ईमेल पता दर्ज करें।';

  @override
  String get error_passwordRequired => 'कृपया अपना पासवर्ड दर्ज करें।';

  @override
  String get error_sessionExpired =>
      'आपका सत्र समाप्त हो गया है। कृपया पुनः साइन इन करें।';

  @override
  String get error_profileLoadFailed =>
      'आपकी प्रोफ़ाइल लोड नहीं हो सकी। कृपया पुनः प्रयास करें।';

  @override
  String get error_profileUpdateFailed =>
      'आपकी प्रोफ़ाइल अपडेट नहीं हो सकी। कृपया पुनः प्रयास करें।';

  @override
  String get error_imageUploadFailed =>
      'छवि अपलोड नहीं हो सकी। कृपया पुनः प्रयास करें।';

  @override
  String get error_notAuthenticated =>
      'आप साइन इन नहीं हैं। कृपया लॉग इन करें और पुनः प्रयास करें।';

  @override
  String get error_noPermission => 'आपको यह कार्य करने की अनुमति नहीं है।';

  @override
  String get error_generic =>
      'कुछ गड़बड़ हो गई। कृपया बाद में पुनः प्रयास करें।';

  @override
  String get common_close => 'बंद करें';

  @override
  String get storyteller_title => 'कथाकार';

  @override
  String get storyteller_singular => 'कथाकार';

  @override
  String get storyteller_addNew => 'कथाकार जोड़ें';

  @override
  String get storyteller_createTitle => 'नया कथाकार';

  @override
  String get storyteller_editTitle => 'कथाकार संपादित करें';

  @override
  String get storyteller_speakerName => 'नाम';

  @override
  String get storyteller_sex => 'लिंग';

  @override
  String get storyteller_sexMale => 'पुरुष';

  @override
  String get storyteller_sexFemale => 'महिला';

  @override
  String get storyteller_age => 'आयु (वैकल्पिक)';

  @override
  String get storyteller_location => 'स्थान (वैकल्पिक)';

  @override
  String get storyteller_dialect => 'बोली (वैकल्पिक)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'मेरी पुष्टि है कि इस व्यक्ति ने रिकॉर्ड किए जाने की सहमति दी है, हस्ताक्षरित प्रपत्र से या बोलकर रिकॉर्ड की गई सहमति से।';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'रिकॉर्ड करने से पहले व्यक्ति की सहमति माँगें: हस्ताक्षरित प्रपत्र, या ज़ोर से बोलकर रिकॉर्ड की गई सहमति। यह रिकॉर्ड परियोजना की देखभाल करने वाले के पास रखें।';

  @override
  String get storyteller_createRequiresConnection =>
      'कथाकार बनाने के लिए इंटरनेट कनेक्शन की आवश्यकता है।';

  @override
  String get storyteller_deleteTitle => 'कथाकार हटाएं?';

  @override
  String storyteller_deleteMessage(String name) {
    return '$name की रिकॉर्डिंग बिना कथाकार के रह जाएंगी।';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return '$name की रिकॉर्डिंग';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग',
      one: '1 रिकॉर्डिंग',
      zero: 'अभी कोई रिकॉर्डिंग नहीं',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'कथाकार हटाएं';

  @override
  String get storyteller_deleted => 'कथाकार हटा दिया गया';

  @override
  String get storyteller_deleteFailed =>
      'हटाया नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get storyteller_selectHint => 'कथाकार चुनें';

  @override
  String get storyteller_required => 'कथाकार आवश्यक है';

  @override
  String get storyteller_searchPlaceholder => 'कथाकार खोजें';

  @override
  String get storyteller_empty => 'अभी तक कोई कथाकार नहीं';

  @override
  String get storyteller_emptyDescription =>
      'रिकॉर्डिंग को सौंपने के लिए प्रोजेक्ट हेतु एक कथाकार बनाएं।';

  @override
  String get storyteller_offlineNoCache =>
      'इंटरनेट नहीं है। जुड़ने पर कथावाचक दिखेंगे।';

  @override
  String get storyteller_searchByNameOrPlace => 'नाम या जगह से खोजें';

  @override
  String get storyteller_recent => 'हाल के';

  @override
  String get storyteller_all => 'सभी';

  @override
  String get storyteller_newOne => 'नया कथावाचक';

  @override
  String get storyteller_ageValidator => '1 और 120 के बीच आयु लिखें।';

  @override
  String get storyteller_howToRecordConsent => 'सहमति कैसे दर्ज करें';

  @override
  String get storyteller_gotIt => 'समझ गया';

  @override
  String get storyteller_dialectHint => 'जैसे: पाराना की काइंगांग';

  @override
  String get storyteller_nameHint => 'जैसे: Dona Iraci';

  @override
  String get storyteller_ageHint => 'जैसे: 72';

  @override
  String get storyteller_locationHint => 'जैसे: Rio das Cobras';

  @override
  String get storyteller_saved => 'कथाकार सहेजा गया';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age वर्ष';
  }

  @override
  String get filters_sheetTitle => 'फ़िल्टर';

  @override
  String filters_removeFilter(String name) {
    return 'फ़िल्टर $name हटाएं';
  }

  @override
  String get filters_sectionStatus => 'इस डिवाइस पर स्थिति';

  @override
  String get filters_sectionStatusHint =>
      'स्क्रीन पर पहले से मौजूद रिकॉर्डिंग को छाँटता है। ऑफ़लाइन भी काम करता है।';

  @override
  String get filters_sectionGenre => 'शैली';

  @override
  String get filters_sectionStoryteller => 'कथाकार';

  @override
  String get filters_sectionUser => 'द्वारा रिकॉर्ड';

  @override
  String get filters_sectionPendency => 'सर्वर के अनुसार क्या बाकी है';

  @override
  String get filters_sectionPendencyHint =>
      'सर्वर से पूछता है कि किन रिकॉर्डिंग में अब भी विवरण बाकी हैं। इसके लिए कनेक्शन चाहिए।';

  @override
  String get filter_apply => 'लागू करें';

  @override
  String get filter_reset => 'रीसेट करें';

  @override
  String get filter_clearAll => 'सभी साफ़ करें';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString फ़िल्टर',
      one: '1 फ़िल्टर',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'कोई भी उपयोगकर्ता';

  @override
  String get filter_userSearchHint => 'नाम या ईमेल से खोजें';

  @override
  String filter_userYou(String email) {
    return 'आप · $email';
  }

  @override
  String get filter_storytellerAll => 'कोई भी कथाकार';

  @override
  String get filter_genreAll => 'कोई भी शैली';

  @override
  String get filter_pendencyAll => 'कोई भी विवरण';

  @override
  String filters_subcategoryOf(String genre) {
    return '$genre की उपश्रेणी';
  }

  @override
  String get filters_anySubcategory => 'कोई भी';

  @override
  String get filters_otherStoryteller => 'अन्य';

  @override
  String get filters_anyStoryteller => 'कोई भी';

  @override
  String get filters_searchOtherStoryteller => 'दूसरा कथावाचक खोजें';

  @override
  String get filters_anyone => 'कोई भी व्यक्ति';

  @override
  String get filters_onlyNeedsCleaning => 'केवल सफ़ाई के लिए चिह्नित';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग देखें',
      one: '1 रिकॉर्डिंग देखें',
      zero: '$count रिकॉर्डिंग देखें',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'रिकॉर्डिंग देखें';

  @override
  String get detail_recordedBy => 'द्वारा रिकॉर्ड';

  @override
  String get detail_storyteller => 'कथाकार';

  @override
  String get recording_unknownUser => 'अज्ञात उपयोगकर्ता';

  @override
  String get common_ok => 'ठीक है';

  @override
  String get invite_title => 'सदस्य आमंत्रित करें';

  @override
  String get invite_roleMember => 'सदस्य';

  @override
  String get invite_roleManager => 'प्रबंधक';

  @override
  String get invite_sendInvite => 'आमंत्रण भेजें';

  @override
  String get invite_nameOrEmail => 'नाम या ईमेल';

  @override
  String get invite_atLeastTwo => 'कम से कम 2 अक्षर लिखें।';

  @override
  String get invite_nobodyFound =>
      'इस नाम वाले किसी का भी ऐप में खाता नहीं है।';

  @override
  String get invite_who => 'कौन';

  @override
  String get invite_change => 'बदलें';

  @override
  String get invite_joinsAs => 'किस रूप में जुड़ें';

  @override
  String get invite_managerCan =>
      'प्रबंधक आमंत्रित भी कर सकता है, टीम से हटा सकता है और परियोजना बदल सकता है।';

  @override
  String get invite_failed => 'आमंत्रित नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get invite_onlyAccounts =>
      'केवल वही दिखते हैं जिनका ऐप में पहले से खाता है। कम से कम 2 अक्षर लिखें।';

  @override
  String get recording_recoveryInProgress => 'पुनर्प्राप्त किया जा रहा है…';

  @override
  String get recording_recoveryFailed => 'पुनर्प्राप्ति विफल';

  @override
  String get recording_recoverySessionNotFound => 'सत्र नहीं मिला';

  @override
  String get recording_recoveryNoAudio =>
      'पुनर्प्राप्त करने के लिए कोई ऑडियो नहीं';

  @override
  String get recording_recoveryConcatFailed => 'जोड़ने में विफल';

  @override
  String get a11y_startRecording => 'रिकॉर्डिंग शुरू करें';

  @override
  String get a11y_createProject => 'प्रोजेक्ट बनाएं';

  @override
  String get a11y_playAudio => 'ऑडियो चलाएं';

  @override
  String get a11y_pauseAudio => 'ऑडियो रोकें';

  @override
  String get a11y_minimapScrubber =>
      'ऑडियो का अवलोकन। किसी स्थान पर जाने के लिए टैप करें या खींचें।';

  @override
  String a11y_tabLabel(String label) {
    return '$label टैब';
  }

  @override
  String get profile_adminBadge => 'प्लेटफ़ॉर्म प्रबंधक';

  @override
  String get profile_setYourName => 'अपना नाम दर्ज करें';

  @override
  String get profile_changePhoto => 'फ़ोटो बदलें';

  @override
  String get profile_edit => 'संपादित करें';

  @override
  String get profile_inviteAcceptFailed => 'आमंत्रण स्वीकार करने में विफल';

  @override
  String get profile_inviteDeclineFailed => 'आमंत्रण अस्वीकार करने में विफल';

  @override
  String get profile_typeDeleteWord => 'हटाएं';

  @override
  String trim_splitError(String error) {
    return 'विभाजन में त्रुटि: $error';
  }

  @override
  String get error_serverFailure =>
      'सर्वर अनुरोध पूरा नहीं कर सका। कृपया पुनः प्रयास करें।';

  @override
  String get error_importNoBytes => 'यह फ़ाइल खाली है और आयात नहीं की जा सकती।';

  @override
  String get error_ffmpegProcessingFailed => 'ऑडियो प्रोसेसिंग विफल।';

  @override
  String get error_downloadFailed => 'डाउनलोड विफल।';

  @override
  String get projectSettings_noInternet => 'इंटरनेट नहीं है';

  @override
  String get projectSettings_noInternetDescription =>
      'इंटरनेट वापस आने पर प्रोजेक्ट खुलेगा।';

  @override
  String get recording_noAudioAvailable => 'कोई ऑडियो उपलब्ध नहीं है';

  @override
  String get recording_noPendingUploads => 'कोई लंबित अपलोड नहीं';

  @override
  String get recording_uploadQueue => 'अपलोड कतार';

  @override
  String get recording_previewSelection => 'चयन का पूर्वावलोकन';

  @override
  String get recording_stopPreview => 'पूर्वावलोकन रोकें';

  @override
  String get recording_audioLoadFailed => 'ऑडियो लोड करने में विफल';

  @override
  String get status_offlineNotice =>
      'इंटरनेट नहीं है। इंटरनेट लौटने पर भेजना जारी रहेगा।';

  @override
  String get status_noProject => 'कोई प्रोजेक्ट नहीं सौंपा गया।';

  @override
  String get status_noProjectSubtitle =>
      'आपको अभी तक किसी प्रोजेक्ट में नहीं जोड़ा गया है। कृपया अपने प्रशासक से संपर्क करें और सौंपे जाने की प्रतीक्षा करें।';

  @override
  String get a11y_recordingInProgress =>
      'रिकॉर्डिंग जारी है, रोकने के लिए टैप करें';

  @override
  String get a11y_recordingPaused =>
      'रिकॉर्डिंग रोकी गई है, जारी रखने के लिए टैप करें';

  @override
  String get recording_audioFileNotFound => 'ऑडियो फ़ाइल नहीं मिली';

  @override
  String trim_segmentRemoved(int index) {
    return 'खंड $index — हटाया गया';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return '$total में से खंड $index';
  }

  @override
  String get recovery_interruptedTitle => 'बाधित रिकॉर्डिंग्स';

  @override
  String recovery_startedAt(String time) {
    return '$time पर शुरू हुई';
  }

  @override
  String get recovery_resume => 'जारी रखें';

  @override
  String get recovery_save => 'सहेजें';

  @override
  String get recovery_discard => 'हटाएँ';

  @override
  String get recovery_confirmDiscardTitle => 'रिकॉर्डिंग हटाएँ?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration का ऑडियो स्थायी रूप से हटा दिया जाएगा।';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स बाधित हुईं — जारी रखने के लिए टैप करें',
      one: '$count रिकॉर्डिंग बाधित हुई — जारी रखने के लिए टैप करें',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स सहेजी नहीं गईं',
      one: '$count रिकॉर्डिंग सहेजी नहीं गई',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'नवीनतम · $duration · $time';
  }

  @override
  String get recovery_review => 'समीक्षा करें';

  @override
  String get recovery_unsavedTitle => 'बिना सहेजी रिकॉर्डिंग्स';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'समीक्षा के लिए $count रिकॉर्डिंग्स',
      one: 'समीक्षा के लिए $count रिकॉर्डिंग',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'सभी हटाएँ';

  @override
  String get recovery_discardAllTitle => 'सभी रिकॉर्डिंग्स हटाएँ?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स स्थायी रूप से हटा दी जाएँगी।',
      one: '$count रिकॉर्डिंग स्थायी रूप से हटा दी जाएगी।',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'नया';

  @override
  String get recovery_mostRecent => 'सबसे नई';

  @override
  String recovery_recordingNumbered(int number) {
    return 'रिकॉर्डिंग $number';
  }

  @override
  String get format_yesterday => 'कल';

  @override
  String get recovery_backToList => 'अभी नहीं';

  @override
  String get upload_inProgressNotificationTitle => 'रिकॉर्डिंग अपलोड हो रही है';

  @override
  String get upload_inProgressNotificationBody =>
      'पृष्ठभूमि में ऑडियो भेजा जा रहा है';

  @override
  String get upload_completeNotificationTitle => 'अपलोड पूर्ण';

  @override
  String get upload_failedNotificationTitle => 'अपलोड विफल';

  @override
  String get liveActivity_recordingStatus => 'रिकॉर्डिंग';

  @override
  String get liveActivity_uploadingStatus => 'अपलोड हो रहा है';

  @override
  String get recording_completeFicha => 'विवरण पूरा करें';

  @override
  String get recording_completeFichaTitle => 'विवरण पूरा करें';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count फ़ील्ड अभी बाकी हैं। इन्हें अभी भरें या बाद में पूरा करें।',
      one: '1 फ़ील्ड अभी बाकी है। इसे अभी भरें या बाद में पूरा करें।',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'शुरू करें';

  @override
  String get recording_completeFichaContinue => 'जारी रखें';

  @override
  String get recording_pendencyClassification => 'कोई वर्गीकरण नहीं';

  @override
  String get recording_pendencyClassificationContext =>
      'विधा और भाषा शैली बताती हैं कि यह किस तरह की कहानी है।';

  @override
  String get recording_pendencyDescription => 'विवरण बहुत छोटा है';

  @override
  String get recording_pendencyDescriptionContext =>
      'रिकॉर्डिंग में क्या होता है, इस बारे में कुछ शब्द।';

  @override
  String get recording_pendencyStoryteller => 'कोई कथाकार नहीं';

  @override
  String get recording_pendencyStorytellerContext => 'यह कहानी कौन सुनाता है।';

  @override
  String get trim_excludeRange => 'अंश बाहर करें';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'सर्वर ने संपादित ऑडियो अस्वीकार कर दिया ($reason)। पहले वाला ऑडियो अब भी प्रकाशित है।';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'सर्वर ने संपादित ऑडियो अस्वीकार कर दिया। पहले वाला ऑडियो अब भी प्रकाशित है।';

  @override
  String get recording_uploadRefusedMessage =>
      'अपलोड अस्वीकार कर दिया गया। आप फिर से कोशिश कर सकते हैं।';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'ऑडियो सर्वर तक नहीं पहुँचा';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'ऑडियो का आकार दर्ज आकार से मेल नहीं खाता';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'ऑडियो की सामग्री भेजी गई सामग्री से अलग पहुँची';

  @override
  String get recordings_viewAll => 'सब';

  @override
  String get recordings_viewMissing => 'कुछ बाकी';

  @override
  String recordings_viewMissingCount(int count) {
    return 'कुछ बाकी · $count';
  }

  @override
  String get recordings_viewWaiting => 'प्रतीक्षा में';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'प्रतीक्षा में · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भेजे जाने की प्रतीक्षा में',
      one: '$count भेजे जाने की प्रतीक्षा में',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'सब फिर से आज़माएँ';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total में से $shown रिकॉर्डिंग्स',
      one: '1 में से $shown रिकॉर्डिंग',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'फ़िल्टर चालू: $list. बदलें';
  }

  @override
  String get recordings_filterCleaning => 'सफ़ाई के लिए चिह्नित';

  @override
  String recordings_missingLine(String list) {
    return 'बाकी: $list';
  }

  @override
  String get recordings_missingGenre => 'विधा';

  @override
  String get recordings_missingRegister => 'कैसे बोला गया';

  @override
  String get recordings_missingStoryteller => 'कथावाचक';

  @override
  String get recordings_missingDescription => 'विवरण';

  @override
  String get recordings_missingOffline =>
      'क्या बाकी है, यह देखने के लिए इंटरनेट चाहिए।';

  @override
  String get recordings_missingFailed => 'अभी यह नहीं देख सके कि क्या बाकी है।';

  @override
  String get recordings_seeAll => 'सब देखें';

  @override
  String get recordings_missingRest => 'बाकी देखने के लिए इंटरनेट चाहिए।';

  @override
  String get recordings_missingFailedRest => 'अभी बाकी नहीं देख सके।';

  @override
  String get profile_leavePendingTitle => 'इस डिवाइस पर अभी भी रिकॉर्डिंग हैं';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count रिकॉर्डिंग अभी तक भेजी नहीं गई हैं। वे यहीं रखी रहती हैं और इस डिवाइस पर दोबारा लॉग इन करने पर ही आगे बढ़ती हैं।',
      one:
          '1 रिकॉर्डिंग अभी तक भेजी नहीं गई है। वह यहीं रखी रहती है और इस डिवाइस पर दोबारा लॉग इन करने पर ही आगे बढ़ती है।',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count रिकॉर्डिंग अभी तक सहेजी नहीं गई हैं। वे यहीं रखी रहती हैं और इस डिवाइस पर दोबारा लॉग इन करने पर ही आगे बढ़ती हैं।',
      one:
          '1 रिकॉर्डिंग अभी तक सहेजी नहीं गई है। वह यहीं रखी रहती है और इस डिवाइस पर दोबारा लॉग इन करने पर ही आगे बढ़ती है।',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent रिकॉर्डिंग अभी तक भेजी नहीं गई हैं',
      one: '1 रिकॉर्डिंग अभी तक भेजी नहीं गई है',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved सहेजी नहीं गई हैं',
      one: '1 सहेजी नहीं गई है',
    );
    return '$_temp0 और $_temp1। वे यहीं रखी रहती हैं और इस डिवाइस पर दोबारा लॉग इन करने पर ही आगे बढ़ती हैं।';
  }

  @override
  String get profile_leaveAnyway => 'फिर भी लॉग आउट करें';

  @override
  String get paraSalvar_mostRecent => 'सबसे नई';

  @override
  String get paraSalvar_continue => 'रिकॉर्डिंग जारी रखें';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'सहेजने के लिए';

  @override
  String get paraSalvar_sentence =>
      'ये इस डिवाइस पर तब तक रहेंगी जब तक आप नहीं बताते कि इन्हें किसने सुनाया।';

  @override
  String get paraSalvar_sentenceWeb =>
      'ये इस ब्राउज़र में तब तक रहेंगी जब तक आप नहीं बताते कि इन्हें किसने सुनाया।';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स हटाएँ?',
      one: 'रिकॉर्डिंग हटाएँ?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'इसे पूर्ववत नहीं किया जा सकता।';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिकॉर्डिंग्स हटाई गईं',
      one: 'रिकॉर्डिंग हटाई गई',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'परिचय';

  @override
  String get recording_fileDetails => 'फ़ाइल का विवरण';

  @override
  String get recording_recordedOn => 'रिकॉर्ड करने का समय';

  @override
  String get recording_part => 'भाग';

  @override
  String recording_partOfCount(int index, int count) {
    return '$count में से $index';
  }

  @override
  String get recording_splitOrigin => 'इससे विभाजित';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'इस रूप में भी वर्गीकृत: $classification';
  }

  @override
  String get recording_secondClassification => 'दूसरा वर्गीकरण';

  @override
  String get recording_secondChange => 'बदलें';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. $classification के अलावा।';
  }

  @override
  String get recording_secondSubcategory => 'उपश्रेणी';

  @override
  String get recording_spaceKeyHint => 'स्पेस कुंजी: चलाएँ या रोकें';

  @override
  String get recording_needsTitle => 'बाकी है';

  @override
  String get recording_needNameTaken => 'इस नाम की एक रिकॉर्डिंग पहले से है।';

  @override
  String get recording_needDescriptionShort =>
      'भेजने के लिए विवरण में थोड़ा और लिखें।';

  @override
  String get recording_needSendStopped => 'कई कोशिशों के बाद भेजना रुक गया।';

  @override
  String get recording_needAudioRefused =>
      'प्रोजेक्ट ने ऑडियो स्वीकार नहीं किया।';

  @override
  String get recording_needEditedAudioRefused =>
      'प्रोजेक्ट ने संपादित ऑडियो स्वीकार नहीं किया। पिछला ऑडियो प्रोजेक्ट में बना रहेगा।';

  @override
  String get recording_needAudioGone =>
      'इस रिकॉर्डिंग का ऑडियो अब इस डिवाइस पर नहीं है।';

  @override
  String get recording_needSecondaryEqual =>
      'दूसरा वर्गीकरण मुख्य वर्गीकरण जैसा ही है।';

  @override
  String get recording_needDetailsNotSent =>
      'विवरण में किया गया बदलाव नहीं भेजा गया।';

  @override
  String get recording_needRename => 'नाम बदलें';

  @override
  String get recording_needWriteDescription => 'विवरण लिखें';

  @override
  String get recording_needRemoveSecondary => 'दूसरा हटाएँ';

  @override
  String get recording_needEditAgain => 'फिर से संपादित करें';

  @override
  String get recording_fichaIncomplete => 'विवरण अधूरा है';

  @override
  String get recording_fichaSign => 'विवरण';
}
