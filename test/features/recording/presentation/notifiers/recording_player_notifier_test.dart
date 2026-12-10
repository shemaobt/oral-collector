import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idb_shim/idb.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/data/providers.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_state.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/l10n/app_localizations.dart';

class _MockAudioPlayer extends Mock implements AudioPlayer {}

/// Records any state notification that lands AFTER its provider was disposed —
/// i.e. a stale write to a dead notifier.
class _RecordingObserver extends ProviderObserver {
  final disposedProviders = <ProviderBase<Object?>>{};
  final lateUpdates = <ProviderBase<Object?>>[];

  @override
  void didDisposeProvider(
    ProviderBase<Object?> provider,
    ProviderContainer container,
  ) {
    disposedProviders.add(provider);
  }

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (disposedProviders.contains(provider)) lateUpdates.add(provider);
  }
}

class _EndedPlayer extends Fake implements AudioPlayer {
  _EndedPlayer({required this.webKit});

  static const _length = Duration(seconds: 10);
  final bool webKit;
  final _source = AudioSource.uri(Uri.parse('blob:recording'));
  var _playing = true;
  var _elementPlaying = false;
  var _state = ProcessingState.completed;
  var _elementTime = _length;
  var _reported = _length;
  Duration? playedFrom;

  void _transition(ProcessingState state) {
    _state = state;
    _reported = _elementTime;
  }

  void elapse(Duration time) {
    if (!_elementPlaying) return;
    final next = _elementTime + time;
    _elementTime = next < _length ? next : _length;
    if (_elementTime < _length) return;
    _elementPlaying = false;
    _transition(ProcessingState.completed);
  }

  @override
  PlayerState get playerState => PlayerState(_playing, _state);

  @override
  ProcessingState get processingState => _state;

  @override
  bool get playing => _playing;

  @override
  Stream<PlayerState> get playerStateStream => Stream.value(playerState);

  @override
  Duration get position =>
      _playing && _state == ProcessingState.ready ? _elementTime : _reported;

  @override
  Duration get duration => _length;

  @override
  AudioSource get audioSource => _source;

  @override
  int get currentIndex => 0;

