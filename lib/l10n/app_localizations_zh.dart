// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => '首页';

  @override
  String get nav_record => '录音';

  @override
  String get nav_recordings => '录音列表';

  @override
  String get nav_projects => '项目';

  @override
  String get nav_profile => '个人资料';

  @override
  String get common_cancel => '取消';

  @override
  String get common_resume => '继续';

  @override
  String get common_undo => '撤销';

  @override
  String get common_undoFailed => '无法撤销。';

  @override
  String get common_undoKept => '录音回来了，在“待保存”里。';

  @override
  String get common_back => '返回';

  @override
  String get common_discard => '丢弃';

  @override
  String get common_save => '保存';

  @override
  String get common_delete => '删除';

  @override
  String get common_remove => '移除';

  @override
  String get common_continue => '继续';

  @override
  String get common_next => '下一步';

  @override
  String get common_retry => '重试';

  @override
  String get projectHours_noInternetDescription => '网络恢复后会显示时长。';

  @override
  String get projectHours_loadFailed => '无法加载时长。';

  @override
  String get projectHours_title => '按子类别统计的时长';

  @override
  String get projectHours_lead => '每种故事类型已录制的内容。';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 段录音',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => '还没有录音';

  @override
  String get common_move => '移动';

  @override
  String get common_invite => '邀请';

  @override
  String get common_download => '下载';

  @override
  String get common_clear => '清除';

  @override
  String get common_untitled => '无标题';

  @override
  String get common_loading => '加载中';

  @override
  String get common_updating => '正在更新';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => '保存声音。分享故事。';

  @override
  String get auth_welcomeBack => '欢迎回来';

  @override
  String get auth_signInSubtitle => '登录以继续收集故事。';

  @override
  String get auth_failCredentialsTitle => '邮箱或密码不正确。';

  @override
  String get auth_failCredentialsBody => '请重试。';

  @override
  String get auth_failNetworkTitle => '无法连接到服务器。';

  @override
  String get auth_failNetworkBody => '请检查您的网络连接并重试。';

  @override
  String get auth_failTimeoutTitle => '请求超时。';

  @override
  String get auth_failTimeoutBody => '请检查您的网络连接并重试。';

  @override
  String get auth_failOtherTitle => '出了点问题。';

  @override
  String get auth_failOtherBody => '请稍后重试。';

  @override
  String get auth_failSignupTitle => '无法创建您的账户。';

  @override
  String get auth_failSignupBody => '请检查您的信息后重试。';

  @override
  String get auth_failAccountExistsTitle => '此邮箱已有账户。';

  @override
  String get auth_signUpSubtitle => '加入故事收集者的行列。';

  @override
  String get auth_backToSignIn => '返回登录';

  @override
  String get auth_emailLabel => '电子邮箱';

  @override
  String get auth_emailHint => '你的@邮箱.com';

  @override
  String get auth_emailRequired => '请输入您的电子邮箱。';

  @override
  String get auth_emailInvalid => '请输入有效的电子邮箱。';

  @override
  String get auth_passwordLabel => '密码';

  @override
  String get auth_passwordHint => '至少8个字符';

  @override
  String get auth_passwordRequired => '请输入您的密码。';

  @override
  String get auth_passwordTooShort => '至少8个字符。';

  @override
  String get auth_showPassword => '显示';

  @override
  String get auth_hidePassword => '隐藏';

  @override
  String get auth_showPasswordLabel => '显示密码';

  @override
  String get auth_hidePasswordLabel => '隐藏密码';

  @override
  String get auth_nameLabel => '姓名';

  @override
  String get auth_nameHint => '您的名字';

  @override
  String get auth_nameRequired => '请输入您的显示名称。';

  @override
  String get auth_signIn => '登录';

  @override
  String get auth_signingIn => '正在登录…';

  @override
  String get auth_createAccount => '创建账户';

  @override
  String get auth_creatingAccount => '正在创建账户…';

  @override
  String get auth_haveAccountSignIn => '已有账户？登录';

  @override
  String get auth_forgotPassword => '忘记密码';

  @override
  String get auth_forgotPasswordSubtitle => '我们会把链接发送到你的邮箱。';

  @override
  String get auth_sendResetLink => '发送链接';

  @override
  String get auth_sending => '发送中…';

  @override
  String get auth_saving => '保存中…';

  @override
  String get auth_checkYourEmail => '请查看您的邮箱';

  @override
  String auth_resetEmailSent(String email) {
    return '我们已向 $email 发送了链接。';
  }

  @override
  String get auth_resendEmail => '重新发送';

  @override
  String get auth_newPassword => '新密码';

  @override
  String get auth_resetPasswordSubtitle => '选择你登录时要用的密码。';

  @override
  String get auth_resetPasswordButton => '保存密码';

  @override
  String get auth_resetSuccess => '现在请用新密码登录。';

  @override
  String get auth_passwordChanged => '密码已更改';

  @override
  String get auth_invalidResetLink => '此链接已失效';

  @override
  String get auth_invalidResetLinkMessage => '它已过期或已被使用过。';

  @override
  String get auth_requestNewLink => '再申请一个链接';

  @override
  String get auth_deadLinkSign => '没有成功';

  @override
  String get home_switchProject => '切换项目';

  @override
  String home_switchProjectNamed(String name) {
    return '项目 $name。切换项目';
  }

  @override
  String profile_openFor(String name) {
    return '$name的个人资料';
  }

  @override
  String get home_genres => '体裁';

  @override
  String get home_latestRecordings => '最新录音';

  @override
  String get home_seeAll => '查看全部';

  @override
  String get home_tableRecording => '录音';

  @override
  String get home_tableWhen => '时间';

  @override
  String get home_tableState => '状态';

  @override
  String get home_inviteAsMember => '邀请以成员身份加入';

  @override
  String get home_inviteAsManager => '邀请以管理员身份加入';

  @override
  String get home_needsDoing => '待办';

  @override
  String get home_toSave => '待保存';

  @override
  String get home_notSent => '未发送';

  @override
  String get home_notFinished => '未发送完成';

  @override
  String get home_resolve => '处理';

  @override
  String get home_incomplete => '资料未完整';

  @override
  String get home_complete => '补全';

  @override
  String get home_offline => '没有网络。你录制的内容会保存在这里。';

  @override
  String home_waitingInternet(int count) {
    return '$count 个等待网络';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count 个等待 Wi-Fi';
  }

  @override
  String get home_loadFailed => '无法加载项目。';

  @override
  String get home_noProject => '你还没有加入任何项目';

  @override
  String get home_noProjectAskInvite => '请负责项目的人邀请你。';

  @override
  String get home_noProjectAcceptInvite => '接受邀请即可开始。';

  @override
  String get home_noProjectCreateOrAsk => '创建项目或请求邀请。';

  @override
  String get nav_recordOffNoProject => '录音，已停用：你还没有加入任何项目';

  @override
  String nav_recordingBand(String time) {
    return '录音中 · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours 小时 ',
      zero: '',
    );
    return '录音中，$_temp0$minutes 分 $seconds 秒。返回录音';
  }

  @override
  String get nav_recordingDiscSpoken => '录音中。返回录音';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小时',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分钟',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours$minutes';
  }

  @override
  String get home_noGenres => '这个项目还没有体裁。';

  @override
  String get stats_recordings => '录音';

  @override
  String get stats_recorded => '已录制';

  @override
  String get stats_members => '成员';

  @override
  String get project_switchTitle => '切换项目';

  @override
  String get project_viewProject => '查看项目';

  @override
  String get project_viewProjectHint => '讲述者、团队和数据';

  @override
  String get project_projects => '项目';

  @override
  String get project_subtitle => '管理您的收藏';

  @override
  String get project_noProjectsTitle => '暂无项目';

  @override
  String get project_noProjectsSubtitle => '创建您的第一个项目，开始收集口述故事。';

  @override
  String get project_newProject => '新建项目';

  @override
  String get project_projectNameRequired => '请填写项目名称。';

  @override
  String get project_description => '描述';

  @override
  String get project_descriptionHint => '这个项目讲什么';

  @override
  String get project_language => '语言';

  @override
  String get project_selectLanguage => '选择语言';

  @override
  String get project_createProject => '创建项目';

  @override
  String get project_languageRequired => '请选择项目语言。';

  @override
  String get project_created => '项目已创建';

  @override
  String get project_selectLanguageTitle => '语言';

  @override
  String get project_addLanguageTitle => '新语言';

  @override
  String get project_addLanguageSubtitle => '没有找到语言？请填写名称和代码。';

  @override
  String get project_languageName => '名称';

  @override
  String get project_languageNameRequired => '请填写语言名称。';

  @override
  String get project_languageCode => '代码';

  @override
  String get project_languageCodeHint => '例如：kos';

  @override
  String get project_languageCodeHelp => '1到3个字母。';

  @override
  String get project_languageCodeRequired => '请填写代码。';

  @override
  String get project_languageCodeTooLong => '代码为1到3个字母。';

  @override
  String get project_addLanguage => '添加';

  @override
  String get project_noLanguagesFound => '没有该名称的语言。';

  @override
  String get project_addNewLanguage => '添加其他语言';

  @override
  String project_addAsNewLanguage(String query) {
    return '添加«$query»';
  }

  @override
  String get project_searchLanguages => '搜索语言';

  @override
  String get projectSettings_updated => '项目已更新';

  @override
  String get projectSettings_edit => '编辑';

  @override
  String get projectSettings_editTitle => '编辑项目';

  @override
  String get projectSettings_saveFailed => '保存失败。请重试。';

  @override
  String get projectSettings_team => '团队';

  @override
  String get projectSettings_takeOutTitle => '移出团队？';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name 将无法再看到此项目。';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name 已离开团队';
  }

  @override
  String get projectSettings_takeOutFailed => '移出失败。请重试。';

  @override
  String get projectSettings_teamEmpty => '团队里还没有人。';

  @override
  String get projectSettings_teamOffline => '没有网络。连接后会显示团队。';

  @override
  String get projectSettings_teamLoadFailed => '无法加载团队。';

  @override
  String projectSettings_memberYou(String name) {
    return '$name（你）';
  }

  @override
  String get projectSettings_takeOut => '移出';

  @override
  String projectSettings_takeOutLabel(String name) {
    return '将 $name 移出团队';
  }

  @override
  String get projectSettings_inviteSent => '邀请已成功发送';

  @override
  String get recording_selectGenre => '选择体裁';

  @override
  String get recording_selectRegisterSubtitle => '选择语言语域';

  @override
  String get recording_recordingStepSubtitle => '记录您的故事';

  @override
  String get recording_reviewStep => '审听录音';

  @override
  String get recording_reviewStepSubtitle => '试听并保存';

  @override
  String get recording_noSubcategories => '暂无可用子类别';

  @override
  String get recording_titleHint => '录音标题';

  @override
  String get recording_descriptionHint => '描述这段录音';

  @override
  String recording_descriptionTooShort(int count) {
    return '请用至少 $count 个字描述这段录音';
  }

  @override
  String get recording_titleRequired => '标题不能为空';

  @override
  String get recording_title => '标题';

  @override
  String get recording_description => '描述';

  @override
  String get recording_editDetails => '编辑详情';

  @override
  String get recording_editAudio => '编辑音频';

  @override
  String get recording_name => '名称';

  @override
  String recording_narratorChange(String name) {
    return '讲述者：$name。更换';
  }

  @override
  String get recording_descriptionPlaceholder => '这段录音讲的是什么';

  @override
  String get recording_nameTaken => '已有同名录音。请换一个名称。';

  @override
  String get recording_descriptionTooShortToSend => '再多写一点才能发送。';

  @override
  String get recording_detailsSaved => '详细信息已保存';

  @override
  String get recording_saveRecording => '保存录音';

  @override
  String get recording_discard => '丢弃';

  @override
  String get recording_discardTitle => '丢弃录音？';

  @override
  String get recording_discardMessage => '此录音将被永久删除。';

  @override
  String get recording_saved => '录音已保存';

  @override
  String get saveForm_whoTold => '谁讲述的？';

  @override
  String get saveForm_discard => '丢弃录音';

  @override
  String get saveForm_discarded => '录音已丢弃';

  @override
  String get recording_newPartDiscarded => '新的部分已丢弃';

  @override
  String get saveForm_later => '稍后';

  @override
  String get saveForm_laterSpoken => '稍后。录音会留在「待保存」中';

  @override
  String saveForm_descriptionHint(int count) {
    return '至少 $count 个字';
  }

  @override
  String get saveForm_theRecording => '录音';

  @override
  String saveForm_recordedWhen(String when) {
    return '录制于$when';
  }

  @override
  String get saveForm_saveAndSend => '保存并发送';

  @override
  String get saveForm_sendsToProject => '保存后会直接进入项目。';

  @override
  String get saveForm_closeTabHint => '关闭标签页后，可以稍后在“录音列表”中继续。';

  @override
  String saveForm_sendStopped(int percent) {
    return '上传在 $percent% 处停止。音频保存在此浏览器中。';
  }

  @override
  String get saveForm_sendDiscarded => '上传已丢弃';

  @override
  String get saveForm_savedAndSent => '录音已保存并发送';

  @override
  String get saveForm_titleTaken => '已有同名录音。请换一个名称。';

  @override
  String get saveForm_genre => '体裁';

  @override
  String get saveForm_speech => '说话方式';

  @override
  String saveForm_subcategoryOf(String genre) {
    return '$genre的子类别';
  }

  @override
  String get saveForm_incompleteNote => '分类未填完整时，录音会留在“缺少信息”中，直到你补充完整。';

  @override
  String get saveForm_titleOptional => '标题（选填）';

  @override
  String get saveForm_laterWebSpoken => '稍后。录音会留在此浏览器的「待保存」中';

  @override
  String get saveForm_other => '其他';

  @override
  String get saveForm_otherPerson => '选择其他人';

  @override
  String saveForm_stepOf(int step, int total) {
    return '第 $step 步，共 $total 步';
  }

  @override
  String get saveForm_recordedNow => '刚刚录制';

  @override
  String saveForm_keptWhen(String when) {
    return '$when保留';
  }

  @override
  String get saveForm_whatAbout => '讲的是什么？';

  @override
  String get saveForm_whatAboutRecording => '这段录音讲的是什么？';

  @override
  String get saveForm_aboutExample => '例如：若阿金先生回忆村子搬迁的事。';

  @override
  String get recording_fichaComplete => '信息已完整';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording。信息里只差这一项。';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording。';
  }

  @override
  String get saveForm_whatGenre => '是什么体裁？';

  @override
  String saveForm_whatKind(String genre) {
    return '是哪种$genre？';
  }

  @override
  String get saveForm_howWasSpeech => '说话方式是怎样的？';

  @override
  String get saveForm_saved => '已保存';

  @override
  String get saveForm_laterSavedSpoken => '稍后。录音已保存，在「缺少信息」中等待';

  @override
  String saveForm_atLeastLetters(int count) {
    return '至少 $count 个字。';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还差 $count 个字',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => '正在上传录音…';

  @override
  String recording_uploadFailed(String error) {
    return '上传失败:$error';
  }

  @override
  String get recording_serviceNotificationStopAction => '停止';

  @override
  String get recording_notFound => '未找到录音';

  @override
  String get recording_gone => '这段录音已不在这里。';

  @override
  String get recording_seeRecordings => '查看录音';

  @override
  String get recording_splitRecording => '编辑录音';

  @override
  String get recording_moveCategory => '移动分类';

  @override
  String get recording_downloadAudio => '下载音频';

  @override
  String get recording_downloadAudioMessage => '音频文件未存储在此设备上。是否要下载以进行剪辑？';

  @override
  String get recording_downloadBeforeCutTitle => '请先下载再剪切';

  @override
  String get recording_notOnThisDevice => '这条录音不在此设备上。';

  @override
  String get common_notNow => '暂不';

  @override
  String get recording_audioNotAvailable => '音频文件不可用';

  @override
  String get recording_deleteTitle => '删除录音';

  @override
  String get recording_deleteMessage =>
      '此操作将永久删除设备上的录音。如果已上传，服务器上的录音也将被删除。此操作无法撤消。';

  @override
  String get recording_deleteNoPermission => '您没有权限删除此录音';

  @override
  String get recording_deleteFailed => '删除录音失败';

  @override
  String get recording_deleteEverywhereTitle => '从所有地方删除？';

  @override
  String get recording_deleteEverywhereMessage => '此操作无法撤销。';

  @override
  String get recording_deleted => '录音已删除';

  @override
  String get recording_deleteFailedLocal => '从服务器删除失败。已从本地移除。';

  @override
  String get recording_cleaningStatusFailed => '更新服务器清理状态失败';

  @override
  String get recording_savedOnDeviceOnly => '已保存在本设备上 — 服务器尚未收到此更改。连接恢复后会自动发送。';

  @override
  String get recording_updateNoPermission => '您没有权限更新此录音';

  @override
  String get recording_moveNoPermission => '您没有权限移动此录音';

  @override
  String get recording_movedSuccess => '录音移动成功';

  @override
  String get recording_updateFailed => '更新服务器失败';

  @override
  String get recording_exportAudio => '导出音频';

  @override
  String get recording_exportShareFailed => '共享音频文件失败';

  @override
  String get recording_replaceAudio => '替换音频';

  @override
  String get recording_menuDownloadAudio => '下载音频';

  @override
  String get recording_menuReplaceAudio => '替换音频';

  @override
  String get recording_menuMarkCleaning => '标记为待清理';

  @override
  String get recording_menuUnmarkCleaning => '取消清理标记';

  @override
  String get recording_downloadingAudio => '正在下载音频';

  @override
  String get recording_downloadAudioFailed => '无法下载音频。请重试。';

  @override
  String get recording_downloadNeedsInternet => '下载音频需要联网。';

  @override
  String get recording_markedForCleaning => '已标记为待清理';

  @override
  String get recording_replaceTitle => '替换音频?';

  @override
  String get recording_replaceMessage =>
      '当前音频将被移至 24 小时回收站,并替换为您选择的文件。只能使用与原始文件格式相同的音频文件。';

  @override
  String get recording_replaceReuploadNotice => '此录音已上传。新文件将在服务器上覆盖它。';

  @override
  String get recording_replaceConfirm => '替换';

  @override
  String recording_replaceFormatMismatch(String format) {
    return '请选择 $format 文件，与原文件相同。';
  }

  @override
  String get recording_replaceInvalidAudio => '无法读取所选音频文件';

  @override
  String get recording_replaceSuccess => '音频已替换';

  @override
  String get recording_replaceForGoodTitle => '替换音频？';

  @override
  String get recording_replaceForGoodMessage => '项目中的音频将被你选择的文件替换。此操作无法撤销。';

  @override
  String get recording_replaceForGoodConfirm => '替换';

  @override
  String get recording_replaceFailed => '替换音频失败';

  @override
  String get recording_replaceNotAvailableWeb => '网页应用不支持替换音频';

  @override
  String get recordings_title => '录音列表';

  @override
  String get recordings_searchHint => '搜索';

  @override
  String get recordings_importAudio => '导入音频';

  @override
  String get recordings_filterIdle => '按体裁、讲述者或录音者筛选';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '筛选，已开启 $count 个筛选',
      one: '筛选，已开启 1 个筛选',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => '选择项目';

  @override
  String get recordings_selectProjectSubtitle => '选择一个项目以查看其录音';

  @override
  String get recordings_chooseProject => '选择项目';

  @override
  String get recordings_noRecordings => '暂无录音';

  @override
  String get recordings_noRecordingsSubtitle => '点击麦克风录制您的第一个故事，或导入音频文件。';

  @override
  String get recordings_import => '导入';

  @override
  String get recordings_emptyProjectTitle => '此项目中还没有录音。';

  @override
  String get recordings_emptyProjectHint => '录音，或将音频拖到此屏幕。';

  @override
  String get recordings_offlineFilterTitle => '离线时不可用';

  @override
  String get recordings_offlineFilterDescription =>
      '哪些录音还缺少信息是由服务器判定的。请重新联网查看，或清除筛选以浏览本设备上的全部录音。';

  @override
  String get recordings_filterErrorTitle => '暂时无法查询';

  @override
  String get recordings_filterErrorDescription =>
      '服务器没有响应，因此无法说明哪些录音还缺少信息。请重试，或清除筛选以浏览本设备上的全部录音。';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音',
      one: '1 条录音',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => '在设备上';

  @override
  String get sendState_sending => '发送中';

  @override
  String get sendState_sent => '已发送';

  @override
  String get sendState_missingDetails => '信息未填完';

  @override
  String get sendState_paused => '已暂停';

  @override
  String get sendState_pausedWhileRecording => '录音时已暂停';

  @override
  String get common_moreActions => '更多操作';

  @override
  String get recordings_noStoryteller => '无讲述人';

  @override
  String get when_now => '刚刚';

  @override
  String when_minutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String get when_today => '今天';

  @override
  String get when_yesterday => '昨天';

  @override
  String get sendState_needsYou => '需要你处理';

  @override
  String sendState_sendingPercent(int percent) {
    return '发送中 $percent%';
  }

  @override
  String get recording_descriptionGapMessage => '补充更长的描述后才能上传这段录音。';

  @override
  String get recording_uploadExhaustedMessage => '多次尝试后上传已停止。你可以重试。';

  @override
  String get recording_uploadStoppedNoNetwork => '没有网络。';

  @override
  String get recording_uploadStoppedProjectRefused => '项目不允许发送。';

  @override
  String get recording_fileMissingMessage => '这段录音的音频文件已不在本设备上，因此无法上传。';

  @override
  String get recording_duplicateTitleTitle => '名称已被使用';

  @override
  String recording_duplicateTitleMessage(String title) {
    return '此项目中已存在名为“$title”的音频。请另选一个名称。';
  }

  @override
  String get recordings_retryFailedUploads => '重试上传';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音已重新加入上传队列',
      one: '1 条录音已重新加入上传队列',
      zero: '没有可重试的上传',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed => '无法将上传重新加入队列';

  @override
  String get trim_title => '编辑录音';

  @override
  String get trim_notFound => '未找到录音';

  @override
  String get trim_opening => '正在打开音频';

  @override
  String get trim_openFailed => '无法打开这条录音的音频。';

  @override
  String get trim_leaveQuestion => '不保存就退出？';

  @override
  String get trim_leaveBody => '您所做的剪切将会丢失。';

  @override
  String get trim_leaveAction => '不保存就退出';

  @override
  String get trim_saving => '正在保存';

  @override
  String get trim_savingCut => '正在保存剪切';

  @override
  String get trim_audioUrlNotAvailable => '此录音的音频暂时不可用。';

  @override
  String get trim_localNotAvailable => '本地音频文件不可用。请先下载录音。';

  @override
  String get trim_atLeastOneSegment => '录音至少要保留一段。';

  @override
  String get trim_segments => '片段';

  @override
  String get trim_restoreAll => '全部恢复';

  @override
  String get trim_instructions => '点击上方波形图放置\n分割标记来分割此录音';

  @override
  String get trim_splitting => '正在分割';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保存 $count 个片段',
      one: '保存 1 个片段',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => '请先添加分割点';

  @override
  String get trim_applyBoost => '应用音量';

  @override
  String get trim_boostApplied => '音量已应用';

  @override
  String trim_savedSegments(int kept, int removed) {
    return '已保存 $kept 个片段，移除了 $removed 个';
  }

  @override
  String trim_splitInto(int count) {
    return '拆分为 $count 条录音';
  }

  @override
  String get trim_saveChoiceBody => '只有“另存为新录音”会保留原始录音。';

  @override
  String get trim_keepSegmentsSeparate => '保持片段分开';

  @override
  String get trim_saveAsNewRecording => '另存为新录音';

  @override
  String get trim_removeStretch => '删除片段';

  @override
  String get trim_savedAsNewRecording => '已另存为新录音';

  @override
  String get trim_cutSaved => '剪辑已保存';

  @override
  String get trim_volumeAdjusted => '音量已调整';

  @override
  String get trim_saveCutTitle => '保存剪辑';

  @override
  String get trim_saveOver => '覆盖保存';

  @override
  String get trim_saveOverMeta => '只留下剩下的部分。';

  @override
  String get trim_saveAsNew => '另存为新的';

  @override
  String get trim_saveAsNewMeta => '原录音保持不变。';

  @override
  String get trim_stretchRemoved => '片段已删除';

  @override
  String get trim_saveConfirmTitle => '保存更改？';

  @override
  String get trim_copyFromPrevious => '从上一个复制';

  @override
  String get trim_volume => '音量';

  @override
  String get trim_volumeQuieter => '更小';

  @override
  String get trim_volumeNormal => '正常';

  @override
  String get trim_volumeLouder => '更大';

  @override
  String get trim_cutTitle => '剪切';

  @override
  String get trim_listen => '收听';

  @override
  String get trim_lookCloser => '放大查看';

  @override
  String get trim_lookCloserGroup => '放大查看波形';

  @override
  String trim_cutStart(String time) {
    return '开头 $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return '保留 $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return '保留 $total 中的 $kept';
  }

  @override
  String trim_cutEnd(String time) {
    return '结尾 $time';
  }

  @override
  String get trim_cutEndsHint => '拖动圆盘以去掉开头或结尾。';

  @override
  String get trim_cutStartDisc => '开头：拖动以去掉开头';

  @override
  String get trim_cutEndDisc => '结尾：拖动以去掉结尾';

  @override
  String get trim_takeOutStretch => '去掉一段';

  @override
  String get trim_divideIntoParts => '分成几部分';

  @override
  String trim_stretchStarts(String time) {
    return '开始 $time';
  }

  @override
  String trim_stretchLength(String time) {
    return '片段长 $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return '结束 $time';
  }

  @override
  String get trim_markStretchHint => '拖动两个圆盘，标出要去掉的片段。';

  @override
  String get trim_takeOut => '去掉这段';

  @override
  String trim_takenOut(String start, String end) {
    return '已去掉 $start 至 $end';
  }

  @override
  String get trim_takeOutAnother => '再去掉一段';

  @override
  String get trim_stretchTakenHere => '这里去掉了一段';

  @override
  String trim_divisionAt(String time) {
    return '在 $time 分开';
  }

  @override
  String trim_partNumber(int n) {
    return '第 $n 段';
  }

  @override
  String trim_partNumberOut(int n) {
    return '第 $n 段 · 已去掉';
  }

  @override
  String trim_divisionDrag(String time) {
    return '在 $time 分开。拖动以移动';
  }

  @override
  String get trim_divideTitle => '在哪里分开？';

  @override
  String trim_divideHere(String time) {
    return '在这里分开 · $time';
  }

  @override
  String get trim_webWaveHint => '点击波形从该处收听。拖动分割线可改变位置。';

  @override
  String trim_divideAtTime(String time) {
    return '在 $time 分开';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions 处分开',
      one: '1 处分开',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts 段',
      one: '1 段',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => '没有分开';

  @override
  String get trim_undoLastDivision => '撤销最后一处';

  @override
  String get trim_partsTitle => '各段';

  @override
  String get trim_partsBack => '返回分开处';

  @override
  String get trim_partsLead => '每一段都会成为一条录音。点一段来听或修改。';

  @override
  String get trim_partSameAsRecording => '与录音相同';

  @override
  String get trim_backToParts => '返回各段';

  @override
  String trim_sameAsPart(int n) {
    return '与第 $n 段相同';
  }

  @override
  String get trim_applyToAllParts => '应用到所有段';

  @override
  String get trim_partDone => '完成';

  @override
  String get trim_partTakenOut => '已去掉：不会成为录音';

  @override
  String get trim_partsHeading => '各段';

  @override
  String get trim_joinAll => '全部重新合起来';

  @override
  String get trim_partsHint => '点击一段，给它另一个分类。每一段都会成为一条录音。';

  @override
  String trim_listenPart(int n) {
    return '收听第 $n 段';
  }

  @override
  String get trim_partTakeOut => '去掉';

  @override
  String trim_partTakeOutLabel(int n) {
    return '去掉第 $n 段';
  }

  @override
  String get trim_partTakeOutThis => '去掉这一段';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 秒',
      zero: '0 秒',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => '其他分类';

  @override
  String get trim_partOtherClassificationHint => '选择体裁、子类和说话方式';

  @override
  String get trim_partOut => '已去掉';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '保存 $count 段',
      one: '保存 1 段',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '分成 $count 条录音？',
      one: '分成 1 条录音？',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原录音会移除，$count 段各自保留为一条录音。此操作无法撤消。',
      one: '原录音会移除，这一段保留为一条录音。此操作无法撤消。',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原录音会移除，$count 段各自保留为一条录音。',
      one: '原录音会移除，这一段保留为一条录音。',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: '去掉的各段会被丢弃。',
      one: '去掉的那段会被丢弃。',
    );
    return '$_temp0$_temp1此操作无法撤消。';
  }

  @override
  String get trim_divide => '分开';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已分成 $count 条录音',
      one: '已分成 1 条录音',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => '片段开头';

  @override
  String get trim_stretchEndDisc => '片段结尾';

  @override
  String get trim_somethingMustRemain => '录音必须留下一部分。';

  @override
  String get trim_dividingDontClose => '正在分割，请勿关闭标签页';

  @override
  String get trim_savingDontClose => '正在保存，请勿关闭标签页';

  @override
  String get trim_stillRunning => '尚未完成。准备好后，更改会显示在这里。';

  @override
  String get trim_secondaryEqualsPrimary => '此录音的备选分类与主分类相同。请先更正再分割。';

  @override
  String get common_fix => '更正';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原录音会移除，$count 段保留为录音。此操作无法撤消。',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '原录音会移除，$count 段保留为录音。',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: '第 $parts 段会被丢弃。',
    );
    return '$_temp0 $_temp1此操作无法撤消。';
  }

  @override
  String get trim_saveVolumeQuestion => '保存音量？';

  @override
  String get trim_saveVolumeBody => '录音会被替换为一条调整了音量的新录音。此操作无法撤消。';

  @override
  String get trim_volumeSaved => '音量已保存';

  @override
  String get trim_notSaved => '保存失败。';

  @override
  String get common_see => '查看';

  @override
  String trim_recordedOn(String date) {
    return '录制于 $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => '导入音频';

  @override
  String get import_introTitle => '从设备带入音频';

  @override
  String get import_introNote => '详细信息稍后再填写。';

  @override
  String get import_chooseFiles => '选择文件';

  @override
  String get import_formatsLine => 'MP3、WAV、M4A 或 OGG · 每个最大 2 GB';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在读取 $count 个音频…',
      one: '正在读取 1 个音频…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => '正在读取音频';

  @override
  String get import_selectGenre => '选择体裁';

  @override
  String get import_selectSubcategory => '选择子类别';

  @override
  String get import_selectRegister => '选择语域';

  @override
  String get import_confirmImport => '确认导入';

  @override
  String get import_analyzing => '正在分析音频文件...';

  @override
  String get import_selectFile => '选择要导入的音频文件';

  @override
  String get import_chooseFile => '选择文件';

  @override
  String get import_accessFailed => '无法访问所选文件';

  @override
  String get import_unknownFile => '未知文件';

  @override
  String get import_importAndSave => '导入并保存';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件',
      one: '1 个文件',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => '空文件';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 个音频',
      one: '已导入 1 个音频',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => '拖放音频文件以导入';

  @override
  String get import_dropActive => '释放以导入';

  @override
  String get import_pickFailed => '无法打开文件。';

  @override
  String import_writeFailed(String name) {
    return '$name 未能导入。';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件未能打开：$names。请使用 MP3、WAV、M4A 或 OGG。',
      one: '1 个文件未能打开：$names。请使用 MP3、WAV、M4A 或 OGG。',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件未能打开：$names。请重新保存为普通 WAV 或 M4A。',
      one: '$names 未能打开。请重新保存为普通 WAV 或 M4A。',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个文件超过 2 GB：$names。',
      one: '1 个文件超过 2 GB：$names。',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => '继续中断的上传';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '“$name”（$size）尚未上传完成。将从中断处继续。';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '“$name”（$size）尚未上传完成。请重新选择同一个文件以继续。';
  }

  @override
  String get recording_resumeSizeMismatch => '这是另一个文件。请选择您正在上传的那个完全相同的文件。';

  @override
  String recording_sendStoppedAt(int percent) {
    return '发送停在了 $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration。请重新选择同一个文件以继续。';
  }

  @override
  String get recording_pickFileAgain => '选择文件';

  @override
  String import_largeFileWarning(String size) {
    return '大文件（$size）。请保持此标签页打开,直至上传完成。';
  }

  @override
  String get import_dropTitle => '把音频拖到这里';

  @override
  String get import_needsDescription => '每个音频发送前都需要描述。';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个音频待发送',
      one: '1 个音频待发送',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return '将 $name 移出列表';
  }

  @override
  String get import_descriptionHint => '这个音频讲的是什么，至少 20 个字';

  @override
  String get import_genreField => '类型和子类别';

  @override
  String get import_speechField => '说话方式';

  @override
  String get import_toldByField => '讲述人';

  @override
  String get import_chooseLater => '稍后选择';

  @override
  String get import_dropMore => '把更多音频拖到这里';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个音频',
      one: '1 个音频',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      '每个音频都需要描述。没有类型、子类别、说话方式或讲述人时，音频照样上传，并留在「缺少信息」中直到补全。点击「发送」后，音频立即上传。';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '发送 $count 个音频',
      one: '发送 1 个音频',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt => '写下这个音频讲的是什么，至少 20 个字。';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个音频没有描述。',
      one: '1 个音频没有描述。',
    );
    return '$_temp0';
  }

  @override
  String get import_done => '完成';

  @override
  String get import_withoutGenre => '没有类型时，音频以「未分类」录入。';

  @override
  String get import_sameForAll => '全部使用同一类型和讲述人';

  @override
  String get sendState_queued => '排队中';

  @override
  String get import_keepTabOpen => '发送时请勿关闭标签页。';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已发送 $count 个音频',
      one: '已发送 1 个音频',
    );
    return '$_temp0';
  }

  @override
  String get import_view => '查看';

  @override
  String get sendState_notSent => '未发送';

  @override
  String import_notSentName(String name) {
    return '$name 未发送。';
  }

  @override
  String get moveCategory_title => '移动分类';

  @override
  String get moveCategory_genre => '体裁';

  @override
  String get moveCategory_subcategory => '子类别';

  @override
  String get moveCategory_selectSubcategory => '选择子类别';

  @override
  String get cleaning_needsCleaning => '需要清理';

  @override
  String get cleaning_cleaning => '清理中...';

  @override
  String get cleaning_cleaned => '已清理';

  @override
  String get cleaning_cleanFailed => '清理失败';

  @override
  String get sync_uploading => '上传中...';

  @override
  String sync_pending(int count) {
    return '$count 待处理';
  }

  @override
  String get sync_waitingForWifi =>
      '上传正在等待 Wi-Fi。关闭\"仅在 Wi-Fi 下上传\"即可通过移动数据发送。';

  @override
  String get profile_photoUpdated => '头像已更新';

  @override
  String get profile_editName => '编辑显示名称';

  @override
  String get profile_nameHint => '您的姓名';

  @override
  String get profile_nameUpdated => '名称已更新';

  @override
  String get profile_uploadingPhoto => '正在上传照片';

  @override
  String get profile_photoFailed => '无法更换照片。请重试。';

  @override
  String profile_version(String version) {
    return '版本 $version';
  }

  @override
  String get profile_administration => '管理';

  @override
  String get profile_adminDashboard => '管理面板';

  @override
  String get profile_adminSubtitle => '项目与清理';

  @override
  String get profile_account => '账户';

  @override
  String get profile_logOut => '退出登录';

  @override
  String get profile_deleteAccount => '删除账户';

  @override
  String get profile_deleteAccountTitle => '删除您的账户？';

  @override
  String get profile_deleteAccountFailed => '无法删除账户。请重试。';

  @override
  String get profile_deleteAccountWarning =>
      '此操作是永久性的，无法撤消。您的账户将被删除，但已上传的录音将为语言项目保留。';

  @override
  String profile_typeDelete(String word) {
    return '输入 $word 以确认';
  }

  @override
  String get profile_clearCacheTitle => '释放空间？';

  @override
  String get profile_clearCacheMessage => '从设备上删除已发送的录音。尚未发送的录音仍保留在这里。';

  @override
  String get profile_cacheCleared => '空间已释放';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '空间已释放。有 $count 条录音尚未发送，因此保留。',
      one: '空间已释放。有 1 条录音尚未发送，因此保留。',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 条录音尚未发送，因此保留。',
      one: '有 1 条录音尚未发送，因此保留。',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 条录音无法删除。这部分空间未被释放。',
      one: '有 1 条录音无法删除。这部分空间未被释放。',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return '已成功加入\"$name\"';
  }

  @override
  String get profile_inviteDeclined => '邀请已拒绝';

  @override
  String get profile_language => '语言';

  @override
  String profile_lastSync(String time) {
    return '上次同步：$time';
  }

  @override
  String get profile_send => '发送';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个等待发送',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在发送 $count 条录音',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => '全部已发送';

  @override
  String get profile_syncNow => '立即同步';

  @override
  String get profile_wifiOnly => '仅在 Wi-Fi 下上传';

  @override
  String get profile_autoRemove => '从设备上删除已发送的录音';

  @override
  String get profile_clearCache => '立即释放空间';

  @override
  String get profile_device => '设备';

  @override
  String get profile_deviceSpace => '设备空间';

  @override
  String profile_freeSpace(String size) {
    return '可用 $size';
  }

  @override
  String profile_recordingsUse(String size) {
    return '录音占用 $size';
  }

  @override
  String get profile_freeSpaceUnknown => '可用空间';

  @override
  String get profile_cannotMeasure => '暂时无法测量';

  @override
  String get profile_freeUp => '释放';

  @override
  String get profile_decline => '拒绝';

  @override
  String get profile_accept => '接受';

  @override
  String get admin_title => '管理';

  @override
  String get admin_overview => '概览';

  @override
  String get admin_projects => '项目';

  @override
  String get admin_cleaning => '清理';

  @override
  String get admin_accessRequired => '仅限平台管理员。';

  @override
  String get admin_offline => '没有网络。网络恢复后数字会重新显示。';

  @override
  String get admin_statsNotLoaded => '无法加载数字。下拉重试。';

  @override
  String get admin_projectsNotLoaded => '无法加载项目。下拉重试。';

  @override
  String get admin_cleaningNotLoaded => '无法加载清理队列。下拉重试。';

  @override
  String get admin_statsNotLoadedWeb => '无法加载数字。';

  @override
  String get admin_projectsNotLoadedWeb => '无法加载项目。';

  @override
  String get admin_cleaningNotLoadedWeb => '无法加载清理队列。';

  @override
  String get admin_totalProjects => '个项目';

  @override
  String get admin_languages => '种语言';

  @override
  String get admin_recordings => '条录音';

  @override
  String get admin_totalHours => '累计录音';

  @override
  String get admin_activeUsers => '位活跃用户';

  @override
  String get admin_projectName => '名称';

  @override
  String get admin_projectColumn => '项目';

  @override
  String get admin_projectLanguage => '语言';

  @override
  String get admin_projectMembers => '成员';

  @override
  String get admin_projectRecordings => '录音';

  @override
  String get admin_projectDuration => '时长';

  @override
  String get admin_projectCreated => '创建时间';

  @override
  String get admin_noProjects => '暂无项目。';

  @override
  String get admin_unknownLanguage => '未知语言';

  @override
  String get admin_allProjects => '所有项目';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个项目',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位成员',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => '暂无录音';

  @override
  String get admin_descriptionOptional => '描述（选填）';

  @override
  String admin_cleanSelected(int count) {
    return '清理所选 ($count)';
  }

  @override
  String get admin_refreshCleaning => '刷新清理队列';

  @override
  String get admin_noCleaningRecordings => '没有标记为需要清理的录音';

  @override
  String get admin_cleanOnComputer => '请在电脑上打开以清理音频。这里可以查看队列。';

  @override
  String get admin_inQueue => '队列中';

  @override
  String get admin_cleaningTitle => '标题';

  @override
  String get admin_cleaningDuration => '时长';

  @override
  String get admin_cleaningSize => '大小';

  @override
  String get admin_cleaningFormat => '格式';

  @override
  String get admin_cleaningRecorded => '录制时间';

  @override
  String get admin_clean => '清理';

  @override
  String get admin_markAll => '全选';

  @override
  String admin_markRecording(String title) {
    return '选择$title';
  }

  @override
  String admin_cleanRecording(String title) {
    return '清理$title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '队列中 $count 条';
  }

  @override
  String admin_markedCount(int count) {
    return '已选 $count 条';
  }

  @override
  String get admin_cleaningTriggered => '清理已触发';

  @override
  String get admin_cleaningFailed => '触发清理失败';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '其余的没有开始。',
    );
    return '$started。$_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return '已触发 $total 条录音中 $success 条的清理';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date $time';
  }

  @override
  String get genre_narrative => '叙事';

  @override
  String get genre_narrativeDesc => '故事、记述及口头传统的叙事形式';

  @override
  String get genre_poeticSong => '诗歌 / 歌曲';

  @override
  String get genre_poeticSongDesc => '音乐和诗歌口头传统，包括赞美诗、哀歌和智慧诗';

  @override
  String get genre_instructional => '教导 / 规范';

  @override
  String get genre_instructionalDesc => '律法、仪式、程序和教导形式';

  @override
  String get genre_oralDiscourse => '口头论述';

  @override
  String get genre_oralDiscourseDesc => '演讲、教导、祷告和口头论述形式';

  @override
  String get genre_narrativeShort => '叙事';

  @override
  String get genre_poeticSongShort => '诗歌';

  @override
  String get genre_instructionalShort => '教导';

  @override
  String get genre_oralDiscourseShort => '论述';

  @override
  String get sub_historicalNarrative => '历史叙事';

  @override
  String get sub_personalAccount => '个人经历 / 见证';

  @override
  String get sub_parable => '比喻 / 寓言故事';

  @override
  String get sub_originStory => '起源 / 创世故事';

  @override
  String get sub_legend => '传说 / 英雄故事';

  @override
  String get sub_visionNarrative => '异象或梦境叙事';

  @override
  String get sub_genealogy => '家谱';

  @override
  String get sub_eventReport => '近期事件报告';

  @override
  String get sub_hymn => '赞美诗 / 敬拜歌曲';

  @override
  String get sub_lament => '哀歌';

  @override
  String get sub_funeralDirge => '丧歌';

  @override
  String get sub_victorySong => '凯歌 / 庆典歌曲';

  @override
  String get sub_loveSong => '情歌';

  @override
  String get sub_tauntSong => '嘲讽歌';

  @override
  String get sub_blessing => '祝福';

  @override
  String get sub_curse => '咒诅';

  @override
  String get sub_wisdomPoem => '智慧诗 / 箴言';

  @override
  String get sub_didacticPoetry => '教诲诗';

  @override
  String get sub_legalCode => '律法 / 法典';

  @override
  String get sub_ritual => '仪式 / 礼拜';

  @override
  String get sub_procedure => '程序 / 指南';

  @override
  String get sub_listInventory => '清单 / 名录';

  @override
  String get sub_propheticOracle => '先知谕言 / 演讲';

  @override
  String get sub_exhortation => '劝勉 / 讲道';

  @override
  String get sub_wisdomTeaching => '智慧教导';

  @override
  String get sub_prayer => '祷告';

  @override
  String get sub_dialogue => '对话';

  @override
  String get sub_epistle => '书信';

  @override
  String get sub_apocalypticDiscourse => '启示论述';

  @override
  String get sub_ceremonialSpeech => '典礼致辞';

  @override
  String get sub_communityMemory => '社区记忆';

  @override
  String get sub_historicalNarrativeDesc => '关于事件、战争和历史关键时刻的记述';

  @override
  String get sub_personalAccountDesc => '第一人称讲述的个人经历和信仰故事';

  @override
  String get sub_parableDesc => '传达道德或属灵教训的象征性故事';

  @override
  String get sub_originStoryDesc => '关于事物起源的故事';

  @override
  String get sub_legendDesc => '讲述杰出人物及其伟大事迹的故事';

  @override
  String get sub_visionNarrativeDesc => '关于神圣异象和先知性梦境的记述';

  @override
  String get sub_genealogyDesc => '家族谱系和祖先血脉的记录';

  @override
  String get sub_eventReportDesc => '社区近期发生事件的报告';

  @override
  String get sub_hymnDesc => '对上帝的赞美和敬拜之歌';

  @override
  String get sub_lamentDesc => '悲伤、哀痛和哀悼的表达';

  @override
  String get sub_funeralDirgeDesc => '在哀悼和安葬仪式中演唱的歌曲';

  @override
  String get sub_victorySongDesc => '庆祝胜利和欢乐事件的歌曲';

  @override
  String get sub_loveSongDesc => '表达爱与奉献的歌曲';

  @override
  String get sub_tauntSongDesc => '嘲讽敌人或不忠者的歌曲';

  @override
  String get sub_blessingDesc => '祈求神圣恩惠和保护的话语';

  @override
  String get sub_curseDesc => '宣告审判或神圣后果的话语';

  @override
  String get sub_wisdomPoemDesc => '传达实用智慧的短语和诗歌';

  @override
  String get sub_didacticPoetryDesc => '旨在教导和训诲的诗歌作品';

  @override
  String get sub_legalCodeDesc => '规则、法规和盟约条例';

  @override
  String get sub_ritualDesc => '规定的敬拜和神圣仪式形式';

  @override
  String get sub_procedureDesc => '分步骤的指导和实用指南';

  @override
  String get sub_listInventoryDesc => '目录、人口普查和有组织的记录';

  @override
  String get sub_propheticOracleDesc => '代表上帝传达的信息';

  @override
  String get sub_exhortationDesc => '敦促道德和属灵行动的演讲';

  @override
  String get sub_wisdomTeachingDesc => '关于智慧和正义生活的教导';

  @override
  String get sub_prayerDesc => '在敬拜或祈求中向上帝说的话';

  @override
  String get sub_dialogueDesc => '人与人之间的对话和交流';

  @override
  String get sub_epistleDesc => '写给社区或个人的书面信息';

  @override
  String get sub_apocalypticDiscourseDesc => '关于末世和上帝计划的启示';

  @override
  String get sub_ceremonialSpeechDesc => '用于正式或神圣场合的致辞';

  @override
  String get sub_communityMemoryDesc => '保存群体认同的共同回忆';

  @override
  String get register_intimate => '亲密';

  @override
  String get register_casual => '非正式 / 随意';

  @override
  String get register_consultative => '咨询式';

  @override
  String get register_formal => '正式 / 官方';

  @override
  String get register_ceremonial => '典礼式';

  @override
  String get register_elderAuthority => '长辈 / 权威';

  @override
  String get register_religiousWorship => '宗教 / 敬拜';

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
  String get locale_selectLanguage => '语言';

  @override
  String get filter_all => '全部';

  @override
  String get filter_pending => '待处理';

  @override
  String get filter_uploaded => '已上传';

  @override
  String get filter_needsCleaning => '需要清理';

  @override
  String get filter_unclassified => '未分类';

  @override
  String get filter_missingDescription => '缺少描述';

  @override
  String get detail_duration => '时长';

  @override
  String get detail_size => '大小';

  @override
  String get detail_cleaning => '清理';

  @override
  String get detail_retry => '重试';

  @override
  String get detail_notFlagged => '未标记';

  @override
  String get action_flagClean => '标记清理';

  @override
  String get action_clearFlag => '清除标记';

  @override
  String get projectPage_recordings => '录音';

  @override
  String get projectPage_hoursRecorded => '已录时长';

  @override
  String get projectPage_incomplete => '无记录';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音记录不完整',
      one: '1 条录音记录不完整',
    );
    return '$_temp0';
  }

  @override
  String get project_active => '活跃';

  @override
  String get recording_paused => '已暂停';

  @override
  String get recording_menuKeepsRecording => '录音时可以使用菜单。录音会继续。';

  @override
  String get recording_recording => '录音中';

  @override
  String get recording_tapToRecord => '点击录音';

  @override
  String get recording_sensitivity => '灵敏度';

  @override
  String get recording_sensitivityLow => '低';

  @override
  String get recording_sensitivityMed => '中';

  @override
  String get recording_sensitivityHigh => '高';

  @override
  String get recording_stopRecording => '停止录音';

  @override
  String get recording_stop => '停止并保存';

  @override
  String get recording_resume => '继续';

  @override
  String get recording_resumeSpoken => '继续录音';

  @override
  String get recording_minimize => '最小化';

  @override
  String get recording_minimizeSpoken => '最小化。您使用应用时录音会继续';

  @override
  String get recording_pause => '暂停';

  @override
  String get quickRecord_subtitle => '稍后分类';

  @override
  String get quickRecord_classifyLater => '稍后分类';

  @override
  String get classify_title => '分类录音';

  @override
  String get classify_action => '分类';

  @override
  String get classify_success => '录音已分类';

  @override
  String get classify_register => '语域';

  @override
  String get classify_selectRegister => '选择语域';

  @override
  String get classify_predominantHeader => '主要分类';

  @override
  String get classify_addAlternativeTitle => '有歧义？添加替代分类';

  @override
  String get classify_secondaryNote => '仅主要分类计入类型时间总计。';

  @override
  String get classify_secondaryGenre => '次要类型';

  @override
  String get classify_secondarySubcategory => '次要子类别';

  @override
  String get classify_secondaryRegister => '次要语域';

  @override
  String get classify_clearAlternative => '清除替代';

  @override
  String get recording_removeSecondary => '移除替代分类';

  @override
  String get recording_secondaryRemoved => '替代分类已移除';

  @override
  String get recording_secondaryCollisionBanner =>
      '此录音的主要和次要分类相同。清除次要分类或更改主要分类以进行同步。';

  @override
  String get recording_clearSecondary => '清除次要';

  @override
  String get recording_unclassified => '未分类';

  @override
  String get recording_unclassifiedDesc => '等待分类的录音';

  @override
  String get recording_unclassifiedSubcategoryDesc => '存放仍在等待分类的录音';

  @override
  String get recording_selectMicrophone => '麦克风';

  @override
  String get recording_builtInMicrophone => '设备默认';

  @override
  String get recording_micPermissionNeeded => '请允许使用麦克风以查看列表。';

  @override
  String get recording_micPermissionButton => '允许';

  @override
  String get recording_micPermissionDenied => '麦克风在设备设置中被禁用。';

  @override
  String get recording_noDevicesFound => '未找到麦克风。继续使用设备默认。';

  @override
  String get recording_storageLowWarnTitle => '空间不足';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return '大约可录 $minutes 分钟。';
  }

  @override
  String get recording_storageRefuseTitle => '没有空间可录音';

  @override
  String get recording_storageRefuseBody => '请从设备上删除已发送的内容。';

  @override
  String get recording_storageNotNow => '暂不';

  @override
  String get recording_storageFree => '释放空间';

  @override
  String get recording_storageRecord => '录音';

  @override
  String get recording_micBlockedTitle => '麦克风已被禁用';

  @override
  String get recording_micBlockedBody => '请在设备设置中允许使用麦克风以便录音。';

  @override
  String get recording_micBlockedOpenSettings => '打开设置';

  @override
  String get recording_storageBandTitle => '空间不足。';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '大约还能录 $minutes 分钟。',
      zero: '不足 1 分钟。',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped => '因存储空间不足停止录音。您的进度已保存。';

  @override
  String recording_savedAt(String time) {
    return '已保存于 $time';
  }

  @override
  String get recording_continuedInBackground => '录音已在后台继续。';

  @override
  String get recording_cancel => '取消';

  @override
  String get recording_recoverTitle => '恢复中断的录音？';

  @override
  String recording_recoverBody(int minutes) {
    return '我们发现了上次会话中约 $minutes 分钟的音频。';
  }

  @override
  String get recording_recoverButton => '恢复';

  @override
  String get recording_recoverDiscard => '放弃';

  @override
  String get recording_recoverFailedLastSegment => '末尾附近的部分音频无法读取并已跳过。';

  @override
  String get recording_finishFirst => '正在录音。请先结束录音。';

  @override
  String get recording_inProgressNotificationTitle => '正在录音';

  @override
  String get recording_inProgressNotificationBody => '点击返回应用';

  @override
  String get recording_finalizing => '正在完成录音…';

  @override
  String get recording_combiningSegments => '正在合并片段…';

  @override
  String get recording_compressingAudio => '正在压缩音频…';

  @override
  String get recording_finalizationDegradedHint => '音频质量可能会降低。';

  @override
  String get recording_notSavedTitle => '保存失败';

  @override
  String get recording_notSavedKept => '音频已保留在«待保存»中。你可以从那里保存。';

  @override
  String get recording_seeKept => '查看待保存';

  @override
  String get recording_nothingKept => '没有保留任何音频。';

  @override
  String get recording_recordAnew => '重新录音';

  @override
  String get recording_micRefusedWeb => '浏览器不允许使用麦克风。';

  @override
  String get recording_micRefusedWebHint => '请在地址旁的锁形图标中允许使用麦克风。';

  @override
  String get recording_browserCannotKeepTitle => '此浏览器无法保存录音';

  @override
  String get recording_browserCannotKeepBody => '请退出无痕窗口、清理设备空间或改用其他浏览器。';

  @override
  String get recording_finalizationFailedBody => '我们尝试恢复音频，但没有可用的片段。';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      '我们无法完成此录音的处理。它保存在您的未保存录音中。';

  @override
  String get recording_finalizationErrorBack => '返回';

  @override
  String get recording_discardAndReturn => '放弃并返回';

  @override
  String get recording_savingRecording => '正在保存';

  @override
  String get recording_processingYourAudio => '正在处理您的音频';

  @override
  String get recording_dontCloseSaveNext => '请不要关闭应用，表单马上打开。';

  @override
  String get recording_stageShortFinalizing => '完成中';

  @override
  String get recording_stageShortCombining => '合并中';

  @override
  String get recording_stageShortCompressing => '压缩中';

  @override
  String get recording_savedQualityReduced => '已保存。音质可能有所下降。';

  @override
  String get recording_savingPleaseWait => '正在保存录音，请稍等。';

  @override
  String get profile_defaultMicrophone => '麦克风';

  @override
  String get profile_systemDefault => '设备默认';

  @override
  String get profile_browserDefault => '浏览器默认';

  @override
  String get error_network => '无法连接到服务器。请检查您的网络连接并重试。';

  @override
  String get error_secureConnection => '无法建立安全连接。请稍后重试。';

  @override
  String get error_timeout => '请求超时。请检查您的网络连接并重试。';

  @override
  String get error_invalidCredentials => '邮箱或密码不正确。请重试。';

  @override
  String get error_userNotFound => '未找到与该邮箱关联的账户。';

  @override
  String get error_accountExists => '该邮箱已注册账户。';

  @override
  String get error_emailRequired => '请输入您的邮箱地址。';

  @override
  String get error_passwordRequired => '请输入您的密码。';

  @override
  String get error_sessionExpired => '您的会话已过期。请重新登录。';

  @override
  String get error_profileLoadFailed => '无法加载您的个人资料。请重试。';

  @override
  String get error_profileUpdateFailed => '无法更新您的个人资料。请重试。';

  @override
  String get error_imageUploadFailed => '无法上传图片。请重试。';

  @override
  String get error_notAuthenticated => '您尚未登录。请登录后重试。';

  @override
  String get error_noPermission => '您没有执行此操作的权限。';

  @override
  String get error_generic => '出了点问题。请稍后重试。';

  @override
  String get common_close => '关闭';

  @override
  String get storyteller_title => '讲述者';

  @override
  String get storyteller_singular => '讲述者';

  @override
  String get storyteller_addNew => '添加讲述者';

  @override
  String get storyteller_createTitle => '新讲述者';

  @override
  String get storyteller_editTitle => '编辑讲述者';

  @override
  String get storyteller_speakerName => '姓名';

  @override
  String get storyteller_sex => '性别';

  @override
  String get storyteller_sexMale => '男';

  @override
  String get storyteller_sexFemale => '女';

  @override
  String get storyteller_age => '年龄（选填）';

  @override
  String get storyteller_location => '地点（选填）';

  @override
  String get storyteller_dialect => '方言（选填）';

  @override
  String get storyteller_externalAcceptanceDescription =>
      '我确认此人已同意被录音，有签署的同意书或口头说出并录下的同意。';

  @override
  String get storyteller_externalAcceptanceInfo =>
      '录音前，请征得本人同意：签署的同意书，或大声说出并录下的同意。请将该记录交给项目负责人保管。';

  @override
  String get storyteller_createRequiresConnection => '创建讲述者需要联网。';

  @override
  String get storyteller_deleteTitle => '删除讲述者？';

  @override
  String storyteller_deleteMessage(String name) {
    return '$name 的录音将没有讲述者。';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return '$name的录音';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音',
      one: '1 条录音',
      zero: '还没有录音',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => '删除讲述者';

  @override
  String get storyteller_deleted => '讲述者已删除';

  @override
  String get storyteller_deleteFailed => '删除失败。请重试。';

  @override
  String get storyteller_selectHint => '选择讲述者';

  @override
  String get storyteller_required => '必须有讲述者';

  @override
  String get storyteller_searchPlaceholder => '搜索讲述者';

  @override
  String get storyteller_empty => '暂无讲述者';

  @override
  String get storyteller_emptyDescription => '为项目创建讲述者以分配到录音。';

  @override
  String get storyteller_offlineNoCache => '没有网络。连接后会显示讲述人。';

  @override
  String get storyteller_searchByNameOrPlace => '按姓名或地点搜索';

  @override
  String get storyteller_recent => '最近';

  @override
  String get storyteller_all => '所有人';

  @override
  String get storyteller_newOne => '新讲述人';

  @override
  String get storyteller_ageValidator => '请填写 1 到 120 之间的年龄。';

  @override
  String get storyteller_howToRecordConsent => '如何记录同意';

  @override
  String get storyteller_gotIt => '知道了';

  @override
  String get storyteller_dialectHint => '例如：巴拉那州的 Kaingang 语';

  @override
  String get storyteller_nameHint => '例如：Dona Iraci';

  @override
  String get storyteller_ageHint => '例如：72';

  @override
  String get storyteller_locationHint => '例如：Rio das Cobras';

  @override
  String get storyteller_saved => '讲述者已保存';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age岁';
  }

  @override
  String get filters_sheetTitle => '筛选';

  @override
  String filters_removeFilter(String name) {
    return '移除筛选 $name';
  }

  @override
  String get filters_sectionStatus => '本机状态';

  @override
  String get filters_sectionStatusHint => '筛选屏幕上已有的录音。离线也能用。';

  @override
  String get filters_sectionGenre => '类型';

  @override
  String get filters_sectionStoryteller => '讲述者';

  @override
  String get filters_sectionUser => '录制者';

  @override
  String get filters_sectionPendency => '服务器提示还缺什么';

  @override
  String get filters_sectionPendencyHint => '向服务器查询哪些录音还缺少信息。需要联网。';

  @override
  String get filter_apply => '应用';

  @override
  String get filter_reset => '重置';

  @override
  String get filter_clearAll => '清除全部';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个筛选条件',
      one: '1 个筛选条件',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => '任意用户';

  @override
  String get filter_userSearchHint => '按姓名或邮箱搜索';

  @override
  String filter_userYou(String email) {
    return '你 · $email';
  }

  @override
  String get filter_storytellerAll => '任意讲述者';

  @override
  String get filter_genreAll => '任意类型';

  @override
  String get filter_pendencyAll => '任意字段';

  @override
  String filters_subcategoryOf(String genre) {
    return '$genre子类别';
  }

  @override
  String get filters_anySubcategory => '任意';

  @override
  String get filters_otherStoryteller => '其他';

  @override
  String get filters_anyStoryteller => '任何人';

  @override
  String get filters_searchOtherStoryteller => '查找其他讲述者';

  @override
  String get filters_anyone => '任何人';

  @override
  String get filters_onlyNeedsCleaning => '仅标记为待清理的';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查看 $count 条录音',
      one: '查看 1 条录音',
      zero: '查看 $count 条录音',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => '查看录音';

  @override
  String get detail_recordedBy => '录制者';

  @override
  String get detail_storyteller => '讲述者';

  @override
  String get recording_unknownUser => '未知用户';

  @override
  String get common_ok => '确定';

  @override
  String get invite_title => '邀请成员';

  @override
  String get invite_roleMember => '成员';

  @override
  String get invite_roleManager => '管理员';

  @override
  String get invite_sendInvite => '发送邀请';

  @override
  String get invite_nameOrEmail => '姓名或电子邮件';

  @override
  String get invite_atLeastTwo => '请至少输入 2 个字。';

  @override
  String get invite_nobodyFound => '应用中没有叫这个名字的账户。';

  @override
  String get invite_who => '邀请对象';

  @override
  String get invite_change => '更换';

  @override
  String get invite_joinsAs => '加入身份';

  @override
  String get invite_managerCan => '管理员还可以邀请成员、将人移出团队并编辑项目。';

  @override
  String get invite_failed => '无法邀请。请重试。';

  @override
  String get invite_onlyAccounts => '这里只显示已有应用账户的人。请至少输入 2 个字。';

  @override
  String get recording_recoveryInProgress => '正在恢复…';

  @override
  String get recording_recoveryFailed => '恢复失败';

  @override
  String get recording_recoverySessionNotFound => '找不到会话';

  @override
  String get recording_recoveryNoAudio => '没有音频可恢复';

  @override
  String get recording_recoveryConcatFailed => '合并失败';

  @override
  String get a11y_startRecording => '开始录音';

  @override
  String get a11y_createProject => '创建项目';

  @override
  String get a11y_playAudio => '播放音频';

  @override
  String get a11y_pauseAudio => '暂停音频';

  @override
  String get a11y_minimapScrubber => '音频概览。点击或拖动以跳转到某个位置。';

  @override
  String a11y_tabLabel(String label) {
    return '$label 选项卡';
  }

  @override
  String get profile_adminBadge => '管理平台';

  @override
  String get profile_setYourName => '设置您的姓名';

  @override
  String get profile_changePhoto => '更换照片';

  @override
  String get profile_edit => '编辑';

  @override
  String get profile_inviteAcceptFailed => '接受邀请失败';

  @override
  String get profile_inviteDeclineFailed => '拒绝邀请失败';

  @override
  String get profile_typeDeleteWord => '删除';

  @override
  String trim_splitError(String error) {
    return '拆分错误：$error';
  }

  @override
  String get error_serverFailure => '服务器无法完成此请求。请重试。';

  @override
  String get error_importNoBytes => '此文件为空，无法导入。';

  @override
  String get error_ffmpegProcessingFailed => '音频处理失败。';

  @override
  String get error_downloadFailed => '下载失败。';

  @override
  String get projectSettings_noInternet => '没有网络';

  @override
  String get projectSettings_noInternetDescription => '网络恢复后项目就会打开。';

  @override
  String get recording_noAudioAvailable => '没有可用的音频';

  @override
  String get recording_noPendingUploads => '没有等待上传的文件';

  @override
  String get recording_uploadQueue => '上传队列';

  @override
  String get recording_previewSelection => '预览选区';

  @override
  String get recording_stopPreview => '停止预览';

  @override
  String get recording_audioLoadFailed => '加载音频失败';

  @override
  String get status_offlineNotice => '没有网络。网络恢复后会继续发送。';

  @override
  String get status_noProject => '未分配项目。';

  @override
  String get status_noProjectSubtitle => '您尚未被添加到任何项目中。请联系管理员并等待分配。';

  @override
  String get a11y_recordingInProgress => '正在录音，点击暂停';

  @override
  String get a11y_recordingPaused => '录音已暂停，点击继续';

  @override
  String get recording_audioFileNotFound => '未找到音频文件';

  @override
  String trim_segmentRemoved(int index) {
    return '片段 $index — 已移除';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return '片段 $index，共 $total 个';
  }

  @override
  String get recovery_interruptedTitle => '已中断的录音';

  @override
  String recovery_startedAt(String time) {
    return '开始于 $time';
  }

  @override
  String get recovery_resume => '继续';

  @override
  String get recovery_save => '保存';

  @override
  String get recovery_discard => '丢弃';

  @override
  String get recovery_confirmDiscardTitle => '丢弃录音？';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration 的音频将被永久删除。';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音已中断 — 点按继续',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音未保存',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return '最新 · $duration · $time';
  }

  @override
  String get recovery_review => '查看';

  @override
  String get recovery_unsavedTitle => '未保存的录音';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音待查看',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => '全部丢弃';

  @override
  String get recovery_discardAllTitle => '丢弃所有录音？';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将永久删除 $count 条录音。',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => '新';

  @override
  String get recovery_mostRecent => '最新';

  @override
  String recovery_recordingNumbered(int number) {
    return '录音 $number';
  }

  @override
  String get format_yesterday => '昨天';

  @override
  String get recovery_backToList => '暂不';

  @override
  String get upload_inProgressNotificationTitle => '正在上传录音';

  @override
  String get upload_inProgressNotificationBody => '正在后台发送音频';

  @override
  String get upload_completeNotificationTitle => '上传完成';

  @override
  String get upload_failedNotificationTitle => '上传失败';

  @override
  String get liveActivity_recordingStatus => '录音中';

  @override
  String get liveActivity_uploadingStatus => '上传中';

  @override
  String get recording_completeFicha => '完善信息';

  @override
  String get recording_completeFichaTitle => '完善信息';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还有 $count 项未填写。可以现在填写，也可以稍后再来。',
      one: '还有 1 项未填写。可以现在填写，也可以稍后再来。',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => '开始';

  @override
  String get recording_completeFichaContinue => '继续';

  @override
  String get recording_pendencyClassification => '未分类';

  @override
  String get recording_pendencyClassificationContext => '体裁和语域说明这是哪一类故事。';

  @override
  String get recording_pendencyDescription => '描述过短';

  @override
  String get recording_pendencyDescriptionContext => '用几句话说明录音中的内容。';

  @override
  String get recording_pendencyStoryteller => '未指定讲述者';

  @override
  String get recording_pendencyStorytellerContext => '谁讲述了这个故事。';

  @override
  String get trim_excludeRange => '排除片段';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return '服务器拒绝了编辑后的音频（$reason）。之前的音频仍保持发布。';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      '服务器拒绝了编辑后的音频。之前的音频仍保持发布。';

  @override
  String get recording_uploadRefusedMessage => '上传被拒绝。您可以重试。';

  @override
  String get recording_uploadRefusalObjectMissing => '音频未到达服务器';

  @override
  String get recording_uploadRefusalSizeMismatch => '音频大小与记录的大小不一致';

  @override
  String get recording_uploadRefusalChecksumMismatch => '音频内容与发送的不一致';

  @override
  String get recordings_viewAll => '全部';

  @override
  String get recordings_viewMissing => '缺少信息';

  @override
  String recordings_viewMissingCount(int count) {
    return '缺少信息 · $count';
  }

  @override
  String get recordings_viewWaiting => '等待中';

  @override
  String recordings_viewWaitingCount(int count) {
    return '等待中 · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个等待发送',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => '全部重试';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total 条录音中的 $shown 条',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return '已开启筛选：$list。更改';
  }

  @override
  String get recordings_filterCleaning => '标记为待清理';

  @override
  String recordings_missingLine(String list) {
    return '缺少：$list';
  }

  @override
  String get recordings_missingGenre => '体裁';

  @override
  String get recordings_missingRegister => '讲述方式';

  @override
  String get recordings_missingStoryteller => '讲述人';

  @override
  String get recordings_missingDescription => '描述';

  @override
  String get recordings_missingOffline => '需要联网才能查看缺少的内容。';

  @override
  String get recordings_missingFailed => '暂时无法查看缺少的内容。';

  @override
  String get recordings_seeAll => '查看全部';

  @override
  String get recordings_missingRest => '需要联网才能查看其余内容。';

  @override
  String get recordings_missingFailedRest => '暂时无法查看其余内容。';

  @override
  String get profile_leavePendingTitle => '此设备上还有录音';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音尚未发送。它们保存在这里，只有你在此设备上重新登录后才会继续。',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条录音尚未保存。它们保存在这里，只有你在此设备上重新登录后才会继续。',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent 条录音尚未发送',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved 条尚未保存',
    );
    return '$_temp0，$_temp1。它们保存在这里，只有你在此设备上重新登录后才会继续。';
  }

  @override
  String get profile_leaveAnyway => '仍然退出登录';

  @override
  String get paraSalvar_mostRecent => '最新';

  @override
  String get paraSalvar_continue => '继续录音';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day $time';
  }

  @override
  String get paraSalvar_title => '待保存';

  @override
  String get paraSalvar_sentence => '在你说明是谁讲述之前，它们会留在这台设备上。';

  @override
  String get paraSalvar_sentenceWeb => '在你说明是谁讲述之前，它们会留在这个浏览器里。';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '丢弃这 $count 条录音？',
      one: '丢弃这条录音？',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => '此操作无法撤销。';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已丢弃 $count 条录音',
      one: '录音已丢弃',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => '简介';

  @override
  String get recording_fileDetails => '文件详情';

  @override
  String get recording_recordedOn => '录制时间';

  @override
  String get recording_part => '部分';

  @override
  String recording_partOfCount(int index, int count) {
    return '第 $index 部分，共 $count 部分';
  }

  @override
  String get recording_splitOrigin => '拆分自';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return '同时归类为$classification';
  }

  @override
  String get recording_secondClassification => '另一个分类';

  @override
  String get recording_secondChange => '更改';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title。除了$classification。';
  }

  @override
  String get recording_secondSubcategory => '子类别';

  @override
  String get recording_spaceKeyHint => '空格键：播放或暂停';

  @override
  String get recording_needsTitle => '还缺';

  @override
  String get recording_needNameTaken => '已有同名的录音。';

  @override
  String get recording_needDescriptionShort => '请在描述中再多写一些才能发送。';

  @override
  String get recording_needSendStopped => '多次尝试后发送已停止。';

  @override
  String get recording_needAudioRefused => '项目没有接受这段音频。';

  @override
  String get recording_needEditedAudioRefused => '项目没有接受编辑后的音频。之前的音频仍在项目中。';

  @override
  String get recording_needAudioGone => '这条录音的音频已不在这台设备上。';

  @override
  String get recording_needSecondaryEqual => '另一个分类与主分类相同。';

  @override
  String get recording_needDetailsNotSent => '详情的修改没有发送。';

  @override
  String get recording_needRename => '改名';

  @override
  String get recording_needWriteDescription => '写描述';

  @override
  String get recording_needRemoveSecondary => '去掉另一个';

  @override
  String get recording_needEditAgain => '再次编辑';

  @override
  String get recording_fichaIncomplete => '信息不完整';

  @override
  String get recording_fichaSign => '信息';
}
