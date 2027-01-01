// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

/// A count or dot on an icon or avatar: "something new here".
///
/// Use for: unread counts, cart quantity, a new-item dot on a nav icon.
/// Don't use for: status of an item (use [ContrastTag]) or long text.
///
/// Anatomy: a solid [ContrastColors.selected] pill with [count] (capped at
/// [max] as "99+"), or a 6dp dot when [count] is null. Screen readers
/// hear [semanticLabel] (e.g. "3 unread messages").
///
/// Tokens: [ContrastSize.badge], [ContrastSize.badgeDot],
/// [ContrastTypography.labelSmall].
class ContrastBadge extends StatelessWidget {
  /// A badge on [child]. Shows nothing when [show] is false or [count] is 0.
  const ContrastBadge({
    super.key,
    required this.child,
    required this.semanticLabel,
    this.count,
    this.max = 99,
    this.show = true,
  });

  /// The icon or avatar it decorates.
  final Widget child;

  /// The number, or null for a dot.
  final int? count;

  /// The cap before "max+".
  final int max;

  /// Whether the badge is visible.
  final bool show;

  /// What the badge means, for screen readers ("3 items in basket").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final n = count;
    final visible = show && (n == null || n > 0);
    return Semantics(
      label: visible ? semanticLabel : null,
      child: Badge(
        isLabelVisible: visible,
        label: n == null
            ? null
            : ExcludeSemantics(
                child: Text(
                  ContrastFormat.badgeCount(n, max: max),
                  style: context.type.labelSmall.tabular,
                ),
              ),
        child: child,
      ),
    );
  }
}

/// The emphasis of a [ContrastTag].
enum ContrastTagVariant {
  /// White with a hairline, so it holds on the canvas and on a sheet alike.
  /// Neutral metadata ("Draft", "Free shipping").
  neutral,

  /// White with an ink outline. A label that must not be missed.
  outline,

  /// Solid inverse fill. The single most important label ("New", "Sold
  /// out"). One per item.
  strong,
}

/// A small static label for metadata or status.
///
/// Use for: categories, item state ("Shipped", "Overdue"), attributes.
/// Don't use for: actions or filters (use [ContrastChip]) or counts (use
/// [ContrastBadge]).
///
/// With a [status], the tag leads with the status icon, and an error tag
/// draws a 2dp outline — status is never colour.
///
/// Anatomy: a pill ([ContrastRadius.control]), at least 24dp tall, with an
/// optional icon or live [dot] and a one-line label.
///
/// Tokens: [ContrastRadius.control], [ContrastTypography.labelMedium],
/// [ContrastSize.tag], [ContrastSpace.md] padding.
class ContrastTag extends StatelessWidget {
  /// A tag reading [label].
  const ContrastTag({
    super.key,
    required this.label,
    this.variant = ContrastTagVariant.neutral,
    this.status,
    this.icon,
    this.dot = false,
  });

  /// The visible label (one or two words).
  final String label;

  /// The emphasis.
  final ContrastTagVariant variant;

  /// Optional status (adds the status icon).
  final ContrastStatus? status;

  /// Optional custom icon (ignored when [status] is set).
  final ContrastIconData? icon;

  /// A small dot before the label: happening now.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final strong = variant == ContrastTagVariant.strong;
    final fg = strong ? c.onSurfaceInverse : c.textPrimary;
    final glyph = status?.icon ?? icon;
    final strongStroke = status?.isStrong ?? false;
    return Semantics(
      label: status == null ? label : '${status!.label}: $label',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: ContrastSize.tag),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ContrastSpace.md,
          vertical: ContrastSpace.xxs,
        ),
        decoration: BoxDecoration(
          color: switch (variant) {
            ContrastTagVariant.neutral => c.surface,
            ContrastTagVariant.outline => c.surface,
            ContrastTagVariant.strong => c.surfaceInverse,
          },
          borderRadius: ContrastRadius.controlAll,
          border: strong && !strongStroke
              ? null
              : Border.all(
                  color: strong
                      ? c.onSurfaceInverse
                      : strongStroke || variant == ContrastTagVariant.outline
                      ? c.borderSelected
                      : c.borderSubtle,
                  width: strongStroke
                      ? ContrastStroke.strong
                      : ContrastStroke.hairline,
                ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (glyph != null) ...[
              ContrastIcon(glyph, size: ContrastSize.iconXs, color: fg),
              ContrastSpace.gapXs,
            ] else if (dot) ...[
              Container(
                width: ContrastSize.dot,
                height: ContrastSize.dot,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              ),
              ContrastSpace.gapXs,
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.labelMedium.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A person or entity: a photo, or initials on a muted circle.
///
/// Use for: people, accounts, organisations in lists, headers, comments.
/// Don't use for: product imagery (use an image in a [ContrastCard]).
///
/// Anatomy: a circle of [size] with a hairline outline; [image] when
/// available, else up to two initials from [name]. Always announced by
/// [name].
///
/// Tokens: [ContrastSize.avatarMd], [ContrastColors.surfaceMuted],
/// [ContrastColors.borderSubtle], [ContrastTypography.labelLarge].
class ContrastAvatar extends StatelessWidget {
  /// An avatar for [name].
  const ContrastAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = ContrastSize.avatarMd,
  });

  /// The person's or entity's name (used for initials and semantics).
  final String name;

  /// An optional photo.
  final ImageProvider? image;

  /// The diameter.
  final double size;

  /// Up to two initials from [name].
  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p.characters.first.toUpperCase());
    return letters.join();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final img = image;
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surfaceMuted,
          border: Border.all(color: c.borderSubtle),
          image: img == null
              ? null
              : DecorationImage(image: img, fit: BoxFit.cover),
        ),
        child: img != null
            ? null
            : FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(ContrastSpace.xs),
                  child: Text(
                    initialsOf(name),
                    style: context.type.labelLarge.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
