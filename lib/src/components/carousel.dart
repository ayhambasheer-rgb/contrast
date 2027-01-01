import 'package:flutter/material.dart';

import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// Carousel position: one dot per page; the current page is an elongated
/// [ContrastColors.selected] pill, the others small
/// [ContrastColors.borderStrong] dots.
///
/// Use for: the position in a [ContrastCarousel] or a paged onboarding.
/// Don't use for: steps in a flow (use [ContrastStepIndicator]).
///
/// With [onTap], each dot jumps to its page through a 24dp-tall target (the
/// WCAG 2.2 minimum), so the dots sit close to the slides; swiping stays the
/// main way to move. Screen readers get one adjustable control ("Slide, 2 of 5") that moves with increase /
/// decrease.
///
/// Tokens: [ContrastSize.pageDot], [ContrastSize.pageDotActive],
/// [ContrastSize.dot], [ContrastSize.dotTarget], [ContrastRadius.control],
/// [ContrastMotion.normal].
class ContrastPageDots extends StatelessWidget {
  /// Dots for [index] of [count].
  const ContrastPageDots({
    super.key,
    required this.count,
    required this.index,
    this.onTap,
    this.semanticLabel = 'Slide',
    this.onPhoto = false,
  });

  /// The number of pages.
  final int count;

  /// The current page (0-based).
  final int index;

  /// Jumps to a page. Null makes the dots read-only.
  final ValueChanged<int>? onTap;

  /// The word announced before each position ("Slide 2 of 5").
  final String semanticLabel;

  /// White dots, for a photo behind them.
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // contrast-ignore: palette-in-ui — white on a photo in both themes.
    const white = ContrastPalette.white;
    final on = onPhoto ? white : c.selected;
    final rest = onPhoto
        ? white.withValues(alpha: ContrastOpacity.inactive)
        : c.borderStrong;
    final tap = onTap;
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    Widget dot(int i) => AnimatedContainer(
      duration: duration,
      curve: ContrastMotion.standard,
      width: i == index ? ContrastSize.pageDotActive : ContrastSize.pageDot,
      height: ContrastSize.dot,
      decoration: ShapeDecoration(
        color: i == index ? on : rest,
        shape: ContrastShape.pill,
      ),
    );
    final label = '$semanticLabel ${index + 1} of $count';
    if (tap == null) {
      return Semantics(
        container: true,
        label: label,
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ContrastSpace.xxs,
                ),
                child: dot(i),
              ),
          ],
        ),
      );
    }
    // One adjustable node for screen readers (swipe up/down to move), and a
    // 24dp-tall tap target per dot for touch, so the dots stay close.
    return Semantics(
      container: true,
      label: semanticLabel,
      value: '${index + 1} of $count',
      increasedValue: index < count - 1 ? '${index + 2} of $count' : null,
      decreasedValue: index > 0 ? '$index of $count' : null,
      onIncrease: index < count - 1 ? () => tap(index + 1) : null,
      onDecrease: index > 0 ? () => tap(index - 1) : null,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              ContrastTappable(
                key: ValueKey('page-dot-$i'),
                onTap: () => tap(i),
                selected: i == index,
                focusShape: ContrastShape.pill,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: ContrastSize.dotTarget,
                    minHeight: ContrastSize.dotTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ContrastSpace.xs,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: dot(i),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The hero slider: one full-width rounded media slide at a time, with
/// [ContrastPageDots] below.
///
/// It never moves on its own: nothing on a screen animates while it is idle.
/// Swipe with a finger or a mouse, or tap a dot; it loops in both
/// directions. Each slide is announced as "Slide n of m".
///
/// Use for: a few promotional or editorial slides at the top of a home or
/// catalogue. Don't use for: content people must read in full (motion
/// hides it), or more than ~6 slides (use a list).
///
/// Tokens: [ContrastSize.carousel], [ContrastRadius.media],
/// [ContrastMotion.normal].
class ContrastCarousel extends StatefulWidget {
  /// A carousel of [count] slides built by [itemBuilder].
  const ContrastCarousel({
    super.key,
    required this.count,
    required this.itemBuilder,
    this.height = ContrastSize.carousel,
    this.semanticLabel = 'Slide',
    this.onPageChanged,
  });

  /// How many slides.
  final int count;

  /// Builds slide `index` (0-based). The slide is clipped to the media
  /// radius.
  final IndexedWidgetBuilder itemBuilder;

  /// The slide height.
  final double height;

  /// The word announced before each position.
  final String semanticLabel;

  /// Called with the current slide index (0-based).
  final ValueChanged<int>? onPageChanged;

  @override
  State<ContrastCarousel> createState() => ContrastCarouselState();
}

/// The state of a [ContrastCarousel]; exposes [index] for tests and custom
/// controls.
class ContrastCarouselState extends State<ContrastCarousel> {
  // Starts far into an endless list so it can loop forwards (and be swiped
  // backwards) without rewinding through every slide.
  static const _start = 1000;
  late final PageController _pages = PageController(
    initialPage: _start * widget.count,
  );
  late int _page = _start * widget.count;

  /// The current slide (0-based).
  int get index => widget.count == 0 ? 0 : _page % widget.count;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pages,
            physics: const _SlidePhysics(),
            onPageChanged: (i) {
              setState(() => _page = i);
              widget.onPageChanged?.call(index);
            },
            itemBuilder: (context, i) {
              final k = i % count;
              return Semantics(
                container: true,
                label: '${widget.semanticLabel} ${k + 1} of $count',
                child: ClipRRect(
                  borderRadius: ContrastRadius.mediaAll,
                  child: widget.itemBuilder(context, k),
                ),
              );
            },
          ),
        ),
        if (count > 1) ...[
          ContrastPageDots(
            count: count,
            index: index,
            semanticLabel: widget.semanticLabel,
            onTap: (i) {
              _pages.animateToPage(
                _page - index + i,
                duration: ContrastMotion.of(context, ContrastMotion.normal),
                curve: ContrastMotion.standard,
              );
            },
          ),
        ],
      ],
    );
  }
}

/// A slide let go of settles on [ContrastMotion.spring], from the speed of
/// the finger.
class _SlidePhysics extends PageScrollPhysics {
  const _SlidePhysics({super.parent});

  @override
  _SlidePhysics applyTo(ScrollPhysics? ancestor) =>
      _SlidePhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => ContrastMotion.spring;
}
