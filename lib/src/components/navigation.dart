// contrast-ignore-file: material-widget, material-nav, material-segmented — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundations/format.dart';
import '../foundations/frosted.dart';
import '../foundations/icons.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'selection.dart';

/// A row of tabs that switch between sibling views of the same content.
///
/// Use for: 2–6 peer views on one page (Overview / Reviews / Specs). Don't
/// use for: top-level app sections (use [ContrastBottomNav] or
/// [ContrastNavigationRail]) or a mode switch inside a card (use
/// [ContrastSegmentedControl]).
///
/// Anatomy: labels on the page background; a 32dp pill, drawn like a chosen
/// chip ([ContrastColors.surfaceSelected] with a 1.5dp ink outline), slides
/// behind the selected label (no underline, no track — a track would read as
/// a segmented control and clips awkwardly when tabs scroll). Labels keep
/// their weight either way. Needs a [TabController] (or a
/// [DefaultTabController] above).
///
/// Tokens: [ContrastRadius.control], [ContrastColors.surfaceSelected],
/// [ContrastStroke.selected], [ContrastTypography.labelLarge],
/// [ContrastSize.chip].
class ContrastTabBar extends StatelessWidget implements PreferredSizeWidget {
  /// Tabs reading [labels].
  const ContrastTabBar({
    super.key,
    required this.labels,
    this.controller,
    this.scrollable = true,
    this.onTap,
  });

  /// The tab labels (one or two words each).
  final List<String> labels;

  /// Optional controller (else the nearest [DefaultTabController]).
  final TabController? controller;

  /// Whether tabs scroll (true) or share the width equally (false).
  final bool scrollable;

  /// Called with the tapped index.
  final ValueChanged<int>? onTap;

  @override
  Size get preferredSize =>
      const Size.fromHeight(ContrastSize.controlMd + ContrastStroke.strong);

