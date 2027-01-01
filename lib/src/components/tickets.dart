import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../foundations/icons.dart';
import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';
import 'buttons.dart';
import 'labels.dart';

/// Ticket geometry, shared by [ContrastTicket] and [ContrastStubTicket].
abstract final class ContrastTicketMetrics {
  /// The radius of the round notches cut into the sides; the dashed tear
  /// line runs between their centres.
  static const double notch = 10;

  /// Inner padding of every ticket part: a little roomier than a card.
  static const double inset = ContrastSpace.xl;

  /// The dash and the gap of the tear line.
  static const double dash = 4;

  /// The code mark on a tall ticket's stub.
  static const double codeSize = 72;

  /// The code mark on a side stub.
  static const double stubCodeSize = 56;
}

/// A ticket: something people keep or show (a pass, an order receipt, a
/// voucher). Two parts on one [ContrastColors.surface] shape with a
/// hairline rim: the [top] says what it is, the [stub] holds the code or
/// the total. Between them a dashed tear line runs from two round notches
/// cut into the sides. Card corners, no shadow.
///
/// Use for: things to keep or show. Don't use for: browsing (use
/// [ContrastCard]).
///
/// Tokens: [ContrastRadius.card], [ContrastColors.surface],
/// [ContrastColors.borderSubtle], [ContrastTicketMetrics].
class ContrastTicket extends StatelessWidget {
  /// A ticket with a [top] and a [stub].
  const ContrastTicket({
    super.key,
    required this.top,
    required this.stub,
    this.onTap,
    this.semanticLabel,
    this.topPadding = const EdgeInsets.all(ContrastTicketMetrics.inset),
    this.stubPadding = const EdgeInsets.all(ContrastTicketMetrics.inset),
  });

  /// What it is: header, route, facts.
  final Widget top;

  /// The code or total.
  final Widget stub;

  /// Opens the ticket. Null makes it read-only.
  final VoidCallback? onTap;

  /// What screen readers announce for the whole ticket.
  final String? semanticLabel;

  /// Padding of the top part (zero lets media run to the edges).
  final EdgeInsets topPadding;

  /// Padding of the stub.
  final EdgeInsets stubPadding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget part(Widget child, bool top, EdgeInsets padding) => CustomPaint(
      painter: _PartPainter(
        fill: c.surface,
        stroke: c.borderSubtle,
        notchBottom: top,
      ),
      child: ClipPath(
        clipper: _PartClipper(notchBottom: top),
        child: Padding(padding: padding, child: child),
      ),
    );
    final ticket = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        part(top, true, topPadding),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ContrastTicketMetrics.notch,
          ),
          child: ColoredBox(
            color: c.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.sm),
              child: CustomPaint(
                key: const ValueKey('ticket-tear'),
                size: const Size(double.infinity, ContrastStroke.hairline),
                painter: _Dashes(c.borderStrong, Axis.horizontal),
              ),
            ),
          ),
        ),
        part(stub, false, stubPadding),
      ],
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: onTap == null ? ticket : _Pressable(onTap: onTap!, child: ticket),
    );
  }
}

/// The outline of one ticket part: card corners on its outer edge and a
/// half notch at each end of the torn edge.
Path ticketPartPath(Size s, {required bool notchBottom, bool closed = true}) {
  const r = ContrastRadius.card, n = ContrastTicketMetrics.notch;
  final w = s.width, h = s.height;
  final p = Path();
  if (notchBottom) {
    p
      ..moveTo(n, h)
      ..arcToPoint(
        Offset(0, h - n),
        radius: const Radius.circular(n),
        clockwise: false,
      )
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: const Radius.circular(r))
      ..lineTo(w, h - n)
      ..arcToPoint(
        Offset(w - n, h),
        radius: const Radius.circular(n),
        clockwise: false,
      );
  } else {
    p
      ..moveTo(w - n, 0)
      ..arcToPoint(
        Offset(w, n),
        radius: const Radius.circular(n),
        clockwise: false,
      )
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: const Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: const Radius.circular(r))
      ..lineTo(0, n)
      ..arcToPoint(
        const Offset(n, 0),
        radius: const Radius.circular(n),
        clockwise: false,
      );
  }
  if (closed) p.close();
  return p;
}

