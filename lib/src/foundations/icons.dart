import 'package:flutter/material.dart';

/// The Contrast icon set: Material Symbols (Rounded) glyphs from Flutter's
/// built-in [Icons], named by meaning, not by shape.
///
/// Use for: every icon in a component or screen, so a product can swap the
/// whole set by mapping these names. Don't use for: illustrations.
/// Icons are 24dp by default ([ContrastSize.iconMd]); always pair an
/// icon-only control with a semantic label.
abstract final class ContrastIcons {
  // ── Navigation ──
  /// Back (mirrors in RTL).
  static const IconData back = Icons.arrow_back_rounded;

  /// Forward / next (mirrors in RTL).
  static const IconData forward = Icons.arrow_forward_rounded;

  /// Chevron to the trailing side, for rows that open (mirrors in RTL).
  static const IconData chevronForward = Icons.chevron_right_rounded;

  /// Chevron to the leading side (mirrors in RTL).
  static const IconData chevronBack = Icons.chevron_left_rounded;

  /// Expand / open a dropdown.
  static const IconData expand = Icons.expand_more_rounded;

  /// Collapse.
  static const IconData collapse = Icons.expand_less_rounded;

  /// Close a sheet, dialog or banner.
  static const IconData close = Icons.close_rounded;

  /// Overflow menu.
  static const IconData more = Icons.more_vert_rounded;

  /// Navigation drawer / menu.
  static const IconData menu = Icons.menu_rounded;

  /// Home destination.
  static const IconData home = Icons.home_rounded;

  /// Home, unselected.
  static const IconData homeOutline = Icons.home_outlined;

  // ── Actions ──
  /// Search.
  static const IconData search = Icons.search_rounded;

  /// Filter.
  static const IconData filter = Icons.tune_rounded;

  /// Sort.
  static const IconData sort = Icons.sort_rounded;

  /// Add / create.
  static const IconData add = Icons.add_rounded;

  /// Remove / decrease.
  static const IconData remove = Icons.remove_rounded;

  /// Edit.
  static const IconData edit = Icons.edit_outlined;

  /// Delete (destructive).
  static const IconData delete = Icons.delete_outline_rounded;

  /// Share.
  static const IconData share = Icons.ios_share_rounded;

  /// Copy.
  static const IconData copy = Icons.content_copy_rounded;

  /// Download.
  static const IconData download = Icons.download_rounded;

  /// Upload.
  static const IconData upload = Icons.upload_rounded;

  /// Refresh / retry.
  static const IconData refresh = Icons.refresh_rounded;

  /// Settings.
  static const IconData settings = Icons.settings_outlined;

  /// Calendar / date.
  static const IconData calendar = Icons.calendar_today_outlined;

  /// Clock / time.
  static const IconData time = Icons.schedule_rounded;

  /// Favourite, unselected.
  static const IconData favorite = Icons.favorite_border_rounded;

  /// Favourite, selected.
  static const IconData favoriteFilled = Icons.favorite_rounded;

  /// Bookmark, unselected.
  static const IconData bookmark = Icons.bookmark_border_rounded;

  /// Bookmark, selected.
  static const IconData bookmarkFilled = Icons.bookmark_rounded;

  /// Visibility on (show password).
  static const IconData visible = Icons.visibility_outlined;

  /// Visibility off (hide password).
  static const IconData hidden = Icons.visibility_off_outlined;

  /// Clear a field.
  static const IconData clear = Icons.cancel_rounded;

  /// Selected / done (also the success status).
  static const IconData check = Icons.check_rounded;

  /// External link (mirrors in RTL).
  static const IconData external = Icons.open_in_new_rounded;

  /// Logout.
  static const IconData logout = Icons.logout_rounded;

  // ── Objects ──
  /// Person / account.
  static const IconData person = Icons.person_outline_rounded;

  /// Notifications.
  static const IconData notifications = Icons.notifications_none_rounded;

  /// Cart / basket.
  static const IconData cart = Icons.shopping_bag_outlined;

  /// Payment card.
  static const IconData card = Icons.credit_card_rounded;

  /// Lock / secure.
  static const IconData lock = Icons.lock_outline_rounded;

  /// Location.
  static const IconData location = Icons.location_on_outlined;

  /// Mail.
  static const IconData mail = Icons.mail_outline_rounded;

  /// Phone.
  static const IconData phone = Icons.phone_outlined;

  /// Image.
  static const IconData image = Icons.image_outlined;

  /// Document / file.
  static const IconData file = Icons.description_outlined;

  /// Language / globe.
  static const IconData language = Icons.language_rounded;

  /// Dark mode.
  static const IconData darkMode = Icons.dark_mode_outlined;

  /// Light mode.
  static const IconData lightMode = Icons.light_mode_outlined;

  /// Offline / no connection.
  static const IconData offline = Icons.cloud_off_rounded;

  /// Empty inbox / nothing here.
  static const IconData empty = Icons.inbox_outlined;

  // ── Status (status is icon + words, never colour) ──
  /// Information.
  static const IconData info = Icons.info_outline_rounded;

  /// Success.
  static const IconData success = Icons.check_circle_outline_rounded;

  /// Warning.
  static const IconData warning = Icons.warning_amber_rounded;

  /// Error.
  static const IconData error = Icons.error_outline_rounded;

  /// Help.
  static const IconData help = Icons.help_outline_rounded;

  /// Every icon by name, for the gallery and audits.
  static const Map<String, IconData> all = {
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
    'bookmark': bookmark,
    'visible': visible,
    'hidden': hidden,
    'clear': clear,
    'check': check,
    'external': external,
    'logout': logout,
    'person': person,
    'notifications': notifications,
    'cart': cart,
    'card': card,
    'lock': lock,
    'location': location,
    'mail': mail,
    'phone': phone,
    'image': image,
    'file': file,
    'language': language,
    'darkMode': darkMode,
    'lightMode': lightMode,
    'offline': offline,
    'empty': empty,
    'info': info,
    'success': success,
    'warning': warning,
    'error': error,
    'help': help,
  };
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

  /// Something failed or blocks progress. Alert icon, 2dp border, a solid
  /// 4dp bar on the leading edge, bold title.
  error(ContrastIcons.error, 'Error');

  const ContrastStatus(this.icon, this.label);

  /// The status glyph.
  final IconData icon;

  /// The default English word read by screen readers before the message.
  final String label;

  /// Whether this status draws the strong (2dp) stroke.
  bool get isStrong => this == warning || this == error;
}
