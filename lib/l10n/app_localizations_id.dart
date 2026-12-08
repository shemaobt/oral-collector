// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Oral Collector';

  @override
  String get nav_home => 'Beranda';

  @override
  String get nav_record => 'Rekam';

  @override
  String get nav_recordings => 'Rekaman';

  @override
  String get nav_projects => 'Proyek';

  @override
  String get nav_profile => 'Profil';

  @override
  String get common_cancel => 'Batal';

  @override
  String get common_resume => 'Lanjutkan';

  @override
  String get common_undo => 'Urungkan';

  @override
  String get common_undoFailed => 'Tidak bisa mengurungkan.';

  @override
  String get common_undoKept =>
      'Rekaman sudah kembali. Ada di «Untuk disimpan».';

  @override
  String get common_back => 'Kembali';

  @override
  String get common_discard => 'Buang';

  @override
  String get common_save => 'Simpan';

  @override
  String get common_delete => 'Hapus';

  @override
  String get common_remove => 'Hapus';

  @override
  String get common_continue => 'Lanjutkan';

  @override
  String get common_next => 'Berikutnya';

  @override
  String get common_retry => 'Coba Lagi';

  @override
  String get projectHours_noInternetDescription =>
      'Jam akan muncul saat internet kembali.';

  @override
  String get projectHours_loadFailed => 'Jam tidak dapat dimuat.';

  @override
  String get projectHours_title => 'Jam per subkategori';

  @override
  String get projectHours_lead =>
      'Berapa banyak yang sudah direkam untuk setiap jenis cerita.';

  @override
  String projectHours_recordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman',
    );
    return '$_temp0';
  }

  @override
  String get projectHours_none => 'Belum ada rekaman';

  @override
  String get common_move => 'Pindahkan';

  @override
  String get common_invite => 'Undang';

  @override
  String get common_download => 'Unduh';

  @override
  String get common_clear => 'Bersihkan';

  @override
  String get common_untitled => 'Tanpa judul';

  @override
  String get common_loading => 'Memuat';

  @override
  String get common_updating => 'Memperbarui';

  @override
  String get auth_oralCollector => 'Oral Collector';

  @override
  String get auth_heroTagline => 'Lestarikan suara. Bagikan cerita.';

  @override
  String get auth_welcomeBack => 'Selamat datang kembali';

  @override
  String get auth_signInSubtitle =>
      'Masuk untuk melanjutkan mengumpulkan cerita.';

  @override
  String get auth_failCredentialsTitle => 'Email atau kata sandi salah.';

  @override
  String get auth_failCredentialsBody => 'Silakan coba lagi.';

  @override
  String get auth_failNetworkTitle => 'Tidak dapat menghubungi server.';

  @override
  String get auth_failNetworkBody =>
      'Periksa koneksi internet Anda dan coba lagi.';

  @override
  String get auth_failTimeoutTitle => 'Permintaan telah habis waktu.';

  @override
  String get auth_failTimeoutBody => 'Periksa koneksi Anda dan coba lagi.';

  @override
  String get auth_failOtherTitle => 'Terjadi kesalahan.';

  @override
  String get auth_failOtherBody => 'Silakan coba lagi nanti.';

  @override
  String get auth_failSignupTitle => 'Akun Anda tidak dapat dibuat.';

  @override
  String get auth_failSignupBody => 'Periksa data Anda dan coba lagi.';

  @override
  String get auth_failAccountExistsTitle => 'Sudah ada akun dengan email ini.';

  @override
  String get auth_signUpSubtitle =>
      'Bergabunglah dengan para pengumpul cerita.';

  @override
  String get auth_backToSignIn => 'Kembali ke masuk';

  @override
  String get auth_emailLabel => 'Email';

  @override
  String get auth_emailHint => 'email@anda.com';

  @override
  String get auth_emailRequired => 'Silakan masukkan email Anda.';

  @override
  String get auth_emailInvalid => 'Silakan masukkan email yang valid.';

  @override
  String get auth_passwordLabel => 'Kata Sandi';

  @override
  String get auth_passwordHint => 'Minimal 8 karakter';

  @override
  String get auth_passwordRequired => 'Silakan masukkan kata sandi Anda.';

  @override
  String get auth_passwordTooShort => 'Minimal 8 karakter.';

  @override
  String get auth_showPassword => 'Tampilkan';

  @override
  String get auth_hidePassword => 'Sembunyikan';

  @override
  String get auth_showPasswordLabel => 'Tampilkan kata sandi';

  @override
  String get auth_hidePasswordLabel => 'Sembunyikan kata sandi';

  @override
  String get auth_nameLabel => 'Nama';

  @override
  String get auth_nameHint => 'Nama Anda';

  @override
  String get auth_nameRequired => 'Silakan masukkan nama tampilan Anda.';

  @override
  String get auth_signIn => 'Masuk';

  @override
  String get auth_signingIn => 'Sedang masuk…';

  @override
  String get auth_createAccount => 'Buat akun';

  @override
  String get auth_creatingAccount => 'Membuat akun…';

  @override
  String get auth_haveAccountSignIn => 'Sudah punya akun? Masuk';

  @override
  String get auth_forgotPassword => 'Lupa kata sandi';

  @override
  String get auth_forgotPasswordSubtitle =>
      'Kami akan mengirim tautan ke email Anda.';

  @override
  String get auth_sendResetLink => 'Kirim tautan';

  @override
  String get auth_sending => 'Mengirim…';

  @override
  String get auth_saving => 'Menyimpan…';

  @override
  String get auth_checkYourEmail => 'Periksa email Anda';

  @override
  String auth_resetEmailSent(String email) {
    return 'Kami mengirim tautan ke $email.';
  }

  @override
  String get auth_resendEmail => 'Kirim Ulang';

  @override
  String get auth_newPassword => 'Kata sandi baru';

  @override
  String get auth_resetPasswordSubtitle =>
      'Pilih kata sandi yang akan Anda pakai untuk masuk.';

  @override
  String get auth_resetPasswordButton => 'Simpan kata sandi';

  @override
  String get auth_resetSuccess => 'Sekarang masuk dengan kata sandi baru.';

  @override
  String get auth_passwordChanged => 'Kata sandi diganti';

  @override
  String get auth_invalidResetLink => 'Tautan ini sudah tidak berlaku';

  @override
  String get auth_invalidResetLinkMessage =>
      'Tautan kedaluwarsa atau sudah dipakai.';

  @override
  String get auth_requestNewLink => 'Minta tautan lain';

  @override
  String get auth_deadLinkSign => 'Tidak berhasil';

  @override
  String get home_switchProject => 'Ganti proyek';

  @override
  String home_switchProjectNamed(String name) {
    return 'Proyek $name. Ganti proyek';
  }

  @override
  String profile_openFor(String name) {
    return 'Profil $name';
  }

  @override
  String get home_genres => 'Genre';

  @override
  String get home_latestRecordings => 'Rekaman terbaru';

  @override
  String get home_seeAll => 'Lihat semua';

  @override
  String get home_tableRecording => 'Rekaman';

  @override
  String get home_tableWhen => 'Kapan';

  @override
  String get home_tableState => 'Keadaan';

  @override
  String get home_inviteAsMember => 'Undangan bergabung sebagai anggota';

  @override
  String get home_inviteAsManager => 'Undangan bergabung sebagai manajer';

  @override
  String get home_needsDoing => 'Yang perlu dikerjakan';

  @override
  String get home_toSave => 'untuk disimpan';

  @override
  String get home_notSent => 'tidak terkirim';

  @override
  String get home_notFinished => 'belum selesai terkirim';

  @override
  String get home_resolve => 'Selesaikan';

  @override
  String get home_incomplete => 'tanpa data lengkap';

  @override
  String get home_complete => 'Lengkapi';

  @override
  String get home_offline =>
      'Tidak ada internet. Yang Anda rekam tetap tersimpan di sini.';

  @override
  String home_waitingInternet(int count) {
    return '$count menunggu internet';
  }

  @override
  String home_waitingWifi(int count) {
    return '$count menunggu Wi-Fi';
  }

  @override
  String get home_loadFailed => 'Proyek tidak dapat dimuat.';

  @override
  String get home_noProject => 'Anda belum berada di proyek mana pun';

  @override
  String get home_noProjectAskInvite =>
      'Minta orang yang mengelola proyek untuk mengundang Anda.';

  @override
  String get home_noProjectAcceptInvite => 'Terima undangan untuk memulai.';

  @override
  String get home_noProjectCreateOrAsk => 'Buat proyek atau minta undangan.';

  @override
  String get nav_recordOffNoProject =>
      'Rekam, nonaktif: Anda belum berada di proyek mana pun';

  @override
  String nav_recordingBand(String time) {
    return 'Merekam · $time';
  }

  @override
  String nav_recordingBandSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours jam, ',
      zero: '',
    );
    return 'Merekam, $_temp0$minutes menit dan $seconds detik. Kembali ke rekaman';
  }

  @override
  String get nav_recordingDiscSpoken => 'Merekam. Kembali ke rekaman';

  @override
  String format_spokenHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
    );
    return '$_temp0';
  }

  @override
  String format_spokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit',
    );
    return '$_temp0';
  }

  @override
  String format_spokenHoursAndMinutes(Object hours, Object minutes) {
    return '$hours $minutes';
  }

  @override
  String get home_noGenres => 'Proyek ini belum punya genre.';

  @override
  String get stats_recordings => 'rekaman';

  @override
  String get stats_recorded => 'direkam';

  @override
  String get stats_members => 'anggota';

  @override
  String get project_switchTitle => 'Ganti Proyek';

  @override
  String get project_viewProject => 'Lihat proyek';

  @override
  String get project_viewProjectHint => 'Narator, tim, dan angka';

  @override
  String get project_projects => 'Proyek';

  @override
  String get project_subtitle => 'Kelola koleksi Anda';

  @override
  String get project_noProjectsTitle => 'Belum ada proyek';

  @override
  String get project_noProjectsSubtitle =>
      'Buat proyek pertama Anda untuk mulai mengumpulkan cerita lisan.';

  @override
  String get project_newProject => 'Proyek Baru';

  @override
  String get project_projectNameRequired => 'Tulis nama proyek.';

  @override
  String get project_description => 'Deskripsi';

  @override
  String get project_descriptionHint => 'Tentang apa proyek ini';

  @override
  String get project_language => 'Bahasa';

  @override
  String get project_selectLanguage => 'Pilih bahasa';

  @override
  String get project_createProject => 'Buat Proyek';

  @override
  String get project_languageRequired => 'Pilih bahasa proyek.';

  @override
  String get project_created => 'Proyek dibuat';

  @override
  String get project_selectLanguageTitle => 'Bahasa';

  @override
  String get project_addLanguageTitle => 'Bahasa baru';

  @override
  String get project_addLanguageSubtitle =>
      'Tidak menemukan bahasanya? Tulis nama dan kodenya.';

  @override
  String get project_languageName => 'Nama';

  @override
  String get project_languageNameRequired => 'Tulis nama bahasa.';

  @override
  String get project_languageCode => 'Kode';

  @override
  String get project_languageCodeHint => 'Mis.: kos';

  @override
  String get project_languageCodeHelp => '1 sampai 3 huruf.';

  @override
  String get project_languageCodeRequired => 'Tulis kodenya.';

  @override
  String get project_languageCodeTooLong =>
      'Kode terdiri dari 1 sampai 3 huruf.';

  @override
  String get project_addLanguage => 'Tambah';

  @override
  String get project_noLanguagesFound => 'Tidak ada bahasa dengan nama itu.';

  @override
  String get project_addNewLanguage => 'Tambah bahasa lain';

  @override
  String project_addAsNewLanguage(String query) {
    return 'Tambah «$query»';
  }

  @override
  String get project_searchLanguages => 'Cari bahasa';

  @override
  String get projectSettings_updated => 'Proyek diperbarui';

  @override
  String get projectSettings_edit => 'Ubah';

  @override
  String get projectSettings_editTitle => 'Ubah proyek';

  @override
  String get projectSettings_saveFailed => 'Tidak bisa menyimpan. Coba lagi.';

  @override
  String get projectSettings_team => 'Tim';

  @override
  String get projectSettings_takeOutTitle => 'Keluarkan dari tim?';

  @override
  String projectSettings_takeOutMessage(String name) {
    return '$name tidak lagi melihat proyek ini.';
  }

  @override
  String projectSettings_memberLeft(String name) {
    return '$name keluar dari tim';
  }

  @override
  String get projectSettings_takeOutFailed =>
      'Tidak bisa mengeluarkan. Coba lagi.';

  @override
  String get projectSettings_teamEmpty => 'Belum ada orang di tim ini.';

  @override
  String get projectSettings_teamOffline =>
      'Tidak ada internet. Tim muncul saat Anda terhubung.';

  @override
  String get projectSettings_teamLoadFailed => 'Tim tidak dapat dimuat.';

  @override
  String projectSettings_memberYou(String name) {
    return '$name (Anda)';
  }

  @override
  String get projectSettings_takeOut => 'Keluarkan';

  @override
  String projectSettings_takeOutLabel(String name) {
    return 'Keluarkan $name dari tim';
  }

  @override
  String get projectSettings_inviteSent => 'Undangan berhasil dikirim';

  @override
  String get recording_selectGenre => 'Pilih Genre';

  @override
  String get recording_selectRegisterSubtitle => 'Pilih register bicara';

  @override
  String get recording_recordingStepSubtitle => 'Rekam cerita Anda';

  @override
  String get recording_reviewStep => 'Tinjau Rekaman';

  @override
  String get recording_reviewStepSubtitle => 'Dengarkan dan simpan';

  @override
  String get recording_noSubcategories => 'Tidak ada subkategori tersedia';

  @override
  String get recording_titleHint => 'Judul rekaman';

  @override
  String get recording_descriptionHint => 'Jelaskan rekaman ini';

  @override
  String recording_descriptionTooShort(int count) {
    return 'Jelaskan rekaman ini dengan minimal $count karakter';
  }

  @override
  String get recording_titleRequired => 'Judul tidak boleh kosong';

  @override
  String get recording_title => 'Judul';

  @override
  String get recording_description => 'Deskripsi';

  @override
  String get recording_editDetails => 'Edit detail';

  @override
  String get recording_editAudio => 'Edit audio';

  @override
  String get recording_name => 'Nama';

  @override
  String recording_narratorChange(String name) {
    return 'Pencerita: $name. Ganti';
  }

  @override
  String get recording_descriptionPlaceholder => 'Rekaman ini tentang apa';

  @override
  String get recording_nameTaken =>
      'Sudah ada rekaman dengan nama ini. Pilih nama lain.';

  @override
  String get recording_descriptionTooShortToSend =>
      'Tulis sedikit lagi agar bisa dikirim.';

  @override
  String get recording_detailsSaved => 'Detail disimpan';

  @override
  String get recording_saveRecording => 'Simpan Rekaman';

  @override
  String get recording_discard => 'Buang';

  @override
  String get recording_discardTitle => 'Buang Rekaman?';

  @override
  String get recording_discardMessage =>
      'Rekaman ini akan dihapus secara permanen.';

  @override
  String get recording_saved => 'Rekaman disimpan';

  @override
  String get saveForm_whoTold => 'Siapa yang bercerita?';

  @override
  String get saveForm_discard => 'Buang rekaman';

  @override
  String get saveForm_discarded => 'Rekaman dibuang';

  @override
  String get recording_newPartDiscarded => 'Bagian baru dibuang';

  @override
  String get saveForm_later => 'Nanti';

  @override
  String get saveForm_laterSpoken => 'Nanti. Rekaman tetap di «untuk disimpan»';

  @override
  String saveForm_descriptionHint(int count) {
    return 'minimal $count huruf';
  }

  @override
  String get saveForm_theRecording => 'Rekaman';

  @override
  String saveForm_recordedWhen(String when) {
    return 'Direkam $when';
  }

  @override
  String get saveForm_saveAndSend => 'Simpan dan kirim';

  @override
  String get saveForm_sendsToProject =>
      'Setelah disimpan, rekaman langsung masuk ke proyek.';

  @override
  String get saveForm_closeTabHint =>
      'Jika tab ditutup, Anda bisa melanjutkan nanti di Rekaman.';

  @override
  String saveForm_sendStopped(int percent) {
    return 'Pengiriman berhenti di $percent%. Audio tersimpan di browser ini.';
  }

  @override
  String get saveForm_sendDiscarded => 'Pengiriman dibuang';

  @override
  String get saveForm_savedAndSent => 'Rekaman disimpan dan dikirim';

  @override
  String get saveForm_titleTaken =>
      'Sudah ada rekaman dengan nama itu. Pilih nama lain.';

  @override
  String get saveForm_genre => 'Genre';

  @override
  String get saveForm_speech => 'Bagaimana tuturannya';

  @override
  String saveForm_subcategoryOf(String genre) {
    return 'Subkategori $genre';
  }

  @override
  String get saveForm_incompleteNote =>
      'Tanpa klasifikasi lengkap, rekaman tetap di «Belum lengkap» sampai Anda melengkapinya.';

  @override
  String get saveForm_titleOptional => 'Judul (opsional)';

  @override
  String get saveForm_laterWebSpoken =>
      'Nanti. Rekaman tetap di «untuk disimpan», di browser ini';

  @override
  String get saveForm_other => 'Lainnya';

  @override
  String get saveForm_otherPerson => 'Pilih orang lain';

  @override
  String saveForm_stepOf(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get saveForm_recordedNow => 'baru direkam';

  @override
  String saveForm_keptWhen(String when) {
    return 'disimpan $when';
  }

  @override
  String get saveForm_whatAbout => 'Tentang apa?';

  @override
  String get saveForm_whatAboutRecording => 'Rekaman ini tentang apa?';

  @override
  String get saveForm_aboutExample =>
      'Mis.: Seu Joaquim mengenang kepindahan desa.';

  @override
  String get recording_fichaComplete => 'Data lengkap';

  @override
  String recording_fichaOnlyThisLeft(String recording) {
    return '$recording. Hanya ini yang kurang di datanya.';
  }

  @override
  String recording_fichaOf(String recording) {
    return '$recording.';
  }

  @override
  String get saveForm_whatGenre => 'Genre apa?';

  @override
  String saveForm_whatKind(String genre) {
    return 'Jenis $genre apa?';
  }

  @override
  String get saveForm_howWasSpeech => 'Bagaimana tuturannya?';

  @override
  String get saveForm_saved => 'Tersimpan';

  @override
  String get saveForm_laterSavedSpoken =>
      'Nanti. Rekaman sudah tersimpan dan menunggu di «Belum lengkap»';

  @override
  String saveForm_atLeastLetters(int count) {
    return 'Minimal $count huruf.';
  }

  @override
  String saveForm_lettersMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kurang $count huruf',
    );
    return '$_temp0';
  }

  @override
  String get recording_uploading => 'Mengunggah rekaman…';

  @override
  String recording_uploadFailed(String error) {
    return 'Pengunggahan gagal: $error';
  }

  @override
  String get recording_serviceNotificationStopAction => 'Berhenti';

  @override
  String get recording_notFound => 'Rekaman tidak ditemukan';

  @override
  String get recording_gone => 'Rekaman ini sudah tidak ada di sini.';

  @override
  String get recording_seeRecordings => 'Lihat rekaman';

  @override
  String get recording_splitRecording => 'Edit Rekaman';

  @override
  String get recording_moveCategory => 'Pindah Kategori';

  @override
  String get recording_downloadAudio => 'Unduh Audio';

  @override
  String get recording_downloadAudioMessage =>
      'File audio tidak tersimpan di perangkat ini. Apakah Anda ingin mengunduhnya untuk memotong?';

  @override
  String get recording_downloadBeforeCutTitle => 'Unduh sebelum memotong';

  @override
  String get recording_notOnThisDevice =>
      'Rekaman ini tidak ada di perangkat ini.';

  @override
  String get common_notNow => 'Nanti saja';

  @override
  String get recording_audioNotAvailable => 'File audio tidak tersedia';

  @override
  String get recording_deleteTitle => 'Hapus Rekaman';

  @override
  String get recording_deleteMessage =>
      'Ini akan menghapus rekaman ini secara permanen dari perangkat Anda. Jika sudah diunggah, rekaman juga akan dihapus dari server. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get recording_deleteNoPermission =>
      'Anda tidak memiliki izin untuk menghapus rekaman ini';

  @override
  String get recording_deleteFailed => 'Gagal menghapus rekaman';

  @override
  String get recording_deleteEverywhereTitle => 'Hapus dari semua tempat?';

  @override
  String get recording_deleteEverywhereMessage => 'Ini tidak bisa dibatalkan.';

  @override
  String get recording_deleted => 'Rekaman dihapus';

  @override
  String get recording_deleteFailedLocal =>
      'Gagal menghapus dari server. Menghapus secara lokal.';

  @override
  String get recording_cleaningStatusFailed =>
      'Gagal memperbarui status pembersihan di server';

  @override
  String get recording_savedOnDeviceOnly =>
      'Disimpan di perangkat ini — server belum menerima perubahan ini. Perubahan akan terkirim sendiri saat koneksi kembali.';

  @override
  String get recording_updateNoPermission =>
      'Anda tidak memiliki izin untuk memperbarui rekaman ini';

  @override
  String get recording_moveNoPermission =>
      'Anda tidak memiliki izin untuk memindahkan rekaman ini';

  @override
  String get recording_movedSuccess => 'Rekaman berhasil dipindahkan';

  @override
  String get recording_updateFailed => 'Gagal memperbarui di server';

  @override
  String get recording_exportAudio => 'Ekspor audio';

  @override
  String get recording_exportShareFailed => 'Gagal membagikan file audio';

  @override
  String get recording_replaceAudio => 'Ganti audio';

  @override
  String get recording_menuDownloadAudio => 'Unduh audio';

  @override
  String get recording_menuReplaceAudio => 'Ganti audio';

  @override
  String get recording_menuMarkCleaning => 'Tandai untuk dibersihkan';

  @override
  String get recording_menuUnmarkCleaning => 'Hapus tanda pembersihan';

  @override
  String get recording_downloadingAudio => 'Mengunduh audio';

  @override
  String get recording_downloadAudioFailed =>
      'Audio tidak bisa diunduh. Coba lagi.';

  @override
  String get recording_downloadNeedsInternet =>
      'Perlu internet untuk mengunduh audio.';

  @override
  String get recording_markedForCleaning => 'Ditandai untuk dibersihkan';

  @override
  String get recording_replaceTitle => 'Ganti audio?';

  @override
  String get recording_replaceMessage =>
      'Audio saat ini akan dipindahkan ke tempat sampah 24 jam dan ditukar dengan file yang Anda pilih. Hanya file audio dengan format yang sama dengan aslinya yang dapat digunakan.';

  @override
  String get recording_replaceReuploadNotice =>
      'Rekaman ini sudah diunggah. File baru akan menimpanya di server.';

  @override
  String get recording_replaceConfirm => 'Ganti';

  @override
  String recording_replaceFormatMismatch(String format) {
    return 'Pilih file $format, seperti aslinya.';
  }

  @override
  String get recording_replaceInvalidAudio =>
      'Tidak dapat membaca file audio yang dipilih';

  @override
  String get recording_replaceSuccess => 'Audio diganti';

  @override
  String get recording_replaceForGoodTitle => 'Ganti audio?';

  @override
  String get recording_replaceForGoodMessage =>
      'Audio proyek diganti dengan file yang Anda pilih. Ini tidak bisa dibatalkan.';

  @override
  String get recording_replaceForGoodConfirm => 'Ganti';

  @override
  String get recording_replaceFailed => 'Gagal mengganti audio';

  @override
  String get recording_replaceNotAvailableWeb =>
      'Penggantian audio tidak tersedia di aplikasi web';

  @override
  String get recordings_title => 'Rekaman';

  @override
  String get recordings_searchHint => 'Cari';

  @override
  String get recordings_importAudio => 'Impor audio';

  @override
  String get recordings_filterIdle =>
      'Saring menurut genre, pencerita, atau perekam';

  @override
  String recordings_filterOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saring, $count filter aktif',
      one: 'Saring, 1 filter aktif',
    );
    return '$_temp0';
  }

  @override
  String get recordings_selectProject => 'Pilih proyek';

  @override
  String get recordings_selectProjectSubtitle =>
      'Pilih proyek untuk melihat rekamannya';

  @override
  String get recordings_chooseProject => 'Pilih proyek';

  @override
  String get recordings_noRecordings => 'Belum ada rekaman';

  @override
  String get recordings_noRecordingsSubtitle =>
      'Ketuk mikrofon untuk merekam cerita pertama Anda, atau impor file audio.';

  @override
  String get recordings_import => 'Impor';

  @override
  String get recordings_emptyProjectTitle => 'Belum ada rekaman di proyek ini.';

  @override
  String get recordings_emptyProjectHint =>
      'Rekam atau seret audio ke layar ini.';

  @override
  String get recordings_offlineFilterTitle => 'Tidak tersedia offline';

  @override
  String get recordings_offlineFilterDescription =>
      'Server yang menentukan rekaman mana yang masih memerlukan detail. Sambungkan kembali untuk melihatnya, atau hapus filter untuk menelusuri semua yang ada di perangkat ini.';

  @override
  String get recordings_filterErrorTitle => 'Tidak bisa memeriksa sekarang';

  @override
  String get recordings_filterErrorDescription =>
      'Server tidak menjawab, jadi kami tidak bisa menyebutkan rekaman mana yang masih memerlukan detail. Coba lagi, atau hapus filter untuk menelusuri semua yang ada di perangkat ini.';

  @override
  String recordings_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman',
      one: '1 rekaman',
    );
    return '$_temp0';
  }

  @override
  String get sendState_onDevice => 'Di perangkat';

  @override
  String get sendState_sending => 'Mengirim';

  @override
  String get sendState_sent => 'Terkirim';

  @override
  String get sendState_missingDetails => 'Data belum lengkap';

  @override
  String get sendState_paused => 'Berhenti';

  @override
  String get sendState_pausedWhileRecording => 'Dijeda saat Anda merekam';

  @override
  String get common_moreActions => 'Aksi lainnya';

  @override
  String get recordings_noStoryteller => 'Tanpa pencerita';

  @override
  String get when_now => 'sekarang';

  @override
  String when_minutesAgo(int count) {
    return '$count mnt lalu';
  }

  @override
  String when_hoursAgo(int count) {
    return '$count jam lalu';
  }

  @override
  String get when_today => 'hari ini';

  @override
  String get when_yesterday => 'kemarin';

  @override
  String get sendState_needsYou => 'Perlu Anda';

  @override
  String sendState_sendingPercent(int percent) {
    return 'Mengirim $percent%';
  }

  @override
  String get recording_descriptionGapMessage =>
      'Rekaman ini tidak dapat diunggah sampai Anda menambahkan deskripsi yang lebih panjang.';

  @override
  String get recording_uploadExhaustedMessage =>
      'Unggahan berhenti setelah beberapa percobaan. Anda dapat mencoba lagi.';

  @override
  String get recording_uploadStoppedNoNetwork => 'Tidak ada internet.';

  @override
  String get recording_uploadStoppedProjectRefused =>
      'Proyek tidak mengizinkannya dikirim.';

  @override
  String get recording_fileMissingMessage =>
      'Berkas audio rekaman ini tidak ada lagi di perangkat ini, jadi tidak dapat diunggah.';

  @override
  String get recording_duplicateTitleTitle => 'Nama sudah digunakan';

  @override
  String recording_duplicateTitleMessage(String title) {
    return 'Audio bernama \"$title\" sudah ada di proyek ini. Pilih nama lain.';
  }

  @override
  String get recordings_retryFailedUploads => 'Coba unggah lagi';

  @override
  String recordings_retryQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman kembali ke antrean unggah',
      one: '1 rekaman kembali ke antrean unggah',
      zero: 'Tidak ada unggahan untuk dicoba lagi',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryFailed => 'Tidak dapat mengantrekan unggahan lagi';

  @override
  String get trim_title => 'Edit Rekaman';

  @override
  String get trim_notFound => 'Rekaman tidak ditemukan';

  @override
  String get trim_opening => 'Membuka audio';

  @override
  String get trim_openFailed => 'Audio rekaman ini tidak bisa dibuka.';

  @override
  String get trim_leaveQuestion => 'Keluar tanpa menyimpan?';

  @override
  String get trim_leaveBody => 'Potongan yang Anda buat akan hilang.';

  @override
  String get trim_leaveAction => 'Keluar tanpa menyimpan';

  @override
  String get trim_saving => 'Menyimpan';

  @override
  String get trim_savingCut => 'Menyimpan potongan';

  @override
  String get trim_audioUrlNotAvailable => 'Audio rekaman ini belum tersedia.';

  @override
  String get trim_localNotAvailable =>
      'File audio lokal tidak tersedia. Unduh rekaman terlebih dahulu.';

  @override
  String get trim_atLeastOneSegment => 'Harus tersisa satu bagian rekaman.';

  @override
  String get trim_segments => 'Segmen';

  @override
  String get trim_restoreAll => 'Pulihkan semua';

  @override
  String get trim_instructions =>
      'Ketuk pada gelombang suara di atas untuk menempatkan\npenanda pembagian dan membagi rekaman ini';

  @override
  String get trim_splitting => 'Sedang membagi';

  @override
  String trim_saveSegments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Simpan $count segmen',
      one: 'Simpan 1 segmen',
    );
    return '$_temp0';
  }

  @override
  String get trim_addSplitsFirst => 'Tambahkan pembagian terlebih dahulu';

  @override
  String get trim_applyBoost => 'Terapkan volume';

  @override
  String get trim_boostApplied => 'Volume diterapkan';

  @override
  String trim_savedSegments(int kept, int removed) {
    return 'Tersimpan $kept segmen, dihapus $removed';
  }

  @override
  String trim_splitInto(int count) {
    return 'Bagi menjadi $count rekaman';
  }

  @override
  String get trim_saveChoiceBody =>
      'Hanya \"Simpan sebagai rekaman baru\" yang mempertahankan rekaman asli.';

  @override
  String get trim_keepSegmentsSeparate => 'Biarkan segmen terpisah';

  @override
  String get trim_saveAsNewRecording => 'Simpan sebagai rekaman baru';

  @override
  String get trim_removeStretch => 'Hapus bagian';

  @override
  String get trim_savedAsNewRecording => 'Disimpan sebagai rekaman baru';

  @override
  String get trim_cutSaved => 'Potongan disimpan';

  @override
  String get trim_volumeAdjusted => 'Volume disesuaikan';

  @override
  String get trim_saveCutTitle => 'Simpan potongan';

  @override
  String get trim_saveOver => 'Simpan menimpa';

  @override
  String get trim_saveOverMeta => 'Hanya sisanya yang tetap ada.';

  @override
  String get trim_saveAsNew => 'Simpan sebagai baru';

  @override
  String get trim_saveAsNewMeta => 'Aslinya tetap sama.';

  @override
  String get trim_stretchRemoved => 'Bagian dihapus';

  @override
  String get trim_saveConfirmTitle => 'Simpan perubahan?';

  @override
  String get trim_copyFromPrevious => 'Salin dari sebelumnya';

  @override
  String get trim_volume => 'Volume';

  @override
  String get trim_volumeQuieter => 'Lebih pelan';

  @override
  String get trim_volumeNormal => 'Sedang';

  @override
  String get trim_volumeLouder => 'Lebih keras';

  @override
  String get trim_cutTitle => 'Potong';

  @override
  String get trim_listen => 'Dengarkan';

  @override
  String get trim_lookCloser => 'Lihat dari dekat';

  @override
  String get trim_lookCloserGroup => 'Lihat gelombang dari dekat';

  @override
  String trim_cutStart(String time) {
    return 'Awal $time';
  }

  @override
  String trim_cutKeeps(String time) {
    return 'Tersisa $time';
  }

  @override
  String trim_keptOfTotal(String kept, String total) {
    return 'Tersisa $kept dari $total';
  }

  @override
  String trim_cutEnd(String time) {
    return 'Akhir $time';
  }

  @override
  String get trim_cutEndsHint => 'Seret cakram untuk membuang awal atau akhir.';

  @override
  String get trim_cutStartDisc => 'Awal: seret untuk membuang awal';

  @override
  String get trim_cutEndDisc => 'Akhir: seret untuk membuang akhir';

  @override
  String get trim_takeOutStretch => 'Buang satu bagian';

  @override
  String get trim_divideIntoParts => 'Bagi menjadi beberapa';

  @override
  String trim_stretchStarts(String time) {
    return 'Mulai $time';
  }

  @override
  String trim_stretchLength(String time) {
    return 'Bagian $time';
  }

  @override
  String trim_stretchEnds(String time) {
    return 'Selesai $time';
  }

  @override
  String get trim_markStretchHint =>
      'Seret kedua cakram untuk menandai bagian yang dibuang.';

  @override
  String get trim_takeOut => 'Buang bagian';

  @override
  String trim_takenOut(String start, String end) {
    return 'Dibuang $start sampai $end';
  }

  @override
  String get trim_takeOutAnother => 'Buang bagian lain';

  @override
  String get trim_stretchTakenHere => 'Di sini satu bagian dibuang';

  @override
  String trim_divisionAt(String time) {
    return 'Pembagian di $time';
  }

  @override
  String trim_partNumber(int n) {
    return 'Bagian $n';
  }

  @override
  String trim_partNumberOut(int n) {
    return 'Bagian $n · dikeluarkan';
  }

  @override
  String trim_divisionDrag(String time) {
    return 'Pembagian di $time. Seret untuk memindahkan';
  }

  @override
  String get trim_divideTitle => 'Dibagi di mana?';

  @override
  String trim_divideHere(String time) {
    return 'Bagi di sini · $time';
  }

  @override
  String get trim_webWaveHint =>
      'Klik gelombang untuk mendengar dari situ. Seret pembagian untuk mengubah letaknya.';

  @override
  String trim_divideAtTime(String time) {
    return 'Bagi di $time';
  }

  @override
  String trim_divisionCount(int divisions, int parts) {
    String _temp0 = intl.Intl.pluralLogic(
      divisions,
      locale: localeName,
      other: '$divisions pembagian',
      one: '1 pembagian',
    );
    String _temp1 = intl.Intl.pluralLogic(
      parts,
      locale: localeName,
      other: '$parts bagian',
      one: '1 bagian',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get trim_noDivision => 'Belum ada pembagian';

  @override
  String get trim_undoLastDivision => 'Batalkan yang terakhir';

  @override
  String get trim_partsTitle => 'Bagian-bagian';

  @override
  String get trim_partsBack => 'Kembali ke pembagian';

  @override
  String get trim_partsLead =>
      'Setiap bagian menjadi rekaman. Ketuk salah satu untuk mendengar atau mengubahnya.';

  @override
  String get trim_partSameAsRecording => 'Sama dengan rekaman';

  @override
  String get trim_backToParts => 'Kembali ke bagian';

  @override
  String trim_sameAsPart(int n) {
    return 'Sama dengan bagian $n';
  }

  @override
  String get trim_applyToAllParts => 'Terapkan ke semua bagian';

  @override
  String get trim_partDone => 'Selesai';

  @override
  String get trim_partTakenOut => 'Dikeluarkan: tidak menjadi rekaman';

  @override
  String get trim_partsHeading => 'Bagian';

  @override
  String get trim_joinAll => 'Gabungkan semua lagi';

  @override
  String get trim_partsHint =>
      'Klik sebuah bagian untuk memberinya klasifikasi lain. Setiap bagian menjadi rekaman.';

  @override
  String trim_listenPart(int n) {
    return 'Dengarkan bagian $n';
  }

  @override
  String get trim_partTakeOut => 'Keluarkan';

  @override
  String trim_partTakeOutLabel(int n) {
    return 'Keluarkan bagian $n';
  }

  @override
  String get trim_partTakeOutThis => 'Keluarkan bagian ini';

  @override
  String trim_partSeconds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n detik',
      zero: '0 detik',
    );
    return '$_temp0';
  }

  @override
  String get trim_partOtherClassification => 'Klasifikasi lain';

  @override
  String get trim_partOtherClassificationHint =>
      'Pilih genre, subkategori, dan cara bicaranya';

  @override
  String get trim_partOut => 'Dikeluarkan';

  @override
  String trim_saveParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Simpan $count bagian',
      one: 'Simpan 1 bagian',
    );
    return '$_temp0';
  }

  @override
  String trim_divideQuestion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bagi menjadi $count rekaman?',
      one: 'Bagi menjadi 1 rekaman?',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekaman asli dihapus dan $count bagian tetap, masing-masing sebagai rekaman. Tindakan ini tidak dapat dibatalkan.',
      one:
          'Rekaman asli dihapus dan bagian itu tetap sebagai rekaman. Tindakan ini tidak dapat dibatalkan.',
    );
    return '$_temp0';
  }

  @override
  String trim_divideBodyTakenOut(int count, int out) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekaman asli dihapus dan $count bagian tetap, masing-masing sebagai rekaman.',
      one: 'Rekaman asli dihapus dan bagian itu tetap sebagai rekaman.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Bagian-bagian yang dikeluarkan dibuang.',
      one: 'Bagian yang dikeluarkan dibuang.',
    );
    return '$_temp0 $_temp1 Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get trim_divide => 'Bagi';

  @override
  String trim_dividedInto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dibagi menjadi $count rekaman',
      one: 'Dibagi menjadi 1 rekaman',
    );
    return '$_temp0';
  }

  @override
  String get trim_stretchStartDisc => 'Awal bagian';

  @override
  String get trim_stretchEndDisc => 'Akhir bagian';

  @override
  String get trim_somethingMustRemain =>
      'Harus ada bagian rekaman yang tersisa.';

  @override
  String get trim_dividingDontClose => 'Sedang membagi, jangan tutup tab';

  @override
  String get trim_savingDontClose => 'Sedang menyimpan, jangan tutup tab';

  @override
  String get trim_stillRunning =>
      'Belum selesai. Perubahan akan muncul di sini setelah siap.';

  @override
  String get trim_secondaryEqualsPrimary =>
      'Klasifikasi alternatif rekaman ini sama dengan klasifikasi utamanya. Perbaiki sebelum membagi.';

  @override
  String get common_fix => 'Perbaiki';

  @override
  String trim_webDivideBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Rekaman asli dihapus, dan $count bagian tetap sebagai rekaman. Tindakan ini tidak dapat dibatalkan.',
    );
    return '$_temp0';
  }

  @override
  String trim_webDivideBodyTakenOut(int count, int out, String parts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekaman asli dihapus, dan $count bagian tetap sebagai rekaman.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      out,
      locale: localeName,
      other: 'Bagian $parts dibuang.',
    );
    return '$_temp0 $_temp1 Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get trim_saveVolumeQuestion => 'Simpan volume?';

  @override
  String get trim_saveVolumeBody =>
      'Rekaman diganti dengan yang baru, dengan volume yang diubah. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get trim_volumeSaved => 'Volume disimpan';

  @override
  String get trim_notSaved => 'Gagal menyimpan.';

  @override
  String get common_see => 'Lihat';

  @override
  String trim_recordedOn(String date) {
    return 'direkam pada $date';
  }

  @override
  String trim_zoomLevel(int level) {
    return '$level×';
  }

  @override
  String get import_title => 'Impor Audio';

  @override
  String get import_introTitle => 'Bawa audio dari perangkat';

  @override
  String get import_introNote => 'Anda melengkapi data nanti.';

  @override
  String get import_chooseFiles => 'Pilih berkas';

  @override
  String get import_formatsLine =>
      'MP3, WAV, M4A atau OGG · hingga 2 GB per berkas';

  @override
  String import_reading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Membaca $count audio…',
      one: 'Membaca 1 audio…',
    );
    return '$_temp0';
  }

  @override
  String get import_readingLabel => 'Membaca audio';

  @override
  String get import_selectGenre => 'Pilih Genre';

  @override
  String get import_selectSubcategory => 'Pilih Subkategori';

  @override
  String get import_selectRegister => 'Pilih Register';

  @override
  String get import_confirmImport => 'Konfirmasi Impor';

  @override
  String get import_analyzing => 'Menganalisis file audio...';

  @override
  String get import_selectFile => 'Pilih file audio untuk diimpor';

  @override
  String get import_chooseFile => 'Pilih File';

  @override
  String get import_accessFailed => 'Tidak dapat mengakses file yang dipilih';

  @override
  String get import_unknownFile => 'File tidak dikenal';

  @override
  String get import_importAndSave => 'Impor dan Simpan';

  @override
  String import_countFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get import_emptyFile => 'file kosong';

  @override
  String import_importedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio diimpor',
      one: '1 audio diimpor',
    );
    return '$_temp0';
  }

  @override
  String get import_dropHint => 'Jatuhkan berkas audio untuk diimpor';

  @override
  String get import_dropActive => 'Lepaskan untuk mengimpor';

  @override
  String get import_pickFailed => 'Berkas tidak bisa dibuka.';

  @override
  String import_writeFailed(String name) {
    return '$name tidak masuk.';
  }

  @override
  String import_didNotOpen(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count berkas tidak terbuka: $names. Gunakan MP3, WAV, M4A, atau OGG.',
      one: '1 berkas tidak terbuka: $names. Gunakan MP3, WAV, M4A, atau OGG.',
    );
    return '$_temp0';
  }

  @override
  String import_cannotPlay(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count berkas tidak terbuka: $names. Simpan lagi sebagai WAV biasa atau M4A.',
      one: '$names tidak terbuka. Simpan lagi sebagai WAV biasa atau M4A.',
    );
    return '$_temp0';
  }

  @override
  String import_tooLarge(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count berkas melebihi 2 GB: $names.',
      one: '1 berkas melebihi 2 GB: $names.',
    );
    return '$_temp0';
  }

  @override
  String get recording_resumePromptTitle => 'Lanjutkan unggahan yang terhenti';

  @override
  String recording_resumePromptBodyStored(String name, String size) {
    return '\"$name\" ($size) belum selesai diunggah. Lanjutkan dari tempat berhentinya.';
  }

  @override
  String recording_resumePromptBodyPickFile(String name, String size) {
    return '\"$name\" ($size) belum selesai diunggah. Pilih lagi berkas yang sama untuk melanjutkan.';
  }

  @override
  String get recording_resumeSizeMismatch =>
      'Itu berkas yang berbeda. Pilih berkas yang sama persis dengan yang sedang Anda unggah.';

  @override
  String recording_sendStoppedAt(int percent) {
    return 'pengiriman berhenti di $percent%';
  }

  @override
  String recording_stoppedPickFile(String name, String duration) {
    return '$name · $duration. Pilih lagi berkas yang sama untuk melanjutkan.';
  }

  @override
  String get recording_pickFileAgain => 'Pilih berkas';

  @override
  String import_largeFileWarning(String size) {
    return 'Berkas besar ($size). Biarkan tab ini terbuka hingga unggahan selesai.';
  }

  @override
  String get import_dropTitle => 'Seret audio ke sini';

  @override
  String get import_needsDescription =>
      'Setiap audio perlu deskripsi sebelum dikirim.';

  @override
  String import_toSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio untuk dikirim',
      one: '1 audio untuk dikirim',
    );
    return '$_temp0';
  }

  @override
  String import_takeOff(String name) {
    return 'Hapus $name dari daftar';
  }

  @override
  String get import_descriptionHint =>
      'Tentang apa audio ini, minimal 20 huruf';

  @override
  String get import_genreField => 'Genre dan subkategori';

  @override
  String get import_speechField => 'Bagaimana tuturannya';

  @override
  String get import_toldByField => 'Siapa yang bercerita';

  @override
  String get import_chooseLater => 'Pilih nanti';

  @override
  String get import_dropMore => 'Seret audio lain ke sini';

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
      'Setiap audio perlu deskripsi. Tanpa genre, subkategori, cara bertutur, atau pencerita, audio tetap diunggah dan berada di «Belum lengkap» sampai dilengkapi. Saat Anda mengetuk «Kirim», audio langsung diunggah.';

  @override
  String import_sendCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kirim $count audio',
      one: 'Kirim 1 audio',
    );
    return '$_temp0';
  }

  @override
  String get import_describeIt =>
      'Tulis tentang apa audio ini, minimal 20 huruf.';

  @override
  String import_undescribed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio belum punya deskripsi.',
      one: '1 audio belum punya deskripsi.',
    );
    return '$_temp0';
  }

  @override
  String get import_done => 'Selesai';

  @override
  String get import_withoutGenre =>
      'Tanpa genre, audio masuk sebagai «Belum diklasifikasi».';

  @override
  String get import_sameForAll => 'Genre dan pencerita yang sama untuk semua';

  @override
  String get sendState_queued => 'Dalam antrean';

  @override
  String get import_keepTabOpen => 'Jangan tutup tab selama mengirim.';

  @override
  String import_sentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count audio terkirim',
      one: '1 audio terkirim',
    );
    return '$_temp0';
  }

  @override
  String get import_view => 'Lihat';

  @override
  String get sendState_notSent => 'Tidak terkirim';

  @override
  String import_notSentName(String name) {
    return '$name tidak terkirim.';
  }

  @override
  String get moveCategory_title => 'Pindah Kategori';

  @override
  String get moveCategory_genre => 'Genre';

  @override
  String get moveCategory_subcategory => 'Subkategori';

  @override
  String get moveCategory_selectSubcategory => 'Pilih subkategori';

  @override
  String get cleaning_needsCleaning => 'Perlu Pembersihan';

  @override
  String get cleaning_cleaning => 'Membersihkan...';

  @override
  String get cleaning_cleaned => 'Bersih';

  @override
  String get cleaning_cleanFailed => 'Pembersihan Gagal';

  @override
  String get sync_uploading => 'Mengunggah...';

  @override
  String sync_pending(int count) {
    return '$count tertunda';
  }

  @override
  String get sync_waitingForWifi =>
      'Unggahan menunggu Wi-Fi. Matikan \"Unggah hanya melalui Wi-Fi\" untuk mengirim lewat data seluler.';

  @override
  String get profile_photoUpdated => 'Foto profil diperbarui';

  @override
  String get profile_editName => 'Edit nama tampilan';

  @override
  String get profile_nameHint => 'Nama Anda';

  @override
  String get profile_nameUpdated => 'Nama diperbarui';

  @override
  String get profile_uploadingPhoto => 'Mengunggah foto';

  @override
  String get profile_photoFailed => 'Foto tidak bisa diganti. Coba lagi.';

  @override
  String profile_version(String version) {
    return 'Versi $version';
  }

  @override
  String get profile_administration => 'Administrasi';

  @override
  String get profile_adminDashboard => 'Dasbor Admin';

  @override
  String get profile_adminSubtitle => 'Proyek & pembersihan';

  @override
  String get profile_account => 'Akun';

  @override
  String get profile_logOut => 'Keluar';

  @override
  String get profile_deleteAccount => 'Hapus akun';

  @override
  String get profile_deleteAccountTitle => 'Hapus akun Anda?';

  @override
  String get profile_deleteAccountFailed =>
      'Akun tidak bisa dihapus. Coba lagi.';

  @override
  String get profile_deleteAccountWarning =>
      'Tindakan ini bersifat permanen dan tidak dapat dibatalkan. Akun Anda akan dihapus, tetapi rekaman yang telah diunggah akan dipertahankan untuk proyek bahasa.';

  @override
  String profile_typeDelete(String word) {
    return 'Ketik $word untuk mengonfirmasi';
  }

  @override
  String get profile_clearCacheTitle => 'Kosongkan ruang?';

  @override
  String get profile_clearCacheMessage =>
      'Menghapus dari perangkat rekaman yang sudah terkirim. Yang belum terkirim tetap di sini.';

  @override
  String get profile_cacheCleared => 'Ruang sudah dikosongkan';

  @override
  String profile_cacheClearedKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ruang sudah dikosongkan. $count rekaman tetap ada, karena belum terkirim.',
      one:
          'Ruang sudah dikosongkan. 1 rekaman tetap ada, karena belum terkirim.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheKeptUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman tetap ada, karena belum terkirim.',
      one: '1 rekaman tetap ada, karena belum terkirim.',
    );
    return '$_temp0';
  }

  @override
  String profile_cacheNotFreed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman tidak dapat dihapus. Ruang itu tidak dikosongkan.',
      one: '1 rekaman tidak dapat dihapus. Ruang itu tidak dikosongkan.',
    );
    return '$_temp0';
  }

  @override
  String profile_joinedSuccess(String name) {
    return 'Berhasil bergabung dengan \"$name\"';
  }

  @override
  String get profile_inviteDeclined => 'Undangan ditolak';

  @override
  String get profile_language => 'Bahasa';

  @override
  String profile_lastSync(String time) {
    return 'Sinkronisasi terakhir: $time';
  }

  @override
  String get profile_send => 'Pengiriman';

  @override
  String profile_waitingToSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu dikirim',
    );
    return '$_temp0';
  }

  @override
  String profile_sendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengirim $count rekaman',
    );
    return '$_temp0';
  }

  @override
  String get profile_allSent => 'Semua terkirim';

  @override
  String get profile_syncNow => 'Sinkronkan Sekarang';

  @override
  String get profile_wifiOnly => 'Unggah hanya melalui Wi-Fi';

  @override
  String get profile_autoRemove => 'Hapus dari perangkat yang sudah terkirim';

  @override
  String get profile_clearCache => 'Kosongkan ruang sekarang';

  @override
  String get profile_device => 'Perangkat';

  @override
  String get profile_deviceSpace => 'Ruang di perangkat';

  @override
  String profile_freeSpace(String size) {
    return '$size kosong';
  }

  @override
  String profile_recordingsUse(String size) {
    return 'Rekaman memakai $size';
  }

  @override
  String get profile_freeSpaceUnknown => 'Ruang kosong';

  @override
  String get profile_cannotMeasure => 'Tidak bisa diukur sekarang';

  @override
  String get profile_freeUp => 'Kosongkan';

  @override
  String get profile_decline => 'Tolak';

  @override
  String get profile_accept => 'Terima';

  @override
  String get admin_title => 'Administrasi';

  @override
  String get admin_overview => 'Ringkasan';

  @override
  String get admin_projects => 'Proyek';

  @override
  String get admin_cleaning => 'Pembersihan';

  @override
  String get admin_accessRequired => 'Hanya untuk administrator platform.';

  @override
  String get admin_offline =>
      'Tidak ada internet. Angka muncul lagi saat internet kembali.';

  @override
  String get admin_statsNotLoaded =>
      'Angka tidak dapat dimuat. Tarik ke bawah untuk mencoba lagi.';

  @override
  String get admin_projectsNotLoaded =>
      'Proyek tidak dapat dimuat. Tarik ke bawah untuk mencoba lagi.';

  @override
  String get admin_cleaningNotLoaded =>
      'Antrean pembersihan tidak dapat dimuat. Tarik ke bawah untuk mencoba lagi.';

  @override
  String get admin_statsNotLoadedWeb => 'Angka tidak dapat dimuat.';

  @override
  String get admin_projectsNotLoadedWeb => 'Proyek tidak dapat dimuat.';

  @override
  String get admin_cleaningNotLoadedWeb =>
      'Antrean pembersihan tidak dapat dimuat.';

  @override
  String get admin_totalProjects => 'proyek';

  @override
  String get admin_languages => 'bahasa';

  @override
  String get admin_recordings => 'rekaman';

  @override
  String get admin_totalHours => 'total terekam';

  @override
  String get admin_activeUsers => 'orang aktif';

  @override
  String get admin_projectName => 'Nama';

  @override
  String get admin_projectColumn => 'Proyek';

  @override
  String get admin_projectLanguage => 'Bahasa';

  @override
  String get admin_projectMembers => 'Anggota';

  @override
  String get admin_projectRecordings => 'Rekaman';

  @override
  String get admin_projectDuration => 'Durasi';

  @override
  String get admin_projectCreated => 'Dibuat';

  @override
  String get admin_noProjects => 'Belum ada proyek.';

  @override
  String get admin_unknownLanguage => 'Bahasa tidak dikenal';

  @override
  String get admin_allProjects => 'Semua proyek';

  @override
  String admin_projectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyek',
    );
    return '$_temp0';
  }

  @override
  String admin_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anggota',
    );
    return '$_temp0';
  }

  @override
  String admin_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman',
    );
    return '$_temp0';
  }

  @override
  String get admin_noRecordings => 'tidak ada rekaman';

  @override
  String get admin_descriptionOptional => 'Deskripsi (opsional)';

  @override
  String admin_cleanSelected(int count) {
    return 'Bersihkan Terpilih ($count)';
  }

  @override
  String get admin_refreshCleaning => 'Perbarui antrean pembersihan';

  @override
  String get admin_noCleaningRecordings =>
      'Tidak ada rekaman yang ditandai untuk pembersihan';

  @override
  String get admin_cleanOnComputer =>
      'Buka di komputer untuk membersihkan audio. Di sini Anda melihat antreannya.';

  @override
  String get admin_inQueue => 'Dalam antrean';

  @override
  String get admin_cleaningTitle => 'Judul';

  @override
  String get admin_cleaningDuration => 'Durasi';

  @override
  String get admin_cleaningSize => 'Ukuran';

  @override
  String get admin_cleaningFormat => 'Format';

  @override
  String get admin_cleaningRecorded => 'Direkam';

  @override
  String get admin_clean => 'Bersihkan';

  @override
  String get admin_markAll => 'Tandai semua';

  @override
  String admin_markRecording(String title) {
    return 'Tandai $title';
  }

  @override
  String admin_cleanRecording(String title) {
    return 'Bersihkan $title';
  }

  @override
  String admin_inQueueCount(int count) {
    return '$count dalam antrean';
  }

  @override
  String admin_markedCount(int count) {
    return '$count ditandai';
  }

  @override
  String get admin_cleaningTriggered => 'Pembersihan dimulai';

  @override
  String get admin_cleaningFailed => 'Gagal memulai pembersihan';

  @override
  String admin_cleaningOthersNot(String started, int missed) {
    String _temp0 = intl.Intl.pluralLogic(
      missed,
      locale: localeName,
      other: 'Sisanya tidak.',
    );
    return '$started. $_temp0';
  }

  @override
  String admin_cleaningPartial(int success, int total) {
    return 'Pembersihan dimulai untuk $success dari $total rekaman';
  }

  @override
  String format_dateAt(String date, String time) {
    return '$date pukul $time';
  }

  @override
  String get genre_narrative => 'Naratif';

  @override
  String get genre_narrativeDesc =>
      'Cerita, kisah, dan bentuk naratif dari tradisi lisan';

  @override
  String get genre_poeticSong => 'Puisi / Lagu';

  @override
  String get genre_poeticSongDesc =>
      'Tradisi lisan musikal dan puitis, termasuk himne, ratapan, dan puisi hikmat';

  @override
  String get genre_instructional => 'Instruksional / Regulatif';

  @override
  String get genre_instructionalDesc =>
      'Hukum, ritual, prosedur, dan bentuk instruksional';

  @override
  String get genre_oralDiscourse => 'Wacana Lisan';

  @override
  String get genre_oralDiscourseDesc =>
      'Pidato, pengajaran, doa, dan bentuk wacana lisan';

  @override
  String get genre_narrativeShort => 'narasi';

  @override
  String get genre_poeticSongShort => 'puisi';

  @override
  String get genre_instructionalShort => 'instruksi';

  @override
  String get genre_oralDiscourseShort => 'wacana';

  @override
  String get sub_historicalNarrative => 'Narasi Sejarah';

  @override
  String get sub_personalAccount => 'Kisah Pribadi / Kesaksian';

  @override
  String get sub_parable => 'Perumpamaan / Cerita Ilustrasi';

  @override
  String get sub_originStory => 'Cerita Asal Usul / Penciptaan';

  @override
  String get sub_legend => 'Legenda / Cerita Pahlawan';

  @override
  String get sub_visionNarrative => 'Narasi Penglihatan atau Mimpi';

  @override
  String get sub_genealogy => 'Silsilah';

  @override
  String get sub_eventReport => 'Laporan Peristiwa Terkini';

  @override
  String get sub_hymn => 'Himne / Lagu Pujian';

  @override
  String get sub_lament => 'Ratapan';

  @override
  String get sub_funeralDirge => 'Nyanyian Pemakaman';

  @override
  String get sub_victorySong => 'Lagu Kemenangan / Perayaan';

  @override
  String get sub_loveSong => 'Lagu Cinta';

  @override
  String get sub_tauntSong => 'Lagu Ejekan / Olok-olok';

  @override
  String get sub_blessing => 'Berkat';

  @override
  String get sub_curse => 'Kutukan';

  @override
  String get sub_wisdomPoem => 'Puisi Hikmat / Amsal';

  @override
  String get sub_didacticPoetry => 'Puisi Didaktis';

  @override
  String get sub_legalCode => 'Hukum / Kode Hukum';

  @override
  String get sub_ritual => 'Ritual / Liturgi';

  @override
  String get sub_procedure => 'Prosedur / Instruksi';

  @override
  String get sub_listInventory => 'Daftar / Inventaris';

  @override
  String get sub_propheticOracle => 'Nubuat / Pidato Profetik';

  @override
  String get sub_exhortation => 'Nasihat / Khotbah';

  @override
  String get sub_wisdomTeaching => 'Pengajaran Hikmat';

  @override
  String get sub_prayer => 'Doa';

  @override
  String get sub_dialogue => 'Dialog';

  @override
  String get sub_epistle => 'Surat / Epistola';

  @override
  String get sub_apocalypticDiscourse => 'Wacana Apokaliptik';

  @override
  String get sub_ceremonialSpeech => 'Pidato Seremonial';

  @override
  String get sub_communityMemory => 'Memori Komunitas';

  @override
  String get sub_historicalNarrativeDesc =>
      'Kisah peristiwa, perang, dan momen penting dalam sejarah';

  @override
  String get sub_personalAccountDesc =>
      'Cerita pribadi tentang pengalaman hidup dan iman';

  @override
  String get sub_parableDesc =>
      'Cerita simbolis yang mengajarkan pelajaran moral atau spiritual';

  @override
  String get sub_originStoryDesc =>
      'Cerita tentang bagaimana segala sesuatu bermula';

  @override
  String get sub_legendDesc =>
      'Kisah tentang orang-orang luar biasa dan perbuatan besar mereka';

  @override
  String get sub_visionNarrativeDesc =>
      'Kisah tentang penglihatan ilahi dan mimpi profetik';

  @override
  String get sub_genealogyDesc => 'Catatan garis keluarga dan silsilah leluhur';

  @override
  String get sub_eventReportDesc => 'Laporan kejadian terkini di komunitas';

  @override
  String get sub_hymnDesc => 'Lagu pujian dan penyembahan kepada Tuhan';

  @override
  String get sub_lamentDesc => 'Ungkapan kesedihan, duka, dan perkabungan';

  @override
  String get sub_funeralDirgeDesc =>
      'Nyanyian yang dibawakan saat upacara berkabung dan pemakaman';

  @override
  String get sub_victorySongDesc =>
      'Lagu yang merayakan kemenangan dan peristiwa gembira';

  @override
  String get sub_loveSongDesc => 'Lagu yang mengungkapkan cinta dan pengabdian';

  @override
  String get sub_tauntSongDesc =>
      'Lagu ejekan yang ditujukan kepada musuh atau orang yang tidak setia';

  @override
  String get sub_blessingDesc =>
      'Kata-kata yang memohon berkat dan perlindungan ilahi';

  @override
  String get sub_curseDesc => 'Pernyataan penghakiman atau konsekuensi ilahi';

  @override
  String get sub_wisdomPoemDesc =>
      'Pepatah dan puisi yang menyampaikan hikmat praktis';

  @override
  String get sub_didacticPoetryDesc =>
      'Komposisi puitis yang dirancang untuk mengajar dan menginstruksikan';

  @override
  String get sub_legalCodeDesc =>
      'Aturan, undang-undang, dan peraturan perjanjian';

  @override
  String get sub_ritualDesc =>
      'Bentuk ibadah dan upacara sakral yang ditetapkan';

  @override
  String get sub_procedureDesc =>
      'Panduan praktis dan petunjuk langkah demi langkah';

  @override
  String get sub_listInventoryDesc =>
      'Katalog, sensus, dan catatan terorganisir';

  @override
  String get sub_propheticOracleDesc =>
      'Pesan yang disampaikan atas nama Tuhan';

  @override
  String get sub_exhortationDesc =>
      'Pidato yang mendorong tindakan moral dan spiritual';

  @override
  String get sub_wisdomTeachingDesc =>
      'Pengajaran tentang hidup dengan bijak dan benar';

  @override
  String get sub_prayerDesc =>
      'Kata-kata yang ditujukan kepada Tuhan dalam ibadah atau permohonan';

  @override
  String get sub_dialogueDesc => 'Percakapan dan pertukaran antara orang-orang';

  @override
  String get sub_epistleDesc =>
      'Pesan tertulis yang ditujukan kepada komunitas atau individu';

  @override
  String get sub_apocalypticDiscourseDesc =>
      'Wahyu tentang akhir zaman dan rencana Tuhan';

  @override
  String get sub_ceremonialSpeechDesc =>
      'Pidato formal untuk acara resmi atau sakral';

  @override
  String get sub_communityMemoryDesc =>
      'Kenangan bersama yang melestarikan identitas kelompok';

  @override
  String get register_intimate => 'Intim';

  @override
  String get register_casual => 'Informal / Santai';

  @override
  String get register_consultative => 'Konsultatif';

  @override
  String get register_formal => 'Formal / Resmi';

  @override
  String get register_ceremonial => 'Seremonial';

  @override
  String get register_elderAuthority => 'Tetua / Otoritas';

  @override
  String get register_religiousWorship => 'Religius / Ibadah';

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
  String get locale_selectLanguage => 'Bahasa';

  @override
  String get filter_all => 'Semua';

  @override
  String get filter_pending => 'Tertunda';

  @override
  String get filter_uploaded => 'Diunggah';

  @override
  String get filter_needsCleaning => 'Perlu Pembersihan';

  @override
  String get filter_unclassified => 'Belum diklasifikasi';

  @override
  String get filter_missingDescription => 'Tanpa deskripsi';

  @override
  String get detail_duration => 'Durasi';

  @override
  String get detail_size => 'Ukuran';

  @override
  String get detail_cleaning => 'Pembersihan';

  @override
  String get detail_retry => 'Coba lagi';

  @override
  String get detail_notFlagged => 'Tidak ditandai';

  @override
  String get action_flagClean => 'Tandai Bersihkan';

  @override
  String get action_clearFlag => 'Hapus Tanda';

  @override
  String get projectPage_recordings => 'rekaman';

  @override
  String get projectPage_hoursRecorded => 'jam terekam';

  @override
  String get projectPage_incomplete => 'tanpa data';

  @override
  String projectPage_incompleteSpoken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman tanpa data lengkap',
      one: '1 rekaman tanpa data lengkap',
    );
    return '$_temp0';
  }

  @override
  String get project_active => 'Aktif';

  @override
  String get recording_paused => 'Dijeda';

  @override
  String get recording_menuKeepsRecording =>
      'Anda bisa memakai menu sambil merekam. Perekaman tetap berjalan.';

  @override
  String get recording_recording => 'Merekam';

  @override
  String get recording_tapToRecord => 'Ketuk untuk Merekam';

  @override
  String get recording_sensitivity => 'Sensitivitas';

  @override
  String get recording_sensitivityLow => 'Rendah';

  @override
  String get recording_sensitivityMed => 'Sedang';

  @override
  String get recording_sensitivityHigh => 'Tinggi';

  @override
  String get recording_stopRecording => 'Hentikan perekaman';

  @override
  String get recording_stop => 'Berhenti dan simpan';

  @override
  String get recording_resume => 'Lanjutkan';

  @override
  String get recording_resumeSpoken => 'Lanjutkan merekam';

  @override
  String get recording_minimize => 'Kecilkan';

  @override
  String get recording_minimizeSpoken =>
      'Kecilkan. Rekaman terus berjalan saat Anda memakai aplikasi';

  @override
  String get recording_pause => 'Jeda';

  @override
  String get quickRecord_subtitle => 'Klasifikasi nanti';

  @override
  String get quickRecord_classifyLater => 'Klasifikasi nanti';

  @override
  String get classify_title => 'Klasifikasi Rekaman';

  @override
  String get classify_action => 'Klasifikasi';

  @override
  String get classify_success => 'Rekaman diklasifikasi';

  @override
  String get classify_register => 'Register';

  @override
  String get classify_selectRegister => 'Pilih register';

  @override
  String get classify_predominantHeader => 'KLASIFIKASI DOMINAN';

  @override
  String get classify_addAlternativeTitle =>
      'Ambigu? Tambah klasifikasi alternatif';

  @override
  String get classify_secondaryNote =>
      'Hanya klasifikasi dominan yang dihitung dalam total waktu genre.';

  @override
  String get classify_secondaryGenre => 'Genre sekunder';

  @override
  String get classify_secondarySubcategory => 'Subkategori sekunder';

  @override
  String get classify_secondaryRegister => 'Register sekunder';

  @override
  String get classify_clearAlternative => 'Bersihkan alternatif';

  @override
  String get recording_removeSecondary => 'Hapus klasifikasi alternatif';

  @override
  String get recording_secondaryRemoved => 'Klasifikasi alternatif dihapus';

  @override
  String get recording_secondaryCollisionBanner =>
      'Rekaman ini memiliki klasifikasi primer dan sekunder yang sama. Hapus yang sekunder atau ubah yang primer untuk sinkronisasi.';

  @override
  String get recording_clearSecondary => 'Hapus sekunder';

  @override
  String get recording_unclassified => 'Belum diklasifikasi';

  @override
  String get recording_unclassifiedDesc => 'Rekaman yang menunggu klasifikasi';

  @override
  String get recording_unclassifiedSubcategoryDesc =>
      'Menyimpan rekaman yang masih menunggu klasifikasi';

  @override
  String get recording_selectMicrophone => 'Mikrofon';

  @override
  String get recording_builtInMicrophone => 'Default perangkat';

  @override
  String get recording_micPermissionNeeded =>
      'Izinkan mikrofon untuk melihat daftar.';

  @override
  String get recording_micPermissionButton => 'Izinkan';

  @override
  String get recording_micPermissionDenied =>
      'Mikrofon diblokir di pengaturan perangkat.';

  @override
  String get recording_noDevicesFound =>
      'Tidak ada mikrofon ditemukan. Tetap memakai default perangkat.';

  @override
  String get recording_storageLowWarnTitle => 'Ruang sedikit';

  @override
  String recording_storageLowWarnBody(int minutes) {
    return 'Cukup untuk sekitar $minutes menit rekaman.';
  }

  @override
  String get recording_storageRefuseTitle => 'Tidak ada ruang untuk merekam';

  @override
  String get recording_storageRefuseBody =>
      'Hapus dari perangkat apa yang sudah terkirim.';

  @override
  String get recording_storageNotNow => 'Nanti saja';

  @override
  String get recording_storageFree => 'Kosongkan ruang';

  @override
  String get recording_storageRecord => 'Rekam';

  @override
  String get recording_micBlockedTitle => 'Mikrofon diblokir';

  @override
  String get recording_micBlockedBody =>
      'Izinkan mikrofon di pengaturan perangkat untuk merekam.';

  @override
  String get recording_micBlockedOpenSettings => 'Buka pengaturan';

  @override
  String get recording_storageBandTitle => 'Ruang sedikit.';

  @override
  String recording_storageBandBody(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Cukup untuk sekitar $minutes menit.',
      zero: 'Kurang dari 1 menit.',
    );
    return '$_temp0';
  }

  @override
  String get recording_storageForceStopped =>
      'Perekaman berhenti karena penyimpanan habis. Kemajuan Anda telah disimpan.';

  @override
  String recording_savedAt(String time) {
    return 'Disimpan pada $time';
  }

  @override
  String get recording_continuedInBackground =>
      'Rekaman berlanjut di latar belakang.';

  @override
  String get recording_cancel => 'Batal';

  @override
  String get recording_recoverTitle => 'Pulihkan rekaman yang terputus?';

  @override
  String recording_recoverBody(int minutes) {
    return 'Kami menemukan sekitar $minutes menit audio dari sesi sebelumnya.';
  }

  @override
  String get recording_recoverButton => 'Pulihkan';

  @override
  String get recording_recoverDiscard => 'Buang';

  @override
  String get recording_recoverFailedLastSegment =>
      'Sebagian audio di dekat akhir tidak dapat dibaca dan dilewati.';

  @override
  String get recording_finishFirst => 'Anda sedang merekam. Selesaikan dulu.';

  @override
  String get recording_inProgressNotificationTitle => 'Perekaman berlangsung';

  @override
  String get recording_inProgressNotificationBody =>
      'Ketuk untuk kembali ke aplikasi';

  @override
  String get recording_finalizing => 'Menyelesaikan rekaman…';

  @override
  String get recording_combiningSegments => 'Menggabungkan segmen…';

  @override
  String get recording_compressingAudio => 'Mengompresi audio…';

  @override
  String get recording_finalizationDegradedHint =>
      'Kualitas audio mungkin berkurang.';

  @override
  String get recording_notSavedTitle => 'Gagal menyimpan';

  @override
  String get recording_notSavedKept =>
      'Audio tersimpan di «Untuk disimpan». Anda bisa menyimpannya dari sana.';

  @override
  String get recording_seeKept => 'Lihat Untuk disimpan';

  @override
  String get recording_nothingKept => 'Tidak ada audio yang tersimpan.';

  @override
  String get recording_recordAnew => 'Rekam lagi';

  @override
  String get recording_micRefusedWeb =>
      'Browser tidak mengizinkan penggunaan mikrofon.';

  @override
  String get recording_micRefusedWebHint =>
      'Izinkan mikrofon lewat ikon gembok di samping alamat.';

  @override
  String get recording_browserCannotKeepTitle =>
      'Browser ini tidak bisa menyimpan rekaman';

  @override
  String get recording_browserCannotKeepBody =>
      'Keluar dari jendela samaran, kosongkan ruang di perangkat, atau gunakan browser lain.';

  @override
  String get recording_finalizationFailedBody =>
      'Kami mencoba memulihkan audio tetapi tidak ada segmen yang tersedia.';

  @override
  String get recording_finalizationFailedBodyPipeline =>
      'Kami tidak dapat menyelesaikan pemrosesan rekaman ini. Rekaman disimpan di rekaman yang belum tersimpan.';

  @override
  String get recording_finalizationErrorBack => 'Kembali';

  @override
  String get recording_discardAndReturn => 'Buang dan kembali';

  @override
  String get recording_savingRecording => 'Menyimpan';

  @override
  String get recording_processingYourAudio => 'Memproses audio Anda';

  @override
  String get recording_dontCloseSaveNext =>
      'Jangan tutup aplikasi. Formulir segera terbuka.';

  @override
  String get recording_stageShortFinalizing => 'MENYELESAIKAN';

  @override
  String get recording_stageShortCombining => 'MENGGABUNGKAN';

  @override
  String get recording_stageShortCompressing => 'MENGOMPRES';

  @override
  String get recording_savedQualityReduced =>
      'Tersimpan. Kualitas suara mungkin menurun.';

  @override
  String get recording_savingPleaseWait =>
      'Menyimpan rekaman. Tunggu sebentar.';

  @override
  String get profile_defaultMicrophone => 'Mikrofon';

  @override
  String get profile_systemDefault => 'Default perangkat';

  @override
  String get profile_browserDefault => 'Default browser';

  @override
  String get error_network =>
      'Tidak dapat menghubungi server. Periksa koneksi internet Anda dan coba lagi.';

  @override
  String get error_secureConnection =>
      'Koneksi aman tidak dapat dibuat. Silakan coba lagi nanti.';

  @override
  String get error_timeout =>
      'Permintaan telah habis waktu. Periksa koneksi Anda dan coba lagi.';

  @override
  String get error_invalidCredentials =>
      'Email atau kata sandi salah. Silakan coba lagi.';

  @override
  String get error_userNotFound =>
      'Tidak ditemukan akun dengan alamat email tersebut.';

  @override
  String get error_accountExists => 'Akun dengan email ini sudah ada.';

  @override
  String get error_emailRequired => 'Silakan masukkan alamat email Anda.';

  @override
  String get error_passwordRequired => 'Silakan masukkan kata sandi Anda.';

  @override
  String get error_sessionExpired =>
      'Sesi Anda telah berakhir. Silakan masuk kembali.';

  @override
  String get error_profileLoadFailed =>
      'Tidak dapat memuat profil Anda. Silakan coba lagi.';

  @override
  String get error_profileUpdateFailed =>
      'Tidak dapat memperbarui profil Anda. Silakan coba lagi.';

  @override
  String get error_imageUploadFailed =>
      'Tidak dapat mengunggah gambar. Silakan coba lagi.';

  @override
  String get error_notAuthenticated =>
      'Anda belum masuk. Silakan masuk dan coba lagi.';

  @override
  String get error_noPermission =>
      'Anda tidak memiliki izin untuk melakukan tindakan ini.';

  @override
  String get error_generic => 'Terjadi kesalahan. Silakan coba lagi nanti.';

  @override
  String get common_close => 'Tutup';

  @override
  String get storyteller_title => 'Pencerita';

  @override
  String get storyteller_singular => 'Pencerita';

  @override
  String get storyteller_addNew => 'Tambah pencerita';

  @override
  String get storyteller_createTitle => 'Pencerita baru';

  @override
  String get storyteller_editTitle => 'Ubah pencerita';

  @override
  String get storyteller_speakerName => 'Nama';

  @override
  String get storyteller_sex => 'Jenis kelamin';

  @override
  String get storyteller_sexMale => 'Laki-laki';

  @override
  String get storyteller_sexFemale => 'Perempuan';

  @override
  String get storyteller_age => 'Usia (opsional)';

  @override
  String get storyteller_location => 'Tempat (opsional)';

  @override
  String get storyteller_dialect => 'Dialek (opsional)';

  @override
  String get storyteller_externalAcceptanceDescription =>
      'Saya mengonfirmasi bahwa orang ini setuju direkam, dengan formulir bertanda tangan atau persetujuan yang diucapkan dan direkam.';

  @override
  String get storyteller_externalAcceptanceInfo =>
      'Sebelum merekam, mintalah persetujuan orang tersebut: formulir bertanda tangan, atau persetujuan yang diucapkan dengan lantang dan direkam. Simpan bukti itu pada orang yang mengurus proyek.';

  @override
  String get storyteller_createRequiresConnection =>
      'Membuat pencerita memerlukan koneksi internet.';

  @override
  String get storyteller_deleteTitle => 'Hapus pencerita?';

  @override
  String storyteller_deleteMessage(String name) {
    return 'Rekaman $name menjadi tanpa pencerita.';
  }

  @override
  String storyteller_recordingsDoor(String name) {
    return 'Rekaman $name';
  }

  @override
  String storyteller_recordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman',
      one: '1 rekaman',
      zero: 'Belum ada rekaman',
    );
    return '$_temp0';
  }

  @override
  String get storyteller_delete => 'Hapus pencerita';

  @override
  String get storyteller_deleted => 'Pencerita dihapus';

  @override
  String get storyteller_deleteFailed => 'Tidak bisa menghapus. Coba lagi.';

  @override
  String get storyteller_selectHint => 'Pilih pencerita';

  @override
  String get storyteller_required => 'Pencerita wajib diisi';

  @override
  String get storyteller_searchPlaceholder => 'Cari pencerita';

  @override
  String get storyteller_empty => 'Belum ada pencerita';

  @override
  String get storyteller_emptyDescription =>
      'Buat pencerita untuk proyek agar dapat ditetapkan ke rekaman.';

  @override
  String get storyteller_offlineNoCache =>
      'Tidak ada internet. Para narator muncul saat Anda terhubung.';

  @override
  String get storyteller_searchByNameOrPlace =>
      'Cari berdasarkan nama atau tempat';

  @override
  String get storyteller_recent => 'Terbaru';

  @override
  String get storyteller_all => 'Semua';

  @override
  String get storyteller_newOne => 'Narator baru';

  @override
  String get storyteller_ageValidator => 'Tulis usia antara 1 dan 120.';

  @override
  String get storyteller_howToRecordConsent => 'Cara mencatat persetujuan';

  @override
  String get storyteller_gotIt => 'Mengerti';

  @override
  String get storyteller_dialectHint => 'Mis.: Kaingang dari Paraná';

  @override
  String get storyteller_nameHint => 'Mis.: Dona Iraci';

  @override
  String get storyteller_ageHint => 'Mis.: 72';

  @override
  String get storyteller_locationHint => 'Mis.: Rio das Cobras';

  @override
  String get storyteller_saved => 'Pencerita disimpan';

  @override
  String storyteller_ageYearsShort(int age) {
    return '$age thn';
  }

  @override
  String get filters_sheetTitle => 'Saring';

  @override
  String filters_removeFilter(String name) {
    return 'Hapus filter $name';
  }

  @override
  String get filters_sectionStatus => 'Status di perangkat ini';

  @override
  String get filters_sectionStatusHint =>
      'Menyaring rekaman yang sudah tampil di layar. Berfungsi tanpa koneksi.';

  @override
  String get filters_sectionGenre => 'Genre';

  @override
  String get filters_sectionStoryteller => 'Pencerita';

  @override
  String get filters_sectionUser => 'Direkam oleh';

  @override
  String get filters_sectionPendency => 'Yang menurut server masih kurang';

  @override
  String get filters_sectionPendencyHint =>
      'Menanyakan ke server rekaman mana yang masih memerlukan detail. Perlu koneksi.';

  @override
  String get filter_apply => 'Terapkan';

  @override
  String get filter_reset => 'Atur ulang';

  @override
  String get filter_clearAll => 'Hapus semua';

  @override
  String filter_countActive(num count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString filter',
      one: '1 filter',
    );
    return '$_temp0';
  }

  @override
  String get filter_userAll => 'Semua pengguna';

  @override
  String get filter_userSearchHint => 'Cari berdasarkan nama atau email';

  @override
  String filter_userYou(String email) {
    return 'Anda · $email';
  }

  @override
  String get filter_storytellerAll => 'Semua pencerita';

  @override
  String get filter_genreAll => 'Semua genre';

  @override
  String get filter_pendencyAll => 'Semua bidang';

  @override
  String filters_subcategoryOf(String genre) {
    return 'Subkategori $genre';
  }

  @override
  String get filters_anySubcategory => 'Apa saja';

  @override
  String get filters_otherStoryteller => 'Lainnya';

  @override
  String get filters_anyStoryteller => 'Siapa saja';

  @override
  String get filters_searchOtherStoryteller => 'Cari pencerita lain';

  @override
  String get filters_anyone => 'Siapa saja';

  @override
  String get filters_onlyNeedsCleaning =>
      'Hanya yang ditandai untuk dibersihkan';

  @override
  String filters_show(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lihat $count rekaman',
      one: 'Lihat 1 rekaman',
      zero: 'Lihat $count rekaman',
    );
    return '$_temp0';
  }

  @override
  String get filters_showAny => 'Lihat rekaman';

  @override
  String get detail_recordedBy => 'Direkam oleh';

  @override
  String get detail_storyteller => 'Pencerita';

  @override
  String get recording_unknownUser => 'Pengguna tidak dikenal';

  @override
  String get common_ok => 'OK';

  @override
  String get invite_title => 'Undang anggota';

  @override
  String get invite_roleMember => 'Anggota';

  @override
  String get invite_roleManager => 'Manajer';

  @override
  String get invite_sendInvite => 'Kirim undangan';

  @override
  String get invite_nameOrEmail => 'Nama atau email';

  @override
  String get invite_atLeastTwo => 'Ketik minimal 2 huruf.';

  @override
  String get invite_nobodyFound =>
      'Tidak ada orang dengan nama itu yang punya akun di aplikasi.';

  @override
  String get invite_who => 'Siapa';

  @override
  String get invite_change => 'Ganti';

  @override
  String get invite_joinsAs => 'Bergabung sebagai';

  @override
  String get invite_managerCan =>
      'Manajer juga dapat mengundang, mengeluarkan anggota tim, dan mengubah proyek.';

  @override
  String get invite_failed => 'Tidak bisa mengundang. Coba lagi.';

  @override
  String get invite_onlyAccounts =>
      'Hanya yang sudah punya akun di aplikasi yang muncul. Ketik minimal 2 huruf.';

  @override
  String get recording_recoveryInProgress => 'Memulihkan…';

  @override
  String get recording_recoveryFailed => 'Pemulihan gagal';

  @override
  String get recording_recoverySessionNotFound => 'Sesi tidak ditemukan';

  @override
  String get recording_recoveryNoAudio => 'Tidak ada audio untuk dipulihkan';

  @override
  String get recording_recoveryConcatFailed => 'Gagal menggabungkan';

  @override
  String get a11y_startRecording => 'Mulai rekaman';

  @override
  String get a11y_createProject => 'Buat proyek';

  @override
  String get a11y_playAudio => 'Putar audio';

  @override
  String get a11y_pauseAudio => 'Jeda audio';

  @override
  String get a11y_minimapScrubber =>
      'Ikhtisar audio. Ketuk atau seret untuk menuju suatu posisi.';

  @override
  String a11y_tabLabel(String label) {
    return 'Tab $label';
  }

  @override
  String get profile_adminBadge => 'Mengelola platform';

  @override
  String get profile_setYourName => 'Tetapkan nama Anda';

  @override
  String get profile_changePhoto => 'Ganti foto';

  @override
  String get profile_edit => 'Ubah';

  @override
  String get profile_inviteAcceptFailed => 'Gagal menerima undangan';

  @override
  String get profile_inviteDeclineFailed => 'Gagal menolak undangan';

  @override
  String get profile_typeDeleteWord => 'HAPUS';

  @override
  String trim_splitError(String error) {
    return 'Kesalahan saat memisahkan: $error';
  }

  @override
  String get error_serverFailure =>
      'Server tidak dapat menyelesaikan permintaan. Silakan coba lagi.';

  @override
  String get error_importNoBytes => 'File ini kosong dan tidak dapat diimpor.';

  @override
  String get error_ffmpegProcessingFailed => 'Pemrosesan audio gagal.';

  @override
  String get error_downloadFailed => 'Unduhan gagal.';

  @override
  String get projectSettings_noInternet => 'Tidak ada internet';

  @override
  String get projectSettings_noInternetDescription =>
      'Proyek terbuka saat internet kembali.';

  @override
  String get recording_noAudioAvailable => 'Tidak ada audio tersedia';

  @override
  String get recording_noPendingUploads => 'Tidak ada unggahan tertunda';

  @override
  String get recording_uploadQueue => 'Antrean unggah';

  @override
  String get recording_previewSelection => 'Pratinjau pilihan';

  @override
  String get recording_stopPreview => 'Hentikan pratinjau';

  @override
  String get recording_audioLoadFailed => 'Gagal memuat audio';

  @override
  String get status_offlineNotice =>
      'Tidak ada internet. Pengiriman berlanjut saat kembali.';

  @override
  String get status_noProject => 'Tidak ada proyek ditetapkan.';

  @override
  String get status_noProjectSubtitle =>
      'Anda belum ditambahkan ke proyek mana pun. Hubungi administrator Anda dan tunggu untuk ditetapkan.';

  @override
  String get a11y_recordingInProgress =>
      'Perekaman berlangsung, ketuk untuk menjeda';

  @override
  String get a11y_recordingPaused =>
      'Perekaman dijeda, ketuk untuk melanjutkan';

  @override
  String get recording_audioFileNotFound => 'File audio tidak ditemukan';

  @override
  String trim_segmentRemoved(int index) {
    return 'Segmen $index — dihapus';
  }

  @override
  String trim_segmentOfTotal(int index, int total) {
    return 'Segmen $index dari $total';
  }

  @override
  String get recovery_interruptedTitle => 'Rekaman terhenti';

  @override
  String recovery_startedAt(String time) {
    return 'Dimulai pukul $time';
  }

  @override
  String get recovery_resume => 'Lanjutkan';

  @override
  String get recovery_save => 'Simpan';

  @override
  String get recovery_discard => 'Buang';

  @override
  String get recovery_confirmDiscardTitle => 'Buang rekaman?';

  @override
  String recovery_confirmDiscardBody(String duration) {
    return 'Audio $duration akan dihapus permanen.';
  }

  @override
  String recovery_homeBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman terhenti — ketuk untuk melanjutkan',
    );
    return '$_temp0';
  }

  @override
  String recovery_unsavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman belum disimpan',
    );
    return '$_temp0';
  }

  @override
  String recovery_latestSummary(String duration, String time) {
    return 'Terbaru · $duration · $time';
  }

  @override
  String get recovery_review => 'Tinjau';

  @override
  String get recovery_unsavedTitle => 'Rekaman belum disimpan';

  @override
  String recovery_unsavedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman untuk ditinjau',
    );
    return '$_temp0';
  }

  @override
  String get recovery_discardAll => 'Buang semua';

  @override
  String get recovery_discardAllTitle => 'Buang semua rekaman?';

  @override
  String recovery_discardAllBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman akan dihapus permanen.',
    );
    return '$_temp0';
  }

  @override
  String get recovery_newBadge => 'BARU';

  @override
  String get recovery_mostRecent => 'Terbaru';

  @override
  String recovery_recordingNumbered(int number) {
    return 'Rekaman $number';
  }

  @override
  String get format_yesterday => 'Kemarin';

  @override
  String get recovery_backToList => 'Nanti saja';

  @override
  String get upload_inProgressNotificationTitle => 'Mengunggah rekaman';

  @override
  String get upload_inProgressNotificationBody =>
      'Mengirim audio di latar belakang';

  @override
  String get upload_completeNotificationTitle => 'Unggahan selesai';

  @override
  String get upload_failedNotificationTitle => 'Unggahan gagal';

  @override
  String get liveActivity_recordingStatus => 'Merekam';

  @override
  String get liveActivity_uploadingStatus => 'Mengunggah';

  @override
  String get recording_completeFicha => 'Lengkapi detail';

  @override
  String get recording_completeFichaTitle => 'Lengkapi detail';

  @override
  String recording_completeFichaSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bidang masih kosong. Isi sekarang atau lanjutkan nanti.',
      one: '1 bidang masih kosong. Isi sekarang atau lanjutkan nanti.',
    );
    return '$_temp0';
  }

  @override
  String get recording_completeFichaStart => 'Mulai';

  @override
  String get recording_completeFichaContinue => 'Lanjutkan';

  @override
  String get recording_pendencyClassification => 'Belum diklasifikasi';

  @override
  String get recording_pendencyClassificationContext =>
      'Genre dan register menunjukkan jenis cerita ini.';

  @override
  String get recording_pendencyDescription => 'Deskripsi terlalu singkat';

  @override
  String get recording_pendencyDescriptionContext =>
      'Beberapa kata tentang apa yang terjadi dalam rekaman.';

  @override
  String get recording_pendencyStoryteller => 'Belum ada pencerita';

  @override
  String get recording_pendencyStorytellerContext =>
      'Siapa yang menceritakan kisah ini.';

  @override
  String get trim_excludeRange => 'Kecualikan bagian';

  @override
  String recording_uploadRefusedEditMessage(String reason) {
    return 'Server menolak audio yang diedit ($reason). Audio sebelumnya tetap dipublikasikan.';
  }

  @override
  String get recording_uploadRefusedEditNoReasonMessage =>
      'Server menolak audio yang diedit. Audio sebelumnya tetap dipublikasikan.';

  @override
  String get recording_uploadRefusedMessage =>
      'Pengiriman ditolak. Anda dapat mencoba lagi.';

  @override
  String get recording_uploadRefusalObjectMissing =>
      'audio tidak sampai ke server';

  @override
  String get recording_uploadRefusalSizeMismatch =>
      'ukuran audio tidak sesuai dengan yang tercatat';

  @override
  String get recording_uploadRefusalChecksumMismatch =>
      'isi audio tiba berbeda dari yang dikirim';

  @override
  String get recordings_viewAll => 'Semua';

  @override
  String get recordings_viewMissing => 'Belum lengkap';

  @override
  String recordings_viewMissingCount(int count) {
    return 'Belum lengkap · $count';
  }

  @override
  String get recordings_viewWaiting => 'Menunggu';

  @override
  String recordings_viewWaitingCount(int count) {
    return 'Menunggu · $count';
  }

  @override
  String recordings_waitingLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menunggu dikirim',
    );
    return '$_temp0';
  }

  @override
  String get recordings_retryAll => 'Coba semua lagi';

  @override
  String recordings_shownOfTotal(String shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$shown dari $total rekaman',
    );
    return '$_temp0';
  }

  @override
  String recordings_activeFilter(String list) {
    return 'Filter aktif: $list. Ubah';
  }

  @override
  String get recordings_filterCleaning => 'ditandai untuk dibersihkan';

  @override
  String recordings_missingLine(String list) {
    return 'Kurang: $list';
  }

  @override
  String get recordings_missingGenre => 'jenis';

  @override
  String get recordings_missingRegister => 'cara berbicara';

  @override
  String get recordings_missingStoryteller => 'pencerita';

  @override
  String get recordings_missingDescription => 'deskripsi';

  @override
  String get recordings_missingOffline =>
      'Perlu internet untuk melihat yang kurang.';

  @override
  String get recordings_missingFailed =>
      'Belum bisa melihat yang kurang sekarang.';

  @override
  String get recordings_seeAll => 'Lihat semua';

  @override
  String get recordings_missingRest => 'Perlu internet untuk melihat sisanya.';

  @override
  String get recordings_missingFailedRest =>
      'Belum bisa melihat sisanya sekarang.';

  @override
  String get profile_leavePendingTitle => 'Masih ada rekaman di perangkat ini';

  @override
  String profile_leavePendingUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rekaman belum dikirim. Rekaman itu tetap disimpan di sini dan baru dilanjutkan saat Anda masuk lagi di perangkat ini.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingUnsaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rekaman belum disimpan. Rekaman itu tetap di sini dan baru dilanjutkan saat Anda masuk lagi di perangkat ini.',
    );
    return '$_temp0';
  }

  @override
  String profile_leavePendingBoth(int unsent, int unsaved) {
    String _temp0 = intl.Intl.pluralLogic(
      unsent,
      locale: localeName,
      other: '$unsent rekaman belum dikirim',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unsaved,
      locale: localeName,
      other: '$unsaved belum disimpan',
    );
    return '$_temp0 dan $_temp1. Rekaman itu tetap di sini dan baru dilanjutkan saat Anda masuk lagi di perangkat ini.';
  }

  @override
  String get profile_leaveAnyway => 'Tetap keluar';

  @override
  String get paraSalvar_mostRecent => 'terbaru';

  @override
  String get paraSalvar_continue => 'Lanjutkan merekam';

  @override
  String paraSalvar_when(String day, String time) {
    return '$day, $time';
  }

  @override
  String get paraSalvar_title => 'Untuk disimpan';

  @override
  String get paraSalvar_sentence =>
      'Rekaman tetap di perangkat ini sampai Anda menyebutkan siapa yang menceritakannya.';

  @override
  String get paraSalvar_sentenceWeb =>
      'Rekaman tetap di peramban ini sampai Anda menyebutkan siapa yang menceritakannya.';

  @override
  String paraSalvar_discardAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Buang $count rekaman?',
      one: 'Buang rekaman ini?',
    );
    return '$_temp0';
  }

  @override
  String get paraSalvar_cannotUndo => 'Ini tidak bisa dibatalkan.';

  @override
  String paraSalvar_discarded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rekaman dibuang',
      one: 'Rekaman dibuang',
    );
    return '$_temp0';
  }

  @override
  String get recording_aboutTitle => 'Tentang';

  @override
  String get recording_fileDetails => 'Detail berkas';

  @override
  String get recording_recordedOn => 'Direkam pada';

  @override
  String get recording_part => 'Bagian';

  @override
  String recording_partOfCount(int index, int count) {
    return '$index dari $count';
  }

  @override
  String get recording_splitOrigin => 'Dipisah dari';

  @override
  String recording_alsoClassifiedAsLine(String classification) {
    return 'Juga diklasifikasikan sebagai $classification';
  }

  @override
  String get recording_secondClassification => 'Klasifikasi lain';

  @override
  String get recording_secondChange => 'Ubah';

  @override
  String recording_secondBesides(String title, String classification) {
    return '$title. Selain $classification.';
  }

  @override
  String get recording_secondSubcategory => 'Subkategori';

  @override
  String get recording_spaceKeyHint => 'Tombol spasi: putar atau jeda';

  @override
  String get recording_needsTitle => 'Kurang';

  @override
  String get recording_needNameTaken => 'Sudah ada rekaman dengan nama ini.';

  @override
  String get recording_needDescriptionShort =>
      'Tulis sedikit lagi di deskripsi agar bisa dikirim.';

  @override
  String get recording_needSendStopped =>
      'Pengiriman berhenti setelah beberapa kali mencoba.';

  @override
  String get recording_needAudioRefused => 'Proyek tidak menerima audionya.';

  @override
  String get recording_needEditedAudioRefused =>
      'Proyek tidak menerima audio yang diedit. Yang sebelumnya tetap ada di proyek.';

  @override
  String get recording_needAudioGone =>
      'Audio rekaman ini sudah tidak ada di perangkat ini.';

  @override
  String get recording_needSecondaryEqual =>
      'Klasifikasi lainnya sama dengan yang utama.';

  @override
  String get recording_needDetailsNotSent =>
      'Perubahan pada detail tidak terkirim.';

  @override
  String get recording_needRename => 'Ganti nama';

  @override
  String get recording_needWriteDescription => 'Tulis deskripsi';

  @override
  String get recording_needRemoveSecondary => 'Hapus yang lain';

  @override
  String get recording_needEditAgain => 'Edit lagi';

  @override
  String get recording_fichaIncomplete => 'Data belum lengkap';

  @override
  String get recording_fichaSign => 'Data';
}
