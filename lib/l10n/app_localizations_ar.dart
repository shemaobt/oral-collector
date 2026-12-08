// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'الرئيسية';

  @override
  String get nav_record => 'تسجيل';

  @override
  String get nav_recordings => 'التسجيلات';

  @override
  String get nav_projects => 'المشاريع';

  @override
  String get nav_profile => 'الملف الشخصي';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_resume => 'استئناف';

  @override
  String get common_undo => 'تراجع';

  @override
  String get common_undoFailed => 'تعذّر التراجع.';

  @override
  String get common_undoKept => 'عاد التسجيل. تجده في «للحفظ».';

  @override
  String get common_back => 'رجوع';

  @override
  String get common_discard => 'تجاهل';

  @override
  String get common_save => 'حفظ';

  @override
  String get common_delete => 'حذف';

  @override
  String get common_remove => 'إزالة';

  @override
  String get common_continue => 'متابعة';

  @override
  String get common_next => 'التالي';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get projectHours_noInternetDescription =>
      'تظهر الساعات عند عودة الإنترنت.';

  @override
  String get projectHours_loadFailed => 'تعذّر تحميل الساعات.';

  @override
  String get projectHours_title => 'الساعات حسب الفئة الفرعية';

  @override
  String get projectHours_lead => 'مقدار ما سُجّل من كل نوع من القصص.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل',
      many: '$count تسجيلًا',
      few: '$count تسجيلات',
      two: 'تسجيلان',
      one: 'تسجيل واحد',
      zero: 'لا تسجيلات',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'لا تسجيلات بعد';

  @override
  String get common_move => 'نقل';

  @override
  String get common_invite => 'دعوة';

  @override
  String get common_download => 'تحميل';

  @override
  String get common_clear => 'مسح';

  @override
  String get common_untitled => 'بدون عنوان';

  @override
  String get common_loading => 'جارٍ التحميل';

  @override
  String get common_updating => 'جارٍ التحديث';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'احفظ الأصوات. شارك القصص.';

  @override
  String get auth_welcomeBack => 'مرحباً بعودتك';

  @override
  String get auth_signInSubtitle => 'سجّل الدخول لمتابعة جمع القصص.';

  @override
  String get auth_failCredentialsTitle =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get auth_failCredentialsBody => 'يرجى المحاولة مرة أخرى.';

  @override
  String get auth_failNetworkTitle => 'تعذر الوصول إلى الخادم.';

  @override
  String get auth_failNetworkBody =>
      'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';

  @override
  String get auth_failTimeoutTitle => 'انتهت مهلة الطلب.';

  @override
  String get auth_failTimeoutBody =>
      'يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get auth_failOtherTitle => 'حدث خطأ ما.';

  @override
  String get auth_failOtherBody => 'يرجى المحاولة مرة أخرى لاحقاً.';

  @override
  String get auth_failSignupTitle => 'تعذّر إنشاء حسابك.';

  @override
  String get auth_failSignupBody => 'تحقق من بياناتك وحاول مرة أخرى.';

  @override
  String get auth_failAccountExistsTitle =>
      'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get auth_signUpSubtitle => 'انضم إلى جامعي القصص.';

  @override
  String get auth_backToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get auth_emailLabel => 'البريد الإلكتروني';

  @override
  String get auth_emailHint => 'بريدك@الإلكتروني.com';

  @override
  String get auth_emailRequired => 'يرجى إدخال بريدك الإلكتروني.';

  @override
  String get auth_emailInvalid => 'يرجى إدخال بريد إلكتروني صالح.';

  @override
  String get auth_passwordLabel => 'كلمة المرور';

  @override
  String get auth_passwordHint => '٨ أحرف على الأقل';

  @override
  String get auth_passwordRequired => 'يرجى إدخال كلمة المرور.';

  @override
  String get auth_passwordTooShort => '٨ أحرف على الأقل.';

  @override
  String get auth_showPassword => 'إظهار';

  @override
  String get auth_hidePassword => 'إخفاء';

  @override
  String get auth_showPasswordLabel => 'إظهار كلمة المرور';

  @override
  String get auth_hidePasswordLabel => 'إخفاء كلمة المرور';

  @override
  String get auth_nameLabel => 'الاسم';

  @override
  String get auth_nameHint => 'اسمك';

  @override
  String get auth_nameRequired => 'يرجى إدخال اسم العرض.';

  @override
  String get auth_signIn => 'تسجيل الدخول';

  @override
  String get auth_signingIn => 'جارٍ تسجيل الدخول…';

  @override
  String get auth_createAccount => 'إنشاء حساب';

  @override
  String get auth_creatingAccount => 'جارٍ إنشاء الحساب…';

  @override
  String get auth_haveAccountSignIn => 'لديك حساب؟ سجّل الدخول';

  @override
  String get auth_forgotPassword => 'نسيت كلمة المرور';

  @override
  String get auth_forgotPasswordSubtitle =>
      'سنرسل رابطًا إلى بريدك الإلكتروني.';

  @override
  String get auth_sendResetLink => 'إرسال الرابط';

  @override
  String get auth_sending => 'جارٍ الإرسال…';

  @override
  String get auth_saving => 'جارٍ الحفظ…';

  @override
  String get auth_checkYourEmail => 'تحقق من بريدك الإلكتروني';

  @override
  String auth_resetEmailSent(String email) {
    return 'أرسلنا رابطًا إلى $email.';
  }

  @override
  String get auth_resendEmail => 'إعادة الإرسال';

  @override
  String get auth_newPassword => 'كلمة مرور جديدة';

  @override
  String get auth_resetPasswordSubtitle =>
      'اختر كلمة المرور التي ستستخدمها لتسجيل الدخول.';

  @override
  String get auth_resetPasswordButton => 'حفظ كلمة المرور';

  @override
  String get auth_resetSuccess => 'سجّل الدخول الآن بكلمة المرور الجديدة.';

  @override
  String get auth_passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get auth_invalidResetLink => 'لم يعد هذا الرابط صالحًا';

  @override
  String get auth_invalidResetLinkMessage => 'انتهت صلاحيته أو سبق استخدامه.';

  @override
  String get auth_requestNewLink => 'اطلب رابطًا آخر';

  @override
  String get auth_deadLinkSign => 'لم ينجح الأمر';

  @override
  String get home_switchProject => 'تبديل المشروع';

  @override
  String home_switchProjectNamed(String name) {
    return 'المشروع $name. تبديل المشروع';
  }

  @override
  String profile_openFor(String name) {
    return 'الملف الشخصي لـ $name';
  }

  @override
  String get home_genres => 'الأنواع';

  @override
  String get home_latestRecordings => 'آخر التسجيلات';

  @override
  String get home_seeAll => 'عرض الكل';

  @override
  String get home_tableRecording => 'التسجيل';

  @override
  String get home_tableWhen => 'متى';

  @override
  String get home_tableState => 'الحالة';

  @override
  String get home_inviteAsMember => 'دعوة للانضمام كعضو';

  @override
  String get home_inviteAsManager => 'دعوة للانضمام كمدير';

  @override
  String get home_needsDoing => 'المتبقي';

  @override
  String get home_toSave => 'للحفظ';

  @override
  String get home_notSent => 'لم يُرسل';

  @override
  String get home_notFinished => 'لم يكتمل الإرسال';

  @override
  String get home_resolve => 'حل';

  @override
  String get home_incomplete => 'بيانات غير مكتملة';

  @override
  String get home_complete => 'إكمال';

  @override
  String get home_offline => 'لا يوجد إنترنت. ما تسجّله يبقى محفوظًا هنا.';

  @override
  String home_waitingInternet(int count) {
    return '$count بانتظار الإنترنت';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count بانتظار Wi-Fi';
  }

  @override
  String get home_loadFailed => 'تعذّر تحميل المشروع.';

  @override
  String get home_noProject => 'أنت لست في مشروع بعد';

  @override
  String get home_noProjectAskInvite => 'اطلب من المسؤول عن المشروع أن يدعوك.';

  @override
  String get home_noProjectAcceptInvite => 'اقبل الدعوة لتبدأ.';

  @override
  String get home_noProjectCreateOrAsk => 'أنشئ مشروعًا أو اطلب دعوة.';

  @override
  String get nav_recordOffNoProject => 'تسجيل، متوقف: أنت لست في مشروع بعد';

  @override
  String nav_recordingBand(String time) {
    return 'جارٍ التسجيل · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعة، ',
      zero: '',
    );
    return 'جارٍ التسجيل، $_temp0$minutes دقيقة و$seconds ثانية. العودة إلى التسجيل';
  }

  @override
  String get nav_recordingDiscSpoken => 'جارٍ التسجيل. العودة إلى التسجيل';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
      zero: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة واحدة',
      zero: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours و$minutes';
  }

  @override
  String get home_noGenres => 'لا توجد أنواع في هذا المشروع بعد.';

  @override
  String get stats_recordings => 'تسجيلات';

  @override
  String get stats_recorded => 'مسجّل';

  @override
  String get stats_members => 'أعضاء';

  @override
  String get project_switchTitle => 'تبديل المشروع';

  @override
  String get project_viewProject => 'عرض المشروع';

  @override
  String get project_viewProjectHint => 'الرواة والفريق والأرقام';

  @override
  String get project_projects => 'المشاريع';

  @override
  String get project_subtitle => 'إدارة مجموعاتك';

  @override
  String get project_noProjectsTitle => 'لا توجد مشاريع بعد';

  @override
  String get project_noProjectsSubtitle =>
      'أنشئ مشروعك الأول لبدء جمع القصص الشفهية.';

  @override
  String get project_newProject => 'مشروع جديد';

  @override
  String get project_projectNameRequired => 'اكتب اسم المشروع.';

  @override
  String get project_description => 'الوصف';

  @override
  String get project_descriptionHint => 'عمّ يدور هذا المشروع';

  @override
  String get project_language => 'اللغة';

  @override
  String get project_selectLanguage => 'اختر اللغة';

  @override
  String get project_createProject => 'إنشاء المشروع';

  @override
  String get project_languageRequired => 'اختر لغة المشروع.';

  @override
  String get project_created => 'تم إنشاء المشروع';

  @override
  String get project_selectLanguageTitle => 'اللغة';

  @override
  String get project_addLanguageTitle => 'لغة جديدة';

  @override
  String get project_addLanguageSubtitle => 'لم تجد اللغة؟ اكتب الاسم والرمز.';

  @override
  String get project_languageName => 'الاسم';

  @override
  String get project_languageNameRequired => 'اكتب اسم اللغة.';

  @override
  String get project_languageCode => 'الرمز';

  @override
  String get project_languageCodeHint => 'مثال: kos';

  @override
  String get project_languageCodeHelp => 'من ١ إلى ٣ أحرف.';

  @override
  String get project_languageCodeRequired => 'اكتب الرمز.';

  @override
  String get project_languageCodeTooLong => 'الرمز من ١ إلى ٣ أحرف.';

  @override
  String get project_addLanguage => 'إضافة';

  @override
  String get project_noLanguagesFound => 'لا توجد لغة بهذا الاسم.';

  @override
  String get project_addNewLanguage => 'إضافة لغة أخرى';

  @override
  String project_addAsNewLanguage(String query) {
    return 'إضافة «$query»';
  }

  @override
  String get project_searchLanguages => 'البحث عن لغة';

  @override
  String get projectSettings_updated => 'تم تحديث المشروع';

  @override
  String get projectSettings_edit => 'تعديل';

  @override
  String get projectSettings_editTitle => 'تعديل المشروع';

  @override
  String get projectSettings_saveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get projectSettings_team => 'الفريق';

  @override
  String get projectSettings_takeOutTitle => 'إخراج من الفريق؟';

  @override
  String projectSettings_takeOutMessage(String name) {
    return 'لن يرى $name المشروع بعد الآن.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return 'غادر $name الفريق';
  }

  @override
  String get projectSettings_takeOutFailed => 'تعذّر الإخراج. حاول مرة أخرى.';

  @override
  String get projectSettings_teamEmpty => 'لا يوجد أحد في الفريق بعد.';

  @override
  String get projectSettings_teamOffline =>
      'لا يوجد إنترنت. يظهر الفريق عند اتصالك.';

  @override
  String get projectSettings_teamLoadFailed => 'تعذّر تحميل الفريق.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (أنت)';
  }

  @override
  String get projectSettings_takeOut => 'إخراج';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'إخراج $name من الفريق';
  }

  @override
  String get projectSettings_inviteSent => 'تم إرسال الدعوة بنجاح';

  @override
  String get recording_selectGenre => 'اختيار النوع';

  @override
  String get recording_selectRegisterSubtitle => 'اختر سجل الكلام';

  @override
  String get recording_recordingStepSubtitle => 'سجّل قصتك';

  @override
  String get recording_reviewStep => 'مراجعة التسجيل';

  @override
  String get recording_reviewStepSubtitle => 'استمع واحفظ';

  @override
  String get recording_noSubcategories => 'لا توجد فئات فرعية متاحة';

  @override
  String get recording_titleHint => 'عنوان التسجيل';

  @override
  String get recording_descriptionHint => 'صف هذا التسجيل';

  @override
  String recording_descriptionTooShort(int count) {
    return 'يرجى وصف هذا التسجيل بما لا يقل عن $count حرفاً';
  }

  @override
  String get recording_titleRequired => 'لا يمكن أن يكون العنوان فارغاً';

  @override
  String get recording_title => 'العنوان';

  @override
  String get recording_description => 'الوصف';

  @override
  String get recording_editDetails => 'تعديل التفاصيل';

  @override
  String get recording_editAudio => 'تعديل الصوت';

  @override
  String get recording_name => 'الاسم';

  @override
  String recording_narratorChange(String name) {
    return 'الراوي: $name. تغيير';
  }

  @override
  String get recording_descriptionPlaceholder => 'عمّ يتحدث هذا التسجيل';

  @override
  String get recording_nameTaken =>
      'يوجد تسجيل بهذا الاسم بالفعل. اختر اسماً آخر.';

  @override
  String get recording_descriptionTooShortToSend => 'اكتب أكثر قليلاً ليُرسل.';

  @override
  String get recording_detailsSaved => 'تم حفظ التفاصيل';

  @override
  String get recording_saveRecording => 'حفظ التسجيل';

  @override
  String get recording_discard => 'تجاهل';

  @override
  String get recording_discardTitle => 'تجاهل التسجيل؟';

  @override
  String get recording_discardMessage => 'سيتم حذف هذا التسجيل نهائياً.';

  @override
  String get recording_saved => 'تم حفظ التسجيل';

  @override
  String get saveForm_whoTold => 'من روى؟';

  @override
  String get saveForm_discard => 'تجاهل التسجيل';

  @override
  String get saveForm_discarded => 'تم تجاهل التسجيل';

  @override
  String get recording_newPartDiscarded => 'تم تجاهل الجزء الجديد';

  @override
  String get saveForm_later => 'لاحقًا';

  @override
  String get saveForm_laterSpoken => 'لاحقًا. يبقى التسجيل في «للحفظ»';

  @override
  String saveForm_descriptionHint(int count) {
    return '$count حرفًا على الأقل';
  }

  @override
  String get saveForm_theRecording => 'التسجيل';

  @override
  String saveForm_recordedWhen(String when) {
    return 'سُجّل $when';
  }

  @override
  String get saveForm_saveAndSend => 'حفظ وإرسال';

  @override
  String get saveForm_sendsToProject => 'بعد الحفظ، يذهب مباشرة إلى المشروع.';

  @override
  String get saveForm_closeTabHint =>
      'إذا أغلقت التبويب، تكمل لاحقًا في التسجيلات.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'توقف الإرسال عند $percent%. الصوت محفوظ في هذا المتصفح.';
  }

  @override
  String get saveForm_sendDiscarded => 'تم تجاهل الإرسال';

  @override
  String get saveForm_savedAndSent => 'تم حفظ التسجيل وإرساله';

  @override
  String get saveForm_titleTaken =>
      'يوجد تسجيل بهذا الاسم بالفعل. اختر اسمًا آخر.';

  @override
  String get saveForm_genre => 'النوع';

  @override
  String get saveForm_speech => 'كيف كان الكلام';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'الفئة الفرعية لـ $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'بدون التصنيف الكامل يبقى التسجيل في «ينقصه شيء» حتى تكمله.';

  @override
  String get saveForm_titleOptional => 'العنوان (اختياري)';

  @override
  String get saveForm_laterWebSpoken =>
      'لاحقًا. يبقى التسجيل في «للحفظ»، في هذا المتصفح';

  @override
  String get saveForm_other => 'آخر';

  @override
  String get saveForm_otherPerson => 'اختر شخصًا آخر';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get saveForm_recordedNow => 'سُجّلت الآن';

  @override
  String saveForm_keptWhen(String when) {
    return 'حُفظت $when';
  }

  @override
  String get saveForm_whatAbout => 'عمّ تتحدث؟';

  @override
  String get saveForm_whatAboutRecording => 'عمّ يتحدث التسجيل؟';

  @override
  String get saveForm_aboutExample => 'مثال: يتذكر سيو جواكيم انتقال القرية.';

  @override
  String get recording_fichaComplete => 'اكتملت البيانات';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. لا ينقص البيانات إلا هذا.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'ما النوع الأدبي؟';

  @override
  String saveForm_whatKind(String genre) {
    return 'ما نوع $genre؟';
  }

  @override
  String get saveForm_howWasSpeech => 'كيف كان الكلام؟';

  @override
  String get saveForm_saved => 'محفوظ';

  @override
  String get saveForm_laterSavedSpoken =>
      'لاحقًا. التسجيل محفوظ بالفعل وينتظر في «ينقصه شيء»';

  @override
  String saveForm_atLeastLetters(int count) {
    return '$count حرفًا على الأقل.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count حرفًا',
      one: 'بقي حرف واحد',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'جاري رفع التسجيل…';

  @override
  String recording_uploadFailed(String error) {
    return 'فشل الرفع: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'إيقاف';

  @override
  String get recording_notFound => 'التسجيل غير موجود';

  @override
  String get recording_gone => 'هذا التسجيل لم يعد هنا.';

  @override
  String get recording_seeRecordings => 'عرض التسجيلات';

  @override
  String get recording_splitRecording => 'تحرير التسجيل';

  @override
  String get recording_moveCategory => 'نقل الفئة';

  @override
  String get recording_downloadAudio => 'تحميل الصوت';

  @override
  String get recording_downloadAudioMessage =>
      'ملف الصوت غير مخزن على هذا الجهاز. هل تريد تحميله للقص؟';

  @override
  String get recording_downloadBeforeCutTitle => 'نزّل قبل القص';

  @override
  String get recording_notOnThisDevice => 'هذا التسجيل ليس على هذا الجهاز.';

  @override
  String get common_notNow => 'ليس الآن';

  @override
  String get recording_audioNotAvailable => 'ملف الصوت غير متاح';

  @override
  String get recording_deleteTitle => 'حذف التسجيل';

  @override
  String get recording_deleteMessage =>
      'سيؤدي هذا إلى حذف هذا التسجيل نهائياً من جهازك. إذا تم رفعه، فسيتم حذفه من الخادم أيضاً. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get recording_deleteNoPermission => 'ليس لديك صلاحية لحذف هذا التسجيل';

  @override
  String get recording_deleteFailed => 'فشل في حذف التسجيل';

  @override
  String get recording_deleteEverywhereTitle => 'حذف من كل مكان؟';

  @override
  String get recording_deleteEverywhereMessage => 'لا يمكن التراجع عن ذلك.';

  @override
  String get recording_deleted => 'حُذف التسجيل';

  @override
  String get recording_deleteFailedLocal =>
      'فشل الحذف من الخادم. جارٍ الحذف محلياً.';

  @override
  String get recording_cleaningStatusFailed =>
      'فشل في تحديث حالة التنظيف على الخادم';

  @override
  String get recording_savedOnDeviceOnly =>
      'تم الحفظ على هذا الجهاز — لم يستلم الخادم هذا التغيير بعد. سيُرسل تلقائيًا عند عودة الاتصال.';

  @override
  String get recording_updateNoPermission =>
      'ليس لديك صلاحية لتحديث هذا التسجيل';

  @override
  String get recording_moveNoPermission => 'ليس لديك صلاحية لنقل هذا التسجيل';

  @override
  String get recording_movedSuccess => 'تم نقل التسجيل بنجاح';

  @override
  String get recording_updateFailed => 'فشل في التحديث على الخادم';

  @override
  String get recording_exportAudio => 'تصدير الصوت';

  @override
  String get recording_exportShareFailed => 'فشل مشاركة الملف الصوتي';

  @override
  String get recording_replaceAudio => 'استبدال الصوت';

  @override
  String get recording_menuDownloadAudio => 'تنزيل الصوت';

  @override
  String get recording_menuReplaceAudio => 'استبدال الصوت';

  @override
  String get recording_menuMarkCleaning => 'وضع علامة للتنظيف';

  @override
  String get recording_menuUnmarkCleaning => 'إزالة علامة التنظيف';

  @override
  String get recording_downloadingAudio => 'جارٍ تنزيل الصوت';

  @override
  String get recording_downloadAudioFailed =>
      'تعذّر تنزيل الصوت. حاول مرة أخرى.';

  @override
  String get recording_downloadNeedsInternet =>
      'تحتاج إلى الإنترنت لتنزيل الصوت.';

  @override
  String get recording_markedForCleaning => 'تم وضع علامة للتنظيف';

  @override
  String get recording_replaceTitle => 'استبدال الصوت؟';

  @override
  String get recording_replaceMessage =>
      'سيتم نقل الصوت الحالي إلى سلة المهملات لمدة 24 ساعة واستبداله بالملف الذي تختاره. يمكن استخدام الملفات الصوتية التي لها نفس صيغة الأصل فقط.';

  @override
  String get recording_replaceReuploadNotice =>
      'تم رفع هذا التسجيل بالفعل. سيحل الملف الجديد محله على الخادم.';

  @override
  String get recording_replaceConfirm => 'استبدال';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'اختر ملف $format، مثل الملف الأصلي.';
  }

  @override
  String get recording_replaceInvalidAudio => 'تعذر قراءة الملف الصوتي المحدد';

  @override
  String get recording_replaceSuccess => 'تم استبدال الصوت';

  @override
  String get recording_replaceForGoodTitle => 'استبدال الصوت؟';

  @override
  String get recording_replaceForGoodMessage =>
      'سيُستبدل صوت المشروع بالملف الذي تختاره. لا يمكن التراجع عن ذلك.';

  @override
  String get recording_replaceForGoodConfirm => 'استبدال';

  @override
  String get recording_replaceFailed => 'فشل استبدال الصوت';

  @override
  String get recording_replaceNotAvailableWeb =>
      'استبدال الصوت غير متاح في تطبيق الويب';

  @override
  String get recordings_title => 'التسجيلات';

  @override
  String get recordings_searchHint => 'ابحث';

  @override
  String get recordings_importAudio => 'استيراد صوت';

  @override
  String get recordings_filterIdle => 'تصفية حسب النوع أو الراوي أو من سجّل';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصفية، $count مرشح مفعّل',
      many: 'تصفية، $count مرشحًا مفعّلًا',
      few: 'تصفية، $count مرشحات مفعّلة',
      two: 'تصفية، مرشحان مفعّلان',
      one: 'تصفية، مرشح واحد مفعّل',
      zero: 'تصفية، لا مرشحات مفعّلة',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'اختر مشروعاً';

  @override
  String get recordings_selectProjectSubtitle => 'اختر مشروعاً لعرض تسجيلاته';

  @override
  String get recordings_chooseProject => 'اختيار مشروع';

  @override
  String get recordings_noRecordings => 'لا توجد تسجيلات بعد';

  @override
  String get recordings_noRecordingsSubtitle =>
      'انقر على الميكروفون لتسجيل أول قصة لك، أو استورد ملفاً صوتياً.';

  @override
  String get recordings_import => 'استيراد';

  @override
  String get recordings_emptyProjectTitle =>
      'لا توجد تسجيلات في هذا المشروع بعد.';

  @override
  String get recordings_emptyProjectHint =>
      'سجّل أو اسحب ملفًا صوتيًا إلى هذه الشاشة.';

  @override
  String get recordings_offlineFilterTitle => 'غير متاح دون اتصال';

  @override
  String get recordings_offlineFilterDescription =>
      'الخادم هو الذي يحدد التسجيلات التي ما زالت تنقصها تفاصيل. أعد الاتصال لعرضها، أو أزل عامل التصفية لتصفح كل ما على هذا الجهاز.';

  @override
  String get recordings_filterErrorTitle => 'تعذّر التحقق الآن';

  @override
  String get recordings_filterErrorDescription =>
      'لم يستجب الخادم، لذا لا يمكن تحديد التسجيلات التي ما زالت تنقصها تفاصيل. أعد المحاولة، أو أزل عامل التصفية لتصفح كل ما على هذا الجهاز.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيلات',
      one: 'تسجيل واحد',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'على الجهاز';

  @override
  String get sendState_sending => 'جارٍ الإرسال';

  @override
  String get sendState_sent => 'تم الإرسال';

  @override
  String get sendState_missingDetails => 'تنقصها البيانات';

  @override
  String get sendState_paused => 'متوقف';

  @override
  String get sendState_pausedWhileRecording => 'متوقف أثناء التسجيل';

  @override
  String get common_moreActions => 'المزيد من الإجراءات';

  @override
  String get recordings_noStoryteller => 'بلا راوٍ';

  @override
  String get when_now => 'الآن';

  @override
  String when_minutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String when_hoursAgo(int count) {
    return 'منذ $count س';
  }

  @override
  String get when_today => 'اليوم';

  @override
  String get when_yesterday => 'أمس';

  @override
  String get sendState_needsYou => 'يحتاج إليك';

  @override
  String sendState_sendingPercent(int percent) {
    return 'جارٍ الإرسال $percent٪';
  }

  @override
  String get recording_descriptionGapMessage =>
      'لا يمكن رفع هذا التسجيل حتى تضيف وصفًا أطول.';

  @override
  String get recording_uploadExhaustedMessage =>
      'توقف الرفع بعد عدة محاولات. يمكنك إعادة المحاولة.';

  @override
  String get recording_uploadStoppedNoNetwork => 'لم يكن هناك إنترنت.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'لم يسمح المشروع بإرساله.';

  @override
  String get recording_fileMissingMessage =>
      'لم يعد ملف الصوت لهذا التسجيل موجودًا على هذا الجهاز، لذا لا يمكن رفعه.';

  @override
  String get recording_duplicateTitleTitle => 'الاسم مستخدم بالفعل';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'يوجد بالفعل تسجيل صوتي باسم \"$title\" في هذا المشروع. اختر اسماً آخر.';
  }

  @override
  String get recordings_retryFailedUploads => 'إعادة محاولة الرفع';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل عاد إلى قائمة انتظار الرفع',
      many: '$count تسجيلاً عاد إلى قائمة انتظار الرفع',
      few: '$count تسجيلات عادت إلى قائمة انتظار الرفع',
      two: 'تسجيلان عادا إلى قائمة انتظار الرفع',
      one: 'تسجيل واحد عاد إلى قائمة انتظار الرفع',
      zero: 'لا توجد عمليات رفع لإعادة المحاولة',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'تعذّرت إعادة عمليات الرفع إلى قائمة الانتظار';

  @override
  String get trim_title => 'تحرير التسجيل';

  @override
  String get trim_notFound => 'التسجيل غير موجود';

  @override
  String get trim_opening => 'جارٍ فتح الصوت';

  @override
  String get trim_openFailed => 'تعذّر فتح صوت هذا التسجيل.';

  @override
  String get trim_leaveQuestion => 'الخروج بدون حفظ؟';

  @override
  String get trim_leaveBody => 'سيضيع القص الذي أجريته.';

  @override
  String get trim_leaveAction => 'الخروج بدون حفظ';

  @override
  String get trim_saving => 'جارٍ الحفظ';

  @override
  String get trim_savingCut => 'جارٍ حفظ القص';

  @override
  String get trim_audioUrlNotAvailable => 'صوت هذا التسجيل غير متاح بعد.';

  @override
  String get trim_localNotAvailable =>
      'ملف الصوت المحلي غير متاح. قم بتحميل التسجيل أولاً.';

  @override
  String get trim_atLeastOneSegment => 'يجب أن يبقى جزء من التسجيل.';

  @override
  String get trim_segments => 'المقاطع';

  @override
  String get trim_restoreAll => 'استعادة الكل';

  @override
  String get trim_instructions =>
      'انقر على شكل الموجة أعلاه لوضع\nعلامات التقسيم وتقسيم هذا التسجيل';

  @override
  String get trim_splitting => 'جارٍ التقسيم';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count مقاطع',
      one: 'حفظ مقطع واحد',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'أضف تقسيمات أولاً';

  @override
  String get trim_applyBoost => 'تطبيق مستوى الصوت';

  @override
  String get trim_boostApplied => 'تم تطبيق مستوى الصوت';

  @override
  String trim_savedSegments(int kept, int removed) {
    return 'تم حفظ $kept مقطع، وإزالة $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'تقسيم إلى $count تسجيلات';
  }

  @override
  String get trim_saveChoiceBody =>
      'وحده خيار \"حفظ كتسجيل جديد\" يحتفظ بالتسجيل الأصلي.';

  @override
  String get trim_keepSegmentsSeparate => 'إبقاء المقاطع منفصلة';

  @override
  String get trim_saveAsNewRecording => 'حفظ كتسجيل جديد';

  @override
  String get trim_removeStretch => 'إزالة المقطع';

  @override
  String get trim_savedAsNewRecording => 'تم الحفظ كتسجيل جديد';

  @override
  String get trim_cutSaved => 'تم حفظ القص';

  @override
  String get trim_volumeAdjusted => 'تم ضبط الصوت';

  @override
  String get trim_saveCutTitle => 'حفظ القص';

  @override
  String get trim_saveOver => 'الحفظ فوق الأصل';

  @override
  String get trim_saveOverMeta => 'يبقى ما تبقّى فقط.';

  @override
  String get trim_saveAsNew => 'الحفظ كتسجيل جديد';

  @override
  String get trim_saveAsNewMeta => 'يبقى الأصل كما هو.';

  @override
  String get trim_stretchRemoved => 'تمت إزالة المقطع';

  @override
  String get trim_saveConfirmTitle => 'حفظ التغييرات؟';

  @override
  String get trim_copyFromPrevious => 'نسخ من السابق';

  @override
  String get trim_volume => 'مستوى الصوت';

  @override
  String get trim_volumeQuieter => 'أخفض';

  @override
  String get trim_volumeNormal => 'عادي';

  @override
  String get trim_volumeLouder => 'أعلى';

  @override
  String get trim_cutTitle => 'قص';

  @override
  String get trim_listen => 'استمع';

  @override
  String get trim_lookCloser => 'عرض عن قرب';

  @override
  String get trim_lookCloserGroup => 'عرض الموجة عن قرب';

  @override
  String trim_cutStart(String time) {
    return 'البداية $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'يبقى $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'يبقى $kept من $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'النهاية $time';
  }

  @override
  String get trim_cutEndsHint => 'اسحب القرصين لحذف البداية أو النهاية.';

  @override
  String get trim_cutStartDisc => 'البداية: اسحب لحذف البداية';

  @override
  String get trim_cutEndDisc => 'النهاية: اسحب لحذف النهاية';

  @override
  String get trim_takeOutStretch => 'حذف مقطع';

  @override
  String get trim_divideIntoParts => 'تقسيم إلى أجزاء';

  @override
  String trim_stretchStarts(String time) {
    return 'يبدأ $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'مقطع مدته $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'ينتهي $time';
  }

  @override
  String get trim_markStretchHint => 'اسحب القرصين لتحديد المقطع الذي سيُحذف.';

  @override
  String get trim_takeOut => 'حذف المقطع';

  @override
  String trim_takenOut(String start, String end) {
    return 'حُذف من $start إلى $end';
  }

  @override
  String get trim_takeOutAnother => 'حذف مقطع آخر';

  @override
  String get trim_stretchTakenHere => 'هنا حُذف مقطع';

  @override
  String trim_divisionAt(String time) {
    return 'تقسيم عند $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'الجزء $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'الجزء $n · مُزال';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'تقسيم عند $time. اسحب لتغيير موضعه';
  }

  @override
  String get trim_divideTitle => 'أين تقسم؟';

  @override
  String trim_divideHere(String time) {
    return 'قسّم هنا · $time';
  }

  @override
  String get trim_webWaveHint =>
      'انقر على الموجة للاستماع من هناك. اسحب علامة التقسيم لتغيير موضعها.';

  @override
  String trim_divideAtTime(String time) {
    return 'قسّم عند $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions تقسيم',
      many: '$divisions تقسيمًا',
      few: '$divisions تقسيمات',
      two: 'تقسيمان',
      one: 'تقسيم واحد',
      zero: 'لا تقسيم',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts جزء',
      many: '$parts جزءًا',
      few: '$parts أجزاء',
      two: 'جزءان',
      one: 'جزء واحد',
      zero: 'لا أجزاء',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'لا يوجد تقسيم';

  @override
  String get trim_undoLastDivision => 'تراجع عن الأخير';

  @override
  String get trim_partsTitle => 'الأجزاء';

  @override
  String get trim_partsBack => 'العودة إلى التقسيمات';

  @override
  String get trim_partsLead =>
      'كل جزء يصبح تسجيلًا. انقر على أحدها للاستماع إليه أو تغييره.';

  @override
  String get trim_partSameAsRecording => 'مثل التسجيل';

  @override
  String get trim_backToParts => 'العودة إلى الأجزاء';

  @override
  String trim_sameAsPart(int n) {
    return 'مثل الجزء $n';
  }

  @override
  String get trim_applyToAllParts => 'تطبيق على كل الأجزاء';

  @override
  String get trim_partDone => 'تم';

  @override
  String get trim_partTakenOut => 'مُزال: لا يصبح تسجيلًا';

  @override
  String get trim_partsHeading => 'الأجزاء';

  @override
  String get trim_joinAll => 'اجمع الكل من جديد';

  @override
  String get trim_partsHint =>
      'انقر على جزء لتعطيه تصنيفًا آخر. كل جزء يصبح تسجيلًا.';

  @override
  String trim_listenPart(int n) {
    return 'استمع إلى الجزء $n';
  }

  @override
  String get trim_partTakeOut => 'أزِل';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'أزِل الجزء $n';
  }

  @override
  String get trim_partTakeOutThis => 'أزِل هذا الجزء';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ثانية',
      few: '$n ثوانٍ',
      two: 'ثانيتان',
      one: 'ثانية واحدة',
      zero: '0 ثانية',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'تصنيف آخر';

  @override
  String get trim_partOtherClassificationHint =>
      'اختر النوع والفئة الفرعية وطريقة الكلام';

  @override
  String get trim_partOut => 'مُزال';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count جزء',
      many: 'حفظ $count جزءًا',
      few: 'حفظ $count أجزاء',
      two: 'حفظ جزأين',
      one: 'حفظ جزء واحد',
      zero: 'حفظ $count جزء',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تقسيم إلى $count تسجيل؟',
      many: 'تقسيم إلى $count تسجيلًا؟',
      few: 'تقسيم إلى $count تسجيلات؟',
      two: 'تقسيم إلى تسجيلين؟',
      one: 'تقسيم إلى تسجيل واحد؟',
      zero: 'تقسيم إلى $count تسجيل؟',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'يُحذف التسجيل الأصلي ويبقى $count جزء، كل منها كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
      many:
          'يُحذف التسجيل الأصلي ويبقى $count جزءًا، كل منها كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
      few:
          'يُحذف التسجيل الأصلي وتبقى $count أجزاء، كل منها كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
      two:
          'يُحذف التسجيل الأصلي ويبقى الجزآن، كل منهما كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
      one:
          'يُحذف التسجيل الأصلي ويبقى الجزء كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
      zero:
          'يُحذف التسجيل الأصلي ويبقى $count جزء، كل منها كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يُحذف التسجيل الأصلي ويبقى $count جزء، كل منها كتسجيل.',
      many: 'يُحذف التسجيل الأصلي ويبقى $count جزءًا، كل منها كتسجيل.',
      few: 'يُحذف التسجيل الأصلي وتبقى $count أجزاء، كل منها كتسجيل.',
      two: 'يُحذف التسجيل الأصلي ويبقى الجزآن، كل منهما كتسجيل.',
      one: 'يُحذف التسجيل الأصلي ويبقى الجزء كتسجيل.',
      zero: 'يُحذف التسجيل الأصلي ويبقى $count جزء، كل منها كتسجيل.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'تُستبعد الأجزاء المُزالة.',
      many: 'تُستبعد الأجزاء المُزالة.',
      few: 'تُستبعد الأجزاء المُزالة.',
      two: 'يُستبعد الجزآن المُزالان.',
      one: 'يُستبعد الجزء المُزال.',
      zero: 'تُستبعد الأجزاء المُزالة.',
    );
    return '$_temp0 $_temp1 لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get trim_divide => 'تقسيم';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قُسّم إلى $count تسجيل',
      many: 'قُسّم إلى $count تسجيلًا',
      few: 'قُسّم إلى $count تسجيلات',
      two: 'قُسّم إلى تسجيلين',
      one: 'قُسّم إلى تسجيل واحد',
      zero: 'قُسّم إلى $count تسجيل',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'بداية المقطع';

  @override
  String get trim_stretchEndDisc => 'نهاية المقطع';

  @override
  String get trim_somethingMustRemain => 'يجب أن يبقى جزء من التسجيل.';

  @override
  String get trim_dividingDontClose => 'جارٍ التقسيم، لا تغلق علامة التبويب';

  @override
  String get trim_savingDontClose => 'جارٍ الحفظ، لا تغلق علامة التبويب';

  @override
  String get trim_stillRunning =>
      'لم ينتهِ بعد. سيظهر التغيير هنا عندما يصبح جاهزًا.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'التصنيف البديل لهذا التسجيل مطابق للتصنيف الرئيسي. صحّحه قبل التقسيم.';

  @override
  String get common_fix => 'تصحيح';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'يُحذف الأصل، ويبقى $count جزء كتسجيلات. لا يمكن التراجع عن هذا الإجراء.',
      many:
          'يُحذف الأصل، ويبقى $count جزءًا كتسجيلات. لا يمكن التراجع عن هذا الإجراء.',
      few:
          'يُحذف الأصل، وتبقى $count أجزاء كتسجيلات. لا يمكن التراجع عن هذا الإجراء.',
      two:
          'يُحذف الأصل، ويبقى الجزآن كتسجيلين. لا يمكن التراجع عن هذا الإجراء.',
      one: 'يُحذف الأصل، ويبقى الجزء كتسجيل. لا يمكن التراجع عن هذا الإجراء.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يُحذف الأصل، ويبقى $count جزء كتسجيلات.',
      many: 'يُحذف الأصل، ويبقى $count جزءًا كتسجيلات.',
      few: 'يُحذف الأصل، وتبقى $count أجزاء كتسجيلات.',
      two: 'يُحذف الأصل، ويبقى الجزآن كتسجيلين.',
      one: 'يُحذف الأصل، ويبقى الجزء كتسجيل.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'تُستبعد الأجزاء $parts.',
      one: 'يُستبعد الجزء $parts.',
    );
    return '$_temp0 $_temp1 لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get trim_saveVolumeQuestion => 'حفظ مستوى الصوت؟';

  @override
  String get trim_saveVolumeBody =>
      'يُستبدل التسجيل بتسجيل جديد بمستوى صوت مُعدَّل. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get trim_volumeSaved => 'تم حفظ مستوى الصوت';

  @override
  String get trim_notSaved => 'تعذّر الحفظ.';

  @override
  String get common_see => 'عرض';

  @override
  String trim_recordedOn(String date) {
    return 'سُجّل في $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'استيراد الصوت';

  @override
  String get import_introTitle => 'إحضار ملفات صوتية من الجهاز';

  @override
  String get import_introNote => 'تكمل البطاقة لاحقًا.';

  @override
  String get import_chooseFiles => 'اختيار الملفات';

  @override
  String get import_formatsLine =>
      'MP3 أو WAV أو M4A أو OGG · حتى 2 GB لكل ملف';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جارٍ قراءة $count ملف صوتي…',
      many: 'جارٍ قراءة $count ملفًا صوتيًا…',
      few: 'جارٍ قراءة $count ملفات صوتية…',
      two: 'جارٍ قراءة ملفين صوتيين…',
      one: 'جارٍ قراءة ملف صوتي…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'جارٍ قراءة الملفات الصوتية';

  @override
  String get import_selectGenre => 'اختيار النوع';

  @override
  String get import_selectSubcategory => 'اختيار الفئة الفرعية';

  @override
  String get import_selectRegister => 'اختيار السجل';

  @override
  String get import_confirmImport => 'تأكيد الاستيراد';

  @override
  String get import_analyzing => 'جارٍ تحليل ملف الصوت...';

  @override
  String get import_selectFile => 'اختر ملفاً صوتياً للاستيراد';

  @override
  String get import_chooseFile => 'اختيار ملف';

  @override
  String get import_accessFailed => 'تعذر الوصول إلى الملف المحدد';

  @override
  String get import_unknownFile => 'ملف غير معروف';

  @override
  String get import_importAndSave => 'استيراد وحفظ';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملفات',
      one: 'ملف واحد',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'ملف فارغ';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count مقاطع صوتية',
      one: 'تم استيراد مقطع صوتي واحد',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'أسقط ملفات الصوت للاستيراد';

  @override
  String get import_dropActive => 'حرر للاستيراد';

  @override
  String get import_pickFailed => 'تعذّر فتح الملفات.';

  @override
  String import_writeFailed(String name) {
    return 'لم يُضَف $name.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يُفتح $count ملفًا: $names. استخدم MP3 أو WAV أو M4A أو OGG.',
      many: 'لم يُفتح $count ملفًا: $names. استخدم MP3 أو WAV أو M4A أو OGG.',
      few: 'لم تُفتح $count ملفات: $names. استخدم MP3 أو WAV أو M4A أو OGG.',
      two: 'لم يُفتح ملفان: $names. استخدم MP3 أو WAV أو M4A أو OGG.',
      one: 'لم يُفتح ملف واحد: $names. استخدم MP3 أو WAV أو M4A أو OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لم يُفتح $count ملفًا: $names. احفظها مرة أخرى بصيغة WAV عادية أو M4A.',
      many:
          'لم يُفتح $count ملفًا: $names. احفظها مرة أخرى بصيغة WAV عادية أو M4A.',
      few:
          'لم تُفتح $count ملفات: $names. احفظها مرة أخرى بصيغة WAV عادية أو M4A.',
      two: 'لم يُفتح ملفان: $names. احفظهما مرة أخرى بصيغة WAV عادية أو M4A.',
      one: 'لم يُفتح $names. احفظه مرة أخرى بصيغة WAV عادية أو M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تجاوز $count ملفًا 2 GB: $names.',
      many: 'تجاوز $count ملفًا 2 GB: $names.',
      few: 'تجاوزت $count ملفات 2 GB: $names.',
      two: 'تجاوز ملفان 2 GB: $names.',
      one: 'تجاوز ملف واحد 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'استئناف الرفع المتوقف';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return 'لم يكتمل رفع \"$name\" ($size). تابع من حيث توقف.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return 'لم يكتمل رفع \"$name\" ($size). اختر الملف نفسه مرة أخرى للمتابعة.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'هذا ملف مختلف. اختر الملف نفسه تمامًا الذي كنت ترفعه.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'توقف الإرسال عند $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. اختر الملف نفسه مرة أخرى للمتابعة.';
  }

  @override
  String get recording_pickFileAgain => 'اختيار الملف';

  @override
  String import_largeFileWarning(String size) {
    return 'ملف كبير ($size). أبقِ هذه التبويبة مفتوحة حتى ينتهي الرفع.';
  }

  @override
  String get import_dropTitle => 'اسحب الملفات الصوتية إلى هنا';

  @override
  String get import_needsDescription =>
      'يحتاج كل ملف صوتي إلى وصف قبل الإرسال.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف صوتي للإرسال',
      many: '$count ملفًا صوتيًا للإرسال',
      few: '$count ملفات صوتية للإرسال',
      two: 'ملفان صوتيان للإرسال',
      one: 'ملف صوتي واحد للإرسال',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'إزالة $name من القائمة';
  }

  @override
  String get import_descriptionHint =>
      'عمّ يتحدث هذا الملف الصوتي، في 20 حرفًا على الأقل';

  @override
  String get import_genreField => 'النوع والفئة الفرعية';

  @override
  String get import_speechField => 'كيف كان الكلام';

  @override
  String get import_toldByField => 'من رواه';

  @override
  String get import_chooseLater => 'اختر لاحقًا';

  @override
  String get import_dropMore => 'اسحب المزيد من الملفات الصوتية إلى هنا';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف صوتي',
      many: '$count ملفًا صوتيًا',
      few: '$count ملفات صوتية',
      two: 'ملفان صوتيان',
      one: 'ملف صوتي واحد',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      'يحتاج كل ملف صوتي إلى وصف. من دون النوع أو الفئة الفرعية أو كيف كان الكلام أو من رواه، يُرفع الملف ويبقى في «ينقصه شيء» حتى يكتمل. عند الضغط على «إرسال»، تُرفع الملفات فورًا.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إرسال $count ملف صوتي',
      many: 'إرسال $count ملفًا صوتيًا',
      few: 'إرسال $count ملفات صوتية',
      two: 'إرسال ملفين صوتيين',
      one: 'إرسال ملف صوتي واحد',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'اكتب عمّ يتحدث هذا الملف الصوتي، في 20 حرفًا على الأقل.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملف صوتي بلا وصف.',
      many: '$count ملفًا صوتيًا بلا وصف.',
      few: '$count ملفات صوتية بلا وصف.',
      two: 'ملفان صوتيان بلا وصف.',
      one: 'ملف صوتي واحد بلا وصف.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'تم';

  @override
  String get import_withoutGenre =>
      'من دون نوع، يدخل الملف الصوتي على أنه «غير مصنف».';

  @override
  String get import_sameForAll => 'نفس النوع والراوي للجميع';

  @override
  String get sendState_queued => 'في الانتظار';

  @override
  String get import_keepTabOpen => 'لا تغلق علامة التبويب أثناء الإرسال.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إرسال $count مقطع صوتي',
      many: 'تم إرسال $count مقطعًا صوتيًا',
      few: 'تم إرسال $count مقاطع صوتية',
      two: 'تم إرسال مقطعين صوتيين',
      one: 'تم إرسال مقطع صوتي واحد',
      zero: 'لم يُرسل أي مقطع صوتي',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'عرض';

  @override
  String get sendState_notSent => 'لم يُرسل';

  @override
  String import_notSentName(String name) {
    return 'لم يُرسل $name.';
  }

  @override
  String get moveCategory_title => 'نقل الفئة';

  @override
  String get moveCategory_genre => 'النوع';

  @override
  String get moveCategory_subcategory => 'الفئة الفرعية';

  @override
  String get moveCategory_selectSubcategory => 'اختيار الفئة الفرعية';

  @override
  String get cleaning_needsCleaning => 'يحتاج تنظيف';

  @override
  String get cleaning_cleaning => 'جارٍ التنظيف...';

  @override
  String get cleaning_cleaned => 'تم التنظيف';

  @override
  String get cleaning_cleanFailed => 'فشل التنظيف';

  @override
  String get sync_uploading => 'جارٍ الرفع...';

  @override
  String sync_pending(int count) {
    return '$count قيد الانتظار';
  }

  @override
  String get sync_waitingForWifi =>
      'عمليات الرفع تنتظر Wi-Fi. أوقف \"الرفع عبر Wi-Fi فقط\" للإرسال عبر بيانات الهاتف.';

  @override
  String get profile_photoUpdated => 'تم تحديث صورة الملف الشخصي';

  @override
  String get profile_editName => 'تعديل اسم العرض';

  @override
  String get profile_nameHint => 'اسمك';

  @override
  String get profile_nameUpdated => 'تم تحديث الاسم';

  @override
  String get profile_uploadingPhoto => 'جارٍ إرسال الصورة';

  @override
  String get profile_photoFailed => 'تعذّر تغيير الصورة. حاول مرة أخرى.';

  @override
  String profile_version(String version) {
    return 'الإصدار $version';
  }

  @override
  String get profile_administration => 'الإدارة';

  @override
  String get profile_adminDashboard => 'لوحة المشرف';

  @override
  String get profile_adminSubtitle => 'المشاريع والتنظيف';

  @override
  String get profile_account => 'الحساب';

  @override
  String get profile_logOut => 'تسجيل الخروج';

  @override
  String get profile_deleteAccount => 'حذف الحساب';

  @override
  String get profile_deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get profile_deleteAccountFailed => 'تعذّر حذف الحساب. حاول مرة أخرى.';

  @override
  String get profile_deleteAccountWarning =>
      'هذا الإجراء دائم ولا يمكن التراجع عنه. سيتم حذف حسابك، لكن تسجيلاتك المرفوعة ستبقى محفوظة لمشاريع اللغات.';

  @override
  String profile_typeDelete(String word) {
    return 'اكتب $word للتأكيد';
  }

  @override
  String get profile_clearCacheTitle => 'تحرير المساحة؟';

  @override
  String get profile_clearCacheMessage =>
      'يحذف من الجهاز التسجيلات التي أُرسلت. أما التي لم تُرسل بعد فتبقى هنا.';

  @override
  String get profile_cacheCleared => 'تم تحرير المساحة';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحرير المساحة. بقي $count تسجيل لأنها لم تُرسل بعد.',
      many: 'تم تحرير المساحة. بقي $count تسجيلاً لأنها لم تُرسل بعد.',
      few: 'تم تحرير المساحة. بقيت $count تسجيلات لأنها لم تُرسل بعد.',
      two: 'تم تحرير المساحة. بقي تسجيلان لأنهما لم يُرسلا بعد.',
      one: 'تم تحرير المساحة. بقي تسجيل واحد لأنه لم يُرسل بعد.',
      zero: 'تم تحرير المساحة. لم يبقَ أي تسجيل.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count تسجيل لأنها لم تُرسل بعد.',
      many: 'بقي $count تسجيلاً لأنها لم تُرسل بعد.',
      few: 'بقيت $count تسجيلات لأنها لم تُرسل بعد.',
      two: 'بقي تسجيلان لأنهما لم يُرسلا بعد.',
      one: 'بقي تسجيل واحد لأنه لم يُرسل بعد.',
      zero: 'لم يبقَ أي تسجيل.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر حذف $count تسجيل. لم تُحرَّر تلك المساحة.',
      many: 'تعذّر حذف $count تسجيلاً. لم تُحرَّر تلك المساحة.',
      few: 'تعذّر حذف $count تسجيلات. لم تُحرَّر تلك المساحة.',
      two: 'تعذّر حذف تسجيلين. لم تُحرَّر تلك المساحة.',
      one: 'تعذّر حذف تسجيل واحد. لم تُحرَّر تلك المساحة.',
      zero: 'لم يتعذّر حذف أي تسجيل.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'انضممت إلى \"$name\" بنجاح';
  }

  @override
  String get profile_inviteDeclined => 'تم رفض الدعوة';

  @override
  String get profile_language => 'اللغة';

  @override
  String profile_lastSync(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get profile_send => 'الإرسال';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بانتظار الإرسال',
      many: '$count بانتظار الإرسال',
      few: '$count بانتظار الإرسال',
      two: '$count بانتظار الإرسال',
      one: '$count بانتظار الإرسال',
      zero: '$count بانتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جارٍ إرسال $count تسجيل',
      many: 'جارٍ إرسال $count تسجيلًا',
      few: 'جارٍ إرسال $count تسجيلات',
      two: 'جارٍ إرسال تسجيلين',
      one: 'جارٍ إرسال تسجيل واحد',
      zero: 'جارٍ إرسال $count تسجيل',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'تم إرسال كل شيء';

  @override
  String get profile_syncNow => 'مزامنة الآن';

  @override
  String get profile_wifiOnly => 'الرفع عبر Wi-Fi فقط';

  @override
  String get profile_autoRemove => 'حذف ما أُرسل من الجهاز';

  @override
  String get profile_clearCache => 'تحرير المساحة الآن';

  @override
  String get profile_device => 'الجهاز';

  @override
  String get profile_deviceSpace => 'مساحة الجهاز';

  @override
  String profile_freeSpace(String size) {
    return '$size متاحة';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'تشغل التسجيلات $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'المساحة المتاحة';

  @override
  String get profile_cannotMeasure => 'تعذّر القياس الآن';

  @override
  String get profile_freeUp => 'تحرير';

  @override
  String get profile_decline => 'رفض';

  @override
  String get profile_accept => 'قبول';

  @override
  String get admin_title => 'الإدارة';

  @override
  String get admin_overview => 'نظرة عامة';

  @override
  String get admin_projects => 'المشاريع';

  @override
  String get admin_cleaning => 'التنظيف';

  @override
  String get admin_accessRequired => 'لمشرفي المنصة فقط.';

  @override
  String get admin_offline =>
      'لا يوجد اتصال بالإنترنت. تعود الأرقام عند عودته.';

  @override
  String get admin_statsNotLoaded =>
      'تعذّر تحميل الأرقام. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get admin_projectsNotLoaded =>
      'تعذّر تحميل المشاريع. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get admin_cleaningNotLoaded =>
      'تعذّر تحميل قائمة انتظار التنظيف. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get admin_statsNotLoadedWeb => 'تعذّر تحميل الأرقام.';

  @override
  String get admin_projectsNotLoadedWeb => 'تعذّر تحميل المشاريع.';

  @override
  String get admin_cleaningNotLoadedWeb => 'تعذّر تحميل قائمة انتظار التنظيف.';

  @override
  String get admin_totalProjects => 'مشاريع';

  @override
  String get admin_languages => 'لغات';

  @override
  String get admin_recordings => 'تسجيلات';

  @override
  String get admin_totalHours => 'مسجّلة في المجموع';

  @override
  String get admin_activeUsers => 'أشخاص نشطون';

  @override
  String get admin_projectName => 'الاسم';

  @override
  String get admin_projectColumn => 'المشروع';

  @override
  String get admin_projectLanguage => 'اللغة';

  @override
  String get admin_projectMembers => 'الأعضاء';

  @override
  String get admin_projectRecordings => 'التسجيلات';

  @override
  String get admin_projectDuration => 'المدة';

  @override
  String get admin_projectCreated => 'تاريخ الإنشاء';

  @override
  String get admin_noProjects => 'لا توجد مشاريع بعد.';

  @override
  String get admin_unknownLanguage => 'لغة غير معروفة';

  @override
  String get admin_allProjects => 'كل المشاريع';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشروع',
      many: '$count مشروعًا',
      few: '$count مشاريع',
      two: 'مشروعان',
      one: 'مشروع واحد',
      zero: 'لا مشاريع',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'لا أعضاء',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل',
      many: '$count تسجيلًا',
      few: '$count تسجيلات',
      two: 'تسجيلان',
      one: 'تسجيل واحد',
      zero: 'لا تسجيلات',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'لا تسجيلات';

  @override
  String get admin_descriptionOptional => 'الوصف (اختياري)';

  @override
  String admin_cleanSelected(int count) {
    return 'تنظيف المحدد ($count)';
  }

  @override
  String get admin_refreshCleaning => 'تحديث قائمة التنظيف';

  @override
  String get admin_noCleaningRecordings => 'لا توجد تسجيلات مُعلّمة للتنظيف';

  @override
  String get admin_cleanOnComputer =>
      'افتح على الحاسوب لتنظيف الصوت. هنا ترى قائمة الانتظار.';

  @override
  String get admin_inQueue => 'في قائمة الانتظار';

  @override
  String get admin_cleaningTitle => 'العنوان';

  @override
  String get admin_cleaningDuration => 'المدة';

  @override
  String get admin_cleaningSize => 'الحجم';

  @override
  String get admin_cleaningFormat => 'الصيغة';

  @override
  String get admin_cleaningRecorded => 'تاريخ التسجيل';

  @override
  String get admin_clean => 'تنظيف';

  @override
  String get admin_markAll => 'تحديد الكل';

  @override
  String admin_markRecording(String title) {
    return 'تحديد $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'تنظيف $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count في القائمة';
  }

  @override
  String admin_markedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محددة',
      many: '$count محددة',
      few: '$count محددة',
      two: 'اثنتان محددتان',
      one: 'واحدة محددة',
      zero: 'لا شيء محدد',
    );
    return '$_temp0';
  }

  @override
  String get admin_cleaningTriggered => 'تم بدء التنظيف';

  @override
  String get admin_cleaningFailed => 'فشل في بدء التنظيف';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'البقية لم تبدأ.',
      many: 'البقية لم تبدأ.',
      few: 'البقية لم تبدأ.',
      two: 'الأخريان لم تبدآ.',
      one: 'الأخرى لم تبدأ.',
      zero: '',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'تم بدء التنظيف لـ $success من $total تسجيلات';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date الساعة $time';
  }

  @override
  String get genre_narrative => 'سردي';

  @override
  String get genre_narrativeDesc =>
      'القصص والروايات والأشكال السردية من التراث الشفهي';

  @override
  String get genre_poeticSong => 'شعر / أغنية';

  @override
  String get genre_poeticSongDesc =>
      'التقاليد الشفهية الموسيقية والشعرية بما في ذلك التراتيل والمراثي وشعر الحكمة';

  @override
  String get genre_instructional => 'تعليمي / تنظيمي';

  @override
  String get genre_instructionalDesc =>
      'القوانين والطقوس والإجراءات والأشكال التعليمية';

  @override
  String get genre_oralDiscourse => 'الخطاب الشفهي';

  @override
  String get genre_oralDiscourseDesc =>
      'الخطب والتعاليم والصلوات والأشكال الخطابية الشفهية';

  @override
  String get genre_narrativeShort => 'السرد';

  @override
  String get genre_poeticSongShort => 'الشعر';

  @override
  String get genre_instructionalShort => 'التعليم';

  @override
  String get genre_oralDiscourseShort => 'الخطاب';

  @override
  String get sub_historicalNarrative => 'سرد تاريخي';

  @override
  String get sub_personalAccount => 'رواية شخصية / شهادة';

  @override
  String get sub_parable => 'مثل / قصة توضيحية';

  @override
  String get sub_originStory => 'قصة الأصل / الخلق';

  @override
  String get sub_legend => 'أسطورة / قصة بطل';

  @override
  String get sub_visionNarrative => 'سرد رؤيا أو حلم';

  @override
  String get sub_genealogy => 'سلسلة أنساب';

  @override
  String get sub_eventReport => 'تقرير حدث حديث';

  @override
  String get sub_hymn => 'ترنيمة / نشيد عبادة';

  @override
  String get sub_lament => 'رثاء';

  @override
  String get sub_funeralDirge => 'نشيد جنائزي';

  @override
  String get sub_victorySong => 'نشيد نصر / احتفال';

  @override
  String get sub_loveSong => 'أغنية حب';

  @override
  String get sub_tauntSong => 'أغنية سخرية / استهزاء';

  @override
  String get sub_blessing => 'بركة';

  @override
  String get sub_curse => 'لعنة';

  @override
  String get sub_wisdomPoem => 'قصيدة حكمة / مثل';

  @override
  String get sub_didacticPoetry => 'شعر تعليمي';

  @override
  String get sub_legalCode => 'قانون / تشريع';

  @override
  String get sub_ritual => 'طقس / ليتورجيا';

  @override
  String get sub_procedure => 'إجراء / تعليمات';

  @override
  String get sub_listInventory => 'قائمة / جرد';

  @override
  String get sub_propheticOracle => 'نبوءة / خطاب نبوي';

  @override
  String get sub_exhortation => 'وعظ / خطبة';

  @override
  String get sub_wisdomTeaching => 'تعليم الحكمة';

  @override
  String get sub_prayer => 'صلاة';

  @override
  String get sub_dialogue => 'حوار';

  @override
  String get sub_epistle => 'رسالة';

  @override
  String get sub_apocalypticDiscourse => 'خطاب نهاية الأزمنة';

  @override
  String get sub_ceremonialSpeech => 'خطاب احتفالي';

  @override
  String get sub_communityMemory => 'ذاكرة المجتمع';

  @override
  String get sub_historicalNarrativeDesc =>
      'روايات الأحداث والحروب واللحظات المفصلية في التاريخ';

  @override
  String get sub_personalAccountDesc =>
      'قصص شخصية عن التجارب الحياتية والإيمان';

  @override
  String get sub_parableDesc => 'قصص رمزية تُعلّم دروساً أخلاقية أو روحية';

  @override
  String get sub_originStoryDesc => 'قصص عن كيفية نشأة الأشياء';

  @override
  String get sub_legendDesc => 'حكايات أشخاص بارزين وأعمالهم العظيمة';

  @override
  String get sub_visionNarrativeDesc => 'روايات الرؤى الإلهية والأحلام النبوية';

  @override
  String get sub_genealogyDesc => 'سجلات سلالات العائلات والأنساب';

  @override
  String get sub_eventReportDesc => 'تقارير الأحداث الأخيرة في المجتمع';

  @override
  String get sub_hymnDesc => 'أناشيد التسبيح والعبادة لله';

  @override
  String get sub_lamentDesc => 'تعبيرات الحزن والأسى والحداد';

  @override
  String get sub_funeralDirgeDesc => 'أناشيد تُؤدّى أثناء مراسم الحداد والدفن';

  @override
  String get sub_victorySongDesc =>
      'أناشيد الاحتفال بالانتصارات والمناسبات السعيدة';

  @override
  String get sub_loveSongDesc => 'أغانٍ تعبّر عن الحب والإخلاص';

  @override
  String get sub_tauntSongDesc => 'أغانٍ ساخرة موجهة للأعداء أو غير المؤمنين';

  @override
  String get sub_blessingDesc => 'كلمات تستدعي الرعاية والحماية الإلهية';

  @override
  String get sub_curseDesc => 'إعلانات الحكم أو العاقبة الإلهية';

  @override
  String get sub_wisdomPoemDesc => 'أمثال وقصائد تنقل الحكمة العملية';

  @override
  String get sub_didacticPoetryDesc => 'أعمال شعرية مصممة للتعليم والإرشاد';

  @override
  String get sub_legalCodeDesc => 'القواعد والأنظمة ولوائح العهد';

  @override
  String get sub_ritualDesc => 'أشكال العبادة والاحتفالات المقدسة المحددة';

  @override
  String get sub_procedureDesc => 'إرشادات عملية وتوجيهات خطوة بخطوة';

  @override
  String get sub_listInventoryDesc => 'فهارس وتعدادات وسجلات منظمة';

  @override
  String get sub_propheticOracleDesc => 'رسائل مُقدّمة باسم الله';

  @override
  String get sub_exhortationDesc => 'خطب تحث على العمل الأخلاقي والروحي';

  @override
  String get sub_wisdomTeachingDesc => 'تعليم حول العيش بحكمة واستقامة';

  @override
  String get sub_prayerDesc => 'كلمات موجهة لله في العبادة أو الدعاء';

  @override
  String get sub_dialogueDesc => 'محادثات وتبادلات بين الأشخاص';

  @override
  String get sub_epistleDesc => 'رسائل مكتوبة موجهة للمجتمعات أو الأفراد';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'إعلانات عن نهاية الأزمنة وخطة الله';

  @override
  String get sub_ceremonialSpeechDesc =>
      'خطب رسمية للمناسبات الرسمية أو المقدسة';

  @override
  String get sub_communityMemoryDesc => 'ذكريات مشتركة تحفظ هوية المجموعة';

  @override
  String get register_intimate => 'حميمي';

  @override
  String get register_casual => 'غير رسمي / عادي';

  @override
  String get register_consultative => 'استشاري';

  @override
  String get register_formal => 'رسمي';

  @override
  String get register_ceremonial => 'احتفالي';

  @override
  String get register_elderAuthority => 'كبير / ذو سلطة';

  @override
  String get register_religiousWorship => 'ديني / عبادي';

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
  String get locale_selectLanguage => 'اللغة';

  @override
  String get filter_all => 'الكل';

  @override
  String get filter_pending => 'قيد الانتظار';

  @override
  String get filter_uploaded => 'تم الرفع';

  @override
  String get filter_needsCleaning => 'يحتاج تنظيف';

  @override
  String get filter_unclassified => 'غير مصنف';

  @override
  String get filter_missingDescription => 'بدون وصف';

  @override
  String get detail_duration => 'المدة';

  @override
  String get detail_size => 'الحجم';

  @override
  String get detail_cleaning => 'التنظيف';

  @override
  String get detail_retry => 'إعادة المحاولة';

  @override
  String get detail_notFlagged => 'غير مُعلّم';

  @override
  String get action_flagClean => 'تعليم للتنظيف';

  @override
  String get action_clearFlag => 'إزالة التعليم';

  @override
  String get projectPage_recordings => 'تسجيلات';

  @override
  String get projectPage_hoursRecorded => 'ساعات مسجلة';

  @override
  String get projectPage_incomplete => 'بلا بيانات';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل ببيانات غير مكتملة',
      many: '$count تسجيلًا ببيانات غير مكتملة',
      few: '$count تسجيلات ببيانات غير مكتملة',
      two: 'تسجيلان ببيانات غير مكتملة',
      one: 'تسجيل واحد ببيانات غير مكتملة',
      zero: 'لا تسجيلات ببيانات غير مكتملة',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'نشط';

  @override
  String get recording_paused => 'متوقف مؤقتاً';

  @override
  String get recording_menuKeepsRecording =>
      'يمكنك استخدام القائمة أثناء التسجيل. يستمر التسجيل.';

  @override
  String get recording_recording => 'جارٍ التسجيل';

  @override
  String get recording_tapToRecord => 'انقر للتسجيل';

  @override
  String get recording_sensitivity => 'الحساسية';

  @override
  String get recording_sensitivityLow => 'منخفض';

  @override
  String get recording_sensitivityMed => 'متوسط';

  @override
  String get recording_sensitivityHigh => 'مرتفع';

  @override
  String get recording_stopRecording => 'إيقاف التسجيل';

  @override
  String get recording_stop => 'إيقاف وحفظ';

  @override
  String get recording_resume => 'متابعة';

  @override
  String get recording_resumeSpoken => 'متابعة التسجيل';

  @override
  String get recording_minimize => 'تصغير';

  @override
  String get recording_minimizeSpoken =>
      'تصغير. يستمر التسجيل بينما تستخدم التطبيق';

  @override
  String get recording_pause => 'إيقاف مؤقت';

  @override
  String get quickRecord_subtitle => 'تصنيف لاحقاً';

  @override
  String get quickRecord_classifyLater => 'تصنيف لاحقاً';

  @override
  String get classify_title => 'تصنيف التسجيل';

  @override
  String get classify_action => 'تصنيف';

  @override
  String get classify_success => 'تم تصنيف التسجيل';

  @override
  String get classify_register => 'السجل';

  @override
  String get classify_selectRegister => 'اختر السجل';

  @override
  String get classify_predominantHeader => 'التصنيف السائد';

  @override
  String get classify_addAlternativeTitle => 'غامض؟ أضف تصنيفًا بديلاً';

  @override
  String get classify_secondaryNote =>
      'فقط التصنيف السائد يُحتسب في إجماليات زمن النوع.';

  @override
  String get classify_secondaryGenre => 'النوع الثانوي';

  @override
  String get classify_secondarySubcategory => 'الفئة الفرعية الثانوية';

  @override
  String get classify_secondaryRegister => 'السجل الثانوي';

  @override
  String get classify_clearAlternative => 'مسح البديل';

  @override
  String get recording_removeSecondary => 'إزالة التصنيف البديل';

  @override
  String get recording_secondaryRemoved => 'تمت إزالة التصنيف البديل';

  @override
  String get recording_secondaryCollisionBanner =>
      'هذا التسجيل له نفس التصنيف الأساسي والثانوي. امسح الثانوي أو غيّر الأساسي للمزامنة.';

  @override
  String get recording_clearSecondary => 'مسح الثانوي';

  @override
  String get recording_unclassified => 'غير مصنف';

  @override
  String get recording_unclassifiedDesc => 'تسجيلات بانتظار التصنيف';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'يضم التسجيلات التي لا تزال بانتظار التصنيف';

  @override
  String get recording_selectMicrophone => 'الميكروفون';

  @override
  String get recording_builtInMicrophone => 'الافتراضي للجهاز';

  @override
  String get recording_micPermissionNeeded => 'اسمح بالميكروفون لرؤية القائمة.';

  @override
  String get recording_micPermissionButton => 'السماح';

  @override
  String get recording_micPermissionDenied =>
      'الميكروفون محظور في إعدادات الجهاز.';

  @override
  String get recording_noDevicesFound =>
      'لم يتم العثور على ميكروفون. يبقى الافتراضي للجهاز.';

  @override
  String get recording_storageLowWarnTitle => 'المساحة قليلة';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'تتسع لنحو $minutes دقيقة من التسجيل.';
  }

  @override
  String get recording_storageRefuseTitle => 'لا توجد مساحة للتسجيل';

  @override
  String get recording_storageRefuseBody =>
      'احذف من الجهاز ما تم إرساله بالفعل.';

  @override
  String get recording_storageNotNow => 'ليس الآن';

  @override
  String get recording_storageFree => 'تحرير المساحة';

  @override
  String get recording_storageRecord => 'تسجيل';

  @override
  String get recording_micBlockedTitle => 'الميكروفون محظور';

  @override
  String get recording_micBlockedBody =>
      'اسمح بالميكروفون في إعدادات الجهاز لكي تسجّل.';

  @override
  String get recording_micBlockedOpenSettings => 'فتح الإعدادات';

  @override
  String get recording_storageBandTitle => 'المساحة قليلة.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'تتسع لنحو $minutes دقيقة.',
      zero: 'تتسع لأقل من دقيقة.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'تم إيقاف التسجيل بسبب نفاد مساحة التخزين. تم حفظ تقدمك.';

  @override
  String recording_savedAt(String time) {
    return 'تم الحفظ في $time';
  }

  @override
  String get recording_continuedInBackground => 'استمر التسجيل في الخلفية.';

  @override
  String get recording_cancel => 'إلغاء';

  @override
  String get recording_recoverTitle => 'هل تريد استعادة التسجيل المتوقف؟';

  @override
  String recording_recoverBody(int minutes) {
    return 'وجدنا حوالي $minutes دقيقة من الصوت من جلسة سابقة.';
  }

  @override
  String get recording_recoverButton => 'استعادة';

  @override
  String get recording_recoverDiscard => 'تجاهل';

  @override
  String get recording_recoverFailedLastSegment =>
      'تعذرت قراءة بعض الصوت قرب النهاية وتم تخطيه.';

  @override
  String get recording_finishFirst => 'أنت تسجّل الآن. أنهِ التسجيل أولًا.';

  @override
  String get recording_inProgressNotificationTitle => 'جاري التسجيل';

  @override
  String get recording_inProgressNotificationBody => 'اضغط للعودة إلى التطبيق';

  @override
  String get recording_finalizing => 'إنهاء التسجيل…';

  @override
  String get recording_combiningSegments => 'دمج الأجزاء…';

  @override
  String get recording_compressingAudio => 'ضغط الصوت…';

  @override
  String get recording_finalizationDegradedHint => 'قد تكون جودة الصوت منخفضة.';

  @override
  String get recording_notSavedTitle => 'تعذّر الحفظ';

  @override
  String get recording_notSavedKept =>
      'بقي الصوت في «للحفظ». يمكنك حفظه من هناك.';

  @override
  String get recording_seeKept => 'عرض «للحفظ»';

  @override
  String get recording_nothingKept => 'لم يُحفظ أي صوت.';

  @override
  String get recording_recordAnew => 'سجّل من جديد';

  @override
  String get recording_micRefusedWeb => 'لم يسمح المتصفح باستخدام الميكروفون.';

  @override
  String get recording_micRefusedWebHint =>
      'اسمح بالميكروفون من القفل بجانب العنوان.';

  @override
  String get recording_browserCannotKeepTitle =>
      'لا يستطيع هذا المتصفح حفظ التسجيل';

  @override
  String get recording_browserCannotKeepBody =>
      'اخرج من النافذة الخاصة أو وفّر مساحة على الجهاز أو استخدم متصفحًا آخر.';

  @override
  String get recording_finalizationFailedBody =>
      'حاولنا استرداد الصوت لكن لم تكن هناك أجزاء متاحة.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'لم نتمكن من إنهاء معالجة هذا التسجيل. إنه محفوظ ضمن تسجيلاتك غير المحفوظة.';

  @override
  String get recording_finalizationErrorBack => 'رجوع';

  @override
  String get recording_discardAndReturn => 'تجاهل والعودة';

  @override
  String get recording_savingRecording => 'جارٍ الحفظ';

  @override
  String get recording_processingYourAudio => 'جارٍ معالجة الصوت';

  @override
  String get recording_dontCloseSaveNext =>
      'لا تغلق التطبيق. ستُفتح البطاقة بعد ذلك.';

  @override
  String get recording_stageShortFinalizing => 'الإنهاء';

  @override
  String get recording_stageShortCombining => 'الدمج';

  @override
  String get recording_stageShortCompressing => 'الضغط';

  @override
  String get recording_savedQualityReduced =>
      'تم الحفظ. ربما فقد الصوت بعض جودته.';

  @override
  String get recording_savingPleaseWait => 'جارٍ حفظ التسجيل. انتظر قليلاً.';

  @override
  String get profile_defaultMicrophone => 'الميكروفون';

  @override
  String get profile_systemDefault => 'الافتراضي للجهاز';

  @override
  String get profile_browserDefault => 'الافتراضي للمتصفح';

  @override
  String get error_network =>
      'تعذر الوصول إلى الخادم. يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى.';

  @override
  String get error_secureConnection =>
      'تعذر إنشاء اتصال آمن. يرجى المحاولة مرة أخرى لاحقاً.';

  @override
  String get error_timeout =>
      'انتهت مهلة الطلب. يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get error_invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة. يرجى المحاولة مرة أخرى.';

  @override
  String get error_userNotFound =>
      'لم يتم العثور على حساب بهذا البريد الإلكتروني.';

  @override
  String get error_accountExists => 'يوجد حساب بهذا البريد الإلكتروني بالفعل.';

  @override
  String get error_emailRequired => 'يرجى إدخال بريدك الإلكتروني.';

  @override
  String get error_passwordRequired => 'يرجى إدخال كلمة المرور.';

  @override
  String get error_sessionExpired =>
      'انتهت صلاحية جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get error_profileLoadFailed =>
      'تعذر تحميل ملفك الشخصي. يرجى المحاولة مرة أخرى.';

  @override
  String get error_profileUpdateFailed =>
      'تعذر تحديث ملفك الشخصي. يرجى المحاولة مرة أخرى.';

  @override
  String get error_imageUploadFailed =>
      'تعذر رفع الصورة. يرجى المحاولة مرة أخرى.';

  @override
  String get error_notAuthenticated =>
      'لم تقم بتسجيل الدخول. يرجى تسجيل الدخول والمحاولة مرة أخرى.';

  @override
  String get error_noPermission => 'ليس لديك صلاحية للقيام بهذا الإجراء.';

  @override
  String get error_generic => 'حدث خطأ ما. يرجى المحاولة مرة أخرى لاحقاً.';

  @override
  String get common_close => 'إغلاق';

  @override
  String get storyteller_title => 'الرواة';

  @override
  String get storyteller_singular => 'راوٍ';

  @override
  String get storyteller_addNew => 'إضافة راوٍ';

  @override
  String get storyteller_createTitle => 'راوٍ جديد';

  @override
  String get storyteller_editTitle => 'تعديل الراوي';

  @override
  String get storyteller_speakerName => 'الاسم';

  @override
  String get storyteller_sex => 'الجنس';

  @override
  String get storyteller_sexMale => 'ذكر';

  @override
  String get storyteller_sexFemale => 'أنثى';

  @override
  String get storyteller_age => 'العمر (اختياري)';

  @override
  String get storyteller_location => 'المكان (اختياري)';

  @override
  String get storyteller_dialect => 'اللهجة (اختياري)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'أؤكد أن الشخص وافق على تسجيله، بنموذج موقّع أو بموافقة منطوقة ومسجلة.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'قبل التسجيل، اطلب موافقة الشخص: نموذجًا موقّعًا، أو موافقة منطوقة بصوت عالٍ ومسجلة. احتفظ بهذا السجل لدى من يتولى المشروع.';

  @override
  String get storyteller_createRequiresConnection =>
      'يتطلب إنشاء راوٍ اتصالًا بالإنترنت.';

  @override
  String get storyteller_deleteTitle => 'حذف الراوي؟';

  @override
  String storyteller_deleteMessage(String name) {
    return 'ستبقى تسجيلات $name بلا راوٍ.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'تسجيلات $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل',
      many: '$count تسجيلًا',
      few: '$count تسجيلات',
      two: 'تسجيلان',
      one: 'تسجيل واحد',
      zero: 'لا توجد تسجيلات بعد',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'حذف الراوي';

  @override
  String get storyteller_deleted => 'تم حذف الراوي';

  @override
  String get storyteller_deleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get storyteller_selectHint => 'اختر راويًا';

  @override
  String get storyteller_required => 'الراوي مطلوب';

  @override
  String get storyteller_searchPlaceholder => 'ابحث عن الرواة';

  @override
  String get storyteller_empty => 'لا يوجد رواة بعد';

  @override
  String get storyteller_emptyDescription =>
      'أنشئ راويًا للمشروع لتعيينه إلى التسجيلات.';

  @override
  String get storyteller_offlineNoCache =>
      'لا يوجد إنترنت. يظهر الرواة عند اتصالك.';

  @override
  String get storyteller_searchByNameOrPlace => 'ابحث بالاسم أو المكان';

  @override
  String get storyteller_recent => 'الأخيرون';

  @override
  String get storyteller_all => 'الجميع';

  @override
  String get storyteller_newOne => 'راوٍ جديد';

  @override
  String get storyteller_ageValidator => 'اكتب عمرًا بين 1 و120.';

  @override
  String get storyteller_howToRecordConsent => 'كيف تُسجَّل الموافقة';

  @override
  String get storyteller_gotIt => 'فهمت';

  @override
  String get storyteller_dialectHint => 'مثال: كاينغانغ من بارانا';

  @override
  String get storyteller_nameHint => 'مثال: Dona Iraci';

  @override
  String get storyteller_ageHint => 'مثال: 72';

  @override
  String get storyteller_locationHint => 'مثال: Rio das Cobras';

  @override
  String get storyteller_saved => 'تم حفظ الراوي';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age سنة';
  }

  @override
  String get filters_sheetTitle => 'تصفية';

  @override
  String filters_removeFilter(String name) {
    return 'إزالة عامل التصفية $name';
  }

  @override
  String get filters_sectionStatus => 'الحالة على هذا الجهاز';

  @override
  String get filters_sectionStatusHint =>
      'يصفّي التسجيلات الظاهرة على الشاشة. يعمل دون اتصال.';

  @override
  String get filters_sectionGenre => 'النوع';

  @override
  String get filters_sectionStoryteller => 'الراوي';

  @override
  String get filters_sectionUser => 'مسجل بواسطة';

  @override
  String get filters_sectionPendency => 'ما ينقص بحسب الخادم';

  @override
  String get filters_sectionPendencyHint =>
      'يسأل الخادم عن التسجيلات التي ما زالت تنقصها تفاصيل. يتطلب اتصالاً.';

  @override
  String get filter_apply => 'تطبيق';

  @override
  String get filter_reset => 'إعادة تعيين';

  @override
  String get filter_clearAll => 'مسح الكل';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString مرشحات',
      one: 'مرشح واحد',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'أي مستخدم';

  @override
  String get filter_userSearchHint => 'ابحث بالاسم أو البريد الإلكتروني';

  @override
  String filter_userYou(String email) {
    return 'أنت · $email';
  }

  @override
  String get filter_storytellerAll => 'أي راوٍ';

  @override
  String get filter_genreAll => 'أي نوع';

  @override
  String get filter_pendencyAll => 'أي حقل';

  @override
  String filters_subcategoryOf(String genre) {
    return 'الفئة الفرعية لـ$genre';
  }

  @override
  String get filters_anySubcategory => 'أي فئة';

  @override
  String get filters_otherStoryteller => 'آخر';

  @override
  String get filters_anyStoryteller => 'أي شخص';

  @override
  String get filters_searchOtherStoryteller => 'البحث عن راوٍ آخر';

  @override
  String get filters_anyone => 'أي شخص';

  @override
  String get filters_onlyNeedsCleaning => 'المعلَّمة للتنظيف فقط';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count تسجيل',
      many: 'عرض $count تسجيلًا',
      few: 'عرض $count تسجيلات',
      two: 'عرض تسجيلين',
      one: 'عرض تسجيل واحد',
      zero: 'عرض $count تسجيل',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'عرض التسجيلات';

  @override
  String get detail_recordedBy => 'سُجل بواسطة';

  @override
  String get detail_storyteller => 'الراوي';

  @override
  String get recording_unknownUser => 'مستخدم غير معروف';

  @override
  String get common_ok => 'موافق';

  @override
  String get invite_title => 'دعوة عضو';

  @override
  String get invite_roleMember => 'عضو';

  @override
  String get invite_roleManager => 'مدير';

  @override
  String get invite_sendInvite => 'إرسال الدعوة';

  @override
  String get invite_nameOrEmail => 'الاسم أو البريد الإلكتروني';

  @override
  String get invite_atLeastTwo => 'اكتب حرفين على الأقل.';

  @override
  String get invite_nobodyFound => 'لا أحد بهذا الاسم لديه حساب في التطبيق.';

  @override
  String get invite_who => 'من';

  @override
  String get invite_change => 'تغيير';

  @override
  String get invite_joinsAs => 'ينضم بصفة';

  @override
  String get invite_managerCan =>
      'يمكن للمدير أيضًا الدعوة وإزالة أعضاء من الفريق وتعديل المشروع.';

  @override
  String get invite_failed => 'تعذّرت الدعوة. حاول مرة أخرى.';

  @override
  String get invite_onlyAccounts =>
      'لا يظهر إلا من لديه حساب في التطبيق. اكتب حرفين على الأقل.';

  @override
  String get recording_recoveryInProgress => 'جاري الاسترداد…';

  @override
  String get recording_recoveryFailed => 'فشل الاسترداد';

  @override
  String get recording_recoverySessionNotFound => 'لم يتم العثور على الجلسة';

  @override
  String get recording_recoveryNoAudio => 'لا يوجد صوت للاسترداد';

  @override
  String get recording_recoveryConcatFailed => 'فشل دمج المقاطع';

  @override
  String get a11y_startRecording => 'بدء التسجيل';

  @override
  String get a11y_createProject => 'إنشاء مشروع';

  @override
  String get a11y_playAudio => 'تشغيل الصوت';

  @override
  String get a11y_pauseAudio => 'إيقاف الصوت مؤقتًا';

  @override
  String get a11y_minimapScrubber =>
      'نظرة عامة على الصوت. انقر أو اسحب للانتقال إلى موضع.';

  @override
  String a11y_tabLabel(String label) {
    return 'علامة تبويب $label';
  }

  @override
  String get profile_adminBadge => 'يدير المنصة';

  @override
  String get profile_setYourName => 'اكتب اسمك';

  @override
  String get profile_changePhoto => 'تغيير الصورة';

  @override
  String get profile_edit => 'تعديل';

  @override
  String get profile_inviteAcceptFailed => 'فشل قبول الدعوة';

  @override
  String get profile_inviteDeclineFailed => 'فشل رفض الدعوة';

  @override
  String get profile_typeDeleteWord => 'حذف';

  @override
  String trim_splitError(String error) {
    return 'خطأ في التقسيم: $error';
  }

  @override
  String get error_serverFailure =>
      'تعذر على الخادم إكمال الطلب. يرجى المحاولة مرة أخرى.';

  @override
  String get error_importNoBytes => 'هذا الملف فارغ ولا يمكن استيراده.';

  @override
  String get error_ffmpegProcessingFailed => 'فشلت معالجة الصوت.';

  @override
  String get error_downloadFailed => 'فشل التنزيل.';

  @override
  String get projectSettings_noInternet => 'لا يوجد إنترنت';

  @override
  String get projectSettings_noInternetDescription =>
      'يُفتح المشروع عندما يعود الإنترنت.';

  @override
  String get recording_noAudioAvailable => 'لا يوجد صوت متاح';

  @override
  String get recording_noPendingUploads => 'لا توجد عمليات رفع معلقة';

  @override
  String get recording_uploadQueue => 'قائمة انتظار الرفع';

  @override
  String get recording_previewSelection => 'معاينة التحديد';

  @override
  String get recording_stopPreview => 'إيقاف المعاينة';

  @override
  String get recording_audioLoadFailed => 'فشل تحميل الصوت';

  @override
  String get status_offlineNotice =>
      'لا يوجد اتصال بالإنترنت. يستمر الإرسال عند عودته.';

  @override
  String get status_noProject => 'لم يتم تعيين مشروع.';

  @override
  String get status_noProjectSubtitle =>
      'لم تتم إضافتك إلى أي مشروع بعد. يرجى التواصل مع مسؤولك وانتظار التعيين.';

  @override
  String get a11y_recordingInProgress =>
      'التسجيل قيد التقدم، انقر للإيقاف المؤقت';

  @override
  String get a11y_recordingPaused => 'التسجيل متوقف مؤقتًا، انقر للاستئناف';

  @override
  String get recording_audioFileNotFound => 'لم يتم العثور على الملف الصوتي';

  @override
  String trim_segmentRemoved(int index) {
    return 'المقطع $index — تمت إزالته';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'المقطع $index من $total';
  }

  @override
  String get recovery_interruptedTitle => 'التسجيلات المتوقفة';

  @override
  String recovery_startedAt(String time) {
    return 'بدأ في $time';
  }

  @override
  String get recovery_resume => 'استئناف';

  @override
  String get recovery_save => 'حفظ';

  @override
  String get recovery_discard => 'تجاهل';

  @override
  String get recovery_confirmDiscardTitle => 'تجاهل التسجيل؟';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return 'سيتم حذف $duration من الصوت نهائيًا.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل متوقف — اضغط للمتابعة',
      many: '$count تسجيلاً متوقفًا — اضغط للمتابعة',
      few: '$count تسجيلات متوقفة — اضغط للمتابعة',
      two: 'تسجيلان متوقفان — اضغط للمتابعة',
      one: 'تسجيل متوقف واحد — اضغط للمتابعة',
      zero: 'لا توجد تسجيلات متوقفة',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل غير محفوظ',
      many: '$count تسجيلاً غير محفوظ',
      few: '$count تسجيلات غير محفوظة',
      two: 'تسجيلان غير محفوظين',
      one: 'تسجيل واحد غير محفوظ',
      zero: 'لا توجد تسجيلات غير محفوظة',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'الأحدث · $duration · $time';
  }

  @override
  String get recovery_review => 'مراجعة';

  @override
  String get recovery_unsavedTitle => 'التسجيلات غير المحفوظة';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل للمراجعة',
      many: '$count تسجيلاً للمراجعة',
      few: '$count تسجيلات للمراجعة',
      two: 'تسجيلان للمراجعة',
      one: 'تسجيل واحد للمراجعة',
      zero: 'لا توجد تسجيلات للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'تجاهل الكل';

  @override
  String get recovery_discardAllTitle => 'تجاهل كل التسجيلات؟';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيتم حذف $count تسجيل نهائيًا.',
      many: 'سيتم حذف $count تسجيلاً نهائيًا.',
      few: 'سيتم حذف $count تسجيلات نهائيًا.',
      two: 'سيتم حذف تسجيلين نهائيًا.',
      one: 'سيتم حذف تسجيل واحد نهائيًا.',
      zero: 'لن يتم حذف أي تسجيل.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'جديد';

  @override
  String get recovery_mostRecent => 'الأحدث';

  @override
  String recovery_recordingNumbered(int number) {
    return 'التسجيل $number';
  }

  @override
  String get format_yesterday => 'أمس';

  @override
  String get recovery_backToList => 'ليس الآن';

  @override
  String get upload_inProgressNotificationTitle => 'جاري رفع التسجيل';

  @override
  String get upload_inProgressNotificationBody => 'جاري إرسال الصوت في الخلفية';

  @override
  String get upload_completeNotificationTitle => 'اكتمل الرفع';

  @override
  String get upload_failedNotificationTitle => 'فشل الرفع';

  @override
  String get liveActivity_recordingStatus => 'تسجيل';

  @override
  String get liveActivity_uploadingStatus => 'جاري الرفع';

  @override
  String get recording_completeFicha => 'أكمل البيانات';

  @override
  String get recording_completeFichaTitle => 'أكمل البيانات';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حقول ما زالت ناقصة. أكملها الآن أو عد إليها لاحقاً.',
      one: 'حقل واحد ما زال ناقصاً. أكمله الآن أو عد إليه لاحقاً.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'ابدأ';

  @override
  String get recording_completeFichaContinue => 'متابعة';

  @override
  String get recording_pendencyClassification => 'غير مصنف';

  @override
  String get recording_pendencyClassificationContext =>
      'النوع والسجل يوضحان نوع هذه القصة.';

  @override
  String get recording_pendencyDescription => 'الوصف قصير جداً';

  @override
  String get recording_pendencyDescriptionContext =>
      'بضع كلمات عما يحدث في التسجيل.';

  @override
  String get recording_pendencyStoryteller => 'بدون راوٍ';

  @override
  String get recording_pendencyStorytellerContext => 'من يروي هذه القصة.';

  @override
  String get trim_excludeRange => 'استبعاد مقطع';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'رفض الخادم الصوت المعدَّل ($reason). لا يزال الصوت السابق منشورًا.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'رفض الخادم الصوت المعدَّل. لا يزال الصوت السابق منشورًا.';

  @override
  String get recording_uploadRefusedMessage =>
      'تم رفض الرفع. يمكنك المحاولة مرة أخرى.';

  @override
  String get recording_uploadRefusalObjectMissing => 'لم يصل الصوت إلى الخادم';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'حجم الصوت لا يطابق الحجم المسجَّل';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'وصل محتوى الصوت مختلفًا عمّا أُرسل';

  @override
  String get recordings_viewAll => 'الكل';

  @override
  String get recordings_viewMissing => 'ينقصه شيء';

  @override
  String recordings_viewMissingCount(int count) {
    return 'ينقصه شيء · $count';
  }

  @override
  String get recordings_viewWaiting => 'في الانتظار';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'في الانتظار · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count في انتظار الإرسال',
      one: '$count في انتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'إعادة محاولة الكل';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown من $total تسجيلات',
      one: '$shown من تسجيل واحد',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'المرشح مفعّل: $list. تغيير';
  }

  @override
  String get recordings_filterCleaning => 'المعلَّمة للتنظيف';

  @override
  String recordings_missingLine(String list) {
    return 'ينقص: $list';
  }

  @override
  String get recordings_missingGenre => 'النوع';

  @override
  String get recordings_missingRegister => 'طريقة الكلام';

  @override
  String get recordings_missingStoryteller => 'الراوي';

  @override
  String get recordings_missingDescription => 'الوصف';

  @override
  String get recordings_missingOffline => 'تحتاج إلى الإنترنت لرؤية ما ينقص.';

  @override
  String get recordings_missingFailed => 'تعذّرت رؤية ما ينقص الآن.';

  @override
  String get recordings_seeAll => 'عرض الكل';

  @override
  String get recordings_missingRest => 'تحتاج إلى الإنترنت لرؤية الباقي.';

  @override
  String get recordings_missingFailedRest => 'تعذّرت رؤية الباقي الآن.';

  @override
  String get profile_leavePendingTitle => 'لا تزال هناك تسجيلات على هذا الجهاز';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تسجيلات لم تُرسَل بعد: $count. تبقى محفوظة هنا ولا تُتابَع إلا عندما تسجّل الدخول مجددًا على هذا الجهاز.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'تسجيلات لم تُحفَظ بعد: $count. تبقى هنا ولا تُتابَع إلا عندما تسجّل الدخول مجددًا على هذا الجهاز.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: 'تسجيلات لم تُرسَل بعد: $unsent',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: 'ولم تُحفَظ: $unsaved',
    );
    return '$_temp0، $_temp1. تبقى هنا ولا تُتابَع إلا عندما تسجّل الدخول مجددًا على هذا الجهاز.';
  }

  @override
  String get profile_leaveAnyway => 'تسجيل الخروج على أي حال';

  @override
  String get paraSalvar_mostRecent => 'الأحدث';

  @override
  String get paraSalvar_continue => 'متابعة التسجيل';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day، $time';
  }

  @override
  String get paraSalvar_title => 'للحفظ';

  @override
  String get paraSalvar_sentence => 'تبقى على هذا الجهاز حتى تقول من رواها.';

  @override
  String get paraSalvar_sentenceWeb => 'تبقى في هذا المتصفح حتى تقول من رواها.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تجاهل التسجيلات الـ $count؟',
      one: 'تجاهل التسجيل؟',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'لا يمكن التراجع عن ذلك.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تجاهل $count تسجيلات',
      one: 'تم تجاهل التسجيل',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'حول';

  @override
  String get recording_fileDetails => 'تفاصيل الملف';

  @override
  String get recording_recordedOn => 'تاريخ التسجيل';

  @override
  String get recording_part => 'الجزء';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index من $count';
  }

  @override
  String get recording_splitOrigin => 'مقسّم من';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'مصنّف أيضًا كـ $classification';
  }

  @override
  String get recording_secondClassification => 'تصنيف آخر';

  @override
  String get recording_secondChange => 'تغيير';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. إضافة إلى $classification.';
  }

  @override
  String get recording_secondSubcategory => 'الفئة الفرعية';

  @override
  String get recording_spaceKeyHint => 'مفتاح المسافة: تشغيل أو إيقاف مؤقت';

  @override
  String get recording_needsTitle => 'ينقص';

  @override
  String get recording_needNameTaken => 'يوجد تسجيل بهذا الاسم بالفعل.';

  @override
  String get recording_needDescriptionShort =>
      'اكتب المزيد قليلًا في الوصف لإرساله.';

  @override
  String get recording_needSendStopped => 'توقف الإرسال بعد عدة محاولات.';

  @override
  String get recording_needAudioRefused => 'لم يقبل المشروع الصوت.';

  @override
  String get recording_needEditedAudioRefused =>
      'لم يقبل المشروع الصوت المعدَّل. يبقى الصوت السابق في المشروع.';

  @override
  String get recording_needAudioGone =>
      'لم يعد صوت هذا التسجيل على هذا الجهاز.';

  @override
  String get recording_needSecondaryEqual =>
      'التصنيف الآخر مطابق للتصنيف الرئيسي.';

  @override
  String get recording_needDetailsNotSent => 'لم يُرسَل التغيير في التفاصيل.';

  @override
  String get recording_needRename => 'غيّر الاسم';

  @override
  String get recording_needWriteDescription => 'اكتب الوصف';

  @override
  String get recording_needRemoveSecondary => 'أزل الآخر';

  @override
  String get recording_needEditAgain => 'عدّل مرة أخرى';

  @override
  String get recording_fichaIncomplete => 'البيانات غير مكتملة';

  @override
  String get recording_fichaSign => 'البيانات';
}
