// contrast-ignore-file: material-widget, material-icon-button — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// The emphasis of a [ContrastButton].
enum ContrastButtonVariant {
  /// Solid [ContrastColors.action] fill. The one main action of a screen
  /// or dialog. At most one per view.
  primary,

  /// A quiet fill with a 1dp edge: white on the canvas, neutral grey on a
  /// card or sheet. The next step down from the primary (Save draft, Back).
  secondary,

  /// White wherever it sits, with the same edge. An alternative of equal
  /// weight.
  outlined,

  /// Plain text in a pill-shaped hit area. Low-emphasis actions (Learn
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
  /// 40dp visual height (48dp hit area). Dense toolbars, notices, cards.
  small(ContrastSize.controlSm, ContrastSpace.lg),

  /// 48dp. The default for every variant but the primary.
  medium(ContrastSize.controlMd, ContrastSpace.xl),

  /// 56dp with a 16 bold label. The default for the primary action.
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
/// [trailingIcon]. The primary is 56dp with a 16 bold label; the others are
/// 48dp with a 14 label. States: enabled, focused (2dp ring following the
/// pill, 2dp gap), pressed (ink layer, and the pill rounds off to 16dp
/// corners), disabled ([ContrastColors.actionDisabled]) and [loading] (a
/// spinner replaces the label at the same width; taps ignored; announced).
/// Nothing changes on hover.
///
/// Tokens: [ContrastColors.action], [ContrastColors.onAction],
/// [ContrastRadius.control], [ContrastRadius.pressed],
/// [ContrastSize.controlLg], [ContrastSize.controlMd],
/// [ContrastStroke.strong] (destructive), [ContrastTypography.labelLarge].
class ContrastButton extends StatelessWidget {
  /// A button with a text [label].
  const ContrastButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ContrastButtonVariant.primary,
    this.size,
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

  /// The size. Null picks the variant's own: large for the primary, medium
  /// for the rest.
  final ContrastButtonSize? size;

  /// An optional leading icon. Destructive buttons default to
  /// [ContrastIcons.delete].
  final ContrastIconData? icon;

  /// An optional trailing icon (e.g. [ContrastIcons.forward] on Continue).
  final ContrastIconData? trailingIcon;

