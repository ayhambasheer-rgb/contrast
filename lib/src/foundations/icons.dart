import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../theme/contrast_theme.dart';
import '../tokens/tokens.dart';

export 'package:hugeicons/hugeicons.dart' show HugeIcons;

/// Icon data in Hugeicons' vector format: a list of SVG elements, each a
/// `[tag, attributes]` pair. Render it with [ContrastIcon].
typedef ContrastIconData = List<List<dynamic>>;

/// The Contrast icon set: Hugeicons **stroke-rounded**, named by meaning,
/// not by shape.
///
/// Use for: every icon in a component or screen, so a product can swap the
/// whole set by remapping these names. Render with [ContrastIcon] — never
/// with Material's `Icon` / `Icons`. The full Hugeicons set stays reachable
/// through [HugeIcons] for one-off needs; promote anything used twice into
/// this list. Don't use for: illustrations.
///
/// Icons are 24dp by default ([ContrastSize.iconMd]); an icon-only control
/// always carries a semantic label. Icons in [directional] point along the
/// reading direction and mirror in right-to-left automatically.
abstract final class ContrastIcons {
  // ── Navigation ──
  /// Back (mirrors in RTL).
  static const ContrastIconData back = HugeIcons.strokeRoundedArrowLeft02;

  /// Forward / next (mirrors in RTL).
  static const ContrastIconData forward = HugeIcons.strokeRoundedArrowRight02;

  /// Chevron to the trailing side, for rows that open (mirrors in RTL).
  static const ContrastIconData chevronForward =
      HugeIcons.strokeRoundedArrowRight01;

  /// Chevron to the leading side (mirrors in RTL).
  static const ContrastIconData chevronBack =
      HugeIcons.strokeRoundedArrowLeft01;

  /// Expand / open a dropdown.
  static const ContrastIconData expand = HugeIcons.strokeRoundedArrowDown01;

  /// Collapse.
  static const ContrastIconData collapse = HugeIcons.strokeRoundedArrowUp01;

  /// Close a sheet, dialog or banner.
  static const ContrastIconData close = HugeIcons.strokeRoundedCancel01;

  /// Overflow menu.
  static const ContrastIconData more = HugeIcons.strokeRoundedMoreVertical;

  /// Navigation drawer / menu.
  static const ContrastIconData menu = HugeIcons.strokeRoundedMenu01;

  /// Home destination.
  static const ContrastIconData home = HugeIcons.strokeRoundedHome01;

  /// Home, unselected. The same glyph as [home]: in Contrast the selected
  /// destination is carried by the pill indicator, not by a filled glyph.
  static const ContrastIconData homeOutline = HugeIcons.strokeRoundedHome01;

  // ── Actions ──
  /// Search.
  static const ContrastIconData search = HugeIcons.strokeRoundedSearch01;

  /// Filter.
  static const ContrastIconData filter =
      HugeIcons.strokeRoundedFilterHorizontal;

  /// Sort.
  static const ContrastIconData sort = HugeIcons.strokeRoundedSortByDown02;

  /// Add / create.
  static const ContrastIconData add = HugeIcons.strokeRoundedAdd01;

  /// Remove / decrease.
  static const ContrastIconData remove = HugeIcons.strokeRoundedRemove01;

  /// Edit.
  static const ContrastIconData edit = HugeIcons.strokeRoundedEdit02;

  /// Delete (destructive).
  static const ContrastIconData delete = HugeIcons.strokeRoundedDelete02;

  /// Share.
  static const ContrastIconData share = HugeIcons.strokeRoundedShare08;

  /// Copy.
  static const ContrastIconData copy = HugeIcons.strokeRoundedCopy01;

  /// Download.
  static const ContrastIconData download = HugeIcons.strokeRoundedDownload04;

  /// Upload.
  static const ContrastIconData upload = HugeIcons.strokeRoundedUpload04;

  /// Refresh / retry.
  static const ContrastIconData refresh = HugeIcons.strokeRoundedRefresh;

