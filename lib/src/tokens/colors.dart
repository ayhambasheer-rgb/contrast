// contrast-ignore-file: palette-in-ui, raw-color — this file defines the
// palette and the colour roles.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The raw Contrast palette: pure black, pure white and a neutral grey ramp
/// between them. There is no hue anywhere in Contrast.
///
/// Do not use these values in widgets. Read the semantic roles of
/// [ContrastColors] instead (`context.colors.textPrimary`), so light and
/// dark themes, and any product override, keep working.
abstract final class ContrastPalette {
  /// Pure black, #000000. Primary text and actions in light; canvas in dark.
  static const Color black = Color(0xFF000000);

  /// Pure white, #FFFFFF. Canvas in light; primary text and actions in dark.
  static const Color white = Color(0xFFFFFFFF);

  /// Grey 50, #FAFAFA. Sunken surfaces in light.
  static const Color grey50 = Color(0xFFFAFAFA);

  /// Grey 100, #F2F2F2. Muted surfaces (fields, chips) in light.
  static const Color grey100 = Color(0xFFF2F2F2);

  /// Grey 200, #E5E5E5. Subtle borders, skeletons and disabled fills in light.
  static const Color grey200 = Color(0xFFE5E5E5);

  /// Grey 300, #D4D4D4. Hover fills and disabled borders in light.
  static const Color grey300 = Color(0xFFD4D4D4);

  /// Grey 400, #A3A3A3. Secondary text in dark.
  static const Color grey400 = Color(0xFFA3A3A3);

  /// Grey 500, #737373. Strong (3:1+) control borders and disabled text.
  static const Color grey500 = Color(0xFF737373);

  /// Grey 600, #525252. Secondary text in light.
  static const Color grey600 = Color(0xFF525252);

  /// Grey 700, #404040. Disabled borders and hover fills in dark.
  static const Color grey700 = Color(0xFF404040);

  /// Grey 800, #262626. Muted surfaces and subtle borders in dark.
  static const Color grey800 = Color(0xFF262626);

  /// Grey 900, #1A1A1A. Raised surfaces (cards, sheets) in dark.
  static const Color grey900 = Color(0xFF1A1A1A);

  /// The ramp in order, lightest to darkest, for documentation and tests.
  static const Map<String, Color> ramp = {
    'white': white,
    'grey50': grey50,
    'grey100': grey100,
    'grey200': grey200,
    'grey300': grey300,
    'grey400': grey400,
    'grey500': grey500,
    'grey600': grey600,
    'grey700': grey700,
    'grey800': grey800,
    'grey900': grey900,
    'black': black,
  };
}

/// The semantic colour roles every Contrast component reads.
///
/// Two complete sets ship: [light] (grey-50 canvas, white surfaces, black
/// ink) and [dark] (black canvas, grey-900 surfaces, white ink). They are built from the same roles, so a
/// component never asks which theme it is in.
///
/// Hierarchy, state and status are expressed without hue:
/// * **hierarchy** — ink weight ([textPrimary] vs [textSecondary]) and
///   surface steps ([canvas], [surface], [surfaceMuted]);
/// * **selection / active** — a solid [selected] fill with [onSelected]
///   content, or a [ContrastStroke.strong] outline in [borderSelected];
/// * **status** — an icon, a word and a heavier stroke in [status]; never a
///   colour.
///
/// Use for: every colour in a component. Don't use for: brand
/// illustrations (see GUIDELINES.md, "Theming & extending").
@immutable
class ContrastColors {
  /// A full set of roles. Prefer [light] / [dark] and [copyWith].
  const ContrastColors({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceSunken,
    required this.surfaceMuted,
    required this.surfaceHover,
    required this.surfaceInverse,
    required this.onSurfaceInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderSelected,
    required this.borderDisabled,
    required this.action,
    required this.onAction,
    required this.actionDisabled,
    required this.onActionDisabled,
    required this.selected,
    required this.onSelected,
    required this.status,
    required this.focus,
    required this.scrim,
    required this.skeleton,
    required this.shadow,
  });

  /// Light theme: a grey-50 canvas with white surfaces (cards, sheets,
  /// the navigation island) on it, black ink.
  static const ContrastColors light = ContrastColors(
    brightness: Brightness.light,
    canvas: ContrastPalette.grey50,
    surface: ContrastPalette.white,
    surfaceSunken: ContrastPalette.grey50,
    surfaceMuted: ContrastPalette.grey100,
    surfaceHover: ContrastPalette.grey200,
    surfaceInverse: ContrastPalette.black,
    onSurfaceInverse: ContrastPalette.white,
    textPrimary: ContrastPalette.black,
    textSecondary: ContrastPalette.grey600,
    textDisabled: ContrastPalette.grey500,
    borderSubtle: ContrastPalette.grey200,
    borderStrong: ContrastPalette.grey500,
    borderSelected: ContrastPalette.black,
    borderDisabled: ContrastPalette.grey300,
    action: ContrastPalette.black,
    onAction: ContrastPalette.white,
    actionDisabled: ContrastPalette.grey200,
    onActionDisabled: ContrastPalette.grey600,
    selected: ContrastPalette.black,
    onSelected: ContrastPalette.white,
    status: ContrastPalette.black,
    focus: ContrastPalette.black,
    scrim: Color(0x8C000000),
    skeleton: ContrastPalette.grey200,
    shadow: Color(0x1F000000),
  );

