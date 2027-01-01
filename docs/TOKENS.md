# Contrast tokens

Every token, its value and its purpose. Generated from `lib/src/tokens` by `tool/generate_tokens_md.py` — do not edit by hand. Read tokens in code (`ContrastSpace.lg`, `context.colors.textPrimary`, `context.type.bodyLarge`); never copy the raw values into widgets.

## Palette (raw)

Raw values only. Components read the semantic roles below.

| Token | Value | Use |
|---|---|---|
| `ContrastPalette.black` | `Color(0xFF000000)` | Pure black, #000000. Primary text and actions in light; canvas in dark. |
| `ContrastPalette.white` | `Color(0xFFFFFFFF)` | Pure white, #FFFFFF. Canvas in light; primary text and actions in dark. |
| `ContrastPalette.grey50` | `Color(0xFFF5F5F5)` | Grey 50, #F5F5F5. The canvas and every neutral fill in light. |
| `ContrastPalette.grey100` | `Color(0xFFEBEBEB)` | Grey 100, #EBEBEB. Chosen chips and segments, skeletons in light. |
| `ContrastPalette.grey200` | `Color(0xFFE2E2E2)` | Grey 200, #E2E2E2. Hairlines, tracks and disabled fills in light. |
| `ContrastPalette.grey300` | `Color(0xFFD2D2D2)` | Grey 300, #D2D2D2. Disabled borders in light. |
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
| `canvas` | `grey50 #F5F5F5` | `black #000000` | The page background behind everything. |
| `surface` | `white #FFFFFF` | `grey900 #1A1A1A` | Cards, sheets, dialogs, bars: content containers. |
| `surfaceSunken` | `grey50 #F5F5F5` | `black #000000` | Recessed areas: page sections, table headers, code blocks. |
| `surfaceMuted` | `grey50 #F5F5F5` | `grey800 #262626` | Neutral fills on a [surface]: fields, tonal buttons, icon bubbles, tiles. Same tone as [canvas], so on the canvas use [surface] instead. |
| `surfaceHover` | `grey200 #E2E2E2` | `grey700 #404040` | Pressed fills on muted controls. Nothing changes on hover. |
| `surfaceInverse` | `black #000000` | `white #FFFFFF` | Toasts, tooltips and other inverse callouts. |
| `onSurfaceInverse` | `white #FFFFFF` | `black #000000` | Text and icons on [surfaceInverse]. |
| `textPrimary` | `black #000000` | `white #FFFFFF` | Headings, body text, primary icons. 21:1 on [canvas]. |
| `textSecondary` | `grey600 #525252` | `grey400 #A3A3A3` | Supporting text, captions, placeholders. AA (4.5:1+) on every surface. |
| `textDisabled` | `grey500 #737373` | `grey500 #737373` | Disabled text and icons (exempt from contrast rules, still ~4.4:1). |
| `borderSubtle` | `grey200 #E2E2E2` | `grey800 #262626` | Hairlines: dividers, cards, and controls that a label or icon already identifies (chips, tonal buttons, search). |
| `borderStrong` | `grey500 #737373` | `grey500 #737373` | Outlines that identify a control by themselves (checkboxes, radios, switches, stepper buttons, outlined buttons). 3:1+ on every surface, as WCAG 1.4.11 requires. |
| `borderSelected` | `black #000000` | `white #FFFFFF` | The outline of a chosen option (1.5dp), a focused field and a status notice (2dp). |
| `borderDisabled` | `grey300 #D2D2D2` | `grey700 #404040` | Outlines of disabled controls. |
| `action` | `black #000000` | `white #FFFFFF` | The fill of the primary action. |
| `onAction` | `white #FFFFFF` | `black #000000` | Content on [action]. |
| `actionDisabled` | `grey200 #E2E2E2` | `grey800 #262626` | The fill of a disabled filled control. |
| `onActionDisabled` | `grey600 #525252` | `grey400 #A3A3A3` | Content on [actionDisabled]. |
| `selected` | `black #000000` | `white #FFFFFF` | Solid ink for where you are and for what is measured: the current rail item and timeline step, progress, slider tracks, a switch that is on. Never for a choice: choices are an outline on [surfaceSelected]. |
| `onSelected` | `white #FFFFFF` | `black #000000` | Content on [selected]. |
| `surfaceSelected` | `grey100 #EBEBEB` | `grey800 #262626` | The pale fill of a chosen chip, segment, tab or checkbox, always with a 1.5dp [borderSelected] outline. Chosen cards and rows stay [surface]. |
| `onSurfaceSelected` | `black #000000` | `white #FFFFFF` | Text and icons on [surfaceSelected]. |
| `status` | `black #000000` | `white #FFFFFF` | Status ink: icons and strokes of notices, errors and badges. Status is always paired with an icon and words, never carried by this alone. |
| `focus` | `black #000000` | `white #FFFFFF` | The focus ring: the inverse of [canvas], 2dp, with a 2dp gap. |
| `scrim` | `#000000 @ 32%` | `#000000 @ 70%` | The dimming layer behind dialogs and sheets. |
| `skeleton` | `grey100 #EBEBEB` | `grey800 #262626` | Loading placeholders. |
| `shadow` | `#000000 @ 12%` | `#000000 @ 0%` | Shadow ink for floating surfaces (transparent in dark, where floating surfaces use a [borderSubtle] outline instead). |

