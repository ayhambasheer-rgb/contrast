// contrast-ignore-file: material-widget — Contrast components are built on
// these Material primitives; apps use the Contrast components instead.
import 'package:flutter/material.dart';

import '../foundations/format.dart';
import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'containers.dart';
import 'labels.dart';

/// Five read-only stars for one score: solid ink up to the score, solid
/// grey after it (no outlines — an outline star reads as a favourite to
/// tap). Fractions round down: 4.6 shows four stars.
///
/// Use for: the stars of one review or an average. Don't use for: input
/// (use [ContrastRatingInput]).
///
/// Tokens: [ContrastColors.textPrimary], [ContrastColors.borderStrong],
/// [ContrastSize.iconXs].
class ContrastStars extends StatelessWidget {
  /// Stars for [rating] out of 5.
  const ContrastStars({
    super.key,
    required this.rating,
    this.size = ContrastSize.iconXs,
  });

  /// The score out of 5 (fractions round down).
  final double rating;

  /// The size of each star.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final whole = rating.floor().clamp(0, 5);
    return Semantics(
      label: '${ContrastFormat.number(rating, decimals: 1)} out of 5 stars',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 5; i++)
            ContrastIcon(
              ContrastIcons.starFilled,
              size: size,
              color: i < whole ? c.textPrimary : c.borderStrong,
            ),
        ],
      ),
    );
  }
}

/// The small rating meta for cards and rows: a solid star, the average and
/// the review count ("★ 4.6 (1,204)").
///
/// Use for: a rating beside a title or price. Don't use for: the stars of
/// one review (use [ContrastStars]).
///
/// Tokens: [ContrastSize.iconXs], [ContrastTypography.bodyMedium],
/// [ContrastTypography.bodySmall].
class ContrastRating extends StatelessWidget {
  /// A rating of [value] from [count] reviews.
  const ContrastRating({super.key, required this.value, this.count});

  /// The average out of 5.
  final double value;

