import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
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
/// States: unselected ([ContrastColors.textSecondary], medium weight),
/// selected ([ContrastColors.textPrimary], bold, 3dp underline), focused,
/// pressed. Needs a [TabController] (or a [DefaultTabController] above).
///
/// Tokens: [ContrastStroke.indicator], [ContrastTypography.labelLarge],
/// [ContrastSize.controlMd].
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
  Size get preferredSize => const Size.fromHeight(ContrastSize.controlMd);

  @override
  Widget build(BuildContext context) => TabBar(
    controller: controller,
    isScrollable: scrollable,
    tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
    onTap: onTap,
    tabs: [
      for (final l in labels) Tab(height: ContrastSize.controlMd, text: l),
    ],
  );
}

/// The top app bar: back, title, up to three actions.
///
/// Use for: every page's title and page-level actions. Don't use for:
/// in-content headings (use [ContrastSectionHeader]).
///
/// Anatomy: leading back (automatic when the route can pop; mirrors in
/// RTL), [title] (start-aligned), [actions] (icon buttons, max 3, overflow
/// in a [ContrastMenu]), hairline bottom border, optional [bottom] (tabs).
///
/// Tokens: [ContrastSize.topBar], [ContrastTypography.titleLarge],
/// [ContrastColors.canvas], [ContrastColors.borderSubtle].
class ContrastTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// A top bar reading [title].
  const ContrastTopBar({
    super.key,
    required this.title,
    this.actions = const [],
    this.leading,
    this.bottom,
    this.centerTitle = false,
  });

  /// The page title.
  final String title;

  /// Trailing actions (prefer [ContrastIconButton]).
  final List<Widget> actions;

  /// Overrides the automatic back / close button.
  final Widget? leading;

  /// An optional bottom widget (usually a [ContrastTabBar]).
  final PreferredSizeWidget? bottom;

  /// Centres the title (iOS-style). Start-aligned by default.
  final bool centerTitle;

  @override
  Size get preferredSize => Size.fromHeight(
    ContrastSize.topBar + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    leading: leading,
    actions: [...actions, ContrastSpace.gapXs],
    bottom: bottom,
    centerTitle: centerTitle,
  );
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

  /// The unselected glyph (outlined).
  final IconData icon;

  /// The selected glyph (filled); defaults to [icon].
  final IconData? selectedIcon;

  /// The visible label (one word).
  final String label;

  /// An optional badge count (0 hides it).
  final int? badgeCount;
}

Widget _destIcon(IconData icon, int? count) => count == null || count == 0
    ? Icon(icon)
    : Badge(label: Text(ContrastFormat.badgeCount(count)), child: Icon(icon));

/// The bottom navigation bar for 3–5 top-level sections on phones.
///
/// Use for: switching between top-level app sections. Don't use for: steps
/// in a flow, filters or actions. Switch to [ContrastNavigationRail] at
/// [ContrastSize.railBreakpoint] and wider.
///
/// States: unselected (outlined icon, secondary text), selected (white icon
/// on a solid black pill, bold label), focused, pressed, badge.
///
/// Tokens: [ContrastSize.bottomNav], [ContrastColors.selected],
/// [ContrastTypography.labelMedium].
class ContrastBottomNav extends StatelessWidget {
  /// A bottom bar over [destinations].
  const ContrastBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  /// The 3–5 destinations.
  final List<ContrastDestination> destinations;

  /// The selected index.
  final int selectedIndex;

  /// Called with the tapped index.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.borderSubtle)),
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

/// The side navigation rail for top-level sections on tablets and desktop.
///
/// Use for: the same destinations as [ContrastBottomNav] at wide sizes.
/// Don't use for: deep hierarchies (use a list page or a drawer).
///
/// Tokens: [ContrastSize.rail], [ContrastColors.selected],
/// [ContrastColors.borderSubtle].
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
  final IconData? icon;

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
/// Tokens: [ContrastColors.surface], [ContrastRadius.md],
/// [ContrastElevation.floating], [ContrastSize.minTouch] rows.
class ContrastMenu extends StatelessWidget {
  /// A menu of [items] opened by a "More options" icon button.
  const ContrastMenu({
    super.key,
    required this.items,
    this.icon = ContrastIcons.more,
    this.semanticLabel = 'More options',
  });

  /// The items, destructive last.
  final List<ContrastMenuItem> items;

  /// The trigger glyph.
  final IconData icon;

  /// The trigger's accessible name.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return MenuAnchor(
      menuChildren: [
        for (final i in items) ...[
          if (i.destructive && items.first != i) const Divider(),
          MenuItemButton(
            onPressed: i.onSelected,
            leadingIcon: i.icon == null && !i.destructive
                ? null
                : Icon(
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
/// States: first page (previous disabled), last page (next disabled).
///
/// Tokens: [ContrastSize.minTouch], [ContrastTypography.bodyMedium]
/// (tabular figures).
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
              padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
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

/// Progress through a multi-step flow: segments plus "Step x of y · Name".
///
/// Use for: linear flows of 3–6 steps (checkout, onboarding, sign-up).
/// Don't use for: loading progress (use [ContrastProgressBar]) or
/// navigation between sections (use [ContrastTabBar]).
///
/// Anatomy: one segment per step — done and current are solid
/// [ContrastColors.selected], upcoming are [ContrastColors.borderSubtle];
/// the current step's name is written out, so position is never conveyed
/// by fill alone.
///
/// Tokens: [ContrastStroke.bar], [ContrastColors.selected],
/// [ContrastTypography.labelMedium].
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
                      borderRadius: ContrastRadius.fullAll,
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