### Contrast pairs

Measured WCAG ratios for every promised pair (text needs 4.5:1, UI strokes 3:1). The test suite fails if any pair drops below its minimum.

| Pair | Light | Dark | Minimum |
|---|---|---|---|
| textPrimary / canvas | 19.26:1 | 21.00:1 | 4.5:1 |
| textPrimary / surface | 21.00:1 | 17.40:1 | 4.5:1 |
| textPrimary / surfaceMuted | 19.26:1 | 15.13:1 | 4.5:1 |
| textSecondary / canvas | 7.17:1 | 8.33:1 | 4.5:1 |
| textSecondary / surface | 7.81:1 | 6.90:1 | 4.5:1 |
| textSecondary / surfaceMuted | 7.17:1 | 6.00:1 | 4.5:1 |
| onAction / action | 21.00:1 | 21.00:1 | 4.5:1 |
| onActionDisabled / actionDisabled | 6.03:1 | 6.00:1 | 4.5:1 |
| onSelected / selected | 21.00:1 | 21.00:1 | 4.5:1 |
| onSurfaceSelected / surfaceSelected | 17.62:1 | 15.13:1 | 4.5:1 |
| borderSelected / surfaceSelected | 17.62:1 | 15.13:1 | 3:1 |
| onSurfaceInverse / surfaceInverse | 21.00:1 | 21.00:1 | 4.5:1 |
| borderStrong / canvas | 4.35:1 | 4.43:1 | 3:1 |
| borderStrong / surface | 4.74:1 | 3.67:1 | 3:1 |
| borderStrong / surfaceMuted | 4.35:1 | 3.19:1 | 3:1 |
| borderSelected / canvas | 19.26:1 | 21.00:1 | 3:1 |
| focus / canvas | 19.26:1 | 21.00:1 | 3:1 |
| status / surface | 21.00:1 | 17.40:1 | 4.5:1 |

## Typography

System font by default; `ContrastTypography.withFamily(family, fallback: [...])` swaps the family and keeps the scale.

