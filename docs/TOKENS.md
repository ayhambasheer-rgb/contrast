# Contrast tokens

Every token, its value and its purpose. Generated from `lib/src/tokens` by `tool/generate_tokens_md.py` — do not edit by hand. Read tokens in code (`ContrastSpace.lg`, `context.colors.textPrimary`, `context.type.bodyLarge`); never copy the raw values into widgets.

## Palette (raw)

Raw values only. Components read the semantic roles below.

| Token | Value | Use |
|---|---|---|
| `ContrastPalette.black` | `Color(0xFF000000)` | Pure black, #000000. Primary text and actions in light; canvas in dark. |
| `ContrastPalette.white` | `Color(0xFFFFFFFF)` | Pure white, #FFFFFF. Canvas in light; primary text and actions in dark. |
| `ContrastPalette.grey50` | `Color(0xFFFAFAFA)` | Grey 50, #FAFAFA. Sunken surfaces in light. |
| `ContrastPalette.grey100` | `Color(0xFFF2F2F2)` | Grey 100, #F2F2F2. Muted surfaces (fields, chips) in light. |
| `ContrastPalette.grey200` | `Color(0xFFE5E5E5)` | Grey 200, #E5E5E5. Subtle borders, skeletons and disabled fills in light. |
| `ContrastPalette.grey300` | `Color(0xFFD4D4D4)` | Grey 300, #D4D4D4. Hover fills and disabled borders in light. |
| `ContrastPalette.grey400` | `Color(0xFFA3A3A3)` | Grey 400, #A3A3A3. Secondary text in dark. |
| `ContrastPalette.grey500` | `Color(0xFF737373)` | Grey 500, #737373. Strong (3:1+) control borders and disabled text. |
| `ContrastPalette.grey600` | `Color(0xFF525252)` | Grey 600, #525252. Secondary text in light. |
| `ContrastPalette.grey700` | `Color(0xFF404040)` | Grey 700, #404040. Disabled borders and hover fills in dark. |
| `ContrastPalette.grey800` | `Color(0xFF262626)` | Grey 800, #262626. Muted surfaces and subtle borders in dark. |
| `ContrastPalette.grey900` | `Color(0xFF1A1A1A)` | Grey 900, #1A1A1A. Raised surfaces (cards, sheets) in dark. |

## Colour roles

Semantic roles read by every component through `context.colors`. Light and dark are generated from the same roles.

