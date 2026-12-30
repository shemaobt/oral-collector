import 'dart:async';
import 'dart:developer' as developer;

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/auth/auth_notifier.dart';
import 'core/database/database_provider.dart';
import 'core/l10n/locale_provider.dart';
import 'core/l10n/localizations_delegates.dart';
import 'core/l10n/supported_locales.dart';
import 'core/observability/app_logger.dart';
import 'core/observability/error_reporter.dart';
import 'core/platform/file_ops.dart' as platform;
import 'core/router/app_router.dart';
import 'core/router/screen_title.dart';
import 'core/startup/app_frame.dart';
import 'core/startup/app_startup.dart';
import 'core/startup/font_licenses.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/screen_transition.dart';
import 'core/theme/theme_mode_provider.dart';
import 'features/app_version/presentation/update_notice_host.dart';
import 'features/recording/data/providers.dart';
import 'features/recording/data/services/recording_live_activity.dart';
import 'features/recording/data/services/recording_notification.dart';
import 'features/recording/data/services/recording_trash.dart';
import 'features/recording/data/services/recovery_coordinator.dart';
import 'features/recording/data/services/web_audio_sweeper.dart';
import 'features/recording/presentation/notifiers/recording_session_notifier.dart';
import 'features/storyteller/data/providers.dart';
import 'features/sync/data/providers.dart';
import 'features/sync/data/services/background_upload_coordinator.dart';
import 'features/sync/data/services/unowned_pending_claim.dart';
import 'features/sync/data/services/upload_progress_visualizer.dart';
import 'features/sync/presentation/notifiers/sync_notifier.dart';
import 'shared/preview_helpers.dart';

@Preview(name: 'Oral Collector App', wrapper: previewWrapper)
Widget oralCollectorPreview() => const OralCollectorApp();

void main() {
  // The container is created outside the guarded zone (it does not touch the
  // binding) and handed to the tree via UncontrolledProviderScope so the global
  // handlers and the widget tree share one reporter.
  final container = ProviderContainer();
  final reporter = container.read(errorReporterProvider);

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      usePathUrlStrategy();

      installGlobalErrorHandlers(reporter);
      installLogging(reporter: reporter);
      registerFontLicenses();

      if (!kIsWeb && platform.isAndroidPlatform) {
        try {
          FlutterForegroundTask.initCommunicationPort();
        } on Exception {
          // noop
        }
      }

      await startApp(
        container,
        const OralCollectorApp(),
        afterFirstFrame: _startRecordingNotification,
      );
    },
    (error, stack) {
      developer.log(
        'Zone error',
        name: 'main',
        error: error,
        stackTrace: stack,
      );
      reporter.reportError(error, stack, level: ErrorLevel.fatal);
    },
  );
}

Future<void> _startRecordingNotification() async {
  if (kIsWeb) return;
  try {
    await RecordingNotification.instance.init();
  } on Exception {
    // noop
  }
}

class OralCollectorApp extends ConsumerStatefulWidget {
  const OralCollectorApp({super.key});

  @override
  ConsumerState<OralCollectorApp> createState() => _OralCollectorAppState();
}

