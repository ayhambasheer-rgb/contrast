import 'package:flutter/material.dart';

import '../foundations/frosted.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'navigation.dart';

// The page structures an app repeats, as slots. A new screen is assembled from
// one of them instead of rebuilding the scaffold, the safe areas, the frosted
// bar and the 16dp grid by hand. A template only lays out.

/// A titled page: a bar, an optional fixed header, a scrolling list and a bar
/// at the foot.
///
/// Use for: lists, forms, settings, the steps of a checkout. Don't use for:
/// a page that opens with a photo (use [ContrastDetailPage]) or the app shell
/// with its navigation (use a `Scaffold`).
///
/// Give the content as [children] (laid out on the 16dp grid) or as a [body].
/// [bottomBar] is docked ([ContrastActionFooter]); [floatingBar] floats over
/// the list, which scrolls clear of it. [ContrastListPage.pinned] keeps the
/// bar on screen, frosted, over [slivers].
///
/// Tokens: [ContrastSize.topBar], [ContrastSpace.page], [ContrastSpace.xl].
class ContrastListPage extends StatelessWidget {
  /// A page titled [title].
  const ContrastListPage({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
    this.header,
    this.children,
    this.body,
    this.padding = contentPadding,
    this.controller,
    this.bottomBar,
    this.floatingBar,
  }) : slivers = null,
       assert(
         (body == null) != (children == null),
         'Give the content as body or as children, not both.',
       ),
       assert(
         bottomBar == null || floatingBar == null,
         'One bar at the foot of a page.',
       );

  /// A page whose bar stays pinned and frosts over [slivers].
  const ContrastListPage.pinned({
    super.key,
    required this.title,
    required List<Widget> this.slivers,
    this.onBack,
    this.actions = const [],
    this.controller,
    this.bottomBar,
    this.floatingBar,
  }) : header = null,
       children = null,
       body = null,
       padding = contentPadding;

  /// The default space around [children].
  static const EdgeInsets contentPadding = EdgeInsets.fromLTRB(
    ContrastSpace.lg,
    ContrastSpace.xs,
    ContrastSpace.lg,
    ContrastSpace.xl,
  );

  /// The page title.
  final String title;

  /// Called by the back button. Null pops the route when it can.
  final VoidCallback? onBack;

  /// Up to two actions in the bar.
  final List<Widget> actions;

  /// Fixed under the bar: a search field, a segmented control.
  final Widget? header;

  /// The content, in order.
  final List<Widget>? children;

  /// The content as one widget that scrolls itself.
  final Widget? body;

  /// The space around [children].
  final EdgeInsets padding;

  /// Controls the list.
  final ScrollController? controller;

  /// Docked at the foot, under the content.
  final Widget? bottomBar;

  /// Floats over the foot of the content, usually a [ContrastActionBar].
  final Widget? floatingBar;

  /// Pinned form: the content.
  final List<Widget>? slivers;

  @override
  Widget build(BuildContext context) {
    final bar = floatingBar ?? bottomBar;
    final pinned = slivers;
    if (pinned != null) {
      return Scaffold(
        extendBody: floatingBar != null,
        bottomNavigationBar: bar,
        body: CustomScrollView(
          controller: controller,
          slivers: [
            ContrastSliverHeader(
              title: title,
              onBack: onBack,
              actions: actions,
            ),
            ...pinned,
            const _FootSliver(),
          ],
        ),
      );
    }
    return Scaffold(
      extendBody: floatingBar != null,
      appBar: ContrastTopBar(title: title, onBack: onBack, actions: actions),
      bottomNavigationBar: bar,
      // A builder, so the insets are the scaffold's: with a floating bar they
      // include its height.
      body: Builder(
        builder: (context) {
          final foot = MediaQuery.paddingOf(context).bottom;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              Expanded(
                child:
                    body ??
                    ListView(
                      controller: controller,
                      padding: padding + EdgeInsets.only(bottom: foot),
                      children: children!,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The space that lets the last sliver scroll clear of a floating bar.
class _FootSliver extends StatelessWidget {
  const _FootSliver();

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(
      height: MediaQuery.paddingOf(context).bottom + ContrastSpace.xl,
    ),
  );
}

/// A page that opens with a photo: a product, a place, an article.
///
/// Use for: one thing worth seeing before reading. Don't use for: lists and
/// forms (use [ContrastListPage]).
///
/// White buttons float over the [media]; once it has scrolled under the bar,
/// the bar frosts and the buttons settle on it. The bar shows no title: the
/// page's own heading is in the content. Put the page's one action in
/// [floatingBar].
///
/// Tokens: [ContrastSize.heroMedia], [ContrastSize.topBar],
/// [ContrastOpacity.frosted], [ContrastSpace.page].
class ContrastDetailPage extends StatefulWidget {
  /// A page under [media].
  const ContrastDetailPage({
    super.key,
    required this.media,
    required this.children,
    this.mediaHeight = ContrastSize.heroMedia,
    this.onBack,
    this.backIcon = ContrastIcons.back,
    this.backLabel,
    this.actions,
    this.floatingBar,
    this.padding = const EdgeInsets.all(ContrastSpace.lg),
  });

  /// The photo or gallery, full width and [mediaHeight] tall. It runs under
  /// the status bar.
  final Widget media;

  /// The content under it, in order.
  final List<Widget> children;

  /// How tall the media is.
  final double mediaHeight;

  /// Called by the leading button. Null pops the route.
  final VoidCallback? onBack;

  /// The leading glyph: back, or [ContrastIcons.close] for a page that came
  /// up over another.
  final ContrastIconData backIcon;

  /// Names the leading button; the platform's "Back" by default.
  final String? backLabel;

  /// Buttons at the end of the bar. `onImage` is true while they float over
  /// the media: pass it to [ContrastIconButton.onImage].
  final List<Widget> Function(BuildContext context, bool onImage)? actions;

  /// The page's one action, floating: usually a [ContrastActionBar].
  final Widget? floatingBar;

  /// The space around [children].
  final EdgeInsets padding;

  @override
  State<ContrastDetailPage> createState() => _ContrastDetailPageState();
}

class _ContrastDetailPageState extends State<ContrastDetailPage> {
  bool _frosted = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final bar = MediaQuery.paddingOf(context).top + ContrastSize.topBar;
    final frosted = n.metrics.pixels > widget.mediaHeight - bar;
    if (frosted != _frosted) setState(() => _frosted = frosted);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final c = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      extendBody: w.floatingBar != null,
      bottomNavigationBar: w.floatingBar,
      body: Builder(
        builder: (context) => Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  SizedBox(height: w.mediaHeight, child: w.media),
                  Padding(
                    padding: w.padding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: w.children,
                    ),
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: ContrastFrosted(
                enabled: _frosted,
                child: ColoredBox(
                  color: c.canvas.withValues(
                    alpha: _frosted ? ContrastOpacity.frosted : 0,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      ContrastTopBar.inset,
                      top,
                      ContrastTopBar.inset,
                      0,
                    ),
                    child: SizedBox(
                      height: ContrastSize.topBar,
                      child: Row(
                        children: [
                          ContrastIconButton(
                            icon: w.backIcon,
                            semanticLabel:
                                w.backLabel ??
                                MaterialLocalizations.of(
                                  context,
                                ).backButtonTooltip,
                            variant: ContrastIconButtonVariant.surface,
                            onImage: !_frosted,
                            onPressed:
                                w.onBack ??
                                () => Navigator.of(context).maybePop(),
                          ),
                          const Spacer(),
                          ...?w.actions?.call(context, !_frosted),
                        ],
                      ),
                    ),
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
