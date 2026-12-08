// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Inicio';

  @override
  String get nav_record => 'Grabar';

  @override
  String get nav_recordings => 'Grabaciones';

  @override
  String get nav_projects => 'Proyectos';

  @override
  String get nav_profile => 'Perfil';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_resume => 'Continuar';

  @override
  String get common_undo => 'Deshacer';

  @override
  String get common_undoFailed => 'No se pudo deshacer.';

  @override
  String get common_undoKept => 'La grabación volvió. Está en «Por guardar».';

  @override
  String get common_back => 'Volver';

  @override
  String get common_discard => 'Descartar';

  @override
  String get common_save => 'Guardar';

  @override
  String get common_delete => 'Eliminar';

  @override
  String get common_remove => 'Quitar';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_next => 'Siguiente';

  @override
  String get common_retry => 'Reintentar';

  @override
  String get projectHours_noInternetDescription =>
      'Las horas aparecen cuando vuelva internet.';

  @override
  String get projectHours_loadFailed => 'No se pudieron cargar las horas.';

  @override
  String get projectHours_title => 'Horas por subcategoría';

  @override
  String get projectHours_lead =>
      'Cuánto se ha grabado de cada tipo de historia.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'Aún no hay grabaciones';

  @override
  String get common_move => 'Mover';

  @override
  String get common_invite => 'Invitar';

  @override
  String get common_download => 'Descargar';

  @override
  String get common_clear => 'Limpiar';

  @override
  String get common_untitled => 'Sin título';

  @override
  String get common_loading => 'Cargando';

  @override
  String get common_updating => 'Actualizando';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Preserva voces. Comparte historias.';

  @override
  String get auth_welcomeBack => 'Bienvenido de nuevo';

  @override
  String get auth_signInSubtitle =>
      'Inicia sesión para seguir recopilando historias.';

  @override
  String get auth_failCredentialsTitle =>
      'Correo electrónico o contraseña incorrectos.';

  @override
  String get auth_failCredentialsBody => 'Inténtalo de nuevo.';

  @override
  String get auth_failNetworkTitle => 'No se pudo conectar al servidor.';

  @override
  String get auth_failNetworkBody =>
      'Verifica tu conexión a internet e inténtalo de nuevo.';

  @override
  String get auth_failTimeoutTitle => 'La solicitud ha expirado.';

  @override
  String get auth_failTimeoutBody =>
      'Verifica tu conexión e inténtalo de nuevo.';

  @override
  String get auth_failOtherTitle => 'Algo salió mal.';

  @override
  String get auth_failOtherBody => 'Inténtalo más tarde.';

  @override
  String get auth_failSignupTitle => 'No se pudo crear tu cuenta.';

  @override
  String get auth_failSignupBody => 'Revisa tus datos e inténtalo de nuevo.';

  @override
  String get auth_failAccountExistsTitle =>
      'Ya existe una cuenta con este correo electrónico.';

  @override
  String get auth_signUpSubtitle => 'Únete a los recopiladores de historias.';

  @override
  String get auth_backToSignIn => 'Volver a iniciar sesión';

  @override
  String get auth_emailLabel => 'Correo electrónico';

  @override
  String get auth_emailHint => 'tu@correo.com';

  @override
  String get auth_emailRequired => 'Por favor, ingresa tu correo electrónico.';

  @override
  String get auth_emailInvalid =>
      'Por favor, ingresa un correo electrónico válido.';

  @override
  String get auth_passwordLabel => 'Contraseña';

  @override
  String get auth_passwordHint => 'Al menos 8 caracteres';

  @override
  String get auth_passwordRequired => 'Por favor, ingresa tu contraseña.';

  @override
  String get auth_passwordTooShort => 'Al menos 8 caracteres.';

  @override
  String get auth_showPassword => 'Mostrar';

  @override
  String get auth_hidePassword => 'Ocultar';

  @override
  String get auth_showPasswordLabel => 'Mostrar la contraseña';

  @override
  String get auth_hidePasswordLabel => 'Ocultar la contraseña';

  @override
  String get auth_nameLabel => 'Nombre';

  @override
  String get auth_nameHint => 'Tu nombre';

  @override
  String get auth_nameRequired => 'Por favor, ingresa tu nombre para mostrar.';

  @override
  String get auth_signIn => 'Iniciar Sesión';

  @override
  String get auth_signingIn => 'Iniciando sesión…';

  @override
  String get auth_createAccount => 'Crear cuenta';

  @override
  String get auth_creatingAccount => 'Creando cuenta…';

  @override
  String get auth_haveAccountSignIn => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get auth_forgotPassword => 'Olvidé mi contraseña';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Te enviaremos un enlace a tu correo.';

  @override
  String get auth_sendResetLink => 'Enviar enlace';

  @override
  String get auth_sending => 'Enviando…';

  @override
  String get auth_saving => 'Guardando…';

  @override
  String get auth_checkYourEmail => 'Revisa tu correo';

  @override
  String auth_resetEmailSent(String email) {
    return 'Enviamos un enlace a $email.';
  }

  @override
  String get auth_resendEmail => 'Reenviar';

  @override
  String get auth_newPassword => 'Nueva contraseña';

  @override
  String get auth_resetPasswordSubtitle =>
      'Elige la contraseña que usarás para entrar.';

  @override
  String get auth_resetPasswordButton => 'Guardar contraseña';

  @override
  String get auth_resetSuccess =>
      'Ahora inicia sesión con la nueva contraseña.';

  @override
  String get auth_passwordChanged => 'Contraseña cambiada';

  @override
  String get auth_invalidResetLink => 'Este enlace ya no es válido';

  @override
  String get auth_invalidResetLinkMessage => 'Venció o ya se usó.';

  @override
  String get auth_requestNewLink => 'Pedir otro enlace';

  @override
  String get auth_deadLinkSign => 'No funcionó';

  @override
  String get home_switchProject => 'Cambiar proyecto';

  @override
  String home_switchProjectNamed(String name) {
    return 'Proyecto $name. Cambiar de proyecto';
  }

  @override
  String profile_openFor(String name) {
    return 'Perfil de $name';
  }

  @override
  String get home_genres => 'Géneros';

  @override
  String get home_latestRecordings => 'Últimas grabaciones';

  @override
  String get home_seeAll => 'Ver todas';

  @override
  String get home_tableRecording => 'Grabación';

  @override
  String get home_tableWhen => 'Cuándo';

  @override
  String get home_tableState => 'Estado';

  @override
  String get home_inviteAsMember => 'Invitación para entrar como miembro';

  @override
  String get home_inviteAsManager => 'Invitación para entrar como gerente';

  @override
  String get home_needsDoing => 'Falta hacer';

  @override
  String get home_toSave => 'para guardar';

  @override
  String get home_notSent => 'no se envió';

  @override
  String get home_notFinished => 'no terminó de enviarse';

  @override
  String get home_resolve => 'Resolver';

  @override
  String get home_incomplete => 'sin ficha completa';

  @override
  String get home_complete => 'Completar';

  @override
  String get home_offline => 'Sin internet. Lo que grabes queda guardado aquí.';

  @override
  String home_waitingInternet(int count) {
    return '$count esperando internet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count esperando Wi-Fi';
  }

  @override
  String get home_loadFailed => 'No se pudo cargar el proyecto.';

  @override
  String get home_noProject => 'Todavía no estás en un proyecto';

  @override
  String get home_noProjectAskInvite =>
      'Pide a quien cuida el proyecto que te invite.';

  @override
  String get home_noProjectAcceptInvite => 'Acepta la invitación para empezar.';

  @override
  String get home_noProjectCreateOrAsk =>
      'Crea un proyecto o pide una invitación.';

  @override
  String get nav_recordOffNoProject =>
      'Grabar, desactivado: todavía no estás en un proyecto';

  @override
  String nav_recordingBand(String time) {
    return 'Grabando · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas, ',
      one: '1 hora, ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
      one: '1 minuto',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
      one: '1 segundo',
    );
    return 'Grabando, $_temp0$_temp1 y $_temp2. Volver a la grabación';
  }

  @override
  String get nav_recordingDiscSpoken => 'Grabando. Volver a la grabación';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours y $minutes';
  }

  @override
  String get home_noGenres => 'Este proyecto aún no tiene géneros.';

  @override
  String get stats_recordings => 'grabaciones';

  @override
  String get stats_recorded => 'grabado';

  @override
  String get stats_members => 'miembros';

  @override
  String get project_switchTitle => 'Cambiar Proyecto';

  @override
  String get project_viewProject => 'Ver el proyecto';

  @override
  String get project_viewProjectHint => 'Narradores, equipo y cifras';

  @override
  String get project_projects => 'Proyectos';

  @override
  String get project_subtitle => 'Gestiona tus colecciones';

  @override
  String get project_noProjectsTitle => 'Aún no hay proyectos';

  @override
  String get project_noProjectsSubtitle =>
      'Crea tu primer proyecto para empezar a recopilar historias orales.';

  @override
  String get project_newProject => 'Nuevo Proyecto';

  @override
  String get project_projectNameRequired => 'Escribe el nombre del proyecto.';

  @override
  String get project_description => 'Descripción';

  @override
  String get project_descriptionHint => 'De qué trata este proyecto';

  @override
  String get project_language => 'Idioma';

  @override
  String get project_selectLanguage => 'Elegir el idioma';

  @override
  String get project_createProject => 'Crear Proyecto';

  @override
  String get project_languageRequired => 'Elige el idioma del proyecto.';

  @override
  String get project_created => 'Proyecto creado';

  @override
  String get project_selectLanguageTitle => 'Idioma';

  @override
  String get project_addLanguageTitle => 'Nuevo idioma';

  @override
  String get project_addLanguageSubtitle =>
      '¿No encontraste el idioma? Escribe el nombre y el código.';

  @override
  String get project_languageName => 'Nombre';

  @override
  String get project_languageNameRequired => 'Escribe el nombre del idioma.';

  @override
  String get project_languageCode => 'Código';

  @override
  String get project_languageCodeHint => 'Ej.: kos';

  @override
  String get project_languageCodeHelp => 'De 1 a 3 letras.';

  @override
  String get project_languageCodeRequired => 'Escribe el código.';

  @override
  String get project_languageCodeTooLong => 'El código tiene de 1 a 3 letras.';

  @override
  String get project_addLanguage => 'Agregar';

  @override
  String get project_noLanguagesFound => 'Ningún idioma con ese nombre.';

  @override
  String get project_addNewLanguage => 'Agregar otro idioma';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Agregar «$query»';
  }

  @override
  String get project_searchLanguages => 'Buscar idioma';

  @override
  String get projectSettings_updated => 'Proyecto actualizado';

  @override
  String get projectSettings_edit => 'Editar';

  @override
  String get projectSettings_editTitle => 'Editar proyecto';

  @override
  String get projectSettings_saveFailed =>
      'No se pudo guardar. Inténtelo de nuevo.';

  @override
  String get projectSettings_team => 'Equipo';

  @override
  String get projectSettings_takeOutTitle => '¿Sacar del equipo?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name deja de ver el proyecto.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name salió del equipo';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'No se pudo sacar. Inténtelo de nuevo.';

  @override
  String get projectSettings_teamEmpty => 'Todavía no hay nadie en el equipo.';

  @override
  String get projectSettings_teamOffline =>
      'Sin internet. El equipo aparece cuando te conectes.';

  @override
  String get projectSettings_teamLoadFailed => 'No se pudo cargar el equipo.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (usted)';
  }

  @override
  String get projectSettings_takeOut => 'Sacar';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Sacar a $name del equipo';
  }

  @override
  String get projectSettings_inviteSent => 'Invitación enviada con éxito';

  @override
  String get recording_selectGenre => 'Seleccionar Género';

  @override
  String get recording_selectRegisterSubtitle => 'Elige el registro de habla';

  @override
  String get recording_recordingStepSubtitle => 'Captura tu historia';

  @override
  String get recording_reviewStep => 'Revisar Grabación';

  @override
  String get recording_reviewStepSubtitle => 'Escucha y guarda';

  @override
  String get recording_noSubcategories => 'No hay subcategorías disponibles';

  @override
  String get recording_titleHint => 'Título de la grabación';

  @override
  String get recording_descriptionHint => 'Describe esta grabación';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Describe esta grabación con al menos $count caracteres';
  }

  @override
  String get recording_titleRequired => 'El título no puede estar vacío';

  @override
  String get recording_title => 'Título';

  @override
  String get recording_description => 'Descripción';

  @override
  String get recording_editDetails => 'Editar detalles';

  @override
  String get recording_editAudio => 'Editar audio';

  @override
  String get recording_name => 'Nombre';

  @override
  String recording_narratorChange(String name) {
    return 'Narrador: $name. Cambiar';
  }

  @override
  String get recording_descriptionPlaceholder => 'De qué trata esta grabación';

  @override
  String get recording_nameTaken =>
      'Ya existe una grabación con ese nombre. Elige otro.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Escribe un poco más para enviar.';

  @override
  String get recording_detailsSaved => 'Detalles guardados';

  @override
  String get recording_saveRecording => 'Guardar Grabación';

  @override
  String get recording_discard => 'Descartar';

  @override
  String get recording_discardTitle => '¿Descartar Grabación?';

  @override
  String get recording_discardMessage =>
      'Esta grabación será eliminada permanentemente.';

  @override
  String get recording_saved => 'Grabación guardada';

  @override
  String get saveForm_whoTold => '¿Quién lo contó?';

  @override
  String get saveForm_discard => 'Descartar grabación';

  @override
  String get saveForm_discarded => 'Grabación descartada';

  @override
  String get recording_newPartDiscarded => 'Parte nueva descartada';

  @override
  String get saveForm_later => 'Después';

  @override
  String get saveForm_laterSpoken =>
      'Después. La grabación queda en «para guardar»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'al menos $count letras';
  }

  @override
  String get saveForm_theRecording => 'La grabación';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Grabada $when';
  }

  @override
  String get saveForm_saveAndSend => 'Guardar y enviar';

  @override
  String get saveForm_sendsToProject => 'Al guardarla, va directo al proyecto.';

  @override
  String get saveForm_closeTabHint =>
      'Si cierras la pestaña, sigues después en Grabaciones.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'El envío se detuvo en $percent%. El audio está guardado en este navegador.';
  }

  @override
  String get saveForm_sendDiscarded => 'Envío descartado';

  @override
  String get saveForm_savedAndSent => 'Grabación guardada y enviada';

  @override
  String get saveForm_titleTaken =>
      'Ya existe una grabación con ese nombre. Elige otro.';

  @override
  String get saveForm_genre => 'Género';

  @override
  String get saveForm_speech => 'Cómo fue el habla';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Subcategoría de $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Sin la clasificación completa, la grabación queda en «Falta algo» hasta que la completes.';

  @override
  String get saveForm_titleOptional => 'Título (opcional)';

  @override
  String get saveForm_laterWebSpoken =>
      'Después. La grabación queda en «para guardar», en este navegador';

  @override
  String get saveForm_other => 'Otro';

  @override
  String get saveForm_otherPerson => 'Elegir otra persona';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get saveForm_recordedNow => 'grabada ahora';

  @override
  String saveForm_keptWhen(String when) {
    return 'guardada $when';
  }

  @override
  String get saveForm_whatAbout => '¿De qué trata?';

  @override
  String get saveForm_whatAboutRecording => '¿De qué trata la grabación?';

  @override
  String get saveForm_aboutExample =>
      'Ej.: Seu Joaquim recuerda la mudanza de la aldea.';

  @override
  String get recording_fichaComplete => 'Ficha completa';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Solo falta esto en la ficha.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => '¿Qué género es?';

  @override
  String saveForm_whatKind(String genre) {
    return '¿Qué tipo de $genre es?';
  }

  @override
  String get saveForm_howWasSpeech => '¿Cómo fue el habla?';

  @override
  String get saveForm_saved => 'Guardada';

  @override
  String get saveForm_laterSavedSpoken =>
      'Después. La grabación ya está guardada y espera en «Falta algo»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Al menos $count letras.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltan $count letras',
      one: 'falta 1 letra',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Subiendo grabación…';

  @override
  String recording_uploadFailed(String error) {
    return 'Error al subir: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Detener';

  @override
  String get recording_notFound => 'Grabación no encontrada';

  @override
  String get recording_gone => 'Esta grabación ya no está aquí.';

  @override
  String get recording_seeRecordings => 'Ver las grabaciones';

  @override
  String get recording_splitRecording => 'Editar Grabación';

  @override
  String get recording_moveCategory => 'Mover Categoría';

  @override
  String get recording_downloadAudio => 'Descargar Audio';

  @override
  String get recording_downloadAudioMessage =>
      'El archivo de audio no está almacenado en este dispositivo. ¿Deseas descargarlo para recortar?';

  @override
  String get recording_downloadBeforeCutTitle => 'Descarga antes de cortar';

  @override
  String get recording_notOnThisDevice =>
      'Esta grabación no está en este dispositivo.';

  @override
  String get common_notNow => 'Ahora no';

  @override
  String get recording_audioNotAvailable => 'Archivo de audio no disponible';

  @override
  String get recording_deleteTitle => 'Eliminar Grabación';

  @override
  String get recording_deleteMessage =>
      'Esto eliminará permanentemente esta grabación de tu dispositivo. Si ya fue subida, también se eliminará del servidor. Esta acción no se puede deshacer.';

  @override
  String get recording_deleteNoPermission =>
      'No tienes permiso para eliminar esta grabación';

  @override
  String get recording_deleteFailed => 'Error al eliminar grabación';

  @override
  String get recording_deleteEverywhereTitle =>
      '¿Eliminar de todos los lugares?';

  @override
  String get recording_deleteEverywhereMessage => 'No se puede deshacer.';

  @override
  String get recording_deleted => 'Grabación eliminada';

  @override
  String get recording_deleteFailedLocal =>
      'Error al eliminar del servidor. Eliminando localmente.';

  @override
  String get recording_cleaningStatusFailed =>
      'Error al actualizar el estado de limpieza en el servidor';

  @override
  String get recording_savedOnDeviceOnly =>
      'Guardado en este dispositivo — el servidor aún no ha recibido este cambio. Se enviará solo cuando vuelva la conexión.';

  @override
  String get recording_updateNoPermission =>
      'No tienes permiso para actualizar esta grabación';

  @override
  String get recording_moveNoPermission =>
      'No tienes permiso para mover esta grabación';

  @override
  String get recording_movedSuccess => 'Grabación movida con éxito';

  @override
  String get recording_updateFailed => 'Error al actualizar en el servidor';

  @override
  String get recording_exportAudio => 'Exportar audio';

  @override
  String get recording_exportShareFailed =>
      'Error al compartir el archivo de audio';

  @override
  String get recording_replaceAudio => 'Reemplazar audio';

  @override
  String get recording_menuDownloadAudio => 'Descargar el audio';

  @override
  String get recording_menuReplaceAudio => 'Cambiar el audio';

  @override
  String get recording_menuMarkCleaning => 'Marcar para limpieza';

  @override
  String get recording_menuUnmarkCleaning => 'Desmarcar limpieza';

  @override
  String get recording_downloadingAudio => 'Descargando el audio';

  @override
  String get recording_downloadAudioFailed =>
      'No se pudo descargar el audio. Inténtalo de nuevo.';

  @override
  String get recording_downloadNeedsInternet =>
      'Necesitas internet para descargar el audio.';

  @override
  String get recording_markedForCleaning => 'Marcada para limpieza';

  @override
  String get recording_replaceTitle => '¿Reemplazar audio?';

  @override
  String get recording_replaceMessage =>
      'El audio actual se moverá a una papelera de 24 horas y se cambiará por el archivo que elijas. Solo se pueden usar archivos de audio con el mismo formato que el original.';

  @override
  String get recording_replaceReuploadNotice =>
      'Esta grabación ya se ha subido. El nuevo archivo la sobrescribirá en el servidor.';

  @override
  String get recording_replaceConfirm => 'Reemplazar';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Elija un archivo $format, como el original.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'No se pudo leer el archivo de audio seleccionado';

  @override
  String get recording_replaceSuccess => 'Audio reemplazado';

  @override
  String get recording_replaceForGoodTitle => '¿Cambiar el audio?';

  @override
  String get recording_replaceForGoodMessage =>
      'El audio del proyecto se reemplaza por el archivo que elijas. No se puede deshacer.';

  @override
  String get recording_replaceForGoodConfirm => 'Cambiar';

  @override
  String get recording_replaceFailed => 'Error al reemplazar el audio';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Reemplazar audio no está disponible en la aplicación web';

  @override
  String get recordings_title => 'Grabaciones';

  @override
  String get recordings_searchHint => 'Buscar';

  @override
  String get recordings_importAudio => 'Importar audio';

  @override
  String get recordings_filterIdle =>
      'Filtrar por género, narrador o quien grabó';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrar, $count filtros activados',
      one: 'Filtrar, 1 filtro activado',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Selecciona un proyecto';

  @override
  String get recordings_selectProjectSubtitle =>
      'Elige un proyecto para ver sus grabaciones';

  @override
  String get recordings_chooseProject => 'Elegir proyecto';

  @override
  String get recordings_noRecordings => 'Aún no hay grabaciones';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Toca el micrófono para grabar tu primera historia, o importa un archivo de audio.';

  @override
  String get recordings_import => 'Importar';

  @override
  String get recordings_emptyProjectTitle =>
      'Aún no hay grabaciones en este proyecto.';

  @override
  String get recordings_emptyProjectHint =>
      'Graba o arrastra un audio a esta pantalla.';

  @override
  String get recordings_offlineFilterTitle => 'No disponible sin conexión';

  @override
  String get recordings_offlineFilterDescription =>
      'El servidor es quien determina qué grabaciones todavía necesitan detalles. Vuelve a conectarte para verlas o quita el filtro para ver todo lo que hay en este dispositivo.';

  @override
  String get recordings_filterErrorTitle => 'No se pudo comprobar ahora';

  @override
  String get recordings_filterErrorDescription =>
      'El servidor no respondió, así que no podemos decir qué grabaciones todavía necesitan detalles. Inténtalo de nuevo o quita el filtro para ver todo lo que hay en este dispositivo.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'En el dispositivo';

  @override
  String get sendState_sending => 'Enviando';

  @override
  String get sendState_sent => 'Enviada';

  @override
  String get sendState_missingDetails => 'Falta ficha';

  @override
  String get sendState_paused => 'Parado';

  @override
  String get sendState_pausedWhileRecording => 'En pausa mientras grabas';

  @override
  String get common_moreActions => 'Más acciones';

  @override
  String get recordings_noStoryteller => 'Sin narrador';

  @override
  String get when_now => 'ahora';

  @override
  String when_minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String when_hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String get when_today => 'hoy';

  @override
  String get when_yesterday => 'ayer';

  @override
  String get sendState_needsYou => 'Te necesita';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Enviando $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Esta grabación no se puede subir hasta que añadas una descripción más larga.';

  @override
  String get recording_uploadExhaustedMessage =>
      'La subida se detuvo tras varios intentos. Puedes volver a intentarlo.';

  @override
  String get recording_uploadStoppedNoNetwork => 'Faltó internet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'El proyecto no dejó enviarla.';

  @override
  String get recording_fileMissingMessage =>
      'El archivo de audio de esta grabación ya no está en este dispositivo, así que no se puede subir.';

  @override
  String get recording_duplicateTitleTitle => 'Nombre ya usado';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Ya existe un audio llamado \"$title\" en este proyecto. Elige otro nombre.';
  }

  @override
  String get recordings_retryFailedUploads => 'Reintentar subidas';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones de vuelta en la cola de subida',
      one: '1 grabación de vuelta en la cola de subida',
      zero: 'No hay subidas para reintentar',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'No se pudieron volver a poner las subidas en la cola';

  @override
  String get trim_title => 'Editar Grabación';

  @override
  String get trim_notFound => 'Grabación no encontrada';

  @override
  String get trim_opening => 'Abriendo el audio';

  @override
  String get trim_openFailed => 'No se pudo abrir el audio de esta grabación.';

  @override
  String get trim_leaveQuestion => '¿Salir sin guardar?';

  @override
  String get trim_leaveBody => 'El corte que hiciste se pierde.';

  @override
  String get trim_leaveAction => 'Salir sin guardar';

  @override
  String get trim_saving => 'Guardando';

  @override
  String get trim_savingCut => 'Guardando el corte';

  @override
  String get trim_audioUrlNotAvailable =>
      'El audio de esta grabación aún no está disponible.';

  @override
  String get trim_localNotAvailable =>
      'Archivo de audio local no disponible. Descarga la grabación primero.';

  @override
  String get trim_atLeastOneSegment =>
      'Tiene que quedar una parte de la grabación.';

  @override
  String get trim_segments => 'Segmentos';

  @override
  String get trim_restoreAll => 'Restaurar todos';

  @override
  String get trim_instructions =>
      'Toca en la forma de onda de arriba para colocar\nmarcadores de división y dividir esta grabación';

  @override
  String get trim_splitting => 'Dividiendo';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count segmentos',
      one: 'Guardar 1 segmento',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Agrega divisiones primero';

  @override
  String get trim_applyBoost => 'Aplicar volumen';

  @override
  String get trim_boostApplied => 'Volumen aplicado';

  @override
  String trim_savedSegments(int kept, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: 's',
      one: '',
    );
    return 'Se guardaron $kept segmento$_temp0, se eliminaron $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Dividir en $count grabaciones';
  }

  @override
  String get trim_saveChoiceBody =>
      'Solo \"Guardar como nueva grabación\" conserva la grabación original.';

  @override
  String get trim_keepSegmentsSeparate => 'Mantener segmentos separados';

  @override
  String get trim_saveAsNewRecording => 'Guardar como nueva grabación';

  @override
  String get trim_removeStretch => 'Eliminar fragmento';

  @override
  String get trim_savedAsNewRecording => 'Guardada como nueva grabación';

  @override
  String get trim_cutSaved => 'Corte guardado';

  @override
  String get trim_volumeAdjusted => 'Volumen ajustado';

  @override
  String get trim_saveCutTitle => 'Guardar el corte';

  @override
  String get trim_saveOver => 'Guardar encima';

  @override
  String get trim_saveOverMeta => 'Queda solo lo que sobró.';

  @override
  String get trim_saveAsNew => 'Guardar como nueva';

  @override
  String get trim_saveAsNewMeta => 'La original sigue igual.';

  @override
  String get trim_stretchRemoved => 'Fragmento eliminado';

  @override
  String get trim_saveConfirmTitle => '¿Guardar cambios?';

  @override
  String get trim_copyFromPrevious => 'Copiar del anterior';

  @override
  String get trim_volume => 'Volumen';

  @override
  String get trim_volumeQuieter => 'Más bajo';

  @override
  String get trim_volumeNormal => 'Normal';

  @override
  String get trim_volumeLouder => 'Más alto';

  @override
  String get trim_cutTitle => 'Cortar';

  @override
  String get trim_listen => 'Escuchar';

  @override
  String get trim_lookCloser => 'Ver de cerca';

  @override
  String get trim_lookCloserGroup => 'Ver la onda de cerca';

  @override
  String trim_cutStart(String time) {
    return 'Inicio $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Queda $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Queda $kept de $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Fin $time';
  }

  @override
  String get trim_cutEndsHint =>
      'Arrastra los discos para quitar el inicio o el final.';

  @override
  String get trim_cutStartDisc => 'Inicio: arrastra para quitar el inicio';

  @override
  String get trim_cutEndDisc => 'Fin: arrastra para quitar el final';

  @override
  String get trim_takeOutStretch => 'Quitar un tramo';

  @override
  String get trim_divideIntoParts => 'Dividir en partes';

  @override
  String trim_stretchStarts(String time) {
    return 'Empieza $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Tramo de $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Acaba $time';
  }

  @override
  String get trim_markStretchHint =>
      'Arrastra los dos discos para marcar el tramo que sale.';

  @override
  String get trim_takeOut => 'Quitar tramo';

  @override
  String trim_takenOut(String start, String end) {
    return 'Quitado de $start a $end';
  }

  @override
  String get trim_takeOutAnother => 'Quitar otro tramo';

  @override
  String get trim_stretchTakenHere => 'Aquí se quitó un tramo';

  @override
  String trim_divisionAt(String time) {
    return 'División en $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Parte $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Parte $n · quitada';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'División en $time. Arrastra para moverla';
  }

  @override
  String get trim_divideTitle => '¿Dónde se divide?';

  @override
  String trim_divideHere(String time) {
    return 'Dividir aquí · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Haz clic en la onda para escuchar desde ahí. Arrastra una división para cambiar dónde queda.';

  @override
  String trim_divideAtTime(String time) {
    return 'Dividir en $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions divisiones',
      one: '1 división',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts partes',
      one: '1 parte',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'Ninguna división';

  @override
  String get trim_undoLastDivision => 'Deshacer la última';

  @override
  String get trim_partsTitle => 'Las partes';

  @override
  String get trim_partsBack => 'Volver a las divisiones';

  @override
  String get trim_partsLead =>
      'Cada parte se vuelve una grabación. Toca una para escucharla o cambiarla.';

  @override
  String get trim_partSameAsRecording => 'Igual que la grabación';

  @override
  String get trim_backToParts => 'Volver a las partes';

  @override
  String trim_sameAsPart(int n) {
    return 'Igual que la parte $n';
  }

  @override
  String get trim_applyToAllParts => 'Aplicar a todas las partes';

  @override
  String get trim_partDone => 'Listo';

  @override
  String get trim_partTakenOut => 'Quitada: no se vuelve grabación';

  @override
  String get trim_partsHeading => 'Partes';

  @override
  String get trim_joinAll => 'Unir todo de nuevo';

  @override
  String get trim_partsHint =>
      'Haz clic en una parte para darle otra clasificación. Cada parte se vuelve una grabación.';

  @override
  String trim_listenPart(int n) {
    return 'Escuchar la parte $n';
  }

  @override
  String get trim_partTakeOut => 'Quitar';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Quitar la parte $n';
  }

  @override
  String get trim_partTakeOutThis => 'Quitar esta parte';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n segundos',
      one: '1 segundo',
      zero: '0 segundos',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Otra clasificación';

  @override
  String get trim_partOtherClassificationHint =>
      'Elegir género, subcategoría y cómo fue el habla';

  @override
  String get trim_partOut => 'Quitada';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count partes',
      one: 'Guardar 1 parte',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Dividir en $count grabaciones?',
      one: '¿Dividir en 1 grabación?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La grabación original sale y quedan las $count partes, cada una como una grabación. No se puede deshacer.',
      one:
          'La grabación original sale y queda la parte, como una grabación. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La grabación original sale y quedan las $count partes, cada una como una grabación.',
      one: 'La grabación original sale y queda la parte, como una grabación.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Las partes quitadas se descartan.',
      one: 'La parte quitada se descarta.',
    );
    return '$_temp0 $_temp1 No se puede deshacer.';
  }

  @override
  String get trim_divide => 'Dividir';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dividida en $count grabaciones',
      one: 'Dividida en 1 grabación',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Inicio del tramo';

  @override
  String get trim_stretchEndDisc => 'Fin del tramo';

  @override
  String get trim_somethingMustRemain =>
      'Tiene que quedar un pedazo de la grabación.';

  @override
  String get trim_dividingDontClose => 'Dividiendo, no cierres la pestaña';

  @override
  String get trim_savingDontClose => 'Guardando, no cierres la pestaña';

  @override
  String get trim_stillRunning =>
      'Todavía no terminó. El cambio aparece aquí cuando esté listo.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'La clasificación alternativa de esta grabación es igual a la principal. Corrígela antes de dividir.';

  @override
  String get common_fix => 'Corregir';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La original sale, y las $count partes quedan como grabaciones. No se puede deshacer.',
      one:
          'La original sale, y la parte queda como grabación. No se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La original sale, y las $count partes quedan como grabaciones.',
      one: 'La original sale, y la parte queda como grabación.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Las partes $parts se descartan.',
      one: 'La parte $parts se descarta.',
    );
    return '$_temp0 $_temp1 No se puede deshacer.';
  }

  @override
  String get trim_saveVolumeQuestion => '¿Guardar el volumen?';

  @override
  String get trim_saveVolumeBody =>
      'La grabación se reemplaza por una nueva, con el volumen cambiado. No se puede deshacer.';

  @override
  String get trim_volumeSaved => 'Volumen guardado';

  @override
  String get trim_notSaved => 'No se pudo guardar.';

  @override
  String get common_see => 'Ver';

  @override
  String trim_recordedOn(String date) {
    return 'grabada el $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Importar Audio';

  @override
  String get import_introTitle => 'Traer audios del dispositivo';

  @override
  String get import_introNote => 'Completas la ficha después.';

  @override
  String get import_chooseFiles => 'Elegir archivos';

  @override
  String get import_formatsLine => 'MP3, WAV, M4A u OGG · hasta 2 GB cada uno';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leyendo $count audios…',
      one: 'Leyendo 1 audio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Leyendo los audios';

  @override
  String get import_selectGenre => 'Seleccionar Género';

  @override
  String get import_selectSubcategory => 'Seleccionar Subcategoría';

  @override
  String get import_selectRegister => 'Seleccionar Registro';

  @override
  String get import_confirmImport => 'Confirmar Importación';

  @override
  String get import_analyzing => 'Analizando archivo de audio...';

  @override
  String get import_selectFile =>
      'Selecciona un archivo de audio para importar';

  @override
  String get import_chooseFile => 'Elegir Archivo';

  @override
  String get import_accessFailed =>
      'No se pudo acceder al archivo seleccionado';

  @override
  String get import_unknownFile => 'Archivo desconocido';

  @override
  String get import_importAndSave => 'Importar y Guardar';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'archivo vacío';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios importados',
      one: '1 audio importado',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Suelta archivos de audio para importar';

  @override
  String get import_dropActive => 'Suelta para importar';

  @override
  String get import_pickFailed => 'No se pudieron abrir los archivos.';

  @override
  String import_writeFailed(String name) {
    return '$name no entró.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se abrieron: $names. Usa MP3, WAV, M4A u OGG.',
      one: '1 archivo no se abrió: $names. Usa MP3, WAV, M4A u OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count archivos no se abrieron: $names. Guárdalos de nuevo como WAV común o M4A.',
      one: '$names no se abrió. Guárdalo de nuevo como WAV común o M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos pasaron de 2 GB: $names.',
      one: '1 archivo pasó de 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Reanudar subida interrumpida';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) no terminó de subirse. Continúa desde donde se detuvo.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) no terminó de subirse. Vuelve a elegir el mismo archivo para continuar.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'Ese es otro archivo. Selecciona exactamente el mismo archivo que estabas subiendo.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'el envío se detuvo en $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Elige de nuevo el mismo archivo para continuar.';
  }

  @override
  String get recording_pickFileAgain => 'Elegir el archivo';

  @override
  String import_largeFileWarning(String size) {
    return 'Archivo grande ($size). Mantén esta pestaña abierta hasta que termine la subida.';
  }

  @override
  String get import_dropTitle => 'Arrastra los audios aquí';

  @override
  String get import_needsDescription =>
      'Cada audio necesita una descripción antes de enviarlo.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios para enviar',
      one: '1 audio para enviar',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Quitar $name de la lista';
  }

  @override
  String get import_descriptionHint =>
      'De qué trata este audio, en al menos 20 letras';

  @override
  String get import_genreField => 'Género y subcategoría';

  @override
  String get import_speechField => 'Cómo fue el habla';

  @override
  String get import_toldByField => 'Quién lo contó';

  @override
  String get import_chooseLater => 'Elegir después';

  @override
  String get import_dropMore => 'Arrastra más audios aquí';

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
      'Cada audio necesita una descripción. Sin género, subcategoría, cómo fue el habla o quién lo contó, el audio sube y queda en «Falta algo» hasta completarlo. Al tocar «Enviar», los audios suben en el acto.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviar $count audios',
      one: 'Enviar 1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Escribe de qué trata este audio, en al menos 20 letras.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios no tienen descripción.',
      one: '1 audio no tiene descripción.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Listo';

  @override
  String get import_withoutGenre =>
      'Sin género, el audio entra como «Sin clasificar».';

  @override
  String get import_sameForAll => 'Mismo género y narrador para todos';

  @override
  String get sendState_queued => 'En cola';

  @override
  String get import_keepTabOpen => 'No cierres la pestaña mientras se envía.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios enviados',
      one: '1 audio enviado',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Ver';

  @override
  String get sendState_notSent => 'No enviada';

  @override
  String import_notSentName(String name) {
    return '$name no se envió.';
  }

  @override
  String get moveCategory_title => 'Mover Categoría';

  @override
  String get moveCategory_genre => 'Género';

  @override
  String get moveCategory_subcategory => 'Subcategoría';

  @override
  String get moveCategory_selectSubcategory => 'Seleccionar subcategoría';

  @override
  String get cleaning_needsCleaning => 'Necesita Limpieza';

  @override
  String get cleaning_cleaning => 'Limpiando...';

  @override
  String get cleaning_cleaned => 'Limpio';

  @override
  String get cleaning_cleanFailed => 'Falló la Limpieza';

  @override
  String get sync_uploading => 'Subiendo...';

  @override
  String sync_pending(int count) {
    return '$count pendiente(s)';
  }

  @override
  String get sync_waitingForWifi =>
      'Las subidas están esperando Wi-Fi. Desactiva \"Subir solo por Wi-Fi\" para enviarlas por datos móviles.';

  @override
  String get profile_photoUpdated => 'Foto de perfil actualizada';

  @override
  String get profile_editName => 'Editar nombre para mostrar';

  @override
  String get profile_nameHint => 'Tu nombre';

  @override
  String get profile_nameUpdated => 'Nombre actualizado';

  @override
  String get profile_uploadingPhoto => 'Enviando la foto';

  @override
  String get profile_photoFailed =>
      'No se pudo cambiar la foto. Inténtalo de nuevo.';

  @override
  String profile_version(String version) {
    return 'Versión $version';
  }

  @override
  String get profile_administration => 'Administración';

  @override
  String get profile_adminDashboard => 'Panel de Admin';

  @override
  String get profile_adminSubtitle => 'Proyectos y limpieza';

  @override
  String get profile_account => 'Cuenta';

  @override
  String get profile_logOut => 'Cerrar Sesión';

  @override
  String get profile_deleteAccount => 'Eliminar cuenta';

  @override
  String get profile_deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get profile_deleteAccountFailed =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get profile_deleteAccountWarning =>
      'Esta acción es permanente y no se puede deshacer. Tu cuenta será eliminada, pero tus grabaciones subidas se conservarán para los proyectos de idiomas.';

  @override
  String profile_typeDelete(String word) {
    return 'Escribe $word para confirmar';
  }

  @override
  String get profile_clearCacheTitle => '¿Liberar espacio?';

  @override
  String get profile_clearCacheMessage =>
      'Borra del aparato las grabaciones que ya se enviaron. Las que aún no se enviaron se quedan aquí.';

  @override
  String get profile_cacheCleared => 'Espacio liberado';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Espacio liberado. $count grabaciones se quedaron, porque aún no se han enviado.',
      one:
          'Espacio liberado. 1 grabación se quedó, porque aún no se ha enviado.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones se quedaron, porque aún no se han enviado.',
      one: '1 grabación se quedó, porque aún no se ha enviado.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron borrar $count grabaciones. Ese espacio no se liberó.',
      one: 'No se pudo borrar 1 grabación. Ese espacio no se liberó.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Te uniste a \"$name\" con éxito';
  }

  @override
  String get profile_inviteDeclined => 'Invitación rechazada';

  @override
  String get profile_language => 'Idioma';

  @override
  String profile_lastSync(String time) {
    return 'Última sincronización: $time';
  }

  @override
  String get profile_send => 'Envío';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando envío',
      one: '$count esperando envío',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviando $count grabaciones',
      one: 'Enviando $count grabación',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Todo enviado';

  @override
  String get profile_syncNow => 'Sincronizar Ahora';

  @override
  String get profile_wifiOnly => 'Subir solo por Wi-Fi';

  @override
  String get profile_autoRemove => 'Borrar del aparato lo que ya se envió';

  @override
  String get profile_clearCache => 'Liberar espacio ahora';

  @override
  String get profile_device => 'Aparato';

  @override
  String get profile_deviceSpace => 'Espacio en el aparato';

  @override
  String profile_freeSpace(String size) {
    return '$size libres';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Las grabaciones usan $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Espacio libre';

  @override
  String get profile_cannotMeasure => 'No se pudo medir ahora';

  @override
  String get profile_freeUp => 'Liberar';

  @override
  String get profile_decline => 'Rechazar';

  @override
  String get profile_accept => 'Aceptar';

  @override
  String get admin_title => 'Administración';

  @override
  String get admin_overview => 'Resumen';

  @override
  String get admin_projects => 'Proyectos';

  @override
  String get admin_cleaning => 'Limpieza';

  @override
  String get admin_accessRequired =>
      'Solo para quienes administran la plataforma.';

  @override
  String get admin_offline =>
      'Sin internet. Los números vuelven cuando vuelva internet.';

  @override
  String get admin_statsNotLoaded =>
      'No se pudieron cargar los números. Desliza hacia abajo para reintentar.';

  @override
  String get admin_projectsNotLoaded =>
      'No se pudieron cargar los proyectos. Desliza hacia abajo para reintentar.';

  @override
  String get admin_cleaningNotLoaded =>
      'No se pudo cargar la cola de limpieza. Desliza hacia abajo para reintentar.';

  @override
  String get admin_statsNotLoadedWeb => 'No se pudieron cargar los números.';

  @override
  String get admin_projectsNotLoadedWeb =>
      'No se pudieron cargar los proyectos.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'No se pudo cargar la cola de limpieza.';

  @override
  String get admin_totalProjects => 'proyectos';

  @override
  String get admin_languages => 'idiomas';

  @override
  String get admin_recordings => 'grabaciones';

  @override
  String get admin_totalHours => 'grabadas en total';

  @override
  String get admin_activeUsers => 'personas activas';

  @override
  String get admin_projectName => 'Nombre';

  @override
  String get admin_projectColumn => 'Proyecto';

  @override
  String get admin_projectLanguage => 'Idioma';

  @override
  String get admin_projectMembers => 'Miembros';

  @override
  String get admin_projectRecordings => 'Grabaciones';

  @override
  String get admin_projectDuration => 'Duración';

  @override
  String get admin_projectCreated => 'Creado';

  @override
  String get admin_noProjects => 'Aún no hay proyectos.';

  @override
  String get admin_unknownLanguage => 'Idioma desconocido';

  @override
  String get admin_allProjects => 'Todos los proyectos';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyectos',
      one: '1 proyecto',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '1 miembro',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'ninguna grabación';

  @override
  String get admin_descriptionOptional => 'Descripción (opcional)';

  @override
  String admin_cleanSelected(int count) {
    return 'Limpiar Seleccionados ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Actualizar cola de limpieza';

  @override
  String get admin_noCleaningRecordings =>
      'No hay grabaciones marcadas para limpieza';

  @override
  String get admin_cleanOnComputer =>
      'Ábrelo en una computadora para limpiar audio. Aquí ves la cola.';

  @override
  String get admin_inQueue => 'En la cola';

  @override
  String get admin_cleaningTitle => 'Título';

  @override
  String get admin_cleaningDuration => 'Duración';

  @override
  String get admin_cleaningSize => 'Tamaño';

  @override
  String get admin_cleaningFormat => 'Formato';

  @override
  String get admin_cleaningRecorded => 'Grabado';

  @override
  String get admin_clean => 'Limpiar';

  @override
  String get admin_markAll => 'Marcar todas';

  @override
  String admin_markRecording(String title) {
    return 'Marcar $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Limpiar $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count en la cola';
  }

  @override
  String admin_markedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marcadas',
      one: '1 marcada',
    );
    return '$_temp0';
  }

  @override
  String get admin_cleaningTriggered => 'Limpieza iniciada';

  @override
  String get admin_cleaningFailed => 'Error al iniciar limpieza';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'Las otras no.',
      one: 'La otra no.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Limpieza iniciada para $success de $total grabaciones';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date a las $time';
  }

  @override
  String get genre_narrative => 'Narrativa';

  @override
  String get genre_narrativeDesc =>
      'Historias, relatos y formas narrativas de la tradición oral';

  @override
  String get genre_poeticSong => 'Poético / Canción';

  @override
  String get genre_poeticSongDesc =>
      'Tradiciones orales musicales y poéticas, incluyendo himnos, lamentos y poesía sapiencial';

  @override
  String get genre_instructional => 'Instructivo / Normativo';

  @override
  String get genre_instructionalDesc =>
      'Leyes, rituales, procedimientos y formas instructivas';

  @override
  String get genre_oralDiscourse => 'Discurso Oral';

  @override
  String get genre_oralDiscourseDesc =>
      'Discursos, enseñanzas, oraciones y formas discursivas orales';

  @override
  String get genre_narrativeShort => 'narrativa';

  @override
  String get genre_poeticSongShort => 'poesía';

  @override
  String get genre_instructionalShort => 'instrucción';

  @override
  String get genre_oralDiscourseShort => 'discurso';

  @override
  String get sub_historicalNarrative => 'Narrativa Histórica';

  @override
  String get sub_personalAccount => 'Relato Personal / Testimonio';

  @override
  String get sub_parable => 'Parábola / Historia Ilustrativa';

  @override
  String get sub_originStory => 'Historia de Origen / Creación';

  @override
  String get sub_legend => 'Leyenda / Historia de Héroe';

  @override
  String get sub_visionNarrative => 'Narrativa de Visión o Sueño';

  @override
  String get sub_genealogy => 'Genealogía';

  @override
  String get sub_eventReport => 'Reporte de Evento Reciente';

  @override
  String get sub_hymn => 'Himno / Canto de Adoración';

  @override
  String get sub_lament => 'Lamento';

  @override
  String get sub_funeralDirge => 'Canto Fúnebre';

  @override
  String get sub_victorySong => 'Canto de Victoria / Celebración';

  @override
  String get sub_loveSong => 'Canto de Amor';

  @override
  String get sub_tauntSong => 'Canto de Burla / Escarnio';

  @override
  String get sub_blessing => 'Bendición';

  @override
  String get sub_curse => 'Maldición';

  @override
  String get sub_wisdomPoem => 'Poema de Sabiduría / Proverbio';

  @override
  String get sub_didacticPoetry => 'Poesía Didáctica';

  @override
  String get sub_legalCode => 'Ley / Código Legal';

  @override
  String get sub_ritual => 'Ritual / Liturgia';

  @override
  String get sub_procedure => 'Procedimiento / Instrucción';

  @override
  String get sub_listInventory => 'Lista / Inventario';

  @override
  String get sub_propheticOracle => 'Oráculo Profético / Discurso';

  @override
  String get sub_exhortation => 'Exhortación / Sermón';

  @override
  String get sub_wisdomTeaching => 'Enseñanza Sapiencial';

  @override
  String get sub_prayer => 'Oración';

  @override
  String get sub_dialogue => 'Diálogo';

  @override
  String get sub_epistle => 'Epístola / Carta';

  @override
  String get sub_apocalypticDiscourse => 'Discurso Apocalíptico';

  @override
  String get sub_ceremonialSpeech => 'Discurso Ceremonial';

  @override
  String get sub_communityMemory => 'Memoria Comunitaria';

  @override
  String get sub_historicalNarrativeDesc =>
      'Relatos de acontecimientos, guerras y momentos clave de la historia';

  @override
  String get sub_personalAccountDesc =>
      'Historias personales de experiencias vividas y de fe';

  @override
  String get sub_parableDesc =>
      'Historias simbólicas que enseñan lecciones morales o espirituales';

  @override
  String get sub_originStoryDesc => 'Historias sobre cómo surgieron las cosas';

  @override
  String get sub_legendDesc =>
      'Relatos de personas notables y sus grandes hazañas';

  @override
  String get sub_visionNarrativeDesc =>
      'Relatos de visiones divinas y sueños proféticos';

  @override
  String get sub_genealogyDesc =>
      'Registros de líneas familiares y linajes ancestrales';

  @override
  String get sub_eventReportDesc =>
      'Reportes de acontecimientos recientes en la comunidad';

  @override
  String get sub_hymnDesc => 'Cantos de alabanza y adoración a Dios';

  @override
  String get sub_lamentDesc => 'Expresiones de dolor, tristeza y duelo';

  @override
  String get sub_funeralDirgeDesc =>
      'Cantos realizados durante ceremonias de duelo y sepultura';

  @override
  String get sub_victorySongDesc =>
      'Cantos que celebran triunfos y eventos alegres';

  @override
  String get sub_loveSongDesc => 'Cantos que expresan amor y devoción';

  @override
  String get sub_tauntSongDesc =>
      'Cantos de burla dirigidos a enemigos o infieles';

  @override
  String get sub_blessingDesc =>
      'Palabras que invocan favor y protección divina';

  @override
  String get sub_curseDesc =>
      'Pronunciamientos de juicio o consecuencia divina';

  @override
  String get sub_wisdomPoemDesc =>
      'Dichos y poemas que transmiten sabiduría práctica';

  @override
  String get sub_didacticPoetryDesc =>
      'Composiciones poéticas destinadas a enseñar e instruir';

  @override
  String get sub_legalCodeDesc => 'Reglas, estatutos y regulaciones de alianza';

  @override
  String get sub_ritualDesc =>
      'Formas prescritas de adoración y ceremonias sagradas';

  @override
  String get sub_procedureDesc =>
      'Orientaciones prácticas y direcciones paso a paso';

  @override
  String get sub_listInventoryDesc =>
      'Catálogos, censos y registros organizados';

  @override
  String get sub_propheticOracleDesc => 'Mensajes entregados en nombre de Dios';

  @override
  String get sub_exhortationDesc =>
      'Discursos que exhortan a la acción moral y espiritual';

  @override
  String get sub_wisdomTeachingDesc =>
      'Instrucción sobre vivir con sabiduría y rectitud';

  @override
  String get sub_prayerDesc =>
      'Palabras dirigidas a Dios en adoración o petición';

  @override
  String get sub_dialogueDesc => 'Conversaciones e intercambios entre personas';

  @override
  String get sub_epistleDesc =>
      'Mensajes escritos dirigidos a comunidades o individuos';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Revelaciones sobre los últimos tiempos y el plan de Dios';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Discursos formales para ocasiones oficiales o sagradas';

  @override
  String get sub_communityMemoryDesc =>
      'Recuerdos compartidos que preservan la identidad del grupo';

  @override
  String get register_intimate => 'Íntimo';

  @override
  String get register_casual => 'Informal';

  @override
  String get register_consultative => 'Consultivo';

  @override
  String get register_formal => 'Formal / Oficial';

  @override
  String get register_ceremonial => 'Ceremonial';

  @override
  String get register_elderAuthority => 'Anciano / Autoridad';

  @override
  String get register_religiousWorship => 'Religioso / Culto';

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
  String get locale_selectLanguage => 'Idioma';

  @override
  String get filter_all => 'Todos';

  @override
  String get filter_pending => 'Pendientes';

  @override
  String get filter_uploaded => 'Subidos';

  @override
  String get filter_needsCleaning => 'Necesita Limpieza';

  @override
  String get filter_unclassified => 'Sin clasificar';

  @override
  String get filter_missingDescription => 'Sin descripción';

  @override
  String get detail_duration => 'Duración';

  @override
  String get detail_size => 'Tamaño';

  @override
  String get detail_cleaning => 'Limpieza';

  @override
  String get detail_retry => 'Reintentar';

  @override
  String get detail_notFlagged => 'No marcado';

  @override
  String get action_flagClean => 'Marcar Limpieza';

  @override
  String get action_clearFlag => 'Quitar Marca';

  @override
  String get projectPage_recordings => 'grabaciones';

  @override
  String get projectPage_hoursRecorded => 'horas grabadas';

  @override
  String get projectPage_incomplete => 'sin ficha';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones sin ficha completa. Ver cuáles',
      one: '1 grabación sin ficha completa. Ver cuáles',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Activo';

  @override
  String get recording_paused => 'Pausado';

  @override
  String get recording_menuKeepsRecording =>
      'Puedes usar el menú mientras grabas. La grabación continúa.';

  @override
  String get recording_recording => 'Grabando';

  @override
  String get recording_tapToRecord => 'Toca para Grabar';

  @override
  String get recording_sensitivity => 'Sensibilidad';

  @override
  String get recording_sensitivityLow => 'Baja';

  @override
  String get recording_sensitivityMed => 'Media';

  @override
  String get recording_sensitivityHigh => 'Alta';

  @override
  String get recording_stopRecording => 'Detener grabación';

  @override
  String get recording_stop => 'Detener y guardar';

  @override
  String get recording_resume => 'Continuar';

  @override
  String get recording_resumeSpoken => 'Continuar grabando';

  @override
  String get recording_minimize => 'Minimizar';

  @override
  String get recording_minimizeSpoken =>
      'Minimizar. La grabación continúa mientras usas la app';

  @override
  String get recording_pause => 'Pausar';

  @override
  String get quickRecord_subtitle => 'Clasificar después';

  @override
  String get quickRecord_classifyLater => 'Clasificar después';

  @override
  String get classify_title => 'Clasificar Grabación';

  @override
  String get classify_action => 'Clasificar';

  @override
  String get classify_success => 'Grabación clasificada';

  @override
  String get classify_register => 'Registro';

  @override
  String get classify_selectRegister => 'Seleccionar registro';

  @override
  String get classify_predominantHeader => 'CLASIFICACIÓN PREDOMINANTE';

  @override
  String get classify_addAlternativeTitle =>
      '¿Ambiguo? Añadir clasificación alternativa';

  @override
  String get classify_secondaryNote =>
      'Solo la clasificación predominante cuenta para los totales de tiempo por género.';

  @override
  String get classify_secondaryGenre => 'Género secundario';

  @override
  String get classify_secondarySubcategory => 'Subcategoría secundaria';

  @override
  String get classify_secondaryRegister => 'Registro secundario';

  @override
  String get classify_clearAlternative => 'Borrar alternativa';

  @override
  String get recording_removeSecondary => 'Eliminar clasificación alternativa';

  @override
  String get recording_secondaryRemoved =>
      'Clasificación alternativa eliminada';

  @override
  String get recording_secondaryCollisionBanner =>
      'Esta grabación tiene la misma clasificación primaria y secundaria. Borra la secundaria o cambia la primaria para sincronizar.';

  @override
  String get recording_clearSecondary => 'Borrar secundaria';

  @override
  String get recording_unclassified => 'Sin clasificar';

  @override
  String get recording_unclassifiedDesc =>
      'Grabaciones pendientes de clasificación';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Contiene grabaciones que aún esperan clasificación';

  @override
  String get recording_selectMicrophone => 'Micrófono';

  @override
  String get recording_builtInMicrophone => 'Predeterminado del dispositivo';

  @override
  String get recording_micPermissionNeeded =>
      'Permite el micrófono para ver la lista.';

  @override
  String get recording_micPermissionButton => 'Permitir';

  @override
  String get recording_micPermissionDenied =>
      'El micrófono está bloqueado en los ajustes del dispositivo.';

  @override
  String get recording_noDevicesFound =>
      'No se encontró ningún micrófono. Queda el predeterminado del dispositivo.';

  @override
  String get recording_storageLowWarnTitle => 'Poco espacio';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Caben unos $minutes minutos de grabación.';
  }

  @override
  String get recording_storageRefuseTitle => 'No hay espacio para grabar';

  @override
  String get recording_storageRefuseBody =>
      'Borra del dispositivo lo que ya se envió.';

  @override
  String get recording_storageNotNow => 'Ahora no';

  @override
  String get recording_storageFree => 'Liberar espacio';

  @override
  String get recording_storageRecord => 'Grabar';

  @override
  String get recording_micBlockedTitle => 'El micrófono está bloqueado';

  @override
  String get recording_micBlockedBody =>
      'Permite el micrófono en los ajustes del dispositivo para grabar.';

  @override
  String get recording_micBlockedOpenSettings => 'Abrir ajustes';

  @override
  String get recording_storageBandTitle => 'Poco espacio.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Caben unos $minutes minutos.',
      one: 'Cabe aproximadamente 1 minuto.',
      zero: 'Cabe menos de 1 minuto.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Grabación detenida por falta de almacenamiento. Tu progreso ha sido guardado.';

  @override
  String recording_savedAt(String time) {
    return 'Guardado a las $time';
  }

  @override
  String get recording_continuedInBackground =>
      'La grabación continuó en segundo plano.';

  @override
  String get recording_cancel => 'Cancelar';

  @override
  String get recording_recoverTitle => '¿Recuperar grabación interrumpida?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Encontramos alrededor de $minutes min de audio de una sesión anterior.';
  }

  @override
  String get recording_recoverButton => 'Recuperar';

  @override
  String get recording_recoverDiscard => 'Descartar';

  @override
  String get recording_recoverFailedLastSegment =>
      'Parte del audio cerca del final no se pudo leer y fue omitido.';

  @override
  String get recording_finishFirst => 'Estás grabando. Termina primero.';

  @override
  String get recording_inProgressNotificationTitle => 'Grabación en curso';

  @override
  String get recording_inProgressNotificationBody =>
      'Toca para volver a la app';

  @override
  String get recording_finalizing => 'Finalizando grabación…';

  @override
  String get recording_combiningSegments => 'Combinando segmentos…';

  @override
  String get recording_compressingAudio => 'Comprimiendo audio…';

  @override
  String get recording_finalizationDegradedHint =>
      'La calidad del audio puede haberse reducido.';

  @override
  String get recording_notSavedTitle => 'No se pudo guardar';

  @override
  String get recording_notSavedKept =>
      'El audio quedó en «Por guardar». Puedes guardarlo desde allí.';

  @override
  String get recording_seeKept => 'Ver por guardar';

  @override
  String get recording_nothingKept => 'No se guardó ningún audio.';

  @override
  String get recording_recordAnew => 'Grabar de nuevo';

  @override
  String get recording_micRefusedWeb =>
      'El navegador no dejó usar el micrófono.';

  @override
  String get recording_micRefusedWebHint =>
      'Permite el micrófono en el candado junto a la dirección.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Este navegador no puede guardar la grabación';

  @override
  String get recording_browserCannotKeepBody =>
      'Sal de la ventana de incógnito, libera espacio en el dispositivo o usa otro navegador.';

  @override
  String get recording_finalizationFailedBody =>
      'Intentamos recuperar el audio pero no había segmentos disponibles.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'No pudimos terminar de procesar esta grabación. Queda en tus grabaciones sin guardar.';

  @override
  String get recording_finalizationErrorBack => 'Volver';

  @override
  String get recording_discardAndReturn => 'Descartar y volver';

  @override
  String get recording_savingRecording => 'Guardando';

  @override
  String get recording_processingYourAudio => 'Procesando tu audio';

  @override
  String get recording_dontCloseSaveNext =>
      'No cierres la app. La ficha se abre enseguida.';

  @override
  String get recording_stageShortFinalizing => 'FINALIZANDO';

  @override
  String get recording_stageShortCombining => 'COMBINANDO';

  @override
  String get recording_stageShortCompressing => 'COMPRIMIENDO';

  @override
  String get recording_savedQualityReduced =>
      'Guardada. El sonido puede haber perdido calidad.';

  @override
  String get recording_savingPleaseWait =>
      'Guardando la grabación. Espera un poco.';

  @override
  String get profile_defaultMicrophone => 'Micrófono';

  @override
  String get profile_systemDefault => 'Predeterminado del aparato';

  @override
  String get profile_browserDefault => 'Predeterminado del navegador';

  @override
  String get error_network =>
      'No se pudo conectar al servidor. Verifica tu conexión a internet e inténtalo de nuevo.';

  @override
  String get error_secureConnection =>
      'No se pudo establecer una conexión segura. Inténtalo más tarde.';

  @override
  String get error_timeout =>
      'La solicitud ha expirado. Verifica tu conexión e inténtalo de nuevo.';

  @override
  String get error_invalidCredentials =>
      'Correo electrónico o contraseña incorrectos. Inténtalo de nuevo.';

  @override
  String get error_userNotFound =>
      'No se encontró ninguna cuenta con ese correo electrónico.';

  @override
  String get error_accountExists =>
      'Ya existe una cuenta con este correo electrónico.';

  @override
  String get error_emailRequired => 'Por favor, ingresa tu correo electrónico.';

  @override
  String get error_passwordRequired => 'Por favor, ingresa tu contraseña.';

  @override
  String get error_sessionExpired =>
      'Tu sesión ha expirado. Inicia sesión de nuevo.';

  @override
  String get error_profileLoadFailed =>
      'No se pudo cargar tu perfil. Inténtalo de nuevo.';

  @override
  String get error_profileUpdateFailed =>
      'No se pudo actualizar tu perfil. Inténtalo de nuevo.';

  @override
  String get error_imageUploadFailed =>
      'No se pudo subir la imagen. Inténtalo de nuevo.';

  @override
  String get error_notAuthenticated =>
      'No has iniciado sesión. Inicia sesión e inténtalo de nuevo.';

  @override
  String get error_noPermission =>
      'No tienes permiso para realizar esta acción.';

  @override
  String get error_generic => 'Algo salió mal. Inténtalo más tarde.';

  @override
  String get common_close => 'Cerrar';

  @override
  String get storyteller_title => 'Narradores';

  @override
  String get storyteller_singular => 'Narrador';

  @override
  String get storyteller_addNew => 'Añadir narrador';

  @override
  String get storyteller_createTitle => 'Nuevo narrador';

  @override
  String get storyteller_editTitle => 'Editar narrador';

  @override
  String get storyteller_speakerName => 'Nombre';

  @override
  String get storyteller_sex => 'Sexo';

  @override
  String get storyteller_sexMale => 'Masculino';

  @override
  String get storyteller_sexFemale => 'Femenino';

  @override
  String get storyteller_age => 'Edad (opcional)';

  @override
  String get storyteller_location => 'Lugar (opcional)';

  @override
  String get storyteller_dialect => 'Dialecto (opcional)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Confirmo que la persona aceptó ser grabada, con un formulario firmado o su consentimiento dicho y grabado.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Antes de grabar, pida el consentimiento de la persona: un formulario firmado, o el consentimiento dicho en voz alta y grabado. Guarde ese registro con quien cuida el proyecto.';

  @override
  String get storyteller_createRequiresConnection =>
      'Crear un narrador requiere una conexión a Internet.';

  @override
  String get storyteller_deleteTitle => '¿Eliminar narrador?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'Las grabaciones de $name quedan sin narrador.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Grabaciones de $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
      zero: 'Todavía no hay grabaciones',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Eliminar narrador';

  @override
  String get storyteller_deleted => 'Narrador eliminado';

  @override
  String get storyteller_deleteFailed =>
      'No se pudo eliminar. Inténtelo de nuevo.';

  @override
  String get storyteller_selectHint => 'Elige un narrador';

  @override
  String get storyteller_required => 'Se requiere un narrador';

  @override
  String get storyteller_searchPlaceholder => 'Buscar narradores';

  @override
  String get storyteller_empty => 'Aún no hay narradores';

  @override
  String get storyteller_emptyDescription =>
      'Crea un narrador para el proyecto y asígnalo a las grabaciones.';

  @override
  String get storyteller_offlineNoCache =>
      'Sin internet. Los narradores aparecen cuando te conectes.';

  @override
  String get storyteller_searchByNameOrPlace => 'Buscar por nombre o lugar';

  @override
  String get storyteller_recent => 'Recientes';

  @override
  String get storyteller_all => 'Todos';

  @override
  String get storyteller_newOne => 'Nuevo narrador';

  @override
  String get storyteller_ageValidator => 'Escriba una edad entre 1 y 120.';

  @override
  String get storyteller_howToRecordConsent =>
      'Cómo registrar el consentimiento';

  @override
  String get storyteller_gotIt => 'Entendido';

  @override
  String get storyteller_dialectHint => 'Ej.: Kaingang de Paraná';

  @override
  String get storyteller_nameHint => 'Ej.: Dona Iraci';

  @override
  String get storyteller_ageHint => 'Ej.: 72';

  @override
  String get storyteller_locationHint => 'Ej.: Rio das Cobras';

  @override
  String get storyteller_saved => 'Narrador guardado';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age a';
  }

  @override
  String get filters_sheetTitle => 'Filtrar';

  @override
  String filters_removeFilter(String name) {
    return 'Quitar el filtro $name';
  }

  @override
  String get filters_sectionStatus => 'Estado en este dispositivo';

  @override
  String get filters_sectionStatusHint =>
      'Filtra las grabaciones que ya están en pantalla. Funciona sin conexión.';

  @override
  String get filters_sectionGenre => 'Género';

  @override
  String get filters_sectionStoryteller => 'Narrador';

  @override
  String get filters_sectionUser => 'Grabado por';

  @override
  String get filters_sectionPendency => 'Lo que el servidor dice que falta';

  @override
  String get filters_sectionPendencyHint =>
      'Pregunta al servidor qué grabaciones todavía necesitan detalles. Requiere conexión.';

  @override
  String get filter_apply => 'Aplicar';

  @override
  String get filter_reset => 'Restablecer';

  @override
  String get filter_clearAll => 'Borrar todo';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filtros',
      one: '1 filtro',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Cualquier usuario';

  @override
  String get filter_userSearchHint => 'Buscar por nombre o correo';

  @override
  String filter_userYou(String email) {
    return 'Tú · $email';
  }

  @override
  String get filter_storytellerAll => 'Cualquier narrador';

  @override
  String get filter_genreAll => 'Cualquier género';

  @override
  String get filter_pendencyAll => 'Cualquier campo';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Subcategoría de $genre';
  }

  @override
  String get filters_anySubcategory => 'Cualquiera';

  @override
  String get filters_otherStoryteller => 'Otro';

  @override
  String get filters_anyStoryteller => 'Cualquiera';

  @override
  String get filters_searchOtherStoryteller => 'Buscar otro narrador';

  @override
  String get filters_anyone => 'Cualquier persona';

  @override
  String get filters_onlyNeedsCleaning => 'Solo las marcadas para limpieza';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ver $count grabaciones',
      one: 'Ver 1 grabación',
      zero: 'Ver $count grabaciones',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Ver grabaciones';

  @override
  String get detail_recordedBy => 'Grabado por';

  @override
  String get detail_storyteller => 'Narrador';

  @override
  String get recording_unknownUser => 'Usuario desconocido';

  @override
  String get common_ok => 'Aceptar';

  @override
  String get invite_title => 'Invitar miembro';

  @override
  String get invite_roleMember => 'Miembro';

  @override
  String get invite_roleManager => 'Administrador';

  @override
  String get invite_sendInvite => 'Enviar invitación';

  @override
  String get invite_nameOrEmail => 'Nombre o correo';

  @override
  String get invite_atLeastTwo => 'Escribe al menos 2 letras.';

  @override
  String get invite_nobodyFound =>
      'Nadie con ese nombre tiene cuenta en la app.';

  @override
  String get invite_who => 'Quién';

  @override
  String get invite_change => 'Cambiar';

  @override
  String get invite_joinsAs => 'Entra como';

  @override
  String get invite_managerCan =>
      'El gestor también invita, saca del equipo y edita el proyecto.';

  @override
  String get invite_failed => 'No se pudo invitar. Inténtalo de nuevo.';

  @override
  String get invite_onlyAccounts =>
      'Solo aparece quien ya tiene cuenta en la app. Escribe al menos 2 letras.';

  @override
  String get recording_recoveryInProgress => 'Recuperando…';

  @override
  String get recording_recoveryFailed => 'Error en la recuperación';

  @override
  String get recording_recoverySessionNotFound => 'Sesión no encontrada';

  @override
  String get recording_recoveryNoAudio => 'No hay audio para recuperar';

  @override
  String get recording_recoveryConcatFailed => 'Error al unir los segmentos';

  @override
  String get a11y_startRecording => 'Iniciar grabación';

  @override
  String get a11y_createProject => 'Crear proyecto';

  @override
  String get a11y_playAudio => 'Reproducir audio';

  @override
  String get a11y_pauseAudio => 'Pausar audio';

  @override
  String get a11y_minimapScrubber =>
      'Vista general del audio. Toca o arrastra para ir a una posición.';

  @override
  String a11y_tabLabel(String label) {
    return 'Pestaña $label';
  }

  @override
  String get profile_adminBadge => 'Administra la plataforma';

  @override
  String get profile_setYourName => 'Establece tu nombre';

  @override
  String get profile_changePhoto => 'Cambiar la foto';

  @override
  String get profile_edit => 'Editar';

  @override
  String get profile_inviteAcceptFailed => 'Error al aceptar la invitación';

  @override
  String get profile_inviteDeclineFailed => 'Error al rechazar la invitación';

  @override
  String get profile_typeDeleteWord => 'ELIMINAR';

  @override
  String trim_splitError(String error) {
    return 'Error al dividir: $error';
  }

  @override
  String get error_serverFailure =>
      'El servidor no pudo completar la solicitud. Por favor, inténtalo de nuevo.';

  @override
  String get error_importNoBytes =>
      'Este archivo está vacío y no se puede importar.';

  @override
  String get error_ffmpegProcessingFailed => 'Error al procesar el audio.';

  @override
  String get error_downloadFailed => 'Error de descarga.';

  @override
  String get projectSettings_noInternet => 'Sin internet';

  @override
  String get projectSettings_noInternetDescription =>
      'El proyecto se abre cuando vuelva internet.';

  @override
  String get recording_noAudioAvailable => 'No hay audio disponible';

  @override
  String get recording_noPendingUploads => 'No hay cargas pendientes';

  @override
  String get recording_uploadQueue => 'Cola de subida';

  @override
  String get recording_previewSelection => 'Vista previa de la selección';

  @override
  String get recording_stopPreview => 'Detener vista previa';

  @override
  String get recording_audioLoadFailed => 'Error al cargar el audio';

  @override
  String get status_offlineNotice =>
      'Sin internet. El envío continúa cuando vuelva.';

  @override
  String get status_noProject => 'Sin proyecto asignado.';

  @override
  String get status_noProjectSubtitle =>
      'Aún no has sido añadido a ningún proyecto. Contacta con tu administrador y espera a ser asignado.';

  @override
  String get a11y_recordingInProgress => 'Grabación en curso, toca para pausar';

  @override
  String get a11y_recordingPaused => 'Grabación en pausa, toca para reanudar';

  @override
  String get recording_audioFileNotFound => 'Archivo de audio no encontrado';

  @override
  String trim_segmentRemoved(int index) {
    return 'Segmento $index — eliminado';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Segmento $index de $total';
  }

  @override
  String get recovery_interruptedTitle => 'Grabaciones interrumpidas';

  @override
  String recovery_startedAt(String time) {
    return 'Iniciada a las $time';
  }

  @override
  String get recovery_resume => 'Continuar';

  @override
  String get recovery_save => 'Guardar';

  @override
  String get recovery_discard => 'Descartar';

  @override
  String get recovery_confirmDiscardTitle => '¿Descartar grabación?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return 'Se eliminarán permanentemente $duration de audio.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones interrumpidas — toca para continuar',
      one: '1 grabación interrumpida — toca para continuar',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones sin guardar',
      one: '1 grabación sin guardar',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Última · $duration · $time';
  }

  @override
  String get recovery_review => 'Revisar';

  @override
  String get recovery_unsavedTitle => 'Grabaciones sin guardar';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones para revisar',
      one: '1 grabación para revisar',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Descartar todas';

  @override
  String get recovery_discardAllTitle => '¿Descartar todas las grabaciones?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones se eliminarán permanentemente.',
      one: '1 grabación se eliminará permanentemente.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'NUEVO';

  @override
  String get recovery_mostRecent => 'Más reciente';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Grabación $number';
  }

  @override
  String get format_yesterday => 'Ayer';

  @override
  String get recovery_backToList => 'Ahora no';

  @override
  String get upload_inProgressNotificationTitle => 'Subiendo grabación';

  @override
  String get upload_inProgressNotificationBody =>
      'Enviando audio en segundo plano';

  @override
  String get upload_completeNotificationTitle => 'Subida completada';

  @override
  String get upload_failedNotificationTitle => 'Subida fallida';

  @override
  String get liveActivity_recordingStatus => 'Grabando';

  @override
  String get liveActivity_uploadingStatus => 'Subiendo';

  @override
  String get recording_completeFicha => 'Completar ficha';

  @override
  String get recording_completeFichaTitle => 'Completa la ficha';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Quedan $count campos por completar. Puedes llenarlos ahora o volver más tarde.',
      one:
          'Queda 1 campo por completar. Puedes llenarlo ahora o volver más tarde.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Empezar';

  @override
  String get recording_completeFichaContinue => 'Continuar';

  @override
  String get recording_pendencyClassification => 'Sin clasificar';

  @override
  String get recording_pendencyClassificationContext =>
      'El género y el registro indican qué tipo de historia es esta.';

  @override
  String get recording_pendencyDescription => 'Descripción demasiado corta';

  @override
  String get recording_pendencyDescriptionContext =>
      'Unas palabras sobre lo que ocurre en la grabación.';

  @override
  String get recording_pendencyStoryteller => 'Sin narrador';

  @override
  String get recording_pendencyStorytellerContext =>
      'Quién cuenta esta historia.';

  @override
  String get trim_excludeRange => 'Excluir tramo';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'El servidor rechazó el audio editado ($reason). El audio anterior sigue publicado.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'El servidor rechazó el audio editado. El audio anterior sigue publicado.';

  @override
  String get recording_uploadRefusedMessage =>
      'Se rechazó el envío. Puedes intentarlo de nuevo.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'el audio no llegó al servidor';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'el tamaño del audio no coincide con el registrado';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'el contenido del audio llegó distinto de lo enviado';

  @override
  String get recordings_viewAll => 'Todo';

  @override
  String get recordings_viewMissing => 'Falta algo';

  @override
  String recordings_viewMissingCount(int count) {
    return 'Falta algo · $count';
  }

  @override
  String get recordings_viewWaiting => 'Esperando';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Esperando · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count esperando envío',
      one: '$count esperando envío',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Reintentar todos';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown de $total grabaciones',
      one: '$shown de 1 grabación',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filtro activado: $list. Cambiar';
  }

  @override
  String get recordings_filterCleaning => 'marcadas para limpieza';

  @override
  String recordings_missingLine(String list) {
    return 'Falta: $list';
  }

  @override
  String get recordings_missingGenre => 'género';

  @override
  String get recordings_missingRegister => 'cómo fue el habla';

  @override
  String get recordings_missingStoryteller => 'narrador';

  @override
  String get recordings_missingDescription => 'descripción';

  @override
  String get recordings_missingOffline =>
      'Necesita internet para ver lo que falta.';

  @override
  String get recordings_missingFailed => 'No se pudo ver lo que falta ahora.';

  @override
  String get recordings_seeAll => 'Ver todo';

  @override
  String get recordings_missingRest => 'Necesita internet para ver el resto.';

  @override
  String get recordings_missingFailedRest => 'No se pudo ver el resto ahora.';

  @override
  String get profile_leavePendingTitle =>
      'Todavía hay grabaciones en este dispositivo';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count grabaciones aún no se han enviado. Se quedan guardadas aquí y solo siguen cuando vuelvas a entrar en este dispositivo.',
      one:
          '1 grabación aún no se ha enviado. Se queda guardada aquí y solo sigue cuando vuelvas a entrar en este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count grabaciones aún no se han guardado. Se quedan aquí y solo siguen cuando vuelvas a entrar en este dispositivo.',
      one:
          '1 grabación aún no se ha guardado. Se queda aquí y solo sigue cuando vuelvas a entrar en este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent grabaciones aún no se han enviado',
      one: '1 grabación aún no se ha enviado',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved no se han guardado',
      one: '1 no se ha guardado',
    );
    return '$_temp0 y $_temp1. Se quedan aquí y solo siguen cuando vuelvas a entrar en este dispositivo.';
  }

  @override
  String get profile_leaveAnyway => 'Salir de todos modos';

  @override
  String get paraSalvar_mostRecent => 'la más reciente';

  @override
  String get paraSalvar_continue => 'Continuar grabando';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'Por guardar';

  @override
  String get paraSalvar_sentence =>
      'Se quedan en este dispositivo hasta que digas quién las contó.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Se quedan en este navegador hasta que digas quién las contó.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Descartar las $count grabaciones?',
      one: '¿Descartar la grabación?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'No se puede deshacer.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones descartadas',
      one: 'Grabación descartada',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'Acerca de';

  @override
  String get recording_fileDetails => 'Detalles del archivo';

  @override
  String get recording_recordedOn => 'Grabado el';

  @override
  String get recording_part => 'Parte';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index de $count';
  }

  @override
  String get recording_splitOrigin => 'Dividida de';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'También clasificada como $classification';
  }

  @override
  String get recording_secondClassification => 'Otra clasificación';

  @override
  String get recording_secondChange => 'Cambiar';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Además de $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Subcategoría';

  @override
  String get recording_spaceKeyHint => 'Barra espaciadora: escuchar o pausar';

  @override
  String get recording_needsTitle => 'Falta';

  @override
  String get recording_needNameTaken =>
      'Ya existe una grabación con ese nombre.';

  @override
  String get recording_needDescriptionShort =>
      'Escribe un poco más en la descripción para enviarla.';

  @override
  String get recording_needSendStopped =>
      'El envío se detuvo después de varios intentos.';

  @override
  String get recording_needAudioRefused => 'El proyecto no aceptó el audio.';

  @override
  String get recording_needEditedAudioRefused =>
      'El proyecto no aceptó el audio editado. El anterior sigue en el proyecto.';

  @override
  String get recording_needAudioGone =>
      'El audio de esta grabación ya no está en este dispositivo.';

  @override
  String get recording_needSecondaryEqual =>
      'La otra clasificación es igual a la principal.';

  @override
  String get recording_needDetailsNotSent =>
      'El cambio en los detalles no se envió.';

  @override
  String get recording_needRename => 'Cambiar el nombre';

  @override
  String get recording_needWriteDescription => 'Escribir descripción';

  @override
  String get recording_needRemoveSecondary => 'Quitar la otra';

  @override
  String get recording_needEditAgain => 'Editar de nuevo';

  @override
  String get recording_fichaIncomplete => 'Ficha incompleta';

  @override
  String get recording_fichaSign => 'Ficha';
}
