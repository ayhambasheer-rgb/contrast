// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// The surface style of a [ContrastCard].
enum ContrastCardVariant {
  /// [ContrastColors.surface] with a hairline [ContrastColors.borderSubtle]
  /// outline. The default.
  outlined,

  /// [ContrastColors.surfaceMuted] with no outline. Quiet grouping inside a
  /// page that already has outlined cards.
  filled,
}

/// A container that groups related content, optionally tappable.
///
/// Use for: one item in a collection (product, order, article) or a group
/// of related facts. Don't use for: page layout (use spacing), or a single
/// action (use a button).
///
/// Anatomy: an optional [media] block clipped to the top corners, then the
/// [child] with 16dp [padding], on a [ContrastColors.surface] rounded
/// rectangle ([ContrastRadius.card]) with a hairline rim. No shadow: on the
/// grey canvas a white card separates by surface and rim alone.
///
/// States: idle, hovered/pressed (ink ripple clipped to the radius, when
/// [onTap]), focused (ring following the card radius), [selected] (2dp
/// [ContrastColors.borderSelected] rim drawn over the content, so the
/// layout never shifts, plus selected semantics), disabled (no [onTap]).
///
/// The [ContrastCardVariant.filled] variant marks its subtree with a
/// [ContrastSurfaceScope], so fields inside flip to a white fill.
///
/// Tokens: [ContrastRadius.card], [ContrastStroke.hairline] /
/// [ContrastStroke.strong], [ContrastSpace.lg] padding,
/// [ContrastElevation.flat].
class ContrastCard extends StatelessWidget {
  /// A card around [child].
  const ContrastCard({
    super.key,
    required this.child,
    this.onTap,
    this.variant = ContrastCardVariant.outlined,
    this.selected = false,
    this.padding = const EdgeInsets.all(ContrastSpace.lg),
    this.media,
    this.semanticLabel,
  });

  /// The content.
  final Widget child;

  /// Makes the whole card tappable.
  final VoidCallback? onTap;

  /// The surface style.
  final ContrastCardVariant variant;

  /// Draws the 2dp selected rim.
  final bool selected;

  /// The inner padding around [child].
  final EdgeInsetsGeometry padding;

  /// Optional full-bleed media above the content (an image, a map),
  /// clipped to the card's top corners.
  final Widget? media;