  @override
  Future<Duration?> setAudioSource(
    AudioSource source, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async {
    expect(source, same(_source));
    _elementPlaying = false;
    _elementTime = initialPosition ?? Duration.zero;
    _transition(ProcessingState.ready);
    return _length;
  }

  @override
  Future<Duration?> setFilePath(
    String filePath, {
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async {
    _elementTime = Duration.zero;
    _elementPlaying = _playing;
    _transition(ProcessingState.ready);
    return _length;
  }

  @override
  Future<void> seek(Duration? position, {int? index}) async {
    _elementTime = position!;
    _reported = position;
    if (!webKit) _state = ProcessingState.ready;
  }

  @override
  Future<void> pause() async {
    _playing = false;
    _elementPlaying = false;
    _reported = _elementTime;
  }

  @override
  Future<void> play() async {
    if (_playing) return;
    _playing = true;
    _elementPlaying = true;
    playedFrom = position;
  }

  @override
  Future<void> dispose() async {}
}

const _recordingId = 'rec-test';

ProviderContainer _container({
  required AudioPlayer mockPlayer,
  Future<String?> Function(String)? resolver,
}) {
  final container = ProviderContainer(
    overrides: [
      audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
      if (resolver != null)
        audioPathResolverProvider.overrideWithValue(resolver),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void _stubBasicPlayerStubs(_MockAudioPlayer mockPlayer) {
  when(() => mockPlayer.dispose()).thenAnswer((_) async {});
  when(() => mockPlayer.stop()).thenAnswer((_) async {});
  when(() => mockPlayer.pause()).thenAnswer((_) async {});
}

void main() {
  setUpAll(() {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(AudioSource.uri(Uri()));
  });

  group('RecordingPlayerNotifier.load', () {
    test(
      'with a resolved local filePath calls setFilePath and reports hasAudio',
      () async {
        final mockPlayer = _MockAudioPlayer();
        _stubBasicPlayerStubs(mockPlayer);
        when(() => mockPlayer.setFilePath(any())).thenAnswer((_) async => null);

        final container = _container(
          mockPlayer: mockPlayer,
          resolver: (path) async => '/docs/$path',
        );

        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );
        await notifier.load(filePath: 'recording.m4a');

        verify(() => mockPlayer.setFilePath('/docs/recording.m4a')).called(1);
        final state = container.read(recordingPlayerProvider(_recordingId));
        expect(state.isLoading, isFalse);
        expect(state.hasAudio, isTrue);
        expect(state.errorKind, isNull);
      },
    );

    test('a recording playing from its file keeps playing when its address '
        'arrives', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      when(() => mockPlayer.setFilePath(any())).thenAnswer((_) async => null);
      final container = _container(
        mockPlayer: mockPlayer,
        resolver: (path) async => '/docs/$path',
      );
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.load(filePath: 'recording.m4a');
      final seen = <RecordingPlayerState>[];
      container.listen(
        recordingPlayerProvider(_recordingId),
        (_, next) => seen.add(next),
      );

      await notifier.load(filePath: 'recording.m4a', url: 'https://gcs/in.m4a');

      verify(() => mockPlayer.setFilePath(any())).called(1);
      verifyNever(() => mockPlayer.setUrl(any()));
      expect(seen, isEmpty);
    });

    test(
      'when local file is missing and url is provided, falls back to setUrl',
      () async {
        final mockPlayer = _MockAudioPlayer();
        _stubBasicPlayerStubs(mockPlayer);
        when(() => mockPlayer.setUrl(any())).thenAnswer((_) async => null);

        final container = _container(
          mockPlayer: mockPlayer,
          resolver: (_) async => null,
        );
        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );
        await notifier.load(
          filePath: 'missing.m4a',
          url: 'https://example.com/file.m4a',
        );

        verify(
          () => mockPlayer.setUrl('https://example.com/file.m4a'),
        ).called(1);
        final state = container.read(recordingPlayerProvider(_recordingId));
        expect(state.hasAudio, isTrue);
        expect(state.errorKind, isNull);
      },
    );

    test(
      'when local file is missing and no url is given, reports fileNotFound error',
      () async {
        final mockPlayer = _MockAudioPlayer();
        _stubBasicPlayerStubs(mockPlayer);

        final container = _container(
          mockPlayer: mockPlayer,
          resolver: (_) async => null,
        );
        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );
        await notifier.load(filePath: 'missing.m4a');

        verifyNever(() => mockPlayer.setFilePath(any()));
        verifyNever(() => mockPlayer.setUrl(any()));
        final state = container.read(recordingPlayerProvider(_recordingId));
        expect(state.errorKind, RecordingPlayerError.fileNotFound);
        expect(state.hasAudio, isFalse);
        expect(state.isLoading, isFalse);
      },
    );

    test('when setFilePath throws, reports loadFailed error', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      when(
        () => mockPlayer.setFilePath(any()),
      ).thenThrow(Exception('decoder boom'));

      final container = _container(
        mockPlayer: mockPlayer,
        resolver: (path) async => '/docs/$path',
      );
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.load(filePath: 'broken.m4a');

      final state = container.read(recordingPlayerProvider(_recordingId));
      expect(state.errorKind, RecordingPlayerError.loadFailed);
      expect(state.hasAudio, isFalse);
      expect(state.isLoading, isFalse);
    });

    test('with neither filePath nor url, says no audio once and does not load '
        'again', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);

      final container = _container(mockPlayer: mockPlayer);
      final seen = <RecordingPlayerState>[];
      container.listen(
        recordingPlayerProvider(_recordingId),
        (_, next) => seen.add(next),
      );
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.load();
      await notifier.load();

      verifyNever(() => mockPlayer.setFilePath(any()));
      verifyNever(() => mockPlayer.setUrl(any()));
      expect(seen, const [
        RecordingPlayerState(isLoading: false, hasAudio: false),
      ]);
    });

    test('loads the audio that arrives after there was none', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      when(() => mockPlayer.setUrl(any())).thenAnswer((_) async => null);
      final container = _container(mockPlayer: mockPlayer);
      container.listen(recordingPlayerProvider(_recordingId), (_, _) {});
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.load();

      await notifier.load(url: 'https://gcs/in.m4a');

      verify(() => mockPlayer.setUrl('https://gcs/in.m4a')).called(1);
      expect(
        container.read(recordingPlayerProvider(_recordingId)).hasAudio,
        isTrue,
      );
    });

