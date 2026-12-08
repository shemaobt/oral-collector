// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => '홈';

  @override
  String get nav_record => '녹음';

  @override
  String get nav_recordings => '녹음 목록';

  @override
  String get nav_projects => '프로젝트';

  @override
  String get nav_profile => '프로필';

  @override
  String get common_cancel => '취소';

  @override
  String get common_resume => '계속';

  @override
  String get common_undo => '실행 취소';

  @override
  String get common_undoFailed => '실행 취소하지 못했어요.';

  @override
  String get common_undoKept => '녹음이 돌아왔어요. «저장할 녹음»에 있어요.';

  @override
  String get common_back => '뒤로';

  @override
  String get common_discard => '삭제';

  @override
  String get common_save => '저장';

  @override
  String get common_delete => '삭제';

  @override
  String get common_remove => '제거';

  @override
  String get common_continue => '계속';

  @override
  String get common_next => '다음';

  @override
  String get common_retry => '재시도';

  @override
  String get projectHours_noInternetDescription => '인터넷이 다시 연결되면 시간이 표시됩니다.';

  @override
  String get projectHours_loadFailed => '시간을 불러오지 못했습니다.';

  @override
  String get projectHours_title => '하위 범주별 시간';

  @override
  String get projectHours_lead => '이야기 종류마다 지금까지 녹음한 양입니다.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 녹음',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => '아직 녹음 없음';

  @override
  String get common_move => '이동';

  @override
  String get common_invite => '초대';

  @override
  String get common_download => '다운로드';

  @override
  String get common_clear => '지우기';

  @override
  String get common_untitled => '제목 없음';

  @override
  String get common_loading => '로딩 중';

  @override
  String get common_updating => '업데이트 중';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => '목소리를 보존하고 이야기를 나누세요.';

  @override
  String get auth_welcomeBack => '다시 오신 것을 환영합니다';

  @override
  String get auth_signInSubtitle => '이야기를 계속 수집하려면 로그인하세요.';

  @override
  String get auth_failCredentialsTitle => '이메일 또는 비밀번호가 올바르지 않습니다.';

  @override
  String get auth_failCredentialsBody => '다시 시도해 주세요.';

  @override
  String get auth_failNetworkTitle => '서버에 연결할 수 없습니다.';

  @override
  String get auth_failNetworkBody => '인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get auth_failTimeoutTitle => '요청 시간이 초과되었습니다.';

  @override
  String get auth_failTimeoutBody => '연결을 확인하고 다시 시도해 주세요.';

  @override
  String get auth_failOtherTitle => '문제가 발생했습니다.';

  @override
  String get auth_failOtherBody => '나중에 다시 시도해 주세요.';

  @override
  String get auth_failSignupTitle => '계정을 만들 수 없습니다.';

  @override
  String get auth_failSignupBody => '정보를 확인하고 다시 시도하세요.';

  @override
  String get auth_failAccountExistsTitle => '이 이메일로 된 계정이 이미 있습니다.';

  @override
  String get auth_signUpSubtitle => '이야기 수집가들과 함께하세요.';

  @override
  String get auth_backToSignIn => '로그인으로 돌아가기';

  @override
  String get auth_emailLabel => '이메일';

  @override
  String get auth_emailHint => '내@이메일.com';

  @override
  String get auth_emailRequired => '이메일을 입력해 주세요.';

  @override
  String get auth_emailInvalid => '유효한 이메일을 입력해 주세요.';

  @override
  String get auth_passwordLabel => '비밀번호';

  @override
  String get auth_passwordHint => '8자 이상';

  @override
  String get auth_passwordRequired => '비밀번호를 입력해 주세요.';

  @override
  String get auth_passwordTooShort => '8자 이상.';

  @override
  String get auth_showPassword => '보기';

  @override
  String get auth_hidePassword => '숨기기';

  @override
  String get auth_showPasswordLabel => '비밀번호 보기';

  @override
  String get auth_hidePasswordLabel => '비밀번호 숨기기';

  @override
  String get auth_nameLabel => '이름';

  @override
  String get auth_nameHint => '내 이름';

  @override
  String get auth_nameRequired => '표시 이름을 입력해 주세요.';

  @override
  String get auth_signIn => '로그인';

  @override
  String get auth_signingIn => '로그인 중…';

  @override
  String get auth_createAccount => '계정 만들기';

  @override
  String get auth_creatingAccount => '계정 만드는 중…';

  @override
  String get auth_haveAccountSignIn => '계정이 있으신가요? 로그인';

  @override
  String get auth_forgotPassword => '비밀번호를 잊었어요';

  @override
  String get auth_forgotPasswordSubtitle => '이메일로 링크를 보내 드릴게요.';

  @override
  String get auth_sendResetLink => '링크 보내기';

  @override
  String get auth_sending => '보내는 중…';

  @override
  String get auth_saving => '저장 중…';

  @override
  String get auth_checkYourEmail => '이메일을 확인하세요';

  @override
  String auth_resetEmailSent(String email) {
    return '$email(으)로 링크를 보냈습니다.';
  }

  @override
  String get auth_resendEmail => '재전송';

  @override
  String get auth_newPassword => '새 비밀번호';

  @override
  String get auth_resetPasswordSubtitle => '로그인할 때 사용할 비밀번호를 정하세요.';

  @override
  String get auth_resetPasswordButton => '비밀번호 저장';

  @override
  String get auth_resetSuccess => '이제 새 비밀번호로 로그인하세요.';

  @override
  String get auth_passwordChanged => '비밀번호가 변경되었습니다';

  @override
  String get auth_invalidResetLink => '이 링크는 더 이상 유효하지 않습니다';

  @override
  String get auth_invalidResetLinkMessage => '만료되었거나 이미 사용된 링크입니다.';

  @override
  String get auth_requestNewLink => '다른 링크 요청';

  @override
  String get auth_deadLinkSign => '잘 되지 않았어요';

  @override
  String get home_switchProject => '프로젝트 전환';

  @override
  String home_switchProjectNamed(String name) {
    return '프로젝트 $name. 프로젝트 전환';
  }

  @override
  String profile_openFor(String name) {
    return '$name의 프로필';
  }

  @override
  String get home_genres => '장르';

  @override
  String get home_latestRecordings => '최근 녹음';

  @override
  String get home_seeAll => '모두 보기';

  @override
  String get home_tableRecording => '녹음';

  @override
  String get home_tableWhen => '언제';

  @override
  String get home_tableState => '상태';

  @override
  String get home_inviteAsMember => '구성원으로 참여 초대';

  @override
  String get home_inviteAsManager => '관리자로 참여 초대';

  @override
  String get home_needsDoing => '할 일';

  @override
  String get home_toSave => '저장 대기';

  @override
  String get home_notSent => '전송 안 됨';

  @override
  String get home_notFinished => '전송이 끝나지 않음';

  @override
  String get home_resolve => '해결';

  @override
  String get home_incomplete => '정보 미완성';

  @override
  String get home_complete => '완성';

  @override
  String get home_offline => '인터넷 없음. 녹음한 내용은 여기에 보관됩니다.';

  @override
  String home_waitingInternet(int count) {
    return '$count개 인터넷 대기 중';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count개 Wi-Fi 대기 중';
  }

  @override
  String get home_loadFailed => '프로젝트를 불러오지 못했습니다.';

  @override
  String get home_noProject => '아직 프로젝트에 참여하지 않았습니다';

  @override
  String get home_noProjectAskInvite => '프로젝트 관리자에게 초대를 요청하세요.';

  @override
  String get home_noProjectAcceptInvite => '초대를 수락하여 시작하세요.';

  @override
  String get home_noProjectCreateOrAsk => '프로젝트를 만들거나 초대를 요청하세요.';

  @override
  String get nav_recordOffNoProject => '녹음, 꺼짐: 아직 프로젝트에 참여하지 않았습니다';

  @override
  String nav_recordingBand(String time) {
    return '녹음 중 · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours시간 ',
      zero: '',
    );
    return '녹음 중, $_temp0$minutes분 $seconds초. 녹음으로 돌아가기';
  }

  @override
  String get nav_recordingDiscSpoken => '녹음 중. 녹음으로 돌아가기';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours $minutes';
  }

  @override
  String get home_noGenres => '이 프로젝트에는 아직 장르가 없습니다.';

  @override
  String get stats_recordings => '녹음';

  @override
  String get stats_recorded => '녹음됨';

  @override
  String get stats_members => '구성원';

  @override
  String get project_switchTitle => '프로젝트 전환';

  @override
  String get project_viewProject => '프로젝트 보기';

  @override
  String get project_viewProjectHint => '화자, 팀, 숫자';

  @override
  String get project_projects => '프로젝트';

  @override
  String get project_subtitle => '컬렉션 관리';

  @override
  String get project_noProjectsTitle => '프로젝트가 아직 없습니다';

  @override
  String get project_noProjectsSubtitle => '구전 이야기 수집을 시작하려면 첫 번째 프로젝트를 만드세요.';

  @override
  String get project_newProject => '새 프로젝트';

  @override
  String get project_projectNameRequired => '프로젝트 이름을 입력하세요.';

  @override
  String get project_description => '설명';

  @override
  String get project_descriptionHint => '이 프로젝트의 내용';

  @override
  String get project_language => '언어';

  @override
  String get project_selectLanguage => '언어 선택';

  @override
  String get project_createProject => '프로젝트 만들기';

  @override
  String get project_languageRequired => '프로젝트 언어를 선택하세요.';

  @override
  String get project_created => '프로젝트를 만들었습니다';

  @override
  String get project_selectLanguageTitle => '언어';

  @override
  String get project_addLanguageTitle => '새 언어';

  @override
  String get project_addLanguageSubtitle => '언어를 찾지 못했나요? 이름과 코드를 입력하세요.';

  @override
  String get project_languageName => '이름';

  @override
  String get project_languageNameRequired => '언어 이름을 입력하세요.';

  @override
  String get project_languageCode => '코드';

  @override
  String get project_languageCodeHint => '예: kos';

  @override
  String get project_languageCodeHelp => '1~3글자.';

  @override
  String get project_languageCodeRequired => '코드를 입력하세요.';

  @override
  String get project_languageCodeTooLong => '코드는 1~3글자입니다.';

  @override
  String get project_addLanguage => '추가';

  @override
  String get project_noLanguagesFound => '해당 이름의 언어가 없습니다.';

  @override
  String get project_addNewLanguage => '다른 언어 추가';

  @override
  String project_addAsNewLanguage(String query) {
    return '«$query» 추가';
  }

  @override
  String get project_searchLanguages => '언어 검색';

  @override
  String get projectSettings_updated => '프로젝트가 업데이트되었습니다';

  @override
  String get projectSettings_edit => '편집';

  @override
  String get projectSettings_editTitle => '프로젝트 편집';

  @override
  String get projectSettings_saveFailed => '저장하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get projectSettings_team => '팀';

  @override
  String get projectSettings_takeOutTitle => '팀에서 내보내시겠습니까?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name 님은 더 이상 이 프로젝트를 볼 수 없습니다.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name 님이 팀에서 나갔습니다';
  }

  @override
  String get projectSettings_takeOutFailed => '내보내지 못했습니다. 다시 시도해 주세요.';

  @override
  String get projectSettings_teamEmpty => '아직 팀에 아무도 없습니다.';

  @override
  String get projectSettings_teamOffline => '인터넷이 없습니다. 연결하면 팀이 나타납니다.';

  @override
  String get projectSettings_teamLoadFailed => '팀을 불러오지 못했습니다.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (나)';
  }

  @override
  String get projectSettings_takeOut => '내보내기';

  @override
  String projectSettings_takeOutLabel(String name) {
    return '팀에서 $name 내보내기';
  }

  @override
  String get projectSettings_inviteSent => '초대가 전송되었습니다';

  @override
  String get recording_selectGenre => '장르 선택';

  @override
  String get recording_selectRegisterSubtitle => '언어 사용역을 선택하세요';

  @override
  String get recording_recordingStepSubtitle => '이야기를 녹음하세요';

  @override
  String get recording_reviewStep => '녹음 검토';

  @override
  String get recording_reviewStepSubtitle => '듣고 저장하세요';

  @override
  String get recording_noSubcategories => '사용 가능한 하위 분류가 없습니다';

  @override
  String get recording_titleHint => '녹음 제목';

  @override
  String get recording_descriptionHint => '이 녹음을 설명해 주세요';

  @override
  String recording_descriptionTooShort(int count) {
    return '이 녹음을 최소 $count자 이상으로 설명해 주세요';
  }

  @override
  String get recording_titleRequired => '제목은 비워둘 수 없습니다';

  @override
  String get recording_title => '제목';

  @override
  String get recording_description => '설명';

  @override
  String get recording_editDetails => '세부 정보 편집';

  @override
  String get recording_editAudio => '오디오 편집';

  @override
  String get recording_name => '이름';

  @override
  String recording_narratorChange(String name) {
    return '화자: $name. 바꾸기';
  }

  @override
  String get recording_descriptionPlaceholder => '이 녹음이 무엇에 관한 것인지';

  @override
  String get recording_nameTaken => '같은 이름의 녹음이 이미 있습니다. 다른 이름을 선택하세요.';

  @override
  String get recording_descriptionTooShortToSend => '보내려면 조금 더 적어 주세요.';

  @override
  String get recording_detailsSaved => '세부 정보가 저장되었습니다';

  @override
  String get recording_saveRecording => '녹음 저장';

  @override
  String get recording_discard => '삭제';

  @override
  String get recording_discardTitle => '녹음을 삭제하시겠습니까?';

  @override
  String get recording_discardMessage => '이 녹음은 영구적으로 삭제됩니다.';

  @override
  String get recording_saved => '녹음이 저장되었습니다';

  @override
  String get saveForm_whoTold => '누가 이야기했나요?';

  @override
  String get saveForm_discard => '녹음 버리기';

  @override
  String get saveForm_discarded => '녹음을 버렸어요';

  @override
  String get recording_newPartDiscarded => '새 부분을 버렸습니다';

  @override
  String get saveForm_later => '나중에';

  @override
  String get saveForm_laterSpoken => '나중에. 녹음은 «저장 대기»에 남아요';

  @override
  String saveForm_descriptionHint(int count) {
    return '최소 $count자';
  }

  @override
  String get saveForm_theRecording => '녹음';

  @override
  String saveForm_recordedWhen(String when) {
    return '녹음됨 $when';
  }

  @override
  String get saveForm_saveAndSend => '저장하고 보내기';

  @override
  String get saveForm_sendsToProject => '저장하면 바로 프로젝트로 갑니다.';

  @override
  String get saveForm_closeTabHint => '탭을 닫아도 나중에 녹음 목록에서 이어서 할 수 있어요.';

  @override
  String saveForm_sendStopped(int percent) {
    return '$percent%에서 전송이 멈췄어요. 오디오는 이 브라우저에 보관되어 있어요.';
  }

  @override
  String get saveForm_sendDiscarded => '전송을 버렸어요';

  @override
  String get saveForm_savedAndSent => '녹음을 저장하고 보냈어요';

  @override
  String get saveForm_titleTaken => '같은 이름의 녹음이 이미 있어요. 다른 이름을 고르세요.';

  @override
  String get saveForm_genre => '장르';

  @override
  String get saveForm_speech => '말하기 방식';

  @override
  String saveForm_subcategoryOf(String genre) {
    return '$genre의 하위 분류';
  }

  @override
  String get saveForm_incompleteNote =>
      '분류를 모두 마치지 않으면 완료할 때까지 녹음이 «빠진 정보»에 남습니다.';

  @override
  String get saveForm_titleOptional => '제목 (선택 사항)';

  @override
  String get saveForm_laterWebSpoken => '나중에. 녹음은 이 브라우저의 «저장 대기»에 남아요';

  @override
  String get saveForm_other => '기타';

  @override
  String get saveForm_otherPerson => '다른 사람 선택';

  @override
  String saveForm_stepOf(int step, int total) {
    return '$total단계 중 $step단계';
  }

  @override
  String get saveForm_recordedNow => '방금 녹음함';

  @override
  String saveForm_keptWhen(String when) {
    return '$when 보관함';
  }

  @override
  String get saveForm_whatAbout => '무엇에 관한 이야기인가요?';

  @override
  String get saveForm_whatAboutRecording => '녹음은 무엇에 관한 것인가요?';

  @override
  String get saveForm_aboutExample => '예: 조아킹 씨가 마을이 이사하던 때를 떠올립니다.';

  @override
  String get recording_fichaComplete => '정보를 모두 채웠습니다';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. 이것만 채우면 됩니다.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => '어떤 장르인가요?';

  @override
  String saveForm_whatKind(String genre) {
    return '어떤 종류의 $genre인가요?';
  }

  @override
  String get saveForm_howWasSpeech => '말투는 어땠나요?';

  @override
  String get saveForm_saved => '저장됨';

  @override
  String get saveForm_laterSavedSpoken => '나중에. 녹음은 이미 저장되었고 «빠진 정보»에서 기다려요';

  @override
  String saveForm_atLeastLetters(int count) {
    return '최소 $count자.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count자 남음',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => '녹음 업로드 중…';

  @override
  String recording_uploadFailed(String error) {
    return '업로드 실패: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => '중지';

  @override
  String get recording_notFound => '녹음을 찾을 수 없습니다';

  @override
  String get recording_gone => '이 녹음은 더 이상 여기에 없습니다.';

  @override
  String get recording_seeRecordings => '녹음 보기';

  @override
  String get recording_splitRecording => '녹음 편집';

  @override
  String get recording_moveCategory => '분류 이동';

  @override
  String get recording_downloadAudio => '오디오 다운로드';

  @override
  String get recording_downloadAudioMessage =>
      '오디오 파일이 이 기기에 저장되어 있지 않습니다. 자르기 위해 다운로드하시겠습니까?';

  @override
  String get recording_downloadBeforeCutTitle => '자르기 전에 다운로드하세요';

  @override
  String get recording_notOnThisDevice => '이 녹음은 이 기기에 없습니다.';

  @override
  String get common_notNow => '나중에';

  @override
  String get recording_audioNotAvailable => '오디오 파일을 사용할 수 없습니다';

  @override
  String get recording_deleteTitle => '녹음 삭제';

  @override
  String get recording_deleteMessage =>
      '이 녹음은 기기에서 영구적으로 삭제됩니다. 업로드된 경우 서버에서도 제거됩니다. 이 작업은 취소할 수 없습니다.';

  @override
  String get recording_deleteNoPermission => '이 녹음을 삭제할 권한이 없습니다';

  @override
  String get recording_deleteFailed => '녹음 삭제에 실패했습니다';

  @override
  String get recording_deleteEverywhereTitle => '모든 곳에서 삭제할까요?';

  @override
  String get recording_deleteEverywhereMessage => '되돌릴 수 없어요.';

  @override
  String get recording_deleted => '녹음을 삭제했어요';

  @override
  String get recording_deleteFailedLocal => '서버에서 삭제하지 못했습니다. 로컬에서 제거합니다.';

  @override
  String get recording_cleaningStatusFailed => '서버에서 클리닝 상태를 업데이트하지 못했습니다';

  @override
  String get recording_savedOnDeviceOnly =>
      '이 기기에 저장되었습니다 — 서버는 아직 이 변경을 받지 못했습니다. 연결이 돌아오면 자동으로 전송됩니다.';

  @override
  String get recording_updateNoPermission => '이 녹음을 업데이트할 권한이 없습니다';

  @override
  String get recording_moveNoPermission => '이 녹음을 이동할 권한이 없습니다';

  @override
  String get recording_movedSuccess => '녹음이 성공적으로 이동되었습니다';

  @override
  String get recording_updateFailed => '서버에서 업데이트하지 못했습니다';

  @override
  String get recording_exportAudio => '오디오 내보내기';

  @override
  String get recording_exportShareFailed => '오디오 파일 공유 실패';

  @override
  String get recording_replaceAudio => '오디오 교체';

  @override
  String get recording_menuDownloadAudio => '오디오 다운로드';

  @override
  String get recording_menuReplaceAudio => '오디오 교체';

  @override
  String get recording_menuMarkCleaning => '정리 표시';

  @override
  String get recording_menuUnmarkCleaning => '정리 표시 해제';

  @override
  String get recording_downloadingAudio => '오디오 다운로드 중';

  @override
  String get recording_downloadAudioFailed => '오디오를 내려받지 못했습니다. 다시 시도하세요.';

  @override
  String get recording_downloadNeedsInternet => '오디오를 다운로드하려면 인터넷이 필요합니다.';

  @override
  String get recording_markedForCleaning => '정리 표시됨';

  @override
  String get recording_replaceTitle => '오디오를 교체하시겠습니까?';

  @override
  String get recording_replaceMessage =>
      '현재 오디오는 24시간 동안 임시 보관함으로 이동하고 선택한 파일로 교체됩니다. 원본과 동일한 형식의 오디오 파일만 사용할 수 있습니다.';

  @override
  String get recording_replaceReuploadNotice =>
      '이 녹음은 이미 업로드되었습니다. 새 파일이 서버의 기존 파일을 덮어씁니다.';

  @override
  String get recording_replaceConfirm => '교체';

  @override
  String recording_replaceFormatMismatch(String format) {
    return '원본처럼 $format 파일을 선택하세요.';
  }

  @override
  String get recording_replaceInvalidAudio => '선택한 오디오 파일을 읽을 수 없습니다';

  @override
  String get recording_replaceSuccess => '오디오가 교체되었습니다';

  @override
  String get recording_replaceForGoodTitle => '오디오를 교체할까요?';

  @override
  String get recording_replaceForGoodMessage =>
      '프로젝트의 오디오가 선택한 파일로 교체돼요. 되돌릴 수 없어요.';

  @override
  String get recording_replaceForGoodConfirm => '교체';

  @override
  String get recording_replaceFailed => '오디오 교체 실패';

  @override
  String get recording_replaceNotAvailableWeb => '오디오 교체는 웹 앱에서 지원되지 않습니다';

  @override
  String get recordings_title => '녹음 목록';

  @override
  String get recordings_searchHint => '검색';

  @override
  String get recordings_importAudio => '오디오 가져오기';

  @override
  String get recordings_filterIdle => '장르, 이야기꾼 또는 녹음한 사람으로 필터';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '필터, 필터 $count개 켜짐',
      one: '필터, 필터 1개 켜짐',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => '프로젝트 선택';

  @override
  String get recordings_selectProjectSubtitle => '녹음을 보려면 프로젝트를 선택하세요';

  @override
  String get recordings_chooseProject => '프로젝트 선택';

  @override
  String get recordings_noRecordings => '녹음이 아직 없습니다';

  @override
  String get recordings_noRecordingsSubtitle =>
      '마이크를 탭하여 첫 번째 이야기를 녹음하거나 오디오 파일을 가져오세요.';

  @override
  String get recordings_import => '가져오기';

  @override
  String get recordings_emptyProjectTitle => '이 프로젝트에는 아직 녹음이 없습니다.';

  @override
  String get recordings_emptyProjectHint => '녹음하거나 오디오를 이 화면으로 끌어 놓으세요.';

  @override
  String get recordings_offlineFilterTitle => '오프라인에서는 볼 수 없음';

  @override
  String get recordings_offlineFilterDescription =>
      '어떤 녹음에 아직 정보가 빠져 있는지는 서버가 판단합니다. 다시 연결해 확인하거나, 필터를 지우고 이 기기의 모든 녹음을 살펴보세요.';

  @override
  String get recordings_filterErrorTitle => '지금은 확인할 수 없음';

  @override
  String get recordings_filterErrorDescription =>
      '서버가 응답하지 않아 어떤 녹음에 정보가 빠져 있는지 알 수 없습니다. 다시 시도하거나, 필터를 지우고 이 기기의 모든 녹음을 살펴보세요.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개',
      one: '녹음 1개',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => '기기에 있음';

  @override
  String get sendState_sending => '보내는 중';

  @override
  String get sendState_sent => '보냄';

  @override
  String get sendState_missingDetails => '정보 부족';

  @override
  String get sendState_paused => '멈춤';

  @override
  String get sendState_pausedWhileRecording => '녹음하는 동안 멈춤';

  @override
  String get common_moreActions => '더 보기';

  @override
  String get recordings_noStoryteller => '이야기꾼 없음';

  @override
  String get when_now => '지금';

  @override
  String when_minutesAgo(int count) {
    return '$count분 전';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count시간 전';
  }

  @override
  String get when_today => '오늘';

  @override
  String get when_yesterday => '어제';

  @override
  String get sendState_needsYou => '확인 필요';

  @override
  String sendState_sendingPercent(int percent) {
    return '보내는 중 $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      '설명을 더 길게 작성해야 이 녹음을 업로드할 수 있습니다.';

  @override
  String get recording_uploadExhaustedMessage =>
      '여러 번 시도한 뒤 업로드가 중단되었습니다. 다시 시도할 수 있습니다.';

  @override
  String get recording_uploadStoppedNoNetwork => '인터넷이 없었습니다.';

  @override
  String get recording_uploadStoppedProjectRefused => '프로젝트에서 보내기를 허용하지 않았습니다.';

  @override
  String get recording_fileMissingMessage =>
      '이 녹음의 오디오 파일이 이 기기에 더 이상 없어 업로드할 수 없습니다.';

  @override
  String get recording_duplicateTitleTitle => '이미 사용 중인 이름';

  @override
  String recording_duplicateTitleMessage(String title) {
    return '이 프로젝트에 \"$title\" 이름의 오디오가 이미 있습니다. 다른 이름을 선택하세요.';
  }

  @override
  String get recordings_retryFailedUploads => '업로드 다시 시도';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개가 업로드 대기열로 돌아갔습니다',
      one: '녹음 1개가 업로드 대기열로 돌아갔습니다',
      zero: '다시 시도할 업로드가 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed => '업로드를 다시 대기열에 넣지 못했습니다';

  @override
  String get trim_title => '녹음 편집';

  @override
  String get trim_notFound => '녹음을 찾을 수 없습니다';

  @override
  String get trim_opening => '오디오를 여는 중';

  @override
  String get trim_openFailed => '이 녹음의 오디오를 열 수 없습니다.';

  @override
  String get trim_leaveQuestion => '저장하지 않고 나갈까요?';

  @override
  String get trim_leaveBody => '자른 내용이 사라집니다.';

  @override
  String get trim_leaveAction => '저장하지 않고 나가기';

  @override
  String get trim_saving => '저장 중';

  @override
  String get trim_savingCut => '자른 내용 저장 중';

  @override
  String get trim_audioUrlNotAvailable => '이 녹음의 오디오는 아직 사용할 수 없어요.';

  @override
  String get trim_localNotAvailable => '로컬 오디오 파일을 사용할 수 없습니다. 먼저 녹음을 다운로드하세요.';

  @override
  String get trim_atLeastOneSegment => '녹음의 한 부분은 남아야 해요.';

  @override
  String get trim_segments => '세그먼트';

  @override
  String get trim_restoreAll => '모두 복원';

  @override
  String get trim_instructions => '위의 파형을 탭하여 분할 지점을\n설정하고 이 녹음을 나누세요';

  @override
  String get trim_splitting => '나누는 중';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '세그먼트 $count개 저장',
      one: '세그먼트 1개 저장',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => '먼저 분할 지점을 추가하세요';

  @override
  String get trim_applyBoost => '볼륨 적용';

  @override
  String get trim_boostApplied => '볼륨이 적용되었습니다';

  @override
  String trim_savedSegments(int kept, int removed) {
    return '세그먼트 $kept개 저장, $removed개 제거';
  }

  @override
  String trim_splitInto(int count) {
    return '$count개 녹음으로 분할';
  }

  @override
  String get trim_saveChoiceBody => '\"새 녹음으로 저장\"만 원본 녹음을 유지합니다.';

  @override
  String get trim_keepSegmentsSeparate => '세그먼트를 따로 유지';

  @override
  String get trim_saveAsNewRecording => '새 녹음으로 저장';

  @override
  String get trim_removeStretch => '구간 삭제';

  @override
  String get trim_savedAsNewRecording => '새 녹음으로 저장됨';

  @override
  String get trim_cutSaved => '자른 내용 저장됨';

  @override
  String get trim_volumeAdjusted => '볼륨 조정됨';

  @override
  String get trim_saveCutTitle => '자른 내용 저장';

  @override
  String get trim_saveOver => '덮어쓰기';

  @override
  String get trim_saveOverMeta => '남은 부분만 남아요.';

  @override
  String get trim_saveAsNew => '새로 저장';

  @override
  String get trim_saveAsNewMeta => '원본은 그대로예요.';

  @override
  String get trim_stretchRemoved => '구간이 삭제됨';

  @override
  String get trim_saveConfirmTitle => '변경 사항을 저장하시겠습니까?';

  @override
  String get trim_copyFromPrevious => '이전에서 복사';

  @override
  String get trim_volume => '볼륨';

  @override
  String get trim_volumeQuieter => '작게';

  @override
  String get trim_volumeNormal => '보통';

  @override
  String get trim_volumeLouder => '크게';

  @override
  String get trim_cutTitle => '자르기';

  @override
  String get trim_listen => '듣기';

  @override
  String get trim_lookCloser => '가까이 보기';

  @override
  String get trim_lookCloserGroup => '파형을 가까이 보기';

  @override
  String trim_cutStart(String time) {
    return '시작 $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return '남는 길이 $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return '$total 중 $kept 남음';
  }

  @override
  String trim_cutEnd(String time) {
    return '끝 $time';
  }

  @override
  String get trim_cutEndsHint => '원판을 끌어 시작이나 끝을 잘라 내세요.';

  @override
  String get trim_cutStartDisc => '시작: 끌어서 시작을 잘라 내기';

  @override
  String get trim_cutEndDisc => '끝: 끌어서 끝을 잘라 내기';

  @override
  String get trim_takeOutStretch => '구간 잘라 내기';

  @override
  String get trim_divideIntoParts => '여러 부분으로 나누기';

  @override
  String trim_stretchStarts(String time) {
    return '시작 $time';
  }

  @override
  String trim_stretchLength(String time) {
    return '구간 길이 $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return '끝 $time';
  }

  @override
  String get trim_markStretchHint => '두 원판을 끌어 잘라 낼 구간을 표시하세요.';

  @override
  String get trim_takeOut => '구간 잘라 내기';

  @override
  String trim_takenOut(String start, String end) {
    return '$start부터 $end까지 잘라 냄';
  }

  @override
  String get trim_takeOutAnother => '다른 구간 잘라 내기';

  @override
  String get trim_stretchTakenHere => '여기서 구간을 잘라 냈습니다';

  @override
  String trim_divisionAt(String time) {
    return '$time에서 나눔';
  }

  @override
  String trim_partNumber(int n) {
    return '$n부분';
  }

  @override
  String trim_partNumberOut(int n) {
    return '$n부분 · 뺌';
  }

  @override
  String trim_divisionDrag(String time) {
    return '$time에서 나눔. 끌어서 옮기세요';
  }

  @override
  String get trim_divideTitle => '어디서 나눌까요?';

  @override
  String trim_divideHere(String time) {
    return '여기서 나누기 · $time';
  }

  @override
  String get trim_webWaveHint => '파형을 클릭하면 거기서부터 들립니다. 나눔선을 끌어 위치를 바꾸세요.';

  @override
  String trim_divideAtTime(String time) {
    return '$time에서 나누기';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '나눔 $divisions개',
      one: '나눔 1개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts부분',
      one: '1부분',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => '나눔 없음';

  @override
  String get trim_undoLastDivision => '마지막 나눔 취소';

  @override
  String get trim_partsTitle => '부분들';

  @override
  String get trim_partsBack => '나눔으로 돌아가기';

  @override
  String get trim_partsLead => '각 부분이 녹음 하나가 됩니다. 듣거나 바꾸려면 하나를 누르세요.';

  @override
  String get trim_partSameAsRecording => '녹음과 같음';

  @override
  String get trim_backToParts => '부분으로 돌아가기';

  @override
  String trim_sameAsPart(int n) {
    return '$n부분과 같음';
  }

  @override
  String get trim_applyToAllParts => '모든 부분에 적용';

  @override
  String get trim_partDone => '완료';

  @override
  String get trim_partTakenOut => '뺌: 녹음이 되지 않음';

  @override
  String get trim_partsHeading => '부분';

  @override
  String get trim_joinAll => '모두 다시 합치기';

  @override
  String get trim_partsHint => '다른 분류를 주려면 부분을 클릭하세요. 각 부분이 녹음 하나가 됩니다.';

  @override
  String trim_listenPart(int n) {
    return '$n부분 듣기';
  }

  @override
  String get trim_partTakeOut => '빼기';

  @override
  String trim_partTakeOutLabel(int n) {
    return '$n부분 빼기';
  }

  @override
  String get trim_partTakeOutThis => '이 부분 빼기';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n초',
      zero: '0초',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => '다른 분류';

  @override
  String get trim_partOtherClassificationHint => '장르, 하위 분류, 말투 고르기';

  @override
  String get trim_partOut => '뺌';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count부분 저장',
      one: '1부분 저장',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개로 나눌까요?',
      one: '녹음 1개로 나눌까요?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원래 녹음은 사라지고 $count부분이 각각 녹음으로 남습니다. 이 작업은 취소할 수 없습니다.',
      one: '원래 녹음은 사라지고 이 부분이 녹음으로 남습니다. 이 작업은 취소할 수 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원래 녹음은 사라지고 $count부분이 각각 녹음으로 남습니다.',
      one: '원래 녹음은 사라지고 이 부분이 녹음으로 남습니다.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: '뺀 부분들은 버려집니다.',
      one: '뺀 부분은 버려집니다.',
    );
    return '$_temp0 $_temp1 이 작업은 취소할 수 없습니다.';
  }

  @override
  String get trim_divide => '나누기';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개로 나눴습니다',
      one: '녹음 1개로 나눴습니다',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => '구간 시작';

  @override
  String get trim_stretchEndDisc => '구간 끝';

  @override
  String get trim_somethingMustRemain => '녹음의 일부는 남아 있어야 합니다.';

  @override
  String get trim_dividingDontClose => '나누는 중이에요. 탭을 닫지 마세요';

  @override
  String get trim_savingDontClose => '저장하는 중이에요. 탭을 닫지 마세요';

  @override
  String get trim_stillRunning => '아직 끝나지 않았어요. 준비되면 여기에 변경 사항이 나타나요.';

  @override
  String get trim_secondaryEqualsPrimary =>
      '이 녹음의 보조 분류가 주 분류와 같아요. 나누기 전에 고치세요.';

  @override
  String get common_fix => '고치기';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원래 녹음은 사라지고 $count부분이 녹음으로 남습니다. 이 작업은 취소할 수 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '원래 녹음은 사라지고 $count부분이 녹음으로 남습니다.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: '$parts부분은 버려집니다.',
    );
    return '$_temp0 $_temp1 이 작업은 취소할 수 없습니다.';
  }

  @override
  String get trim_saveVolumeQuestion => '볼륨을 저장할까요?';

  @override
  String get trim_saveVolumeBody => '녹음이 볼륨을 바꾼 새 녹음으로 바뀝니다. 이 작업은 취소할 수 없습니다.';

  @override
  String get trim_volumeSaved => '볼륨 저장됨';

  @override
  String get trim_notSaved => '저장하지 못했어요.';

  @override
  String get common_see => '보기';

  @override
  String trim_recordedOn(String date) {
    return '$date에 녹음';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => '오디오 가져오기';

  @override
  String get import_introTitle => '기기에서 오디오 가져오기';

  @override
  String get import_introNote => '정보는 나중에 채우면 됩니다.';

  @override
  String get import_chooseFiles => '파일 선택';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A 또는 OGG · 파일당 최대 2GB';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개 읽는 중…',
      one: '오디오 1개 읽는 중…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => '오디오를 읽는 중';

  @override
  String get import_selectGenre => '장르 선택';

  @override
  String get import_selectSubcategory => '하위 분류 선택';

  @override
  String get import_selectRegister => '사용역 선택';

  @override
  String get import_confirmImport => '가져오기 확인';

  @override
  String get import_analyzing => '오디오 파일 분석 중...';

  @override
  String get import_selectFile => '가져올 오디오 파일을 선택하세요';

  @override
  String get import_chooseFile => '파일 선택';

  @override
  String get import_accessFailed => '선택한 파일에 접근할 수 없습니다';

  @override
  String get import_unknownFile => '알 수 없는 파일';

  @override
  String get import_importAndSave => '가져오기 및 저장';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 파일',
      one: '1개 파일',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => '빈 파일';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개 가져옴',
      one: '오디오 1개 가져옴',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => '가져올 오디오 파일을 놓으세요';

  @override
  String get import_dropActive => '가져오려면 놓으세요';

  @override
  String get import_pickFailed => '파일을 열 수 없습니다.';

  @override
  String import_writeFailed(String name) {
    return '$name 파일이 추가되지 않았습니다.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개가 열리지 않았습니다: $names. MP3, WAV, M4A 또는 OGG를 사용하세요.',
      one: '파일 1개가 열리지 않았습니다: $names. MP3, WAV, M4A 또는 OGG를 사용하세요.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개가 열리지 않았습니다: $names. 일반 WAV 또는 M4A로 다시 저장하세요.',
      one: '$names 파일이 열리지 않았습니다. 일반 WAV 또는 M4A로 다시 저장하세요.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개가 2GB를 넘었습니다: $names.',
      one: '파일 1개가 2GB를 넘었습니다: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => '중단된 업로드 재개';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\"($size) 업로드가 끝나지 않았습니다. 중단된 지점부터 이어서 올립니다.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\"($size) 업로드가 끝나지 않았습니다. 계속하려면 같은 파일을 다시 선택하세요.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      '다른 파일입니다. 업로드하던 것과 똑같은 파일을 선택하세요.';

  @override
  String recording_sendStoppedAt(int percent) {
    return '$percent%에서 전송이 멈췄습니다';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. 계속하려면 같은 파일을 다시 선택하세요.';
  }

  @override
  String get recording_pickFileAgain => '파일 선택';

  @override
  String import_largeFileWarning(String size) {
    return '큰 파일($size). 업로드가 완료될 때까지 이 탭을 열어 두세요.';
  }

  @override
  String get import_dropTitle => '오디오를 여기로 끌어다 놓으세요';

  @override
  String get import_needsDescription => '보내기 전에 오디오마다 설명이 필요합니다.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '보낼 오디오 $count개',
      one: '보낼 오디오 1개',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return '목록에서 $name 빼기';
  }

  @override
  String get import_descriptionHint => '이 오디오가 무엇에 관한 것인지 20자 이상으로';

  @override
  String get import_genreField => '장르와 하위 분류';

  @override
  String get import_speechField => '말하기 방식';

  @override
  String get import_toldByField => '이야기한 사람';

  @override
  String get import_chooseLater => '나중에 선택';

  @override
  String get import_dropMore => '오디오를 더 끌어다 놓으세요';

  @override
  String import_audioCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개',
      one: '오디오 1개',
    );
    return '$_temp0';
  }

  @override
  String get import_sendSummary =>
      '오디오마다 설명이 필요합니다. 장르, 하위 분류, 말하기 방식, 이야기한 사람이 없으면 오디오는 올라가되 다 채울 때까지 «빠진 정보»에 남습니다. «보내기»를 누르면 오디오가 바로 올라갑니다.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개 보내기',
      one: '오디오 1개 보내기',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt => '이 오디오가 무엇에 관한 것인지 20자 이상 적어 주세요.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개에 설명이 없습니다.',
      one: '오디오 1개에 설명이 없습니다.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => '완료';

  @override
  String get import_withoutGenre => '장르가 없으면 오디오는 «미분류»로 들어갑니다.';

  @override
  String get import_sameForAll => '모두 같은 장르와 이야기한 사람';

  @override
  String get sendState_queued => '대기 중';

  @override
  String get import_keepTabOpen => '보내는 동안 탭을 닫지 마세요.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오디오 $count개 보냄',
      one: '오디오 1개 보냄',
    );
    return '$_temp0';
  }

  @override
  String get import_view => '보기';

  @override
  String get sendState_notSent => '보내지 못함';

  @override
  String import_notSentName(String name) {
    return '$name 파일을 보내지 못했습니다.';
  }

  @override
  String get moveCategory_title => '분류 이동';

  @override
  String get moveCategory_genre => '장르';

  @override
  String get moveCategory_subcategory => '하위 분류';

  @override
  String get moveCategory_selectSubcategory => '하위 분류 선택';

  @override
  String get cleaning_needsCleaning => '클리닝 필요';

  @override
  String get cleaning_cleaning => '클리닝 중...';

  @override
  String get cleaning_cleaned => '클리닝 완료';

  @override
  String get cleaning_cleanFailed => '클리닝 실패';

  @override
  String get sync_uploading => '업로드 중...';

  @override
  String sync_pending(int count) {
    return '$count개 대기 중';
  }

  @override
  String get sync_waitingForWifi =>
      '업로드가 Wi-Fi를 기다리고 있습니다. 모바일 데이터로 보내려면 \"Wi-Fi에서만 업로드\"를 끄세요.';

  @override
  String get profile_photoUpdated => '프로필 사진이 업데이트되었습니다';

  @override
  String get profile_editName => '표시 이름 편집';

  @override
  String get profile_nameHint => '이름';

  @override
  String get profile_nameUpdated => '이름이 업데이트되었습니다';

  @override
  String get profile_uploadingPhoto => '사진 보내는 중';

  @override
  String get profile_photoFailed => '사진을 바꾸지 못했어요. 다시 시도해 주세요.';

  @override
  String profile_version(String version) {
    return '버전 $version';
  }

  @override
  String get profile_administration => '관리';

  @override
  String get profile_adminDashboard => '관리자 대시보드';

  @override
  String get profile_adminSubtitle => '프로젝트 및 클리닝';

  @override
  String get profile_account => '계정';

  @override
  String get profile_logOut => '로그아웃';

  @override
  String get profile_deleteAccount => '계정 삭제';

  @override
  String get profile_deleteAccountTitle => '계정을 삭제할까요?';

  @override
  String get profile_deleteAccountFailed => '계정을 삭제하지 못했어요. 다시 시도하세요.';

  @override
  String get profile_deleteAccountWarning =>
      '이 작업은 영구적이며 취소할 수 없습니다. 계정은 삭제되지만 업로드된 녹음은 언어 프로젝트를 위해 보존됩니다.';

  @override
  String profile_typeDelete(String word) {
    return '확인하려면 $word를 입력하세요';
  }

  @override
  String get profile_clearCacheTitle => '공간을 확보할까요?';

  @override
  String get profile_clearCacheMessage =>
      '이미 보낸 녹음을 기기에서 삭제합니다. 아직 보내지 않은 녹음은 여기에 남습니다.';

  @override
  String get profile_cacheCleared => '공간을 확보했습니다';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '공간을 확보했습니다. 아직 보내지 않아 녹음 $count개는 남았습니다.',
      one: '공간을 확보했습니다. 아직 보내지 않아 녹음 1개는 남았습니다.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '아직 보내지 않아 녹음 $count개는 남았습니다.',
      one: '아직 보내지 않아 녹음 1개는 남았습니다.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개를 삭제하지 못했습니다. 그 공간은 확보되지 않았습니다.',
      one: '녹음 1개를 삭제하지 못했습니다. 그 공간은 확보되지 않았습니다.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return '\"$name\"에 성공적으로 참여했습니다';
  }

  @override
  String get profile_inviteDeclined => '초대가 거절되었습니다';

  @override
  String get profile_language => '언어';

  @override
  String profile_lastSync(String time) {
    return '마지막 동기화: $time';
  }

  @override
  String get profile_send => '보내기';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 보내기 대기 중',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개 보내는 중',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => '모두 보냄';

  @override
  String get profile_syncNow => '지금 동기화';

  @override
  String get profile_wifiOnly => 'Wi-Fi에서만 업로드';

  @override
  String get profile_autoRemove => '보낸 녹음은 기기에서 삭제';

  @override
  String get profile_clearCache => '지금 공간 확보';

  @override
  String get profile_device => '기기';

  @override
  String get profile_deviceSpace => '기기 저장 공간';

  @override
  String profile_freeSpace(String size) {
    return '$size 남음';
  }

  @override
  String profile_recordingsUse(String size) {
    return '녹음이 $size를 사용 중';
  }

  @override
  String get profile_freeSpaceUnknown => '남은 공간';

  @override
  String get profile_cannotMeasure => '지금은 측정할 수 없습니다';

  @override
  String get profile_freeUp => '확보';

  @override
  String get profile_decline => '거절';

  @override
  String get profile_accept => '수락';

  @override
  String get admin_title => '관리';

  @override
  String get admin_overview => '개요';

  @override
  String get admin_projects => '프로젝트';

  @override
  String get admin_cleaning => '클리닝';

  @override
  String get admin_accessRequired => '플랫폼 관리자만 이용할 수 있습니다.';

  @override
  String get admin_offline => '인터넷이 없습니다. 연결되면 숫자가 다시 나타납니다.';

  @override
  String get admin_statsNotLoaded => '숫자를 불러오지 못했습니다. 아래로 당겨 다시 시도하세요.';

  @override
  String get admin_projectsNotLoaded => '프로젝트를 불러오지 못했습니다. 아래로 당겨 다시 시도하세요.';

  @override
  String get admin_cleaningNotLoaded => '클리닝 대기열을 불러오지 못했습니다. 아래로 당겨 다시 시도하세요.';

  @override
  String get admin_statsNotLoadedWeb => '숫자를 불러오지 못했습니다.';

  @override
  String get admin_projectsNotLoadedWeb => '프로젝트를 불러오지 못했습니다.';

  @override
  String get admin_cleaningNotLoadedWeb => '클리닝 대기열을 불러오지 못했습니다.';

  @override
  String get admin_totalProjects => '프로젝트';

  @override
  String get admin_languages => '언어';

  @override
  String get admin_recordings => '녹음';

  @override
  String get admin_totalHours => '총 녹음 시간';

  @override
  String get admin_activeUsers => '활동 중인 사람';

  @override
  String get admin_projectName => '이름';

  @override
  String get admin_projectColumn => '프로젝트';

  @override
  String get admin_projectLanguage => '언어';

  @override
  String get admin_projectMembers => '구성원';

  @override
  String get admin_projectRecordings => '녹음';

  @override
  String get admin_projectDuration => '기간';

  @override
  String get admin_projectCreated => '생성일';

  @override
  String get admin_noProjects => '아직 프로젝트가 없습니다.';

  @override
  String get admin_unknownLanguage => '알 수 없는 언어';

  @override
  String get admin_allProjects => '모든 프로젝트';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '프로젝트 $count개',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '구성원 $count명',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => '녹음 없음';

  @override
  String get admin_descriptionOptional => '설명 (선택 사항)';

  @override
  String admin_cleanSelected(int count) {
    return '선택 항목 클리닝 ($count)';
  }

  @override
  String get admin_refreshCleaning => '클리닝 대기열 새로고침';

  @override
  String get admin_noCleaningRecordings => '클리닝이 필요한 녹음이 없습니다';

  @override
  String get admin_cleanOnComputer =>
      '오디오를 클리닝하려면 컴퓨터에서 여세요. 여기에서는 대기열을 볼 수 있습니다.';

  @override
  String get admin_inQueue => '대기 중';

  @override
  String get admin_cleaningTitle => '제목';

  @override
  String get admin_cleaningDuration => '길이';

  @override
  String get admin_cleaningSize => '크기';

  @override
  String get admin_cleaningFormat => '형식';

  @override
  String get admin_cleaningRecorded => '녹음일';

  @override
  String get admin_clean => '클리닝';

  @override
  String get admin_markAll => '모두 선택';

  @override
  String admin_markRecording(String title) {
    return '$title 선택';
  }

  @override
  String admin_cleanRecording(String title) {
    return '$title 클리닝';
  }

  @override
  String admin_inQueueCount(int count) {
    return '대기열 $count개';
  }

  @override
  String admin_markedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get admin_cleaningTriggered => '클리닝이 시작되었습니다';

  @override
  String get admin_cleaningFailed => '클리닝 시작에 실패했습니다';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: '나머지는 시작되지 않았습니다.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return '$total개 녹음 중 $success개 클리닝이 시작되었습니다';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date $time';
  }

  @override
  String get genre_narrative => '서사';

  @override
  String get genre_narrativeDesc => '구전 전통의 이야기, 기록 및 서사적 형태';

  @override
  String get genre_poeticSong => '시 / 노래';

  @override
  String get genre_poeticSongDesc => '찬송, 애가, 지혜 시를 포함한 음악적, 시적 구전 전통';

  @override
  String get genre_instructional => '교훈적 / 규범적';

  @override
  String get genre_instructionalDesc => '법률, 의식, 절차 및 교훈적 형태';

  @override
  String get genre_oralDiscourse => '구술 담화';

  @override
  String get genre_oralDiscourseDesc => '연설, 가르침, 기도 및 담론적 구술 형태';

  @override
  String get genre_narrativeShort => '서사';

  @override
  String get genre_poeticSongShort => '시';

  @override
  String get genre_instructionalShort => '지침';

  @override
  String get genre_oralDiscourseShort => '담화';

  @override
  String get sub_historicalNarrative => '역사 서사';

  @override
  String get sub_personalAccount => '개인 기록 / 간증';

  @override
  String get sub_parable => '비유 / 교훈적 이야기';

  @override
  String get sub_originStory => '기원 / 창조 이야기';

  @override
  String get sub_legend => '전설 / 영웅 이야기';

  @override
  String get sub_visionNarrative => '환상 또는 꿈 서사';

  @override
  String get sub_genealogy => '족보';

  @override
  String get sub_eventReport => '최근 사건 보고';

  @override
  String get sub_hymn => '찬송 / 예배 노래';

  @override
  String get sub_lament => '애가';

  @override
  String get sub_funeralDirge => '장례 만가';

  @override
  String get sub_victorySong => '승리 / 축하 노래';

  @override
  String get sub_loveSong => '사랑 노래';

  @override
  String get sub_tauntSong => '조롱 / 풍자 노래';

  @override
  String get sub_blessing => '축복';

  @override
  String get sub_curse => '저주';

  @override
  String get sub_wisdomPoem => '지혜 시 / 잠언';

  @override
  String get sub_didacticPoetry => '교훈시';

  @override
  String get sub_legalCode => '법률 / 법전';

  @override
  String get sub_ritual => '의식 / 전례';

  @override
  String get sub_procedure => '절차 / 지침';

  @override
  String get sub_listInventory => '목록 / 명부';

  @override
  String get sub_propheticOracle => '예언적 신탁 / 연설';

  @override
  String get sub_exhortation => '권면 / 설교';

  @override
  String get sub_wisdomTeaching => '지혜 가르침';

  @override
  String get sub_prayer => '기도';

  @override
  String get sub_dialogue => '대화';

  @override
  String get sub_epistle => '서신 / 편지';

  @override
  String get sub_apocalypticDiscourse => '묵시적 담화';

  @override
  String get sub_ceremonialSpeech => '의식 연설';

  @override
  String get sub_communityMemory => '공동체 기억';

  @override
  String get sub_historicalNarrativeDesc => '역사 속 사건, 전쟁, 주요 순간에 대한 기록';

  @override
  String get sub_personalAccountDesc => '개인적 경험과 신앙에 대한 1인칭 이야기';

  @override
  String get sub_parableDesc => '도덕적 또는 영적 교훈을 가르치는 상징적 이야기';

  @override
  String get sub_originStoryDesc => '사물의 기원에 대한 이야기';

  @override
  String get sub_legendDesc => '뛰어난 인물과 그들의 위대한 업적에 대한 이야기';

  @override
  String get sub_visionNarrativeDesc => '신성한 환상과 예언적 꿈에 대한 기록';

  @override
  String get sub_genealogyDesc => '가계와 조상의 혈통 기록';

  @override
  String get sub_eventReportDesc => '공동체의 최근 사건에 대한 보고';

  @override
  String get sub_hymnDesc => '하나님께 드리는 찬양과 예배의 노래';

  @override
  String get sub_lamentDesc => '슬픔, 비탄, 애도의 표현';

  @override
  String get sub_funeralDirgeDesc => '애도와 장례 의식에서 부르는 노래';

  @override
  String get sub_victorySongDesc => '승리와 기쁜 사건을 축하하는 노래';

  @override
  String get sub_loveSongDesc => '사랑과 헌신을 표현하는 노래';

  @override
  String get sub_tauntSongDesc => '적이나 불신자를 겨냥한 조롱의 노래';

  @override
  String get sub_blessingDesc => '신의 은총과 보호를 구하는 말씀';

  @override
  String get sub_curseDesc => '심판이나 신적 결과의 선언';

  @override
  String get sub_wisdomPoemDesc => '실용적 지혜를 전하는 격언과 시';

  @override
  String get sub_didacticPoetryDesc => '가르침과 교훈을 위해 지어진 시적 작품';

  @override
  String get sub_legalCodeDesc => '규칙, 법령, 언약 규정';

  @override
  String get sub_ritualDesc => '예배와 신성한 의식의 규정된 형식';

  @override
  String get sub_procedureDesc => '단계별 지시와 실용적 지침';

  @override
  String get sub_listInventoryDesc => '목록, 인구조사, 정리된 기록';

  @override
  String get sub_propheticOracleDesc => '하나님을 대신하여 전하는 메시지';

  @override
  String get sub_exhortationDesc => '도덕적·영적 행동을 촉구하는 연설';

  @override
  String get sub_wisdomTeachingDesc => '지혜롭고 의롭게 사는 법에 대한 가르침';

  @override
  String get sub_prayerDesc => '예배나 간구로 하나님께 드리는 말씀';

  @override
  String get sub_dialogueDesc => '사람들 간의 대화와 소통';

  @override
  String get sub_epistleDesc => '공동체나 개인에게 보낸 서면 메시지';

  @override
  String get sub_apocalypticDiscourseDesc => '종말과 하나님의 계획에 대한 계시';

  @override
  String get sub_ceremonialSpeechDesc => '공식적이거나 신성한 행사를 위한 격식 연설';

  @override
  String get sub_communityMemoryDesc => '집단 정체성을 보존하는 공유된 기억';

  @override
  String get register_intimate => '친밀한';

  @override
  String get register_casual => '비격식적 / 일상적';

  @override
  String get register_consultative => '상담적';

  @override
  String get register_formal => '격식적 / 공식적';

  @override
  String get register_ceremonial => '의례적';

  @override
  String get register_elderAuthority => '어른 / 권위적';

  @override
  String get register_religiousWorship => '종교적 / 예배';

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
  String get locale_selectLanguage => '언어';

  @override
  String get filter_all => '전체';

  @override
  String get filter_pending => '대기 중';

  @override
  String get filter_uploaded => '업로드됨';

  @override
  String get filter_needsCleaning => '클리닝 필요';

  @override
  String get filter_unclassified => '미분류';

  @override
  String get filter_missingDescription => '설명 없음';

  @override
  String get detail_duration => '길이';

  @override
  String get detail_size => '크기';

  @override
  String get detail_cleaning => '클리닝';

  @override
  String get detail_retry => '재시도';

  @override
  String get detail_notFlagged => '미표시';

  @override
  String get action_flagClean => '클리닝 표시';

  @override
  String get action_clearFlag => '표시 해제';

  @override
  String get projectPage_recordings => '녹음';

  @override
  String get projectPage_hoursRecorded => '녹음된 시간';

  @override
  String get projectPage_incomplete => '기록 없음';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '기록이 불완전한 녹음 $count개',
      one: '기록이 불완전한 녹음 1개',
    );
    return '$_temp0';
  }

  @override
  String get project_active => '활성';

  @override
  String get recording_paused => '일시정지됨';

  @override
  String get recording_menuKeepsRecording =>
      '녹음하는 동안 메뉴를 사용할 수 있습니다. 녹음은 계속됩니다.';

  @override
  String get recording_recording => '녹음 중';

  @override
  String get recording_tapToRecord => '탭하여 녹음';

  @override
  String get recording_sensitivity => '감도';

  @override
  String get recording_sensitivityLow => '낮음';

  @override
  String get recording_sensitivityMed => '중간';

  @override
  String get recording_sensitivityHigh => '높음';

  @override
  String get recording_stopRecording => '녹음 중지';

  @override
  String get recording_stop => '중지하고 저장';

  @override
  String get recording_resume => '계속';

  @override
  String get recording_resumeSpoken => '녹음 계속';

  @override
  String get recording_minimize => '최소화';

  @override
  String get recording_minimizeSpoken => '최소화. 앱을 사용하는 동안 녹음이 계속됩니다';

  @override
  String get recording_pause => '일시정지';

  @override
  String get quickRecord_subtitle => '나중에 분류';

  @override
  String get quickRecord_classifyLater => '나중에 분류';

  @override
  String get classify_title => '녹음 분류';

  @override
  String get classify_action => '분류';

  @override
  String get classify_success => '녹음이 분류되었습니다';

  @override
  String get classify_register => '사용역';

  @override
  String get classify_selectRegister => '사용역 선택';

  @override
  String get classify_predominantHeader => '주요 분류';

  @override
  String get classify_addAlternativeTitle => '모호한가요? 대체 분류 추가';

  @override
  String get classify_secondaryNote => '장르별 시간 합계에는 주요 분류만 포함됩니다.';

  @override
  String get classify_secondaryGenre => '보조 장르';

  @override
  String get classify_secondarySubcategory => '보조 하위 카테고리';

  @override
  String get classify_secondaryRegister => '보조 사용역';

  @override
  String get classify_clearAlternative => '대체 지우기';

  @override
  String get recording_removeSecondary => '대체 분류 제거';

  @override
  String get recording_secondaryRemoved => '대체 분류가 제거되었습니다';

  @override
  String get recording_secondaryCollisionBanner =>
      '이 녹음의 기본 및 보조 분류가 동일합니다. 동기화하려면 보조를 지우거나 기본을 변경하세요.';

  @override
  String get recording_clearSecondary => '보조 지우기';

  @override
  String get recording_unclassified => '미분류';

  @override
  String get recording_unclassifiedDesc => '분류 대기 중인 녹음';

  @override
  String get recording_unclassifiedSubcategoryDesc => '아직 분류를 기다리는 녹음을 담고 있습니다';

  @override
  String get recording_selectMicrophone => '마이크';

  @override
  String get recording_builtInMicrophone => '기기 기본값';

  @override
  String get recording_micPermissionNeeded => '목록을 보려면 마이크를 허용하세요.';

  @override
  String get recording_micPermissionButton => '허용';

  @override
  String get recording_micPermissionDenied => '마이크가 기기 설정에서 차단되어 있습니다.';

  @override
  String get recording_noDevicesFound => '마이크를 찾을 수 없습니다. 기기 기본값을 사용합니다.';

  @override
  String get recording_storageLowWarnTitle => '공간이 부족합니다';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return '약 $minutes분 분량의 녹음이 가능합니다.';
  }

  @override
  String get recording_storageRefuseTitle => '녹음할 공간이 없습니다';

  @override
  String get recording_storageRefuseBody => '이미 보낸 항목을 기기에서 삭제하세요.';

  @override
  String get recording_storageNotNow => '나중에';

  @override
  String get recording_storageFree => '공간 확보';

  @override
  String get recording_storageRecord => '녹음';

  @override
  String get recording_micBlockedTitle => '마이크가 차단되어 있어요';

  @override
  String get recording_micBlockedBody => '녹음하려면 기기 설정에서 마이크를 허용해 주세요.';

  @override
  String get recording_micBlockedOpenSettings => '설정 열기';

  @override
  String get recording_storageBandTitle => '공간이 부족합니다.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '약 $minutes분 가능합니다.',
      zero: '1분 미만 가능합니다.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      '저장 공간이 부족하여 녹음이 중지되었습니다. 진행 상황이 저장되었습니다.';

  @override
  String recording_savedAt(String time) {
    return '$time에 저장됨';
  }

  @override
  String get recording_continuedInBackground => '녹음이 백그라운드에서 계속되었습니다.';

  @override
  String get recording_cancel => '취소';

  @override
  String get recording_recoverTitle => '중단된 녹음을 복구하시겠습니까?';

  @override
  String recording_recoverBody(int minutes) {
    return '이전 세션에서 약 $minutes분의 오디오를 발견했습니다.';
  }

  @override
  String get recording_recoverButton => '복구';

  @override
  String get recording_recoverDiscard => '버리기';

  @override
  String get recording_recoverFailedLastSegment =>
      '끝부분의 일부 오디오를 읽을 수 없어 건너뛰었습니다.';

  @override
  String get recording_finishFirst => '녹음 중입니다. 먼저 끝내세요.';

  @override
  String get recording_inProgressNotificationTitle => '녹음 중';

  @override
  String get recording_inProgressNotificationBody => '탭하여 앱으로 돌아가기';

  @override
  String get recording_finalizing => '녹음 마무리 중…';

  @override
  String get recording_combiningSegments => '구간 결합 중…';

  @override
  String get recording_compressingAudio => '오디오 압축 중…';

  @override
  String get recording_finalizationDegradedHint => '오디오 품질이 저하될 수 있습니다.';

  @override
  String get recording_notSavedTitle => '저장하지 못했어요';

  @override
  String get recording_notSavedKept => '오디오는 «저장할 녹음»에 남아 있어요. 거기에서 저장할 수 있어요.';

  @override
  String get recording_seeKept => '저장할 녹음 보기';

  @override
  String get recording_nothingKept => '저장된 오디오가 없어요.';

  @override
  String get recording_recordAnew => '다시 녹음';

  @override
  String get recording_micRefusedWeb => '브라우저에서 마이크 사용을 허용하지 않았습니다.';

  @override
  String get recording_micRefusedWebHint => '주소 옆의 자물쇠에서 마이크를 허용하세요.';

  @override
  String get recording_browserCannotKeepTitle => '이 브라우저는 녹음을 저장할 수 없습니다';

  @override
  String get recording_browserCannotKeepBody =>
      '시크릿 창에서 나가거나, 기기의 저장 공간을 비우거나, 다른 브라우저를 사용하세요.';

  @override
  String get recording_finalizationFailedBody =>
      '오디오 복구를 시도했지만 사용 가능한 구간이 없었습니다.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      '이 녹음의 처리를 끝내지 못했습니다. 저장되지 않은 녹음에 보관되어 있습니다.';

  @override
  String get recording_finalizationErrorBack => '뒤로';

  @override
  String get recording_discardAndReturn => '버리고 돌아가기';

  @override
  String get recording_savingRecording => '저장 중';

  @override
  String get recording_processingYourAudio => '오디오 처리 중';

  @override
  String get recording_dontCloseSaveNext => '앱을 닫지 마세요. 곧 기록지가 열려요.';

  @override
  String get recording_stageShortFinalizing => '마무리 중';

  @override
  String get recording_stageShortCombining => '결합 중';

  @override
  String get recording_stageShortCompressing => '압축 중';

  @override
  String get recording_savedQualityReduced => '저장했어요. 음질이 떨어졌을 수 있어요.';

  @override
  String get recording_savingPleaseWait => '녹음을 저장하는 중이에요. 잠시만 기다려 주세요.';

  @override
  String get profile_defaultMicrophone => '마이크';

  @override
  String get profile_systemDefault => '기기 기본값';

  @override
  String get profile_browserDefault => '브라우저 기본값';

  @override
  String get error_network => '서버에 연결할 수 없습니다. 인터넷 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get error_secureConnection => '보안 연결을 설정할 수 없습니다. 나중에 다시 시도해 주세요.';

  @override
  String get error_timeout => '요청 시간이 초과되었습니다. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get error_invalidCredentials => '이메일 또는 비밀번호가 올바르지 않습니다. 다시 시도해 주세요.';

  @override
  String get error_userNotFound => '해당 이메일 주소로 등록된 계정이 없습니다.';

  @override
  String get error_accountExists => '이 이메일로 등록된 계정이 이미 존재합니다.';

  @override
  String get error_emailRequired => '이메일 주소를 입력해 주세요.';

  @override
  String get error_passwordRequired => '비밀번호를 입력해 주세요.';

  @override
  String get error_sessionExpired => '세션이 만료되었습니다. 다시 로그인해 주세요.';

  @override
  String get error_profileLoadFailed => '프로필을 불러올 수 없습니다. 다시 시도해 주세요.';

  @override
  String get error_profileUpdateFailed => '프로필을 업데이트할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get error_imageUploadFailed => '이미지를 업로드할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get error_notAuthenticated => '로그인되지 않았습니다. 로그인 후 다시 시도해 주세요.';

  @override
  String get error_noPermission => '이 작업을 수행할 권한이 없습니다.';

  @override
  String get error_generic => '문제가 발생했습니다. 나중에 다시 시도해 주세요.';

  @override
  String get common_close => '닫기';

  @override
  String get storyteller_title => '화자';

  @override
  String get storyteller_singular => '화자';

  @override
  String get storyteller_addNew => '화자 추가';

  @override
  String get storyteller_createTitle => '새 화자';

  @override
  String get storyteller_editTitle => '화자 편집';

  @override
  String get storyteller_speakerName => '이름';

  @override
  String get storyteller_sex => '성별';

  @override
  String get storyteller_sexMale => '남성';

  @override
  String get storyteller_sexFemale => '여성';

  @override
  String get storyteller_age => '나이 (선택)';

  @override
  String get storyteller_location => '장소 (선택)';

  @override
  String get storyteller_dialect => '방언 (선택)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      '이 사람이 서명한 동의서 또는 말로 하고 녹음한 동의를 통해 녹음에 동의했음을 확인합니다.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      '녹음하기 전에 당사자의 동의를 구하세요. 서명한 동의서나, 소리 내어 말하고 녹음한 동의가 필요합니다. 그 기록은 프로젝트를 맡은 사람에게 보관하세요.';

  @override
  String get storyteller_createRequiresConnection => '화자를 생성하려면 인터넷 연결이 필요합니다.';

  @override
  String get storyteller_deleteTitle => '화자를 삭제하시겠습니까?';

  @override
  String storyteller_deleteMessage(String name) {
    return '$name의 녹음은 화자 없이 남습니다.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return '$name의 녹음';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개',
      one: '녹음 1개',
      zero: '아직 녹음이 없습니다',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => '화자 삭제';

  @override
  String get storyteller_deleted => '화자를 삭제했습니다';

  @override
  String get storyteller_deleteFailed => '삭제하지 못했습니다. 다시 시도해 주세요.';

  @override
  String get storyteller_selectHint => '화자를 선택하세요';

  @override
  String get storyteller_required => '화자가 필요합니다';

  @override
  String get storyteller_searchPlaceholder => '화자 검색';

  @override
  String get storyteller_empty => '아직 화자가 없습니다';

  @override
  String get storyteller_emptyDescription => '프로젝트에 화자를 생성하여 녹음에 할당하세요.';

  @override
  String get storyteller_offlineNoCache => '인터넷이 없습니다. 연결하면 화자가 나타납니다.';

  @override
  String get storyteller_searchByNameOrPlace => '이름이나 장소로 검색';

  @override
  String get storyteller_recent => '최근';

  @override
  String get storyteller_all => '모두';

  @override
  String get storyteller_newOne => '새 화자';

  @override
  String get storyteller_ageValidator => '1에서 120 사이의 나이를 입력하세요.';

  @override
  String get storyteller_howToRecordConsent => '동의를 기록하는 방법';

  @override
  String get storyteller_gotIt => '확인';

  @override
  String get storyteller_dialectHint => '예: 파라나의 카잉강어';

  @override
  String get storyteller_nameHint => '예: Dona Iraci';

  @override
  String get storyteller_ageHint => '예: 72';

  @override
  String get storyteller_locationHint => '예: Rio das Cobras';

  @override
  String get storyteller_saved => '화자를 저장했습니다';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age살';
  }

  @override
  String get filters_sheetTitle => '필터';

  @override
  String filters_removeFilter(String name) {
    return '$name 필터 제거';
  }

  @override
  String get filters_sectionStatus => '이 기기의 상태';

  @override
  String get filters_sectionStatusHint => '화면에 이미 있는 녹음을 걸러 냅니다. 오프라인에서도 됩니다.';

  @override
  String get filters_sectionGenre => '장르';

  @override
  String get filters_sectionStoryteller => '화자';

  @override
  String get filters_sectionUser => '녹음자';

  @override
  String get filters_sectionPendency => '서버가 알려주는 미완성 항목';

  @override
  String get filters_sectionPendencyHint =>
      '어떤 녹음에 아직 정보가 빠져 있는지 서버에 물어봅니다. 연결이 필요합니다.';

  @override
  String get filter_apply => '적용';

  @override
  String get filter_reset => '재설정';

  @override
  String get filter_clearAll => '모두 지우기';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '필터 $countString개',
      one: '필터 1개',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => '모든 사용자';

  @override
  String get filter_userSearchHint => '이름 또는 이메일로 검색';

  @override
  String filter_userYou(String email) {
    return '나 · $email';
  }

  @override
  String get filter_storytellerAll => '모든 화자';

  @override
  String get filter_genreAll => '모든 장르';

  @override
  String get filter_pendencyAll => '모든 항목';

  @override
  String filters_subcategoryOf(String genre) {
    return '$genre 하위 분류';
  }

  @override
  String get filters_anySubcategory => '전체';

  @override
  String get filters_otherStoryteller => '다른 화자';

  @override
  String get filters_anyStoryteller => '누구나';

  @override
  String get filters_searchOtherStoryteller => '다른 화자 찾기';

  @override
  String get filters_anyone => '누구나';

  @override
  String get filters_onlyNeedsCleaning => '정리 표시된 것만';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개 보기',
      one: '녹음 1개 보기',
      zero: '녹음 $count개 보기',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => '녹음 보기';

  @override
  String get detail_recordedBy => '녹음자';

  @override
  String get detail_storyteller => '화자';

  @override
  String get recording_unknownUser => '알 수 없는 사용자';

  @override
  String get common_ok => '확인';

  @override
  String get invite_title => '멤버 초대';

  @override
  String get invite_roleMember => '멤버';

  @override
  String get invite_roleManager => '관리자';

  @override
  String get invite_sendInvite => '초대 보내기';

  @override
  String get invite_nameOrEmail => '이름 또는 이메일';

  @override
  String get invite_atLeastTwo => '2글자 이상 입력하세요.';

  @override
  String get invite_nobodyFound => '그 이름으로 앱에 계정이 있는 사람이 없습니다.';

  @override
  String get invite_who => '누구';

  @override
  String get invite_change => '변경';

  @override
  String get invite_joinsAs => '참여 역할';

  @override
  String get invite_managerCan => '관리자는 초대하고, 팀에서 내보내고, 프로젝트를 수정할 수도 있습니다.';

  @override
  String get invite_failed => '초대하지 못했습니다. 다시 시도하세요.';

  @override
  String get invite_onlyAccounts => '앱에 이미 계정이 있는 사람만 표시됩니다. 2글자 이상 입력하세요.';

  @override
  String get recording_recoveryInProgress => '복구 중…';

  @override
  String get recording_recoveryFailed => '복구 실패';

  @override
  String get recording_recoverySessionNotFound => '세션을 찾을 수 없음';

  @override
  String get recording_recoveryNoAudio => '복구할 오디오가 없음';

  @override
  String get recording_recoveryConcatFailed => '결합 실패';

  @override
  String get a11y_startRecording => '녹음 시작';

  @override
  String get a11y_createProject => '프로젝트 만들기';

  @override
  String get a11y_playAudio => '오디오 재생';

  @override
  String get a11y_pauseAudio => '오디오 일시정지';

  @override
  String get a11y_minimapScrubber => '오디오 개요. 탭하거나 드래그하여 원하는 위치로 이동합니다.';

  @override
  String a11y_tabLabel(String label) {
    return '$label 탭';
  }

  @override
  String get profile_adminBadge => '플랫폼 관리자';

  @override
  String get profile_setYourName => '이름 설정';

  @override
  String get profile_changePhoto => '사진 바꾸기';

  @override
  String get profile_edit => '편집';

  @override
  String get profile_inviteAcceptFailed => '초대 수락 실패';

  @override
  String get profile_inviteDeclineFailed => '초대 거절 실패';

  @override
  String get profile_typeDeleteWord => '삭제';

  @override
  String trim_splitError(String error) {
    return '분할 오류: $error';
  }

  @override
  String get error_serverFailure => '서버가 요청을 완료할 수 없습니다. 다시 시도해 주세요.';

  @override
  String get error_importNoBytes => '이 파일은 비어 있어 가져올 수 없습니다.';

  @override
  String get error_ffmpegProcessingFailed => '오디오 처리 실패.';

  @override
  String get error_downloadFailed => '다운로드 실패.';

  @override
  String get projectSettings_noInternet => '인터넷 없음';

  @override
  String get projectSettings_noInternetDescription =>
      '인터넷이 다시 연결되면 프로젝트가 열립니다.';

  @override
  String get recording_noAudioAvailable => '사용 가능한 오디오가 없습니다';

  @override
  String get recording_noPendingUploads => '대기 중인 업로드가 없습니다';

  @override
  String get recording_uploadQueue => '업로드 대기열';

  @override
  String get recording_previewSelection => '선택 미리 듣기';

  @override
  String get recording_stopPreview => '미리 듣기 중지';

  @override
  String get recording_audioLoadFailed => '오디오 로드 실패';

  @override
  String get status_offlineNotice => '인터넷이 없습니다. 연결되면 전송이 이어집니다.';

  @override
  String get status_noProject => '할당된 프로젝트 없음.';

  @override
  String get status_noProjectSubtitle =>
      '아직 어떤 프로젝트에도 추가되지 않았습니다. 관리자에게 문의하고 할당을 기다려주세요.';

  @override
  String get a11y_recordingInProgress => '녹음 중, 일시정지하려면 탭하세요';

  @override
  String get a11y_recordingPaused => '녹음 일시정지됨, 다시 시작하려면 탭하세요';

  @override
  String get recording_audioFileNotFound => '오디오 파일을 찾을 수 없음';

  @override
  String trim_segmentRemoved(int index) {
    return '세그먼트 $index — 제거됨';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return '$total개 중 세그먼트 $index';
  }

  @override
  String get recovery_interruptedTitle => '중단된 녹음';

  @override
  String recovery_startedAt(String time) {
    return '$time에 시작';
  }

  @override
  String get recovery_resume => '계속';

  @override
  String get recovery_save => '저장';

  @override
  String get recovery_discard => '삭제';

  @override
  String get recovery_confirmDiscardTitle => '녹음을 삭제하시겠습니까?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration 분량의 오디오가 영구히 삭제됩니다.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '중단된 녹음 $count개 — 눌러서 계속하기',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '저장되지 않은 녹음 $count개',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return '최근 · $duration · $time';
  }

  @override
  String get recovery_review => '검토';

  @override
  String get recovery_unsavedTitle => '저장되지 않은 녹음';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '검토할 녹음 $count개',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => '모두 삭제';

  @override
  String get recovery_discardAllTitle => '모든 녹음을 삭제하시겠습니까?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개가 영구히 삭제됩니다.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => '신규';

  @override
  String get recovery_mostRecent => '가장 최근';

  @override
  String recovery_recordingNumbered(int number) {
    return '녹음 $number';
  }

  @override
  String get format_yesterday => '어제';

  @override
  String get recovery_backToList => '나중에';

  @override
  String get upload_inProgressNotificationTitle => '녹음 업로드 중';

  @override
  String get upload_inProgressNotificationBody => '백그라운드에서 오디오 전송 중';

  @override
  String get upload_completeNotificationTitle => '업로드 완료';

  @override
  String get upload_failedNotificationTitle => '업로드 실패';

  @override
  String get liveActivity_recordingStatus => '녹음 중';

  @override
  String get liveActivity_uploadingStatus => '업로드 중';

  @override
  String get recording_completeFicha => '정보 완성하기';

  @override
  String get recording_completeFichaTitle => '정보 완성하기';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '항목 $count개가 남아 있습니다. 지금 채우거나 나중에 이어서 하세요.',
      one: '항목 1개가 남아 있습니다. 지금 채우거나 나중에 이어서 하세요.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => '시작';

  @override
  String get recording_completeFichaContinue => '계속';

  @override
  String get recording_pendencyClassification => '미분류';

  @override
  String get recording_pendencyClassificationContext =>
      '장르와 사용역이 이 이야기의 종류를 알려 줍니다.';

  @override
  String get recording_pendencyDescription => '설명이 너무 짧음';

  @override
  String get recording_pendencyDescriptionContext =>
      '녹음에서 무슨 일이 일어나는지 몇 마디로 적어 주세요.';

  @override
  String get recording_pendencyStoryteller => '화자 없음';

  @override
  String get recording_pendencyStorytellerContext => '이 이야기를 들려주는 사람입니다.';

  @override
  String get trim_excludeRange => '구간 제외';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return '서버가 편집된 오디오를 거부했습니다($reason). 이전 오디오는 계속 게시되어 있습니다.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      '서버가 편집된 오디오를 거부했습니다. 이전 오디오는 계속 게시되어 있습니다.';

  @override
  String get recording_uploadRefusedMessage => '업로드가 거부되었습니다. 다시 시도할 수 있습니다.';

  @override
  String get recording_uploadRefusalObjectMissing => '오디오가 서버에 도착하지 않았습니다';

  @override
  String get recording_uploadRefusalSizeMismatch => '오디오 크기가 기록된 크기와 일치하지 않습니다';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      '오디오 내용이 보낸 것과 다르게 도착했습니다';

  @override
  String get recordings_viewAll => '전체';

  @override
  String get recordings_viewMissing => '빠진 정보';

  @override
  String recordings_viewMissingCount(int count) {
    return '빠진 정보 · $count';
  }

  @override
  String get recordings_viewWaiting => '대기 중';

  @override
  String recordings_viewWaitingCount(int count) {
    return '대기 중 · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 전송 대기 중',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => '모두 다시 시도';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '녹음 $total개 중 $shown개',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return '필터 켜짐: $list. 변경';
  }

  @override
  String get recordings_filterCleaning => '정리 표시됨';

  @override
  String recordings_missingLine(String list) {
    return '빠진 것: $list';
  }

  @override
  String get recordings_missingGenre => '장르';

  @override
  String get recordings_missingRegister => '말한 방식';

  @override
  String get recordings_missingStoryteller => '이야기꾼';

  @override
  String get recordings_missingDescription => '설명';

  @override
  String get recordings_missingOffline => '빠진 것을 보려면 인터넷이 필요해요.';

  @override
  String get recordings_missingFailed => '지금은 빠진 것을 볼 수 없어요.';

  @override
  String get recordings_seeAll => '모두 보기';

  @override
  String get recordings_missingRest => '나머지를 보려면 인터넷이 필요해요.';

  @override
  String get recordings_missingFailedRest => '지금은 나머지를 볼 수 없어요.';

  @override
  String get profile_leavePendingTitle => '이 기기에 아직 녹음이 남아 있습니다';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개가 아직 전송되지 않았습니다. 이 기기에 보관되며, 이 기기에서 다시 로그인해야 이어집니다.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개가 아직 저장되지 않았습니다. 이 기기에 보관되며, 이 기기에서 다시 로그인해야 이어집니다.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent개가 아직 전송되지 않았고',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved개가 저장되지 않았습니다',
    );
    return '녹음 $_temp0 $_temp1. 이 기기에 보관되며, 이 기기에서 다시 로그인해야 이어집니다.';
  }

  @override
  String get profile_leaveAnyway => '그래도 로그아웃';

  @override
  String get paraSalvar_mostRecent => '가장 최근';

  @override
  String get paraSalvar_continue => '녹음 계속';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day $time';
  }

  @override
  String get paraSalvar_title => '저장할 녹음';

  @override
  String get paraSalvar_sentence => '누가 이야기했는지 알려 줄 때까지 이 기기에 남아 있어요.';

  @override
  String get paraSalvar_sentenceWeb => '누가 이야기했는지 알려 줄 때까지 이 브라우저에 남아 있어요.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개를 삭제할까요?',
      one: '녹음을 삭제할까요?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => '되돌릴 수 없어요.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '녹음 $count개를 버렸어요',
      one: '녹음을 버렸어요',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => '소개';

  @override
  String get recording_fileDetails => '파일 정보';

  @override
  String get recording_recordedOn => '녹음 일시';

  @override
  String get recording_part => '부분';

  @override
  String recording_partOfCount(int index, int count) {
    return '$count개 중 $index번째';
  }

  @override
  String get recording_splitOrigin => '분할 원본';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return '추가 분류: $classification';
  }

  @override
  String get recording_secondClassification => '다른 분류';

  @override
  String get recording_secondChange => '바꾸기';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. $classification 외에.';
  }

  @override
  String get recording_secondSubcategory => '하위 분류';

  @override
  String get recording_spaceKeyHint => '스페이스 키: 재생 또는 일시정지';

  @override
  String get recording_needsTitle => '남은 일';

  @override
  String get recording_needNameTaken => '이 이름의 녹음이 이미 있어요.';

  @override
  String get recording_needDescriptionShort => '보내려면 설명을 조금 더 써 주세요.';

  @override
  String get recording_needSendStopped => '여러 번 시도한 뒤 전송이 멈췄어요.';

  @override
  String get recording_needAudioRefused => '프로젝트가 오디오를 받지 않았어요.';

  @override
  String get recording_needEditedAudioRefused =>
      '프로젝트가 편집한 오디오를 받지 않았어요. 이전 오디오는 프로젝트에 그대로 있어요.';

  @override
  String get recording_needAudioGone => '이 녹음의 오디오가 더 이상 이 기기에 없어요.';

  @override
  String get recording_needSecondaryEqual => '다른 분류가 기본 분류와 같아요.';

  @override
  String get recording_needDetailsNotSent => '세부 정보 변경이 전송되지 않았어요.';

  @override
  String get recording_needRename => '이름 바꾸기';

  @override
  String get recording_needWriteDescription => '설명 쓰기';

  @override
  String get recording_needRemoveSecondary => '다른 분류 빼기';

  @override
  String get recording_needEditAgain => '다시 편집';

  @override
  String get recording_fichaIncomplete => '정보가 덜 채워짐';

  @override
  String get recording_fichaSign => '정보';
}