| Role | Light | Dark | Use |
|---|---|---|---|
| `canvas` | `grey50 #FAFAFA` | `black #000000` | The page background behind everything. |
| `surface` | `white #FFFFFF` | `grey900 #1A1A1A` | Cards, sheets, dialogs, bars: content containers. |
| `surfaceSunken` | `grey50 #FAFAFA` | `black #000000` | Recessed areas: page sections, table headers, code blocks. |
| `surfaceMuted` | `grey100 #F2F2F2` | `grey800 #262626` | Filled fields, unselected chips, tracks, quiet containers. |
| `surfaceHover` | `grey200 #E5E5E5` | `grey700 #404040` | Hover and pressed fills on muted controls. |
| `surfaceInverse` | `black #000000` | `white #FFFFFF` | Toasts, tooltips and other inverse callouts. |
| `onSurfaceInverse` | `white #FFFFFF` | `black #000000` | Text and icons on [surfaceInverse]. |
| `textPrimary` | `black #000000` | `white #FFFFFF` | Headings, body text, primary icons. 21:1 on [canvas]. |
| `textSecondary` | `grey600 #525252` | `grey400 #A3A3A3` | Supporting text, captions, placeholders. AA (4.5:1+) on every surface. |
| `textDisabled` | `grey500 #737373` | `grey500 #737373` | Disabled text and icons (exempt from contrast rules, still ~4.4:1). |
| `borderSubtle` | `grey200 #E5E5E5` | `grey800 #262626` | Dividers and decorative card outlines (not relied on for meaning). |
| `borderStrong` | `grey500 #737373` | `grey500 #737373` | Control outlines (fields, checkboxes, secondary buttons). 3:1+ on every surface, as WCAG 1.4.11 requires for UI components. |
| `borderSelected` | `black #000000` | `white #FFFFFF` | The 2dp outline of a selected choice, an error field, a status notice. |
| `borderDisabled` | `grey300 #D4D4D4` | `grey700 #404040` | Outlines of disabled controls. |
| `action` | `black #000000` | `white #FFFFFF` | The fill of the primary action. |
| `onAction` | `white #FFFFFF` | `black #000000` | Content on [action]. |
| `actionDisabled` | `grey200 #E5E5E5` | `grey800 #262626` | The fill of a disabled filled control. |
| `onActionDisabled` | `grey600 #525252` | `grey400 #A3A3A3` | Content on [actionDisabled]. |
| `selected` | `black #000000` | `white #FFFFFF` | The solid fill of a selected / active item (tab, segment, nav item). |
| `onSelected` | `white #FFFFFF` | `black #000000` | Content on [selected]. |
| `status` | `black #000000` | `white #FFFFFF` | Status ink: icons and strokes of notices, errors and badges. Status is always paired with an icon and words, never carried by this alone. |
| `focus` | `black #000000` | `white #FFFFFF` | The focus ring: the inverse of [canvas], 2dp, with a 2dp gap. |
| `scrim` | `#000000 @ 55%` | `#000000 @ 70%` | The dimming layer behind dialogs and sheets. |
| `skeleton` | `grey200 #E5E5E5` | `grey800 #262626` | Loading placeholders. |
| `shadow` | `#000000 @ 12%` | `#000000 @ 0%` | Shadow ink for floating surfaces (transparent in dark, where floating surfaces use a [borderSubtle] outline instead). |

### Contrast pairs

Measured WCAG ratios for every promised pair (text needs 4.5:1, UI strokes 3:1). The test suite fails if any pair drops below its minimum.

| Pair | Light | Dark | Minimum |
|---|---|---|---|
| textPrimary / canvas | 20.12:1 | 21.00:1 | 4.5:1 |
| textPrimary / surface | 21.00:1 | 17.40:1 | 4.5:1 |
| textPrimary / surfaceMuted | 18.76:1 | 15.13:1 | 4.5:1 |
| textSecondary / canvas | 7.49:1 | 8.33:1 | 4.5:1 |
| textSecondary / surface | 7.81:1 | 6.90:1 | 4.5:1 |
| textSecondary / surfaceMuted | 6.98:1 | 6.00:1 | 4.5:1 |
| onAction / action | 21.00:1 | 21.00:1 | 4.5:1 |
| onActionDisabled / actionDisabled | 6.20:1 | 6.00:1 | 4.5:1 |
| onSelected / selected | 21.00:1 | 21.00:1 | 4.5:1 |
| onSurfaceInverse / surfaceInverse | 21.00:1 | 21.00:1 | 4.5:1 |
| borderStrong / canvas | 4.54:1 | 4.43:1 | 3:1 |
| borderStrong / surface | 4.74:1 | 3.67:1 | 3:1 |
| borderStrong / surfaceMuted | 4.24:1 | 3.19:1 | 3:1 |
| borderSelected / canvas | 20.12:1 | 21.00:1 | 3:1 |
| focus / canvas | 20.12:1 | 21.00:1 | 3:1 |
| status / surface | 21.00:1 | 17.40:1 | 4.5:1 |

## Typography

System font by default; `ContrastTypography.withFamily(family, fallback: [...])` swaps the family and keeps the scale.

