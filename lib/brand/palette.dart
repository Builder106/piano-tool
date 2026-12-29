import 'package:flutter/painting.dart';

/// Brand colours. The app is a method book: a blue field, white pages, ink
/// engraving, and a teacher's two pencils, blue for what to play and red for
/// what to fix.
abstract final class Palette {
  /// The field the pages lie on.
  static const field = Color(0xFF1F4FE0);

  /// A page of the book.
  static const page = Color(0xFFFFFFFF);
  static const ink = Color(0xFF111327);

  /// Secondary text on a page. About 6:1 against [page].
  static const graphite = Color(0xFF5B6075);

  /// Rules and resting detail on a page.
  static const rule = Color(0xFFD9DDEA);

  /// Music that is there but not yours to play, and letters not found yet.
  /// Only for things drawn large: 3:1 against [page].
  static const faint = Color(0xFF8D94A8);
  static const pencilBlue = Color(0xFF1F4FE0);
  static const pencilRed = Color(0xFFF0402A);

  /// The same pencil pressed harder, for filled buttons whose type is small:
  /// 4.7:1 under white, where [pencilRed] is 3.8:1.
  static const pencilRedDeep = Color(0xFFD93420);

  /// Secondary text on the field. About 5:1 against [field].
  static const quietOnField = Color(0xFFDCE4FF);
}

abstract final class Fonts {
  static const ui = 'AtkinsonHyperlegibleNext';
  static const music = 'Bravura';
}