  /// Dark theme: black canvas, white ink.
  static const ContrastColors dark = ContrastColors(
    brightness: Brightness.dark,
    canvas: ContrastPalette.black,
    surface: ContrastPalette.grey900,
    surfaceSunken: ContrastPalette.black,
    surfaceMuted: ContrastPalette.grey800,
    surfaceHover: ContrastPalette.grey700,
    surfaceInverse: ContrastPalette.white,
    onSurfaceInverse: ContrastPalette.black,
    textPrimary: ContrastPalette.white,
    textSecondary: ContrastPalette.grey400,
    textDisabled: ContrastPalette.grey500,
    borderSubtle: ContrastPalette.grey800,
    borderStrong: ContrastPalette.grey500,
    borderSelected: ContrastPalette.white,
    borderDisabled: ContrastPalette.grey700,
    action: ContrastPalette.white,
    onAction: ContrastPalette.black,
    actionDisabled: ContrastPalette.grey800,
    onActionDisabled: ContrastPalette.grey400,
    selected: ContrastPalette.white,
    onSelected: ContrastPalette.black,
    status: ContrastPalette.white,
    focus: ContrastPalette.white,
    scrim: Color(0xB3000000),
    skeleton: ContrastPalette.grey800,
    shadow: Color(0x00000000),
  );

  /// Whether this is the light or the dark set.
  final Brightness brightness;

  /// The page background behind everything.
  final Color canvas;

  /// Cards, sheets, dialogs, bars: content containers.
  final Color surface;

  /// Recessed areas: page sections, table headers, code blocks.
  final Color surfaceSunken;

  /// Filled fields, unselected chips, tracks, quiet containers.
  final Color surfaceMuted;

  /// Hover and pressed fills on muted controls.
  final Color surfaceHover;

  /// Toasts, tooltips and other inverse callouts.
  final Color surfaceInverse;

  /// Text and icons on [surfaceInverse].
  final Color onSurfaceInverse;

  /// Headings, body text, primary icons. 21:1 on [canvas].
  final Color textPrimary;

  /// Supporting text, captions, placeholders. AA (4.5:1+) on every surface.
  final Color textSecondary;

  /// Disabled text and icons (exempt from contrast rules, still ~4.4:1).
  final Color textDisabled;

  /// Dividers and decorative card outlines (not relied on for meaning).
  final Color borderSubtle;

  /// Control outlines (fields, checkboxes, secondary buttons). 3:1+ on
  /// every surface, as WCAG 1.4.11 requires for UI components.
  final Color borderStrong;

  /// The 2dp outline of a selected choice, an error field, a status notice.
  final Color borderSelected;

  /// Outlines of disabled controls.
  final Color borderDisabled;

  /// The fill of the primary action.
  final Color action;

  /// Content on [action].
  final Color onAction;

  /// The fill of a disabled filled control.
  final Color actionDisabled;

  /// Content on [actionDisabled].
  final Color onActionDisabled;

  /// The solid fill of a selected / active item (tab, segment, nav item).
  final Color selected;

  /// Content on [selected].
  final Color onSelected;

  /// Status ink: icons and strokes of notices, errors and badges. Status is
  /// always paired with an icon and words, never carried by this alone.
  final Color status;

  /// The focus ring: the inverse of [canvas], 2dp, with a 2dp gap.
  final Color focus;

  /// The dimming layer behind dialogs and sheets.
  final Color scrim;

  /// Loading placeholders.
  final Color skeleton;

  /// Shadow ink for floating surfaces (transparent in dark, where floating
  /// surfaces use a [borderSubtle] outline instead).
  final Color shadow;

  /// Whether this is the dark set.
  bool get isDark => brightness == Brightness.dark;