class _PartClipper extends CustomClipper<Path> {
  const _PartClipper({required this.notchBottom});
  final bool notchBottom;
  @override
  Path getClip(Size size) => ticketPartPath(size, notchBottom: notchBottom);
  @override
  bool shouldReclip(_PartClipper old) => old.notchBottom != notchBottom;
}

class _PartPainter extends CustomPainter {
  const _PartPainter({
    required this.fill,
    required this.stroke,
    required this.notchBottom,
  });
  final Color fill, stroke;
  final bool notchBottom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        ticketPartPath(size, notchBottom: notchBottom),
        Paint()..color = fill,
      )
      ..drawPath(
        ticketPartPath(size, notchBottom: notchBottom, closed: false),
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = ContrastStroke.hairline,
      );
  }

  @override
  bool shouldRepaint(_PartPainter old) =>
      old.fill != fill ||
      old.stroke != stroke ||
      old.notchBottom != notchBottom;
}

class _Dashes extends CustomPainter {
  const _Dashes(this.color, this.axis);
  final Color color;
  final Axis axis;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = ContrastStroke.hairline;
    const d = ContrastTicketMetrics.dash;
    final length = axis == Axis.horizontal ? size.width : size.height;
    for (var x = 0.0; x < length; x += d * 2) {
      final e = math.min(x + d, length);
      if (axis == Axis.horizontal) {
        canvas.drawLine(Offset(x, 0), Offset(e, 0), p);
      } else {
        canvas.drawLine(Offset(0, x), Offset(0, e), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color || old.axis != axis;
}

/// The ticket's first block: an optional status tag, the title (two lines
/// at most) and one quiet line.
///
/// Tokens: [ContrastTypography.titleMedium], [ContrastTypography.bodySmall].
class ContrastTicketHeader extends StatelessWidget {
  /// A header reading [title].
  const ContrastTicketHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
    this.statusVariant = ContrastTagVariant.strong,
  });

  /// What it is ("Order #1042", "Annual pass").
  final String title;

  /// One supporting line.
  final String? subtitle;

  /// A short status ("Confirmed", "Used").
  final String? status;

  /// The status tag's emphasis.
  final ContrastTagVariant statusVariant;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status != null) ...[
            ContrastTag(label: status!, variant: statusVariant),
            ContrastSpace.gapSm,
          ],
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.type.titleMedium.emphasized,
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: ContrastSpace.xxs),
              child: Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.bodySmall.copyWith(color: c.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// From and to: the two ends large with an optional detail under each, an
/// icon exactly in the middle and dotted lines from each end to it. The
/// start is on the reading start (mirrors in RTL).
///
/// Use for: two-point journeys or transfers on a ticket (a route, a
/// shipment, a money transfer). Don't use for: more than two stops (use
/// [ContrastTimeline]).
///
/// Tokens: [ContrastTypography.titleLarge], [ContrastTypography.bodySmall],
/// [ContrastSize.iconSm].
class ContrastTicketRoute extends StatelessWidget {
  /// A route from [from] to [to].
  const ContrastTicketRoute({
    super.key,
    required this.from,
    required this.to,
    this.fromDetail,
    this.toDetail,
    this.middle,
    this.icon = ContrastIcons.route,
    this.fromLabel = 'From',
    this.toLabel = 'To',
  });

  /// The start.
  final String from;

  /// The end.
  final String to;

  /// A line under the start (a time, a date).
  final String? fromDetail;

  /// A line under the end.
  final String? toDetail;

  /// A short line under the icon (a duration).
  final String? middle;

  /// The icon in the middle.
  final ContrastIconData icon;

  /// The spoken word for the start.
  final String fromLabel;

  /// The spoken word for the end.
  final String toLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget end(String place, String? detail) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Two words wrap; one long word shrinks instead of breaking inside.
        if (place.trim().contains(' '))
          Text(
            place,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.type.titleLarge.emphasized,
          )
        else
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              place,
              maxLines: 1,
              style: context.type.titleLarge.emphasized,
            ),
          ),
        if (detail != null)
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.type.bodySmall.copyWith(color: c.textSecondary),
          ),
      ],
    );
    final dots = Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ContrastSpace.sm,
          ContrastSpace.md + ContrastSpace.xxs,
          ContrastSpace.sm,
          0,
        ),
        child: CustomPaint(
          size: const Size(double.infinity, ContrastStroke.strong),
          painter: _Dots(c.borderStrong),
        ),
      ),
    );
    return Semantics(
      label:
          '$fromLabel $from${fromDetail == null ? '' : ', $fromDetail'}, '
          '$toLabel $to${toDetail == null ? '' : ', $toDetail'}'
          '${middle == null ? '' : ', $middle'}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final half = (box.maxWidth - ContrastSize.iconButton) / 2;
          Widget capped(Widget w) => ConstrainedBox(
            constraints: BoxConstraints(maxWidth: math.max(0, half * 0.8)),
            child: w,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(flex: 4, child: capped(end(from, fromDetail))),
                    dots,
                  ],
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: ContrastSpace.xs),
                  ContrastIcon(icon, size: ContrastSize.iconSm),
                  if (middle != null)
                    Text(
                      middle!,
                      style: context.type.labelMedium.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    dots,
                    Flexible(flex: 4, child: capped(end(to, toDetail))),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Dots extends CustomPainter {
  const _Dots(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 2.0; x < size.width; x += 6) {
      canvas.drawCircle(Offset(x, size.height / 2), 1, p);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}

/// Label-over-value pairs in equal columns across the full width (three by
/// default): date, seats, amount.
///
/// Tokens: [ContrastTypography.labelMedium], [ContrastTypography.titleSmall].
class ContrastTicketFacts extends StatelessWidget {
  /// Facts as (label, value) pairs.
  const ContrastTicketFacts({super.key, required this.facts, this.columns = 3});

  /// The (label, value) pairs.
  final List<(String label, String value)> facts;

  /// Columns per row.
  final int columns;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget cell((String, String) f) => Semantics(
      label: '${f.$1}: ${f.$2}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.$1,
            style: context.type.labelMedium.copyWith(color: c.textSecondary),
          ),
          Text(f.$2, style: context.type.titleSmall.emphasized),
        ],
      ),
    );
    return Column(
      children: [
        for (var k = 0; k < facts.length; k += columns) ...[
          if (k > 0) ContrastSpace.gapMd,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = k; i < k + columns; i++) ...[
                if (i > k) ContrastSpace.gapMd,
                Expanded(
                  child: i < facts.length
                      ? cell(facts[i])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

/// A receipt's lines (what, amount) and an optional bold total.
///
/// Tokens: [ContrastTypography.bodyMedium], [ContrastTypography.titleLarge].
class ContrastTicketLines extends StatelessWidget {
  /// Receipt [lines].
  const ContrastTicketLines({
    super.key,
    required this.lines,
    this.totalLabel = 'Total',
    this.total,
  });

  /// The (label, amount) pairs; amounts already formatted.
  final List<(String label, String amount)> lines;

  /// The total's label.
  final String totalLabel;

  /// The total, already formatted.
  final String? total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        for (final (label, amount) in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: ContrastSpace.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context.type.bodyMedium.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
                Text(amount, style: context.type.bodyMedium.tabular),
              ],
            ),
          ),
        if (total != null) ...[
          ContrastSpace.gapSm,
          Row(
            children: [
              Expanded(
                child: Text(
                  totalLabel,
                  style: context.type.titleMedium.emphasized,
                ),
              ),
              Text(total!, style: context.type.titleLarge.emphasized.tabular),
            ],
          ),
        ],
      ],
    );
  }
}

