import 'package:flutter_test/flutter_test.dart';
import 'package:oral_collector/core/theme/genre_colors.dart';

void main() {
  int disc(GenreColors set, int index) =>
      set.forGenre(index, 'narrative')!.disc.toARGB32();

  test('light: positions 0-3 take g1-g4 and position 4 takes g1 again', () {
    expect(
      [for (var i = 0; i < 5; i++) disc(GenreColors.light, i)],
      [0xFFC9A26B, 0xFF89AAA3, 0xFF777D45, 0xFF9C5D45, 0xFFC9A26B],
    );
  });

  test('the unclassified genre has no colour at any position', () {
    for (final set in [GenreColors.light, GenreColors.dark]) {
      for (var i = 0; i < 6; i++) {
        expect(set.forGenre(i, 'unclassified'), isNull, reason: 'index $i');
      }
    }
  });
}
