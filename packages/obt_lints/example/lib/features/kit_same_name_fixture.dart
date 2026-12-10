import 'dart:ui' as ui;

class Card {
  const Card();
}

class Chip {
  const Chip();
}

List<Object> domainPieces() => [
  const Card(),
  const Chip(),
  Card.new,
  ui.TextStyle(),
];