| Role | Size | Weight | Line height | Letter spacing | Use |
|---|---|---|---|---|---|
| `displayLarge` | 48 | 700 | 1.4 | -0.5 | hero numbers, splash statements. Rare. |
| `displayMedium` | 40 | 700 | 1.4 | -0.25 | large hero titles. |
| `displaySmall` | 34 | 700 | 1.4 | 0 | onboarding and empty-state statements. |
| `headlineLarge` | 30 | 700 | 1.4 | 0 | top-level page titles on large screens. |
| `headlineMedium` | 26 | 700 | 1.4 | 0 | page titles. |
| `headlineSmall` | 22 | 700 | 1.4 | 0 | section titles, dialog titles. |
| `titleLarge` | 20 | 600 | 1.4 | 0 | top bar titles, card titles. |
| `titleMedium` | 17 | 600 | 1.4 | 0 | list titles, sheet titles. |
| `titleSmall` | 15 | 600 | 1.4 | 0 | group headers, small card titles. |
| `bodyLarge` | 16 | 400 | 1.5 | 0 | default reading text, field values. |
| `bodyMedium` | 14 | 400 | 1.5 | 0 | supporting text, list subtitles. |
| `bodySmall` | 13 | 400 | 1.5 | 0 | captions, helper and error text, metadata. |
| `labelLarge` | 15 | 600 | 1.4 | 0 | buttons, tabs. |
| `labelMedium` | 13 | 600 | 1.4 | 0 | chips, tags, segmented controls, nav labels. |
| `labelSmall` | 12 | 600 | 1.4 | 0.2 | badges, overlines, table headers. |

## Font weights

| Token | Value | Use |
|---|---|---|
| `ContrastWeight.regular` | `FontWeight.w400` | 400 — body text. |
| `ContrastWeight.medium` | `FontWeight.w500` | 500 — emphasised body, field values. |
| `ContrastWeight.semibold` | `FontWeight.w600` | 600 — titles, labels, buttons. |
| `ContrastWeight.bold` | `FontWeight.w700` | 700 — display and headlines, selected and error emphasis. |

## Line heights

| Token | Value | Use |
|---|---|---|
| `ContrastLeading.tight` | `1.4` | 1.4 — display, headlines, titles and labels. |
| `ContrastLeading.body` | `1.5` | 1.5 — body text and captions. |

## Spacing

4/8 grid.

| Token | Value | Use |
|---|---|---|
| `ContrastSpace.none` | `0` | 0 — flush. |
| `ContrastSpace.xxs` | `2` | 2 — hairline nudges only (icon optical alignment). Off-grid; rare. |
| `ContrastSpace.xs` | `4` | 4 — between an icon and its label inside a dense control. |
| `ContrastSpace.sm` | `8` | 8 — between related items: icon and text, chips in a row. |
| `ContrastSpace.md` | `12` | 12 — inside compact containers: chip and tag padding, list gaps. |
| `ContrastSpace.lg` | `16` | 16 — the default: page margin on phones, card padding, field padding. |
| `ContrastSpace.xl` | `24` | 24 — between groups, dialog padding, sheet padding. |
| `ContrastSpace.xxl` | `32` | 32 — between sections. |
| `ContrastSpace.xxxl` | `48` | 48 — large section breaks, empty-state breathing room. |
| `ContrastSpace.huge` | `64` | 64 — hero spacing on large screens. |
| `ContrastSpace.page` | `lg` | The page margin on phones (16). |
| `ContrastSpace.pageInsets` | `EdgeInsetsDirectional.symmetric(horizontal: page)` | Standard page insets: 16 on both sides, directional. |
| `ContrastSpace.gapXs` | `SizedBox(width: xs, height: xs)` | A 4dp gap. Gap widgets work in rows and columns, so layouts never use raw SizedBox literals. |
| `ContrastSpace.gapSm` | `SizedBox(width: sm, height: sm)` | An 8dp gap. |
| `ContrastSpace.gapMd` | `SizedBox(width: md, height: md)` | A 12dp gap. |
| `ContrastSpace.gapLg` | `SizedBox(width: lg, height: lg)` | A 16dp gap. |
| `ContrastSpace.gapXl` | `SizedBox(width: xl, height: xl)` | A 24dp gap. |
| `ContrastSpace.gapXxl` | `SizedBox(width: xxl, height: xxl)` | A 32dp gap. |

## Radius

