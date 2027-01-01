// The brand a Contrast Studio session describes, and how it turns into
// Contrast's colour roles.

import 'dart:convert';

import 'color.dart';

/// Where the brand colour may appear.
enum AccentUse {
  /// Logo, illustration, one hero: the Contrast default.
  moments,

  /// Brand moments and the one primary action of each screen.
  action,
}

/// The undertone of the greys.
enum NeutralTone {
  /// Contrast's own greys.
  pure,

  /// A trace of yellow.
  warm,

  /// A trace of blue.
  cool,
}

/// How the logo is drawn in the dark theme.
enum LogoOnDark {
  /// As it is.
  same,

  /// In white, for a one-colour logo.
  tint,

  /// On a white tile.
  tile,
}

/// Where the generated design system goes.
class GithubPlan {
  /// A plan.
  const GithubPlan({
    this.target = 'local',
    this.repo = '',
    this.visibility = 'private',
    this.branch = '',
    this.pullRequest = true,
    this.checks = true,
  });

  /// From JSON; anything unknown falls back to the safe choice.
  factory GithubPlan.fromJson(Map<String, Object?> j) => GithubPlan(
    target: const {'existing', 'new', 'local'}.contains(j['target'])
        ? j['target']! as String
        : 'local',
    repo: _clean(j['repo'], RegExp('[^A-Za-z0-9._/-]'), 140),
    visibility: j['visibility'] == 'public' ? 'public' : 'private',
    branch: _clean(
      j['branch'],
      RegExp('[^A-Za-z0-9._/-]'),
      100,
    ).replaceAll(RegExp(r'\.\.+|//+|^[-/.]+|[/.]+$'), ''),
    pullRequest: j['pullRequest'] != false,
    checks: j['checks'] != false,
  );

  /// `existing` (the repository of this folder), `new`, or `local` (a branch
  /// that is not pushed).
  final String target;

  /// `name` or `owner/name`, for a new repository.
  final String repo;

  /// `private` or `public`.
  final String visibility;

  /// The branch for testing.
  final String branch;

  /// Whether to open a draft pull request.
  final bool pullRequest;

  /// Whether to add the GitHub Actions checks.
  final bool checks;

  /// To JSON.
  Map<String, Object?> toJson() => {
    'target': target,
    'repo': repo,
    'visibility': visibility,
    'branch': branch,
    'pullRequest': pullRequest,
    'checks': checks,
  };
}

String _clean(Object? v, Pattern drop, int max) {
  final s = (v is String ? v : '').replaceAll(drop, '').trim();
  return s.length > max ? s.substring(0, max) : s;
}

/// A brand, as stored in `design/brand.json`.
class Brand {
  /// A brand; the defaults are plain Contrast.
  const Brand({
    this.name = 'My product',
    this.accent,
    this.accentDark,
    this.accentUse = AccentUse.moments,
    this.neutral = NeutralTone.pure,
    this.font = '',
    this.arabicFont = '',
    this.logo = '',
    this.logoOnDark = LogoOnDark.same,
    this.github = const GithubPlan(),
  });

  /// From JSON. Every value is checked, because the file can be edited by
  /// hand and its text ends up in Dart source.
  factory Brand.fromJson(Map<String, Object?> j) {
    T pick<T extends Enum>(List<T> all, Object? v) =>
        all.firstWhere((e) => e.name == v, orElse: () => all.first);
    Rgb? colour(Object? v) => v is String ? Rgb.tryHex(v) : null;
    final name = _clean(j['name'], RegExp(r'[\x00-\x1F]'), 60);
    final github = j['github'];
    return Brand(
      name: name.isEmpty ? 'My product' : name,
      accent: colour(j['accent']),
      accentDark: colour(j['accentDark']),
      accentUse: pick(AccentUse.values, j['accentUse']),
      neutral: pick(NeutralTone.values, j['neutral']),
      font: _clean(j['font'], RegExp(r'[^\w \-]'), 60),
      arabicFont: _clean(j['arabicFont'], RegExp(r'[^\w \-]'), 60),
      logo: _clean(
        j['logo'],
        RegExp(r'[^\w./-]'),
        200,
      ).replaceAll(RegExp(r'\.\.+/?|^/+'), ''),
      logoOnDark: pick(LogoOnDark.values, j['logoOnDark']),
      github: GithubPlan.fromJson(
        github is Map ? github.cast<String, Object?>() : const {},
      ),
    );
  }

