import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oral_collector/features/recording/presentation/notifiers/recording_player_notifier.dart';
import 'package:oral_collector/features/recording/presentation/widgets/recording_player_controls.dart';
import 'package:oral_collector/features/recording/presentation/widgets/seek_wave.dart';

import '../../../../support/text_scale.dart';

class _MockAudioPlayer extends Mock implements AudioPlayer {}

const _length = Duration(seconds: 100);

class _Player extends Fake implements AudioPlayer {
  _Player(this.playerState);

  @override
  PlayerState playerState;
  @override
  Duration position = const Duration(seconds: 20);

  @override
  Duration? get duration => _length;
  @override
  int? get currentIndex => 0;
  @override
  AudioSource? get audioSource => AudioSource.uri(Uri.parse('file:///a.m4a'));
  @override
  Stream<Duration?> get durationStream => Stream.value(_length);
  @override
  Stream<Duration> get positionStream => Stream.value(position);
  @override
  Stream<PlayerState> get playerStateStream => Stream.value(playerState);

  @override
  Future<void> pause() async =>
      playerState = PlayerState(false, playerState.processingState);
  @override
  Future<void> seek(Duration? to, {int? index}) async => position = to!;
  @override
  Future<Duration?> setAudioSource(
    AudioSource source, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
  }) async {
    position = initialPosition!;
    playerState = PlayerState(playerState.playing, ProcessingState.ready);
    return _length;
  }

  @override
  Future<void> dispose() async {}
}

Future<_Player> _pumpPlayer(
  WidgetTester tester, {
  required bool playing,
  ProcessingState processing = ProcessingState.ready,
}) async {
  final player = _Player(PlayerState(playing, processing));
  await pumpAtTextScale(
    tester,
    scale: 1.0,
    size: const Size(400, 640),
    overrides: [audioPlayerFactoryProvider.overrideWithValue(() => player)],
    child: const RecordingPlayerControls(recordingId: 'rec'),
  );
  await tester.pump();
  return player;
}

Future<void> _tapWave(WidgetTester tester, double fraction) async {
  final wave = tester.getRect(find.byType(SeekWave));
  await tester.tapAt(Offset(wave.left + wave.width * fraction, wave.center.dy));
  await tester.pump();
}

void _expectAt(_Player player, int seconds) =>
    expect(player.position.inSeconds, closeTo(seconds, 1));

void main() {
  testWidgets('the wave stays tappable at 320dp, text 2.0, one hour or more', (
    tester,
  ) async {
    final player = _MockAudioPlayer();
    when(() => player.dispose()).thenAnswer((_) async {});
    when(
      () => player.durationStream,
    ).thenAnswer((_) => Stream.value(const Duration(hours: 1, minutes: 5)));
    when(() => player.positionStream).thenAnswer(
      (_) => Stream.value(const Duration(hours: 1, minutes: 3, seconds: 12)),
    );
    when(() => player.playerStateStream).thenAnswer(
      (_) => Stream.value(PlayerState(false, ProcessingState.ready)),
    );

    await pumpAtTextScale(
      tester,
      scale: 2.0,
      size: const Size(320, 640),
      overrides: [audioPlayerFactoryProvider.overrideWithValue(() => player)],
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: RecordingPlayerControls(recordingId: 'rec'),
      ),
    );
    await tester.pump();

    expectNoOverflow(tester);
    expect(
      tester.getSize(find.byType(SeekWave)).width,
      greaterThanOrEqualTo(72),
    );
  });

  for (final (name, fraction, seconds) in [
    ('further along', 0.75, 75),
    ('back', 0.1, 10),
  ]) {
    testWidgets('playing, a tap $name goes on playing from there', (
      tester,
    ) async {
      final player = await _pumpPlayer(tester, playing: true);

      await _tapWave(tester, fraction);

      _expectAt(player, seconds);
      expect(player.playerState.playing, isTrue);
    });
  }

  testWidgets('paused, a tap moves there and stays paused', (tester) async {
    final player = await _pumpPlayer(tester, playing: false);

    await _tapWave(tester, 0.75);

    _expectAt(player, 75);
    expect(player.playerState.playing, isFalse);
  });

  testWidgets('ended, a tap moves there and stays stopped', (tester) async {
    final player = await _pumpPlayer(
      tester,
      playing: true,
      processing: ProcessingState.completed,
    );

    await _tapWave(tester, 0.75);

    _expectAt(player, 75);
    expect(player.playerState.playing, isFalse);
  });

  testWidgets('playing, an arrow key moves and goes on playing', (
    tester,
  ) async {
    final player = await _pumpPlayer(tester, playing: true);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);

    _expectAt(player, 25);
    expect(player.playerState.playing, isTrue);
  });

  testWidgets('playing, a screen reader adjustment goes on playing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final player = await _pumpPlayer(tester, playing: true);

    tester.semantics.increase(find.semantics.byFlag(SemanticsFlag.isSlider));
    await tester.pump();

    _expectAt(player, 25);
    expect(player.playerState.playing, isTrue);
    semantics.dispose();
  });
}