class _OralCollectorAppState extends ConsumerState<OralCollectorApp> {
  @override
  void initState() {
    super.initState();

    ref.read(appDatabaseProvider);
    ref.read(noiseSensitivityProvider);

    Future.microtask(() async {
      // Local session restore is gated by appStartupProvider (the splash waits
      // on it). Once it settles, kick the online refresh and the rest of the
      // post-boot work. Token availability is storage-based, so this ordering
      // only removes the login flash; the upload queue gates itself on the
      // signed-in person (ENG-3300).
      await ref.read(appStartupProvider.future);
      unawaited(
        ref.read(authNotifierProvider.notifier).refreshSessionIfOnline(),
      );
      ref.listenManual(unownedPendingClaimProvider, (_, claim) {
        if (claim case AsyncError(:final error, :final stackTrace)) {
          ref.read(errorReporterProvider).reportError(error, stackTrace);
        }
      }, fireImmediately: true);

      // Reclaim recordings orphaned in `uploading` by a mid-upload crash so the
      // queue drains them again; must run before sync/listeners go live.
      await ref.read(localRecordingRepositoryProvider).resetStuckUploading();
      await ref.read(localStorytellerRepositoryProvider).resetStuckUploading();

      // Retire rows that spent their retry budget under the old generic
      // `failed` status (ENG-377). Fixing the writers only helps recordings
      // made after this build; devices are carrying these rows today, and each
      // one keeps the pending count high over a queue that refuses it.
      await ref
          .read(localRecordingRepositoryProvider)
          .normalizeExhaustedUploads();
      await ref
          .read(localRecordingRepositoryProvider)
          .requeueUploadsWithLostStoryteller();

      // Crash-recovery must clear any stale RecordingActiveFlag from a
      // previous run BEFORE the upload listeners go live. Otherwise the very
      // first processQueue() trigger reads a stuck-true flag and short-circuits
      // every chunk with pausedByRecording until the next state change.
      if (!kIsWeb) {
        await RecordingTrash.tidyAtLaunch(
          ref.read(recordingSessionRepositoryProvider),
          thenScan: ref.read(recoveryCoordinatorProvider).scanOnStartup,
          reporter: ref.read(errorReporterProvider),
        );
        await RecordingLiveActivity.instance.endAll();
      } else {
        // The browser's counterpart to pruneOldTrash: recordings abandoned
        // before upload leave bytes in storage with nothing pointing at them
        // (ENG-426). Unawaited for the same reason — housekeeping must not
        // stand between the person and the first screen.
        // A lista de não salvas passa a valer no navegador (ENG-519, fatia 2):
        // o coordenador promove a sessão que ficou em aberto, promove a que
        // terminou sem ninguém salvar, e monta a lista. Aguardado, como no
        // aparelho, porque é ele que decide o que a faxina logo abaixo pode
        // coletar — uma sessão que a lista vai oferecer tem de estar fora do
        // alcance dela antes de a varredura correr.
        await ref.read(recoveryCoordinatorProvider).scanOnStartup();
        unawaited(
          sweepOrphanWebAudio(
            listKeys: platform.listStoredKeys,
            deleteKey: platform.deleteFile,
            // Duas fontes de "isto ainda serve a alguém": o que um upload
            // interrompido pode retomar (ENG-427) e onde cada sessão viva
            // guardou o áudio dela (ENG-519). Uma consulta cada, por varredura.
            keysInUse: () async => {
              ...await ref
                  .read(localRecordingRepositoryProvider)
                  .getPendingWebUploadKeys(),
              ...await ref
                  .read(recordingSessionRepositoryProvider)
                  .getLiveAudioAnchors(),
            },
          ),
        );
      }

      _startBackgroundSync();

      if (!kIsWeb && platform.isIOSPlatform) {
        // iOS uploads run via background_downloader (URLSession background).
        // start() activates task tracking and reschedules tasks the OS dropped
        // while the app was suspended/killed, so uploads resume on next launch.
        try {
          await FileDownloader().start();
        } on Exception catch (e) {
          developer.log('FileDownloader.start failed', name: 'main', error: e);
        }
      }

      ref.read(recordingUploadListenerProvider);
      ref.read(uploadProgressVisualizerListenerProvider);
    });
  }

  void _startBackgroundSync() {
    final bgSync = ref.read(backgroundSyncServiceProvider);
    if (kIsWeb || platform.isIOSPlatform) {
      bgSync.askEveryMinute(
        () => unawaited(ref.read(syncNotifierProvider.notifier).processQueue()),
      );
    } else if (platform.isAndroidPlatform) {
      bgSync.askNowAndEveryMinuteWhileShown(
        () =>
            unawaited(ref.read(syncNotifierProvider.notifier).sendWhatWaits()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Gate the router on the startup restore so its first redirect sees settled
    // auth state (no logged-out flash). A restore failure falls through to the
    // app logged-out — the router then sends the user to login.
    return ref
        .watch(appStartupProvider)
        .when(
          loading: () => const StartupSplash(),
          error: (_, _) => _buildApp(),
          data: (_) => _buildApp(),
        );
  }

  Widget _buildApp() {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final isWeb = ref.watch(isWebPlatformProvider);

    return MaterialApp.router(
      title: 'Oral Collector',
      theme: ScreenTransition.pick(AppTheme.lightTheme, isWeb: isWeb),
      darkTheme: ScreenTransition.pick(AppTheme.darkTheme, isWeb: isWeb),
      themeMode: ref.watch(themeModeProvider),
      themeAnimationDuration: Duration.zero,
      locale: locale,
      supportedLocales: supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: router,
      builder: (context, child) => ScreenTitle(
        router: router,
        isWeb: isWeb,
        child: AppFrame(
          child: UpdateNoticeHost(router: router, child: child!),
        ),
      ),
    );
  }
}