  /// A copy with the given roles replaced.
  ContrastColors copyWith({
    Brightness? brightness,
    Color? canvas,
    Color? surface,
    Color? surfaceSunken,
    Color? surfaceMuted,
    Color? surfaceHover,
    Color? surfaceInverse,
    Color? onSurfaceInverse,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? borderSubtle,
    Color? borderStrong,
    Color? borderSelected,
    Color? borderDisabled,
    Color? action,
    Color? onAction,
    Color? actionDisabled,
    Color? onActionDisabled,
    Color? selected,
    Color? onSelected,
    Color? status,
    Color? focus,
    Color? scrim,
    Color? skeleton,
    Color? shadow,
  }) => ContrastColors(
    brightness: brightness ?? this.brightness,
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    surfaceSunken: surfaceSunken ?? this.surfaceSunken,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    surfaceHover: surfaceHover ?? this.surfaceHover,
    surfaceInverse: surfaceInverse ?? this.surfaceInverse,
    onSurfaceInverse: onSurfaceInverse ?? this.onSurfaceInverse,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textDisabled: textDisabled ?? this.textDisabled,
    borderSubtle: borderSubtle ?? this.borderSubtle,
    borderStrong: borderStrong ?? this.borderStrong,
    borderSelected: borderSelected ?? this.borderSelected,
    borderDisabled: borderDisabled ?? this.borderDisabled,
    action: action ?? this.action,
    onAction: onAction ?? this.onAction,
    actionDisabled: actionDisabled ?? this.actionDisabled,
    onActionDisabled: onActionDisabled ?? this.onActionDisabled,
    selected: selected ?? this.selected,
    onSelected: onSelected ?? this.onSelected,
    status: status ?? this.status,
    focus: focus ?? this.focus,
    scrim: scrim ?? this.scrim,
    skeleton: skeleton ?? this.skeleton,
    shadow: shadow ?? this.shadow,
  );

  /// Every role by name, for documentation, the gallery and tests.
  Map<String, Color> get roles => {
    'canvas': canvas,
    'surface': surface,
    'surfaceSunken': surfaceSunken,
    'surfaceMuted': surfaceMuted,
    'surfaceHover': surfaceHover,
    'surfaceInverse': surfaceInverse,
    'onSurfaceInverse': onSurfaceInverse,
    'textPrimary': textPrimary,
    'textSecondary': textSecondary,
    'textDisabled': textDisabled,
    'borderSubtle': borderSubtle,
    'borderStrong': borderStrong,
    'borderSelected': borderSelected,
    'borderDisabled': borderDisabled,
    'action': action,
    'onAction': onAction,
    'actionDisabled': actionDisabled,
    'onActionDisabled': onActionDisabled,
    'selected': selected,
    'onSelected': onSelected,
    'status': status,
    'focus': focus,
    'scrim': scrim,
    'skeleton': skeleton,
    'shadow': shadow,
  };

  /// The foreground/background pairs Contrast promises, with the minimum
  /// ratio each must meet: 4.5 for text, 3 for UI strokes. Tests and the
  /// gallery check every pair.
  List<ContrastPair> get pairs => [
    ContrastPair('textPrimary / canvas', textPrimary, canvas, 4.5),
    ContrastPair('textPrimary / surface', textPrimary, surface, 4.5),
    ContrastPair('textPrimary / surfaceMuted', textPrimary, surfaceMuted, 4.5),
    ContrastPair('textSecondary / canvas', textSecondary, canvas, 4.5),
    ContrastPair('textSecondary / surface', textSecondary, surface, 4.5),
    ContrastPair(
      'textSecondary / surfaceMuted',
      textSecondary,
      surfaceMuted,
      4.5,
    ),
    ContrastPair('onAction / action', onAction, action, 4.5),
    ContrastPair(
      'onActionDisabled / actionDisabled',
      onActionDisabled,
      actionDisabled,
      4.5,
    ),
    ContrastPair('onSelected / selected', onSelected, selected, 4.5),
    ContrastPair(
      'onSurfaceInverse / surfaceInverse',
      onSurfaceInverse,
      surfaceInverse,
      4.5,
    ),
    ContrastPair('borderStrong / canvas', borderStrong, canvas, 3),
    ContrastPair('borderStrong / surface', borderStrong, surface, 3),
    ContrastPair('borderStrong / surfaceMuted', borderStrong, surfaceMuted, 3),
    ContrastPair('borderSelected / canvas', borderSelected, canvas, 3),
    ContrastPair('focus / canvas', focus, canvas, 3),
    ContrastPair('status / surface', status, surface, 4.5),
  ];

  /// The WCAG 2.x contrast ratio of two opaque colours (1 to 21).
  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  @override
  bool operator ==(Object other) =>
      other is ContrastColors && _listEq(other.roles.values, roles.values);

  @override
  int get hashCode => Object.hashAll(roles.values);

  static bool _listEq(Iterable<Color> a, Iterable<Color> b) {
    final la = a.toList();
    final lb = b.toList();
    if (la.length != lb.length) return false;
    for (var i = 0; i < la.length; i++) {
      if (la[i] != lb[i]) return false;
    }
    return true;
  }
}

/// A foreground/background colour pair and the minimum contrast it must meet.
@immutable
class ContrastPair {
  /// Names a pair; [minimum] is 4.5 for text and 3 for UI strokes.
  const ContrastPair(this.name, this.foreground, this.background, this.minimum);

  /// `foregroundRole / backgroundRole`.
  final String name;

  /// The ink.
  final Color foreground;

  /// The surface it sits on.
  final Color background;

  /// The ratio it must meet.
  final double minimum;

  /// The measured WCAG ratio.
  double get ratio => ContrastColors.contrastRatio(foreground, background);

  /// Whether [ratio] meets [minimum].
  bool get passes => ratio >= minimum;
}
