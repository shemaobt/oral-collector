import 'package:flutter/material.dart';

import '../../features/recording/domain/entities/classification.dart';
import 'app_colors.dart';

class GenreTone {
  const GenreTone({required this.disc, required this.onDisc});

  final Color disc;
  final Color onDisc;

  static GenreTone lerp(GenreTone a, GenreTone b, double t) => GenreTone(
    disc: Color.lerp(a.disc, b.disc, t)!,
    onDisc: Color.lerp(a.onDisc, b.onDisc, t)!,
  );
}

class GenreColors extends ThemeExtension<GenreColors> {
  const GenreColors({required this.tones});

  final List<GenreTone> tones;

  GenreTone? forGenre(int index, String genreId) =>
      genreId == kUnclassifiedGenreId ? null : tones[index % tones.length];

  static GenreColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<GenreColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  GenreColors copyWith({List<GenreTone>? tones}) =>
      GenreColors(tones: tones ?? this.tones);

  @override
  GenreColors lerp(covariant ThemeExtension<GenreColors>? other, double t) {
    if (other is! GenreColors) return this;
    return GenreColors(
      tones: [
        for (var i = 0; i < tones.length; i++)
          GenreTone.lerp(tones[i], other.tones[i], t),
      ],
    );
  }

  static const light = GenreColors(
    tones: [
      GenreTone(disc: Color(0xFFC9A26B), onDisc: AppColors.foreground),
      GenreTone(disc: Color(0xFF89AAA3), onDisc: AppColors.foreground),
      GenreTone(disc: Color(0xFF777D45), onDisc: AppColors.background),
      GenreTone(disc: Color(0xFF9C5D45), onDisc: AppColors.background),
    ],
  );

  static const dark = GenreColors(
    tones: [
      GenreTone(disc: Color(0xFFC9A26B), onDisc: AppColors.darkBackground),
      GenreTone(disc: Color(0xFF89AAA3), onDisc: AppColors.darkBackground),
      GenreTone(disc: Color(0xFF98A05C), onDisc: AppColors.darkBackground),
      GenreTone(disc: Color(0xFFBD7559), onDisc: AppColors.darkBackground),
    ],
  );
}
