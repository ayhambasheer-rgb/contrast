// contrast-ignore-file: material-widget, material-icon-button — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/icons.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// The emphasis of a [ContrastButton].
enum ContrastButtonVariant {
  /// Solid [ContrastColors.action] fill. The one main action of a screen
  /// or dialog. At most one per view.
  primary,

  /// Hairline outline. Alternatives to the primary action (Save draft,
  /// Back).
  secondary,

  /// Underlined text in a pill-shaped hit area. Low-emphasis actions (Learn
  /// more, Skip, Cancel in a dialog).
  tertiary,

  /// The secondary pill with a strong 2dp outline, a bold label and a
  /// leading delete/warning icon — the monotone form of a red outline.
  /// Irreversible actions (Delete, Remove, Cancel order). Never the filled
  /// primary, and always confirmed.
  destructive,
}

/// The size of a [ContrastButton]. The hit area is never below 48dp.
enum ContrastButtonSize {
  /// 36dp visual height (48dp hit area). Dense toolbars, table rows, cards.
  small(ContrastSize.controlSm, ContrastSpace.lg),

  /// 48dp. The default.
  medium(ContrastSize.controlMd, ContrastSpace.xl),

  /// 56dp. Bottom-of-screen primary actions (Continue, Pay).
  large(ContrastSize.controlLg, ContrastSpace.xl);

  const ContrastButtonSize(this.height, this.padding);

  /// The visual height.
  final double height;

  /// The horizontal padding.
  final double padding;
}

/// A labelled action button.
///
/// Use for: actions that change something or move the user forward.
/// Don't use for: navigation to another page inside text (use a tertiary
/// button or a link), toggles (use [ContrastSwitch]), or icon-only actions
/// (use [ContrastIconButton]).
///
/// Anatomy: a pill ([ContrastShape.pill]) holding an optional leading
/// [icon], the [label] (sentence case, a verb) and an optional
/// [trailingIcon]. States: enabled, hovered, focused (2dp ring following
/// the pill, 2dp gap), pressed (ink layer), disabled
/// ([ContrastColors.actionDisabled]) and [loading] (spinner replaces the
/// icon; taps ignored; announced).
///
/// Tokens: [ContrastColors.action], [ContrastColors.onAction],
/// [ContrastRadius.control], [ContrastSize.controlMd],
/// [ContrastStroke.strong] (destructive), [ContrastTypography.labelLarge].
class ContrastButton extends StatelessWidget {
  /// A button with a text [label].
  const ContrastButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ContrastButtonVariant.primary,
    this.size = ContrastButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
    this.focusNode,
  });

  /// The visible label: a short verb phrase in sentence case.
  final String label;

  /// Called when activated. Null disables the button.
  final VoidCallback? onPressed;

  /// The emphasis.
  final ContrastButtonVariant variant;

  /// The size.
  final ContrastButtonSize size;

  /// An optional leading icon. Destructive buttons default to
  /// [ContrastIcons.delete].
  final ContrastIconData? icon;

  /// An optional trailing icon (e.g. [ContrastIcons.forward] on Continue).
  final ContrastIconData? trailingIcon;

  /// Shows a spinner and ignores taps while work is in progress.
  final bool loading;

  /// Stretches to the full available width.
  final bool expand;

  /// Overrides what screen readers announce (defaults to [label]).
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final destructive = variant == ContrastButtonVariant.destructive;
    final fgColor = onPressed == null
        ? (variant == ContrastButtonVariant.primary
              ? c.onActionDisabled
              : c.textDisabled)
        : variant == ContrastButtonVariant.primary
        ? c.onAction
        : c.textPrimary;

    final leadingIcon = icon ?? (destructive ? ContrastIcons.delete : null);
    final Widget? lead = loading
        ? SizedBox.square(
            dimension: ContrastSize.iconSm,
            child: CircularProgressIndicator(
              strokeWidth: ContrastStroke.strong,
              color: fgColor,
            ),
          )
        : leadingIcon == null
        ? null
        : ContrastIcon(leadingIcon, size: ContrastSize.iconSm, color: fgColor);

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (lead != null) ...[lead, ContrastSpace.gapSm],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingIcon != null) ...[
          ContrastSpace.gapSm,
          ContrastIcon(
            trailingIcon!,
            size: ContrastSize.iconSm,
            color: fgColor,
          ),
        ],
      ],
    );

    final announce = semanticLabel ?? label;
    final content = Semantics(
      label: loading ? '$announce, loading' : announce,
      excludeSemantics: true,
      child: row,
    );

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : ContrastSize.minTouch, size.height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.symmetric(
          horizontal: variant == ContrastButtonVariant.tertiary
              ? ContrastSpace.md
              : size.padding,
          vertical: ContrastSpace.xs,
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        size == ContrastButtonSize.small
            ? t.labelMedium
            : destructive
            ? t.labelLarge.copyWith(fontWeight: ContrastWeight.bold)
            : variant == ContrastButtonVariant.tertiary
            ? t.labelLarge.copyWith(decoration: TextDecoration.underline)
            : t.labelLarge,
      ),
      shape: const WidgetStatePropertyAll(ContrastShape.pill),
      side: destructive
          ? WidgetStateProperty.resolveWith(
              (s) => BorderSide(
                width: ContrastStroke.strong,
                color: s.contains(WidgetState.disabled)
                    ? c.borderDisabled
                    : c.status,
              ),
            )
          : null,
    );

    return ContrastFocusHost(
      focusNode: focusNode,
      builder: (context, node) {
        final Widget button = switch (variant) {
          ContrastButtonVariant.primary => FilledButton(
            onPressed: onPressed,
            focusNode: node,
            style: style,
            child: content,
          ),
          ContrastButtonVariant.secondary ||
          ContrastButtonVariant.destructive => OutlinedButton(
            onPressed: onPressed,
            focusNode: node,
            style: style,
            child: content,
          ),
          ContrastButtonVariant.tertiary => TextButton(
            onPressed: onPressed,
            focusNode: node,
            style: style,
            child: content,
          ),
        };
        return IgnorePointer(ignoring: loading, child: button);
      },
    );
  }
}

