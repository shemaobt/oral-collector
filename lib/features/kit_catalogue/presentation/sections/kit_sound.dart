import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/app_disc.dart';
import '../../../../shared/widgets/brush_sign.dart';
import '../../../../shared/widgets/record_button.dart';
import '../../../../shared/widgets/recording_clock.dart';
import '../../../../shared/widgets/round_button.dart';
import '../../../../shared/widgets/sound_strokes.dart';
import '../../../../shared/widgets/waveform_visualizer.dart';
import '../../../recording/presentation/widgets/seek_wave.dart';
import '../kit_item.dart';

void _nothing() {}

class KitSound extends StatelessWidget {
  const KitSound({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s24,
      children: [_Recording(), _Microphone()],
    );
  }
}

class _Recording extends StatelessWidget {
  const _Recording();

  static const _wave = [
    0.2,
    0.5,
    0.3,
    0.8,
    0.4,
    0.9,
    0.3,
    0.6,
    0.2,
    0.7,
    0.5,
    1.0,
    0.4,
    0.6,
    0.3,
    0.8,
    0.5,
    0.2,
    0.7,
    0.9,
    0.4,
    0.3,
    0.6,
    0.8,
    0.5,
    0.2,
    0.4,
    0.7,
    0.3,
    0.5,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SpacingScale.s16,
      children: [
        const RecordingClock(elapsed: Duration(minutes: 3, seconds: 12)),
        WaveformVisualizer(
          amplitudes: _wave,
          barColor: colors.mic,
          fillWidth: true,
          height: 60,
        ),
        SeekWave(
          position: const Duration(minutes: 1, seconds: 20),
          duration: const Duration(minutes: 3, seconds: 12),
          onSeek: (_) {},
        ),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: SpacingScale.s16,
          children: [
            const KitItem(
              label: 'Pausar',
              child: RoundButton.sign(
                sign: Sign.pause,
                semanticLabel: 'Pausar',
                onPressed: _nothing,
                tone: RoundButtonTone.resting,
              ),
            ),
            KitItem(
              label: 'Parar e salvar',
              child: SoundStrokes(
                diameter: RoundButtonSize.huge.diameter,
                color: colors.mic,
                sounding: true,
                child: const RoundButton.sign(
                  sign: Sign.stop,
                  semanticLabel: 'Parar e salvar',
                  onPressed: _nothing,
                  tone: RoundButtonTone.record,
                  size: RoundButtonSize.huge,
                ),
              ),
            ),
            KitItem(
              label: 'Continuar',
              child: RoundButton.sign(
                sign: Sign.mic,
                semanticLabel: 'Continuar gravando',
                onPressed: _nothing,
                tone: RoundButtonTone.resting,
                signColor: colors.mic,
              ),
            ),
            const KitItem(
              label: 'Descartar',
              child: RoundButton.sign(
                sign: Sign.trash,
                semanticLabel: 'Descartar',
                onPressed: _nothing,
                tone: RoundButtonTone.resting,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Microphone extends StatelessWidget {
  const _Microphone();

  @override
  Widget build(BuildContext context) {
    return const KitWrap(
      children: [
        KitItem(
          label: 'Pronto para gravar',
          child: RecordButton(size: DiscSize.big, calling: true),
        ),
        KitItem(
          label: 'Gravando',
          child: RecordButton(
            size: DiscSize.big,
            state: RecordButtonState.recording,
          ),
        ),
        KitItem(
          label: 'Pausado: sem traços',
          child: RecordButton(
            size: DiscSize.big,
            state: RecordButtonState.paused,
          ),
        ),
        KitItem(
          label: 'Salvando: argila',
          child: RoundButton.sign(
            sign: Sign.up,
            semanticLabel: 'Salvando',
            onPressed: _nothing,
            tone: RoundButtonTone.working,
            size: RoundButtonSize.big,
          ),
        ),
        KitItem(
          label: 'Microfone recusado',
          child: AppDisc(
            size: DiscSize.big,
            tone: DiscTone.failed,
            child: BrushSign(Sign.micOff),
          ),
        ),
      ],
    );
  }
}
