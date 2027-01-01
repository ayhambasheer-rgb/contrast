// Colour maths for Contrast Studio. dart:core and dart:math only, so the
// Studio runs with plain `dart`, without Flutter.

import 'dart:math' as math;

/// An opaque sRGB colour.
class Rgb {
  /// From 0–255 channels.
  const Rgb(this.r, this.g, this.b);

  /// Red, green and blue, 0–255.
  final int r, g, b;

  /// Parses `#RGB`, `#RRGGBB` or `#RRGGBBAA` (alpha is dropped); null if it is
  /// not a hex colour.
  static Rgb? tryHex(String s) {
    final m = RegExp(
      r'^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$',
    ).firstMatch(s.trim());
    if (m == null) return null;
    var h = m.group(1)!;
    if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
    final v = int.parse(h.substring(0, 6), radix: 16);
    return Rgb(v >> 16, (v >> 8) & 255, v & 255);
  }

  /// Parses any CSS colour the Studio understands: hex, `rgb()`, `hsl()` and
  /// `oklch()`. Null for anything else, and for mostly transparent colours.
  static Rgb? tryCss(String s) {
    final t = s.trim().toLowerCase();
    if (t.startsWith('#')) return tryHex(t);
    final m = RegExp(r'^(rgba?|hsla?|oklch)\(([^()]*)\)$').firstMatch(t);
    if (m == null) return null;
    final parts = m
        .group(2)!
        .replaceAll(RegExp('[,/]'), ' ')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length < 3) return null;
    double? n(String p, double percentOf) => p.endsWith('%')
        ? (double.tryParse(p.substring(0, p.length - 1)) ?? double.nan) /
              100 *
              percentOf
        : double.tryParse(p.replaceAll('deg', ''));
    final v = [
      n(parts[0], m.group(1)!.startsWith('rgb') ? 255 : 1),
      n(parts[1], m.group(1)!.startsWith('rgb') ? 255 : 1),
      n(parts[2], m.group(1)!.startsWith('rgb') ? 255 : 1),
    ];
    final a = parts.length > 3 ? n(parts[3], 1) : 1.0;
    if (v.any((x) => x == null || x.isNaN) || a == null || a < 0.6) return null;
    switch (m.group(1)) {
      case 'rgb' || 'rgba':
        return Rgb(_c(v[0]!), _c(v[1]!), _c(v[2]!));
      case 'hsl' || 'hsla':
        return _fromHsl(v[0]!, v[1]!, v[2]!);
      default:
        return Oklch(v[0]!, v[1]!, v[2]!).toRgb();
    }
  }

  static int _c(double v) => v.round().clamp(0, 255);

  static Rgb _fromHsl(double h, double s, double l) {
    double f(double n) {
      final k = (n + h / 30) % 12;
      return l -
          s *
              math.min(l, 1 - l) *
              math.max(-1, [k - 3, 9 - k, 1].reduce(math.min));
    }

    return Rgb(_c(f(0) * 255), _c(f(8) * 255), _c(f(4) * 255));
  }

  /// `#RRGGBB`.
  String get hex =>
      '#${((r << 16) | (g << 8) | b).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// WCAG relative luminance.
  double get luminance {
    double f(int c) {
      final v = c / 255;
      return v <= 0.04045
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
  }

  /// WCAG contrast ratio with [other], 1–21.
  double contrast(Rgb other) {
    final a = luminance, b = other.luminance;
    return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
  }

  /// Black or white, whichever reads better on this colour. One of them always
  /// reaches 4.5:1.
  Rgb get ink => contrast(white) >= contrast(black) ? white : black;

  @override
  bool operator ==(Object other) =>
      other is Rgb && other.r == r && other.g == g && other.b == b;

  @override
  int get hashCode => Object.hash(r, g, b);

  /// White.
  static const white = Rgb(255, 255, 255);

  /// Black.
  static const black = Rgb(0, 0, 0);
}

/// A colour by lightness (0–1), chroma and hue (degrees), in OKLab: equal
/// steps look equal, so a colour can be made lighter and stay itself.
class Oklch {
  /// From its three values.
  const Oklch(this.l, this.c, this.h);

  /// From sRGB.
  factory Oklch.of(Rgb x) {
    double lin(int c) {
      final v = c / 255;
      return v <= 0.04045
          ? v / 12.92
          : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    }

    double cbrt(double v) => math.pow(v, 1 / 3).toDouble();
    final r = lin(x.r), g = lin(x.g), b = lin(x.b);
    final l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    final m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    final s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    final a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    final bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return Oklch(
      0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
      math.sqrt(a * a + bb * bb),
      (math.atan2(bb, a) * 180 / math.pi + 360) % 360,
    );
  }

  /// Lightness, chroma and hue.
  final double l, c, h;

  /// The same colour at another lightness.
  Oklch withL(double v) => Oklch(v.clamp(0, 1).toDouble(), c, h);

  /// The nearest sRGB colour: chroma gives way until it fits.
  Rgb toRgb() {
    var chroma = c;
    for (var i = 0; i < 40; i++) {
      final v = _linear(chroma);
      if (v.every((x) => x >= -0.0005 && x <= 1.0005)) return _encode(v);
      chroma *= 0.94;
    }
    return _encode(_linear(0));
  }

  List<double> _linear(double chroma) {
    final a = chroma * math.cos(h * math.pi / 180);
    final b = chroma * math.sin(h * math.pi / 180);
    double cube(double v) => v * v * v;
    final l_ = cube(l + 0.3963377774 * a + 0.2158037573 * b);
    final m_ = cube(l - 0.1055613458 * a - 0.0638541728 * b);
    final s_ = cube(l - 0.0894841775 * a - 1.2914855480 * b);
    return [
      4.0767416621 * l_ - 3.3077115913 * m_ + 0.2309699292 * s_,
      -1.2684380046 * l_ + 2.6097574011 * m_ - 0.3413193965 * s_,
      -0.0041960863 * l_ - 0.7034186147 * m_ + 1.7076147010 * s_,
    ];
  }

  Rgb _encode(List<double> v) {
    int f(double x) {
      final c = x.clamp(0.0, 1.0);
      return ((c <= 0.0031308
                  ? 12.92 * c
                  : 1.055 * math.pow(c, 1 / 2.4) - 0.055) *
              255)
          .round();
    }

    return Rgb(f(v[0]), f(v[1]), f(v[2]));
  }
}

/// [color] moved in lightness, as little as possible, until it reaches
/// [minimum] contrast on every one of [on]. Darker on light surfaces, lighter
/// on dark ones.
Rgb reach(Rgb color, List<Rgb> on, double minimum, {required bool darker}) {
  bool ok(Rgb c) => on.every((s) => c.contrast(s) >= minimum);
  if (ok(color)) return color;
  final base = Oklch.of(color);
  for (var i = 1; i <= 200; i++) {
    final l = base.l + (darker ? -i : i) * 0.005;
    if (l < 0 || l > 1) break;
    final c = base.withL(l).toRgb();
    if (ok(c)) return c;
  }
  return darker ? Rgb.black : Rgb.white;
}