Pills for controls (`control` = full), rounded rectangles for containers. Components use the semantic radii (`control`, `field`, `card`, `container`, `dialog`, `toast`, `tooltip`, `media`, `menu`); the raw steps exist for the scale.

| Token | Value | Use |
|---|---|---|
| `ContrastRadius.none` | `0` | 0 — tables' inner cells, dividers, full-bleed media. |
| `ContrastRadius.sm` | `4` | 4 — checkboxes, skeleton lines. |
| `ContrastRadius.md` | `8` | 8 — menus, data tables, small media. |
| `ContrastRadius.lg` | `12` | 12 — text fields, notices, multi-line toasts. |
| `ContrastRadius.xl` | `16` | 16 — carousel media, tooltips (a pill at one line), large media. |
| `ContrastRadius.xxl` | `20` | 20 — cards. |
| `ContrastRadius.xxxl` | `28` | 28 — dialogs, the top corners of bottom sheets, and toasts (a pill at one line, a rounded rectangle when the message wraps). |
| `ContrastRadius.full` | `999` | 999 — pills and circles: every control, avatars, progress tracks. |
| `ContrastRadius.control` | `full` | The radius of every single-line control: a pill ([full]). |
| `ContrastRadius.field` | `lg` | Single- and multi-line text fields ([lg]). A field carries a label above and helper or error text below and may grow to several lines, so it stays a rounded rectangle; search, which is one line with no label, is a pill. |
| `ContrastRadius.card` | `xxl` | Cards ([xxl]). |
| `ContrastRadius.container` | `lg` | Notices, multi-line toasts and other inline containers ([lg]). |
| `ContrastRadius.dialog` | `xxxl` | Dialogs, the date picker and the top corners of bottom sheets ([xxxl]). |
| `ContrastRadius.toast` | `xxxl` | Toasts ([xxxl] = half of [ContrastSize.controlLg]): a single-line toast is exactly a pill; a wrapped one becomes a rounded rectangle instead of a blob. |
| `ContrastRadius.tooltip` | `xl` | Tooltips ([xl]): a pill at one line, rounded when it wraps. |
| `ContrastRadius.media` | `xl` | Carousel and other large media ([xl]). |
| `ContrastRadius.menu` | `md` | Menus and data tables ([md]). |
| `ContrastRadius.smAll` | `BorderRadius.all(Radius.circular(sm))` | [sm] on all corners. |
| `ContrastRadius.mdAll` | `BorderRadius.all(Radius.circular(md))` | [md] on all corners. |
| `ContrastRadius.lgAll` | `BorderRadius.all(Radius.circular(lg))` | [lg] on all corners. |
| `ContrastRadius.xlAll` | `BorderRadius.all(Radius.circular(xl))` | [xl] on all corners. |
| `ContrastRadius.xxlAll` | `BorderRadius.all(Radius.circular(xxl))` | [xxl] on all corners. |
| `ContrastRadius.xxxlAll` | `BorderRadius.all(Radius.circular(xxxl))` | [xxxl] on all corners. |
| `ContrastRadius.fullAll` | `BorderRadius.all(Radius.circular(full))` | [full] on all corners. |
| `ContrastRadius.controlAll` | `fullAll` | [control] on all corners (a pill). |
| `ContrastRadius.fieldAll` | `lgAll` | [field] on all corners. |
| `ContrastRadius.cardAll` | `xxlAll` | [card] on all corners. |
| `ContrastRadius.containerAll` | `lgAll` | [container] on all corners. |
| `ContrastRadius.dialogAll` | `xxxlAll` | [dialog] on all corners. |
| `ContrastRadius.toastAll` | `xxxlAll` | [toast] on all corners. |
| `ContrastRadius.tooltipAll` | `xlAll` | [tooltip] on all corners. |
| `ContrastRadius.mediaAll` | `xlAll` | [media] on all corners. |
| `ContrastRadius.menuAll` | `mdAll` | [menu] on all corners. |
| `ContrastRadius.sheet` | `BorderRadius.vertical( top: Radius.circular(dialog), )` | [dialog] on the top corners only (bottom sheets). |

