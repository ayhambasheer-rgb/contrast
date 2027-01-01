// Contrast guardrail checker: finds code that bypasses the design system.
//
// Pure Dart (dart:io and dart:convert only) so that `bin/check.dart` runs
// with `dart run contrast:check` in an app and with `dart <path>/bin/check.dart`
// straight from the pub cache, without resolving packages. It is a fast,
// line-accurate lexical scan, not a full parse: comments and string contents
// are masked first, then each rule matches the remaining code.

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

/// How serious a finding is. Errors fail the run (exit code 1).
enum Severity {
  /// Breaks a Contrast rule; fails the run.
  error,

  /// Probably wrong; reported, fails only with `--fatal-warnings`.
  warning,
}

/// One checker rule.
class CheckRule {
  /// Creates a rule.
  const CheckRule(this.id, this.severity, this.summary);

  /// Stable identifier, used in output and in `// contrast-ignore: id`.
  final String id;

  /// Default severity of the rule's findings.
  final Severity severity;

  /// One-line description for `--list-rules`.
  final String summary;
}

/// Every rule the checker knows, in report order.
const List<CheckRule> checkRules = [
  CheckRule(
    'material-icon',
    Severity.error,
    'Material Icon(...) / Icons.* instead of ContrastIcon + ContrastIcons',
  ),
  CheckRule(
    'hue-color',
    Severity.error,
    'A hue (Colors.red, Color(0xFF0057FF)…) in UI code; Contrast is monotone',
  ),
  CheckRule(
    'raw-color',
    Severity.warning,
    'A neutral literal colour (Colors.grey, Color(0xFF666666)) instead of '
        'a context.colors role',
  ),
  CheckRule(
    'palette-in-ui',
    Severity.error,
    'ContrastPalette read in UI code instead of context.colors roles',
  ),
  CheckRule(
    'raw-radius',
    Severity.error,
    'BorderRadius.circular(n) / Radius.circular(n) / StadiumBorder() instead '
        'of ContrastRadius / ContrastShape',
  ),
  CheckRule(
    'non-directional',
    Severity.error,
    'left/right insets, alignments, borders or positions instead of '
        'start/end (breaks RTL)',
  ),
  CheckRule(
    'hard-coded-direction',
    Severity.warning,
    'TextDirection.ltr/rtl hard-coded instead of following the locale',
  ),
  CheckRule(
    'raw-font',
    Severity.error,
    'fontSize: / FontWeight literals instead of context.type styles',
  ),
  CheckRule(
    'raw-spacing',
    Severity.warning,
    'A spacing literal on the 4/8 scale instead of its ContrastSpace token',
  ),
  CheckRule(
    'off-scale-spacing',
    Severity.error,
    'A spacing literal that is not on the 4/8 scale',
  ),
  CheckRule(
    'raw-gesture',
    Severity.warning,
    'GestureDetector / InkWell tap target without semantics instead of a '
        'Contrast component or ContrastTappable',
  ),
  CheckRule(
    'fixed-text-height',
    Severity.error,
    'Container/SizedBox with a fixed height wrapping Text (clips at 200% text)',
  ),
  CheckRule(
    'multiple-primary',
    Severity.warning,
    'More than one primary ContrastButton in one build method',
  ),
  CheckRule(
    'material-icon-button',
    Severity.error,
    'Material IconButton instead of ContrastIconButton(semanticLabel:)',
  ),
  CheckRule(
    'raw-duration',
    Severity.warning,
    'Duration(milliseconds: n) instead of ContrastMotion tokens',
  ),
  CheckRule(
    'raw-curve',
    Severity.warning,
    'Curves.* instead of ContrastMotion.standard / enter / exit',
  ),
  CheckRule(
    'material-nav',
    Severity.error,
    'Material BottomNavigationBar / NavigationBar / NavigationRail instead '
        'of ContrastBottomNav / ContrastNavigationRail',
  ),
  CheckRule(
    'material-segmented',
    Severity.error,
    'Material TabBar / SegmentedButton / ToggleButtons instead of '
        'ContrastSegmentedControl / ContrastTabBar',
  ),
  CheckRule(
    'material-widget',
    Severity.warning,
    'A raw Material widget that has a Contrast component',
  ),
];

final Map<String, CheckRule> _rulesById = {for (final r in checkRules) r.id: r};

/// One violation.
class Finding {
  /// Creates a finding.
  Finding({
    required this.path,
    required this.line,
    required this.column,
    required this.rule,
    required this.message,
    required this.fix,
  });

  /// File the finding is in, as given to the checker.
  final String path;

  /// 1-based line.
  final int line;