| Role | Size | Weight | Line height | Letter spacing | Use |
|---|---|---|---|---|---|
| `displayLarge` | 57 | 600 | 80 (1.40) | 0 | hero numbers, splash statements. Rare. |
| `displayMedium` | 45 | 600 | 64 (1.42) | 0 | large hero titles. |
| `displaySmall` | 36 | 600 | 52 (1.44) | 0 | onboarding and empty-state statements. |
| `headlineLarge` | 32 | 600 | 46 (1.44) | 0 | top-level page titles on large screens. |
| `headlineMedium` | 28 | 600 | 40 (1.43) | 0 | page titles, confirmation titles. |
| `headlineSmall` | 24 | 600 | 34 (1.42) | 0 | dialog titles. |
| `titleLarge` | 22 | 600 | 32 (1.45) | 0 | top bar titles, section headers, sheet titles. |
| `titleMedium` | 16 | 600 | 24 (1.50) | 0 | card titles, large button labels. |
| `titleSmall` | 14 | 600 | 20 (1.43) | 0 | group headers, add-on and small card titles. |
| `bodyLarge` | 16 | 400 | 24 (1.50) | 0 | default reading text, field values. |
| `bodyMedium` | 14 | 400 | 20 (1.43) | 0 | supporting text, list subtitles. |
| `bodySmall` | 12 | 400 | 18 (1.50) | 0 | captions, row subtitles, helper and error text. |
| `labelLarge` | 14 | 500 | 20 (1.43) | 0 | buttons, chips, segments, row titles. |
| `labelMedium` | 12 | 500 | 18 (1.50) | 0 | tags, step labels, nav labels. |
| `labelSmall` | 11 | 500 | 16 (1.45) | 0 | badge counts, chat times, overlines. |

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
| `ContrastLeading.tight` | `1.4` | 1.4 — the least line height of display, headlines, titles and labels. |
| `ContrastLeading.body` | `1.5` | 1.5 — body text and captions you set yourself. |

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
| `ContrastSpace.lgPlus` | `20` | 20 — between [lg] and [xl]: the padding of a roomy panel. |
| `ContrastSpace.xl` | `24` | 24 — between groups, dialog padding. |
| `ContrastSpace.xxl` | `32` | 32 — between sections. |
| `ContrastSpace.section` | `40` | 40 — between page sections. |
| `ContrastSpace.xxxl` | `48` | 48 — a large gap, under a page header. |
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
| `ContrastRadius.xs` | `2` | 2 — checkbox corners and tiny marks. |
| `ContrastRadius.sm` | `4` | 4 — toasts, tooltips, progress segments. |
| `ContrastRadius.md` | `8` | 8 — menus, small media. |
| `ContrastRadius.lg` | `12` | 12 — text fields, options, notices, tables, thumbnails, skeletons. |
| `ContrastRadius.xl` | `16` | 16 — media inside a card, chat bubbles, a pressed button. |
| `ContrastRadius.xxl` | `20` | 20 — cards. |
| `ContrastRadius.xxxl` | `28` | 28 — dialogs, the top corners of bottom sheets, the chat composer. |
| `ContrastRadius.full` | `999` | 999 — pills and circles: every control, avatars, progress tracks. |
| `ContrastRadius.control` | `full` | The radius of every single-line control: a pill ([full]). |
| `ContrastRadius.field` | `lg` | Single- and multi-line text fields ([lg]). A field carries a label above and helper or error text below and may grow to several lines, so it stays a rounded rectangle; search, which is one line with no label, is a pill. |
| `ContrastRadius.card` | `xxl` | Cards ([xxl]). |
| `ContrastRadius.container` | `lg` | Notices, option tiles, tables and other inline containers ([lg]). |
| `ContrastRadius.dialog` | `xxxl` | Dialogs, the date picker and the top corners of bottom sheets ([xxxl]). |
| `ContrastRadius.toast` | `sm` | Toasts ([sm]): a message, not a control, so it is never a pill. |
| `ContrastRadius.tooltip` | `sm` | Tooltips ([sm]). |
| `ContrastRadius.pressed` | `xl` | The shape a button rounds off to while pressed ([xl]). |
| `ContrastRadius.media` | `xl` | Carousel and other large media ([xl]). |
| `ContrastRadius.menu` | `md` | Menus ([md]). |
| `ContrastRadius.xsAll` | `BorderRadius.all(Radius.circular(xs))` | [xs] on all corners. |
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
| `ContrastRadius.toastAll` | `smAll` | [toast] on all corners. |
| `ContrastRadius.tooltipAll` | `smAll` | [tooltip] on all corners. |
| `ContrastRadius.pressedAll` | `xlAll` | [pressed] on all corners. |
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
| `ContrastShape.pressed` | `RoundedRectangleBorder( borderRadius: ContrastRadius.pressedAll, )` | What a button rounds off to while it is pressed. |
| `ContrastShape.menu` | `RoundedRectangleBorder( borderRadius: ContrastRadius.menuAll, )` | Menus. |
| `ContrastShape.small` | `RoundedRectangleBorder( borderRadius: ContrastRadius.xsAll, )` | Checkbox boxes. |

## Stroke

| Token | Value | Use |
|---|---|---|
| `ContrastStroke.hairline` | `1` | 1 — dividers, card outlines, resting chips and buttons. |
| `ContrastStroke.selected` | `1.5` | 1.5 — the outline of a chosen chip, segment, option, card or tile. |
| `ContrastStroke.strong` | `2` | 2 — checkbox and radio rings, focused and error fields, status notices, the destructive outline. |
| `ContrastStroke.focus` | `2` | 2 — the focus ring width. |
| `ContrastStroke.focusGap` | `2` | 2 — the gap between a control and its focus ring. |
| `ContrastStroke.indicator` | `3` | 3 — reserved for underline indicators. Contrast tabs use a filled pill instead; kept for products that need an underline. |
| `ContrastStroke.bar` | `4` | 4 — the solid leading bar of an error notice. |

## Size