## Shape

Shapes built from the radii, for `shape:` parameters and focus rings.

| Token | Value | Use |
|---|---|---|
| `ContrastShape.pill` | `StadiumBorder()` | A pill: every single-line control (buttons, chips, segments, tab indicators, search, steppers, tags, navigation indicators). |
| `ContrastShape.circle` | `CircleBorder()` | A circle: icon buttons, avatars, page dots. |
| `ContrastShape.field` | `RoundedRectangleBorder( borderRadius: ContrastRadius.fieldAll, )` | Text fields. |
| `ContrastShape.card` | `RoundedRectangleBorder( borderRadius: ContrastRadius.cardAll, )` | Cards. |
| `ContrastShape.container` | `RoundedRectangleBorder( borderRadius: ContrastRadius.containerAll, )` | Notices and other inline containers. |
| `ContrastShape.toast` | `RoundedRectangleBorder( borderRadius: ContrastRadius.toastAll, )` | Toasts. |
| `ContrastShape.dialog` | `RoundedRectangleBorder( borderRadius: ContrastRadius.dialogAll, )` | Dialogs and the date picker. |
| `ContrastShape.menu` | `RoundedRectangleBorder( borderRadius: ContrastRadius.menuAll, )` | Menus and tables. |
| `ContrastShape.small` | `RoundedRectangleBorder( borderRadius: ContrastRadius.smAll, )` | Checkbox boxes and skeleton lines. |

## Stroke

| Token | Value | Use |
|---|---|---|
| `ContrastStroke.hairline` | `1` | 1 — dividers, card outlines, idle field and secondary button borders. |
| `ContrastStroke.strong` | `2` | 2 — selected choices, focused and error fields, status notices, the destructive outline. |
| `ContrastStroke.focus` | `2` | 2 — the focus ring width. |
| `ContrastStroke.focusGap` | `2` | 2 — the gap between a control and its focus ring. |
| `ContrastStroke.indicator` | `3` | 3 — reserved for underline indicators. Contrast tabs use a filled pill instead; kept for products that need an underline. |
| `ContrastStroke.bar` | `4` | 4 — the solid leading bar of an error notice. |

## Size

| Token | Value | Use |
|---|---|---|
| `ContrastSize.minTouch` | `48` | 48 — the minimum touch target on every interactive element. |
| `ContrastSize.minTouchSize` | `Size.square(minTouch)` | The minimum touch target as a [Size]. |
| `ContrastSize.controlSm` | `36` | 36 — the visual height of a small button and a chip (its hit area stays 48). |
| `ContrastSize.controlMd` | `48` | 48 — the default height of buttons, fields and list rows. |
| `ContrastSize.controlLg` | `56` | 56 — the large button height (primary, bottom-of-screen actions), and the height of text and search fields. |
| `ContrastSize.iconButton` | `40` | 40 — the visible disc of an icon button and of top-bar actions; the hit area around it stays [minTouch]. |
| `ContrastSize.iconXs` | `16` | 16 — inline icons in small text, badges. |
| `ContrastSize.iconSm` | `20` | 20 — icons in buttons, chips and fields. |
| `ContrastSize.iconMd` | `24` | 24 — the default icon size. |
| `ContrastSize.iconLg` | `32` | 32 — feature icons in cards and notices. |
| `ContrastSize.iconXl` | `48` | 48 — empty-state and onboarding illustrations. |
| `ContrastSize.avatarXs` | `24` | 24 — small avatars (inline with text). |
| `ContrastSize.avatarSm` | `32` | 32 — list and comment avatars. |
| `ContrastSize.avatarMd` | `40` | 40 — the default avatar. |
| `ContrastSize.avatarLg` | `56` | 56 — profile headers. |
| `ContrastSize.selectionBox` | `20` | 20 — the selection box of checkboxes and radios. |
| `ContrastSize.topBar` | `64` | 64 — the top bar height (48dp targets with 8dp above and below). |
| `ContrastSize.bottomNav` | `72` | 72 — the docked bottom navigation bar height (icon + label). |
| `ContrastSize.navIsland` | `64` | 64 — the height of the floating navigation island (the default bottom navigation). |
| `ContrastSize.carousel` | `208` | 208 — the default height of a carousel's media. |
| `ContrastSize.pageDot` | `8` | 8 — the height of a page dot (and the width of an inactive one). |
| `ContrastSize.pageDotActive` | `24` | 24 — the width of the current page dot (an elongated pill). |
| `ContrastSize.rail` | `80` | 80 — the navigation rail width. |
| `ContrastSize.progressTrack` | `4` | 4 — progress bar height. |
| `ContrastSize.badge` | `20` | 20 — the minimum badge height (a count). |
| `ContrastSize.badgeDot` | `8` | 8 — a dot badge. |
| `ContrastSize.maxContentWidth` | `640` | 640 — the readable maximum content width on tablets and desktop. |
| `ContrastSize.maxDialogWidth` | `560` | 560 — the maximum dialog width. |
| `ContrastSize.railBreakpoint` | `600` | 600 — the width at which navigation switches from bottom bar to rail. |

