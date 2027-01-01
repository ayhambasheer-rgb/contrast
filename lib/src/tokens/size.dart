import 'package:flutter/widgets.dart';

/// Fixed sizes: touch targets, control heights, icons, avatars, bars.
///
/// Use for: heights and widths of controls. Every interactive element has a
/// hit area of at least [minTouch] even when it draws smaller (page dots,
/// [dotTarget], are the one exception).
abstract final class ContrastSize {
  // ── Controls ──

  /// 48 — the minimum touch target on every interactive element.
  static const double minTouch = 48;

  /// The minimum touch target as a [Size].
  static const Size minTouchSize = Size.square(minTouch);

  /// 24 — the target of a tappable page dot, the WCAG 2.2 minimum: swiping
  /// stays the main way to change slides, so the dots sit close to them.
  static const double dotTarget = 24;

  /// 40 — small buttons, segmented tracks and icon discs (the hit area stays
  /// [minTouch]).
  static const double controlSm = 40;

  /// 48 — secondary, outlined and text buttons.
  static const double controlMd = 48;

  /// 56 — the primary button, text fields and search.
  static const double controlLg = 56;

  /// 32 — chips and segment pills (the hit area stays [minTouch]).
  static const double chip = 32;

  /// 40 — the visible disc of an icon button; the hit area around it stays
  /// [minTouch].
  static const double iconButton = 40;

  /// 36 — compact stepper buttons.
  static const double controlCompact = 36;

  /// 84 — the least height of a tall option tile.
  static const double optionTall = 84;

  /// 20 — the ring of a radio.
  static const double selectionBox = 20;

  /// 32 — the least width of a stepper value.
  static const double stepperValue = 32;

  // ── Icons: picked by the text the icon sits beside ──

  /// 12 — a tick inside a small mark.
  static const double iconXxs = 12;

  /// 16 — beside 12–14 text: meta rows, tags, field errors.
  static const double iconXs = 16;

  /// 18 — inside buttons and chips.
  static const double iconControl = 18;

  /// 20 — tiles, notices and icon bubbles.
  static const double iconSm = 20;

  /// 24 — the default icon size.
  static const double iconMd = 24;

  /// 28 — the glyph inside an empty-state mark.
  static const double iconFeature = 28;

  /// 32 — feature icons in dialogs.
  static const double iconLg = 32;

  /// 44 — the glyph inside a [statusMark].
  static const double iconMark = 44;

  /// 48 — onboarding illustrations.
  static const double iconXl = 48;

  // ── Avatars, thumbnails and marks ──

  /// 28 — an author beside a chat bubble.
  static const double avatarXs = 28;

  /// 32 — inline people: review authors, comments.
  static const double avatarSm = 32;

  /// 48 — a person in a list row.
  static const double avatarMd = 48;

  /// 56 — people on cards.
  static const double avatarLg = 56;

  /// 72 — profile summaries.
  static const double avatarXl = 72;

  /// 80 — profile headers.
  static const double avatarHero = 80;

  /// 56 — a thumbnail in a list row or sheet header.
  static const double thumbSm = 56;

  /// 72 — a thumbnail in a basket row.
  static const double thumbLg = 72;

  /// 64 — the circle at the head of an empty state.
  static const double emptyMark = 64;

  /// 80 — the circle at the head of a confirmation.
  static const double statusMark = 80;

  // ── Bars ──

  /// 64 — the top bar height (48dp targets with 8dp above and below).
  static const double topBar = 64;

  /// 80 — the docked bottom navigation bar.
  static const double bottomNav = 80;

  /// 72 — the floating navigation island (the default bottom navigation).
  static const double navIsland = 72;

  /// 6 — the even gap between the island's edge and the current pill.
  static const double navIslandInset = 6;

  /// 56 — the share of the island each tab takes.
  static const double navIslandTab = 56;

  /// 0.8 — how much wider the current tab is than the others, in shares.
  static const double navIslandGrow = 0.8;

