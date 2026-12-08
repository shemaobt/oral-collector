import '../widgets/brush_sign.dart';

Sign genreSign(String? iconName) => switch (iconName) {
  'book-open' => Sign.book,
  'music' => Sign.music,
  'clipboard-list' => Sign.clipboard,
  'message-circle' => Sign.speak,
  'tag' => Sign.tag,
  _ => Sign.layers,
};