  /// Settings.
  static const ContrastIconData settings = HugeIcons.strokeRoundedSettings02;

  /// Calendar / date.
  static const ContrastIconData calendar = HugeIcons.strokeRoundedCalendar03;

  /// Clock / time.
  static const ContrastIconData time = HugeIcons.strokeRoundedClock01;

  /// Favourite, unselected.
  static const ContrastIconData favorite = HugeIcons.strokeRoundedFavourite;

  /// Favourite, selected: the same outline, filled.
  static final ContrastIconData favoriteFilled = filled(favorite);

  /// Bookmark, unselected.
  static const ContrastIconData bookmark = HugeIcons.strokeRoundedBookmark02;

  /// Bookmark, selected: the same outline, filled.
  static final ContrastIconData bookmarkFilled = filled(bookmark);

  /// Visibility on (show password).
  static const ContrastIconData visible = HugeIcons.strokeRoundedView;

  /// Visibility off (hide password).
  static const ContrastIconData hidden = HugeIcons.strokeRoundedViewOff;

  /// Clear a field.
  static const ContrastIconData clear = HugeIcons.strokeRoundedCancelCircle;

  /// Selected / done.
  static const ContrastIconData check = HugeIcons.strokeRoundedTick02;

  /// External link (mirrors in RTL).
  static const ContrastIconData external =
      HugeIcons.strokeRoundedArrowUpRight01;

  /// Link.
  static const ContrastIconData link = HugeIcons.strokeRoundedLink01;

  /// Logout (mirrors in RTL).
  static const ContrastIconData logout = HugeIcons.strokeRoundedLogout03;

  // ── Objects ──
  /// Person / account.
  static const ContrastIconData person = HugeIcons.strokeRoundedUser;

  /// Notifications.
  static const ContrastIconData notifications =
      HugeIcons.strokeRoundedNotification03;

  /// Notifications turned off.
  static const ContrastIconData notificationsOff =
      HugeIcons.strokeRoundedNotificationOff03;

  /// Cart / basket.
  static const ContrastIconData cart = HugeIcons.strokeRoundedShoppingBag02;

  /// Payment card.
  static const ContrastIconData card = HugeIcons.strokeRoundedCreditCard;

  /// Lock / secure.
  static const ContrastIconData lock = HugeIcons.strokeRoundedSquareLock02;

  /// Location.
  static const ContrastIconData location = HugeIcons.strokeRoundedLocation01;

  /// Mail.
  static const ContrastIconData mail = HugeIcons.strokeRoundedMail01;

  /// Phone.
  static const ContrastIconData phone = HugeIcons.strokeRoundedCall;

  /// Image.
  static const ContrastIconData image = HugeIcons.strokeRoundedImage01;

  /// Document / file.
  static const ContrastIconData file = HugeIcons.strokeRoundedFile01;

  /// Language / globe.
  static const ContrastIconData language = HugeIcons.strokeRoundedGlobe02;

  /// Reading direction (LTR / RTL switch).
  static const ContrastIconData textDirection =
      HugeIcons.strokeRoundedLeftToRightListBullet;

  /// Dark mode.
  static const ContrastIconData darkMode = HugeIcons.strokeRoundedMoon02;

  /// Light mode.
  static const ContrastIconData lightMode = HugeIcons.strokeRoundedSun03;

  /// Offline / no connection.
  static const ContrastIconData offline = HugeIcons.strokeRoundedWifiOff01;

  /// Empty inbox / nothing here.
  static const ContrastIconData empty = HugeIcons.strokeRoundedInbox;

  /// Star / rating, outlined.
  static const ContrastIconData star = HugeIcons.strokeRoundedStar;

  /// Star, solid: ratings and the rating input.
  static final ContrastIconData starFilled = filled(star);

  /// Send a message (points along the reading direction; mirrors in RTL).
  static const ContrastIconData send = HugeIcons.strokeRoundedSent;

