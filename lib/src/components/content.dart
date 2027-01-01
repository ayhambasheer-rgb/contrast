// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../foundations/surface.dart';
import '../foundations/tappable.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'containers.dart';
import 'labels.dart';
import 'selection.dart';

/// A price, with an optional struck-through original and a unit.
///
/// Use for: prices on cards, rows and the checkout footer. Format amounts
/// with [ContrastFormat.currency] (bidi-isolated) before passing them.
/// Don't use for: totals in a receipt (use [ContrastTicketLines]).
///
/// A discount is shown by the struck original and a "Was …" reading for
/// screen readers — never by colour.
///
/// Tokens: [ContrastTypography.labelLarge], [ContrastTypography.titleLarge]
/// ([large]), [ContrastTypography.bodySmall].
class ContrastPrice extends StatelessWidget {
  /// A price reading [amount].
  const ContrastPrice({
    super.key,
    required this.amount,
    this.original,
    this.unit,
    this.from,
    this.large = false,
  });

  /// The price now, formatted.
  final String amount;

  /// The price before a discount, formatted; drawn struck through.
  final String? original;

  /// After the amount ("/ month", "per person").
  final String? unit;

  /// A word before the amount when it is the lowest of several ("from").
  final String? from;

  /// Title-large instead of title-medium (the checkout footer).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      label: [
        if (from != null) from!,
        amount,
        if (unit != null) unit!,
        if (original != null) 'was $original',
      ].join(' '),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: ContrastSpace.sm,
        children: [
          if (from != null)
            Text(from!, style: t.bodySmall.copyWith(color: c.textSecondary)),
          Text(
            amount,
            style: (large ? t.titleLarge : t.labelLarge.emphasized).tabular,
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

/// The sticky checkout footer: the total on one line (label, then the price),
/// a full-width primary button under it and an optional text action; a
/// hairline on top and the bottom safe area below.
///
/// Use for: the one action that completes a screen (Pay, Book, Continue)
/// with its total. Put it in `Scaffold(bottomNavigationBar:)`. Don't use
/// with a [ContrastBottomNav] on the same screen. On a product or detail
/// page, use the floating [ContrastActionBar] instead.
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
    final t = context.type;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.borderSubtle)),
      ),
      child: ContrastSurfaceScope(
        filled: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            ContrastSpace.lg,
            ContrastSpace.md,
            ContrastSpace.lg,
            ContrastSpace.sm + bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (total != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    bottom: ContrastSpace.md,
                  ),
                  child: MergeSemantics(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: ContrastSpace.md,
                      children: [
                        Text(totalLabel ?? 'Total', style: t.labelLarge),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: ContrastSpace.sm,
                          children: [
                            if (original != null)
                              Text(
                                original!,
                                semanticsLabel: 'was $original',
                                style: t.bodySmall.tabular.copyWith(
                                  color: c.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: c.textSecondary,
                                ),
                              ),
                            Text(
                              total!,
                              style: t.titleMedium.emphasized.tabular,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ContrastButton(
                label: actionLabel,
                onPressed: onAction,
                loading: loading,
                expand: true,
              ),
              if (secondaryLabel != null)
                Center(
                  child: ContrastButton(
                    label: secondaryLabel!,
                    variant: ContrastButtonVariant.tertiary,
                    onPressed: onSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One fact about a thing: an icon, a small label and the value under it.
///
/// Use for: details on a confirmation, an order, a profile (when, where,
/// who). Don't use for: amounts in a summary (use [ContrastSummaryRow]) or
/// plain navigation rows (use [ContrastListTile]).
///
/// With [onTap] the row opens something and ends in a chevron; [card] puts
/// it on its own white surface.
///
/// Tokens: [ContrastTypography.bodySmall] (label),
/// [ContrastTypography.labelLarge] (value), [ContrastSize.iconMd],
/// [ContrastRadius.container].
class ContrastInfoRow extends StatelessWidget {
  /// A row: [label] over [value].
  const ContrastInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.onTap,
    this.card = false,
  });

  /// What the fact is.
  final String label;

  /// The fact.
  final String value;

  /// An optional leading icon.
  final ContrastIconData? icon;

  /// Opens the thing it names (a map, a calendar).
  final VoidCallback? onTap;

  /// Draws the row on its own white surface.
  final bool card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final row = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: card ? ContrastSpace.lg : 0,
        vertical: ContrastSpace.md,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            ContrastIcon(icon!, color: c.textSecondary),
            ContrastSpace.gapMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: t.bodySmall.copyWith(color: c.textSecondary),
                ),
                Text(value, style: t.labelLarge),
              ],
            ),
          ),
          if (onTap != null)
            ContrastIcon(ContrastIcons.chevronForward, color: c.textSecondary),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: '$label: $value',
      onTap: onTap,
      excludeSemantics: true,
      child: !card && onTap == null
          ? row
          : ContrastFocusHost(
              shape: ContrastShape.container,
              builder: (context, node) => Material(
                color: card ? c.surface : Colors.transparent,
                shape: ContrastShape.container,
                clipBehavior: Clip.antiAlias,
                // contrast-ignore: raw-gesture — semantics are set above.
                child: InkWell(focusNode: node, onTap: onTap, child: row),
              ),
            ),
    );
  }
}

