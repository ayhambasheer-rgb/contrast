import 'dart:async';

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
/// With [onTap], each dot jumps to its page through a 24 × 48dp target
/// (the dot stays small and the dots stay close), and screen readers get
/// one adjustable control ("Slide, 2 of 5") that moves with increase /
/// decrease.
///
/// Tokens: [ContrastSize.pageDot], [ContrastSize.pageDotActive],
/// [ContrastRadius.control], [ContrastMotion.normal].
class ContrastPageDots extends StatelessWidget {
  /// Dots for [index] of [count].
  const ContrastPageDots({
    super.key,
    required this.count,
    required this.index,
    this.onTap,
    this.semanticLabel = 'Slide',
  });

  /// The number of pages.
  final int count;

  /// The current page (0-based).
  final int index;

  /// Jumps to a page. Null makes the dots read-only.
  final ValueChanged<int>? onTap;

  /// The word announced before each position ("Slide 2 of 5").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tap = onTap;
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    Widget dot(int i) => AnimatedContainer(
      duration: duration,
      curve: ContrastMotion.standard,
      width: i == index ? ContrastSize.pageDotActive : ContrastSize.pageDot,
      height: ContrastSize.pageDot,
      decoration: ShapeDecoration(
        color: i == index ? c.selected : c.borderStrong,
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
    // 24 × 48dp tap target per dot for touch, so the dots stay close.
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
                child: SizedBox(
                  height: ContrastSize.minTouch,
                  width: ContrastSize.minTouch / 2,
                  child: Center(child: dot(i)),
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
/// It loops forwards on its own every [interval]; a touch (swipe, press or
/// dot tap) pauses it for [pauseAfterTouch]; it never moves under reduce
/// motion or while its route or tab is hidden (`TickerMode` off). Swipe
/// with a finger or a mouse, or tap a dot. Each slide is announced as
/// "Slide n of m".
///
/// Use for: a few promotional or editorial slides at the top of a home or
/// catalogue. Don't use for: content people must read in full (motion
/// hides it), or more than ~6 slides (use a list).
///
/// Tokens: [ContrastSize.carousel], [ContrastRadius.media],
/// [ContrastMotion.carouselInterval], [ContrastMotion.carouselResume],
/// [ContrastMotion.slow], [ContrastSpace.md].
class ContrastCarousel extends StatefulWidget {
  /// A carousel of [count] slides built by [itemBuilder].
  const ContrastCarousel({
    super.key,
    required this.count,
    required this.itemBuilder,
    this.height = ContrastSize.carousel,
    this.interval = ContrastMotion.carouselInterval,
    this.pauseAfterTouch = ContrastMotion.carouselResume,
    this.autoplay = true,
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

  /// How long each slide stays before advancing.
  final Duration interval;

  /// How long the carousel stays still after a touch.
  final Duration pauseAfterTouch;

  /// Whether it advances on its own.
  final bool autoplay;

  /// The word announced before each position.
  final String semanticLabel;

  /// Called with the current slide index (0-based).
  final ValueChanged<int>? onPageChanged;

  @override
  State<ContrastCarousel> createState() => ContrastCarouselState();
}

/// The state of a [ContrastCarousel]; exposes [index] and [advance] for
/// tests and custom controls.
class ContrastCarouselState extends State<ContrastCarousel> {
  // Starts far into an endless list so it can loop forwards (and be swiped
  // backwards) without rewinding through every slide.
  static const _start = 1000;
  late final PageController _pages = PageController(
    initialPage: _start * widget.count,
  );
  late int _page = _start * widget.count;
  Timer? _timer;
  DateTime? _touchedAt;

  /// The current slide (0-based).
  int get index => widget.count == 0 ? 0 : _page % widget.count;

  /// Whether a recent touch is holding the carousel still.
  bool get paused =>
      _touchedAt != null &&
      DateTime.now().difference(_touchedAt!) < widget.pauseAfterTouch;

  @override
  void initState() {
    super.initState();
    if (widget.autoplay) {
      _timer = Timer.periodic(widget.interval, (_) => advance());
    }
  }

  /// Moves to the next slide unless paused, reduced, hidden or single.
  /// Returns whether it moved.
  bool advance() {
    if (!mounted || !_pages.hasClients || widget.count < 2) return false;
    if (!TickerMode.of(context)) return false;
    if (ContrastMotion.reduced(context) || paused) return false;
    _pages.animateToPage(
      _page + 1,
      duration: ContrastMotion.slow,
      curve: ContrastMotion.standard,
    );
    return true;
  }

  void _touch() => _touchedAt = DateTime.now();

  @override
  void dispose() {
    _timer?.cancel();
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
          child: Listener(
            onPointerDown: (_) => _touch(),
            onPointerUp: (_) => _touch(),
            child: PageView.builder(
              controller: _pages,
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
        ),
        if (count > 1) ...[
          const SizedBox(height: ContrastSpace.xs),
          ContrastPageDots(
            count: count,
            index: index,
            semanticLabel: widget.semanticLabel,
            onTap: (i) {
              _touch();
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
