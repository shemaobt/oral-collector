import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/router/navigation.dart';

import 'notifiers/recording_session_notifier.dart' show isWebPlatformProvider;
import 'notifiers/trim_editor_notifier.dart';
import 'notifiers/trim_player_provider.dart';
import 'notifiers/what_stays_playback.dart';
import 'widgets/divide_phone_body.dart';
import 'widgets/leave_cut_question.dart';

class DivideScreen extends ConsumerStatefulWidget {
  const DivideScreen({super.key, required this.recordingId});

  final String recordingId;

  @override
  ConsumerState<DivideScreen> createState() => _DivideScreenState();
}

class _DivideScreenState extends ConsumerState<DivideScreen> {
  late final AudioPlayer _player;
  late Duration _position;
  late bool _playing;
  bool _onTop = true;
  bool _asking = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    _player = ref
        .listenManual(trimPlayerProvider(widget.recordingId), (_, _) {})
        .read();
    _position = _player.position;
    _playing = _player.playing;
    _subscriptions
      ..add(_player.positionStream.listen((p) => setState(() => _position = p)))
      ..add(
        _player.playerStateStream.listen(
          (s) => setState(() => _playing = s.playing),
        ),
      );
    if (!ref.read(isWebPlatformProvider)) {
      _subscriptions.add(watchPlayhead(_player, _keepToWhatStays));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onTop = ModalRoute.isCurrentOf(context) ?? true;
  }

  void _keepToWhatStays(Duration position) {
    if (!_onTop && !_asking) return;
    final state = ref.read(trimEditorProvider(widget.recordingId));
    keepToWhatStays(_player, state, position);
  }

  Future<void> _toggle() async {
    if (_playing) return _player.pause();
    if (!ref.read(isWebPlatformProvider)) {
      final state = ref.read(trimEditorProvider(widget.recordingId));
      if (!await seekToWhatStays(_player, state) || !mounted) return;
    }
    await _player.play();
  }

  void _putPlayhead(Duration at) {
    final state = ref.read(trimEditorProvider(widget.recordingId));
    if (!ref.read(isWebPlatformProvider) && state.staysFrom(at) != at) {
      unawaited(_player.pause());
    }
    setState(() => _position = at);
    unawaited(_player.seek(at));
  }

  Future<void> _close() async {
    final state = ref.read(trimEditorProvider(widget.recordingId));
    if (state.decision.hasEdits) {
      _asking = true;
      final leave = await askToLeaveCut(context);
      _asking = false;
      if (!leave) return;
    }
    if (mounted) {
      popOrGo(context, '/recording/${widget.recordingId}', true);
    }
  }

  @override
  void dispose() {
    unawaited(Future.wait([for (final s in _subscriptions) s.cancel()]));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trimEditorProvider(widget.recordingId));
    final notifier = ref.read(trimEditorProvider(widget.recordingId).notifier);
    final recording = state.recording;
    if (recording == null) return const SizedBox.shrink();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: DividePhoneBody(
          recording: recording,
          total: state.totalDuration,
          position: _position,
          playing: _playing,
          bars: state.bars,
          onLeave: () => unawaited(_close()),
          onToggle: () => unawaited(_toggle()),
          onSeek: (f) => _putPlayhead(state.totalDuration * f),
          start: state.startFraction,
          end: state.endFraction,
          takenOut: state.takenOut,
          parts: [
            for (final part in state.divisionParts)
              (start: part.start, end: part.end, out: part.out),
          ],
          divisions: state.countedSplits.length,
          onDivideHere: state.canDivideAt(_position)
              ? () => notifier.divideAt(_position)
              : null,
          onUndoLast: notifier.undoLastDivision,
          onContinue: state.countedSplits.isEmpty
              ? null
              : () => unawaited(
                  context.push(
                    '/recording/${widget.recordingId}/trim/divide/parts',
                  ),
                ),
        ),
      ),
    );
  }
}