| Token | Value | Use |
|---|---|---|
| `ContrastSize.minTouch` | `48` | 48 — the minimum touch target on every interactive element. |
| `ContrastSize.minTouchSize` | `Size.square(minTouch)` | The minimum touch target as a [Size]. |
| `ContrastSize.dotTarget` | `24` | 24 — the target of a tappable page dot, the WCAG 2.2 minimum: swiping stays the main way to change slides, so the dots sit close to them. |
| `ContrastSize.controlSm` | `40` | 40 — small buttons, segmented tracks and icon discs (the hit area stays [minTouch]). |
| `ContrastSize.controlMd` | `48` | 48 — secondary, outlined and text buttons. |
| `ContrastSize.controlLg` | `56` | 56 — the primary button, text fields and search. |
| `ContrastSize.chip` | `32` | 32 — chips and segment pills (the hit area stays [minTouch]). |
| `ContrastSize.iconButton` | `40` | 40 — the visible disc of an icon button; the hit area around it stays [minTouch]. |
| `ContrastSize.controlCompact` | `36` | 36 — compact stepper buttons. |
| `ContrastSize.optionTall` | `84` | 84 — the least height of a tall option tile. |
| `ContrastSize.selectionBox` | `20` | 20 — the ring of a radio. |
| `ContrastSize.stepperValue` | `32` | 32 — the least width of a stepper value. |
| `ContrastSize.iconXxs` | `12` | 12 — a tick inside a small mark. |
| `ContrastSize.iconXs` | `16` | 16 — beside 12–14 text: meta rows, tags, field errors. |
| `ContrastSize.iconControl` | `18` | 18 — inside buttons and chips. |
| `ContrastSize.iconSm` | `20` | 20 — tiles, notices and icon bubbles. |
| `ContrastSize.iconMd` | `24` | 24 — the default icon size. |
| `ContrastSize.iconFeature` | `28` | 28 — the glyph inside an empty-state mark. |
| `ContrastSize.iconLg` | `32` | 32 — feature icons in dialogs. |
| `ContrastSize.iconMark` | `44` | 44 — the glyph inside a [statusMark]. |
| `ContrastSize.iconXl` | `48` | 48 — onboarding illustrations. |
| `ContrastSize.avatarXs` | `28` | 28 — an author beside a chat bubble. |
| `ContrastSize.avatarSm` | `32` | 32 — inline people: review authors, comments. |
| `ContrastSize.avatarMd` | `48` | 48 — a person in a list row. |
| `ContrastSize.avatarLg` | `56` | 56 — people on cards. |
| `ContrastSize.avatarXl` | `72` | 72 — profile summaries. |
| `ContrastSize.avatarHero` | `80` | 80 — profile headers. |
| `ContrastSize.thumbSm` | `56` | 56 — a thumbnail in a list row or sheet header. |
| `ContrastSize.thumbLg` | `72` | 72 — a thumbnail in a basket row. |
| `ContrastSize.emptyMark` | `64` | 64 — the circle at the head of an empty state. |
| `ContrastSize.statusMark` | `80` | 80 — the circle at the head of a confirmation. |
| `ContrastSize.topBar` | `64` | 64 — the top bar height (48dp targets with 8dp above and below). |
| `ContrastSize.bottomNav` | `80` | 80 — the docked bottom navigation bar. |
| `ContrastSize.navIsland` | `72` | 72 — the floating navigation island (the default bottom navigation). |
| `ContrastSize.navIslandInset` | `6` | 6 — the even gap between the island's edge and the current pill. |
| `ContrastSize.navIslandTab` | `56` | 56 — the share of the island each tab takes. |
| `ContrastSize.navIslandGrow` | `0.8` | 0.8 — how much wider the current tab is than the others, in shares. |
| `ContrastSize.actionBar` | `64` | 64 — the floating action bar. |
| `ContrastSize.barPill` | `160` | 160 — the action bar's labelled pill. |
| `ContrastSize.rail` | `80` | 80 — the navigation rail width. |
| `ContrastSize.listOneLine` | `56` | 56 — a one-line list row or option tile. |
| `ContrastSize.listTwoLine` | `72` | 72 — a two-line list row. |
| `ContrastSize.carousel` | `208` | 208 — the default height of a carousel's media. |
| `ContrastSize.heroMedia` | `320` | 320 — the photo at the top of a detail page. |
| `ContrastSize.sheetPhoto` | `200` | 200 — the full-bleed photo at the top of a sheet. |
| `ContrastSize.pageDot` | `12` | 12 — the width of a resting page dot. |
| `ContrastSize.pageDotActive` | `32` | 32 — the width of the current page dot. |
| `ContrastSize.dot` | `6` | 6 — the height of page dots, status dots, typing dots. |
| `ContrastSize.progressTrack` | `4` | 4 — progress bars, step segments and slider tracks. |
| `ContrastSize.meterTrack` | `6` | 6 — meters: rating shares, levels. |
| `ContrastSize.badge` | `16` | 16 — the badge height (a count). |
| `ContrastSize.badgeDot` | `6` | 6 — a dot badge. |
| `ContrastSize.tag` | `24` | 24 — the least height of a tag. |
| `ContrastSize.dragHandle` | `Size(32, 4)` | 32 × 4 — the drag handle of a sheet. |
| `ContrastSize.bubbleMax` | `280` | 280 — the widest chat bubble. |
| `ContrastSize.maxToastWidth` | `600` | 600 — the widest toast. |
| `ContrastSize.maxContentWidth` | `640` | 640 — the readable maximum content width on tablets and desktop. |
| `ContrastSize.maxDialogWidth` | `560` | 560 — the maximum dialog width. |
| `ContrastSize.railBreakpoint` | `600` | 600 — the width at which navigation switches from bottom bar to rail. |