  /// 1-based column.
  final int column;

  /// The rule that produced it.
  final CheckRule rule;

  /// What is wrong.
  final String message;

  /// How to fix it with Contrast.
  final String fix;

  /// Severity of [rule].
  Severity get severity => rule.severity;

  /// A JSON-encodable map.
  Map<String, Object> toJson() => {
    'file': path,
    'line': line,
    'column': column,
    'rule': rule.id,
    'severity': severity.name,
    'message': message,
    'fix': fix,
  };

  @override
  String toString() =>
      '$path:$line:$column ${severity.name} ${rule.id}: $message\n'
      '    fix: $fix';
}

// ── Lexical masking ─────────────────────────────────────────────────────────

class _Comment {
  _Comment(this.offset, this.text);
  final int offset;
  final String text;
}

class _Masked {
  _Masked(this.code, this.comments);

  /// Source with comments and string contents replaced by spaces; same
  /// length and line breaks as the input.
  final String code;
  final List<_Comment> comments;
}

bool _isIdent(int c) =>
    (c >= 0x30 && c <= 0x39) ||
    (c >= 0x41 && c <= 0x5A) ||
    (c >= 0x61 && c <= 0x7A) ||
    c == 0x5F ||
    c == 0x24;

_Masked _mask(String src) {
  final out = StringBuffer();
  final comments = <_Comment>[];
  // Stack of frames: an int >= 0 is a code frame (brace depth inside an
  // interpolation; the bottom frame is -1 = top-level code), a _Str is a
  // string frame.
  final stack = <Object>[-1];
  var i = 0;
  final n = src.length;

  void blank(int from, int to) {
    for (var k = from; k < to; k++) {
      final ch = src[k];
      out.write(ch == '\n' || ch == '\r' ? ch : ' ');
    }
  }

  while (i < n) {
    final top = stack.last;
    final c = src.codeUnitAt(i);
    if (top is int) {
      // Code.
      if (c == 0x2F && i + 1 < n && src.codeUnitAt(i + 1) == 0x2F) {
        var end = src.indexOf('\n', i);
        if (end < 0) end = n;
        comments.add(_Comment(i, src.substring(i, end)));
        blank(i, end);
        i = end;
        continue;
      }
      if (c == 0x2F && i + 1 < n && src.codeUnitAt(i + 1) == 0x2A) {
        var depth = 0;
        var k = i;
        while (k < n) {
          if (src.startsWith('/*', k)) {
            depth++;
            k += 2;
          } else if (src.startsWith('*/', k)) {
            depth--;
            k += 2;
            if (depth == 0) break;
          } else {
            k++;
          }
        }
        comments.add(_Comment(i, src.substring(i, k)));
        blank(i, k);
        i = k;
        continue;
      }
      if (c == 0x27 || c == 0x22) {
        final quote = src[i];
        final raw =
            i > 0 &&
            src[i - 1] == 'r' &&
            (i < 2 || !_isIdent(src.codeUnitAt(i - 2)));
        final triple = src.startsWith(quote * 3, i);
        final len = triple ? 3 : 1;
        out.write(quote * len);
        stack.add(_Str(quote, triple, raw));
        i += len;
        continue;
      }
      if (c == 0x7B && top >= 0) {
        stack[stack.length - 1] = top + 1;
      } else if (c == 0x7D && top >= 0) {
        if (top == 0) {
          stack.removeLast(); // back into the string
          out.write(' ');
          i++;
          continue;
        }
        stack[stack.length - 1] = top - 1;
      }
      out.writeCharCode(c);
      i++;
      continue;
    }
    // String.
    final s = top as _Str;
    if (!s.raw && c == 0x5C) {
      blank(i, math.min(i + 2, n));
      i += 2;
      continue;
    }
    if (!s.raw && c == 0x24 && i + 1 < n && src.codeUnitAt(i + 1) == 0x7B) {
      out.write('  ');
      stack.add(0);
      i += 2;
      continue;
    }
    final closer = s.triple ? s.quote * 3 : s.quote;
    if (src.startsWith(closer, i)) {
      out.write(closer);
      stack.removeLast();
      i += closer.length;
      continue;
    }
    if (!s.triple && (c == 0x0A)) {
      // Unterminated single-line string: recover.
      stack.removeLast();
      out.write('\n');
      i++;
      continue;
    }
    blank(i, i + 1);
    i++;
  }
  return _Masked(out.toString(), comments);
}

class _Str {
  _Str(this.quote, this.triple, this.raw);
  final String quote;
  final bool triple;
  final bool raw;
}

