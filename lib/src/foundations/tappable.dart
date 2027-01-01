import 'package:flutter/material.dart';

import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// Paints the Contrast focus ring around [child] when [visible]: a
/// [ContrastStroke.focus] stroke in [ContrastColors.focus] (the inverse of
/// the canvas), drawn [ContrastStroke.focusGap] outside the child's
/// [shape]. The gap keeps the ring readable against a black or white fill.
///
/// Use for: custom controls that manage their own focus. Contrast
/// components and [ContrastTappable] already draw it.
class ContrastFocusRing extends StatelessWidget {
  /// Rings [child] when [visible].
  const ContrastFocusRing({
    super.key,
    required this.visible,
    required this.child,
    this.shape = ContrastShape.pill,
    this.inset = EdgeInsets.zero,
  });

  /// Whether the ring shows (keyboard / switch focus only, not touch).
  final bool visible;

  /// The outline the ring follows, before the gap is added. Pass the
  /// control's own shape ([ContrastShape.pill] for controls, the card or
  /// field shape for containers) so the ring follows it exactly: rounded
  /// rectangles grow their radius by the gap, pills and circles stay pills
  /// and circles.
  final ShapeBorder shape;

  /// How far the drawn control sits inside [child]'s box.
  final EdgeInsets inset;

  /// The focused control.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: visible
        ? _RingPainter(
            shape,
            inset,
            context.colors.focus,
            Directionality.of(context),
          )
        : null,
    child: child,
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.shape, this.inset, this.color, this.direction);

  final ShapeBorder shape;
  final EdgeInsets inset;
  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    const out = ContrastStroke.focusGap + ContrastStroke.focus / 2;
    final rect = inset.deflateRect(Offset.zero & size).inflate(out);
    // Rounded rectangles grow their radius by the offset so the ring stays
    // concentric; pills and circles are concentric by construction.
    final s = shape;
    final ShapeBorder grown = s is RoundedRectangleBorder
        ? RoundedRectangleBorder(
            borderRadius: s.borderRadius.add(
              const BorderRadius.all(Radius.circular(out)),
            ),
          )
        : s is StadiumBorder
        // contrast-ignore: raw-radius — the focus outline of a given pill.
        ? const StadiumBorder()
        : s is CircleBorder
        ? const CircleBorder()
        : s;
    canvas.drawPath(
      grown.getOuterPath(rect, textDirection: direction),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ContrastStroke.focus
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color ||
      old.shape != shape ||
      old.inset != inset ||
      old.direction != direction;
}

/// The interaction primitive for anything tappable that is not a Material
/// button: tiles, swatches, calendar cells, custom cards, rating stars.
///
/// It gives the mark every state a button has:
/// * **pressed** — the mark dims to [ContrastOpacity.pressedMark]; hover
///   changes nothing;
/// * **focus** — keyboard focus draws a [ContrastFocusRing], and Enter or
///   Space activate it;
/// * **disabled** — with no [onTap] it leaves focus traversal, ignores
///   touches and is announced as disabled;
/// * **semantics** — announced as a button with [semanticLabel].
///
/// Use for: custom tappable marks. Don't use for: buttons, chips, list
/// rows (use [ContrastButton], [ContrastChip], [ContrastListTile]). It adds
/// no size: give the child at least a [ContrastSize.minTouch] box.
///
/// Tokens: [ContrastOpacity.pressedMark], [ContrastStroke.focus],
/// [ContrastColors.focus], [ContrastMotion.fast].
class ContrastTappable extends StatefulWidget {
  /// Wraps [child] with pressed, focus, disabled and button semantics.
  const ContrastTappable({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.selected,
    this.focusShape = ContrastShape.menu,
    this.focusNode,
    this.autofocus = false,
  });

  /// The mark.
  final Widget child;

  /// Called on tap, Enter or Space. Null disables the mark.
  final VoidCallback? onTap;

  /// What a screen reader announces. Required unless [child] already
  /// carries a label.
  final String? semanticLabel;

  /// For toggles: announced as selected / not selected.
  final bool? selected;

  /// The outline of the focus ring: the mark's own shape
  /// ([ContrastShape.pill] for pill marks, [ContrastShape.circle] for dots
  /// and swatches, [ContrastShape.card] for cards).
  final ShapeBorder focusShape;

  /// An optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<ContrastTappable> createState() => _ContrastTappableState();
}

class _ContrastTappableState extends State<ContrastTappable> {
  bool _pressed = false;
  bool _focused = false;

  void _press(bool v) {
    if (_pressed != v) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final enabled = onTap != null;
    final dim = enabled && _pressed;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: onTap,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onTap?.call();
              return null;
            },
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) {
              onTap?.call();
              return null;
            },
          ),
        },
        // contrast-ignore: raw-gesture — this is ContrastTappable itself.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          onTapDown: enabled ? (_) => _press(true) : null,
          onTapUp: enabled ? (_) => _press(false) : null,
          onTapCancel: enabled ? () => _press(false) : null,
          child: ContrastFocusRing(
            visible: _focused && enabled,
            shape: widget.focusShape,
            child: AnimatedOpacity(
              opacity: dim ? ContrastOpacity.pressedMark : 1,
              duration: ContrastMotion.of(context, ContrastMotion.fast),
              curve: ContrastMotion.standard,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Hosts a Material control that owns a [FocusNode] and draws the
/// Contrast [ContrastFocusRing] while it has keyboard focus.
///
/// Use for: wrapping Material buttons so they get the 2dp ring with a 2dp
/// gap instead of a tinted overlay. [builder] receives the node to pass to
/// the control.
class ContrastFocusHost extends StatefulWidget {
  /// Builds a control around a managed focus node.
  const ContrastFocusHost({
    super.key,
    required this.builder,
    this.shape = ContrastShape.pill,
    this.inset = EdgeInsets.zero,
    this.focusNode,
  });

  /// Builds the control with the node it must use.
  final Widget Function(BuildContext context, FocusNode node) builder;

  /// The outline the ring follows: the control's shape (a pill by
  /// default, since every Contrast control is one).
  final ShapeBorder shape;

  /// How far the drawn control sits inside its touch target, so the ring
  /// hugs a 32dp chip or a 40dp disc, not the 48dp box around it.
  final EdgeInsets inset;

  /// An optional external node; otherwise one is created.
  final FocusNode? focusNode;

  @override
  State<ContrastFocusHost> createState() => _ContrastFocusHostState();
}

class _ContrastFocusHostState extends State<ContrastFocusHost> {
  FocusNode? _own;
  bool _ring = false;

  FocusNode get _node => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _node.addListener(_update);
    FocusManager.instance.addHighlightModeListener(_mode);
  }

  @override
  void didUpdateWidget(ContrastFocusHost old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_update);
      _node.addListener(_update);
    }
  }

  void _mode(FocusHighlightMode _) => _update();

  void _update() {
    final v =
        _node.hasPrimaryFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (v != _ring && mounted) setState(() => _ring = v);
  }

  @override
  void dispose() {
    _node.removeListener(_update);
    FocusManager.instance.removeHighlightModeListener(_mode);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ContrastFocusRing(
    visible: _ring,
    shape: widget.shape,
    inset: widget.inset,
    child: widget.builder(context, _node),
  );
}