## Elevation

Plus `floatingShadow(colors)` (one soft shadow in light, none in dark) and `floatingBorder(colors)` (a `borderSubtle` outline in dark).

| Token | Value | Use |
|---|---|---|
| `ContrastElevation.flat` | `0` | 0 — everything on the page. |
| `ContrastElevation.floating` | `3` | 3 — the Material elevation of floating surfaces (menus, dialogs, sheets, toasts). Tint is off, so this only drives the shadow. |

## Motion

Always wrap durations in `ContrastMotion.of(context, duration)`; it returns zero when reduce motion is on.

| Token | Value | Use |
|---|---|---|
| `ContrastMotion.instant` | `Duration.zero` | 0ms — instant (reduce motion, or state with no spatial meaning). |
| `ContrastMotion.fast` | `Duration(milliseconds: 100)` | 100ms — press feedback, focus rings, checkbox ticks. |
| `ContrastMotion.normal` | `Duration(milliseconds: 200)` | 200ms — toggles, tabs, chips, fades, expand/collapse. |
| `ContrastMotion.slow` | `Duration(milliseconds: 300)` | 300ms — sheets, dialogs, page transitions. |
| `ContrastMotion.loop` | `Duration(milliseconds: 1200)` | 1200ms — one loop of a skeleton shimmer or indeterminate spinner. |
| `ContrastMotion.carouselInterval` | `Duration(seconds: 5)` | 5s — how long a carousel slide stays before autoplay advances. |
| `ContrastMotion.carouselResume` | `Duration(seconds: 8)` | 8s — how long a carousel stays still after the user touches it. |
| `ContrastMotion.standard` | `Curves.easeInOutCubic` | Standard easing for on-screen changes. |
| `ContrastMotion.enter` | `Curves.easeOutCubic` | Easing for elements entering the screen. |
| `ContrastMotion.exit` | `Curves.easeInCubic` | Easing for elements leaving the screen. |

## Opacity

| Token | Value | Use |
|---|---|---|
| `ContrastOpacity.hover` | `0.06` | 0.06 — hover layer (pointer devices). |
| `ContrastOpacity.focus` | `0.10` | 0.10 — focus layer, drawn in addition to the focus ring. |
| `ContrastOpacity.pressed` | `0.12` | 0.12 — pressed layer. |
| `ContrastOpacity.dragged` | `0.16` | 0.16 — dragged layer. |
| `ContrastOpacity.disabled` | `0.38` | 0.38 — disabled content when no disabled role applies. |
| `ContrastOpacity.pressedMark` | `0.6` | 0.6 — custom marks while pressed ([ContrastTappable]). |

## Total

**172 tokens** (each light/dark role counted once; includes convenience constants such as gap widgets and `BorderRadius` presets).