## Elevation

Plus `floatingShadow(colors)` (one soft shadow in light, none in dark) and `floatingBorder(colors)` (a `borderSubtle` outline in dark).

| Token | Value | Use |
|---|---|---|
| `ContrastElevation.flat` | `0` | 0 — everything on the page. |
| `ContrastElevation.floating` | `3` | 3 — the Material elevation of floating surfaces (menus, dialogs, sheets, toasts). Tint is off, so this only drives the shadow. |
| `ContrastElevation.onImage` | `1` | 1 — controls on photos, so they hold on any image. |
| `ContrastElevation.frostedBlur` | `16` | 16 — the blur radius behind a frosted surface. |

## Motion

Always wrap durations in `ContrastMotion.of(context, duration)`; it returns zero when reduce motion is on. `ContrastMotion.spring` (a `SpringDescription`, 300ms, no bounce) moves marks between places; use it through `ContrastSpringBuilder`.

| Token | Value | Use |
|---|---|---|
| `ContrastMotion.instant` | `Duration.zero` | 0ms — instant (reduce motion, or state with no spatial meaning). |
| `ContrastMotion.fast` | `Duration(milliseconds: 150)` | 150ms — press feedback, ticks, small state changes. |
| `ContrastMotion.quick` | `Duration(milliseconds: 200)` | 200ms — a line collapsing, a control settling. |
| `ContrastMotion.normal` | `Duration(milliseconds: 250)` | 250ms — segments, tabs, expand/collapse, content swaps. |
| `ContrastMotion.slow` | `Duration(milliseconds: 350)` | 350ms — sheets, page transitions, the navigation pill. |
| `ContrastMotion.loop` | `Duration(milliseconds: 1200)` | 1200ms — one loop of the typing hint or an indeterminate spinner. |
| `ContrastMotion.toast` | `Duration(seconds: 3)` | 3s — how long a toast stays. |
| `ContrastMotion.toastWithAction` | `Duration(seconds: 5)` | 5s — how long a toast with an action stays. |
| `ContrastMotion.tooltipWait` | `Duration(milliseconds: 800)` | 800ms — how long a pointer rests before a tooltip shows. |
| `ContrastMotion.standard` | `Cubic(0.2, 0, 0, 1)` | Standard easing for on-screen changes. |
| `ContrastMotion.enter` | `Cubic(0.05, 0.7, 0.1, 1)` | Easing for elements entering the screen. |
| `ContrastMotion.exit` | `Cubic(0.3, 0, 0.8, 0.15)` | Easing for elements leaving the screen. |

## Opacity

| Token | Value | Use |
|---|---|---|
| `ContrastOpacity.focus` | `0.10` | 0.10 — focus layer, drawn in addition to the focus ring. |
| `ContrastOpacity.pressed` | `0.10` | 0.10 — pressed layer. |
| `ContrastOpacity.dragged` | `0.16` | 0.16 — dragged layer. |
| `ContrastOpacity.disabled` | `0.38` | 0.38 — disabled content when no disabled role applies. |
| `ContrastOpacity.pressedMark` | `0.72` | 0.72 — custom marks while pressed ([ContrastTappable]). |
| `ContrastOpacity.secondary` | `0.72` | 0.72 — secondary text on a solid fill (times in a sent bubble). |
| `ContrastOpacity.inactive` | `0.4` | 0.4 — inactive marks on photos and sheet handles. |
| `ContrastOpacity.unavailable` | `0.45` | 0.45 — a whole option that cannot be chosen now. |
| `ContrastOpacity.frosted` | `0.85` | 0.85 — a frosted surface over scrolling content. |
| `ContrastOpacity.pulseRest` | `0.3` | 0.3 — the resting dot of the typing hint. |

## Total

**220 tokens** (each light/dark role counted once; includes convenience constants such as gap widgets and `BorderRadius` presets).
