import 'package:flutter/material.dart';

import '../foundations/icons.dart';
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
/// States: idle, hovered/pressed (ink layer, when [onTap]), focused (ring),
/// [selected] (2dp [ContrastColors.borderSelected] outline and selected
/// semantics), disabled (no [onTap]).
///
/// Tokens: [ContrastRadius.lg], [ContrastStroke.hairline] /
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
    this.semanticLabel,
  });

  /// The content.
  final Widget child;

  /// Makes the whole card tappable.
  final VoidCallback? onTap;

  /// The surface style.
  final ContrastCardVariant variant;

  /// Draws the 2dp selected outline.
  final bool selected;

  /// The inner padding.
  final EdgeInsetsGeometry padding;

  /// An accessible name for tappable cards (defaults to the merged text).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = selected
        ? BorderSide(color: c.borderSelected, width: ContrastStroke.strong)
        : variant == ContrastCardVariant.outlined
        ? BorderSide(color: c.borderSubtle)
        : BorderSide.none;
    final shape = RoundedRectangleBorder(
      borderRadius: ContrastRadius.lgAll,
      side: side,
    );
    final body = Padding(padding: padding, child: child);
    return ContrastFocusHost(
      shape: shape,
      builder: (context, node) => Semantics(
        container: true,
        button: onTap != null,
        selected: onTap != null ? selected : null,
        label: semanticLabel,
        child: Card(
          color: variant == ContrastCardVariant.filled
              ? c.surfaceMuted
              : c.surface,
          shape: shape,
          child: onTap == null
              ? body
              : InkWell(
                  focusNode: node,
                  onTap: onTap,
                  overlayColor: ContrastTheme.stateLayer(c.textPrimary),
                  child: body,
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
  final IconData? leadingIcon;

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
            ? (destructive ? const Icon(ContrastIcons.delete) : null)
            : Icon(leadingIcon));
    final trail =
        trailing ??
        (selected
            ? Icon(ContrastIcons.check, color: c.textPrimary)
            : showChevron
            ? Icon(ContrastIcons.chevronForward, color: c.textSecondary)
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
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ContrastSpace.lg,
        bottom: ContrastSpace.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: t.titleMedium),
                ),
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
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
