// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Accueil';

  @override
  String get nav_record => 'Enregistrer';

  @override
  String get nav_recordings => 'Enregistrements';

  @override
  String get nav_projects => 'Projets';

  @override
  String get nav_profile => 'Profil';

  @override
  String get common_cancel => 'Annuler';

  @override
  String get common_resume => 'Reprendre';

  @override
  String get common_undo => 'Annuler';

  @override
  String get common_undoFailed => 'Impossible d’annuler.';

  @override
  String get common_undoKept =>
      'L’enregistrement est revenu. Il est dans « À enregistrer ».';

  @override
  String get common_back => 'Retour';

  @override
  String get common_discard => 'Ignorer';

  @override
  String get common_save => 'Enregistrer';

  @override
  String get common_delete => 'Supprimer';

  @override
  String get common_remove => 'Retirer';

  @override
  String get common_continue => 'Continuer';

  @override
  String get common_next => 'Suivant';

  @override
  String get common_retry => 'Réessayer';

  @override
  String get projectHours_noInternetDescription =>
      'Les heures apparaîtront au retour d\'internet.';

  @override
  String get projectHours_loadFailed => 'Impossible de charger les heures.';

  @override
  String get projectHours_title => 'Heures par sous-catégorie';

  @override
  String get projectHours_lead =>
      'Ce qui a déjà été enregistré pour chaque type d\'histoire.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'Aucun enregistrement pour l\'instant';

  @override
  String get common_move => 'Déplacer';

  @override
  String get common_invite => 'Inviter';

  @override
  String get common_download => 'Télécharger';

  @override
  String get common_clear => 'Effacer';

  @override
  String get common_untitled => 'Sans titre';

  @override
  String get common_loading => 'Chargement';

  @override
  String get common_updating => 'Mise à jour';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Préservez les voix. Partagez les histoires.';

  @override
  String get auth_welcomeBack => 'Content de vous revoir';

  @override
  String get auth_signInSubtitle =>
      'Connectez-vous pour continuer à collecter des histoires.';

  @override
  String get auth_failCredentialsTitle => 'E-mail ou mot de passe incorrect.';

  @override
  String get auth_failCredentialsBody => 'Veuillez réessayer.';

  @override
  String get auth_failNetworkTitle => 'Impossible de joindre le serveur.';

  @override
  String get auth_failNetworkBody =>
      'Vérifiez votre connexion internet et réessayez.';

  @override
  String get auth_failTimeoutTitle => 'La requête a expiré.';

  @override
  String get auth_failTimeoutBody => 'Vérifiez votre connexion et réessayez.';

  @override
  String get auth_failOtherTitle => 'Une erreur est survenue.';

  @override
  String get auth_failOtherBody => 'Veuillez réessayer plus tard.';

  @override
  String get auth_failSignupTitle => 'Impossible de créer votre compte.';

  @override
  String get auth_failSignupBody => 'Vérifiez vos informations et réessayez.';

  @override
  String get auth_failAccountExistsTitle =>
      'Un compte existe déjà avec cette adresse e-mail.';

  @override
  String get auth_signUpSubtitle => 'Rejoignez les collecteurs d\'histoires.';

  @override
  String get auth_backToSignIn => 'Retour à la connexion';

  @override
  String get auth_emailLabel => 'E-mail';

  @override
  String get auth_emailHint => 'votre@email.com';

  @override
  String get auth_emailRequired => 'Veuillez entrer votre e-mail.';

  @override
  String get auth_emailInvalid => 'Veuillez entrer un e-mail valide.';

  @override
  String get auth_passwordLabel => 'Mot de passe';

  @override
  String get auth_passwordHint => 'Au moins 8 caractères';

  @override
  String get auth_passwordRequired => 'Veuillez entrer votre mot de passe.';

  @override
  String get auth_passwordTooShort => 'Au moins 8 caractères.';

  @override
  String get auth_showPassword => 'Afficher';

  @override
  String get auth_hidePassword => 'Masquer';

  @override
  String get auth_showPasswordLabel => 'Afficher le mot de passe';

  @override
  String get auth_hidePasswordLabel => 'Masquer le mot de passe';

  @override
  String get auth_nameLabel => 'Nom';

  @override
  String get auth_nameHint => 'Votre nom';

  @override
  String get auth_nameRequired => 'Veuillez entrer votre nom d\'affichage.';

  @override
  String get auth_signIn => 'Se Connecter';

  @override
  String get auth_signingIn => 'Connexion…';

  @override
  String get auth_createAccount => 'Créer un compte';

  @override
  String get auth_creatingAccount => 'Création du compte…';

  @override
  String get auth_haveAccountSignIn => 'Déjà un compte ? Se connecter';

  @override
  String get auth_forgotPassword => 'Mot de passe oublié';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Nous vous enverrons un lien par e-mail.';

  @override
  String get auth_sendResetLink => 'Envoyer le lien';

  @override
  String get auth_sending => 'Envoi en cours…';

  @override
  String get auth_saving => 'Enregistrement…';

  @override
  String get auth_checkYourEmail => 'Vérifiez votre e-mail';

  @override
  String auth_resetEmailSent(String email) {
    return 'Nous avons envoyé un lien à $email.';
  }

  @override
  String get auth_resendEmail => 'Renvoyer';

  @override
  String get auth_newPassword => 'Nouveau mot de passe';

  @override
  String get auth_resetPasswordSubtitle =>
      'Choisissez le mot de passe que vous utiliserez pour vous connecter.';

  @override
  String get auth_resetPasswordButton => 'Enregistrer le mot de passe';

  @override
  String get auth_resetSuccess =>
      'Connectez-vous maintenant avec le nouveau mot de passe.';

  @override
  String get auth_passwordChanged => 'Mot de passe changé';

  @override
  String get auth_invalidResetLink => 'Ce lien n\'est plus valable';

  @override
  String get auth_invalidResetLinkMessage =>
      'Il a expiré ou a déjà été utilisé.';

  @override
  String get auth_requestNewLink => 'Demander un autre lien';

  @override
  String get auth_deadLinkSign => 'Ça n\'a pas marché';

  @override
  String get home_switchProject => 'Changer de projet';

  @override
  String home_switchProjectNamed(String name) {
    return 'Projet $name. Changer de projet';
  }

  @override
  String profile_openFor(String name) {
    return 'Profil de $name';
  }

  @override
  String get home_genres => 'Genres';

  @override
  String get home_latestRecordings => 'Derniers enregistrements';

  @override
  String get home_seeAll => 'Tout voir';

  @override
  String get home_tableRecording => 'Enregistrement';

  @override
  String get home_tableWhen => 'Quand';

  @override
  String get home_tableState => 'État';

  @override
  String get home_inviteAsMember => 'Invitation à rejoindre en tant que membre';

  @override
  String get home_inviteAsManager =>
      'Invitation à rejoindre en tant que gestionnaire';

  @override
  String get home_needsDoing => 'À faire';

  @override
  String get home_toSave => 'à enregistrer';

  @override
  String get home_notSent => 'non envoyé';

  @override
  String get home_notFinished => 'envoi non terminé';

  @override
  String get home_resolve => 'Résoudre';

  @override
  String get home_incomplete => 'sans fiche complète';

  @override
  String get home_complete => 'Compléter';

  @override
  String get home_offline =>
      'Pas d\'internet. Ce que vous enregistrez reste ici.';

  @override
  String home_waitingInternet(int count) {
    return '$count en attente d\'internet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count en attente du Wi-Fi';
  }

  @override
  String get home_loadFailed => 'Impossible de charger le projet.';

  @override
  String get home_noProject => 'Vous n\'êtes pas encore dans un projet';

  @override
  String get home_noProjectAskInvite =>
      'Demandez à la personne qui gère le projet de vous inviter.';

  @override
  String get home_noProjectAcceptInvite =>
      'Acceptez l\'invitation pour commencer.';

  @override
  String get home_noProjectCreateOrAsk =>
      'Créez un projet ou demandez une invitation.';

  @override
  String get nav_recordOffNoProject =>
      'Enregistrer, désactivé : vous n\'êtes pas encore dans un projet';

  @override
  String nav_recordingBand(String time) {
    return 'Enregistrement · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours heures, ',
      one: '1 heure, ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
      zero: '0 minute',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '1 seconde',
      zero: '0 seconde',
    );
    return 'Enregistrement, $_temp0$_temp1 et $_temp2. Revenir à l\'enregistrement';
  }

  @override
  String get nav_recordingDiscSpoken =>
      'Enregistrement. Revenir à l\'enregistrement';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '$count heure',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours et $minutes';
  }

  @override
  String get home_noGenres => 'Ce projet n’a pas encore de genres.';

  @override
  String get stats_recordings => 'enregistrements';

  @override
  String get stats_recorded => 'enregistré';

  @override
  String get stats_members => 'membres';

  @override
  String get project_switchTitle => 'Changer de Projet';

  @override
  String get project_viewProject => 'Voir le projet';

  @override
  String get project_viewProjectHint => 'Narrateurs, équipe et chiffres';

  @override
  String get project_projects => 'Projets';

  @override
  String get project_subtitle => 'Gérez vos collections';

  @override
  String get project_noProjectsTitle => 'Aucun projet pour le moment';

  @override
  String get project_noProjectsSubtitle =>
      'Créez votre premier projet pour commencer à collecter des histoires orales.';

  @override
  String get project_newProject => 'Nouveau Projet';

  @override
  String get project_projectNameRequired => 'Saisissez le nom du projet.';

  @override
  String get project_description => 'Description';

  @override
  String get project_descriptionHint => 'Sujet de ce projet';

  @override
  String get project_language => 'Langue';

  @override
  String get project_selectLanguage => 'Choisir la langue';

  @override
  String get project_createProject => 'Créer le Projet';

  @override
  String get project_languageRequired => 'Choisissez la langue du projet.';

  @override
  String get project_created => 'Projet créé';

  @override
  String get project_selectLanguageTitle => 'Langue';

  @override
  String get project_addLanguageTitle => 'Nouvelle langue';

  @override
  String get project_addLanguageSubtitle =>
      'Vous n\'avez pas trouvé la langue ? Saisissez le nom et le code.';

  @override
  String get project_languageName => 'Nom';

  @override
  String get project_languageNameRequired => 'Saisissez le nom de la langue.';

  @override
  String get project_languageCode => 'Code';

  @override
  String get project_languageCodeHint => 'Ex. : kos';

  @override
  String get project_languageCodeHelp => 'De 1 à 3 lettres.';

  @override
  String get project_languageCodeRequired => 'Saisissez le code.';

  @override
  String get project_languageCodeTooLong => 'Le code a de 1 à 3 lettres.';

  @override
  String get project_addLanguage => 'Ajouter';

  @override
  String get project_noLanguagesFound => 'Aucune langue portant ce nom.';

  @override
  String get project_addNewLanguage => 'Ajouter une autre langue';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Ajouter «$query»';
  }

  @override
  String get project_searchLanguages => 'Rechercher une langue';

  @override
  String get projectSettings_updated => 'Projet mis à jour';

  @override
  String get projectSettings_edit => 'Modifier';

  @override
  String get projectSettings_editTitle => 'Modifier le projet';

  @override
  String get projectSettings_saveFailed =>
      'Enregistrement impossible. Réessayez.';

  @override
  String get projectSettings_team => 'Équipe';

  @override
  String get projectSettings_takeOutTitle => 'Retirer de l’équipe ?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name ne verra plus le projet.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name ne fait plus partie de l’équipe';
  }

  @override
  String get projectSettings_takeOutFailed => 'Retrait impossible. Réessayez.';

  @override
  String get projectSettings_teamEmpty =>
      'Il n’y a encore personne dans l’équipe.';

  @override
  String get projectSettings_teamOffline =>
      'Pas d’internet. L’équipe apparaît dès que vous êtes connecté.';

  @override
  String get projectSettings_teamLoadFailed =>
      'Impossible de charger l’équipe.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (vous)';
  }

  @override
  String get projectSettings_takeOut => 'Retirer';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Retirer $name de l’équipe';
  }

  @override
  String get projectSettings_inviteSent => 'Invitation envoyée avec succès';

  @override
  String get recording_selectGenre => 'Sélectionner le Genre';

  @override
  String get recording_selectRegisterSubtitle =>
      'Choisissez le registre de parole';

  @override
  String get recording_recordingStepSubtitle => 'Capturez votre histoire';

  @override
  String get recording_reviewStep => 'Réviser l\'Enregistrement';

  @override
  String get recording_reviewStepSubtitle => 'Écoutez et sauvegardez';

  @override
  String get recording_noSubcategories => 'Aucune sous-catégorie disponible';

  @override
  String get recording_titleHint => 'Titre de l\'enregistrement';

  @override
  String get recording_descriptionHint => 'Décrivez cet enregistrement';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Décrivez cet enregistrement en au moins $count caractères';
  }

  @override
  String get recording_titleRequired => 'Le titre ne peut pas être vide';

  @override
  String get recording_title => 'Titre';

  @override
  String get recording_description => 'Description';

  @override
  String get recording_editDetails => 'Modifier les détails';

  @override
  String get recording_editAudio => 'Modifier l\'audio';

  @override
  String get recording_name => 'Nom';

  @override
  String recording_narratorChange(String name) {
    return 'Narrateur : $name. Changer';
  }

  @override
  String get recording_descriptionPlaceholder =>
      'De quoi parle cet enregistrement';

  @override
  String get recording_nameTaken =>
      'Un enregistrement porte déjà ce nom. Choisissez-en un autre.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Écrivez-en un peu plus pour envoyer.';

  @override
  String get recording_detailsSaved => 'Détails enregistrés';

  @override
  String get recording_saveRecording => 'Sauvegarder l\'Enregistrement';

  @override
  String get recording_discard => 'Abandonner';

  @override
  String get recording_discardTitle => 'Abandonner l\'Enregistrement ?';

  @override
  String get recording_discardMessage =>
      'Cet enregistrement sera définitivement supprimé.';

  @override
  String get recording_saved => 'Enregistrement sauvegardé';

  @override
  String get saveForm_whoTold => 'Qui l\'a raconté ?';

  @override
  String get saveForm_discard => 'Supprimer l\'enregistrement';

  @override
  String get saveForm_discarded => 'Enregistrement supprimé';

  @override
  String get recording_newPartDiscarded => 'Nouvelle partie supprimée';

  @override
  String get saveForm_later => 'Plus tard';

  @override
  String get saveForm_laterSpoken =>
      'Plus tard. L\'enregistrement reste dans «à enregistrer»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'au moins $count lettres';
  }

  @override
  String get saveForm_theRecording => 'L\'enregistrement';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Enregistré $when';
  }

  @override
  String get saveForm_saveAndSend => 'Enregistrer et envoyer';

  @override
  String get saveForm_sendsToProject =>
      'Une fois enregistré, il part directement au projet.';

  @override
  String get saveForm_closeTabHint =>
      'Si vous fermez l’onglet, vous reprenez plus tard dans Enregistrements.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'L’envoi s’est arrêté à $percent %. L’audio est gardé dans ce navigateur.';
  }

  @override
  String get saveForm_sendDiscarded => 'Envoi abandonné';

  @override
  String get saveForm_savedAndSent => 'Enregistrement sauvegardé et envoyé';

  @override
  String get saveForm_titleTaken =>
      'Un enregistrement porte déjà ce nom. Choisissez-en un autre.';

  @override
  String get saveForm_genre => 'Genre';

  @override
  String get saveForm_speech => 'Comment était la parole';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Sous-catégorie de $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Sans le classement complet, l’enregistrement reste dans « À compléter » jusqu’à ce que vous le complétiez.';

  @override
  String get saveForm_titleOptional => 'Titre (facultatif)';

  @override
  String get saveForm_laterWebSpoken =>
      'Plus tard. L\'enregistrement reste dans «à enregistrer», dans ce navigateur';

  @override
  String get saveForm_other => 'Autre';

  @override
  String get saveForm_otherPerson => 'Choisir une autre personne';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get saveForm_recordedNow => 'enregistrée à l\'instant';

  @override
  String saveForm_keptWhen(String when) {
    return 'gardée $when';
  }

  @override
  String get saveForm_whatAbout => 'De quoi ça parle ?';

  @override
  String get saveForm_whatAboutRecording => 'De quoi parle l\'enregistrement ?';

  @override
  String get saveForm_aboutExample =>
      'Ex. : Seu Joaquim se souvient du déménagement du village.';

  @override
  String get recording_fichaComplete => 'Fiche complète';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Il ne manque que cela à la fiche.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'Quel genre ?';

  @override
  String saveForm_whatKind(String genre) {
    return 'Quel type de $genre ?';
  }

  @override
  String get saveForm_howWasSpeech => 'Comment était la parole ?';

  @override
  String get saveForm_saved => 'Enregistrée';

  @override
  String get saveForm_laterSavedSpoken =>
      'Plus tard. L\'enregistrement est déjà sauvegardé et attend dans «À compléter»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Au moins $count lettres.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'encore $count lettres',
      one: 'encore 1 lettre',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Envoi de l\'enregistrement…';

  @override
  String recording_uploadFailed(String error) {
    return 'Échec de l\'envoi : $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Arrêter';

  @override
  String get recording_notFound => 'Enregistrement introuvable';

  @override
  String get recording_gone => 'Cet enregistrement n\'est plus là.';

  @override
  String get recording_seeRecordings => 'Voir les enregistrements';

  @override
  String get recording_splitRecording => 'Modifier l\'Enregistrement';

  @override
  String get recording_moveCategory => 'Déplacer la Catégorie';

  @override
  String get recording_downloadAudio => 'Télécharger l\'Audio';

  @override
  String get recording_downloadAudioMessage =>
      'Le fichier audio n\'est pas stocké sur cet appareil. Voulez-vous le télécharger pour le découper ?';

  @override
  String get recording_downloadBeforeCutTitle => 'Téléchargez avant de couper';

  @override
  String get recording_notOnThisDevice =>
      'Cet enregistrement n\'est pas sur cet appareil.';

  @override
  String get common_notNow => 'Pas maintenant';

  @override
  String get recording_audioNotAvailable => 'Fichier audio non disponible';

  @override
  String get recording_deleteTitle => 'Supprimer l\'Enregistrement';

  @override
  String get recording_deleteMessage =>
      'Cela supprimera définitivement cet enregistrement de votre appareil. S\'il a été téléversé, il sera également supprimé du serveur. Cette action est irréversible.';

  @override
  String get recording_deleteNoPermission =>
      'Vous n\'avez pas la permission de supprimer cet enregistrement';

  @override
  String get recording_deleteFailed =>
      'Échec de la suppression de l\'enregistrement';

  @override
  String get recording_deleteEverywhereTitle => 'Supprimer de partout ?';

  @override
  String get recording_deleteEverywhereMessage => 'C\'est irréversible.';

  @override
  String get recording_deleted => 'Enregistrement supprimé';

  @override
  String get recording_deleteFailedLocal =>
      'Échec de la suppression du serveur. Suppression locale.';

  @override
  String get recording_cleaningStatusFailed =>
      'Échec de la mise à jour du statut de nettoyage sur le serveur';

  @override
  String get recording_savedOnDeviceOnly =>
      'Enregistré sur cet appareil — le serveur n\'a pas encore reçu cette modification. Elle sera envoyée toute seule au retour de la connexion.';

  @override
  String get recording_updateNoPermission =>
      'Vous n\'avez pas la permission de mettre à jour cet enregistrement';

  @override
  String get recording_moveNoPermission =>
      'Vous n\'avez pas la permission de déplacer cet enregistrement';

  @override
  String get recording_movedSuccess => 'Enregistrement déplacé avec succès';

  @override
  String get recording_updateFailed => 'Échec de la mise à jour sur le serveur';

  @override
  String get recording_exportAudio => 'Exporter l\'audio';

  @override
  String get recording_exportShareFailed => 'Échec du partage du fichier audio';

  @override
  String get recording_replaceAudio => 'Remplacer l\'audio';

  @override
  String get recording_menuDownloadAudio => 'Télécharger l\'audio';

  @override
  String get recording_menuReplaceAudio => 'Changer l\'audio';

  @override
  String get recording_menuMarkCleaning => 'Marquer pour nettoyage';

  @override
  String get recording_menuUnmarkCleaning => 'Retirer la marque de nettoyage';

  @override
  String get recording_downloadingAudio => 'Téléchargement de l\'audio';

  @override
  String get recording_downloadAudioFailed =>
      'Impossible de télécharger l\'audio. Réessayez.';

  @override
  String get recording_downloadNeedsInternet =>
      'Il faut internet pour télécharger l\'audio.';

  @override
  String get recording_markedForCleaning => 'Marquée pour nettoyage';

  @override
  String get recording_replaceTitle => 'Remplacer l\'audio ?';

  @override
  String get recording_replaceMessage =>
      'L\'audio actuel sera déplacé dans une corbeille de 24 heures et remplacé par le fichier que vous choisissez. Seuls les fichiers audio au même format que l\'original peuvent être utilisés.';

  @override
  String get recording_replaceReuploadNotice =>
      'Cet enregistrement a déjà été envoyé. Le nouveau fichier l\'écrasera sur le serveur.';

  @override
  String get recording_replaceConfirm => 'Remplacer';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Choisissez un fichier $format, comme l\'original.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'Impossible de lire le fichier audio sélectionné';

  @override
  String get recording_replaceSuccess => 'Audio remplacé';

  @override
  String get recording_replaceForGoodTitle => 'Remplacer l\'audio ?';

  @override
  String get recording_replaceForGoodMessage =>
      'L\'audio du projet est remplacé par le fichier que vous choisissez. C\'est irréversible.';

  @override
  String get recording_replaceForGoodConfirm => 'Remplacer';

  @override
  String get recording_replaceFailed => 'Échec du remplacement de l\'audio';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Le remplacement audio n\'est pas disponible dans l\'application web';

  @override
  String get recordings_title => 'Enregistrements';

  @override
  String get recordings_searchHint => 'Rechercher';

  @override
  String get recordings_importAudio => 'Importer un audio';

  @override
  String get recordings_filterIdle =>
      'Filtrer par genre, conteur ou auteur de l\'enregistrement';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filtrer, $count filtres actifs',
      one: 'Filtrer, 1 filtre actif',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Sélectionnez un projet';

  @override
  String get recordings_selectProjectSubtitle =>
      'Choisissez un projet pour voir ses enregistrements';

  @override
  String get recordings_chooseProject => 'Choisir un projet';

  @override
  String get recordings_noRecordings => 'Aucun enregistrement pour le moment';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Appuyez sur le micro pour enregistrer votre première histoire, ou importez un fichier audio.';

  @override
  String get recordings_import => 'Importer';

  @override
  String get recordings_emptyProjectTitle =>
      'Aucun enregistrement dans ce projet pour le moment.';

  @override
  String get recordings_emptyProjectHint =>
      'Enregistrez ou faites glisser un audio sur cet écran.';

  @override
  String get recordings_offlineFilterTitle => 'Indisponible hors ligne';

  @override
  String get recordings_offlineFilterDescription =>
      'C\'est le serveur qui détermine quels enregistrements manquent encore de détails. Reconnectez-vous pour les voir, ou retirez le filtre pour parcourir tout ce qui se trouve sur cet appareil.';

  @override
  String get recordings_filterErrorTitle =>
      'Vérification impossible pour l\'instant';

  @override
  String get recordings_filterErrorDescription =>
      'Le serveur n\'a pas répondu : impossible de dire quels enregistrements manquent encore de détails. Réessayez, ou retirez le filtre pour parcourir tout ce qui se trouve sur cet appareil.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
      zero: 'Aucun enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'Sur l\'appareil';

  @override
  String get sendState_sending => 'Envoi en cours';

  @override
  String get sendState_sent => 'Envoyée';

  @override
  String get sendState_missingDetails => 'Fiche incomplète';

  @override
  String get sendState_paused => 'En pause';

  @override
  String get sendState_pausedWhileRecording =>
      'En pause pendant que vous enregistrez';

  @override
  String get common_moreActions => 'Plus d’actions';

  @override
  String get recordings_noStoryteller => 'Sans conteur';

  @override
  String get when_now => 'maintenant';

  @override
  String when_minutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String when_hoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String get when_today => 'aujourd\'hui';

  @override
  String get when_yesterday => 'hier';

  @override
  String get sendState_needsYou => 'Besoin de vous';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Envoi en cours $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Cet enregistrement ne peut pas être envoyé tant que vous n\'ajoutez pas une description plus longue.';

  @override
  String get recording_uploadExhaustedMessage =>
      'L\'envoi s\'est arrêté après plusieurs tentatives. Vous pouvez réessayer.';

  @override
  String get recording_uploadStoppedNoNetwork =>
      'Il n\'y avait pas d\'internet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'Le projet n\'a pas permis de l\'envoyer.';

  @override
  String get recording_fileMissingMessage =>
      'Le fichier audio de cet enregistrement n\'est plus sur cet appareil, il ne peut donc pas être envoyé.';

  @override
  String get recording_duplicateTitleTitle => 'Nom déjà utilisé';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Un audio nommé « $title » existe déjà dans ce projet. Choisissez un autre nom.';
  }

  @override
  String get recordings_retryFailedUploads => 'Relancer les téléversements';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements remis dans la file de téléversement',
      one: '1 enregistrement remis dans la file de téléversement',
      zero: 'Aucun téléversement à relancer',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed =>
      'Impossible de remettre les téléversements dans la file';

  @override
  String get trim_title => 'Modifier l\'Enregistrement';

  @override
  String get trim_notFound => 'Enregistrement introuvable';

  @override
  String get trim_opening => 'Ouverture de l\'audio';

  @override
  String get trim_openFailed =>
      'Impossible d\'ouvrir l\'audio de cet enregistrement.';

  @override
  String get trim_leaveQuestion => 'Quitter sans enregistrer ?';

  @override
  String get trim_leaveBody => 'La coupe que vous avez faite sera perdue.';

  @override
  String get trim_leaveAction => 'Quitter sans enregistrer';

  @override
  String get trim_saving => 'Enregistrement';

  @override
  String get trim_savingCut => 'Enregistrement de la coupe';

  @override
  String get trim_audioUrlNotAvailable =>
      'L\'audio de cet enregistrement n\'est pas encore disponible.';

  @override
  String get trim_localNotAvailable =>
      'Fichier audio local non disponible. Téléchargez l\'enregistrement d\'abord.';

  @override
  String get trim_atLeastOneSegment =>
      'Une partie de l\'enregistrement doit rester.';

  @override
  String get trim_segments => 'Segments';

  @override
  String get trim_restoreAll => 'Tout restaurer';

  @override
  String get trim_instructions =>
      'Appuyez sur la forme d\'onde ci-dessus pour placer\ndes marqueurs de division et diviser cet enregistrement';

  @override
  String get trim_splitting => 'Découpage';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sauvegarder $count segments',
      one: 'Sauvegarder 1 segment',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Ajoutez d\'abord des divisions';

  @override
  String get trim_applyBoost => 'Appliquer le volume';

  @override
  String get trim_boostApplied => 'Volume appliqué';

  @override
  String trim_savedSegments(int kept, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: 's sauvegardés',
      one: ' sauvegardé',
    );
    return '$kept segment$_temp0, $removed supprimé(s)';
  }

  @override
  String trim_splitInto(int count) {
    return 'Diviser en $count enregistrements';
  }

  @override
  String get trim_saveChoiceBody =>
      'Seul « Enregistrer comme nouvel enregistrement » conserve l\'enregistrement original.';

  @override
  String get trim_keepSegmentsSeparate => 'Garder les segments séparés';

  @override
  String get trim_saveAsNewRecording =>
      'Enregistrer comme nouvel enregistrement';

  @override
  String get trim_removeStretch => 'Supprimer le passage';

  @override
  String get trim_savedAsNewRecording =>
      'Enregistré comme nouvel enregistrement';

  @override
  String get trim_cutSaved => 'Coupe enregistrée';

  @override
  String get trim_volumeAdjusted => 'Volume ajusté';

  @override
  String get trim_saveCutTitle => 'Enregistrer la coupe';

  @override
  String get trim_saveOver => 'Enregistrer par-dessus';

  @override
  String get trim_saveOverMeta => 'Seul ce qui reste est gardé.';

  @override
  String get trim_saveAsNew => 'Enregistrer comme nouveau';

  @override
  String get trim_saveAsNewMeta => 'L\'original reste inchangé.';

  @override
  String get trim_stretchRemoved => 'Passage supprimé';

  @override
  String get trim_saveConfirmTitle => 'Enregistrer les modifications ?';

  @override
  String get trim_copyFromPrevious => 'Copier du précédent';

  @override
  String get trim_volume => 'Volume';

  @override
  String get trim_volumeQuieter => 'Plus bas';

  @override
  String get trim_volumeNormal => 'Normal';

  @override
  String get trim_volumeLouder => 'Plus fort';

  @override
  String get trim_cutTitle => 'Couper';

  @override
  String get trim_listen => 'Écouter';

  @override
  String get trim_lookCloser => 'Voir de près';

  @override
  String get trim_lookCloserGroup => 'Voir l\'onde de près';

  @override
  String trim_cutStart(String time) {
    return 'Début $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Reste $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Reste $kept sur $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Fin $time';
  }

  @override
  String get trim_cutEndsHint =>
      'Faites glisser les disques pour retirer le début ou la fin.';

  @override
  String get trim_cutStartDisc =>
      'Début : faites glisser pour retirer le début';

  @override
  String get trim_cutEndDisc => 'Fin : faites glisser pour retirer la fin';

  @override
  String get trim_takeOutStretch => 'Retirer un passage';

  @override
  String get trim_divideIntoParts => 'Diviser en parties';

  @override
  String trim_stretchStarts(String time) {
    return 'Commence $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Passage de $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Finit $time';
  }

  @override
  String get trim_markStretchHint =>
      'Faites glisser les deux disques pour marquer le passage qui part.';

  @override
  String get trim_takeOut => 'Retirer le passage';

  @override
  String trim_takenOut(String start, String end) {
    return 'Retiré de $start à $end';
  }

  @override
  String get trim_takeOutAnother => 'Retirer un autre passage';

  @override
  String get trim_stretchTakenHere => 'Ici un passage a été retiré';

  @override
  String trim_divisionAt(String time) {
    return 'Division à $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Partie $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Partie $n · retirée';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Division à $time. Faites glisser pour la déplacer';
  }

  @override
  String get trim_divideTitle => 'Où diviser ?';

  @override
  String trim_divideHere(String time) {
    return 'Diviser ici · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Cliquez sur l\'onde pour écouter à partir de là. Faites glisser une division pour la déplacer.';

  @override
  String trim_divideAtTime(String time) {
    return 'Diviser à $time';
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
      other: '$parts parties',
      one: '1 partie',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'Aucune division';

  @override
  String get trim_undoLastDivision => 'Annuler la dernière';

  @override
  String get trim_partsTitle => 'Les parties';

  @override
  String get trim_partsBack => 'Retour aux divisions';

  @override
  String get trim_partsLead =>
      'Chaque partie devient un enregistrement. Touchez-en une pour l\'écouter ou la modifier.';

  @override
  String get trim_partSameAsRecording => 'Comme l\'enregistrement';

  @override
  String get trim_backToParts => 'Revenir aux parties';

  @override
  String trim_sameAsPart(int n) {
    return 'Comme la partie $n';
  }

  @override
  String get trim_applyToAllParts => 'Appliquer à toutes les parties';

  @override
  String get trim_partDone => 'Terminé';

  @override
  String get trim_partTakenOut => 'Retirée : ne devient pas un enregistrement';

  @override
  String get trim_partsHeading => 'Parties';

  @override
  String get trim_joinAll => 'Tout réunir à nouveau';

  @override
  String get trim_partsHint =>
      'Cliquez sur une partie pour lui donner une autre classification. Chaque partie devient un enregistrement.';

  @override
  String trim_listenPart(int n) {
    return 'Écouter la partie $n';
  }

  @override
  String get trim_partTakeOut => 'Retirer';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Retirer la partie $n';
  }

  @override
  String get trim_partTakeOutThis => 'Retirer cette partie';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n secondes',
      one: '1 seconde',
      zero: '0 seconde',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Une autre classification';

  @override
  String get trim_partOtherClassificationHint =>
      'Choisir le genre, la sous-catégorie et la façon de parler';

  @override
  String get trim_partOut => 'Retirée';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer $count parties',
      one: 'Enregistrer 1 partie',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diviser en $count enregistrements ?',
      one: 'Diviser en 1 enregistrement ?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L\'enregistrement original disparaît et les $count parties restent, chacune comme un enregistrement. Cette action est irréversible.',
      one:
          'L\'enregistrement original disparaît et la partie reste, comme un enregistrement. Cette action est irréversible.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L\'enregistrement original disparaît et les $count parties restent, chacune comme un enregistrement.',
      one:
          'L\'enregistrement original disparaît et la partie reste, comme un enregistrement.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Les parties retirées sont supprimées.',
      one: 'La partie retirée est supprimée.',
    );
    return '$_temp0 $_temp1 Cette action est irréversible.';
  }

  @override
  String get trim_divide => 'Diviser';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Divisé en $count enregistrements',
      one: 'Divisé en 1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Début du passage';

  @override
  String get trim_stretchEndDisc => 'Fin du passage';

  @override
  String get trim_somethingMustRemain =>
      'Il doit rester un morceau de l\'enregistrement.';

  @override
  String get trim_dividingDontClose =>
      'Découpage en cours, ne fermez pas l\'onglet';

  @override
  String get trim_savingDontClose =>
      'Enregistrement en cours, ne fermez pas l\'onglet';

  @override
  String get trim_stillRunning =>
      'Pas encore terminé. La modification apparaîtra ici une fois prête.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'La classification alternative de cet enregistrement est identique à la principale. Corrigez-la avant de découper.';

  @override
  String get common_fix => 'Corriger';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L\'original disparaît, et les $count parties restent comme enregistrements. Cette action est irréversible.',
      one:
          'L\'original disparaît, et la partie reste comme enregistrement. Cette action est irréversible.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'L\'original disparaît, et les $count parties restent comme enregistrements.',
      one: 'L\'original disparaît, et la partie reste comme enregistrement.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Les parties $parts sont supprimées.',
      one: 'La partie $parts est supprimée.',
    );
    return '$_temp0 $_temp1 Cette action est irréversible.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Enregistrer le volume ?';

  @override
  String get trim_saveVolumeBody =>
      'L\'enregistrement est remplacé par un nouveau, avec le volume modifié. Cette action est irréversible.';

  @override
  String get trim_volumeSaved => 'Volume enregistré';

  @override
  String get trim_notSaved => 'Impossible d\'enregistrer.';

  @override
  String get common_see => 'Voir';

  @override
  String trim_recordedOn(String date) {
    return 'enregistrée le $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Importer l\'Audio';

  @override
  String get import_introTitle => 'Apporter des audios de l\'appareil';

  @override
  String get import_introNote => 'Vous complétez la fiche ensuite.';

  @override
  String get import_chooseFiles => 'Choisir des fichiers';

  @override
  String get import_formatsLine =>
      'MP3, WAV, M4A ou OGG · jusqu\'à 2 Go chacun';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lecture de $count audios…',
      one: 'Lecture de 1 audio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Lecture des audios';

  @override
  String get import_selectGenre => 'Sélectionner le Genre';

  @override
  String get import_selectSubcategory => 'Sélectionner la Sous-catégorie';

  @override
  String get import_selectRegister => 'Sélectionner le Registre';

  @override
  String get import_confirmImport => 'Confirmer l\'Importation';

  @override
  String get import_analyzing => 'Analyse du fichier audio...';

  @override
  String get import_selectFile => 'Sélectionnez un fichier audio à importer';

  @override
  String get import_chooseFile => 'Choisir un Fichier';

  @override
  String get import_accessFailed =>
      'Impossible d\'accéder au fichier sélectionné';

  @override
  String get import_unknownFile => 'Fichier inconnu';

  @override
  String get import_importAndSave => 'Importer et Sauvegarder';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'fichier vide';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios importés',
      one: '1 audio importé',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Déposez des fichiers audio à importer';

  @override
  String get import_dropActive => 'Relâcher pour importer';

  @override
  String get import_pickFailed => 'Impossible d\'ouvrir les fichiers.';

  @override
  String import_writeFailed(String name) {
    return '$name n\'a pas été ajouté.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fichiers ne se sont pas ouverts : $names. Utilisez MP3, WAV, M4A ou OGG.',
      one:
          '1 fichier ne s\'est pas ouvert : $names. Utilisez MP3, WAV, M4A ou OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fichiers ne se sont pas ouverts : $names. Enregistrez-les de nouveau en WAV simple ou M4A.',
      one:
          '$names ne s\'est pas ouvert. Enregistrez-le de nouveau en WAV simple ou M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers dépassaient 2 Go : $names.',
      one: '1 fichier dépassait 2 Go : $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle =>
      'Reprendre le téléversement interrompu';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '« $name » ($size) n\'a pas fini d\'être téléversé. Reprenez là où ça s\'est arrêté.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '« $name » ($size) n\'a pas fini d\'être téléversé. Sélectionnez à nouveau le même fichier pour continuer.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'C\'est un autre fichier. Sélectionnez exactement le même fichier que celui en cours de téléversement.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'l\'envoi s\'est arrêté à $percent %';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Choisissez à nouveau le même fichier pour continuer.';
  }

  @override
  String get recording_pickFileAgain => 'Choisir le fichier';

  @override
  String import_largeFileWarning(String size) {
    return 'Fichier volumineux ($size). Gardez cet onglet ouvert jusqu\'à la fin du téléversement.';
  }

  @override
  String get import_dropTitle => 'Glissez les audios ici';

  @override
  String get import_needsDescription =>
      'Chaque audio a besoin d\'une description avant l\'envoi.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios à envoyer',
      one: '1 audio à envoyer',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Retirer $name de la liste';
  }

  @override
  String get import_descriptionHint =>
      'De quoi parle cet audio, en au moins 20 lettres';

  @override
  String get import_genreField => 'Genre et sous-catégorie';

  @override
  String get import_speechField => 'Comment était la parole';

  @override
  String get import_toldByField => 'Qui l\'a raconté';

  @override
  String get import_chooseLater => 'Choisir plus tard';

  @override
  String get import_dropMore => 'Glissez d\'autres audios ici';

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
      'Chaque audio a besoin d\'une description. Sans genre, sous-catégorie, façon de parler ou conteur, l\'audio est envoyé et reste dans « À compléter » jusqu\'à ce qu\'il soit complet. Quand vous touchez « Envoyer », les audios partent tout de suite.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer $count audios',
      one: 'Envoyer 1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Écrivez de quoi parle cet audio, en au moins 20 lettres.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios n\'ont pas de description.',
      one: '1 audio n\'a pas de description.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Terminé';

  @override
  String get import_withoutGenre =>
      'Sans genre, l\'audio entre comme « Non classifié ».';

  @override
  String get import_sameForAll => 'Même genre et même conteur pour tous';

  @override
  String get sendState_queued => 'En attente';

  @override
  String get import_keepTabOpen => 'Ne fermez pas l\'onglet pendant l\'envoi.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audios envoyés',
      one: '1 audio envoyé',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Voir';

  @override
  String get sendState_notSent => 'Non envoyée';

  @override
  String import_notSentName(String name) {
    return '$name n\'a pas été envoyé.';
  }

  @override
  String get moveCategory_title => 'Déplacer la Catégorie';

  @override
  String get moveCategory_genre => 'Genre';

  @override
  String get moveCategory_subcategory => 'Sous-catégorie';

  @override
  String get moveCategory_selectSubcategory => 'Sélectionner la sous-catégorie';

  @override
  String get cleaning_needsCleaning => 'Nécessite un Nettoyage';

  @override
  String get cleaning_cleaning => 'Nettoyage...';

  @override
  String get cleaning_cleaned => 'Nettoyé';

  @override
  String get cleaning_cleanFailed => 'Échec du Nettoyage';

  @override
  String get sync_uploading => 'Téléversement...';

  @override
  String sync_pending(int count) {
    return '$count en attente';
  }

  @override
  String get sync_waitingForWifi =>
      'Les téléversements attendent le Wi-Fi. Désactivez \"Téléverser uniquement en Wi-Fi\" pour envoyer via les données mobiles.';

  @override
  String get profile_photoUpdated => 'Photo de profil mise à jour';

  @override
  String get profile_editName => 'Modifier le nom d\'affichage';

  @override
  String get profile_nameHint => 'Votre nom';

  @override
  String get profile_nameUpdated => 'Nom mis à jour';

  @override
  String get profile_uploadingPhoto => 'Envoi de la photo';

  @override
  String get profile_photoFailed =>
      'Impossible de changer la photo. Réessayez.';

  @override
  String profile_version(String version) {
    return 'Version $version';
  }

  @override
  String get profile_administration => 'Administration';

  @override
  String get profile_adminDashboard => 'Tableau de Bord Admin';

  @override
  String get profile_adminSubtitle => 'Projets et nettoyage';

  @override
  String get profile_account => 'Compte';

  @override
  String get profile_logOut => 'Se Déconnecter';

  @override
  String get profile_deleteAccount => 'Supprimer le compte';

  @override
  String get profile_deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get profile_deleteAccountFailed =>
      'Impossible de supprimer le compte. Réessayez.';

  @override
  String get profile_deleteAccountWarning =>
      'Cette action est permanente et irréversible. Votre compte sera supprimé, mais vos enregistrements téléchargés seront conservés pour les projets linguistiques.';

  @override
  String profile_typeDelete(String word) {
    return 'Tapez $word pour confirmer';
  }

  @override
  String get profile_clearCacheTitle => 'Libérer de l\'espace ?';

  @override
  String get profile_clearCacheMessage =>
      'Supprime de l\'appareil les enregistrements déjà envoyés. Ceux qui ne sont pas encore envoyés restent ici.';

  @override
  String get profile_cacheCleared => 'Espace libéré';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Espace libéré. $count enregistrements sont restés, car ils n\'ont pas encore été envoyés.',
      one:
          'Espace libéré. 1 enregistrement est resté, car il n\'a pas encore été envoyé.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements sont restés, car ils n\'ont pas encore été envoyés.',
      one: '1 enregistrement est resté, car il n\'a pas encore été envoyé.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements n\'ont pas pu être supprimés. Cet espace n\'a pas été libéré.',
      one:
          '1 enregistrement n\'a pas pu être supprimé. Cet espace n\'a pas été libéré.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Rejoint \"$name\" avec succès';
  }

  @override
  String get profile_inviteDeclined => 'Invitation refusée';

  @override
  String get profile_language => 'Langue';

  @override
  String profile_lastSync(String time) {
    return 'Dernière synchronisation : $time';
  }

  @override
  String get profile_send => 'Envoi';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente d\'envoi',
      one: '$count en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoi de $count enregistrements',
      one: 'Envoi de $count enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Tout est envoyé';

  @override
  String get profile_syncNow => 'Synchroniser Maintenant';

  @override
  String get profile_wifiOnly => 'Téléverser uniquement en Wi-Fi';

  @override
  String get profile_autoRemove =>
      'Supprimer de l\'appareil ce qui a été envoyé';

  @override
  String get profile_clearCache => 'Libérer de l\'espace maintenant';

  @override
  String get profile_device => 'Appareil';

  @override
  String get profile_deviceSpace => 'Espace sur l\'appareil';

  @override
  String profile_freeSpace(String size) {
    return '$size libres';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Les enregistrements occupent $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Espace libre';

  @override
  String get profile_cannotMeasure => 'Impossible de le mesurer pour le moment';

  @override
  String get profile_freeUp => 'Libérer';

  @override
  String get profile_decline => 'Refuser';

  @override
  String get profile_accept => 'Accepter';

  @override
  String get admin_title => 'Administration';

  @override
  String get admin_overview => 'Aperçu';

  @override
  String get admin_projects => 'Projets';

  @override
  String get admin_cleaning => 'Nettoyage';

  @override
  String get admin_accessRequired =>
      'Réservé aux personnes qui administrent la plateforme.';

  @override
  String get admin_offline =>
      'Pas d’internet. Les chiffres reviendront avec la connexion.';

  @override
  String get admin_statsNotLoaded =>
      'Impossible de charger les chiffres. Tirez vers le bas pour réessayer.';

  @override
  String get admin_projectsNotLoaded =>
      'Impossible de charger les projets. Tirez vers le bas pour réessayer.';

  @override
  String get admin_cleaningNotLoaded =>
      'Impossible de charger la file de nettoyage. Tirez vers le bas pour réessayer.';

  @override
  String get admin_statsNotLoadedWeb => 'Impossible de charger les chiffres.';

  @override
  String get admin_projectsNotLoadedWeb => 'Impossible de charger les projets.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'Impossible de charger la file de nettoyage.';

  @override
  String get admin_totalProjects => 'projets';

  @override
  String get admin_languages => 'langues';

  @override
  String get admin_recordings => 'enregistrements';

  @override
  String get admin_totalHours => 'enregistrées au total';

  @override
  String get admin_activeUsers => 'personnes actives';

  @override
  String get admin_projectName => 'Nom';

  @override
  String get admin_projectColumn => 'Projet';

  @override
  String get admin_projectLanguage => 'Langue';

  @override
  String get admin_projectMembers => 'Membres';

  @override
  String get admin_projectRecordings => 'Enregistrements';

  @override
  String get admin_projectDuration => 'Durée';

  @override
  String get admin_projectCreated => 'Créé';

  @override
  String get admin_noProjects => 'Aucun projet pour le moment.';

  @override
  String get admin_unknownLanguage => 'Langue inconnue';

  @override
  String get admin_allProjects => 'Tous les projets';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '1 projet',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'aucun enregistrement';

  @override
  String get admin_descriptionOptional => 'Description (facultatif)';

  @override
  String admin_cleanSelected(int count) {
    return 'Nettoyer la Sélection ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Actualiser la file de nettoyage';

  @override
  String get admin_noCleaningRecordings =>
      'Aucun enregistrement signalé pour nettoyage';

  @override
  String get admin_cleanOnComputer =>
      'Ouvrez sur un ordinateur pour nettoyer l\'audio. Ici, vous voyez la file.';

  @override
  String get admin_inQueue => 'Dans la file';

  @override
  String get admin_cleaningTitle => 'Titre';

  @override
  String get admin_cleaningDuration => 'Durée';

  @override
  String get admin_cleaningSize => 'Taille';

  @override
  String get admin_cleaningFormat => 'Format';

  @override
  String get admin_cleaningRecorded => 'Enregistré';

  @override
  String get admin_clean => 'Nettoyer';

  @override
  String get admin_markAll => 'Tout cocher';

  @override
  String admin_markRecording(String title) {
    return 'Cocher $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Nettoyer $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count dans la file';
  }

  @override
  String admin_markedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cochées',
      one: '1 cochée',
    );
    return '$_temp0';
  }

  @override
  String get admin_cleaningTriggered => 'Nettoyage déclenché';

  @override
  String get admin_cleaningFailed => 'Échec du déclenchement du nettoyage';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'Les autres non.',
      one: 'L’autre non.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Nettoyage déclenché pour $success sur $total enregistrements';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date à $time';
  }

  @override
  String get genre_narrative => 'Narratif';

  @override
  String get genre_narrativeDesc =>
      'Histoires, récits et formes narratives de la tradition orale';

  @override
  String get genre_poeticSong => 'Poétique / Chant';

  @override
  String get genre_poeticSongDesc =>
      'Traditions orales musicales et poétiques, incluant hymnes, lamentations et poésie de sagesse';

  @override
  String get genre_instructional => 'Instructif / Réglementaire';

  @override
  String get genre_instructionalDesc =>
      'Lois, rituels, procédures et formes instructives';

  @override
  String get genre_oralDiscourse => 'Discours Oral';

  @override
  String get genre_oralDiscourseDesc =>
      'Discours, enseignements, prières et formes discursives orales';

  @override
  String get genre_narrativeShort => 'récit';

  @override
  String get genre_poeticSongShort => 'poésie';

  @override
  String get genre_instructionalShort => 'consigne';

  @override
  String get genre_oralDiscourseShort => 'discours';

  @override
  String get sub_historicalNarrative => 'Récit Historique';

  @override
  String get sub_personalAccount => 'Récit Personnel / Témoignage';

  @override
  String get sub_parable => 'Parabole / Histoire Illustrative';

  @override
  String get sub_originStory => 'Récit des Origines / Création';

  @override
  String get sub_legend => 'Légende / Récit de Héros';

  @override
  String get sub_visionNarrative => 'Récit de Vision ou de Rêve';

  @override
  String get sub_genealogy => 'Généalogie';

  @override
  String get sub_eventReport => 'Rapport d\'Événement Récent';

  @override
  String get sub_hymn => 'Hymne / Chant d\'Adoration';

  @override
  String get sub_lament => 'Lamentation';

  @override
  String get sub_funeralDirge => 'Chant Funèbre';

  @override
  String get sub_victorySong => 'Chant de Victoire / Célébration';

  @override
  String get sub_loveSong => 'Chant d\'Amour';

  @override
  String get sub_tauntSong => 'Chant Moqueur / de Raillerie';

  @override
  String get sub_blessing => 'Bénédiction';

  @override
  String get sub_curse => 'Malédiction';

  @override
  String get sub_wisdomPoem => 'Poème de Sagesse / Proverbe';

  @override
  String get sub_didacticPoetry => 'Poésie Didactique';

  @override
  String get sub_legalCode => 'Loi / Code Juridique';

  @override
  String get sub_ritual => 'Rituel / Liturgie';

  @override
  String get sub_procedure => 'Procédure / Instruction';

  @override
  String get sub_listInventory => 'Liste / Inventaire';

  @override
  String get sub_propheticOracle => 'Oracle Prophétique / Discours';

  @override
  String get sub_exhortation => 'Exhortation / Sermon';

  @override
  String get sub_wisdomTeaching => 'Enseignement de Sagesse';

  @override
  String get sub_prayer => 'Prière';

  @override
  String get sub_dialogue => 'Dialogue';

  @override
  String get sub_epistle => 'Épître / Lettre';

  @override
  String get sub_apocalypticDiscourse => 'Discours Apocalyptique';

  @override
  String get sub_ceremonialSpeech => 'Discours Cérémoniel';

  @override
  String get sub_communityMemory => 'Mémoire Communautaire';

  @override
  String get sub_historicalNarrativeDesc =>
      'Récits d\'événements, de guerres et de moments clés de l\'histoire';

  @override
  String get sub_personalAccountDesc =>
      'Histoires personnelles d\'expériences vécues et de foi';

  @override
  String get sub_parableDesc =>
      'Histoires symboliques qui enseignent des leçons morales ou spirituelles';

  @override
  String get sub_originStoryDesc => 'Histoires sur l\'origine des choses';

  @override
  String get sub_legendDesc =>
      'Récits de personnes remarquables et de leurs grands exploits';

  @override
  String get sub_visionNarrativeDesc =>
      'Récits de visions divines et de rêves prophétiques';

  @override
  String get sub_genealogyDesc =>
      'Archives des lignées familiales et ancestrales';

  @override
  String get sub_eventReportDesc =>
      'Rapports d\'événements récents dans la communauté';

  @override
  String get sub_hymnDesc => 'Chants de louange et d\'adoration à Dieu';

  @override
  String get sub_lamentDesc =>
      'Expressions de chagrin, de tristesse et de deuil';

  @override
  String get sub_funeralDirgeDesc =>
      'Chants interprétés lors des cérémonies de deuil et d\'enterrement';

  @override
  String get sub_victorySongDesc =>
      'Chants célébrant les triomphes et les événements joyeux';

  @override
  String get sub_loveSongDesc => 'Chants exprimant l\'amour et la dévotion';

  @override
  String get sub_tauntSongDesc =>
      'Chants de moquerie envers les ennemis ou les infidèles';

  @override
  String get sub_blessingDesc =>
      'Paroles invoquant la faveur et la protection divine';

  @override
  String get sub_curseDesc =>
      'Proclamations de jugement ou de conséquence divine';

  @override
  String get sub_wisdomPoemDesc =>
      'Dictons et poèmes transmettant une sagesse pratique';

  @override
  String get sub_didacticPoetryDesc =>
      'Compositions poétiques destinées à enseigner et instruire';

  @override
  String get sub_legalCodeDesc =>
      'Règles, statuts et réglementations d\'alliance';

  @override
  String get sub_ritualDesc =>
      'Formes prescrites de culte et cérémonies sacrées';

  @override
  String get sub_procedureDesc =>
      'Directives pratiques et instructions étape par étape';

  @override
  String get sub_listInventoryDesc =>
      'Catalogues, recensements et registres organisés';

  @override
  String get sub_propheticOracleDesc => 'Messages délivrés au nom de Dieu';

  @override
  String get sub_exhortationDesc =>
      'Discours exhortant à l\'action morale et spirituelle';

  @override
  String get sub_wisdomTeachingDesc =>
      'Enseignement sur la vie sage et vertueuse';

  @override
  String get sub_prayerDesc =>
      'Paroles adressées à Dieu dans l\'adoration ou la supplication';

  @override
  String get sub_dialogueDesc => 'Conversations et échanges entre personnes';

  @override
  String get sub_epistleDesc =>
      'Messages écrits adressés à des communautés ou des individus';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Révélations sur les derniers temps et le plan de Dieu';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Discours formels pour des occasions officielles ou sacrées';

  @override
  String get sub_communityMemoryDesc =>
      'Souvenirs partagés qui préservent l\'identité du groupe';

  @override
  String get register_intimate => 'Intime';

  @override
  String get register_casual => 'Informel / Familier';

  @override
  String get register_consultative => 'Consultatif';

  @override
  String get register_formal => 'Formel / Officiel';

  @override
  String get register_ceremonial => 'Cérémoniel';

  @override
  String get register_elderAuthority => 'Ancien / Autorité';

  @override
  String get register_religiousWorship => 'Religieux / Culte';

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
  String get locale_selectLanguage => 'Langue';

  @override
  String get filter_all => 'Tous';

  @override
  String get filter_pending => 'En attente';

  @override
  String get filter_uploaded => 'Téléversés';

  @override
  String get filter_needsCleaning => 'Nécessite un Nettoyage';

  @override
  String get filter_unclassified => 'Non classifié';

  @override
  String get filter_missingDescription => 'Sans description';

  @override
  String get detail_duration => 'Durée';

  @override
  String get detail_size => 'Taille';

  @override
  String get detail_cleaning => 'Nettoyage';

  @override
  String get detail_retry => 'Réessayer';

  @override
  String get detail_notFlagged => 'Non signalé';

  @override
  String get action_flagClean => 'Signaler Nettoyage';

  @override
  String get action_clearFlag => 'Retirer le Signalement';

  @override
  String get projectPage_recordings => 'enregistrements';

  @override
  String get projectPage_hoursRecorded => 'heures enregistrées';

  @override
  String get projectPage_incomplete => 'sans fiche';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements sans fiche complète',
      one: '1 enregistrement sans fiche complète',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Actif';

  @override
  String get recording_paused => 'En pause';

  @override
  String get recording_menuKeepsRecording =>
      'Vous pouvez utiliser le menu pendant l\'enregistrement. L\'enregistrement continue.';

  @override
  String get recording_recording => 'Enregistrement';

  @override
  String get recording_tapToRecord => 'Appuyez pour Enregistrer';

  @override
  String get recording_sensitivity => 'Sensibilité';

  @override
  String get recording_sensitivityLow => 'Basse';

  @override
  String get recording_sensitivityMed => 'Moy';

  @override
  String get recording_sensitivityHigh => 'Haute';

  @override
  String get recording_stopRecording => 'Arrêter l\'enregistrement';

  @override
  String get recording_stop => 'Arrêter et enregistrer';

  @override
  String get recording_resume => 'Continuer';

  @override
  String get recording_resumeSpoken => 'Continuer l\'enregistrement';

  @override
  String get recording_minimize => 'Réduire';

  @override
  String get recording_minimizeSpoken =>
      'Réduire. L\'enregistrement continue pendant que vous utilisez l\'app';

  @override
  String get recording_pause => 'Pause';

  @override
  String get quickRecord_subtitle => 'Classer plus tard';

  @override
  String get quickRecord_classifyLater => 'Classer plus tard';

  @override
  String get classify_title => 'Classer l\'Enregistrement';

  @override
  String get classify_action => 'Classer';

  @override
  String get classify_success => 'Enregistrement classé';

  @override
  String get classify_register => 'Registre';

  @override
  String get classify_selectRegister => 'Sélectionner le registre';

  @override
  String get classify_predominantHeader => 'CLASSIFICATION PRÉDOMINANTE';

  @override
  String get classify_addAlternativeTitle =>
      'Ambigu ? Ajouter une classification alternative';

  @override
  String get classify_secondaryNote =>
      'Seule la classification prédominante compte dans les totaux de temps par genre.';

  @override
  String get classify_secondaryGenre => 'Genre secondaire';

  @override
  String get classify_secondarySubcategory => 'Sous-catégorie secondaire';

  @override
  String get classify_secondaryRegister => 'Registre secondaire';

  @override
  String get classify_clearAlternative => 'Effacer l\'alternative';

  @override
  String get recording_removeSecondary =>
      'Supprimer la classification alternative';

  @override
  String get recording_secondaryRemoved =>
      'Classification alternative supprimée';

  @override
  String get recording_secondaryCollisionBanner =>
      'Cet enregistrement a les mêmes classifications primaire et secondaire. Supprimez la secondaire ou modifiez la primaire pour synchroniser.';

  @override
  String get recording_clearSecondary => 'Effacer la secondaire';

  @override
  String get recording_unclassified => 'Non classifié';

  @override
  String get recording_unclassifiedDesc =>
      'Enregistrements en attente de classification';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Contient les enregistrements encore en attente de classification';

  @override
  String get recording_selectMicrophone => 'Micro';

  @override
  String get recording_builtInMicrophone => 'Par défaut de l\'appareil';

  @override
  String get recording_micPermissionNeeded =>
      'Autorisez le micro pour voir la liste.';

  @override
  String get recording_micPermissionButton => 'Autoriser';

  @override
  String get recording_micPermissionDenied =>
      'Le micro est bloqué dans les réglages de l\'appareil.';

  @override
  String get recording_noDevicesFound =>
      'Aucun micro trouvé. L\'appareil garde son réglage par défaut.';

  @override
  String get recording_storageLowWarnTitle => 'Peu d\'espace';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Il reste de la place pour environ $minutes minutes d\'enregistrement.';
  }

  @override
  String get recording_storageRefuseTitle =>
      'Pas assez d\'espace pour enregistrer';

  @override
  String get recording_storageRefuseBody =>
      'Supprimez de l\'appareil ce qui a déjà été envoyé.';

  @override
  String get recording_storageNotNow => 'Pas maintenant';

  @override
  String get recording_storageFree => 'Libérer de l\'espace';

  @override
  String get recording_storageRecord => 'Enregistrer';

  @override
  String get recording_micBlockedTitle => 'Le micro est bloqué';

  @override
  String get recording_micBlockedBody =>
      'Autorisez le micro dans les réglages de l\'appareil pour enregistrer.';

  @override
  String get recording_micBlockedOpenSettings => 'Ouvrir les réglages';

  @override
  String get recording_storageBandTitle => 'Peu d\'espace.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Environ $minutes minutes tiennent encore.',
      one: 'Il reste environ 1 minute.',
      zero: 'Il reste moins de 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Enregistrement arrêté faute de stockage. Votre progression a été enregistrée.';

  @override
  String recording_savedAt(String time) {
    return 'Enregistré à $time';
  }

  @override
  String get recording_continuedInBackground =>
      'L\'enregistrement a continué en arrière-plan.';

  @override
  String get recording_cancel => 'Annuler';

  @override
  String get recording_recoverTitle =>
      'Récupérer l\'enregistrement interrompu ?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Nous avons trouvé environ $minutes min d\'audio d\'une session précédente.';
  }

  @override
  String get recording_recoverButton => 'Récupérer';

  @override
  String get recording_recoverDiscard => 'Ignorer';

  @override
  String get recording_recoverFailedLastSegment =>
      'Une partie de l\'audio près de la fin n\'a pas pu être lue et a été ignorée.';

  @override
  String get recording_finishFirst => 'Vous enregistrez. Terminez d\'abord.';

  @override
  String get recording_inProgressNotificationTitle => 'Enregistrement en cours';

  @override
  String get recording_inProgressNotificationBody =>
      'Touchez pour revenir à l\'application';

  @override
  String get recording_finalizing => 'Finalisation de l\'enregistrement…';

  @override
  String get recording_combiningSegments => 'Combinaison des segments…';

  @override
  String get recording_compressingAudio => 'Compression de l\'audio…';

  @override
  String get recording_finalizationDegradedHint =>
      'La qualité audio peut être réduite.';

  @override
  String get recording_notSavedTitle => 'Échec de l\'enregistrement';

  @override
  String get recording_notSavedKept =>
      'L\'audio est resté dans «À enregistrer». Vous pouvez l\'enregistrer de là.';

  @override
  String get recording_seeKept => 'Voir À enregistrer';

  @override
  String get recording_nothingKept => 'Aucun audio n\'a été conservé.';

  @override
  String get recording_recordAnew => 'Enregistrer à nouveau';

  @override
  String get recording_micRefusedWeb =>
      'Le navigateur n’a pas permis d’utiliser le microphone.';

  @override
  String get recording_micRefusedWebHint =>
      'Autorisez le microphone avec le cadenas à côté de l’adresse.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Ce navigateur ne peut pas garder l’enregistrement';

  @override
  String get recording_browserCannotKeepBody =>
      'Quittez la fenêtre privée, libérez de l’espace sur l’appareil ou utilisez un autre navigateur.';

  @override
  String get recording_finalizationFailedBody =>
      'Nous avons essayé de récupérer l\'audio mais aucun segment n\'était disponible.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'Nous n\'avons pas pu terminer le traitement de cet enregistrement. Il est conservé dans vos enregistrements non sauvegardés.';

  @override
  String get recording_finalizationErrorBack => 'Retour';

  @override
  String get recording_discardAndReturn => 'Ignorer et revenir';

  @override
  String get recording_savingRecording => 'Sauvegarde';

  @override
  String get recording_processingYourAudio => 'Traitement de votre audio';

  @override
  String get recording_dontCloseSaveNext =>
      'Ne fermez pas l\'application. La fiche s\'ouvre ensuite.';

  @override
  String get recording_stageShortFinalizing => 'FINALISATION';

  @override
  String get recording_stageShortCombining => 'ASSEMBLAGE';

  @override
  String get recording_stageShortCompressing => 'COMPRESSION';

  @override
  String get recording_savedQualityReduced =>
      'Enregistré. Le son a peut-être perdu en qualité.';

  @override
  String get recording_savingPleaseWait =>
      'Sauvegarde de l\'enregistrement. Patientez un peu.';

  @override
  String get profile_defaultMicrophone => 'Microphone';

  @override
  String get profile_systemDefault => 'Par défaut de l\'appareil';

  @override
  String get profile_browserDefault => 'Par défaut du navigateur';

  @override
  String get error_network =>
      'Impossible de joindre le serveur. Vérifiez votre connexion internet et réessayez.';

  @override
  String get error_secureConnection =>
      'Impossible d\'établir une connexion sécurisée. Veuillez réessayer plus tard.';

  @override
  String get error_timeout =>
      'La requête a expiré. Vérifiez votre connexion et réessayez.';

  @override
  String get error_invalidCredentials =>
      'E-mail ou mot de passe incorrect. Veuillez réessayer.';

  @override
  String get error_userNotFound =>
      'Aucun compte trouvé avec cette adresse e-mail.';

  @override
  String get error_accountExists => 'Un compte avec cet e-mail existe déjà.';

  @override
  String get error_emailRequired => 'Veuillez entrer votre adresse e-mail.';

  @override
  String get error_passwordRequired => 'Veuillez entrer votre mot de passe.';

  @override
  String get error_sessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get error_profileLoadFailed =>
      'Impossible de charger votre profil. Veuillez réessayer.';

  @override
  String get error_profileUpdateFailed =>
      'Impossible de mettre à jour votre profil. Veuillez réessayer.';

  @override
  String get error_imageUploadFailed =>
      'Impossible de téléverser l\'image. Veuillez réessayer.';

  @override
  String get error_notAuthenticated =>
      'Vous n\'êtes pas connecté. Veuillez vous connecter et réessayer.';

  @override
  String get error_noPermission =>
      'Vous n\'avez pas la permission d\'effectuer cette action.';

  @override
  String get error_generic =>
      'Une erreur est survenue. Veuillez réessayer plus tard.';

  @override
  String get common_close => 'Fermer';

  @override
  String get storyteller_title => 'Narrateurs';

  @override
  String get storyteller_singular => 'Narrateur';

  @override
  String get storyteller_addNew => 'Ajouter un narrateur';

  @override
  String get storyteller_createTitle => 'Nouveau narrateur';

  @override
  String get storyteller_editTitle => 'Modifier le narrateur';

  @override
  String get storyteller_speakerName => 'Nom';

  @override
  String get storyteller_sex => 'Sexe';

  @override
  String get storyteller_sexMale => 'Masculin';

  @override
  String get storyteller_sexFemale => 'Féminin';

  @override
  String get storyteller_age => 'Âge (facultatif)';

  @override
  String get storyteller_location => 'Lieu (facultatif)';

  @override
  String get storyteller_dialect => 'Dialecte (facultatif)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Je confirme que la personne a accepté d’être enregistrée, par un formulaire signé ou un accord dit et enregistré.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Avant d’enregistrer, demandez l’accord de la personne : un formulaire signé, ou un accord dit à voix haute et enregistré. Conservez cette preuve auprès de la personne qui s’occupe du projet.';

  @override
  String get storyteller_createRequiresConnection =>
      'Créer un narrateur nécessite une connexion Internet.';

  @override
  String get storyteller_deleteTitle => 'Supprimer le narrateur ?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'Les enregistrements de $name restent sans narrateur.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Enregistrements de $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
      zero: 'Aucun enregistrement pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Supprimer le narrateur';

  @override
  String get storyteller_deleted => 'Narrateur supprimé';

  @override
  String get storyteller_deleteFailed => 'Suppression impossible. Réessayez.';

  @override
  String get storyteller_selectHint => 'Choisissez un narrateur';

  @override
  String get storyteller_required => 'Un narrateur est requis';

  @override
  String get storyteller_searchPlaceholder => 'Rechercher des narrateurs';

  @override
  String get storyteller_empty => 'Aucun narrateur pour le moment';

  @override
  String get storyteller_emptyDescription =>
      'Créez un narrateur pour ce projet afin de l’attribuer à des enregistrements.';

  @override
  String get storyteller_offlineNoCache =>
      'Pas d’internet. Les narrateurs apparaissent dès que vous êtes connecté.';

  @override
  String get storyteller_searchByNameOrPlace => 'Rechercher par nom ou lieu';

  @override
  String get storyteller_recent => 'Récents';

  @override
  String get storyteller_all => 'Tous';

  @override
  String get storyteller_newOne => 'Nouveau narrateur';

  @override
  String get storyteller_ageValidator => 'Écrivez un âge entre 1 et 120.';

  @override
  String get storyteller_howToRecordConsent => 'Comment consigner l’accord';

  @override
  String get storyteller_gotIt => 'Compris';

  @override
  String get storyteller_dialectHint => 'Ex. : kaingang du Paraná';

  @override
  String get storyteller_nameHint => 'Ex. : Dona Iraci';

  @override
  String get storyteller_ageHint => 'Ex. : 72';

  @override
  String get storyteller_locationHint => 'Ex. : Rio das Cobras';

  @override
  String get storyteller_saved => 'Narrateur enregistré';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age a';
  }

  @override
  String get filters_sheetTitle => 'Filtrer';

  @override
  String filters_removeFilter(String name) {
    return 'Retirer le filtre $name';
  }

  @override
  String get filters_sectionStatus => 'État sur cet appareil';

  @override
  String get filters_sectionStatusHint =>
      'Filtre les enregistrements déjà affichés. Fonctionne hors ligne.';

  @override
  String get filters_sectionGenre => 'Genre';

  @override
  String get filters_sectionStoryteller => 'Narrateur';

  @override
  String get filters_sectionUser => 'Enregistré par';

  @override
  String get filters_sectionPendency => 'Ce qui manque, selon le serveur';

  @override
  String get filters_sectionPendencyHint =>
      'Demande au serveur quels enregistrements manquent encore de détails. Nécessite une connexion.';

  @override
  String get filter_apply => 'Appliquer';

  @override
  String get filter_reset => 'Réinitialiser';

  @override
  String get filter_clearAll => 'Tout effacer';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filtres',
      one: '1 filtre',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'N\'importe quel utilisateur';

  @override
  String get filter_userSearchHint => 'Rechercher par nom ou e-mail';

  @override
  String filter_userYou(String email) {
    return 'Vous · $email';
  }

  @override
  String get filter_storytellerAll => 'N\'importe quel narrateur';

  @override
  String get filter_genreAll => 'N\'importe quel genre';

  @override
  String get filter_pendencyAll => 'N\'importe quel champ';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Sous-catégorie de $genre';
  }

  @override
  String get filters_anySubcategory => 'N\'importe laquelle';

  @override
  String get filters_otherStoryteller => 'Autre';

  @override
  String get filters_anyStoryteller => 'N\'importe qui';

  @override
  String get filters_searchOtherStoryteller => 'Chercher un autre narrateur';

  @override
  String get filters_anyone => 'N\'importe qui';

  @override
  String get filters_onlyNeedsCleaning =>
      'Seulement ceux marqués pour le nettoyage';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count enregistrements',
      one: 'Voir 1 enregistrement',
      zero: 'Voir $count enregistrements',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Voir les enregistrements';

  @override
  String get detail_recordedBy => 'Enregistré par';

  @override
  String get detail_storyteller => 'Narrateur';

  @override
  String get recording_unknownUser => 'Utilisateur inconnu';

  @override
  String get common_ok => 'OK';

  @override
  String get invite_title => 'Inviter un membre';

  @override
  String get invite_roleMember => 'Membre';

  @override
  String get invite_roleManager => 'Gestionnaire';

  @override
  String get invite_sendInvite => 'Envoyer l\'invitation';

  @override
  String get invite_nameOrEmail => 'Nom ou e-mail';

  @override
  String get invite_atLeastTwo => 'Écrivez au moins 2 lettres.';

  @override
  String get invite_nobodyFound =>
      'Personne de ce nom n’a de compte dans l’application.';

  @override
  String get invite_who => 'Qui';

  @override
  String get invite_change => 'Changer';

  @override
  String get invite_joinsAs => 'Rejoint en tant que';

  @override
  String get invite_managerCan =>
      'Le gestionnaire peut aussi inviter, retirer de l’équipe et modifier le projet.';

  @override
  String get invite_failed => 'Impossible d’inviter. Réessayez.';

  @override
  String get invite_onlyAccounts =>
      'Seules les personnes ayant déjà un compte apparaissent. Écrivez au moins 2 lettres.';

  @override
  String get recording_recoveryInProgress => 'Récupération en cours…';

  @override
  String get recording_recoveryFailed => 'Échec de la récupération';

  @override
  String get recording_recoverySessionNotFound => 'Session introuvable';

  @override
  String get recording_recoveryNoAudio => 'Aucun audio à récupérer';

  @override
  String get recording_recoveryConcatFailed => 'Échec de la concaténation';

  @override
  String get a11y_startRecording => 'Démarrer l\'enregistrement';

  @override
  String get a11y_createProject => 'Créer un projet';

  @override
  String get a11y_playAudio => 'Lire l\'audio';

  @override
  String get a11y_pauseAudio => 'Mettre l\'audio en pause';

  @override
  String get a11y_minimapScrubber =>
      'Aperçu de l\'audio. Appuyez ou faites glisser pour aller à une position.';

  @override
  String a11y_tabLabel(String label) {
    return 'Onglet $label';
  }

  @override
  String get profile_adminBadge => 'Administre la plateforme';

  @override
  String get profile_setYourName => 'Définissez votre nom';

  @override
  String get profile_changePhoto => 'Changer la photo';

  @override
  String get profile_edit => 'Modifier';

  @override
  String get profile_inviteAcceptFailed =>
      'Échec de l\'acceptation de l\'invitation';

  @override
  String get profile_inviteDeclineFailed => 'Échec du refus de l\'invitation';

  @override
  String get profile_typeDeleteWord => 'SUPPRIMER';

  @override
  String trim_splitError(String error) {
    return 'Erreur de découpage : $error';
  }

  @override
  String get error_serverFailure =>
      'Le serveur n\'a pas pu traiter la demande. Veuillez réessayer.';

  @override
  String get error_importNoBytes =>
      'Ce fichier est vide et ne peut pas être importé.';

  @override
  String get error_ffmpegProcessingFailed => 'Échec du traitement audio.';

  @override
  String get error_downloadFailed => 'Échec du téléchargement.';

  @override
  String get projectSettings_noInternet => 'Pas d\'internet';

  @override
  String get projectSettings_noInternetDescription =>
      'Le projet s\'ouvrira quand internet reviendra.';

  @override
  String get recording_noAudioAvailable => 'Aucun audio disponible';

  @override
  String get recording_noPendingUploads => 'Aucun envoi en attente';

  @override
  String get recording_uploadQueue => 'File d\'attente d\'envoi';

  @override
  String get recording_previewSelection => 'Aperçu de la sélection';

  @override
  String get recording_stopPreview => 'Arrêter l\'aperçu';

  @override
  String get recording_audioLoadFailed => 'Échec du chargement de l\'audio';

  @override
  String get status_offlineNotice =>
      'Pas d’internet. L’envoi reprend au retour de la connexion.';

  @override
  String get status_noProject => 'Aucun projet attribué.';

  @override
  String get status_noProjectSubtitle =>
      'Vous n\'avez pas encore été ajouté à un projet. Veuillez contacter votre administrateur et attendre d\'être assigné.';

  @override
  String get a11y_recordingInProgress =>
      'Enregistrement en cours, appuyez pour mettre en pause';

  @override
  String get a11y_recordingPaused =>
      'Enregistrement en pause, appuyez pour reprendre';

  @override
  String get recording_audioFileNotFound => 'Fichier audio introuvable';

  @override
  String trim_segmentRemoved(int index) {
    return 'Segment $index — supprimé';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Segment $index sur $total';
  }

  @override
  String get recovery_interruptedTitle => 'Enregistrements interrompus';

  @override
  String recovery_startedAt(String time) {
    return 'Démarré à $time';
  }

  @override
  String get recovery_resume => 'Reprendre';

  @override
  String get recovery_save => 'Enregistrer';

  @override
  String get recovery_discard => 'Supprimer';

  @override
  String get recovery_confirmDiscardTitle => 'Supprimer l\'enregistrement ?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return '$duration d\'audio seront définitivement supprimés.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements interrompus — appuyez pour reprendre',
      one: '$count enregistrement interrompu — appuyez pour reprendre',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements non sauvegardés',
      one: '$count enregistrement non sauvegardé',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Dernier · $duration · $time';
  }

  @override
  String get recovery_review => 'Vérifier';

  @override
  String get recovery_unsavedTitle => 'Enregistrements non sauvegardés';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements à vérifier',
      one: '$count enregistrement à vérifier',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Tout supprimer';

  @override
  String get recovery_discardAllTitle => 'Supprimer tous les enregistrements ?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements seront définitivement supprimés.',
      one: '$count enregistrement sera définitivement supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'NOUVEAU';

  @override
  String get recovery_mostRecent => 'Le plus récent';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Enregistrement $number';
  }

  @override
  String get format_yesterday => 'Hier';

  @override
  String get recovery_backToList => 'Pas maintenant';

  @override
  String get upload_inProgressNotificationTitle =>
      'Téléversement de l\'enregistrement';

  @override
  String get upload_inProgressNotificationBody =>
      'Envoi de l\'audio en arrière-plan';

  @override
  String get upload_completeNotificationTitle => 'Téléversement terminé';

  @override
  String get upload_failedNotificationTitle => 'Échec du téléversement';

  @override
  String get liveActivity_recordingStatus => 'Enregistrement';

  @override
  String get liveActivity_uploadingStatus => 'Téléversement';

  @override
  String get recording_completeFicha => 'Compléter la fiche';

  @override
  String get recording_completeFichaTitle => 'Complétez la fiche';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count champs restent à remplir. Remplissez-les maintenant ou revenez plus tard.',
      one:
          '1 champ reste à remplir. Remplissez-le maintenant ou revenez plus tard.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Commencer';

  @override
  String get recording_completeFichaContinue => 'Continuer';

  @override
  String get recording_pendencyClassification => 'Pas de classification';

  @override
  String get recording_pendencyClassificationContext =>
      'Le genre et le registre indiquent de quel type de récit il s\'agit.';

  @override
  String get recording_pendencyDescription => 'Description trop courte';

  @override
  String get recording_pendencyDescriptionContext =>
      'Quelques mots sur ce qui se passe dans l\'enregistrement.';

  @override
  String get recording_pendencyStoryteller => 'Pas de narrateur';

  @override
  String get recording_pendencyStorytellerContext =>
      'Qui raconte cette histoire.';

  @override
  String get trim_excludeRange => 'Exclure l\'extrait';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'Le serveur a refusé l\'audio modifié ($reason). L\'audio précédent reste publié.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'Le serveur a refusé l\'audio modifié. L\'audio précédent reste publié.';

  @override
  String get recording_uploadRefusedMessage =>
      'L\'envoi a été refusé. Vous pouvez réessayer.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'l\'audio n\'est pas arrivé sur le serveur';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'la taille de l\'audio ne correspond pas à celle enregistrée';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'le contenu de l\'audio est arrivé différent de celui envoyé';

  @override
  String get recordings_viewAll => 'Tout';

  @override
  String get recordings_viewMissing => 'À compléter';

  @override
  String recordings_viewMissingCount(int count) {
    return 'À compléter · $count';
  }

  @override
  String get recordings_viewWaiting => 'En attente';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'En attente · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en attente d\'envoi',
      one: '$count en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Tout réessayer';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown sur $total enregistrements',
      one: '$shown sur 1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filtre actif : $list. Modifier';
  }

  @override
  String get recordings_filterCleaning => 'marqués pour le nettoyage';

  @override
  String recordings_missingLine(String list) {
    return 'Il manque : $list';
  }

  @override
  String get recordings_missingGenre => 'genre';

  @override
  String get recordings_missingRegister => 'comment ça a été dit';

  @override
  String get recordings_missingStoryteller => 'conteur';

  @override
  String get recordings_missingDescription => 'description';

  @override
  String get recordings_missingOffline =>
      'Il faut internet pour voir ce qui manque.';

  @override
  String get recordings_missingFailed =>
      'Impossible de voir ce qui manque pour l\'instant.';

  @override
  String get recordings_seeAll => 'Tout voir';

  @override
  String get recordings_missingRest => 'Il faut internet pour voir le reste.';

  @override
  String get recordings_missingFailedRest =>
      'Impossible de voir le reste pour l\'instant.';

  @override
  String get profile_leavePendingTitle =>
      'Il reste des enregistrements sur cet appareil';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements n\'ont pas encore été envoyés. Ils restent ici et ne repartent que lorsque vous vous reconnectez sur cet appareil.',
      one:
          '1 enregistrement n\'a pas encore été envoyé. Il reste ici et ne repart que lorsque vous vous reconnectez sur cet appareil.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements n\'ont pas encore été sauvegardés. Ils restent ici et ne repartent que lorsque vous vous reconnectez sur cet appareil.',
      one:
          '1 enregistrement n\'a pas encore été sauvegardé. Il reste ici et ne repart que lorsque vous vous reconnectez sur cet appareil.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent enregistrements n\'ont pas encore été envoyés',
      one: '1 enregistrement n\'a pas encore été envoyé',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved n\'ont pas été sauvegardés',
      one: '1 n\'a pas été sauvegardé',
    );
    return '$_temp0 et $_temp1. Ils restent ici et ne repartent que lorsque vous vous reconnectez sur cet appareil.';
  }

  @override
  String get profile_leaveAnyway => 'Se déconnecter quand même';

  @override
  String get paraSalvar_mostRecent => 'la plus récente';

  @override
  String get paraSalvar_continue => 'Continuer l\'enregistrement';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'À enregistrer';

  @override
  String get paraSalvar_sentence =>
      'Elles restent sur cet appareil jusqu\'à ce que vous disiez qui les a racontées.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Elles restent dans ce navigateur jusqu\'à ce que vous disiez qui les a racontées.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer les $count enregistrements ?',
      one: 'Supprimer l\'enregistrement ?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'C\'est irréversible.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements supprimés',
      one: 'Enregistrement supprimé',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'À propos';

  @override
  String get recording_fileDetails => 'Détails du fichier';

  @override
  String get recording_recordedOn => 'Enregistré le';

  @override
  String get recording_part => 'Partie';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index sur $count';
  }

  @override
  String get recording_splitOrigin => 'Issu de la division de';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Aussi classé comme $classification';
  }

  @override
  String get recording_secondClassification => 'Autre classement';

  @override
  String get recording_secondChange => 'Modifier';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. En plus de $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Sous-catégorie';

  @override
  String get recording_spaceKeyHint =>
      'Barre d’espace : écouter ou mettre en pause';

  @override
  String get recording_needsTitle => 'Il manque';

  @override
  String get recording_needNameTaken => 'Un enregistrement porte déjà ce nom.';

  @override
  String get recording_needDescriptionShort =>
      'Écrivez un peu plus dans la description pour l\'envoyer.';

  @override
  String get recording_needSendStopped =>
      'L\'envoi s\'est arrêté après plusieurs essais.';

  @override
  String get recording_needAudioRefused =>
      'Le projet n\'a pas accepté l\'audio.';

  @override
  String get recording_needEditedAudioRefused =>
      'Le projet n\'a pas accepté l\'audio modifié. Le précédent reste dans le projet.';

  @override
  String get recording_needAudioGone =>
      'L\'audio de cet enregistrement n\'est plus sur cet appareil.';

  @override
  String get recording_needSecondaryEqual =>
      'L\'autre classement est identique au principal.';

  @override
  String get recording_needDetailsNotSent =>
      'La modification des détails n\'a pas été envoyée.';

  @override
  String get recording_needRename => 'Changer le nom';

  @override
  String get recording_needWriteDescription => 'Écrire la description';

  @override
  String get recording_needRemoveSecondary => 'Retirer l\'autre';

  @override
  String get recording_needEditAgain => 'Modifier à nouveau';

  @override
  String get recording_fichaIncomplete => 'Fiche incomplète';

  @override
  String get recording_fichaSign => 'Fiche';
}