  /// The product name.
  final String name;

  /// The brand colour, or null for a brand without one.
  final Rgb? accent;

  /// A different brand colour for the dark theme; derived when null.
  final Rgb? accentDark;

  /// Where the brand colour may appear.
  final AccentUse accentUse;

  /// The undertone of the greys.
  final NeutralTone neutral;

  /// A Google Fonts family, or empty for the system font.
  final String font;

  /// A Google Fonts family for Arabic text, or empty.
  final String arabicFont;

  /// The logo's path in the project (PNG), or empty.
  final String logo;

  /// How the logo is drawn in the dark theme.
  final LogoOnDark logoOnDark;

  /// Where the result goes.
  final GithubPlan github;

  /// The name as an ASCII slug for branches and repositories.
  String get slug {
    final s = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return s.isEmpty ? 'brand' : s;
  }

  /// To JSON.
  Map<String, Object?> toJson() => {
    'version': 1,
    'name': name,
    'accent': accent?.hex,
    'accentDark': accentDark?.hex,
    'accentUse': accentUse.name,
    'neutral': neutral.name,
    'font': font,
    'arabicFont': arabicFont,
    'logo': logo,
    'logoOnDark': logoOnDark.name,
    'github': github.toJson(),
  };

  /// This brand with the keys of [patch] replaced.
  Brand merge(Map<String, Object?> patch) {
    final j = toJson()..addAll(patch);
    final g = patch['github'];
    if (g is Map) {
      j['github'] = github.toJson()..addAll(g.cast<String, Object?>());
    }
    return Brand.fromJson(j);
  }

  /// Pretty JSON with a final newline.
  String encode() =>
      '${const JsonEncoder.withIndent('  ').convert(toJson())}\n';
}

/// One measured foreground/background pair.
class PairCheck {
  /// A pair.
  const PairCheck(this.name, this.ratio, this.minimum);

  /// `onAction / action · light`.
  final String name;

  /// The WCAG ratio.
  final double ratio;

  /// What it must reach.
  final double minimum;

  /// Whether it does.
  bool get passes => ratio >= minimum;

  /// To JSON.
  Map<String, Object?> toJson() => {
    'name': name,
    'ratio': double.parse(ratio.toStringAsFixed(2)),
    'minimum': minimum,
    'passes': passes,
  };
}