  /// An accessible name for tappable cards (defaults to the merged text).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = variant == ContrastCardVariant.filled;
    final rim = selected
        ? BorderSide(color: c.borderSelected, width: ContrastStroke.strong)
        : filled
        ? BorderSide.none
        : BorderSide(color: c.borderSubtle);
    Widget body = Padding(padding: padding, child: child);
    if (media != null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [media!, body],
      );
    }
    return ContrastFocusHost(
      shape: ContrastShape.card,
      builder: (context, node) => Semantics(
        container: true,
        button: onTap != null,
        selected: onTap != null ? selected : null,
        label: semanticLabel,
        // The rim is painted over the content, so a 1dp → 2dp change on
        // selection never moves anything inside.
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: RoundedRectangleBorder(
              borderRadius: ContrastRadius.cardAll,
              side: rim,
            ),
          ),
          child: Material(
            color: filled ? c.surfaceMuted : c.surface,
            shape: ContrastShape.card,
            clipBehavior: Clip.antiAlias,
            child: ContrastSurfaceScope(
              filled: filled,
              child: onTap == null
                  ? body
                  // contrast-ignore: raw-gesture — Semantics(button:) is above.
                  : InkWell(
                      focusNode: node,
                      onTap: onTap,
                      overlayColor: ContrastTheme.stateLayer(c.textPrimary),
                      child: body,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row in a list: leading visual, title, subtitle, trailing control.
///
/// Use for: lists of items, settings, navigation menus, search results.
/// Don't use for: rich, multi-action content (use a [ContrastCard]).
///
/// Anatomy: [leading] icon or avatar, [title] (one idea), [subtitle]
/// (supporting detail), [trailing] (value, switch, or a chevron when
/// [showChevron] and it opens something). States: idle, pressed, focused,
/// [selected] (bold title, check mark, muted fill), disabled.
///
/// Tokens: [ContrastSize.controlMd] min height, [ContrastSpace.lg] insets,
/// [ContrastTypography.bodyLarge] (title), [ContrastTypography.bodyMedium]
/// (subtitle).
class ContrastListTile extends StatelessWidget {
  /// A list row reading [title].
  const ContrastListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.leadingIcon,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.showChevron = false,
    this.destructive = false,
  });

  /// The main line.
  final String title;

  /// Optional supporting line(s).
  final String? subtitle;

  /// An optional leading widget (avatar, thumbnail).
  final Widget? leading;

  /// A leading icon, when no [leading] is given.
  final ContrastIconData? leadingIcon;

  /// An optional trailing widget (value text, switch, badge).
  final Widget? trailing;

  /// Called when the row is tapped.
  final VoidCallback? onTap;

  /// Marks the row as the current choice.
  final bool selected;

  /// Whether the row reacts to taps.
  final bool enabled;

  /// Adds a forward chevron (mirrors in RTL): the row opens a new page.
  final bool showChevron;

  /// Styles the row as a destructive action (bold, delete icon).
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead =
        leading ??
        (leadingIcon == null
            ? (destructive ? const ContrastIcon(ContrastIcons.delete) : null)
            : ContrastIcon(leadingIcon!));
    final trail =
        trailing ??
        (selected
            ? ContrastIcon(ContrastIcons.check, color: c.textPrimary)
            : showChevron
            ? ContrastIcon(ContrastIcons.chevronForward, color: c.textSecondary)
            : null);
    return ListTile(
      title: Text(
        title,
        style: selected || destructive
            ? const TextStyle(fontWeight: ContrastWeight.bold)
            : null,
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      leading: lead,
      trailing: trail,
      onTap: onTap,
      enabled: enabled,
      selected: selected,
      iconColor: c.textPrimary,
    );
  }
}

/// A hairline separator, optionally with a centred label ("or").
///
/// Use for: separating groups in a list or alternatives in a form. Don't
/// use for: separating every list row (rows already have rhythm) or as
/// decoration.
///
/// Tokens: [ContrastColors.borderSubtle], [ContrastStroke.hairline].
class ContrastDivider extends StatelessWidget {
  /// A divider, inset by [indent] at the start.
  const ContrastDivider({super.key, this.indent = 0, this.label});

  /// Start inset (e.g. to align with list text).
  final double indent;

  /// An optional centred label.
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (label == null) {
      return Divider(indent: indent, height: ContrastSpace.lg);
    }
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.md),
          child: Text(
            label!,
            style: context.type.labelMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// A section header: a title, optional supporting line and trailing action.
/// With an action, the whole header is a 48dp row that opens it ("See
/// all").
///
/// Use for: titling groups of content on a page or in a list. Don't use
/// for: page titles (use [ContrastTopBar]).
///
/// Tokens: [ContrastTypography.titleMedium], [ContrastTypography.bodyMedium],
/// [ContrastSpace.lg].
class ContrastSectionHeader extends StatelessWidget {
  /// A header reading [title].
  const ContrastSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  /// The section title.
  final String title;

  /// Optional supporting text.
  final String? subtitle;

  /// Optional trailing action label ("See all").
  final String? actionLabel;

  /// Called when the action is pressed.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final row = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: t.titleMedium)),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: t.bodyMedium.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          // Expanded, not Flexible: the label must fill its share of the row
          // for TextAlign.end to put it at the trailing edge.
          Expanded(
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ContrastSpace.sm,
                ),
                child: Text(
                  actionLabel!,
                  textAlign: TextAlign.end,
                  style: t.labelLarge.copyWith(
                    decoration: TextDecoration.underline,
                    color: onAction == null
                        ? context.colors.textDisabled
                        : context.colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ContrastSpace.lg,
        bottom: ContrastSpace.sm,
      ),
      // With an action, the whole header is one 48dp target that opens it,
      // not only the small link at the far edge.
      child: actionLabel == null
          ? row
          : Semantics(
              button: true,
              label: '$actionLabel, $title',
              child: InkWell(
                onTap: onAction,
                borderRadius: ContrastRadius.menuAll,
                overlayColor: ContrastTheme.stateLayer(
                  context.colors.textPrimary,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: ContrastSize.minTouch,
                  ),
                  child: row,
                ),
              ),
            ),
    );
  }
}