  @override
  Widget build(BuildContext context) => TabBar(
    controller: controller,
    // TabBar adds its 2dp indicator weight (the default) under the 48dp
    // tabs; [preferredSize] counts it so the bar fits a ContrastTopBar's
    // `bottom` slot exactly.
    isScrollable: scrollable,
    tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: ContrastSpace.md,
    ),
    // 8dp above and below leaves the 32dp pill (the bar's own 2dp is added
    // under the tabs, so the pill is centred on the 48dp row).
    indicatorPadding: const EdgeInsets.symmetric(
      vertical: (ContrastSize.controlMd - ContrastSize.chip) / 2,
    ),
    onTap: onTap,
    tabs: [
      for (final l in labels)
        Tab(
          height: ContrastSize.controlMd,
          child: Text(l, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
  );
}

/// The top app bar. Two forms:
///
/// * **Title** (the default constructor) — back on the start edge (mirrors
///   in RTL), the [title] on the start side, up to two actions on the end
///   edge.
/// * **Home** ([ContrastTopBar.home]) — menu on the start edge, the product
///   mark or name centred, search on the end edge.
///
/// Use for: the top of every page. Don't use for: in-content headings (use
/// [ContrastSectionHeader]). For a header that frosts when content scrolls
/// under it, use [ContrastSliverHeader].
///
/// Anatomy: a 64dp bar; back and actions are 40dp
/// [ContrastIconButtonVariant.surface] discs in 48dp targets, aligned so
/// the disc edge sits on the 16dp content edge; the title is title-large
/// emphasized, one line with an ellipsis. The bar runs under the status
/// bar in the canvas colour; an optional [bottom] (tabs) sits under it.
///
/// Tokens: [ContrastSize.topBar], [ContrastSize.iconButton],
/// [ContrastSize.minTouch], [ContrastTypography.titleLarge],
/// [ContrastColors.canvas].
class ContrastTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title form: back · title · up to two [actions].
  ///
  /// The back button appears when [onBack] is set, or automatically when
  /// the route can pop (it then pops). [leading] replaces it entirely.
  const ContrastTopBar({
    super.key,
    required String this.title,
    this.onBack,
    this.actions = const [],
    this.leading,
    this.bottom,
    this.centerTitle = false,
    this.background,
  }) : onSearch = null,
       onMenu = null,
       beside = null,
       mark = null;

  /// The home form: menu (and [beside]) · centred [mark] (or [title]) ·
  /// search.
  const ContrastTopBar.home({
    super.key,
    required VoidCallback this.onSearch,
    required VoidCallback this.onMenu,
    this.mark,
    this.title,
    this.beside,
    this.bottom,
    this.background,
  }) : onBack = null,
       actions = const [],
       leading = null,
       centerTitle = true;

  /// The page title (title form), or the product name when no [mark] is
  /// given (home form).
  final String? title;

  /// Called by the back button. Null pops the route when it can.
  final VoidCallback? onBack;

  /// Up to two trailing actions (prefer [ContrastIconButton] with
  /// [ContrastIconButtonVariant.surface]).
  final List<Widget> actions;

  /// Replaces the back button (e.g. a close button or a logo).
  final Widget? leading;

  /// An optional bottom widget (usually a [ContrastTabBar]).
  final PreferredSizeWidget? bottom;

  /// Centres the title. Start-aligned by default.
  final bool centerTitle;

  /// Home form: opens search.
  final VoidCallback? onSearch;

  /// Home form: opens the menu.
  final VoidCallback? onMenu;

  /// Home form: one more button next to the menu.
  final Widget? beside;

  /// Home form: the product mark, centred.
  final Widget? mark;

  /// Overrides the canvas background (e.g. transparent inside a
  /// [ContrastSliverHeader], which paints its own).
  final Color? background;

  @override
  Size get preferredSize => Size.fromHeight(
    ContrastSize.topBar + (bottom?.preferredSize.height ?? 0),
  );

  /// The horizontal inset that puts a 40dp disc's edge on the 16dp grid
  /// line while its 48dp target extends past it.
  static const double inset =
      ContrastSpace.lg - (ContrastSize.minTouch - ContrastSize.iconButton) / 2;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isHome = onSearch != null;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final Widget? lead = isHome
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ContrastIconButton(
                icon: ContrastIcons.menu,
                semanticLabel: 'Menu',
                variant: ContrastIconButtonVariant.surface,
                onPressed: onMenu,
              ),
              ?beside,
            ],
          )
        : leading ??
              (onBack != null || canPop
                  ? ContrastIconButton(
                      icon: ContrastIcons.back,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      variant: ContrastIconButtonVariant.surface,
                      onPressed:
                          onBack ?? () => Navigator.of(context).maybePop(),
                    )
                  : null);
    final titleVisible =
        context
            .dependOnInheritedWidgetOfExactType<_TitleVisibility>()
            ?.visible ??
        true;
    final Widget? middle = isHome && mark != null
        ? Semantics(label: title, child: mark)
        : title == null
        ? null
        : AnimatedOpacity(
            opacity: titleVisible ? 1 : 0,
            duration: ContrastMotion.of(context, ContrastMotion.normal),
            child: Semantics(
              header: true,
              child: Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.titleLarge.emphasized.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ),
          );
    final Widget? trail = isHome
        ? ContrastIconButton(
            icon: ContrastIcons.search,
            semanticLabel: 'Search',
            variant: ContrastIconButtonVariant.surface,
            onPressed: onSearch,
          )
        : actions.isEmpty
        ? null
        : Row(mainAxisSize: MainAxisSize.min, children: actions);
    final bar = SizedBox(
      height: ContrastSize.topBar,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: lead == null ? ContrastSpace.lg : inset,
          end: trail == null ? ContrastSpace.lg : inset,
        ),
        child: NavigationToolbar(
          centerMiddle: isHome || centerTitle,
          middleSpacing: ContrastSpace.sm,
          leading: lead,
          middle: middle,
          trailing: trail,
        ),
      ),
    );
    return Material(
      color: background ?? c.canvas,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [bar, if (bottom != null) bottom!],
        ),
      ),
    );
  }
}

/// A pinned header for a [CustomScrollView] that is solid at rest and turns
/// frosted — the canvas at 85% over a blur — once content scrolls under it. With [revealTitle], the title appears
/// only then (use it when the page starts with its own large heading).
///
/// Use for: long scrolling pages whose header should stay reachable. Don't
/// use for: short pages (use [ContrastTopBar] in a `Scaffold`).
///
/// Put it first in `slivers`; it includes the status bar inset.
///
/// Tokens: [ContrastSize.topBar], [ContrastColors.canvas],
/// [ContrastOpacity.frosted], [ContrastMotion.normal].
class ContrastSliverHeader extends StatelessWidget {
  /// A frosting header with a title-form [ContrastTopBar].
  const ContrastSliverHeader({
    super.key,
    required String this.title,
    this.onBack,
    this.actions = const [],
    this.revealTitle = false,
  }) : bar = null;

  /// A frosting header around any 64dp [bar] (e.g. [ContrastTopBar.home]).
  const ContrastSliverHeader.custom({super.key, required Widget this.bar})
    : title = null,
      onBack = null,
      actions = const [],
      revealTitle = false;

  /// The title.
  final String? title;

  /// Called by the back button.
  final VoidCallback? onBack;

