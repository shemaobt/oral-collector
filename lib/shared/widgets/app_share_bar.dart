import 'package:flutter/widgets.dart';

const double _height = 12;
const double _gap = 3;
const double _radius = 3;
const double _minPart = 6;

class AppSharePart {
  const AppSharePart(this.value, this.color);

  final double value;
  final Color color;
}

class AppShareBar extends StatelessWidget {
  const AppShareBar({super.key, required this.parts});

  final List<AppSharePart> parts;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final widths = _widths([
              for (final p in parts) p.value,
            ], constraints.maxWidth - _gap * (parts.length - 1));
            return Row(
              spacing: _gap,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < parts.length; i++)
                  SizedBox(
                    width: widths[i],
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: parts[i].color,
                        borderRadius: BorderRadius.circular(_radius),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

List<double> _widths(List<double> values, double width) {
  final total = values.fold(0.0, (a, b) => a + b);
  final shares = total == 0
      ? List.filled(values.length, 1 / values.length)
      : [for (final v in values) v / total];
  final floored = List.filled(values.length, false);
  while (true) {
    final rest = width - _minPart * floored.where((f) => f).length;
    final restShare = [
      for (var i = 0; i < shares.length; i++)
        if (!floored[i]) shares[i],
    ].fold(0.0, (a, b) => a + b);
    final widths = [
      for (var i = 0; i < shares.length; i++)
        floored[i] ? _minPart : rest * shares[i] / restShare,
    ];
    final under = [
      for (var i = 0; i < widths.length; i++)
        if (!floored[i] && widths[i] < _minPart) i,
    ];
    if (under.isEmpty) return widths;
    for (final i in under) {
      floored[i] = true;
    }
  }
}