/// A brand as colour roles for both themes, with what was measured and what
/// had to change.
class ResolvedBrand {
  /// Resolves [brand] over Contrast's own roles ([tokens]: the generated
  /// `data/tokens.json`).
  factory ResolvedBrand(Brand brand, Map<String, Object?> tokens) {
    final roles = tokens['roles']! as Map<String, Object?>;
    final notes = <String>[];
    final out = <bool, Map<String, String>>{};
    final changed = <bool, Map<String, String>>{};
    final accents = <bool, Rgb?>{};
    final checks = <PairCheck>[];
    for (final dark in [false, true]) {
      final base = {
        for (final e
            in (roles[dark ? 'dark' : 'light']! as Map<String, Object?>)
                .entries)
          e.key: (e.value! as Map<String, Object?>)['hex']! as String,
      };
      final diff = <String, String>{};
      if (brand.neutral != NeutralTone.pure) {
        for (final role in _tinted) {
          final c = Oklch.of(Rgb.tryHex(base[role]!)!);
          // Pure black and white stay as they are.
          if (c.l < 0.02 || c.l > 0.995) continue;
          final warm = brand.neutral == NeutralTone.warm;
          diff[role] = Oklch(c.l, 0.006, warm ? 85 : 255).toRgb().hex;
        }
      }
      var accent = dark ? brand.accentDark ?? brand.accent : brand.accent;
      Rgb? action;
      if (accent != null) {
        final surfaces = [
          for (final r in ['canvas', 'surface'])
            Rgb.tryHex(diff[r] ?? base[r]!)!,
        ];
        // The brand colour stays exact, unless it would vanish on the page.
        if (accent.contrast(surfaces.first) < 1.3) {
          final seen = reach(accent, surfaces, 3, darker: !dark);
          notes.add(
            'In the ${dark ? 'dark' : 'light'} theme ${accent.hex} would vanish into the page, so it becomes ${seen.hex}.',
          );
          accent = seen;
        }
        if (brand.accentUse == AccentUse.action) {
          // A button must stand out from what it sits on.
          action = reach(accent, surfaces, 3, darker: !dark);
          if (action != accent) {
            notes.add(
              'In the ${dark ? 'dark' : 'light'} theme the main button uses ${action.hex}: ${accent.hex} is too close to the page to find easily (3:1).',
            );
          }
          diff['action'] = action.hex;
          diff['onAction'] = action.ink.hex;
        }
      }
      accents[dark] = accent;
      final all = {...base, ...diff};
      final theme = dark ? 'dark' : 'light';
      for (final p in tokens['pairs']! as List<Object?>) {
        final m = p! as Map<String, Object?>;
        checks.add(
          PairCheck(
            '${m['name']} · $theme',
            Rgb.tryHex(all[m['fg']]!)!.contrast(Rgb.tryHex(all[m['bg']]!)!),
            (m['min']! as num).toDouble(),
          ),
        );
      }
      if (accent != null) {
        checks.add(
          PairCheck(
            'text on the brand colour · $theme',
            accent.ink.contrast(accent),
            4.5,
          ),
        );
      }
      if (action != null) {
        checks.add(
          PairCheck(
            'main button / canvas · $theme',
            action.contrast(Rgb.tryHex(all['canvas']!)!),
            3,
          ),
        );
      }
      out[dark] = all;
      changed[dark] = {
        for (final e in diff.entries)
          if (e.value != base[e.key]) e.key: e.value,
      };
    }
    return ResolvedBrand._(
      out[false]!,
      out[true]!,
      changed[false]!,
      changed[true]!,
      accents[false],
      accents[true],
      checks,
      notes,
    );
  }
  ResolvedBrand._(
    this.light,
    this.dark,
    this.changedLight,
    this.changedDark,
    this.accentLight,
    this.accentDark,
    this.checks,
    this.notes,
  );

  /// The greys that take an undertone; text and ink stay neutral.
  static const _tinted = [
    'canvas',
    'surface',
    'surfaceSunken',
    'surfaceMuted',
    'surfaceHover',
    'surfaceSelected',
    'borderSubtle',
    'borderDisabled',
    'actionDisabled',
    'skeleton',
  ];

  /// Every role as hex.
  final Map<String, String> light, dark;

  /// Only the roles that differ from Contrast's own.
  final Map<String, String> changedLight, changedDark;

  /// The brand colour as used in each theme.
  final Rgb? accentLight, accentDark;

  /// Every promised pair, measured.
  final List<PairCheck> checks;

  /// What was adjusted, in plain words.
  final List<String> notes;

  /// To JSON, for the wizard.
  Map<String, Object?> toJson() => {
    'light': light,
    'dark': dark,
    'accentLight': accentLight?.hex,
    'onAccentLight': accentLight?.ink.hex,
    'accentDark': accentDark?.hex,
    'onAccentDark': accentDark?.ink.hex,
    'checks': [for (final c in checks) c.toJson()],
    'notes': notes,
  };
}