  /// Up to two trailing actions.
  final List<Widget> actions;

  /// Hides the title at rest and fades it in once content scrolls under.
  final bool revealTitle;

  /// A custom bar.
  final Widget? bar;

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: _FrostedHeader(
      top: MediaQuery.paddingOf(context).top,
      builder: (context, scrolled) =>
          bar ??
          _TitleVisibility(
            visible: !revealTitle || scrolled,
            child: ContrastTopBar(
              title: title!,
              onBack: onBack,
              actions: actions,
              background: Colors.transparent,
            ),
          ),
    ),
  );
}

/// Carries the title visibility to the bar's title text.
class _TitleVisibility extends InheritedWidget {
  const _TitleVisibility({required this.visible, required super.child});

  final bool visible;

  @override
  bool updateShouldNotify(_TitleVisibility old) => old.visible != visible;
}

class _FrostedHeader extends SliverPersistentHeaderDelegate {
  _FrostedHeader({required this.top, required this.builder});

  final double top;
  final Widget Function(BuildContext context, bool scrolled) builder;

  @override
  double get minExtent => ContrastSize.topBar + top;

  @override
  double get maxExtent => ContrastSize.topBar + top;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final c = context.colors;
    final scrolled = overlaps || shrink > 0;
    final content = MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: builder(context, scrolled),
      ),
    );
    return ContrastFrosted(
      enabled: scrolled,
      child: AnimatedContainer(
        duration: ContrastMotion.of(context, ContrastMotion.normal),
        color: scrolled
            ? c.canvas.withValues(alpha: ContrastOpacity.frosted)
            : c.canvas,
        child: content,
      ),
    );
  }

  @override
  bool shouldRebuild(_FrostedHeader old) =>
      old.top != top || old.builder != builder;
}

/// A destination in [ContrastBottomNav] or [ContrastNavigationRail].
@immutable
class ContrastDestination {
  /// A destination with an [icon] and a [label].
  const ContrastDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badgeCount,
  });

  /// The glyph (outlined).
  final ContrastIconData icon;

  /// The selected glyph; defaults to [icon] (the pill carries the state).
  final ContrastIconData? selectedIcon;

  /// The visible label (one word).
  final String label;

  /// An optional badge count (0 hides it).
  final int? badgeCount;
}

/// A destination's glyph with its count. The count carries a ring in the
/// colour behind it, so it reads on the bar and on the current pill alike.
Widget _destIcon(
  BuildContext context,
  ContrastIconData icon,
  int? count, {
  Color? color,
  required Color fill,
  required Color onFill,
  required Color ring,
}) {
  final glyph = ContrastIcon(icon, color: color);
  if (count == null || count <= 0) return glyph;
  const edge = ContrastStroke.strong;
  return Badge(
    backgroundColor: ring,
    largeSize: ContrastSize.badge + edge * 2,
    padding: const EdgeInsets.all(edge),
    label: Container(
      constraints: const BoxConstraints(
        minWidth: ContrastSize.badge,
        minHeight: ContrastSize.badge,
      ),
      padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.xs),
      decoration: ShapeDecoration(color: fill, shape: ContrastShape.pill),
      child: Text(
        ContrastFormat.badgeCount(count, max: 9),
        textAlign: TextAlign.center,
        style: context.type.labelSmall.emphasized.tabular.copyWith(
          color: onFill,
        ),
      ),
    ),
    child: glyph,
  );
}

/// The style of a [ContrastBottomNav].
enum ContrastNavStyle {
  /// The default: a pill-shaped surface island floating above the content,
  /// inset from the screen edges and the bottom safe area, with the
  /// floating shadow. Use with `Scaffold(extendBody: true)` so content
  /// scrolls under it.
  island,

  /// A full-width ink bar docked to the bottom edge, every label shown.
  /// For dense, tool-like apps, or screens whose content must never run
  /// under the navigation (full-bleed maps, editors with bottom toolbars).
  docked,
}

