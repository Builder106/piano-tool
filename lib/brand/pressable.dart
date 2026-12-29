import 'package:flutter/material.dart';

import 'palette.dart';

/// Anything on a page that can be pressed: by touch, by a computer keyboard
/// (Tab to it, then Enter or Space) and by a screen reader. A ring shows where
/// the keyboard is.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.label,
    required this.onPressed,
    required this.child,
    this.selected,
    this.toggled,
    this.exclusive = false,
    this.ring = Palette.ink,
  });

  /// What a screen reader says.
  final String label;
  final VoidCallback? onPressed;
  final Widget child;

  /// Whether this is the chosen one of several, or null when it is not a
  /// choice.
  final bool? selected;

  /// Whether this is switched on, or null when it is not a switch.
  final bool? toggled;

  /// Whether choosing this one lets go of the others beside it.
  final bool exclusive;

  /// The ring's colour: ink on a page, white on the field.
  final Color ring;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final press = widget.onPressed;
    return Semantics(
      button: true,
      enabled: press != null,
      selected: widget.selected,
      toggled: widget.toggled,
      inMutuallyExclusiveGroup: widget.exclusive ? true : null,
      label: widget.label,
      onTap: press,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          enabled: press != null,
          mouseCursor: press == null
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          onShowFocusHighlight: (on) => setState(() => _focused = on),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => press?.call(),
            ),
          },
          child: GestureDetector(
            onTap: press,
            behavior: HitTestBehavior.opaque,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: _focused
                    ? Border.all(color: widget.ring, width: 3)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