  /// Shows a spinner in place of the label and ignores taps while work is
  /// in progress. The width does not change.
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
    final primary = variant == ContrastButtonVariant.primary;
    final destructive = variant == ContrastButtonVariant.destructive;
    final size =
        this.size ??
        (primary ? ContrastButtonSize.large : ContrastButtonSize.medium);
    final large = size == ContrastButtonSize.large;
    final glyphSize = large ? ContrastSize.iconMd : ContrastSize.iconControl;
    final secondary = variant == ContrastButtonVariant.secondary;
    final fgColor = onPressed == null
        ? (primary || secondary ? c.onActionDisabled : c.textDisabled)
        : primary
        ? c.onAction
        : c.textPrimary;
    final leadingIcon = icon ?? (destructive ? ContrastIcons.delete : null);

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[
          ContrastIcon(leadingIcon, size: glyphSize, color: fgColor),
          ContrastSpace.gapSm,
        ],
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
          ContrastIcon(trailingIcon!, size: glyphSize, color: fgColor),
        ],
      ],
    );

    final announce = semanticLabel ?? label;
    final content = Semantics(
      label: loading ? '$announce, loading' : announce,
      excludeSemantics: true,
      // The label keeps its place under the spinner, so the button's width
      // never jumps.
      child: loading
          ? Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, child: row),
                SizedBox.square(
                  dimension: glyphSize,
                  child: CircularProgressIndicator(
                    strokeWidth: ContrastStroke.strong,
                    color: fgColor,
                  ),
                ),
              ],
            )
          : row,
    );

    final quiet = ContrastSurfaceScope.fieldFill(context);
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
        large
            ? t.titleMedium.copyWith(fontWeight: ContrastWeight.bold)
            : destructive
            ? t.labelLarge.emphasized
            : t.labelLarge,
      ),
      backgroundColor: switch (variant) {
        ContrastButtonVariant.secondary => WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? c.actionDisabled : quiet,
        ),
        ContrastButtonVariant.destructive => WidgetStatePropertyAll(quiet),
        _ => null,
      },
      foregroundColor: secondary
          ? WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled)
                  ? c.onActionDisabled
                  : c.textPrimary,
            )
          : null,
      side: switch (variant) {
        ContrastButtonVariant.secondary => WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? BorderSide.none
              : BorderSide(color: c.borderStrong),
        ),
        ContrastButtonVariant.destructive => WidgetStateProperty.resolveWith(
          (s) => BorderSide(
            width: ContrastStroke.strong,
            color: s.contains(WidgetState.disabled)
                ? c.borderDisabled
                : c.status,
          ),
        ),
        _ => null,
      },
    );

    final press = onPressed;
    final tap = press == null
        ? null
        : () {
            // Haptics with meaning: a light impact for the primary action, a
            // selection click for the rest.
            primary
                ? HapticFeedback.lightImpact()
                : HapticFeedback.selectionClick();
            press();
          };

    return ContrastFocusHost(
      focusNode: focusNode,
      inset: EdgeInsets.symmetric(
        vertical: math.max(0, (ContrastSize.minTouch - size.height) / 2),
      ),
      builder: (context, node) {
        final Widget button = switch (variant) {
          ContrastButtonVariant.primary => FilledButton(
            onPressed: tap,
            focusNode: node,
            style: style,
            child: content,
          ),
          ContrastButtonVariant.secondary ||
          ContrastButtonVariant.outlined ||
          ContrastButtonVariant.destructive => OutlinedButton(
            onPressed: tap,
            focusNode: node,
            style: style,
            child: content,
          ),
          ContrastButtonVariant.tertiary => TextButton(
            onPressed: tap,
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
  /// No container. Sheets, inline actions.
  standard,

  /// Solid [ContrastColors.action] disc. A primary icon action.
  filled,

  /// A neutral disc ([ContrastColors.surfaceMuted]) on a white surface.
  tonal,

  /// Strong outline around a 20dp glyph. Steppers, pagination.
  outlined,

  /// A 40dp [ContrastColors.surface] disc with a 1dp edge. Top-bar back
  /// and actions, and buttons on media.
  surface,
}

/// An icon-only action with a required [semanticLabel] (shown as a tooltip).
///
/// Use for: well-known actions where an icon is unambiguous (close, back,
/// search, more, share, favourite). Don't use for: actions whose icon needs
/// explaining — use a [ContrastButton] with a label instead.
///
/// Anatomy: a 40dp disc in a 48dp target, and an optional [badge] count on
/// the disc's rim. States: enabled, focused (a ring hugging the disc),
/// pressed, disabled and, for toggles, [selected] (filled icon plus selected
/// semantics).
///
/// Tokens: [ContrastSize.iconButton], [ContrastSize.minTouch],
/// [ContrastSize.iconMd], [ContrastColors.textPrimary],
/// [ContrastColors.action], [ContrastElevation.onImage].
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
    this.badge,
    this.onImage = false,
    this.compact = false,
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

  /// A count on the disc's rim (active filters, items in a basket). Hidden
  /// at null and 0; capped at 9+. Say it in [semanticLabel] too.
  final int? badge;

  /// Lifts the disc one step, so it holds on any photo.
  final bool onImage;

  /// A 36dp disc with a 20dp glyph, for tight rows. The target stays 48dp.
  final bool compact;

  /// An optional focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disc = compact
        ? ContrastSize.controlCompact
        : ContrastSize.iconButton;
    final glyphSize = compact || variant == ContrastIconButtonVariant.outlined
        ? ContrastSize.iconSm
        : ContrastSize.iconMd;
    final (Color? bg, Color fg) = switch (variant) {
      ContrastIconButtonVariant.standard => (null, c.textPrimary),
      ContrastIconButtonVariant.filled => (c.action, c.onAction),
      ContrastIconButtonVariant.tonal => (
        ContrastSurfaceScope.fieldFill(context),
        c.textPrimary,
      ),
      ContrastIconButtonVariant.outlined => (null, c.textPrimary),
      ContrastIconButtonVariant.surface => (c.surface, c.textPrimary),
    };
    final filled = variant == ContrastIconButtonVariant.filled;
    final style = ButtonStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(disc)),
      minimumSize: WidgetStatePropertyAll(Size.square(disc)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      tapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) =>
            filled && s.contains(WidgetState.disabled) ? c.actionDisabled : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? (filled ? c.onActionDisabled : c.textDisabled)
            : fg,
      ),
      elevation: WidgetStatePropertyAll(
        onImage ? ContrastElevation.onImage : ContrastElevation.flat,
      ),
      shadowColor: WidgetStatePropertyAll(c.shadow),
      overlayColor: ContrastTheme.stateLayer(fg),
      side: switch (variant) {
        ContrastIconButtonVariant.outlined => WidgetStateProperty.resolveWith(
          (s) => BorderSide(
            color: s.contains(WidgetState.disabled)
                ? c.borderDisabled
                : c.borderStrong,
          ),
        ),
        ContrastIconButtonVariant.surface when !onImage =>
          WidgetStateProperty.resolveWith(
            (s) => BorderSide(
              color: s.contains(WidgetState.disabled)
                  ? c.borderDisabled
                  : c.borderStrong,
            ),
          ),
        _ => null,
      },
    );
    final button = ContrastFocusHost(
      focusNode: focusNode,
      shape: ContrastShape.circle,
      inset: EdgeInsets.all((ContrastSize.minTouch - disc) / 2),
      builder: (context, node) => IconButton(
        icon: ContrastIcon(icon, size: glyphSize),
        selectedIcon: selectedIcon == null
            ? null
            : ContrastIcon(selectedIcon!, size: glyphSize),
        isSelected: selected,
        tooltip: semanticLabel,
        onPressed: onPressed,
        focusNode: node,
        style: style,
      ),
    );
    final count = badge ?? 0;
    if (count <= 0) return button;
    // The count sits on the disc's rim at 45°, toward the top end, clear of
    // the glyph: it reads as attached to the button, not to the icon.
    final inset =
        ContrastSize.minTouch / 2 -
        disc / 2 * math.sqrt1_2 -
        ContrastSize.badge / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        PositionedDirectional(
          top: inset,
          end: inset,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Badge(
                label: Text(
                  ContrastFormat.badgeCount(count, max: 9),
                  style: context.type.labelSmall.emphasized.tabular,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Save to favourites: a toggle whose heart fills when it is on.
///
/// Use for: saving a product, place or article. Don't use for: any other
/// toggle — use [ContrastSwitch] or a [ContrastChip].
///
/// States: off (outlined heart), on (solid heart, selected semantics),
/// focused, pressed. On a photo it is a white disc lifted one step.
///
/// Tokens: [ContrastSize.iconButton], [ContrastMotion.fast].
class ContrastFavoriteButton extends StatelessWidget {
  /// A favourite toggle.
  const ContrastFavoriteButton({
    super.key,
    required this.selected,
    required this.onChanged,
    this.onImage = false,
    this.addLabel = 'Add to favourites',
    this.removeLabel = 'Remove from favourites',
  });

  /// Whether it is saved.
  final bool selected;

  /// Called with the new value. Null disables it.
  final ValueChanged<bool>? onChanged;

  /// Whether it sits on a photo.
  final bool onImage;

  /// What screen readers and the tooltip say while it is off.
  final String addLabel;

  /// What screen readers and the tooltip say while it is on.
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return AnimatedSwitcher(
      duration: ContrastMotion.of(context, ContrastMotion.fast),
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: ContrastIconButton(
        key: ValueKey(selected),
        icon: ContrastIcons.favorite,
        selectedIcon: ContrastIcons.favoriteFilled,
        selected: selected,
        semanticLabel: selected ? removeLabel : addLabel,
        variant: ContrastIconButtonVariant.surface,
        onImage: onImage,
        onPressed: change == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                change(!selected);
              },
      ),
    );
  }
}