/// The bottom navigation for 3–5 top-level sections on phones.
///
/// Use for: switching between top-level app sections. Don't use for: steps
/// in a flow, filters or actions. Switch to [ContrastNavigationRail] at
/// [ContrastSize.railBreakpoint] and wider.
///
/// [ContrastNavStyle.island] (default): a 72dp frosted ink pill that floats
/// above the bottom safe area and hugs its tabs, centred. The current tab is
/// a white pill with its icon over a bold label; it slides to the next tab
/// (instant under reduce motion). The other tabs show their icon only, and
/// always say their name to screen readers and on long press. Put it in
/// `Scaffold(bottomNavigationBar:)` with `extendBody: true`: the scaffold
/// then adds the island's height to the body's bottom padding, so lists
/// scroll under it and their last item still clears it.
/// [ContrastNavStyle.docked]: an 80dp ink bar with the same white pill and
/// every label shown.
///
/// States: resting, current, focused (ring), pressed, badge (a ringed count,
/// "9+" above 9, read after the label). Every destination is at least
/// 48 × 48dp. The label scales with the text size as far as the pill allows.
///
/// Tokens: [ContrastSize.navIsland], [ContrastSize.navIslandInset],
/// [ContrastSize.navIslandTab], [ContrastSize.bottomNav],
/// [ContrastColors.surfaceInverse], [ContrastColors.onSurfaceInverse],
/// [ContrastOpacity.frosted], [ContrastTypography.labelMedium],
/// [ContrastMotion.slow].
class ContrastBottomNav extends StatelessWidget {
  /// Navigation over [destinations] with [selectedIndex] active.
  const ContrastBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.style = ContrastNavStyle.island,
  });

  /// The sections (3–5).
  final List<ContrastDestination> destinations;

  /// The active section.
  final int selectedIndex;

  /// Called with the tapped index.
  final ValueChanged<int> onSelected;

  /// The shape: the floating island (default) or the docked bar.
  final ContrastNavStyle style;

  /// How much space the island takes at the bottom of the screen, safe area
  /// included. `Scaffold(extendBody: true)` reports it for you; use this
  /// only for content outside a scaffold body (a floating button, a sheet
  /// over a map).
  static double islandExtent(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ContrastSize.navIsland +
        (bottom > 0 ? bottom : ContrastSpace.lg) +
        ContrastSpace.sm;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = c.surfaceInverse;
    final paper = c.onSurfaceInverse;
    if (style == ContrastNavStyle.docked) {
      return NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: _destIcon(
                context,
                d.icon,
                d.badgeCount,
                fill: paper,
                onFill: ink,
                ring: ink,
              ),
              selectedIcon: _destIcon(
                context,
                d.selectedIcon ?? d.icon,
                d.badgeCount,
                fill: ink,
                onFill: paper,
                ring: paper,
              ),
              label: d.label,
              tooltip: '',
            ),
        ],
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ContrastSpace.lg,
        ContrastSpace.sm,
        ContrastSpace.lg,
        bottom > 0 ? bottom : ContrastSpace.lg,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Center(
          heightFactor: 1,
          child: SizedBox(
            key: const ValueKey('nav-island'),
            width: math.min(
              box.maxWidth,
              ContrastSize.navIslandTab *
                      (destinations.length + ContrastSize.navIslandGrow) +
                  ContrastSize.navIslandInset * 2,
            ),
            child: ContrastFrosted(
              borderRadius: ContrastRadius.controlAll,
              child: Material(
                // No shadow under a see-through pill: it would darken the
                // glass; the frost itself lifts the island off the page.
                color: ink.withValues(alpha: ContrastOpacity.frosted),
                shape: ContrastShape.pill,
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  height: ContrastSize.navIsland,
                  child: Padding(
                    padding: const EdgeInsets.all(ContrastSize.navIslandInset),
                    child: _IslandTabs(
                      destinations: destinations,
                      selectedIndex: selectedIndex,
                      onSelected: onSelected,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The island's tabs and the one pill that slides between them. The current
/// tab is wider than the others; as the pill travels, the widths follow it,
/// so the shares always fill the island.
class _IslandTabs extends StatefulWidget {
  const _IslandTabs({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<ContrastDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<_IslandTabs> createState() => _IslandTabsState();
}

class _IslandTabsState extends State<_IslandTabs>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    value: 1,
  );
  late double _from = _index.toDouble();
  late double _to = _from;

  int get _index =>
      widget.selectedIndex.clamp(0, widget.destinations.length - 1);

  /// Where the pill is now, in tabs.
  double get _position =>
      lerpDouble(_from, _to, ContrastMotion.standard.transform(_motion.value))!;

  @override
  void didUpdateWidget(_IslandTabs old) {
    super.didUpdateWidget(old);
    if (_index.toDouble() == _to) return;
    _from = _position.clamp(0, widget.destinations.length - 1).toDouble();
    _to = _index.toDouble();
    final duration = ContrastMotion.of(context, ContrastMotion.slow);
    if (duration == Duration.zero) {
      _motion.value = 1;
    } else {
      _motion
        ..duration = duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.destinations.length;
    const grow = ContrastSize.navIslandGrow;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _motion,
        builder: (context, _) {
          final p = _position.clamp(0, n - 1).toDouble();
          // How current each tab is, 0 to 1; they always sum to 1.
          final on = [
            for (var i = 0; i < n; i++)
              (1 - (p - i).abs()).clamp(0.0, 1.0).toDouble(),
          ];
          final unit = box.maxWidth / (n + grow);
          final widths = [for (final v in on) unit * (1 + grow * v)];
          final starts = <double>[];
          var x = 0.0;
          for (final w in widths) {
            starts.add(x);
            x += w;
          }
          final a = p.floor().clamp(0, n - 1);
          final b = (a + 1).clamp(0, n - 1);
          final f = p - a;
          return Stack(
            children: [
              PositionedDirectional(
                start: starts[a] + f * widths[a],
                width: lerpDouble(widths[a], widths[b], f),
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: context.colors.onSurfaceInverse,
                    shape: ContrastShape.pill,
                  ),
                ),
              ),
              for (var i = 0; i < n; i++)
                PositionedDirectional(
                  start: starts[i],
                  width: widths[i],
                  top: 0,
                  bottom: 0,
                  child: _IslandTab(
                    key: ValueKey('nav-tab-$i'),
                    destination: widget.destinations[i],
                    selected: i == _index,
                    on: on[i],
                    onTap: () {
                      if (i != _index) HapticFeedback.selectionClick();
                      widget.onSelected(i);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _IslandTab extends StatelessWidget {
  const _IslandTab({
    super.key,
    required this.destination,
    required this.selected,
    required this.on,
    required this.onTap,
  });

  final ContrastDestination destination;
  final bool selected;
  final double on;
  final VoidCallback onTap;

  static const double _gap = ContrastSpace.xxs;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = destination;
    final ink = c.surfaceInverse;
    final paper = c.onSurfaceInverse;
    final style = context.type.labelMedium.emphasized.copyWith(color: ink);
    // The label's box: its line at the user's text size, up to what fits
    // under the icon in the pill; a larger label scales down to fit.
    final line = style.fontSize! * style.height!;
    const room =
        ContrastSize.navIsland -
        ContrastSize.navIslandInset * 2 -
        ContrastSize.iconMd -
        _gap -
        ContrastSpace.sm;
    final labelHeight = MediaQuery.textScalerOf(
      context,
    ).scale(line).clamp(line, math.max(line, room)).toDouble();
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _destIcon(
              context,
              selected ? (d.selectedIcon ?? d.icon) : d.icon,
              d.badgeCount,
              color: Color.lerp(paper, ink, on),
              fill: selected ? ink : paper,
              onFill: selected ? paper : ink,
              ring: selected ? paper : ink,
            ),
            if (on > 0)
              ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: on,
                  child: Opacity(
                    opacity: on,
                    child: Padding(
                      padding: const EdgeInsets.only(top: _gap),
                      child: SizedBox(
                        height: labelHeight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            d.label,
                            maxLines: 1,
                            softWrap: false,
                            style: style,
                          ),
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
    final tab = ContrastTappable(
      onTap: onTap,
      selected: selected,
      semanticLabel: d.badgeCount == null || d.badgeCount == 0
          ? d.label
          : '${d.label}, ${ContrastFormat.badgeCount(d.badgeCount!)}',
      focusShape: ContrastShape.pill,
      child: ExcludeSemantics(child: content),
    );
    // Icon-only tabs name themselves on long press too.
    return selected
        ? tab
        : Tooltip(message: d.label, excludeFromSemantics: true, child: tab);
  }
}

/// The side navigation rail for top-level sections on tablets and desktop.
///
/// Use for: the same destinations as [ContrastBottomNav] at wide sizes.
/// Don't use for: deep hierarchies (use a list page or a drawer).
///
/// Anatomy: the selected destination sits on a solid pill indicator.
///
/// Tokens: [ContrastSize.rail], [ContrastColors.selected],
/// [ContrastRadius.control], [ContrastColors.borderSubtle].
class ContrastNavigationRail extends StatelessWidget {
  /// A rail over [destinations].
  const ContrastNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.leading,
  });

  /// The destinations.
  final List<ContrastDestination> destinations;

  /// The selected index.
  final int selectedIndex;

  /// Called with the tapped index.
  final ValueChanged<int> onSelected;

  /// An optional widget above the destinations (logo, primary action).
  final Widget? leading;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: BorderDirectional(
        end: BorderSide(color: context.colors.borderSubtle),
      ),
    ),
    child: NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      leading: leading,
      destinations: [
        for (final d in destinations)
          NavigationRailDestination(
            icon: _destIcon(
              context,
              d.icon,
              d.badgeCount,
              fill: context.colors.selected,
              onFill: context.colors.onSelected,
              ring: context.colors.canvas,
            ),
            selectedIcon: _destIcon(
              context,
              d.selectedIcon ?? d.icon,
              d.badgeCount,
              fill: context.colors.onSelected,
              onFill: context.colors.selected,
              ring: context.colors.selected,
            ),
            label: Text(d.label),
          ),
      ],
    ),
  );
}

/// An item in a [ContrastMenu].
@immutable
class ContrastMenuItem {
  /// A menu item reading [label].
  const ContrastMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.destructive = false,
  });

  /// The visible label (a verb).
  final String label;

  /// Called when chosen. Null disables the item.
  final VoidCallback? onSelected;

  /// Optional leading icon.
  final ContrastIconData? icon;

  /// Marks a destructive item: delete icon and bold label. Put it last,
  /// after a divider, and confirm it.
  final bool destructive;
}

/// An overflow menu of secondary actions behind a "More" icon button.
///
/// Use for: secondary actions that do not fit the top bar or a card (Edit,
/// Share, Report, Delete). Don't use for: primary actions, navigation, or
/// form choices (use [ContrastRadioGroup]).
///
/// Anatomy: a rounded-rectangle surface ([ContrastRadius.menu]); items are
/// pills inset 4dp from its edge, so the press and focus highlight is a
/// pill.
///
/// Tokens: [ContrastColors.surface], [ContrastRadius.menu],
/// [ContrastRadius.control], [ContrastElevation.floating],
/// [ContrastSize.minTouch] rows.
class ContrastMenu extends StatelessWidget {
  /// A menu of [items] opened by a "More options" icon button.
  const ContrastMenu({
    super.key,
    required this.items,
    this.icon = ContrastIcons.more,
    this.semanticLabel = 'More options',
    this.variant = ContrastIconButtonVariant.standard,
  });

  /// The items, destructive last.
  final List<ContrastMenuItem> items;

  /// The trigger glyph.
  final ContrastIconData icon;

  /// The trigger's accessible name.
  final String semanticLabel;

  /// The trigger's style ([ContrastIconButtonVariant.surface] in a top bar).
  final ContrastIconButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return MenuAnchor(
      menuChildren: [
        for (final i in items) ...[
          if (i.destructive && items.first != i)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: ContrastSpace.xs),
              child: Divider(),
            ),
          MenuItemButton(
            onPressed: i.onSelected,
            leadingIcon: i.icon == null && !i.destructive
                ? null
                : ContrastIcon(
                    i.icon ?? ContrastIcons.delete,
                    size: ContrastSize.iconSm,
                  ),
            child: Text(
              i.label,
              style: i.destructive
                  ? t.bodyLarge.copyWith(fontWeight: ContrastWeight.bold)
                  : null,
            ),
          ),
        ],
      ],
      builder: (context, controller, _) => ContrastIconButton(
        icon: icon,
        semanticLabel: semanticLabel,
        variant: variant,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

/// Previous / next paging with a "Page x of y" readout.
///
/// Use for: paged results where position matters (tables, search results
/// on large screens). Don't use for: feeds on phones (use infinite scroll
/// with a "Load more" button).
///
/// Anatomy: circular previous / next buttons around the readout in a muted
/// pill. States: first page (previous disabled), last page (next disabled).
///
/// Tokens: [ContrastSize.minTouch], [ContrastRadius.control],
/// [ContrastTypography.bodyMedium] (tabular figures).
class ContrastPagination extends StatelessWidget {
  /// Paging for [page] (1-based) of [pageCount].
  const ContrastPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
  });

  /// The current page, starting at 1.
  final int page;

  /// The number of pages.
  final int pageCount;

  /// Called with the new page.
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final readout =
        'Page ${ContrastFormat.number(page)} of ${ContrastFormat.number(pageCount)}';
    return Semantics(
      container: true,
      label: 'Pagination',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ContrastIconButton(
            icon: ContrastIcons.chevronBack,
            semanticLabel: 'Previous page',
            variant: ContrastIconButtonVariant.outlined,
            onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
          ),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.sm),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: ContrastSize.iconButton,
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: ContrastSpace.lg,
                  vertical: ContrastSpace.xs,
                ),
                decoration: ShapeDecoration(
                  color: context.colors.surfaceMuted,
                  shape: ContrastShape.pill,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    readout,
                    textAlign: TextAlign.center,
                    style: context.type.bodyMedium.tabular,
                  ),
                ),
              ),
            ),
          ),
          ContrastIconButton(
            icon: ContrastIcons.chevronForward,
            semanticLabel: 'Next page',
            variant: ContrastIconButtonVariant.outlined,
            onPressed: page < pageCount ? () => onPageChanged(page + 1) : null,
          ),
        ],
      ),
    );
  }
}

