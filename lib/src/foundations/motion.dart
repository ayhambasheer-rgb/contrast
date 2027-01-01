import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// Moves a number to [value] on [ContrastMotion.spring], and rebuilds with
/// each step.
///
/// Use for: a mark that slides between places (a selected pill, an
/// indicator). Change [value] while it moves and it carries on from where it
/// is, at the speed it has. Don't use for: fades and colours (use an implicit
/// animation with [ContrastMotion.of]).
///
/// Jumps straight to [value] under reduce motion.
class ContrastSpringBuilder extends StatefulWidget {
  /// Springs to [value].
  const ContrastSpringBuilder({
    super.key,
    required this.value,
    required this.builder,
    this.child,
  });

  /// Where to go.
  final double value;

  /// Builds with the value now.
  final ValueWidgetBuilder<double> builder;

  /// A part of the tree that does not depend on the value.
  final Widget? child;

  @override
  State<ContrastSpringBuilder> createState() => _ContrastSpringBuilderState();
}

class _ContrastSpringBuilderState extends State<ContrastSpringBuilder>
    with SingleTickerProviderStateMixin {
  // Close enough to stop: well under a pixel for a mark that moves by tabs.
  static const _tolerance = Tolerance(distance: 0.002, velocity: 0.05);

  late final AnimationController _c = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(ContrastSpringBuilder old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    if (ContrastMotion.reduced(context)) {
      _c.value = widget.value;
      return;
    }
    _c.animateWith(
      SpringSimulation(
        ContrastMotion.spring,
        _c.value,
        widget.value,
        _c.isAnimating ? _c.velocity : 0,
        snapToEnd: true,
        tolerance: _tolerance,
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: _c,
    builder: widget.builder,
    child: widget.child,
  );
}

/// A card that grows into the page it opens, and shrinks back when the page
/// closes.
///
/// Use for: a card or row that opens its own detail page, so people keep
/// their place in the list. Don't use for: settings rows, forms, or a page
/// that is not about the thing tapped (push a route, which also keeps the
/// iOS back swipe: this transition has none, so the page needs a back
/// button).
///
/// Anatomy: [cardBuilder] gets a callback that opens the page (pass it to
/// [ContrastCard.onTap]); [pageBuilder] gets one that closes it (pass it to
/// `onBack`), with an optional result for [onClosed].
///
/// Tokens: [ContrastMotion.slow], [ContrastRadius.card],
/// [ContrastColors.surface], [ContrastColors.canvas]. Opens at once under
/// reduce motion.
class ContrastOpenCard<T extends Object?> extends StatelessWidget {
  /// A card that opens [pageBuilder].
  const ContrastOpenCard({
    super.key,
    required this.cardBuilder,
    required this.pageBuilder,
    this.borderRadius = ContrastRadius.cardAll,
    this.onClosed,
    this.useRootNavigator = false,
    this.routeSettings,
  });

  /// The card. Call `open` when it is tapped.
  final Widget Function(BuildContext context, VoidCallback open) cardBuilder;

  /// The page. Call `close` to go back, with a result if there is one.
  final Widget Function(BuildContext context, void Function([T? result]) close)
  pageBuilder;

  /// The corners the page grows from: the card's own.
  final BorderRadius borderRadius;

  /// Called with the page's result once it starts to close.
  final ValueChanged<T?>? onClosed;

  /// Whether the page covers a shell around the nearest navigator (a bottom
  /// navigation bar).
  final bool useRootNavigator;

  /// The name and arguments of the page's route.
  final RouteSettings? routeSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return OpenContainer<T>(
      // The card draws its own fill, hairline and focus ring, unclipped.
      tappable: false,
      clipBehavior: Clip.none,
      // The card's content is gone before the page's appears: never two texts
      // on top of each other.
      transitionType: ContainerTransitionType.fadeThrough,
      closedElevation: ContrastElevation.flat,
      openElevation: ContrastElevation.flat,
      closedColor: c.surface,
      openColor: c.canvas,
      middleColor: c.canvas,
      closedShape: RoundedRectangleBorder(borderRadius: borderRadius),
      transitionDuration: ContrastMotion.of(context, ContrastMotion.slow),
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      onClosed: onClosed,
      closedBuilder: cardBuilder,
      openBuilder: (context, close) =>
          pageBuilder(context, ([result]) => close(returnValue: result)),
    );
  }
}

/// Slides between the steps of a flow: the next one comes from the end side,
/// the one before from the start side.
///
/// Use for: checkout, sign-up, setup, under a [ContrastStepIndicator]. Don't
/// use for: peer views (a [ContrastTabBar] or [ContrastTabSwitcher]).
///
/// Steps that leave are disposed: keep what people typed in the flow's own
/// state. Mirrors in RTL.
///
/// Tokens: [ContrastMotion.normal]. Swaps at once under reduce motion.
class ContrastStepSwitcher extends StatefulWidget {
  /// Shows [child] for step [index].
  const ContrastStepSwitcher({
    super.key,
    required this.index,
    required this.child,
  });

  /// The current step (0-based). Changing it starts the slide.
  final int index;

  /// The content of the current step.
  final Widget child;

  @override
  State<ContrastStepSwitcher> createState() => _ContrastStepSwitcherState();
}

class _ContrastStepSwitcherState extends State<ContrastStepSwitcher> {
  bool _back = false;

  @override
  void didUpdateWidget(ContrastStepSwitcher old) {
    super.didUpdateWidget(old);
    if (widget.index != old.index) _back = widget.index < old.index;
  }

  @override
  Widget build(BuildContext context) => PageTransitionSwitcher(
    duration: ContrastMotion.of(context, ContrastMotion.normal),
    // The slide is drawn for left to right; the other way round is its mirror.
    reverse: _back != (Directionality.of(context) == TextDirection.rtl),
    layoutBuilder: (entries) =>
        Stack(fit: StackFit.passthrough, children: entries),
    transitionBuilder: (child, animation, secondary) => SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondary,
      transitionType: SharedAxisTransitionType.horizontal,
      fillColor: Colors.transparent,
      child: child,
    ),
    child: KeyedSubtree(key: ValueKey(widget.index), child: widget.child),
  );
}

