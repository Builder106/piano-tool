import 'package:flutter/material.dart';

import 'book_page.dart';
import 'palette.dart';
import 'pencil_loop.dart';
import 'pressable.dart';

/// A few words to choose between on a page; the chosen one is circled in blue
/// pencil.
class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final u = unitOf(context);
    return Wrap(
      spacing: 22 * u,
      runSpacing: 10 * u,
      children: [
        for (final (v, label) in options)
          Pressable(
            label: label,
            selected: v == value,
            exclusive: true,
            onPressed: () => onChanged(v),
            child: _Word(label, circled: v == value),
          ),
      ],
    );
  }
}

/// A few words that are each on or off; the ones that are on are circled.
class Switches extends StatelessWidget {
  const Switches({super.key, required this.options});

  final List<({String label, bool on, ValueChanged<bool> onChanged})> options;

  @override
  Widget build(BuildContext context) {
    final u = unitOf(context);
    return Wrap(
      spacing: 22 * u,
      runSpacing: 10 * u,
      children: [
        for (final o in options)
          Pressable(
            label: o.label,
            toggled: o.on,
            onPressed: () => o.onChanged(!o.on),
            child: _Word(o.label, circled: o.on),
          ),
      ],
    );
  }
}

class _Word extends StatelessWidget {
  const _Word(this.text, {required this.circled});

  final String text;
  final bool circled;

  @override
  Widget build(BuildContext context) {
    final u = unitOf(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16 * u, vertical: 6 * u),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: CustomPaint(
            foregroundPainter: circled
                ? const LoopAround(grow: Size(30, 12))
                : null,
            child: Text(
              text,
              style: TextStyle(
                fontFamily: Fonts.ui,
                fontSize: 28 * u,
                height: 1.2,
                color: circled ? Palette.ink : Palette.graphite,
                fontVariations: [FontVariation('wght', circled ? 800 : 600)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