/// The stub with a code to show: the code mark, the reference large (always
/// left to right) and a one-line hint.
///
/// Tokens: [ContrastTypography.titleLarge], [ContrastTypography.bodySmall].
class ContrastTicketCode extends StatelessWidget {
  /// A code row for [code].
  const ContrastTicketCode({super.key, required this.code, this.hint});

  /// The reference.
  final String code;

  /// A one-line hint ("Show this at the door").
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        ContrastCodeMark(data: code),
        ContrastSpace.gapLg,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  code,
                  // contrast-ignore: hard-coded-direction — codes always read left to right.
                  textDirection: TextDirection.ltr,
                  style: context.type.titleLarge.emphasized.copyWith(
                    letterSpacing: 1,
                  ),
                ),
              ),
              if (hint != null)
                Text(
                  hint!,
                  style: context.type.bodySmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A square, QR-style code mark drawn from [data]: three corner finders,
/// timing lines, an alignment square and a data pattern that is the same
/// for the same data. A placeholder for a real QR code.
///
/// Use for: prototypes and placeholders. Don't use for: production codes —
/// render a real QR or barcode there, in the same place and size.
///
/// Tokens: [ContrastColors.textPrimary], [ContrastTicketMetrics.codeSize].
class ContrastCodeMark extends StatelessWidget {
  /// A mark for [data].
  const ContrastCodeMark({
    super.key,
    required this.data,
    this.size = ContrastTicketMetrics.codeSize,
  });

  /// The encoded reference.
  final String data;

  /// The side length.
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Code $data',
    image: true,
    child: CustomPaint(
      size: Size.square(size),
      painter: _CodePainter(data, context.colors.textPrimary),
    ),
  );
}