/// The pages behind a [ContrastBottomNav] or [ContrastNavigationRail]: one
/// shows at a time, and a change fades one out before the next fades in.
///
/// Use for: top-level sections. A page is built when it is first shown and
/// then stays alive, so it keeps its scroll position and its state. Don't use
/// for: steps of a flow ([ContrastStepSwitcher]).
///
/// Hidden pages take no focus, run no animations and are not read out.
///
/// Tokens: [ContrastMotion.normal]. Swaps at once under reduce motion.
class ContrastTabSwitcher extends StatefulWidget {
  /// Shows `children[index]`.
  const ContrastTabSwitcher({
    super.key,
    required this.index,
    required this.children,
  });

  /// The page to show.
  final int index;

  /// One page per section, in the order of the destinations.
  final List<Widget> children;

  @override
  State<ContrastTabSwitcher> createState() => _ContrastTabSwitcherState();
}

class _ContrastTabSwitcherState extends State<ContrastTabSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, value: 1)
    ..addStatusListener(_settle);
  late final Set<int> _built = {widget.index};
  int? _leaving;

  void _settle(AnimationStatus status) {
    if (status == AnimationStatus.completed && _leaving != null) {
      setState(() => _leaving = null);
    }
  }

  @override
  void didUpdateWidget(ContrastTabSwitcher old) {
    super.didUpdateWidget(old);
    if (widget.index == old.index) return;
    _built.add(widget.index);
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    if (duration == Duration.zero) {
      _leaving = null;
      _c.value = 1;
      return;
    }
    _leaving = old.index;
    _c
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      for (var i = 0; i < widget.children.length; i++)
        _built.contains(i)
            ? _page(i, widget.children[i])
            : SizedBox.shrink(key: ValueKey(i)),
    ],
  );

  Widget _page(int i, Widget child) {
    final current = i == widget.index;
    final leaving = i == _leaving && !current;
    return Visibility(
      key: ValueKey(i),
      visible: current || leaving,
      maintainState: true,
      child: IgnorePointer(
        ignoring: leaving,
        child: ExcludeSemantics(
          excluding: leaving,
          child: FadeThroughTransition(
            animation: current ? _c : kAlwaysCompleteAnimation,
            secondaryAnimation: leaving ? _c : kAlwaysDismissedAnimation,
            fillColor: Colors.transparent,
            child: child,
          ),
        ),
      ),
    );
  }
}