  /// The number of reviews.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final avg = ContrastFormat.number(value, decimals: 1);
    final n = count;
    return Semantics(
      label:
          '$avg out of 5${n == null ? '' : ', ${ContrastFormat.plural(n, 'review')}'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ContrastIcon(
            ContrastIcons.starFilled,
            size: ContrastSize.iconXs,
            color: c.textPrimary,
          ),
          ContrastSpace.gapXs,
          Text(avg, style: context.type.bodyMedium.emphasized.tabular),
          if (n != null) ...[
            ContrastSpace.gapXs,
            Text(
              '(${ContrastFormat.number(n)})',
              style: context.type.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// A rating summary card: the average large, its stars, the counted number
/// of reviews and, optionally, the share of reviews per star as pill bars.
///
/// Use for: the top of a reviews section or sheet. Don't use for: a rating
/// beside an item (use [ContrastRating]).
///
/// Tokens: [ContrastColors.surface], [ContrastRadius.card],
/// [ContrastTypography.headlineMedium], [ContrastSize.progressTrack],
/// [ContrastRadius.control].
class ContrastRatingSummary extends StatelessWidget {
  /// A summary of [average] from [count] reviews.
  const ContrastRatingSummary({
    super.key,
    required this.average,
    required this.count,
    this.distribution,
  });

  /// The average out of 5.
  final double average;

  /// The number of reviews.
  final int count;

  /// The share (0–1) of reviews per star: index 0 = 5 stars … 4 = 1 star.
  final List<double>? distribution;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final dist = distribution;
    final summary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: ContrastFormat.number(average, decimals: 1),
                style: t.headlineMedium.emphasized.tabular,
              ),
              TextSpan(
                text: ' / 5',
                style: t.labelLarge.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ContrastStars(rating: average, size: ContrastSize.iconSm),
        ),
        ContrastSpace.gapXs,
        Text(
          ContrastFormat.plural(count, 'review'),
          style: t.bodySmall.copyWith(color: c.textSecondary),
        ),
      ],
    );
    return ContrastCard(
      child: Row(
        children: [
          Flexible(flex: 2, child: summary),
          if (dist != null) ...[
            ContrastSpace.gapXl,
            Expanded(
              flex: 3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 5 && i < dist.length; i++)
                    Semantics(
                      label:
                          '${5 - i} stars, ${ContrastFormat.percent(dist[i])}',
                      excludeSemantics: true,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: ContrastSpace.xxs,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: ContrastSize.iconXs,
                              child: Text(
                                '${5 - i}',
                                style: t.labelMedium.tabular.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ),
                            ContrastSpace.gapXs,
                            Expanded(
                              child: ClipRRect(
                                borderRadius: ContrastRadius.controlAll,
                                child: LinearProgressIndicator(
                                  value: dist[i].clamp(0, 1),
                                  minHeight: ContrastSize.progressTrack,
                                  color: c.textPrimary,
                                  backgroundColor: c.surfaceMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One review: avatar, name, stars and date, then the text — two lines with
/// a "More" link that appears only when the text is longer than that.
///
/// Use for: a customer review in a list, a sheet or a rail. Don't use for:
/// short quotes or testimonials (use a [ContrastCard] with text).
///
/// Tokens: [ContrastRadius.card], [ContrastTypography.titleSmall],
/// [ContrastTypography.bodyMedium], [ContrastSize.avatarSm].
class ContrastReviewCard extends StatefulWidget {
  /// A review by [name].
  const ContrastReviewCard({
    super.key,
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
    this.avatar,
    this.collapsedLines = 2,
    this.moreLabel = 'More',
    this.lessLabel = 'Less',
  });

  /// The reviewer's name.
  final String name;

  /// When it was written, already formatted ([ContrastFormat.date]).
  final String date;

  /// The score out of 5.
  final double rating;

  /// The review text.
  final String text;

  /// An optional photo of the reviewer.
  final ImageProvider? avatar;

  /// How many lines show before "More".
  final int collapsedLines;

  /// The expand link label.
  final String moreLabel;

  /// The collapse link label.
  final String lessLabel;

  @override
  State<ContrastReviewCard> createState() => _ContrastReviewCardState();
}

class _ContrastReviewCardState extends State<ContrastReviewCard> {
  bool _expanded = false;

  bool _overflows(BuildContext context, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      maxLines: widget.collapsedLines,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final cut = painter.didExceedMaxLines;
    painter.dispose();
    return cut;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.type;
    final style = t.bodyMedium.copyWith(color: c.textPrimary);
    return ContrastCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ContrastAvatar(
                name: widget.name,
                image: widget.avatar,
                size: ContrastSize.avatarSm,
              ),
              ContrastSpace.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall,
                    ),
                    Wrap(
                      spacing: ContrastSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ContrastStars(rating: widget.rating),
                        Text(
                          widget.date,
                          style: t.bodySmall.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          ContrastSpace.gapMd,
          LayoutBuilder(
            builder: (context, box) {
              final long = _overflows(context, style, box.maxWidth);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.text,
                    style: style,
                    maxLines: _expanded || !long ? null : widget.collapsedLines,
                    overflow: _expanded || !long
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                  ),
                  if (long)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: ContrastSpace.xs,
                      ),
                      child: TextButton(
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsetsDirectional.symmetric(
                              horizontal: ContrastSpace.sm,
                            ),
                          ),
                        ),
                        onPressed: () => setState(() => _expanded = !_expanded),
                        child: Text(
                          _expanded ? widget.lessLabel : widget.moreLabel,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Five tappable solid stars with a visible, spoken label for the chosen
/// score: ink up to the choice, grey after it. Each star has a 48dp target.
///
/// Use for: rating an order, a product, a person. Don't use for: showing a
/// rating (use [ContrastStars]).
///
/// Tokens: [ContrastSize.iconLg], [ContrastSize.minTouch],
/// [ContrastColors.textPrimary], [ContrastColors.borderStrong],
/// [ContrastTypography.labelLarge].
class ContrastRatingInput extends StatelessWidget {
  /// A rating input showing [value] (0 = not rated yet).
  const ContrastRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.labels = defaultLabels,
    this.prompt = 'Tap to rate',
  });

  /// The chosen score, 0–5 (0 = none yet).
  final int value;

  /// Called with the new score. Null disables the input.
  final ValueChanged<int>? onChanged;

  /// Words for 1–5 (index 0 unused).
  final List<String> labels;

  /// Shown before a score is chosen.
  final String prompt;

  /// The default words for each score.
  static const defaultLabels = [
    '',
    'Poor',
    'Fair',
    'Good',
    'Very good',
    'Excellent',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final change = onChanged;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Semantics(
                button: true,
                selected: i == value,
                enabled: change != null,
                label: '$i of 5, ${labels[i]}',
                excludeSemantics: true,
                onTap: change == null ? null : () => change(i),
                child: InkResponse(
                  onTap: change == null ? null : () => change(i),
                  radius: ContrastSize.minTouch / 2,
                  child: SizedBox.square(
                    dimension: ContrastSize.minTouch,
                    child: Center(
                      child: ContrastIcon(
                        ContrastIcons.starFilled,
                        size: ContrastSize.iconLg,
                        color: i <= value ? c.textPrimary : c.borderStrong,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        ContrastSpace.gapXs,
        Semantics(
          liveRegion: true,
          child: Text(
            value == 0 ? prompt : labels[value],
            style: context.type.labelLarge.copyWith(
              color: value == 0 ? c.textSecondary : c.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