/// One line of a summary: a label on the start side, its value on the end.
///
/// Use for: prices in a basket or receipt, key–value details. Don't use for:
/// facts with an icon (use [ContrastInfoRow]).
///
/// Long values wrap within 60% of the row; short ones stay at the edge. The
/// total is [emphasized].
///
/// Tokens: [ContrastTypography.bodyMedium], [ContrastTypography.titleMedium]
/// (total), [ContrastSpace.xs].
class ContrastSummaryRow extends StatelessWidget {
  /// A line reading [label] … [value].
  const ContrastSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.emphasized = false,
  });

  /// What the line is.
  final String label;

  /// Its value, already formatted.
  final String value;

  /// A small line under the label.
  final String? caption;

  /// The total: a heavier label and a larger, bold value.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Semantics(
      container: true,
      label: ['$label: $value', ?caption].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ContrastSpace.xs),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: emphasized ? t.labelLarge : t.bodyMedium,
                    ),
                    if (caption != null)
                      Text(
                        caption!,
                        style: t.bodySmall.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              ContrastSpace.gapMd,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: (emphasized ? t.titleMedium.emphasized : t.bodyMedium)
                      .tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card of key–value rows with an optional title and an Edit action.
///
/// Use for: order details, account facts, the review step of a flow. Don't
/// use for: comparisons across records (use [ContrastTable]).
///
/// Anatomy: a 48dp title row with an optional Edit, one
/// [ContrastSummaryRow] per fact, and an optional [footer] under a hairline.
///
/// Tokens: [ContrastRadius.card], [ContrastTypography.titleMedium],
/// [ContrastTypography.bodyMedium], [ContrastSpace.lg].
class ContrastKeyValueCard extends StatelessWidget {
  /// A card of [rows].
  const ContrastKeyValueCard({
    super.key,
    required this.rows,
    this.title,
    this.onEdit,
    this.editLabel = 'Edit',
    this.footer,
  });

  /// The facts, in order, as `(label, value)`.
  final List<(String label, String value)> rows;

  /// An optional card title.
  final String? title;

  /// Goes back to change these facts.
  final VoidCallback? onEdit;

  /// The label of the edit action.
  final String editLabel;

  /// A widget under a hairline: the total, a note.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => ContrastCard(
    padding: const EdgeInsets.symmetric(
      horizontal: ContrastSpace.lg,
      vertical: ContrastSpace.md,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || onEdit != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: ContrastSize.minTouch),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title ?? '',
                      style: context.type.titleMedium.emphasized,
                    ),
                  ),
                ),
                if (onEdit != null)
                  ContrastButton(
                    label: editLabel,
                    semanticLabel: title == null
                        ? editLabel
                        : '$editLabel: $title',
                    variant: ContrastButtonVariant.tertiary,
                    onPressed: onEdit,
                  ),
              ],
            ),
          ),
        for (final (k, v) in rows) ContrastSummaryRow(label: k, value: v),
        if (footer != null) ...[
          const Divider(height: ContrastSpace.xl),
          footer!,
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
    this.max = 3,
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
    // A fifth under the next one: any more and it would cover the initials.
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
                      color: c.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(ContrastSpace.xxs),
                        child: Text(
                          '+${ContrastFormat.number(rest)}',
                          style: context.type.labelMedium.copyWith(
                            color: c.textPrimary,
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
/// The mark settles into place once (still under reduce motion).
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastSize.statusMark],
/// [ContrastSize.iconMark], [ContrastTypography.headlineMedium].
class ContrastResultHeader extends StatelessWidget {
  /// A result header for [status].
  const ContrastResultHeader({
    super.key,
    required this.title,
    this.message,
    this.reference,
    this.status = ContrastStatus.success,
  });

  /// What happened.
  final String title;

  /// What it means or what comes next.
  final String? message;

  /// A number to keep, as `(label, value)`: ("Order number", "#1042").
  final (String label, String value)? reference;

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
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: ContrastMotion.of(context, ContrastMotion.slow),
            curve: ContrastMotion.enter,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: ContrastSize.statusMark,
              height: ContrastSize.statusMark,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.surfaceInverse,
                shape: BoxShape.circle,
              ),
              child: ContrastIcon(
                // The circle is the mark: success needs only its tick.
                status == ContrastStatus.success
                    ? ContrastIcons.check
                    : status.icon,
                size: ContrastSize.iconMark,
                color: c.onSurfaceInverse,
              ),
            ),
          ),
          ContrastSpace.gapLg,
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.type.headlineMedium,
            ),
          ),
          if (reference case (final label, final value)) ...[
            ContrastSpace.gapXs,
            Text.rich(
              TextSpan(
                text: '$label  ',
                style: context.type.bodyMedium.copyWith(color: c.textSecondary),
                children: [
                  TextSpan(
                    text: ContrastFormat.isolate(value),
                    style: context.type.labelLarge.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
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
/// [ContrastStroke.strong], [ContrastTypography.labelLarge].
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
                                ? t.labelLarge.emphasized
                                : t.labelLarge,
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

/// One fact in a [ContrastFactsGrid].
@immutable
class ContrastFact {
  /// A fact: [value] named by [label].
  const ContrastFact({
    required this.icon,
    required this.value,
    required this.label,
  });

  /// Names the fact at a glance.
  final ContrastIconData icon;

  /// The fact ("3 h").
  final String value;

  /// What it measures ("Duration").
  final String label;
}

/// Key facts as equal tiles, three to a row.
///
/// Use for: the three or six things people check first on a detail page
/// (duration, size, distance). Don't use for: long values (use
/// [ContrastInfoRow]) or prices (use [ContrastSummaryRow]).
///
/// Each tile is an icon over its value and label on a neutral fill; every
/// row takes one height, also when a value wraps.
///
/// Tokens: [ContrastColors.surfaceMuted], [ContrastRadius.container],
/// [ContrastTypography.labelLarge], [ContrastTypography.bodySmall].
class ContrastFactsGrid extends StatelessWidget {
  /// A grid of [facts].
  const ContrastFactsGrid({super.key, required this.facts});

  /// The facts, in order.
  final List<ContrastFact> facts;

  static const int _columns = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var r = 0; r < facts.length; r += _columns) ...[
        if (r > 0) ContrastSpace.gapSm,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = r; i < r + _columns; i++) ...[
                if (i > r) ContrastSpace.gapSm,
                Expanded(
                  child: i < facts.length
                      ? _tile(context, facts[i])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );

  Widget _tile(BuildContext context, ContrastFact fact) {
    final c = context.colors;
    final t = context.type;
    return Semantics(
      container: true,
      label: '${fact.label}: ${fact.value}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: ContrastSpace.lg,
          horizontal: ContrastSpace.sm,
        ),
        decoration: BoxDecoration(
          color: ContrastSurfaceScope.fieldFill(context),
          borderRadius: ContrastRadius.containerAll,
        ),
        child: Column(
          children: [
            ContrastIcon(fact.icon),
            ContrastSpace.gapSm,
            Text(fact.value, textAlign: TextAlign.center, style: t.labelLarge),
            Text(
              fact.label,
              textAlign: TextAlign.center,
              style: t.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// A share of a whole: a label, a bar and its reading.
///
/// Use for: the split of ratings, a fit or match score, usage. Don't use
/// for: progress of a task (use [ContrastProgressBar]) or a level out of a
/// few named steps (use [ContrastLevelMeter]).
///
/// Tokens: [ContrastSize.meterTrack], [ContrastColors.selected],
/// [ContrastColors.borderSubtle], [ContrastTypography.labelLarge].
class ContrastMeterRow extends StatelessWidget {
  /// A bar filled to [value].
  const ContrastMeterRow({
    super.key,
    required this.label,
    required this.value,
    this.reading,
    this.showReading = true,
    this.labelWidth,
    this.semanticLabel,
  });

  /// What is measured.
  final String label;

  /// The share, 0 to 1.
  final double value;

  /// The reading after the bar; the percentage by default.
  final String? reading;

  /// Whether the reading is drawn. Screen readers always hear it.
  final bool showReading;

  /// A fixed label width, so a stack of meters lines up.
  final double? labelWidth;

  /// What screen readers hear in place of [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final v = value.clamp(0.0, 1.0);
    final figure = reading ?? ContrastFormat.percent(v);
    final name = Text(label, style: t.labelLarge.tabular);
    return Semantics(
      container: true,
      label: semanticLabel ?? label,
      value: figure,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ContrastSpace.xxs),
        child: Row(
          children: [
            if (labelWidth == null)
              Flexible(child: name)
            else
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: labelWidth!),
                child: name,
              ),
            ContrastSpace.gapSm,
            Expanded(
              flex: labelWidth == null ? 2 : 1,
              child: ClipRRect(
                borderRadius: ContrastRadius.controlAll,
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: ContrastSize.meterTrack,
                  color: c.selected,
                  backgroundColor: c.borderSubtle,
                ),
              ),
            ),
            if (showReading) ...[
              ContrastSpace.gapSm,
              Text(
                figure,
                style: t.labelLarge.tabular.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A level out of a few named steps: difficulty, spice, firmness.
///
/// Use for: a scale people know by name ("Easy" to "Hard"). Don't use for:
/// percentages (use [ContrastMeterRow]) or steps in a flow (use
/// [ContrastStepIndicator]).
///
/// The level is written out, so it is never carried by the bars alone.
///
/// Tokens: [ContrastSize.meterTrack], [ContrastColors.selected],
/// [ContrastColors.borderSubtle], [ContrastTypography.labelLarge].
class ContrastLevelMeter extends StatelessWidget {
  /// [label] at [level] (from 1) of [levels].
  const ContrastLevelMeter({
    super.key,
    required this.label,
    required this.level,
    required this.levels,
    this.note,
    this.icon,
  });

  /// What is rated.
  final String label;

  /// The level, from 1 to the number of [levels].
  final int level;

  /// The names, lowest first.
  final List<String> levels;

  /// One line that explains the level.
  final String? note;

  /// An optional leading icon.
  final ContrastIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final quiet = t.bodySmall.copyWith(color: c.textSecondary);
    return Semantics(
      container: true,
      label: [
        '$label: ${levels[level - 1]}, $level of ${levels.length}',
        ?note,
      ].join('. '),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                ContrastIcon(icon!, size: ContrastSize.iconSm),
                ContrastSpace.gapSm,
              ],
              Expanded(child: Text(label, style: quiet)),
              Text(levels[level - 1], style: t.labelLarge),
            ],
          ),
          ContrastSpace.gapXs,
          Row(
            children: [
              for (var i = 0; i < levels.length; i++) ...[
                if (i > 0) ContrastSpace.gapXs,
                Expanded(
                  child: Container(
                    height: ContrastSize.meterTrack,
                    decoration: ShapeDecoration(
                      color: i < level ? c.selected : c.borderSubtle,
                      shape: ContrastShape.pill,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (note != null) ...[ContrastSpace.gapXs, Text(note!, style: quiet)],
        ],
      ),
    );
  }
}

/// What is included and what is not, as ticked and crossed lines.
///
/// Use for: what a price or plan covers. Don't use for: tasks (use
/// [ContrastChecklistItem]) or comparing plans side by side (use
/// [ContrastTable]).
///
/// The mark, the ink and the spoken word all say which is which.
///
/// Tokens: [ContrastColors.surfaceInverse], [ContrastColors.surfaceMuted],
/// [ContrastSize.iconSm], [ContrastSize.iconXxs],
/// [ContrastTypography.bodyMedium].
class ContrastInclusionList extends StatelessWidget {
  /// Ticks [included] and crosses [excluded].
  const ContrastInclusionList({
    super.key,
    required this.included,
    this.excluded = const [],
    this.title = 'Included',
    this.excludedTitle = 'Not included',
  });

  /// What is covered.
  final List<String> included;

  /// What is not.
  final List<String> excluded;

  /// The heading over [included].
  final String title;

  /// The heading over [excluded].
  final String excludedTitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    Widget heading(String text) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: ContrastSpace.md),
      child: Semantics(
        header: true,
        child: Text(text, style: t.titleMedium.emphasized),
      ),
    );
    Widget line(String text, {required bool yes}) => Semantics(
      container: true,
      label: '${yes ? title : excludedTitle}: $text',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: ContrastSize.iconSm,
            height: ContrastSize.iconSm,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: yes
                  ? c.surfaceInverse
                  : ContrastSurfaceScope.fieldFill(context),
              shape: BoxShape.circle,
            ),
            child: ContrastIcon(
              yes ? ContrastIcons.check : ContrastIcons.close,
              size: ContrastSize.iconXxs,
              color: yes ? c.onSurfaceInverse : c.textSecondary,
            ),
          ),
          ContrastSpace.gapSm,
          Expanded(
            child: Text(
              text,
              style: t.bodyMedium.copyWith(
                color: yes ? c.textPrimary : c.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(title),
        for (var i = 0; i < included.length; i++) ...[
          if (i > 0) ContrastSpace.gapSm,
          line(included[i], yes: true),
        ],
        if (excluded.isNotEmpty) ...[
          ContrastSpace.gapLg,
          heading(excludedTitle),
          for (var i = 0; i < excluded.length; i++) ...[
            if (i > 0) ContrastSpace.gapSm,
            line(excluded[i], yes: false),
          ],
        ],
      ],
    );
  }
}

/// One line of a basket: a thumbnail, the product, its price and a stepper.
///
/// Use for: the basket and the order review. Don't use for: browsing (use a
/// [ContrastCard] or [ContrastListTile]).
///
/// The minus at one is a bin: that tap collapses the line for 200ms, taking
/// no more taps, then calls [onRemove]; there is no separate delete button.
///
/// Tokens: [ContrastSize.thumbLg], [ContrastRadius.container],
/// [ContrastTypography.labelLarge], [ContrastMotion.quick].
class ContrastCartLine extends StatefulWidget {
  /// A basket line for [title].
  const ContrastCartLine({
    super.key,
    required this.title,
    required this.price,
    required this.quantity,
    required this.onQuantity,
    required this.onRemove,
    this.image,
    this.icon = ContrastIcons.image,
    this.variant,
    this.original,
    this.maxQuantity = 9,
  });

  /// The product.
  final String title;

  /// The line's price for this [quantity], already formatted.
  final String price;

  /// How many.
  final int quantity;

  /// Called with the new quantity (never 0).
  final ValueChanged<int> onQuantity;

  /// Called once the line has collapsed.
  final VoidCallback onRemove;

  /// The product photo.
  final ImageProvider? image;

  /// The glyph shown without an [image].
  final ContrastIconData icon;

  /// The chosen option ("Large, black").
  final String? variant;

  /// The struck price before a discount.
  final String? original;

  /// The most one line allows.
  final int maxQuantity;

  @override
  State<ContrastCartLine> createState() => _ContrastCartLineState();
}

class _ContrastCartLineState extends State<ContrastCartLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: ContrastMotion.quick,
    value: 1,
  );
  bool _removing = false;
  bool _reported = false;

  @override
  void didUpdateWidget(ContrastCartLine old) {
    super.didUpdateWidget(old);
    // In a list without keys this state is handed the next line once the
    // removal went out: show that one whole.
    if (_reported) {
      _reported = false;
      _removing = false;
      _shown.value = 1;
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    if (_removing) return;
    setState(() => _removing = true);
    if (!ContrastMotion.reduced(context)) {
      await _shown.animateTo(0, curve: ContrastMotion.exit);
    }
    if (!mounted) return;
    _reported = true;
    widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final w = widget;
    return IgnorePointer(
      ignoring: _removing,
      child: FadeTransition(
        opacity: _shown,
        child: SizeTransition(
          sizeFactor: _shown,
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ContrastSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: ContrastSize.thumbLg,
                  height: ContrastSize.thumbLg,
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ContrastSurfaceScope.fieldFill(context),
                    borderRadius: ContrastRadius.containerAll,
                  ),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: ContrastRadius.containerAll,
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: w.image == null
                      ? ContrastIcon(w.icon, color: c.textSecondary)
                      : Image(
                          image: w.image!,
                          width: ContrastSize.thumbLg,
                          height: ContrastSize.thumbLg,
                          fit: BoxFit.cover,
                          excludeFromSemantics: true,
                        ),
                ),
                ContrastSpace.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelLarge,
                      ),
                      if (w.variant != null)
                        Text(
                          w.variant!,
                          style: t.bodySmall.copyWith(color: c.textSecondary),
                        ),
                      ContrastSpace.gapXs,
                      Row(
                        children: [
                          Expanded(
                            child: ContrastPrice(
                              amount: w.price,
                              original: w.original,
                            ),
                          ),
                          ContrastQuantityStepper(
                            value: w.quantity,
                            max: w.maxQuantity,
                            semanticLabel: w.title,
                            onChanged: (q) =>
                                q == 0 ? _remove() : w.onQuantity(q),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