class _CodePainter extends CustomPainter {
  const _CodePainter(this.data, this.color);
  final String data;
  final Color color;

  static const n = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / n;
    final p = Paint()
      ..color = color
      ..isAntiAlias = false;
    void dot(int x, int y) => canvas.drawRect(
      Rect.fromLTWH(x * cell, y * cell, cell + 0.4, cell + 0.4),
      p,
    );
    final fixed = List.generate(n, (_) => List.filled(n, false));
    void square(int x0, int y0, int s, bool Function(int, int) on) {
      for (var y = 0; y < s; y++) {
        for (var x = 0; x < s; x++) {
          final gx = x0 + x, gy = y0 + y;
          if (gx < 0 || gy < 0 || gx >= n || gy >= n) continue;
          fixed[gy][gx] = true;
          if (on(x, y)) dot(gx, gy);
        }
      }
    }

    bool finder(int x, int y) {
      final d = math.max((x - 4).abs(), (y - 4).abs());
      return d == 3 || d <= 1;
    }

    square(-1, -1, 9, finder);
    square(n - 8, -1, 9, finder);
    square(-1, n - 8, 9, finder);
    square(n - 9, n - 9, 5, (x, y) {
      final d = math.max((x - 2).abs(), (y - 2).abs());
      return d == 2 || d == 0;
    });
    for (var i = 8; i < n - 8; i++) {
      fixed[6][i] = fixed[i][6] = true;
      if (i.isEven) {
        dot(i, 6);
        dot(6, i);
      }
    }
    var h = 0x811C9DC5;
    for (final u in data.codeUnits) {
      h = ((h ^ u) * 0x01000193) & 0xFFFFFFFF;
    }
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (fixed[y][x]) continue;
        h ^= (h << 13) & 0xFFFFFFFF;
        h ^= h >> 17;
        h ^= (h << 5) & 0xFFFFFFFF;
        if (h & 1 == 1) dot(x, y);
      }
    }
  }

  @override
  bool shouldRepaint(_CodePainter old) =>
      old.data != data || old.color != color;
}

/// A voucher: a discount to keep, as a ticket. The amount large with what
/// it covers and when it ends on top; the code with Copy on the stub.
///
/// Tokens: [ContrastTypography.headlineMedium], [ContrastTypography.titleLarge].
class ContrastVoucher extends StatelessWidget {
  /// A voucher worth [amount].
  const ContrastVoucher({
    super.key,
    required this.amount,
    required this.title,
    required this.code,
    required this.expiry,
    this.onCopy,
    this.copyLabel = 'Copy',
  });

