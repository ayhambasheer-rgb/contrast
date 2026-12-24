// contrast-ignore-file: material-widget, material-nav, material-segmented — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';

/// A row of tabs that switch between sibling views of the same content.
///
/// Use for: 2–6 peer views on one page (Overview / Reviews / Specs). Don't
/// use for: top-level app sections (use [ContrastBottomNav] or
/// [ContrastNavigationRail]) or a mode switch inside a card (use
/// [ContrastSegmentedControl]).
///
/// Anatomy: labels on the page background; a solid [ContrastColors.selected]
/// pill slides behind the selected label (no underline, no track — a track
/// would read as a segmented control and clips awkwardly when tabs
/// scroll). States: unselected ([ContrastColors.textSecondary], medium
/// weight), selected ([ContrastColors.onSelected] on the pill, bold),
/// focused, pressed (pill-shaped ink). Needs a [TabController] (or a
/// [DefaultTabController] above).
///
/// Tokens: [ContrastRadius.control], [ContrastColors.selected],
/// [ContrastTypography.labelLarge], [ContrastSize.controlMd].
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
    indicatorPadding: const EdgeInsets.symmetric(vertical: ContrastSpace.xs),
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
/// * **Home** ([ContrastTopBar.home]) — search on the start edge, the
///   product mark or name centred, menu on the end edge.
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
       mark = null;

  /// The home form: search · centred [mark] (or [title]) · menu.
  const ContrastTopBar.home({
    super.key,
    required VoidCallback this.onSearch,
    required VoidCallback this.onMenu,
    this.mark,
    this.title,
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
        ? ContrastIconButton(
            icon: ContrastIcons.search,
            semanticLabel: 'Search',
            variant: ContrastIconButtonVariant.surface,
            onPressed: onSearch,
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
            icon: ContrastIcons.menu,
            semanticLabel: 'Menu',
            variant: ContrastIconButtonVariant.surface,
            onPressed: onMenu,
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
/// frosted — the canvas at 90% over a blur, with a hairline under it —
/// once content scrolls under it. With [revealTitle], the title appears
/// only then (use it when the page starts with its own large heading).
///
/// Use for: long scrolling pages whose header should stay reachable. Don't
/// use for: short pages (use [ContrastTopBar] in a `Scaffold`).
///
/// Put it first in `slivers`; it includes the status bar inset.
///
/// Tokens: [ContrastSize.topBar], [ContrastColors.canvas],
/// [ContrastColors.borderSubtle], [ContrastMotion.normal].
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
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    return ClipRect(
      child: BackdropFilter(
        enabled: scrolled,
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: AnimatedContainer(
          duration: duration,
          color: scrolled ? c.canvas.withValues(alpha: 0.9) : c.canvas,
          // The hairline is painted over the bar, so it takes no height.
          foregroundDecoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: scrolled ? c.borderSubtle : c.borderSubtle.withAlpha(0),
              ),
            ),
          ),
          child: content,
        ),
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

Widget _destIcon(ContrastIconData icon, int? count, [Color? color]) {
  final glyph = ContrastIcon(icon, color: color);
  return count == null || count == 0
      ? glyph
      : Badge(label: Text(ContrastFormat.badgeCount(count)), child: glyph);
}

/// The style of a [ContrastBottomNav].
enum ContrastNavStyle {
  /// The default: a pill-shaped surface island floating above the content,
  /// inset from the screen edges and the bottom safe area, with the
  /// floating shadow. Use with `Scaffold(extendBody: true)` so content
  /// scrolls under it.
  island,

  /// A full-width bar docked to the bottom edge with a hairline on top.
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
/// [ContrastNavStyle.island] (default): a 64dp pill of
/// [ContrastColors.surface] floating 16dp from the screen edges and above
/// the bottom safe area, with the floating shadow (light) or outline
/// (dark) — the one place a shadow is allowed. Put it in
/// `Scaffold(bottomNavigationBar:)` with `extendBody: true`: the scaffold
/// then adds the island's height to the body's bottom padding, so lists
/// scroll under it and their last item still clears it.
/// [ContrastNavStyle.docked]: a 72dp bar with a hairline on top.
///
/// States: unselected (secondary label), selected (white icon on a solid
/// black pill, bold label), focused (ring), pressed, badge. Every
/// destination is at least 48 × 48dp. Labels scale with text size up to
/// 1.5× and stay on one line.
///
/// Tokens: [ContrastSize.navIsland], [ContrastSize.bottomNav],
/// [ContrastColors.selected], [ContrastRadius.control],
/// [ContrastElevation.floatingShadow], [ContrastTypography.labelMedium].
class ContrastBottomNav extends StatelessWidget {
  /// A bottom navigation over [destinations].
  const ContrastBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.style = ContrastNavStyle.island,
  });

  /// The 3–5 destinations.
  final List<ContrastDestination> destinations;

  /// The selected index.
  final int selectedIndex;

  /// Called with the tapped index.
  final ValueChanged<int> onSelected;

  /// Island (default) or docked.
  final ContrastNavStyle style;

  /// The space the island takes above the bottom edge in [context]: its
  /// height, its 16dp lift and the bottom safe area. Use it as bottom
  /// padding for content that is not scrolled by a [Scaffold] body.
  static double islandExtent(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ContrastSize.navIsland +
        (bottom > 0 ? bottom : ContrastSpace.lg) +
        ContrastSpace.sm;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (style == ContrastNavStyle.docked) {
      return DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.borderSubtle)),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelected,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: _destIcon(d.icon, d.badgeCount),
                selectedIcon: _destIcon(d.selectedIcon ?? d.icon, d.badgeCount),
                label: d.label,
                tooltip: '',
              ),
          ],
        ),
      );
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        ContrastSpace.lg,
        ContrastSpace.sm,
        ContrastSpace.lg,
        bottom > 0 ? bottom : ContrastSpace.lg,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.surface,
          shape: StadiumBorder(side: ContrastElevation.floatingBorder(c)),
          shadows: ContrastElevation.floatingShadow(c),
        ),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: ContrastSize.navIsland,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ContrastSpace.xs,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Expanded(
                        child: _IslandItem(
                          destination: destinations[i],
                          selected: i == selectedIndex,
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IslandItem extends StatelessWidget {
  const _IslandItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final ContrastDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final d = destination;
    final duration = ContrastMotion.of(context, ContrastMotion.normal);
    return ContrastTappable(
      onTap: onTap,
      selected: selected,
      semanticLabel: d.badgeCount == null || d.badgeCount == 0
          ? d.label
          : '${d.label}, ${ContrastFormat.badgeCount(d.badgeCount!)}',
      focusShape: ContrastShape.pill,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: ContrastSize.navIsland,
          minWidth: ContrastSize.minTouch,
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: duration,
                curve: ContrastMotion.standard,
                width: ContrastSize.controlLg,
                height: ContrastSize.iconLg,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: selected ? c.selected : c.selected.withAlpha(0),
                  shape: ContrastShape.pill,
                ),
                child: _destIcon(
                  selected ? (d.selectedIcon ?? d.icon) : d.icon,
                  d.badgeCount,
                  selected ? c.onSelected : c.textSecondary,
                ),
              ),
              const SizedBox(height: ContrastSpace.xxs),
              Text(
                d.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: t.labelMedium.copyWith(
                  color: selected ? c.textPrimary : c.textSecondary,
                  fontWeight: selected
                      ? ContrastWeight.bold
                      : ContrastWeight.medium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
            icon: _destIcon(d.icon, d.badgeCount),
            selectedIcon: _destIcon(d.selectedIcon ?? d.icon, d.badgeCount),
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

/// Progress through a multi-step flow: pill segments plus
/// "Step x of y · Name".
///
/// Use for: linear flows of 3–6 steps (checkout, onboarding, sign-up).
/// Don't use for: loading progress (use [ContrastProgressBar]) or
/// navigation between sections (use [ContrastTabBar]).
///
/// Anatomy: one pill segment per step — done and current are solid
/// [ContrastColors.selected], upcoming are [ContrastColors.borderSubtle];
/// the current step's name is written out, so position is never conveyed
/// by fill alone.
///
/// Tokens: [ContrastStroke.bar], [ContrastRadius.control],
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
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) ContrastSpace.gapXs,
                Expanded(
                  child: AnimatedContainer(
                    duration: ContrastMotion.of(context, ContrastMotion.normal),
                    height: ContrastStroke.bar,
                    decoration: BoxDecoration(
                      color: i <= current ? c.selected : c.borderSubtle,
                      borderRadius: ContrastRadius.controlAll,
                    ),
                  ),
                ),
              ],
            ],
          ),
          ContrastSpace.gapSm,
          Text(
            text,
            style: context.type.labelMedium.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
