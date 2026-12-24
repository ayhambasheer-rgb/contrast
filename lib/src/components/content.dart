// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'containers.dart';
import 'labels.dart';

/// A price, with an optional struck-through original and a unit.
///
/// Use for: prices on cards, rows and the checkout footer. Format amounts
/// with [ContrastFormat.currency] (bidi-isolated) before passing them.
/// Don't use for: totals in a receipt (use [ContrastTicketLines]).
///
/// A discount is shown by the struck original and a "Was …" reading for
/// screen readers — never by colour.
///
/// Tokens: [ContrastTypography.titleMedium], [ContrastTypography.bodySmall].
class ContrastPrice extends StatelessWidget {
  /// A price reading [amount].
  const ContrastPrice({
    super.key,
    required this.amount,
    this.original,
    this.unit,
    this.large = false,
  });

  /// The price now, formatted.
  final String amount;

  /// The price before a discount, formatted; drawn struck through.
  final String? original;

  /// After the amount ("/ month", "per person").
  final String? unit;

  /// Title-large instead of title-medium (the checkout footer).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      label: [
        amount,
        if (unit != null) unit!,
        if (original != null) 'was $original',
      ].join(' '),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: ContrastSpace.xs,
        children: [
          Text(
            amount,
            style: (large ? t.titleLarge : t.titleMedium).emphasized.tabular,
          ),
          if (unit != null)
            Text(unit!, style: t.bodySmall.copyWith(color: c.textSecondary)),
          if (original != null)
            Text(
              original!,
              style: t.bodySmall.tabular.copyWith(
                color: c.textSecondary,
                decoration: TextDecoration.lineThrough,
                decorationColor: c.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

/// The sticky checkout footer: the total (label over price) on the start
/// side and the primary pill on the end, with an optional secondary text
/// action; a hairline on top and the bottom safe area below.
///
/// Use for: the one action that completes a screen (Pay, Book, Continue)
/// with its total. Put it in `Scaffold(bottomNavigationBar:)`. Don't use
/// with a [ContrastBottomNav] on the same screen.
///
/// Tokens: [ContrastColors.surface], [ContrastColors.borderSubtle],
/// [ContrastSize.controlLg], [ContrastSpace.lg].
class ContrastActionFooter extends StatelessWidget {
  /// A footer with [actionLabel] and an optional total.
  const ContrastActionFooter({
    super.key,
    required this.actionLabel,
    required this.onAction,
    this.totalLabel,
    this.total,
    this.original,
    this.secondaryLabel,
    this.onSecondary,
    this.loading = false,
  });

  /// The primary action ("Pay now").
  final String actionLabel;

  /// Called by the primary action. Null disables it.
  final VoidCallback? onAction;

  /// Above the total ("Total").
  final String? totalLabel;

  /// The total, formatted.
  final String? total;

  /// The total before a discount, formatted.
  final String? original;

  /// An optional secondary text action ("Details").
  final String? secondaryLabel;

  /// Called by the secondary action.
  final VoidCallback? onSecondary;

  /// Shows the primary action's spinner.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.borderSubtle)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          ContrastSpace.lg,
          ContrastSpace.md,
          ContrastSpace.lg,
          ContrastSpace.md + bottom,
        ),
        child: Row(
          children: [
            if (total != null)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (totalLabel != null)
                      Text(
                        totalLabel!,
                        style: context.type.labelMedium.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ContrastPrice(
                      amount: total!,
                      original: original,
                      large: true,
                    ),
                    if (secondaryLabel != null)
                      ContrastButton(
                        label: secondaryLabel!,
                        variant: ContrastButtonVariant.tertiary,
                        size: ContrastButtonSize.small,
                        onPressed: onSecondary,
                      ),
                  ],
                ),
              )
            else if (secondaryLabel != null) ...[
              ContrastButton(
                label: secondaryLabel!,
                variant: ContrastButtonVariant.tertiary,
                onPressed: onSecondary,
              ),
              const Spacer(),
            ],
            ContrastSpace.gapMd,
            Flexible(
              flex: total == null && secondaryLabel == null ? 1 : 0,
              child: ContrastButton(
                label: actionLabel,
                onPressed: onAction,
                loading: loading,
                size: ContrastButtonSize.large,
                expand: total == null && secondaryLabel == null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One fact as a row: an optional icon, the label on the start side and
/// the value on the end; the value may wrap under the label at large text.
///
/// Use for: details on a confirmation, an order, a profile. Don't use for:
/// navigation rows (use [ContrastListTile]).
///
/// Tokens: [ContrastTypography.bodyMedium], [ContrastSize.minTouch].
class ContrastInfoRow extends StatelessWidget {
  /// A row: [label] — [value].
  const ContrastInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.emphasize = false,
  });

  /// What the value is.
  final String label;

  /// The value.
  final String value;

  /// An optional leading icon.
  final ContrastIconData? icon;

  /// Bold value (a total, a status).
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ContrastSize.controlMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ContrastSpace.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (icon != null) ...[
                ContrastIcon(
                  icon!,
                  size: ContrastSize.iconSm,
                  color: c.textSecondary,
                ),
                ContrastSpace.gapMd,
              ],
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: ContrastSpace.md,
                  children: [
                    Text(
                      label,
                      style: t.bodyMedium.copyWith(color: c.textSecondary),
                    ),
                    Text(
                      value,
                      textAlign: TextAlign.end,
                      style: emphasize ? t.bodyMedium.emphasized : t.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card of key–value rows with an optional title, separated by
/// hairlines.
///
/// Use for: order details, account facts, specifications. Don't use for:
/// comparisons across records (use [ContrastTable]).
///
/// Tokens: [ContrastRadius.card], [ContrastColors.borderSubtle],
/// [ContrastTypography.titleSmall].
class ContrastKeyValueCard extends StatelessWidget {
  /// A card of [rows].
  const ContrastKeyValueCard({super.key, required this.rows, this.title});

  /// The (label, value) rows.
  final List<(String label, String value)> rows;

  /// An optional title.
  final String? title;

  @override
  Widget build(BuildContext context) => ContrastCard(
    padding: const EdgeInsetsDirectional.fromSTEB(
      ContrastSpace.lg,
      ContrastSpace.sm,
      ContrastSpace.lg,
      ContrastSpace.sm,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ContrastSpace.sm),
            child: Semantics(
              header: true,
              child: Text(title!, style: context.type.titleSmall),
            ),
          ),
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0 || title != null) const Divider(),
          ContrastInfoRow(label: rows[i].$1, value: rows[i].$2),
        ],
      ],
    ),
  );
}

/// Overlapping avatars for a group, with a "+n" disc when there are more
/// than [max]. Announced as the names (or the count).
///
/// Use for: participants, attendees, collaborators. Don't use for: one
/// person (use [ContrastAvatar]).
///
/// Tokens: [ContrastSize.avatarSm], [ContrastColors.surface] (ring),
/// [ContrastTypography.labelSmall].
class ContrastAvatarGroup extends StatelessWidget {
  /// A group of [names].
  const ContrastAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.size = ContrastSize.avatarSm,
  });

  /// The people, in order.
  final List<String> names;

  /// How many show before "+n".
  final int max;

  /// Each avatar's diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = names.take(max).toList();
    final rest = names.length - shown.length;
    final step = size * 0.8;
    final count = shown.length + (rest > 0 ? 1 : 0);
    Widget ring(Widget child) => Container(
      padding: const EdgeInsets.all(ContrastStroke.strong),
      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
      child: child,
    );
    final full = size + ContrastStroke.strong * 2;
    return Semantics(
      label: names.length <= max
          ? names.join(', ')
          : '${shown.join(', ')} and $rest more',
      excludeSemantics: true,
      child: SizedBox(
        width: count == 0 ? 0 : full + step * (count - 1),
        height: full,
        child: Stack(
          children: [
            for (var i = 0; i < shown.length; i++)
              PositionedDirectional(
                start: step * i,
                child: ring(ContrastAvatar(name: shown[i], size: size)),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: ring(
                  Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surfaceInverse,
                      shape: BoxShape.circle,
                    ),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(ContrastSpace.xxs),
                        child: Text(
                          '+${ContrastFormat.number(rest)}',
                          style: context.type.labelSmall.copyWith(
                            color: c.onSurfaceInverse,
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
  }
}

/// A result header: a status icon in a solid circle, a title and a line,
/// at the top of a confirmation or result screen ("Payment complete").
///
/// Use for: the outcome of a task (success, info, warning, error) at the
/// top of a page. Don't use for: inline messages (use [ContrastNotice]) or
/// empty lists (use [ContrastEmptyState]).
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastSize.avatarLg],
/// [ContrastTypography.headlineSmall].
class ContrastResultHeader extends StatelessWidget {
  /// A result header for [status].
  const ContrastResultHeader({
    super.key,
    required this.title,
    this.message,
    this.status = ContrastStatus.success,
  });

  /// What happened.
  final String title;

  /// What it means or what comes next.
  final String? message;

  /// The outcome (icon and spoken word).
  final ContrastStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      label: status.label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: ContrastSize.avatarLg,
            height: ContrastSize.avatarLg,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.surfaceInverse,
              shape: BoxShape.circle,
            ),
            child: ContrastIcon(
              status.icon,
              size: ContrastSize.iconLg,
              color: c.onSurfaceInverse,
            ),
          ),
          ContrastSpace.gapLg,
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.type.headlineSmall,
            ),
          ),
          if (message != null) ...[
            ContrastSpace.gapSm,
            Text(
              message!,
              textAlign: TextAlign.center,
              style: context.type.bodyMedium.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// One stop in a [ContrastTimeline].
@immutable
class ContrastTimelineItem {
  /// A stop titled [title].
  const ContrastTimelineItem({
    required this.title,
    this.time,
    this.detail,
    this.done = false,
  });

  /// What happens.
  final String title;

  /// When, already formatted.
  final String? time;

  /// One supporting line.
  final String? detail;

  /// Whether it has happened (solid dot) or is upcoming (ring).
  final bool done;
}

/// A vertical timeline: dots joined by a line, each with a time, a title
/// and a detail. Done stops are solid, upcoming stops are rings — never
/// colour alone, and the state is spoken.
///
/// Use for: order tracking, an agenda, an itinerary, history. Don't use
/// for: steps the user moves through (use [ContrastStepIndicator]).
///
/// Tokens: [ContrastColors.selected], [ContrastColors.borderStrong],
/// [ContrastStroke.strong], [ContrastSize.pageDot].
class ContrastTimeline extends StatelessWidget {
  /// A timeline of [items].
  const ContrastTimeline({super.key, required this.items});

  /// The stops, in order.
  final List<ContrastTimelineItem> items;

  static const double _dot = ContrastSpace.md;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          Semantics(
            label: [
              items[i].title,
              if (items[i].time != null) items[i].time!,
              if (items[i].detail != null) items[i].detail!,
              if (items[i].done) 'done' else 'upcoming',
            ].join(', '),
            excludeSemantics: true,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: ContrastSpace.xl,
                    child: Column(
                      children: [
                        const SizedBox(height: ContrastSpace.xs),
                        Container(
                          width: _dot,
                          height: _dot,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: items[i].done ? c.selected : c.surface,
                            border: Border.all(
                              color: items[i].done
                                  ? c.selected
                                  : c.borderStrong,
                              width: ContrastStroke.strong,
                            ),
                          ),
                        ),
                        if (i < items.length - 1)
                          Expanded(
                            child: Container(
                              width: ContrastStroke.strong,
                              color: items[i].done && items[i + 1].done
                                  ? c.selected
                                  : c.borderSubtle,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ContrastSpace.gapSm,
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i < items.length - 1 ? ContrastSpace.lg : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (items[i].time != null)
                            Text(
                              items[i].time!,
                              style: t.labelMedium.tabular.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          Text(
                            items[i].title,
                            style: items[i].done
                                ? t.bodyLarge.emphasized
                                : t.bodyLarge,
                          ),
                          if (items[i].detail != null)
                            Text(
                              items[i].detail!,
                              style: t.bodySmall.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