    test(
      'reloading with the same filePath does not re-call setFilePath',
      () async {
        final mockPlayer = _MockAudioPlayer();
        _stubBasicPlayerStubs(mockPlayer);
        when(() => mockPlayer.setFilePath(any())).thenAnswer((_) async => null);

        final container = _container(
          mockPlayer: mockPlayer,
          resolver: (path) async => '/docs/$path',
        );
        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );
        await notifier.load(filePath: 'rec.m4a');
        await notifier.load(filePath: 'rec.m4a');

        verify(() => mockPlayer.setFilePath('/docs/rec.m4a')).called(1);
      },
    );
  });

  group('RecordingPlayerNotifier.loadStored', () {
    for (final (key, mime) in const [
      ('web_record_1.m4a', 'audio/mp4'),
      ('web_record_1.webm', 'audio/webm'),
    ]) {
      test('$key plays from browser storage as $mime', () async {
        final mockPlayer = _MockAudioPlayer();
        _stubBasicPlayerStubs(mockPlayer);
        when(() => mockPlayer.setUrl(any())).thenAnswer((_) async => null);
        final stored = Uint8List.fromList([1, 2, 3]);
        final made = <(Uint8List, String)>[];
        final container = ProviderContainer(
          overrides: [
            audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
            readFileBytesProvider.overrideWithValue(
              (path) async => path == key ? stored : Uint8List(0),
            ),
            playableUrlProvider.overrideWithValue((bytes, type) {
              made.add((bytes, type));
              return 'blob:made';
            }),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(recordingPlayerProvider(_recordingId).notifier)
            .loadStored(key);

        expect(made, [(stored, mime)]);
        verify(() => mockPlayer.setUrl('blob:made')).called(1);
        expect(
          container.read(recordingPlayerProvider(_recordingId)).hasAudio,
          isTrue,
        );
      });
    }
  });

  for (final (storage, read, error)
      in <(String, Future<Uint8List> Function(), RecordingPlayerError)>[
        (
          'with no bytes left',
          () async => Uint8List(0),
          RecordingPlayerError.fileNotFound,
        ),
        (
          'that refuses the read',
          () async => throw DatabaseError('UnknownError'),
          RecordingPlayerError.loadFailed,
        ),
      ]) {
    test('a storage $storage ends the load as ${error.name}', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      final container = ProviderContainer(
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
          readFileBytesProvider.overrideWithValue((_) => read()),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(recordingPlayerProvider(_recordingId).notifier)
          .loadStored('web_record_1.m4a');

      final state = container.read(recordingPlayerProvider(_recordingId));
      expect([state.isLoading, state.errorKind], [false, error]);
    });
  }

  group('RecordingPlayerNotifier.togglePlay', () {
    test('calls play when player reports not playing', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      when(
        () => mockPlayer.playerState,
      ).thenReturn(PlayerState(false, ProcessingState.ready));
      when(() => mockPlayer.play()).thenAnswer((_) async {});

      final container = _container(mockPlayer: mockPlayer);
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.togglePlay();

      verify(() => mockPlayer.play()).called(1);
    });

    test('calls pause when player reports playing', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      when(
        () => mockPlayer.playerState,
      ).thenReturn(PlayerState(true, ProcessingState.ready));
      when(() => mockPlayer.pause()).thenAnswer((_) async {});

      final container = _container(mockPlayer: mockPlayer);
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.togglePlay();

      verify(() => mockPlayer.pause()).called(1);
    });

    for (final (browser, webKit) in [('Chrome', false), ('WebKit', true)]) {
      for (final (tapped, from) in [
        (null, Duration.zero),
        (const Duration(seconds: 3), const Duration(seconds: 3)),
        (const Duration(seconds: 10), Duration.zero),
      ]) {
        test('in $browser, ▶ after the end with ${tapped ?? 'no'} tap on the '
            'wave plays from $from', () async {
          final player = _EndedPlayer(webKit: webKit);
          final container = _container(mockPlayer: player);
          final notifier = container.read(
            recordingPlayerProvider(_recordingId).notifier,
          );

          if (tapped != null) await notifier.seek(tapped);
          await notifier.togglePlay();

          expect(player.playedFrom, from);
        });
      }

      test('in $browser, ▶ during the replay pauses, and a tap on the wave '
          'keeps it playing', () async {
        final player = _EndedPlayer(webKit: webKit);
        final container = _container(mockPlayer: player);
        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );

        await notifier.togglePlay();
        await notifier.seek(const Duration(seconds: 5));
        expect(player.playing, isTrue);
        await notifier.togglePlay();

        expect(player.playing, isFalse);
        expect(player.playedFrom, Duration.zero);
      });

      test('in $browser, every replay after the end runs its clock, its seek '
          'and its end', () async {
        final player = _EndedPlayer(webKit: webKit);
        final container = _container(mockPlayer: player);
        final notifier = container.read(
          recordingPlayerProvider(_recordingId).notifier,
        );

        for (var replay = 0; replay < 2; replay++) {
          await notifier.togglePlay();
          player.elapse(const Duration(seconds: 2));
          expect(player.position, const Duration(seconds: 2));
          await notifier.seek(const Duration(seconds: 7));
          player.elapse(const Duration(seconds: 1));
          expect(player.position, const Duration(seconds: 8));
          player.elapse(const Duration(seconds: 2));
          expect(hasPlayedToEnd(player), isTrue);
        }
      });
    }

    testWidgets('in WebKit the disc shows pause during the replay', (
      tester,
    ) async {
      final player = _EndedPlayer(webKit: true);
      final container = _container(mockPlayer: player);
      await container
          .read(recordingPlayerProvider(_recordingId).notifier)
          .togglePlay();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlayPauseDisc(player: player, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Pause audio'), findsOneWidget);
    });
  });

  group('RecordingPlayerNotifier.load of an edited file', () {
    Future<RecordingPlayerNotifier> loadEdited(_EndedPlayer player) async {
      final container = _container(
        mockPlayer: player,
        resolver: (path) async => '/docs/$path',
      );
      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      await notifier.load(filePath: 'edited.m4a');
      return notifier;
    }

    test('after the end, the new file waits for ▶ and plays from its '
        'beginning', () async {
      final player = _EndedPlayer(webKit: false);

      final notifier = await loadEdited(player);

      expect(player.playing, isFalse);
      await notifier.togglePlay();
      expect(player.playing, isTrue);
      expect(player.playedFrom, Duration.zero);
    });

    test('after a pause midway, the new file is not playing', () async {
      final player = _EndedPlayer(webKit: false);
      await player.seek(const Duration(seconds: 3));
      await player.pause();

      await loadEdited(player);

      expect(player.playing, isFalse);
    });

    test('while playing midway, the new file is not playing', () async {
      final player = _EndedPlayer(webKit: false);
      await player.seek(const Duration(seconds: 3));
      expect(player.playing, isTrue);

      await loadEdited(player);

      expect(player.playing, isFalse);
    });
  });

  group('RecordingPlayerNotifier lifecycle', () {
    test('disposing the container disposes the underlying player', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);

      final container = ProviderContainer(
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
        ],
      );
      container.read(recordingPlayerProvider(_recordingId).notifier);
      container.dispose();

      verify(() => mockPlayer.dispose()).called(1);
    });

    test('does not write state after being disposed mid-load', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      final setUrlGate = Completer<Duration?>();
      when(() => mockPlayer.setUrl(any())).thenAnswer((_) => setUrlGate.future);

      final observer = _RecordingObserver();
      final container = ProviderContainer(
        observers: [observer],
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      final loadFuture = notifier.load(url: 'https://example.com/a.m4a');

      // Provider is torn down while the load is suspended on setUrl.
      container.dispose();
      verify(() => mockPlayer.dispose()).called(1);

      setUrlGate.complete(null);
      await loadFuture;

      // The observer saw the dispose (so it is attached and the provider is
      // gone), yet recorded no post-dispose update — the stale write was skipped.
      expect(observer.disposedProviders, isNotEmpty);
      expect(observer.lateUpdates, isEmpty);
    });

    test('does not write error state after being disposed mid-load', () async {
      final mockPlayer = _MockAudioPlayer();
      _stubBasicPlayerStubs(mockPlayer);
      final setUrlGate = Completer<Duration?>();
      when(() => mockPlayer.setUrl(any())).thenAnswer((_) => setUrlGate.future);

      final observer = _RecordingObserver();
      final container = ProviderContainer(
        observers: [observer],
        overrides: [
          audioPlayerFactoryProvider.overrideWithValue(() => mockPlayer),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(
        recordingPlayerProvider(_recordingId).notifier,
      );
      final loadFuture = notifier.load(url: 'https://example.com/a.m4a');

      // Provider torn down, then the suspended load fails: the catch must not
      // write loadFailed onto the dead notifier.
      container.dispose();
      verify(() => mockPlayer.dispose()).called(1);
      setUrlGate.completeError(Exception('late boom'));
      await loadFuture;

      expect(observer.disposedProviders, isNotEmpty);
      expect(observer.lateUpdates, isEmpty);
    });
  });
  test('the segments of an interrupted recording play in order, as one '
      'recording', () async {
    final mockPlayer = _MockAudioPlayer();
    _stubBasicPlayerStubs(mockPlayer);
    when(() => mockPlayer.setAudioSource(any())).thenAnswer((_) async => null);
    final container = _container(mockPlayer: mockPlayer);

    await container
        .read(recordingPlayerProvider(_recordingId).notifier)
        .loadFiles(['/docs/s_0.wav', '/docs/s_1.wav', '/docs/s_2.wav']);

    final played =
        verify(() => mockPlayer.setAudioSource(captureAny())).captured.single
            as ConcatenatingAudioSource;
    expect(
      [for (final c in played.children) (c as UriAudioSource).uri.path],
      ['/docs/s_0.wav', '/docs/s_1.wav', '/docs/s_2.wav'],
    );
    expect(
      container.read(recordingPlayerProvider(_recordingId)).hasAudio,
      true,
    );
  });
}