  /// 64 — the floating action bar.
  static const double actionBar = 64;

  /// 160 — the action bar's labelled pill.
  static const double barPill = 160;

  /// 80 — the navigation rail width.
  static const double rail = 80;

  /// 56 — a one-line list row or option tile.
  static const double listOneLine = 56;

  /// 72 — a two-line list row.
  static const double listTwoLine = 72;

  // ── Media ──

  /// 208 — the default height of a carousel's media.
  static const double carousel = 208;

  /// 320 — the photo at the top of a detail page.
  static const double heroMedia = 320;

  /// 200 — the full-bleed photo at the top of a sheet.
  static const double sheetPhoto = 200;

  /// 12 — the width of a resting page dot.
  static const double pageDot = 12;

  /// 32 — the width of the current page dot.
  static const double pageDotActive = 32;

  /// 6 — the height of page dots, status dots, typing dots.
  static const double dot = 6;

  // ── Tracks and badges ──

  /// 4 — progress bars, step segments and slider tracks.
  static const double progressTrack = 4;

  /// 6 — meters: rating shares, levels.
  static const double meterTrack = 6;

  /// 16 — the badge height (a count).
  static const double badge = 16;

  /// 6 — a dot badge.
  static const double badgeDot = 6;

  /// 24 — the least height of a tag.
  static const double tag = 24;

  /// 32 × 4 — the drag handle of a sheet.
  static const Size dragHandle = Size(32, 4);

  // ── Limits ──

  /// 280 — the widest chat bubble.
  static const double bubbleMax = 280;

  /// 600 — the widest toast.
  static const double maxToastWidth = 600;

  /// 640 — the readable maximum content width on tablets and desktop.
  static const double maxContentWidth = 640;

  /// 560 — the maximum dialog width.
  static const double maxDialogWidth = 560;

  /// 600 — the width at which navigation switches from bottom bar to rail.
  static const double railBreakpoint = 600;

  /// Every size by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'minTouch': minTouch,
    'dotTarget': dotTarget,
    'controlSm': controlSm,
    'controlMd': controlMd,
    'controlLg': controlLg,
    'chip': chip,
    'iconButton': iconButton,
    'controlCompact': controlCompact,
    'optionTall': optionTall,
    'selectionBox': selectionBox,
    'stepperValue': stepperValue,
    'iconXxs': iconXxs,
    'iconXs': iconXs,
    'iconControl': iconControl,
    'iconSm': iconSm,
    'iconMd': iconMd,
    'iconFeature': iconFeature,
    'iconLg': iconLg,
    'iconMark': iconMark,
    'iconXl': iconXl,
    'avatarXs': avatarXs,
    'avatarSm': avatarSm,
    'avatarMd': avatarMd,
    'avatarLg': avatarLg,
    'avatarXl': avatarXl,
    'avatarHero': avatarHero,
    'thumbSm': thumbSm,
    'thumbLg': thumbLg,
    'emptyMark': emptyMark,
    'statusMark': statusMark,
    'topBar': topBar,
    'bottomNav': bottomNav,
    'navIsland': navIsland,
    'navIslandInset': navIslandInset,
    'navIslandTab': navIslandTab,
    'navIslandGrow': navIslandGrow,
    'actionBar': actionBar,
    'barPill': barPill,
    'rail': rail,
    'listOneLine': listOneLine,
    'listTwoLine': listTwoLine,
    'carousel': carousel,
    'heroMedia': heroMedia,
    'sheetPhoto': sheetPhoto,
    'pageDot': pageDot,
    'pageDotActive': pageDotActive,
    'dot': dot,
    'progressTrack': progressTrack,
    'meterTrack': meterTrack,
    'badge': badge,
    'badgeDot': badgeDot,
    'tag': tag,
    'bubbleMax': bubbleMax,
    'maxToastWidth': maxToastWidth,
    'maxContentWidth': maxContentWidth,
    'maxDialogWidth': maxDialogWidth,
    'railBreakpoint': railBreakpoint,
  };
}