/// Index of the `)` matching the `(` at [open], or -1.
int _closeParen(String code, int open) {
  var depth = 0;
  for (var k = open; k < code.length; k++) {
    final ch = code.codeUnitAt(k);
    if (ch == 0x28 || ch == 0x5B || ch == 0x7B) depth++;
    if (ch == 0x29 || ch == 0x5D || ch == 0x7D) {
      depth--;
      if (depth == 0) return k;
    }
  }
  return -1;
}

/// The argument text of the call whose `(` is at [open].
String _args(String code, int open) {
  final close = _closeParen(code, open);
  return close < 0 ? code.substring(open + 1) : code.substring(open + 1, close);
}

/// Top-level (depth 0) argument text of [args], nested calls blanked, so a
/// named argument of an inner widget is not mistaken for one of the outer.
String _topLevel(String args) {
  final b = StringBuffer();
  var depth = 0;
  for (var k = 0; k < args.length; k++) {
    final ch = args.codeUnitAt(k);
    if (ch == 0x28 || ch == 0x5B || ch == 0x7B) {
      if (depth == 0) b.writeCharCode(ch);
      depth++;
      continue;
    }
    if (ch == 0x29 || ch == 0x5D || ch == 0x7D) {
      depth--;
      if (depth == 0) b.writeCharCode(ch);
      continue;
    }
    b.write(depth == 0 ? args[k] : ' ');
  }
  return b.toString();
}

// ── Token knowledge ─────────────────────────────────────────────────────────

const Map<num, String> _space = {
  2: 'xxs',
  4: 'xs',
  8: 'sm',
  12: 'md',
  16: 'lg',
  20: 'lgPlus',
  24: 'xl',
  32: 'xxl',
  40: 'section',
  48: 'xxxl',
  64: 'huge',
};

const Map<num, String> _gaps = {
  4: 'gapXs',
  8: 'gapSm',
  12: 'gapMd',
  16: 'gapLg',
  24: 'gapXl',
  32: 'gapXxl',
};

String _nearestSpace(num v) {
  num best = 4;
  for (final k in _space.keys) {
    if ((k - v).abs() < (best - v).abs()) best = k;
  }
  return 'ContrastSpace.${_space[best]} ($best)';
}

const Set<String> _neutralColors = {
  'black',
  'white',
  'grey',
  'black12',
  'black26',
  'black38',
  'black45',
  'black54',
  'black87',
  'white10',
  'white12',
  'white24',
  'white30',
  'white38',
  'white54',
  'white60',
  'white70',
};

bool _chromatic(int r, int g, int b) =>
    math.max(r, math.max(g, b)) - math.min(r, math.min(g, b)) > 16;

const Map<String, String> _materialWidgets = {
  'AppBar': 'ContrastTopBar(title:, onBack:)',
  'SliverAppBar': 'ContrastSliverHeader',
  'ElevatedButton': 'ContrastButton (one primary per view)',
  'FilledButton': 'ContrastButton (one primary per view)',
  'OutlinedButton': 'ContrastButton(variant: ContrastButtonVariant.secondary)',
  'TextButton': 'ContrastButton(variant: ContrastButtonVariant.tertiary)',
  'FloatingActionButton': 'ContrastButton or ContrastIconButton (filled)',
  'AlertDialog': 'ContrastDialog / ContrastDialog.confirm / .destructive',
  'SimpleDialog': 'ContrastBottomSheet.show or ContrastDialog',
  'showModalBottomSheet': 'ContrastBottomSheet.show',
  'SnackBar': 'ContrastToast.show(context, message, status:)',
  'TextField': 'ContrastTextField',
  'TextFormField': 'ContrastTextField',
  'Checkbox': 'ContrastCheckbox',
  'CheckboxListTile': 'ContrastCheckbox',
  'Switch': 'ContrastSwitch',
  'SwitchListTile': 'ContrastSwitch',
  'Radio': 'ContrastRadioGroup + ContrastOption',
  'RadioListTile': 'ContrastRadioGroup + ContrastOption',
  'Slider': 'ContrastSlider',
  'Chip': 'ContrastChip',
  'FilterChip': 'ContrastChip(kind: filter)',
  'ChoiceChip': 'ContrastChip(kind: choice)',
  'InputChip': 'ContrastChip(kind: input)',
  'ActionChip': 'ContrastButton(size: small)',
  'Card': 'ContrastCard',
  'ListTile': 'ContrastListTile',
  'Divider': 'ContrastDivider',
  'CircularProgressIndicator':
      'ContrastSpinner (or ContrastSkeleton for '
      'first load)',
  'LinearProgressIndicator': 'ContrastProgressBar',
  'Tooltip': 'ContrastTooltip',
  'PopupMenuButton': 'ContrastMenu + ContrastMenuItem',
  'DropdownButton': 'ContrastMenu, or ContrastRadioGroup for ≤ 6 options',
  'Badge': 'ContrastBadge',
  'CircleAvatar': 'ContrastAvatar',
  'DataTable': 'ContrastTable',
  'SearchBar': 'ContrastSearchField',
  'Stepper': 'ContrastStepIndicator',
  'showDatePicker': 'ContrastDatePicker.show or ContrastDateField',
};

