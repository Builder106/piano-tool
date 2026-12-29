import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:piano_tool/brand/palette.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// WCAG 2.2 AA: 4.5 to 1 for text, 3 to 1 for large type and for drawing that
/// carries meaning.
void main() {
  const white = Color(0xFFFFFFFF);
  final dimmed = Color.alphaBlend(white.withValues(alpha: 0.8), Palette.field);

  test('text can be read on the ground it is set on', () {
    for (final (name, type, ground) in [
      ('ink on a page', Palette.ink, Palette.page),
      ('graphite on a page', Palette.graphite, Palette.page),
      ('a link on a page', Palette.pencilBlue, Palette.page),
      ('white on the field', white, Palette.field),
      ('a locked piece on the field', dimmed, Palette.field),
      ('small type on a button', white, Palette.pencilRedDeep),
    ]) {
      expect(_contrast(type, ground), greaterThanOrEqualTo(4.5), reason: name);
    }
  });

  test('large type and pencil marks can be seen', () {
    for (final (name, mark, ground) in [
      ('large type on a button', white, Palette.pencilRed),
      ('a red mark', Palette.pencilRed, Palette.page),
      ('music that is not yours to play', Palette.faint, Palette.page),
    ]) {
      expect(_contrast(mark, ground), greaterThanOrEqualTo(3), reason: name);
    }
  });
}