  /// The value as shown ("20%", "USD 15").
  final String amount;

  /// What it covers ("Off your next order").
  final String title;

  /// The code (read left to right).
  final String code;

  /// When it ends ("Ends 31 Jan").
  final String expiry;

  /// Copies the code. Null hides the button.
  final VoidCallback? onCopy;

  /// The copy button's label.
  final String copyLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ContrastTicket(
      semanticLabel: '$amount $title, code $code, $expiry',
      top: Row(
        children: [
          Text(amount, style: context.type.headlineMedium.emphasized.tabular),
          ContrastSpace.gapMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.type.titleSmall.emphasized),
                Text(
                  expiry,
                  style: context.type.bodySmall.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      stub: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  code,
                  // contrast-ignore: hard-coded-direction — codes always read left to right.
                  textDirection: TextDirection.ltr,
                  style: context.type.titleLarge.emphasized.copyWith(
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
          ),
          if (onCopy != null)
            ContrastButton(
              label: copyLabel,
              icon: ContrastIcons.copy,
              variant: ContrastButtonVariant.secondary,
              size: ContrastButtonSize.small,
              onPressed: onCopy,
            ),
        ],
      ),
    );
  }
}

/// The compact pass: a wide ticket with the details on the start side and
/// the code on a stub at the end, torn along a vertical dashed line between
/// two notches. Mirrors in RTL (the stub moves to the left).
///
/// Use for: passes people keep in a list or show at a door. Don't use for:
/// receipts with full detail (use [ContrastTicket]).
///
/// Tokens: [ContrastRadius.card], [ContrastColors.surface],
/// [ContrastColors.borderSubtle].
class ContrastStubTicket extends StatelessWidget {
  /// A pass with [main] content and a [stub].
  const ContrastStubTicket({
    super.key,
    required this.main,
    required this.stub,
    this.stubWidth = 120,
    this.onTap,
    this.semanticLabel,
  });

  /// The details.
  final Widget main;

  /// The code side.
  final Widget stub;

  /// The stub's width.
  final double stubWidth;

  /// Opens the pass. Null makes it read-only.
  final VoidCallback? onTap;

  /// What screen readers announce for the whole pass.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rtl = context.isRtl;
    final ticket = CustomPaint(
      painter: _StubPainter(
        fill: c.surface,
        stroke: c.borderSubtle,
        dash: c.borderStrong,
        tearX: (w) => rtl ? stubWidth : w - stubWidth,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(ContrastTicketMetrics.inset),
                child: main,
              ),
            ),
            SizedBox(
              width: stubWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: ContrastTicketMetrics.inset,
                  horizontal: ContrastSpace.sm,
                ),
                child: Center(child: stub),
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      child: onTap == null ? ticket : _Pressable(onTap: onTap!, child: ticket),
    );
  }
}

class _StubPainter extends CustomPainter {
  const _StubPainter({
    required this.fill,
    required this.stroke,
    required this.dash,
    required this.tearX,
  });
  final Color fill, stroke, dash;
  final double Function(double width) tearX;

  @override
  void paint(Canvas canvas, Size s) {
    final x = tearX(s.width);
    const n = ContrastTicketMetrics.notch;
    final shape = Path.combine(
      PathOperation.difference,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & s,
          const Radius.circular(ContrastRadius.card),
        ),
      ),
      Path()
        ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: n))
        ..addOval(Rect.fromCircle(center: Offset(x, s.height), radius: n)),
    );
    canvas
      ..drawPath(shape, Paint()..color = fill)
      ..drawPath(
        shape,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = ContrastStroke.hairline,
      );
    final p = Paint()
      ..color = dash
      ..strokeWidth = ContrastStroke.hairline;
    const d = ContrastTicketMetrics.dash;
    for (var y = n + d; y < s.height - n - d; y += d * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + d, s.height - n - d)),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_StubPainter old) =>
      old.fill != fill ||
      old.stroke != stroke ||
      old.dash != dash ||
      old.tearX != tearX;
}