  /// Stop something that is running.
  static const ContrastIconData stop = HugeIcons.strokeRoundedStop;

  /// Attach a file.
  static const ContrastIconData attach = HugeIcons.strokeRoundedAttachment01;

  /// Ticket / pass.
  static const ContrastIconData ticket = HugeIcons.strokeRoundedTicket01;

  /// Discount / voucher.
  static const ContrastIconData discount = HugeIcons.strokeRoundedDiscount;

  /// Route between two places.
  static const ContrastIconData route = HugeIcons.strokeRoundedRoute01;

  /// Palette / foundations.
  static const ContrastIconData palette = HugeIcons.strokeRoundedPaintBoard;

  /// Grid of components / apps.
  static const ContrastIconData grid = HugeIcons.strokeRoundedDashboardSquare01;

  /// Layout / patterns.
  static const ContrastIconData layout = HugeIcons.strokeRoundedLayout01;

  /// Book / guidelines / docs.
  static const ContrastIconData book = HugeIcons.strokeRoundedBookOpen01;

  // ── Status (status is icon + words, never colour) ──
  // Four distinct silhouettes so status reads at a glance without colour:
  // circle + i, circle + tick, triangle + !, diamond + !.

  /// Information: a circle with an "i".
  static const ContrastIconData info = HugeIcons.strokeRoundedInformationCircle;

  /// Success: a circle with a tick.
  static const ContrastIconData success =
      HugeIcons.strokeRoundedCheckmarkCircle02;

  /// Warning: a triangle with "!".
  static const ContrastIconData warning = HugeIcons.strokeRoundedAlert02;

  /// Error: a diamond with "!" — a different outline from info and warning.
  static const ContrastIconData error = HugeIcons.strokeRoundedAlertDiamond;

  /// Help.
  static const ContrastIconData help = HugeIcons.strokeRoundedHelpCircle;

  /// Icons that point along the reading direction and mirror in RTL.
  static final Set<ContrastIconData> directional = Set.identity()
    ..addAll([
      back,
      forward,
      chevronBack,
      chevronForward,
      external,
      logout,
      send,
    ]);

  /// Whether [icon] points along the reading direction (mirrors in RTL).
  static bool isDirectional(ContrastIconData icon) =>
      directional.contains(icon);

  /// The solid form of a closed stroke glyph (a selected heart or bookmark):
  /// the same outline, filled with the icon colour. Hugeicons' free set is
  /// stroke-only, so the fill axis is drawn by filling the outline.
  static ContrastIconData filled(ContrastIconData icon) => [
    for (final e in icon)
      [
        e[0],
        {...(e[1] as Map<String, dynamic>), 'fill': 'currentColor'},
      ],
  ];

  /// Every icon by name, for the gallery and audits.
  static final Map<String, ContrastIconData> all = {
    'back': back,
    'forward': forward,
    'chevronForward': chevronForward,
    'chevronBack': chevronBack,
    'expand': expand,
    'collapse': collapse,
    'close': close,
    'more': more,
    'menu': menu,
    'home': home,
    'search': search,
    'filter': filter,
    'sort': sort,
    'add': add,
    'remove': remove,
    'edit': edit,
    'delete': delete,
    'share': share,
    'copy': copy,
    'download': download,
    'upload': upload,
    'refresh': refresh,
    'settings': settings,
    'calendar': calendar,
    'time': time,
    'favorite': favorite,
    'favoriteFilled': favoriteFilled,
    'bookmark': bookmark,
    'bookmarkFilled': bookmarkFilled,
    'visible': visible,
    'hidden': hidden,
    'clear': clear,
    'check': check,
    'external': external,
    'link': link,
    'logout': logout,
    'person': person,
    'notifications': notifications,
    'notificationsOff': notificationsOff,
    'cart': cart,
    'card': card,
    'lock': lock,
    'location': location,
    'mail': mail,
    'phone': phone,
    'image': image,
    'file': file,
    'language': language,
    'textDirection': textDirection,
    'darkMode': darkMode,
    'lightMode': lightMode,
    'offline': offline,
    'empty': empty,
    'star': star,
    'starFilled': starFilled,
    'send': send,
    'stop': stop,
    'attach': attach,
    'ticket': ticket,
    'discount': discount,
    'route': route,
    'palette': palette,
    'grid': grid,
    'layout': layout,
    'book': book,
    'info': info,
    'success': success,
    'warning': warning,
    'error': error,
    'help': help,
  };
}