/// Progress through a multi-step flow: "Step x of y · Name" over a row of
/// segments.
///
/// Use for: linear flows of 3–6 steps (checkout, onboarding, sign-up).
/// Don't use for: loading progress (use [ContrastProgressBar]) or
/// navigation between sections (use [ContrastTabBar]).
///
/// Anatomy: one 4dp segment per step — done and current are solid
/// [ContrastColors.selected], upcoming are [ContrastColors.borderSubtle];
/// the current step's name is written out, so position is never conveyed
/// by fill alone.
///
/// Tokens: [ContrastSize.progressTrack], [ContrastRadius.sm],
/// [ContrastColors.selected], [ContrastTypography.labelMedium].
class ContrastStepIndicator extends StatelessWidget {
  /// An indicator for [current] (0-based) of [steps].
  const ContrastStepIndicator({
    super.key,
    required this.steps,
    required this.current,
  });

  /// The step names.
  final List<String> steps;

  /// The current step index (0-based).
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = 'Step ${current + 1} of ${steps.length} · ${steps[current]}';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            style: context.type.labelMedium.copyWith(color: c.textSecondary),
          ),
          ContrastSpace.gapSm,
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) ContrastSpace.gapXs,
                Expanded(
                  child: AnimatedContainer(
                    duration: ContrastMotion.of(context, ContrastMotion.normal),
                    height: ContrastSize.progressTrack,
                    decoration: BoxDecoration(
                      color: i <= current ? c.selected : c.borderSubtle,
                      borderRadius: ContrastRadius.smAll,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// How [ContrastActionBar] shows its action.
enum ContrastActionBarStyle {
  /// A round white button with a forward arrow; the label is its name.
  arrow,

  /// A white pill with the label on it.
  label,

  /// The whole bar is the button: one centred label, no price.
  full,
}

/// A floating ink pill with a price and the one action of a detail page.
///
/// Use for: buying or booking from a product or detail page, and the last
/// step of a checkout ([ContrastActionBarStyle.full]). Don't use for: pages
/// with a navigation island (one floating bar per screen) or a form with a
/// second action (use [ContrastActionFooter]).
///
/// Anatomy: a 64dp frosted pill, 16dp from the edges and above the safe
/// area: the [price] bold with its [unit] and a struck [original], then the
/// action. The whole bar takes the tap, not only the button at its end. With
/// a [quantity], a stepper takes the action's place and only the stepper
/// responds. States: enabled, disabled (null [onAction]), [loading],
/// [quiet] (outlined, for undoing what the bar did), focused, pressed. The
/// price shrinks rather than overflows at large text sizes.
///
/// Put it in `Scaffold(bottomNavigationBar:)` with `extendBody: true`, or
/// use [ContrastListPage] and [ContrastDetailPage], which place it.
///
/// Tokens: [ContrastSize.actionBar], [ContrastSize.barPill],
/// [ContrastColors.surfaceInverse], [ContrastColors.onSurfaceInverse],
/// [ContrastOpacity.frosted], [ContrastTypography.titleLarge].
class ContrastActionBar extends StatelessWidget {
  /// A bar that runs [onAction].
  const ContrastActionBar({
    super.key,
    required this.actionLabel,
    required this.onAction,
    this.price,
    this.unit,
    this.original,
    this.style = ContrastActionBarStyle.arrow,
    this.loading = false,
    this.quiet = false,
    this.quantity,
    this.onQuantity,
    this.maxQuantity = 9,
  });

  /// The action, as a verb: shown on a pill or the full bar, and always read
  /// by screen readers.
  final String actionLabel;

  /// Runs the action. Null disables it.
  final VoidCallback? onAction;

  /// The price, already formatted.
  final String? price;

  /// What the price is for ("/ night").
  final String? unit;

  /// The struck price before a discount.
  final String? original;

  /// How the action is shown.
  final ContrastActionBarStyle style;

  /// Shows a spinner and ignores taps.
  final bool loading;

  /// The outlined form, for undoing what the bar did (Remove).
  final bool quiet;

  /// How many are in the basket; shows a stepper instead of the action.
  final int? quantity;

  /// Called with the new quantity; 0 removes it.
  final ValueChanged<int>? onQuantity;

  /// The most the stepper allows.
  final int maxQuantity;

  /// How much the bar covers at the bottom of the page, safe area included.
  static double extent(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ContrastSize.actionBar +
        (bottom > 0 ? bottom : ContrastSpace.lg) +
        ContrastSpace.lg;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final ink = c.surfaceInverse;
    final paper = c.onSurfaceInverse;
    final full = style == ContrastActionBarStyle.full;
    final counting = quantity != null;
    final action = onAction;
    final enabled = action != null && !loading;
    final tap = enabled && !counting
        ? () {
            HapticFeedback.lightImpact();
            action();
          }
        : null;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final name = loading ? '$actionLabel, loading' : actionLabel;
    final spoken = [
      ?price,
      ?unit,
      if (original != null) 'was $original',
    ].join(' ');

    // Disabled marks are drawn from the bar's text colour, so they show on
    // ink in both themes.
    final quietInk = paper.withValues(alpha: ContrastOpacity.secondary);
    final actionFill = quiet
        ? Colors.transparent
        : action == null
        ? paper.withValues(alpha: ContrastOpacity.dragged)
        : paper;
    final actionInk = quiet
        ? paper
        : action == null
        ? quietInk
        : ink;
    Widget busy(Color color) => SizedBox.square(
      dimension: ContrastSize.iconSm,
      child: CircularProgressIndicator(
        strokeWidth: ContrastStroke.strong,
        color: color,
      ),
    );

    final Widget end;
    if (counting) {
      end = Container(
        padding: const EdgeInsets.all(ContrastSpace.xs),
        decoration: ShapeDecoration(
          color: c.surface,
          shape: ContrastShape.pill,
        ),
        child: ContrastQuantityStepper(
          value: quantity!,
          max: maxQuantity,
          semanticLabel: actionLabel,
          onChanged: loading ? null : onQuantity,
        ),
      );
    } else {
      final arrow = style == ContrastActionBarStyle.arrow;
      end = Container(
        width: arrow ? ContrastSize.controlLg : ContrastSize.barPill,
        height: ContrastSize.controlLg,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.sm),
        decoration: ShapeDecoration(
          color: actionFill,
          shape: StadiumBorder(
            side: quiet ? BorderSide(color: paper) : BorderSide.none,
          ),
        ),
        child: loading
            ? busy(actionInk)
            : arrow
            ? ContrastIcon(ContrastIcons.forward, color: actionInk)
            : Text(
                actionLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.titleMedium.copyWith(
                  color: actionInk,
                  fontWeight: ContrastWeight.bold,
                ),
              ),
      );
    }

    final small = t.labelMedium.emphasized.copyWith(color: paper);
    final Widget content = full
        ? Center(
            child: loading
                ? busy(paper)
                : Text(
                    actionLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelLarge.emphasized.copyWith(
                      color: action == null ? quietInk : paper,
                    ),
                  ),
          )
        : Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      if (price != null)
                        Text(
                          price!,
                          style: t.titleLarge.tabular.copyWith(color: paper),
                        ),
                      if (unit != null) Text(' $unit', style: small),
                      if (original != null) ...[
                        ContrastSpace.gapSm,
                        Text(
                          original!,
                          style: t.labelLarge.emphasized.tabular.copyWith(
                            color: paper,
                            decoration: TextDecoration.lineThrough,
                            decorationColor: paper,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              ContrastSpace.gapSm,
              end,
            ],
          );

    final bar = ContrastFocusHost(
      builder: (context, node) => ContrastFrosted(
        borderRadius: ContrastRadius.controlAll,
        child: Material(
          color: ink.withValues(alpha: ContrastOpacity.frosted),
          shape: ContrastShape.pill,
          // The whole bar is the button, not only its white end. With a
          // stepper there is no single action.
          // contrast-ignore: raw-gesture — Semantics(button:) is below.
          child: InkWell(
            focusNode: counting ? null : node,
            canRequestFocus: !counting,
            customBorder: ContrastShape.pill,
            overlayColor: ContrastTheme.stateLayer(paper),
            onTap: tap,
            child: SizedBox(
              height: ContrastSize.actionBar,
              child: Padding(
                padding: full
                    ? const EdgeInsets.symmetric(horizontal: ContrastSpace.xl)
                    : const EdgeInsetsDirectional.fromSTEB(
                        ContrastSpace.xl,
                        ContrastSpace.xs,
                        ContrastSpace.xs,
                        ContrastSpace.xs,
                      ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ContrastSpace.lg,
        0,
        ContrastSpace.lg,
        bottom > 0 ? bottom : ContrastSpace.lg,
      ),
      child: counting
          ? Semantics(container: true, explicitChildNodes: true, child: bar)
          : Semantics(
              container: true,
              button: true,
              enabled: enabled,
              label: [name, if (spoken.isNotEmpty) spoken].join(', '),
              onTap: tap,
              excludeSemantics: true,
              child: bar,
            ),
    );
  }
}