/// One detail line on a ticket: a small icon and one line of text.
class ContrastTicketMeta extends StatelessWidget {
  /// A detail line.
  const ContrastTicketMeta(this.icon, this.text, {super.key});

  /// The icon.
  final ContrastIconData icon;

  /// The text.
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: ContrastSpace.xs),
      child: Row(
        children: [
          ContrastIcon(icon, size: ContrastSize.iconXs, color: c.textSecondary),
          ContrastSpace.gapSm,
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodySmall.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// The stub of a [ContrastStubTicket]: the code mark, the reference under
/// it and an optional hint.
class ContrastTicketCodeStack extends StatelessWidget {
  /// A code stack for [code].
  const ContrastTicketCodeStack({
    super.key,
    required this.code,
    this.hint,
    this.size = ContrastTicketMetrics.stubCodeSize,
  });

  /// The reference.
  final String code;

  /// A one-line hint.
  final String? hint;

  /// The code mark size.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ContrastCodeMark(data: code, size: size),
        ContrastSpace.gapSm,
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            code,
            // contrast-ignore: hard-coded-direction — codes always read left to right.
            textDirection: TextDirection.ltr,
            style: context.type.labelLarge.emphasized.copyWith(
              letterSpacing: 1,
            ),
          ),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: ContrastSpace.xxs),
            child: Text(
              hint!,
              textAlign: TextAlign.center,
              style: context.type.labelSmall.copyWith(color: c.textSecondary),
            ),
          ),
      ],
    );
  }
}

class _Pressable extends StatelessWidget {
  const _Pressable({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned.fill(
        child: Material(
          type: MaterialType.transparency,
          // contrast-ignore: raw-gesture — callers wrap it in Semantics(button:).
          child: InkWell(
            onTap: onTap,
            customBorder: ContrastShape.card,
            overlayColor: ContrastTheme.stateLayer(context.colors.textPrimary),
          ),
        ),
      ),
    ],
  );
}

/// A ready-made pass on [ContrastStubTicket]: status, title, detail lines
/// (icon, text) and the code on the side stub. [ContrastPass.today] is the
/// same pass on the day it is used: the time large.
///
/// Use for: event, membership or booking passes. Don't use for: custom
/// layouts (compose [ContrastStubTicket]).
class ContrastPass extends StatelessWidget {
  /// A pass with an optional [status].
  const ContrastPass({
    super.key,
    required this.title,
    required this.details,
    required this.code,
    this.status,
    this.onTap,
    this.semanticLabel,
  }) : when = null,
       time = null,
       hint = null;

  /// The day-of form: [when] ("Today · in 2 hours") and [time] large.
  const ContrastPass.today({
    super.key,
    required String this.when,
    required String this.time,
    required this.title,
    required this.details,
    required this.code,
    this.hint,
    this.onTap,
    this.semanticLabel,
  }) : status = null;

  /// What the pass is for.
  final String title;

  /// (icon, line) details: when, where, who.
  final List<(ContrastIconData, String)> details;

  /// The reference.
  final String code;

  /// A short status ("Confirmed").
  final String? status;

  /// Opens the pass.
  final VoidCallback? onTap;

  /// What screen readers announce.
  final String? semanticLabel;

  /// Day-of: the relative day.
  final String? when;

  /// Day-of: the time.
  final String? time;

  /// Day-of: the stub's hint.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final today = time != null;
    return ContrastStubTicket(
      onTap: onTap,
      semanticLabel: semanticLabel,
      main: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (today) ...[
            Text(
              when!,
              style: context.type.labelLarge.copyWith(color: c.textSecondary),
            ),
            Text(time!, style: context.type.headlineMedium.emphasized.tabular),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.type.titleSmall,
            ),
          ] else
            ContrastTicketHeader(title: title, status: status),
          ContrastSpace.gapXs,
          for (final (icon, line) in details) ContrastTicketMeta(icon, line),
        ],
      ),
      stub: ContrastTicketCodeStack(code: code, hint: hint),
    );
  }
}