/// Renders a [ContrastIconData] glyph.
///
/// * **Size** — [size], else the nearest [IconTheme] size, else
///   [ContrastSize.iconMd]. Always pass a [ContrastSize] icon token.
/// * **Colour** — [color], else the nearest [IconTheme] colour (so it
///   follows button, chip and navigation foregrounds), else
///   [ContrastColors.textPrimary].
/// * **Stroke** — one weight everywhere: 1.5dp at 24dp, scaled with the
///   icon so small icons stay legible and large ones refined.
/// * **Direction** — icons in [ContrastIcons.directional] mirror in RTL.
/// * **Semantics** — decorative (excluded) unless [semanticLabel] is set,
///   in which case it is announced as an image.
///
/// Use for: every icon. Don't use for: Material's `Icon(Icons.x)` — Contrast
/// ships no Material glyphs.
class ContrastIcon extends StatelessWidget {
  /// Draws [icon].
  const ContrastIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  /// The glyph, from [ContrastIcons].
  final ContrastIconData icon;

  /// The size in dp; prefer a [ContrastSize] icon token.
  final double? size;

  /// The colour; prefer a [ContrastColors] role.
  final Color? color;

  /// Read by screen readers. Leave null for icons beside text.
  final String? semanticLabel;

  /// The Hugeicons stroke width (in its 24-unit view box) for an icon drawn
  /// at [size]: 1.5dp at 24, growing at half the rate of the icon so a 16dp
  /// icon is not hairline-thin and a 48dp one is not heavy.
  static double strokeFor(double size) {
    final rendered = 1.5 * (0.5 + 0.5 * size / ContrastSize.iconMd);
    return rendered * 24 / size;
  }

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? ContrastSize.iconMd;
    final base = color ?? theme.color ?? context.colors.textPrimary;
    final opacity = theme.opacity ?? 1;
    // Like Material's Icon: under tight constraints the box grows but the
    // glyph keeps its size, centred.
    final glyph = SizedBox.square(
      dimension: s,
      child: Center(
        child: SizedBox.square(
          dimension: s,
          child: HugeIcon(
            icon: icon,
            size: s,
            color: opacity < 1
                ? base.withValues(alpha: base.a * opacity)
                : base,
            strokeWidth: strokeFor(s),
            matchTextDirection: ContrastIcons.isDirectional(icon),
          ),
        ),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: glyph)
        : Semantics(label: semanticLabel, image: true, child: glyph);
  }
}

/// Status in Contrast: conveyed by an icon, a word and a stroke weight —
/// never by colour. Every status component (notice, toast, tag, field
/// error, badge) takes one of these.
enum ContrastStatus {
  /// Neutral information. Info icon, hairline border.
  info(ContrastIcons.info, 'Info'),

  /// Something worked. Check icon, hairline border.
  success(ContrastIcons.success, 'Success'),

  /// Attention needed soon. Triangle icon, 2dp border.
  warning(ContrastIcons.warning, 'Warning'),

  /// Something failed or blocks progress. Diamond alert icon, 2dp border,
  /// a solid 4dp bar on the leading edge, bold title.
  error(ContrastIcons.error, 'Error');

  const ContrastStatus(this.icon, this.label);

  /// The status glyph.
  final ContrastIconData icon;

  /// The default English word read by screen readers before the message.
  final String label;

  /// Whether this status draws the strong (2dp) stroke.
  bool get isStrong => this == warning || this == error;
}
