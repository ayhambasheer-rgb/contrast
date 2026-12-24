import 'package:flutter/widgets.dart';

/// Fixed sizes: touch targets, control heights, icons, avatars, bars.
///
/// Use for: heights and widths of controls. Every interactive element has a
/// hit area of at least [minTouch] even when it draws smaller.
abstract final class ContrastSize {
  /// 48 — the minimum touch target on every interactive element.
  static const double minTouch = 48;

  /// The minimum touch target as a [Size].
  static const Size minTouchSize = Size.square(minTouch);

  /// 36 — the visual height of a small button and a chip (its hit area
  /// stays 48).
  static const double controlSm = 36;

  /// 48 — the default height of buttons, fields and list rows.
  static const double controlMd = 48;

  /// 56 — the large button height (primary, bottom-of-screen actions),
  /// and the height of text and search fields.
  static const double controlLg = 56;

  /// 40 — the visible disc of an icon button and of top-bar actions; the
  /// hit area around it stays [minTouch].
  static const double iconButton = 40;

  /// 16 — inline icons in small text, badges.
  static const double iconXs = 16;

  /// 20 — icons in buttons, chips and fields.
  static const double iconSm = 20;

  /// 24 — the default icon size.
  static const double iconMd = 24;

  /// 32 — feature icons in cards and notices.
  static const double iconLg = 32;

  /// 48 — empty-state and onboarding illustrations.
  static const double iconXl = 48;

  /// 24 — small avatars (inline with text).
  static const double avatarXs = 24;

  /// 32 — list and comment avatars.
  static const double avatarSm = 32;

  /// 40 — the default avatar.
  static const double avatarMd = 40;

  /// 56 — profile headers.
  static const double avatarLg = 56;

  /// 20 — the selection box of checkboxes and radios.
  static const double selectionBox = 20;

  /// 64 — the top bar height (48dp targets with 8dp above and below).
  static const double topBar = 64;

  /// 72 — the docked bottom navigation bar height (icon + label).
  static const double bottomNav = 72;

  /// 64 — the height of the floating navigation island (the default
  /// bottom navigation).
  static const double navIsland = 64;

  /// 208 — the default height of a carousel's media.
  static const double carousel = 208;

  /// 8 — the height of a page dot (and the width of an inactive one).
  static const double pageDot = 8;

  /// 24 — the width of the current page dot (an elongated pill).
  static const double pageDotActive = 24;

  /// 80 — the navigation rail width.
  static const double rail = 80;

  /// 4 — progress bar height.
  static const double progressTrack = 4;

  /// 20 — the minimum badge height (a count).
  static const double badge = 20;

  /// 8 — a dot badge.
  static const double badgeDot = 8;

  /// 640 — the readable maximum content width on tablets and desktop.
  static const double maxContentWidth = 640;

  /// 560 — the maximum dialog width.
  static const double maxDialogWidth = 560;

  /// 600 — the width at which navigation switches from bottom bar to rail.
  static const double railBreakpoint = 600;

  /// Every size by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'minTouch': minTouch,
    'controlSm': controlSm,
    'controlMd': controlMd,
    'controlLg': controlLg,
    'iconButton': iconButton,
    'iconXs': iconXs,
    'iconSm': iconSm,
    'iconMd': iconMd,
    'iconLg': iconLg,
    'iconXl': iconXl,
    'avatarXs': avatarXs,
    'avatarSm': avatarSm,
    'avatarMd': avatarMd,
    'avatarLg': avatarLg,
    'selectionBox': selectionBox,
    'topBar': topBar,
    'bottomNav': bottomNav,
    'navIsland': navIsland,
    'carousel': carousel,
    'pageDot': pageDot,
    'pageDotActive': pageDotActive,
    'rail': rail,
    'progressTrack': progressTrack,
    'badge': badge,
    'badgeDot': badgeDot,
    'maxContentWidth': maxContentWidth,
    'maxDialogWidth': maxDialogWidth,
    'railBreakpoint': railBreakpoint,
  };
}
