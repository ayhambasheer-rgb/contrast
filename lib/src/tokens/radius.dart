// contrast-ignore-file: raw-radius — this file defines the radius tokens.
import 'package:flutter/widgets.dart';

/// Corner radii. Contrast has two shape families:
///
/// * **Pills for controls** — every single-line thing you press, toggle or
///   read as a label (buttons, chips, segments, tabs, search, steppers,
///   badges, tags, tooltips, single-line toasts, navigation indicators) is
///   fully rounded: [control] = [full].
/// * **Rounded rectangles for containers** — anything that holds content
///   of unknown height (cards, notices, dialogs, sheets, tables, text
///   fields, the date picker) keeps a finite radius, because a stadium on a
///   tall box reads as a blob and wastes corner space. Toasts and tooltips
///   use a radius equal to half their one-line height, so they are pills
///   at one line and rounded rectangles when they wrap.
///
/// Use the semantic radii ([control], [field], [card], [container],
/// [dialog]) in components; the raw steps exist for the scale and docs.
/// Don't use for: mixing radii inside one component (inner radius = outer
/// radius - inset).
abstract final class ContrastRadius {
  /// 0 — tables' inner cells, dividers, full-bleed media.
  static const double none = 0;

  /// 4 — checkboxes, skeleton lines.
  static const double sm = 4;

  /// 8 — menus, data tables, small media.
  static const double md = 8;

  /// 12 — text fields, notices, multi-line toasts.
  static const double lg = 12;

  /// 16 — carousel media, tooltips (a pill at one line), large media.
  static const double xl = 16;

  /// 20 — cards.
  static const double xxl = 20;

  /// 28 — dialogs, the top corners of bottom sheets, and toasts (a pill at
  /// one line, a rounded rectangle when the message wraps).
  static const double xxxl = 28;

  /// 999 — pills and circles: every control, avatars, progress tracks.
  static const double full = 999;

  // ── Semantic radii ──

  /// The radius of every single-line control: a pill ([full]).
  static const double control = full;

  /// Single- and multi-line text fields ([lg]). A field carries a label
  /// above and helper or error text below and may grow to several lines,
  /// so it stays a rounded rectangle; search, which is one line with no
  /// label, is a pill.
  static const double field = lg;

  /// Cards ([xxl]).
  static const double card = xxl;

  /// Notices, multi-line toasts and other inline containers ([lg]).
  static const double container = lg;

  /// Dialogs, the date picker and the top corners of bottom sheets
  /// ([xxxl]).
  static const double dialog = xxxl;

  /// Toasts ([xxxl] = half of [ContrastSize.controlLg]): a single-line toast
  /// is exactly a pill; a wrapped one becomes a rounded rectangle instead
  /// of a blob.
  static const double toast = xxxl;

  /// Tooltips ([xl]): a pill at one line, rounded when it wraps.
  static const double tooltip = xl;

  /// Carousel and other large media ([xl]).
  static const double media = xl;

  /// Menus and data tables ([md]).
  static const double menu = md;

  /// Every step by name, for documentation and the gallery.
  static const Map<String, double> all = {
    'none': none,
    'sm': sm,
    'md': md,
    'lg': lg,
    'xl': xl,
    'xxl': xxl,
    'xxxl': xxxl,
    'full': full,
  };

  /// The semantic radii by name, for documentation and the gallery.
  static const Map<String, double> semantic = {
    'control': control,
    'field': field,
    'card': card,
    'container': container,
    'dialog': dialog,
    'toast': toast,
    'tooltip': tooltip,
    'media': media,
    'menu': menu,
  };

  /// [sm] on all corners.
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));

  /// [md] on all corners.
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));

  /// [lg] on all corners.
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));

  /// [xl] on all corners.
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));

  /// [xxl] on all corners.
  static const BorderRadius xxlAll = BorderRadius.all(Radius.circular(xxl));

  /// [xxxl] on all corners.
  static const BorderRadius xxxlAll = BorderRadius.all(Radius.circular(xxxl));

  /// [full] on all corners.
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));

  /// [control] on all corners (a pill).
  static const BorderRadius controlAll = fullAll;

  /// [field] on all corners.
  static const BorderRadius fieldAll = lgAll;

  /// [card] on all corners.
  static const BorderRadius cardAll = xxlAll;

  /// [container] on all corners.
  static const BorderRadius containerAll = lgAll;

  /// [dialog] on all corners.
  static const BorderRadius dialogAll = xxxlAll;

  /// [toast] on all corners.
  static const BorderRadius toastAll = xxxlAll;

  /// [tooltip] on all corners.
  static const BorderRadius tooltipAll = xlAll;

  /// [media] on all corners.
  static const BorderRadius mediaAll = xlAll;

  /// [menu] on all corners.
  static const BorderRadius menuAll = mdAll;

  /// [dialog] on the top corners only (bottom sheets).
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(dialog),
  );
}

/// Shapes built from [ContrastRadius], for `shape:` parameters and focus
/// rings. Components use these, never an ad-hoc border.
abstract final class ContrastShape {
  /// A pill: every single-line control (buttons, chips, segments, tab
  /// indicators, search, steppers, tags, navigation indicators).
  static const OutlinedBorder pill = StadiumBorder();

  /// A circle: icon buttons, avatars, page dots.
  static const OutlinedBorder circle = CircleBorder();

  /// Text fields.
  static const OutlinedBorder field = RoundedRectangleBorder(
    borderRadius: ContrastRadius.fieldAll,
  );

  /// Cards.
  static const OutlinedBorder card = RoundedRectangleBorder(
    borderRadius: ContrastRadius.cardAll,
  );

  /// Notices and other inline containers.
  static const OutlinedBorder container = RoundedRectangleBorder(
    borderRadius: ContrastRadius.containerAll,
  );

  /// Toasts.
  static const OutlinedBorder toast = RoundedRectangleBorder(
    borderRadius: ContrastRadius.toastAll,
  );

  /// Dialogs and the date picker.
  static const OutlinedBorder dialog = RoundedRectangleBorder(
    borderRadius: ContrastRadius.dialogAll,
  );

  /// Menus and tables.
  static const OutlinedBorder menu = RoundedRectangleBorder(
    borderRadius: ContrastRadius.menuAll,
  );

  /// Checkbox boxes and skeleton lines.
  static const OutlinedBorder small = RoundedRectangleBorder(
    borderRadius: ContrastRadius.smAll,
  );
}