// ── Checker ─────────────────────────────────────────────────────────────────

final RegExp _ignore = RegExp(
  r'contrast-ignore(-file)?(?::\s*([a-z0-9-]+(?:\s*,\s*[a-z0-9-]+)*))?',
);

/// Scans one Dart source and returns its findings, suppressions applied.
List<Finding> checkSource(String source, {String path = '<source>'}) {
  final masked = _mask(source);
  final code = masked.code;
  final lineStarts = <int>[0];
  for (var k = 0; k < source.length; k++) {
    if (source.codeUnitAt(k) == 0x0A) lineStarts.add(k + 1);
  }
  int lineOf(int offset) {
    var lo = 0;
    var hi = lineStarts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (lineStarts[mid] <= offset) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  // Suppressions.
  final fileIgnores = <String>{};
  final lineIgnores = <int, Set<String>>{};
  for (final c in masked.comments) {
    for (final m in _ignore.allMatches(c.text)) {
      final ids = m.group(2) == null
          ? {'*'}
          : m.group(2)!.split(',').map((s) => s.trim()).toSet();
      if (m.group(1) != null) {
        fileIgnores.addAll(ids);
      } else {
        final line = lineOf(c.offset);
        lineIgnores.putIfAbsent(line, () => {}).addAll(ids);
        // A comment on its own line also covers the next line.
        final start = lineStarts[line - 1];
        if (code.substring(start, c.offset).trim().isEmpty) {
          lineIgnores.putIfAbsent(line + 1, () => {}).addAll(ids);
        }
      }
    }
  }
  bool suppressed(String id, int line) {
    if (fileIgnores.contains(id) || fileIgnores.contains('*')) return true;
    final s = lineIgnores[line];
    return s != null && (s.contains(id) || s.contains('*'));
  }

  final findings = <Finding>[];
  final seen = <String>{};
  void add(String id, int offset, String message, String fix) {
    final line = lineOf(offset);
    if (suppressed(id, line)) return;
    final column = offset - lineStarts[line - 1] + 1;
    if (!seen.add('$id:$line:$column')) return;
    findings.add(
      Finding(
        path: path,
        line: line,
        column: column,
        rule: _rulesById[id]!,
        message: message,
        fix: fix,
      ),
    );
  }

  Iterable<RegExpMatch> all(String pattern) => RegExp(pattern).allMatches(code);

  // material-icon
  for (final m in all(r'(?<![\w$])Icon\s*\(')) {
    add(
      'material-icon',
      m.start,
      'Material Icon(...) breaks the Hugeicons set and RTL mirroring.',
      'ContrastIcon(ContrastIcons.x, size: ContrastSize.iconSm), or '
          'icon: ContrastIcons.x on the component.',
    );
  }
  for (final m in all(r'(?<![\w$.])Icons\.(\w+)')) {
    add(
      'material-icon',
      m.start,
      'Material Icons.${m.group(1)} is not a Contrast icon.',
      'ContrastIcons.<name> (HugeIcons.strokeRounded<Name> for a one-off).',
    );
  }

  // hue-color / raw-color
  for (final m in all(r'(?<![\w$])Colors\.(\w+)')) {
    final name = m.group(1)!;
    if (name == 'transparent') continue;
    final base = name.replaceAll(RegExp(r'(Accent)?\d+$'), '');
    if (_neutralColors.contains(name) || base == 'grey' || base == 'black') {
      add(
        'raw-color',
        m.start,
        'Colors.$name hard-codes a colour that does not follow light/dark.',
        'context.colors.textSecondary / surface / borderSubtle … (a role).',
      );
    } else {
      add(
        'hue-color',
        m.start,
        'Colors.$name adds a hue; Contrast is monotone and status is icon + '
            'words.',
        'A context.colors role; for status use ContrastStatus with '
            'ContrastNotice / ContrastTag / field error:.',
      );
    }
  }
  void colorValue(int offset, int r, int g, int b, String text) {
    if (_chromatic(r, g, b)) {
      add(
        'hue-color',
        offset,
        '$text is a hue; Contrast UI is monotone.',
        'A context.colors role. Brand colour only in your own '
            'ThemeExtension for brand moments (see the brand-accent recipe).',
      );
    } else {
      add(
        'raw-color',
        offset,
        '$text hard-codes a grey that does not follow light/dark.',
        'context.colors.textPrimary / textSecondary / surface / borderStrong '
            '…',
      );
    }
  }

  for (final m in all(r'(?<![\w$])Color\s*\(\s*0x([0-9a-fA-F]{6,8})\s*\)')) {
    final hex = m.group(1)!;
    final v = int.parse(hex.substring(hex.length - 6), radix: 16);
    colorValue(
      m.start,
      (v >> 16) & 0xFF,
      (v >> 8) & 0xFF,
      v & 0xFF,
      'Color(0x$hex)',
    );
  }
  for (final m in all(r'(?<![\w$])Color\.from(ARGB|RGBO)\s*\(')) {
    final open = code.indexOf('(', m.start);
    final nums = RegExp(
      r'\d+(\.\d+)?',
    ).allMatches(_args(code, open)).map((x) => num.parse(x.group(0)!)).toList();
    if (nums.length < 4) {
      add(
        'raw-color',
        m.start,
        'Color.from${m.group(1)} builds a literal colour.',
        'A context.colors role.',
      );
      continue;
    }
    final rgb = m.group(1) == 'ARGB' ? nums.sublist(1, 4) : nums.sublist(0, 3);
    colorValue(
      m.start,
      rgb[0].toInt(),
      rgb[1].toInt(),
      rgb[2].toInt(),
      'Color.from${m.group(1)}',
    );
  }

  // palette-in-ui
  for (final m in all(r'(?<![\w$])ContrastPalette\.')) {
    add(
      'palette-in-ui',
      m.start,
      'ContrastPalette is the raw ramp; it does not switch with the theme.',
      'context.colors.<role> (canvas, surface, textPrimary, borderStrong …).',
    );
  }

  // raw-radius
  for (final m in all(
    r'(?<![\w$])(BorderRadius|BorderRadiusDirectional|Radius)\.circular\s*\(\s*[\d.]+\s*\)',
  )) {
    add(
      'raw-radius',
      m.start,
      'A raw radius number bypasses the shape scale.',
      'ContrastRadius.cardAll / fieldAll / containerAll / menuAll / '
          'dialogAll, or a ContrastShape (pill, circle, card …).',
    );
  }
  for (final m in all(r'(?<![\w$])StadiumBorder\s*\(\s*\)')) {
    add(
      'raw-radius',
      m.start,
      'StadiumBorder() literal instead of the pill token.',
      'ContrastShape.pill.',
    );
  }

  // non-directional
  final leftRight = RegExp(r'(?<![\w$])(left|right)\s*:');
  void callArgs(
    String pattern,
    void Function(RegExpMatch m, String top, String args) f,
  ) {
    for (final m in all(pattern)) {
      final open = code.indexOf('(', m.end - 1);
      final args = _args(code, open);
      f(m, _topLevel(args), args);
    }
  }

  const dirFix =
      'EdgeInsetsDirectional.only(start:, end:), AlignmentDirectional'
      '.centerStart, BorderDirectional, PositionedDirectional(start:).';
  callArgs(r'(?<![\w$])(EdgeInsets\.only|Positioned|Border)\s*\(', (m, t, _) {
    if (leftRight.hasMatch(t)) {
      add(
        'non-directional',
        m.start,
        '${m.group(1)}(left:/right:) does not mirror in RTL.',
        dirFix,
      );
    }
  });
  callArgs(r'(?<![\w$])BorderRadius\.only\s*\(', (m, t, _) {
    if (RegExp(r'(top|bottom)(Left|Right)\s*:').hasMatch(t)) {
      add(
        'non-directional',
        m.start,
        'BorderRadius.only(topLeft:…) does not mirror in RTL.',
        'BorderRadiusDirectional.only(topStart:, topEnd:) with ContrastRadius '
            'values.',
      );
    }
  });
  callArgs(r'(?<![\w$])EdgeInsets\.fromLTRB\s*\(', (m, t, _) {
    final parts = t.split(',').map((s) => s.trim()).toList();
    if (parts.length >= 3 && parts[0] != parts[2]) {
      add(
        'non-directional',
        m.start,
        'EdgeInsets.fromLTRB with different left and right does not mirror.',
        'EdgeInsetsDirectional.fromSTEB(start, top, end, bottom) with '
            'ContrastSpace tokens.',
      );
    }
  });
  for (final m in all(
    r'(?<![\w$])Alignment\.(centerLeft|centerRight|topLeft|topRight|bottomLeft|bottomRight)',
  )) {
    add(
      'non-directional',
      m.start,
      'Alignment.${m.group(1)} does not mirror in RTL.',
      'AlignmentDirectional.${m.group(1)!.replaceAll('Left', 'Start').replaceAll('Right', 'End')}.',
    );
  }
  for (final m in all(r'(?<![\w$])TextAlign\.(left|right)')) {
    add(
      'non-directional',
      m.start,
      'TextAlign.${m.group(1)} does not mirror in RTL.',
      'TextAlign.${m.group(1) == 'left' ? 'start' : 'end'}.',
    );
  }

  // hard-coded-direction
  for (final m in all(r'(?<![\w$])TextDirection\.(ltr|rtl)')) {
    // Reading the direction (`== TextDirection.rtl`) is fine; pinning is not.
    final around = code.substring(math.max(0, m.start - 4), m.start);
    final after = code.substring(m.end, math.min(code.length, m.end + 4));
    if (around.contains(RegExp(r'[=!]=\s*$')) ||
        after.trimLeft().startsWith(RegExp('[=!]='))) {
      continue;
    }
    add(
      'hard-coded-direction',
      m.start,
      'TextDirection.${m.group(1)} pins the layout direction.',
      'Let the locale decide (Directionality from MaterialApp); wrap codes, '
          'phones and Latin names in ContrastFormat.isolate.',
    );
  }

  // raw-font
  for (final m in all(r'(?<![\w$])fontSize\s*:\s*[\d.]+')) {
    add(
      'raw-font',
      m.start,
      'A raw font size bypasses the type scale and Dynamic Type.',
      'context.type.bodyLarge / titleMedium / labelLarge … (see the type '
          'table).',
    );
  }
  for (final m in all(r'(?<![\w$])FontWeight\.(w\d00|bold|normal)')) {
    add(
      'raw-font',
      m.start,
      'FontWeight.${m.group(1)} literal.',
      'A context.type style, .emphasized for one weight up, or '
          'ContrastWeight.regular/medium/semibold/bold.',
    );
  }

  // raw-spacing / off-scale-spacing
  final literalArg = RegExp(r'(?:^|[,:])\s*(\d+(?:\.\d+)?)\s*(?=,|$)');
  void spacing(int offset, num v, {required bool gap}) {
    if (v == 0) return;
    final token = gap ? _gaps[v] : null;
    if (_space.containsKey(v)) {
      add(
        'raw-spacing',
        offset,
        'Spacing literal $v.',
        token != null
            ? 'ContrastSpace.$token.'
            : 'ContrastSpace.${_space[v]} ($v).',
      );
    } else {
      add(
        'off-scale-spacing',
        offset,
        'Spacing $v is not on the 4/8 scale.',
        'The nearest token, ${_nearestSpace(v)}; rhythm: 8 related, 16 page '
            'margin and card padding, 24 between groups, 32 between sections.',
      );
    }
  }

  callArgs(
    r'(?<![\w$])(EdgeInsets|EdgeInsetsDirectional)\.(all|symmetric|only|fromLTRB|fromSTEB)\s*\(',
    (m, t, _) {
      for (final a in literalArg.allMatches(t)) {
        spacing(m.start, num.parse(a.group(1)!), gap: false);
      }
    },
  );
  callArgs(r'(?<![\w$])SizedBox\s*\(', (m, t, _) {
    if (RegExp(r'(?<![\w$])child\s*:').hasMatch(t)) return;
    final h = RegExp(r'(?<![\w$])height\s*:\s*(\d+(?:\.\d+)?)\s*(,|$)');
    final w = RegExp(r'(?<![\w$])width\s*:\s*(\d+(?:\.\d+)?)\s*(,|$)');
    final hasH = RegExp(r'(?<![\w$])height\s*:').hasMatch(t);
    final hasW = RegExp(r'(?<![\w$])width\s*:').hasMatch(t);
    if (hasH == hasW) return; // a box, not a gap
    final v = (hasH ? h : w).firstMatch(t);
    if (v != null) spacing(m.start, num.parse(v.group(1)!), gap: true);
  });

  // raw-gesture
  callArgs(r'(?<![\w$])(GestureDetector|InkWell|InkResponse)\s*\(', (m, t, _) {
    if (!RegExp(r'(?<![\w$])on(Tap|LongPress|DoubleTap)\s*:').hasMatch(t)) {
      return;
    }
    final before = code.substring(math.max(0, m.start - 300), m.start);
    if (before.contains('Semantics(')) return;
    add(
      'raw-gesture',
      m.start,
      '${m.group(1)} tap target has no focus ring, keyboard activation, '
          'semantics or 48dp minimum.',
      'A Contrast component (ContrastButton, ContrastCard(onTap:), '
          'ContrastListTile …) or ContrastTappable(semanticLabel:, '
          'focusShape:).',
    );
  });

  // fixed-text-height
  callArgs(r'(?<![\w$])(Container|SizedBox)\s*\(', (m, t, _) {
    // A fixed height without a width (a box of both is an avatar or a mark).
    if (!RegExp(r'(?<![\w$])height\s*:').hasMatch(t)) return;
    if (RegExp(r'(?<![\w$])width\s*:').hasMatch(t)) return;
    if (!RegExp(
      r'(?<![\w$])child\s*:\s*(const\s+)?(Text|Text\.rich|RichText)\s*\(',
    ).hasMatch(t)) {
      return;
    }
    add(
      'fixed-text-height',
      m.start,
      'A fixed height around text clips at 200% text and in Arabic.',
      'Drop the height, or ConstrainedBox(constraints: BoxConstraints('
          'minHeight: ContrastSize.minTouch)).',
    );
  });

  // multiple-primary
  for (final m in all(
    r'Widget\s+build\s*\(\s*BuildContext\s+\w+\s*\)\s*(=>|\{)',
  )) {
    final start = m.end - m.group(1)!.length;
    int end;
    if (m.group(1) == '{') {
      end = _closeParen(code, start);
    } else {
      var depth = 0;
      end = code.length;
      for (var k = start; k < code.length; k++) {
        final ch = code.codeUnitAt(k);
        if (ch == 0x28 || ch == 0x5B || ch == 0x7B) depth++;
        if (ch == 0x29 || ch == 0x5D || ch == 0x7D) depth--;
        if (ch == 0x3B && depth == 0) {
          end = k;
          break;
        }
      }
    }
    if (end < 0) end = code.length;
    final body = code.substring(start, end);
    var primaries = 0;
    for (final b in RegExp(r'(?<![\w$])ContrastButton\s*\(').allMatches(body)) {
      final open = body.indexOf('(', b.start);
      final t = _topLevel(_args(body, open));
      final variant = RegExp(r'variant\s*:\s*([\w.]+)').firstMatch(t);
      if (variant == null || variant.group(1)!.endsWith('.primary')) {
        primaries++;
        if (primaries > 1) {
          add(
            'multiple-primary',
            start + b.start,
            'A second primary ContrastButton in this build method.',
            'Keep one primary per view; make the others '
                'ContrastButtonVariant.secondary or tertiary.',
          );
        }
      }
    }
  }

  // material-icon-button
  for (final m in all(r'(?<![\w$])IconButton(\.\w+)?\s*\(')) {
    add(
      'material-icon-button',
      m.start,
      'Material IconButton: no required label, Material glyph styling.',
      'ContrastIconButton(icon: ContrastIcons.x, semanticLabel: "…", '
          'onPressed: …).',
    );
  }

  // raw-duration / raw-curve
  for (final m in all(
    r'(?<![\w$])Duration\s*\(\s*(milliseconds|microseconds)\s*:\s*\d',
  )) {
    add(
      'raw-duration',
      m.start,
      'A literal animation duration ignores the motion scale and reduce '
          'motion.',
      'ContrastMotion.of(context, ContrastMotion.fast / normal / slow).',
    );
  }
  for (final m in all(r'(?<![\w$])Curves\.(\w+)')) {
    add(
      'raw-curve',
      m.start,
      'Curves.${m.group(1)} is not a motion token.',
      'ContrastMotion.standard / enter / exit.',
    );
  }

  // material-nav
  for (final m in all(
    r'(?<![\w$.])(BottomNavigationBar|NavigationBar|NavigationRail|BottomAppBar|CupertinoTabBar)(?:<[\w<>, ?]*>)?\s*\(',
  )) {
    final rail = m.group(1) == 'NavigationRail';
    add(
      'material-nav',
      m.start,
      '${m.group(1)} is not the Contrast navigation.',
      rail
          ? 'ContrastNavigationRail (≥ 600dp).'
          : 'ContrastBottomNav(destinations:, selectedIndex:, onSelected:) '
                '— the floating island — in Scaffold(extendBody: true, '
                'bottomNavigationBar:).',
    );
  }

  // material-segmented
  for (final m in all(
    r'(?<![\w$.])(TabBar|SegmentedButton|ToggleButtons|CupertinoSegmentedControl|CupertinoSlidingSegmentedControl)(?:<[\w<>, ?]*>)?\s*\(',
  )) {
    add(
      'material-segmented',
      m.start,
      '${m.group(1)} instead of the Contrast segmented control.',
      'ContrastSegmentedControl<T> for 2–4 short in-place views; '
          'ContrastTabBar in ContrastTopBar(bottom:) for many or long views.',
    );
  }

  // material-widget
  final names = _materialWidgets.keys.join('|');
  for (final m in all('(?<![\\w\$.])($names)(?:<[\\w<>, ?]*>)?\\s*\\(')) {
    add(
      'material-widget',
      m.start,
      'Raw Material ${m.group(1)} has a Contrast component.',
      _materialWidgets[m.group(1)]!,
    );
  }

  findings.sort((a, b) {
    final l = a.line.compareTo(b.line);
    return l != 0 ? l : a.column.compareTo(b.column);
  });
  return findings;
}

bool _skipFile(String path) {
  final p = path.replaceAll(r'\', '/');
  return !p.endsWith('.dart') ||
      p.endsWith('.g.dart') ||
      p.endsWith('.freezed.dart') ||
      p.endsWith('.mocks.dart') ||
      p.contains('/.dart_tool/') ||
      p.contains('/build/') ||
      p.startsWith('build/') ||
      p.startsWith('.dart_tool/');
}

/// Dart files under [paths] (files or directories), sorted.
List<String> dartFiles(List<String> paths) {
  final out = <String>{};
  for (final p in paths) {
    final type = FileSystemEntity.typeSync(p);
    if (type == FileSystemEntityType.file) {
      if (p.endsWith('.dart')) out.add(p);
    } else if (type == FileSystemEntityType.directory) {
      for (final e in Directory(p).listSync(recursive: true)) {
        if (e is File && !_skipFile(e.path)) out.add(e.path);
      }
    }
  }
  return out.toList()..sort();
}

const String _usage = '''
Contrast guardrail checker — finds code that bypasses the design system.

Usage: dart run contrast:check [options] [paths...]   (default: lib)

Options:
  --json             Machine-readable output (a JSON array of findings).
  --fatal-warnings   Exit 1 on warnings too.
  --no-warnings      Report errors only.
  --list-rules       Print every rule with its severity and exit.
  -h, --help         Show this help.

Suppress a finding with a justified comment on the line or the line above:
  // contrast-ignore: rule-id — why
or for a whole file:
  // contrast-ignore-file: rule-id, other-rule — why

Exit codes: 0 clean (or warnings only), 1 errors found, 64 usage error.''';

/// Runs the CLI with [args]; returns the exit code.
int runCheck(List<String> args, {IOSink? out, IOSink? err}) {
  out ??= stdout;
  err ??= stderr;
  var json = false;
  var fatalWarnings = false;
  var noWarnings = false;
  final paths = <String>[];
  for (final a in args) {
    switch (a) {
      case '--json':
        json = true;
      case '--fatal-warnings':
        fatalWarnings = true;
      case '--no-warnings':
        noWarnings = true;
      case '--list-rules':
        for (final r in checkRules) {
          out.writeln(
            '${r.id.padRight(22)} ${r.severity.name.padRight(8)}'
            ' ${r.summary}',
          );
        }
        return 0;
      case '-h' || '--help':
        out.writeln(_usage);
        return 0;
      default:
        if (a.startsWith('-')) {
          err.writeln('Unknown option $a\n\n$_usage');
          return 64;
        }
        paths.add(a);
    }
  }
  if (paths.isEmpty) paths.add('lib');
  for (final p in paths) {
    if (FileSystemEntity.typeSync(p) == FileSystemEntityType.notFound) {
      err.writeln('No such file or directory: $p');
      return 64;
    }
  }

  final files = dartFiles(paths);
  final findings = <Finding>[];
  for (final f in files) {
    findings.addAll(checkSource(File(f).readAsStringSync(), path: f));
  }
  final shown = noWarnings
      ? findings.where((f) => f.severity == Severity.error).toList()
      : findings;
  final errors = findings.where((f) => f.severity == Severity.error).length;
  final warnings = findings.length - errors;

  if (json) {
    out.writeln(
      const JsonEncoder.withIndent(
        '  ',
      ).convert(shown.map((f) => f.toJson()).toList()),
    );
  } else {
    for (final f in shown) {
      out.writeln(f);
    }
    out.writeln(
      shown.isEmpty
          ? 'Contrast check: ${files.length} files, no issues.'
          : 'Contrast check: ${files.length} files, $errors errors, '
                '${noWarnings ? 0 : warnings} warnings.',
    );
  }
  return errors > 0 || (fatalWarnings && warnings > 0 && !noWarnings) ? 1 : 0;
}