/// The emphasis of a [ContrastIconButton].
enum ContrastIconButtonVariant {
  /// No container. Top bars, inline actions.
  standard,

  /// Solid [ContrastColors.action] container. A primary icon action.
  filled,

  /// Hairline outline. Secondary icon actions, pagination.
  outlined,

  /// A 40dp [ContrastColors.surface] disc with a hairline rim, inside the
  /// 48dp target. Top-bar back and actions, and buttons on media.
  surface,
}

/// An icon-only action with a required [semanticLabel] (shown as a tooltip).
///
/// Use for: well-known actions where an icon is unambiguous (close, back,
/// search, more, share, favourite). Don't use for: actions whose icon needs
/// explaining — use a [ContrastButton] with a label instead.
///
/// States: enabled, hovered, focused (ring), pressed, disabled and, for
/// toggles, [selected] (filled icon plus selected semantics).
///
/// Tokens: [ContrastSize.minTouch], [ContrastSize.iconMd],
/// [ContrastColors.textPrimary], [ContrastColors.action].
class ContrastIconButton extends StatelessWidget {
  /// An icon button. [semanticLabel] is read by screen readers and shown
  /// as a tooltip on long-press and hover.
  const ContrastIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = ContrastIconButtonVariant.standard,
    this.selected,
    this.selectedIcon,
    this.focusNode,
  });

  /// The glyph.
  final ContrastIconData icon;

  /// What it does, as a verb ("Close", "Add to favourites").
  final String semanticLabel;

  /// Called when activated. Null disables it.
  final VoidCallback? onPressed;

  /// The emphasis.
  final ContrastIconButtonVariant variant;

  /// For toggles: whether it is on. Null for plain actions.
  final bool? selected;

  /// The glyph while [selected] (e.g. a filled heart).
  final ContrastIconData? selectedIcon;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final glyph = ContrastIcon(icon);
    final sel = selectedIcon == null ? null : ContrastIcon(selectedIcon!);
    return ContrastFocusHost(
      focusNode: focusNode,
      shape: ContrastShape.circle,
      builder: (context, node) => switch (variant) {
        ContrastIconButtonVariant.standard => IconButton(
          icon: glyph,
          selectedIcon: sel,
          isSelected: selected,
          tooltip: semanticLabel,
          onPressed: onPressed,
          focusNode: node,
        ),
        ContrastIconButtonVariant.filled => IconButton.filled(
          icon: glyph,
          selectedIcon: sel,
          isSelected: selected,
          tooltip: semanticLabel,
          onPressed: onPressed,
          focusNode: node,
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled)
                  ? c.actionDisabled
                  : c.action,
            ),
            foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled)
                  ? c.onActionDisabled
                  : c.onAction,
            ),
            overlayColor: ContrastTheme.stateLayer(c.onAction),
          ),
        ),
        ContrastIconButtonVariant.surface => IconButton(
          icon: glyph,
          selectedIcon: sel,
          isSelected: selected,
          tooltip: semanticLabel,
          onPressed: onPressed,
          focusNode: node,
          style: ButtonStyle(
            fixedSize: const WidgetStatePropertyAll(
              Size.square(ContrastSize.iconButton),
            ),
            minimumSize: const WidgetStatePropertyAll(
              Size.square(ContrastSize.iconButton),
            ),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            tapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: WidgetStatePropertyAll(c.surface),
            side: WidgetStatePropertyAll(BorderSide(color: c.borderSubtle)),
          ),
        ),
        ContrastIconButtonVariant.outlined => IconButton.outlined(
          icon: glyph,
          selectedIcon: sel,
          isSelected: selected,
          tooltip: semanticLabel,
          onPressed: onPressed,
          focusNode: node,
          style: ButtonStyle(
            side: WidgetStateProperty.resolveWith(
              (s) => BorderSide(
                color: s.contains(WidgetState.disabled)
                    ? c.borderDisabled
                    : c.borderStrong,
              ),
            ),
          ),
        ),
      },
    );
  }
}
