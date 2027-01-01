# Contrast design guidelines

Contrast is a monotone baseline design system for mobile products: black, white and a neutral grey ramp. These guidelines are product-agnostic. Each rule is one line. **Do** lines describe the expected practice; **Don’t** lines describe a known failure. When a rule and a deadline disagree, the rule wins; when a rule and a real user need disagree, raise it (see Contribution & versioning).

> Use a component before building a custom widget. Use a token before typing a number. Never use colour to say something words and icons can say.

## Principles

- **Clarity over decoration.** Every element earns its place by helping someone finish a task.
- **Hierarchy by weight, size and space.** With no hue to lean on, type weight, size and whitespace carry importance.
- **State by stroke, solid by exception.** What you chose is a 1.5dp ink outline; idle is a hairline or nothing. Solid ink is kept for the one primary action, where you are, and what is measured.
- **Status by icon and words.** Errors, warnings, successes and info always have an icon and a sentence, never just a tint.
- **One primary action per view.** If two actions compete, one of them is secondary.
- **Accessible by construction.** Every pair of ink and surface meets WCAG 2.2 AA; every target is at least 48dp; every control has a name.
- **Ready for every language.** Layouts mirror in right-to-left, text wraps at 200% scale, line heights fit tall scripts.
- **Calm motion.** Motion explains change; it never decorates or delays. Nothing moves while a screen is idle, and nothing changes on hover.
- **Extend, don’t fork.** Products add identity on top through documented extension points (see Theming & extending).

## Colour in monotone

### The palette

- Contrast uses pure black `#000000`, pure white `#FFFFFF` and a neutral grey ramp: 50 `#F5F5F5`, 100 `#EBEBEB`, 200 `#E2E2E2`, 300 `#D2D2D2`, 400 `#A3A3A3`, 500 `#737373`, 600 `#525252`, 700 `#404040`, 800 `#262626`, 900 `#1A1A1A`.
- Greys are used only for surfaces, borders, disabled states and secondary text.
- **Do** read colours through roles: `context.colors.textPrimary`, `context.colors.surface`.
- **Don’t** use `ContrastPalette` values or `Color(0x…)` literals in screens or components.
- **Don’t** introduce a hue for meaning anywhere in the base system — not red for errors, not green for success, not blue for links.

### Roles

- `canvas` is the page; `surface` holds content (cards, sheets, dialogs); `surfaceMuted` is the neutral fill on a surface (fields, tonal buttons, icon bubbles, tiles); `surfaceSunken` recesses areas (table headers, code).
- In light, `canvas` and `surfaceMuted` are the same grey. On the canvas a field or quiet button is white with a hairline; on a card, sheet or dialog it takes the neutral fill. `ContrastSurfaceScope` decides, so nothing ever vanishes and you never pass a flag.
- `textPrimary` is for headings, body and primary icons; `textSecondary` for supporting text; `textDisabled` for disabled content only.
- `borderSubtle` is the hairline: dividers, cards, and controls a label or icon already identifies (chips, secondary buttons, search). `borderStrong` outlines controls that have nothing else to show them (checkboxes, radios, switches, stepper buttons) and meets 3:1. `borderSelected` is the “this one” stroke.
- `action`/`onAction` are the primary button; `surfaceSelected`/`onSurfaceSelected` fill a chosen chip, segment, tab or checkbox; `selected`/`onSelected` mark where you are and what is measured (the rail's current item, progress, sliders, a switch that is on); `surfaceInverse`/`onSurfaceInverse` are toasts, tooltips, the navigation island and the action bar.
- `status` inks status icons and strokes; `focus` is the focus ring; `scrim` dims behind overlays.
- **Do** pick the role by meaning, not by the colour it happens to be today.
- **Don’t** use `borderSubtle` as the only sign that something is a control: without a label, icon or fill it is below 3:1.

### Hierarchy without hue

- **Do** create hierarchy with type role first (headline → title → body → caption), then weight, then `textSecondary`.
- **Do** separate regions with spacing first, a surface step second and a hairline third.
- **Don’t** use more than two text inks (`textPrimary`, `textSecondary`) in one component.
- **Don’t** use grey text below `textSecondary` for anything a person must read.

### State without hue

- **Do** show a choice as a 1.5dp `borderSelected` outline. Chips, segments, tabs, product options and checkboxes add the pale `surfaceSelected` fill; cards, option tiles and rows stay white.
- **Do** keep solid ink to three things: the one primary action, where you are (the current navigation item), and what is measured or set (progress, sliders, a switch that is on).
- **Don’t** draw a choice as a solid fill: it competes with the primary action.
- **Do** show focus and press as an ink layer at 10% of the content colour. Hover changes nothing: Contrast is touch-first, and the desktop stays calm.
- **Do** show disabled controls with `actionDisabled` fills and `textDisabled` content, and remove them from focus order.
- **Don’t** rely on a fill change alone for binary state: switches show a check in the thumb, chips show a check mark, choices change their outline. Labels keep their weight, so nothing shifts.

### Status without hue

- **Info** — info icon, the word or sentence, a hairline outline.
- **Success** — check-circle icon, a sentence of what happened, a hairline outline.
- **Warning** — triangle icon, what needs attention and by when, a 2dp outline.
- **Error** — alert icon, what went wrong and how to fix it, a 2dp outline, a 4dp leading bar and a bold title.
- **Do** pass a `ContrastStatus` to notices, toasts, tags and field errors; it supplies the icon and the spoken prefix (“Error: …”).
- **Do** write the status in words a screen reader can announce.
- **Don’t** communicate status by icon alone, by stroke alone or by position alone.

### Light and dark

- Light uses a grey-50 canvas, white surfaces and black ink; dark uses a black canvas, grey-900 surfaces and white ink. White cards on the grey canvas separate without shadows.
- Both themes are generated from the same roles, so components never branch on brightness.
- **Do** test every screen in both themes.
- **Don’t** use shadows to separate surfaces in dark theme; floating surfaces use a `borderSubtle` outline there.

### Contrast ratios (WCAG 2.2 AA)

- Light: textPrimary/canvas 19.3:1; textSecondary/canvas 7.2:1; textSecondary/surfaceMuted 7.2:1; onAction/action 21:1; onSurfaceSelected/surfaceSelected 17.6:1; onActionDisabled/actionDisabled 6.0:1; borderStrong/canvas 4.4:1.
- Dark: textPrimary/canvas 21:1; textSecondary/canvas 8.3:1; textSecondary/surfaceMuted 6.0:1; onAction/action 21:1; onActionDisabled/actionDisabled 6.0:1; borderStrong/surface 3.7:1; borderStrong/surfaceMuted 3.2:1.
- **Do** keep every text pair at 4.5:1 or more and every control boundary at 3:1 or more; the test suite checks every promised pair.
- **Don’t** place `textSecondary` on `surfaceHover` or any image without checking the ratio.

## Typography

- The default family is the platform system font; set a product family with `ContrastTypography.withFamily('Family', fallback: [...])`.
- The scale has 15 roles in the Material 3 sizes: display (57/45/36), headline (32/28/24), title (22/16/14), body (16/14/12), label (14/12/11).
- Every role has a line height of at least 1.4 (16 and 12 body 1.5), so Arabic, Hebrew, Thai, Devanagari and Vietnamese never clip.
- Weights are 400 (body), 500 (labels), 600 (titles, headlines, display) and 700 (emphasis on any of them: card titles, large buttons, errors).
- **Do** use `bodyLarge` for reading text and field values, `bodyMedium` for supporting text, `bodySmall` for helper and error text.
- **Do** use `.emphasized` instead of changing colour: regular text becomes semibold, anything heavier bold.
- **Do** use `.tabular` for prices, counts, timers and table numbers.
- **Do** write in sentence case: “Save changes”, not “Save Changes” or “SAVE CHANGES”.
- **Do** keep reading lines between 45 and 75 characters; cap content at `ContrastSize.maxContentWidth` on large screens.
- **Don’t** set font sizes inline; if a size is missing, the design needs a different role.
- **Don’t** use all caps for more than a few words, and never in scripts without case.
- **Don’t** use italics for emphasis in multilingual products; many scripts have no italic.
- **Don’t** truncate titles or labels that carry meaning; wrap to two lines first.

## Layout & spacing

- Spacing is a 4/8 grid: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64 (and 2 for optical nudges only).
- The phone page margin is 16; cards and sheets pad 16; dialogs pad 24; sections are 32 to 40 apart.
- **Do** use `ContrastSpace` constants and the `gapXs`…`gapXxl` widgets for every gap.
- **Do** use `EdgeInsetsDirectional`, `AlignmentDirectional` and `BorderDirectional` so layouts mirror in RTL.
- **Do** group related items closely (8) and separate groups generously (24–32).
- **Do** put the primary action where the thumb is: the bottom of the screen on phones, full width.
- **Do** let content reflow at 200% text scale: wrap rows, stack columns, scroll pages.
- **Don’t** use fixed heights on containers that hold text.
- **Don’t** use `EdgeInsets.only(left:/right:)` for content insets; use start/end.
- **Don’t** centre long text; centre only short statements (empty states, dialogs with icons).

### Shape: pills for controls, rounded rectangles for containers

Contrast has two shape families, and the shape tells people what a thing is before they read it.

- **Pills for controls.** Every single-line thing you press, toggle or read as a label is fully rounded (`ContrastRadius.control` = full, `ContrastShape.pill`): buttons of every variant and size (including loading), chips, the segmented control (track *and* selected segment), tab indicators, search, tags and badges, menu-item highlights (pills inset 4dp from the menu edge), the navigation island, the action bar, page dots, the pagination readout, progress tracks. While it is pressed, a filled or outlined button rounds off to 16dp corners. Icon buttons, avatars and dots are circles.
- **Rounded rectangles for containers.** Anything that holds content of unknown height keeps a finite radius: text fields 12 (`field`), notices, option tiles and tables 12 (`container`), menus 8 (`menu`), cards 20 (`card`), dialogs, the date picker and sheet tops 28 (`dialog` / `sheet`), carousel media 16 (`media`).
- **Why.** A pill is the strongest "press me" signal a monotone system has — it needs no colour. On a box that may grow (a card, a dialog, a field with a label, helper and error), a stadium turns into a blob and wastes its corners, so containers stay rectangles and the two families never blur.
- **Toasts and tooltips** have small corners (4): they are messages, not controls.
- **Single-line text fields** are rounded rectangles (12), not pills: they carry a label and helper or error text and share their shape with multi-line fields. Search, which is one line with no label, is a pill.
- **Focus rings follow the shape**: 2dp, 2dp outside the control, a pill around pills, a circle around circles, a 22dp-radius rounded rectangle around a 20dp card.
- **Do** use `ContrastRadius` semantic names and `ContrastShape` — never `BorderRadius.circular(n)` in a component.
- **Do** keep inner radius = outer radius − inset when nesting rounded shapes.
- **Don’t** pill a container, or square a control.

### Stroke and elevation

- Stroke: 1 for structure, 1.5 for what you chose, 2 for focus, warning, error and the rings of checkboxes and radios, 4 for the error bar. Chosen rims are drawn over the content, so choosing never shifts layout.
- Elevation: flat everywhere. Menus, dialogs, sheets and toasts cast one soft shadow in light and take an outline in dark (shadows vanish on black). Surfaces that float over scrolling content — the navigation island, the action bar, a pinned header, a docked composer — are frosted instead (85% over a blur, `ContrastFrosted`), with no shadow.
- Surfaces: a grey-50 canvas with white cards and sheets on it in light; black canvas with grey-900 surfaces in dark.
- **Don’t** add shadows to cards, buttons or bars.

### Touch targets and density

- **Do** give every interactive element a hit area of at least 48 × 48dp, even when it draws smaller (chips draw 32, icon discs and small buttons 40, and pad to 48). Page dots are the one exception: 24dp, the WCAG 2.2 minimum, because swiping is the main way to move.
- **Do** leave at least 8dp between adjacent targets.
- **Don’t** stack more than one small button per row on phones.

## Iconography & imagery

- Icons are **Hugeicons stroke-rounded**, named by meaning in `ContrastIcons` (`back`, `delete`, `error`) and drawn with `ContrastIcon`. Contrast ships no Material glyphs: never use `Icon(Icons.x)`. The full Hugeicons set is reachable through `HugeIcons` for one-offs; promote anything used twice into `ContrastIcons`.
- Icon sizes come from `ContrastSize`, picked by the text beside them: 16 (meta, tags, field errors), 18 (inside buttons and chips), 20 (tiles, notices, icon bubbles), 24 (default, fields, navigation), 28 (the mark of an empty state), 32 (dialogs), 48 (onboarding).
- One stroke weight everywhere — 1.5dp at 24, scaled gently with size so small icons stay legible and large ones refined. Icons never get heavier for emphasis; colour, containers and fill carry state.
- Colour follows the nearest `IconTheme` (so icons take a button's, chip's or navigation item's foreground) or a colour role — never a literal.
- **Do** keep the glyph outlined when selected and let the container carry the state (the white pill in navigation); fill only closed shapes that mean "on" (`favoriteFilled`, `bookmarkFilled`, `starFilled`).
- **Do** keep the four status icons distinct silhouettes: info (circle + i), success (circle + tick), warning (triangle), error (diamond) — status reads without colour.
- **Do** give icon-only buttons a `semanticLabel`; it doubles as the tooltip. Pass `semanticLabel` to a standalone `ContrastIcon` that carries meaning; leave it null beside text.
- **Do** let directional icons (`ContrastIcons.directional`: back, forward, chevrons, external, logout, send) mirror in RTL — `ContrastIcon` does it for you; do not mirror clocks, checkmarks, media controls or logos.
- Material fallbacks you may still see come from Flutter internals Contrast does not draw: the data-table sort arrow and the date picker's month chevrons and edit glyph.
- **Do** keep imagery in its own colour; the system around it stays monotone. Photography supplies the only colour on screen.
- **Do** give informative images alt text and mark decorative images as excluded from semantics.
- **Don’t** use an icon without a label for an action people use rarely.
- **Don’t** tint icons with a hue to signal meaning.

## Components

Every component lives in `package:contrast/contrast.dart`, reads tokens from the theme and documents its tokens in its API docs. Use them before writing a custom widget.

### Button

- **When to use:** an action that changes something or moves forward. **Anatomy:** a pill holding an optional icon, the label (a verb) and an optional trailing icon. The primary is 56dp with a 16 bold label; the rest are 48dp with a 14 label. **States:** enabled, focus (ring following the pill), pressed (rounds off to 16dp corners), disabled, loading (a spinner in the label's place, same width).
- **Do** use one `primary` per view, `secondary` (a quiet fill with a hairline) for the next step down, `outlined` for an alternative of equal weight, `tertiary` (plain text) for low-emphasis actions, `destructive` for irreversible actions.
- **Do** write labels as verbs that say the outcome: “Save address”, “Delete order”.
- **Do** use `loading: true` while the action runs; the button keeps its width and says “loading” to screen readers.
- **Do** use `expand: true` for the bottom-of-screen primary action on phones.
- **Don’t** use “OK”, “Yes” or “Submit” when a specific verb exists.
- **Don’t** disable a submit button to signal invalid input; let people press it and show what to fix.
- **Don’t** put a destructive and a primary button side by side outside a confirmation dialog.

### Icon button

- **When to use:** universally recognised actions (close, back, search, share, more, favourite). **Anatomy:** a 40dp disc in a 48dp target (36dp when `compact`), with an optional `badge` count on its rim. **Variants:** standard, tonal, filled, outlined, surface (white; top bars and media — set `onImage` over a photo); selected for toggles. Saving is `ContrastFavoriteButton`.
- **Do** always pass `semanticLabel`.
- **Don’t** use more than two actions in a top bar; move the rest into a `ContrastMenu`.

### Text field

- **When to use:** free text, numbers, email, passwords. **Anatomy:** a 56dp field with 12dp corners and 16dp side padding; the label sits inside and floats onto the top edge on focus or once there is a value; helper or error below. **States:** empty, filled, focus (2dp ink ring), error (1dp strong stroke + diamond icon + bold message; 2dp while focused), disabled, read-only.
- **The fill:** white with a hairline on the grey canvas, the neutral fill with no stroke on a card, sheet or dialog. `ContrastSurfaceScope` carries this; cards, sheets and dialogs set it.
- **Do** always give a label; it stays visible because it floats, it never disappears. Leave 16dp above a field for it.
- **Do** mark the few optional fields “(optional)” rather than the many required ones.
- **Do** set `keyboardType`, `textInputAction` and `autofillHints`.
- **Do** write errors that say how to fix it: “Enter an email address like name@example.com.”
- **Don’t** use the hint as the label.
- **Don’t** validate on every keystroke before the first submit.

### Search field

- **When to use:** searching or filtering a list. **Anatomy:** a white 56dp pill with a hairline: leading search glyph, hint, clear button. **States:** empty, typing (clear button; clearing keeps focus and the keyboard), focus (2dp ring following the pill), disabled.
- **Do** say what is searched in the hint: “Search orders”.
- **Do** show the result count in words below and an empty state for no results.
- **Don’t** use a search field for structured input.

### Checkbox

- **When to use:** independent on/off choices, multi-select, consent. **States:** unchecked, checked (an ink outline and tick on the pale fill, never a solid square), indeterminate, disabled, error. For to-dos use `ContrastChecklistItem`; for one paid extra at checkout use `ContrastAddOnCard`, off by default.
- **Do** make the whole row tappable (the component does).
- **Don’t** use a checkbox for a setting that applies immediately; use a switch.

### Radio group

- **When to use:** one choice from 2–6 visible options. **States:** unselected, selected, disabled.
- **Do** give the group a label that asks the question.
- **Do** preselect the safest or most common option when there is one.
- **Don’t** use radios for more than six options; use a list page or menu.

### Switch

- **When to use:** settings that take effect immediately. **Anatomy:** a pill track at the row's end. **States:** off (outlined track, small thumb at the start), on (solid track, larger thumb at the end with a check), disabled; the thumb mirrors in RTL.
- **Do** name the setting, not the action: “Notifications”, not “Turn on notifications”.
- **Don’t** require a Save button after a switch.

### Chip

- **When to use:** filters (`filter`), compact single choice (`choice`), entered values (`input`). **Anatomy:** a 32dp pill in a 48dp target; an icon turns into a check when chosen. **States:** unselected (white, hairline), selected (pale fill, 1.5dp outline, check), disabled. Choosing never changes the width.
- **Do** lay several out in a `ContrastChipGroup`, which keeps rows 8dp apart. Use `ContrastSuggestionChip` for searches to run, `ContrastOptionChip` for a product's sizes.
- **Do** keep chip labels to one or two words.
- **Don’t** use chips as primary actions or navigation.

### Segmented control

- **When to use:** switching a view or mode in place (Day / Week / Month, Upcoming / Past, List / Map). **Anatomy:** a white 40dp track with a hairline in a 48dp row; the selected segment is a 32dp pill, drawn like a chosen chip, that slides to the choice. Labels keep their weight. **States:** selected, unselected, disabled, focus. Every segment's hit area is the full 48dp height.
- **Do** keep 2–4 short segments; labels stay on one line and ellipsize at large text sizes.
- **Do** prefer it over tabs for in-place switches inside a page, a card or a sheet — it is the default "tabs" control of Contrast.
- **Don’t** use it for page-level navigation; use bottom navigation.

### Quantity stepper

- **When to use:** small integer quantities. **Anatomy:** two outlined discs around the value, minus on the left and plus on the right in every language, like a number line. With a `min` of 0 the minus at 1 is a bin: that tap removes the item. **States:** idle, at minimum, at maximum, disabled; `compact` for tight rows.
- **Do** set `min` and `max`; the buttons disable at the bounds and screen readers can adjust the value.
- **Don’t** use it for values above ~20; use a numeric field.

### Slider

- **When to use:** approximate values in a range. **Anatomy:** a fully rounded 4dp track with a round thumb; the value bubble is a pill. **States:** idle, dragging, disabled, focus (arrow keys).
- **Do** show the formatted value next to the label.
- **Do** use `ContrastRangeSlider` for a from–to filter; its bounds are written in words (“20 to 80”), which reads the same in RTL.
- **Don’t** use a slider when the exact value matters.

### Card

- **When to use:** one item in a collection or a group of related facts. **Anatomy:** optional media clipped to the top corners, content with 16dp padding, a white surface with a hairline and 20dp corners, no shadow. **States:** idle, pressed (ripple clipped to the radius), focus (ring following the radius), selected (1.5dp rim drawn over the content — layout never shifts; the card stays white), disabled. **Variants:** outlined (default), filled (quiet grouping on a white sheet or inside a card; on the canvas it would vanish).
- **Do** make the whole card the tap target when it opens one thing.
- **Don’t** nest cards inside cards; use spacing or a divider.

### List tile

- **When to use:** rows in lists, settings and menus. **Anatomy:** at least 56dp; an icon in a neutral 40dp circle (`ContrastIconBubble`) or an avatar, a 14 title over a 12 subtitle, then a value or chevron. **States:** idle, pressed, focus, selected (bold, check, pale fill), disabled.
- **Do** add `showChevron` when the row opens a new page.
- **Do** keep the title to one idea and the subtitle to supporting detail.
- **Don’t** put more than one action in a row.

### Options: tiles, cards, product options

- **When to use:** one choice from a few, when each needs more than a label. `ContrastOptionTile` for a line or two with a radio at the end (payment, delivery); `ContrastSelectCard` when each has a picture and details (a seller, a plan); `ContrastOptionChip` for a product's sizes, sold-out ones struck through.
- All stay white (product options take the pale fill) and mark the choice with a 1.5dp outline and the radio.
- **Do** preselect the safest option and show its price on the tile.
- **Don’t** mix two kinds of option in one question.

### Accordion

- **When to use:** details most people skip. **Anatomy:** a card whose header is one button with a title, an optional summary and a chevron; `flat` inside another card. It opens in place and announces expanded or collapsed.
- **Do** put the fact people look for in the summary (“Free over USD 50”).
- **Don’t** hide prices, conditions or errors in one.

### Facts, meters, inclusions

- `ContrastFactsGrid` shows three or six key facts as equal tiles; `ContrastLevelMeter` a named level (“Moderate”, 2 of 3); `ContrastMeterRow` a share with its reading; `ContrastInclusionList` what a price covers and what it does not.
- **Do** write the level or the reading in words; the bar never stands alone.

### Divider & section header

- **Do** use dividers between groups, not between every row.
- **Do** title groups with `ContrastSectionHeader` (title-large); it is announced as a heading. With an action (“See all”) the whole header becomes one 48dp row that opens it, read with its section: “See all: Recent orders”.

### Badge

- **When to use:** unread counts or “something new” on an icon. **States:** count (capped at 99+), dot, hidden at 0.
- **Do** pass a `semanticLabel` that says what the number means.
- **Don’t** use badges for item status; use a tag.

### Tag

- **When to use:** static metadata and item status. **Anatomy:** a pill at least 24dp tall. **Variants:** neutral (white with a hairline), outline (ink rim), strong (solid); optional status icon, or a `dot` for something live.
- **Do** use at most one `strong` tag per item.
- **Don’t** make tags tappable; use chips.

### Avatar

- **When to use:** people and organisations. **Anatomy:** photo, or initials on a muted circle.
- **Do** always pass the name; it becomes the accessible label and the initials.

### Notice (banner)

- **When to use:** persistent messages about a page or section. **Anatomy:** 12dp padding, a 20dp icon, a 14 title over a 12 message. **States:** info, success, warning, error; dismissible; with action.
- **Do** place it above the content it refers to.
- **Do** keep one notice per region; combine messages.
- **Don’t** use a notice for transient confirmation; use a toast.

### Toast

- **When to use:** brief confirmation of an action the user just took. **Anatomy:** inverse surface, optional status icon, one line, optional single action; 4dp corners, at most 600dp wide. It stays 3s, or 5s with an action.
- **Do** offer “Undo” for reversible destructive actions instead of a confirmation dialog.
- **Don’t** put errors that need action, or anything people must read later, in a toast.

### Dialog

- **When to use:** a decision that blocks the task, especially destructive confirmation. **Anatomy:** 28dp corners, title in headline-small, supporting text, actions at the end: a tertiary pill to dismiss, then the confirm pill.
- **Do** repeat the verb in the confirm label: “Delete address”, never “OK”.
- **Do** make the confirm the primary pill — except for destructive actions: `ContrastDialog.destructive` uses the destructive pill (secondary style with a strong 2dp rim and a warning icon), never the filled primary, so the dangerous choice is never the most inviting one.
- **Do** keep dates and amounts together with no-break spaces (`ContrastFormat.date` does).
- **Don’t** stack dialogs or open one on page load.

### Bottom sheet

- **When to use:** short sub-tasks in context — sort, filter, share, pick an option, a short form. **Anatomy:** 28dp top corners, a pill drag handle, a header with the title on the start side and a close button on the end side, content that hugs its height up to 85% of the screen and scrolls inside beyond it, an optional sticky footer with the primary pill. `canvas: true` draws the sheet in the grey canvas so white rows and cards read on it.
- **Header forms** (`ContrastSheetHeader`): plain (a line, back, a text action, a pinned search field), `.lead` (an avatar or thumbnail beside the title), `.centered` (an icon in a circle, for a permission or message), `.photo` (a full-bleed photo).
- **Do** let people dismiss by swipe, scrim tap, close button, Escape and system back.
- **Do** keep the keyboard from covering fields (the sheet adds the keyboard inset).
- **Don’t** put multi-step flows in a sheet; use a page.

### Progress bar, spinner, skeleton

- **Do** use a determinate progress bar when the amount is known, a spinner for short unknown waits, and skeletons for first loads of known layouts.
- Skeletons are one flat, still tone: a loading screen paints once and rests.
- **Do** show nothing for waits under ~300ms.
- **Don’t** block the whole screen with a spinner when only a section is loading.

### Empty state

- **When to use:** nothing to show — first use, no results, error, offline. **Anatomy:** a white card at its own height, with an icon in a 64dp circle, a title, a message and one full-width action.
- **Do** say what is going on and offer the next step (“Clear filters”, “Retry”).
- **Don’t** blame the user or show raw error codes.

### Tooltip

- **Do** use tooltips to name icon-only controls (built into icon buttons).
- **Don’t** hide essential information in a tooltip; touch users rarely see it.

### Menu

- **When to use:** secondary actions behind “More options”. **Anatomy:** a rounded-rectangle surface; items with optional icons whose press and focus highlight is a pill inset 4dp from the edge; destructive last after a divider.
- **Don’t** put the primary action in a menu.

### Tabs

- **When to use:** 2–6 peer views of the same content that scroll sideways. **Anatomy:** labels on the page with a 32dp pill, drawn like a chosen chip, behind the selected one — no underline, no track (a track would read as a segmented control and clips when tabs scroll). **States:** selected, unselected, focus.
- **Do** prefer the segmented control for 2–4 fixed options; use the tab bar only when the views are many or their labels long.
- **Don’t** use tabs for sequential steps.

### Top bar & headers

- **Forms:** *title* — back on the start edge (mirrors in RTL), the title on the start side in title-large emphasized (one line, ellipsis), up to two actions on the end edge; *home* (`ContrastTopBar.home`) — menu on the start edge (with room for one more button, `beside`), the product mark or name centred, search on the end edge.
- **Anatomy:** 64dp; back and actions are 40dp white discs (`ContrastIconButtonVariant.surface`) inside 48dp targets, placed so the disc edge sits on the 16dp content edge.
- **Frosted header:** on long scrolling pages use `ContrastSliverHeader` as the first sliver: solid at rest, it frosts (canvas at 85% over a blur) once content scrolls under it; `revealTitle: true` fades the title in only then, for pages that open with their own large heading.
- **Do** show a back button whenever the page can go back.
- **Don’t** repeat the app name as every page’s title, or put more than two actions in the bar.

### Bottom navigation & navigation rail

- **When to use:** 3–5 top-level sections. Bottom navigation below 600dp, rail at 600dp and wider.
- **Island (default):** a 72dp frosted ink pill that hugs its tabs, centred above the bottom safe area. The current tab is a white pill with its icon over a bold label; it slides to the next one. The others show their icon only, and always say their name to screen readers and on long press. Use `Scaffold(extendBody: true)`: content scrolls under the island and the scaffold adds its height to the body's bottom padding, so the last item always clears it.
- **Docked (`style: ContrastNavStyle.docked`):** an 80dp full-width ink bar with the same white pill and every label shown. Use it when content must never run under navigation (full-bleed maps, editors with bottom toolbars), for dense, tool-like apps, or when the icons are not known well enough to stand alone.
- **Do** use icons people know and labels of one word; if an icon needs its label to be understood, use the docked bar.
- Counts carry a ring in the colour behind them and stop at 9+.
- **Do** preserve each section’s scroll position and sub-navigation when switching.
- **Don’t** use bottom navigation for actions, or show it together with a `ContrastActionFooter` or `ContrastActionBar`.

### Action bar & page templates

- **Action bar** (`ContrastActionBar`): the one action of a product or detail page, floating: a 64dp frosted ink pill with the price, its unit and a struck original, then a round arrow, a labelled pill, or — at the last step of a checkout — one full button. The whole bar takes the tap. Once the item is in the basket, `quantity` puts a stepper in the action's place.
- **List page** (`ContrastListPage`): a titled bar, an optional fixed header, content on the 16dp grid and one bar at the foot, docked or floating; `.pinned` frosts the bar over slivers.
- **Detail page** (`ContrastDetailPage`): a photo first, white buttons over it, a bar that frosts once the photo has passed, the action bar at the foot.
- **Do** assemble new screens from these templates; they handle the safe areas and the space under a floating bar.
- **Don’t** put two bars at the foot of one screen.

### Carousel & page dots

- **When to use:** a few (2–6) promotional or editorial slides at the top of a home or catalogue. **Anatomy:** full-width rounded media (16dp), page dots below — the current page a 32 × 6dp ink pill, the others 12 × 6dp in grey.
- **No autoplay:** it never moves on its own. Swipe, or tap a dot; it loops both ways. Each slide is announced as “Slide n of m”; the dots are one adjustable control for screen readers.
- **Do** make every slide make sense on its own and lead to something.
- **Don’t** put content people must read in full, or the only path to a feature, in a carousel.

### Pagination

- **Anatomy:** circular previous / next buttons around the readout in a muted pill.
- **Do** use pagination for tables and large result sets where position matters; use “Load more” for feeds on phones.
- **Do** announce the new page (“Page 3 of 12”).

### Step indicator

- **When to use:** linear flows of 3–6 steps. **Anatomy:** “Step 2 of 4 · Delivery” over a row of 4dp segments.
- **Do** name the current step in words; fill alone is not enough.
- **Don’t** use it for loading progress.

### Table

- **When to use:** comparing records across attributes. **States:** row selected, column sorted.
- **Do** right-align numeric columns with tabular figures; the component does when `numeric: true`.
- **Do** let wide tables scroll horizontally rather than squeezing columns.
- **Don’t** use tables for simple lists on phones; use list tiles.

### Date field & date picker

- **Do** use the date field for dates where a calendar helps (bookings, deadlines).
- **Do** format dates with the app’s locale (`ContrastFormat.date`).
- **Don’t** use a calendar for dates of birth; use a text field with a format hint.

### Reviews & ratings

- **Stars** (`ContrastStars`) are solid: ink up to the score, grey after it; fractions round to the nearest half (4.6 shows four and a half). No outline stars — they read as “favourite”.
- **Rating meta** (`ContrastRating`): star, average and count, beside a title or price. **Summary** (`ContrastRatingSummary`): the average large, stars, the counted plural (“1,204 reviews”) and per-star pill bars.
- **Review card** (`ContrastReviewCard`): avatar, name, stars and date, then two lines with “More” — shown only when the text is longer.
- **Rating input** (`ContrastRatingInput`): five 48dp star targets and a word for the score (“Very good”), announced live.
- **Don’t** show an average without its count.

### Tickets & passes

- **When to use:** things people keep or show — receipts, passes, vouchers. Browsing stays on cards.
- **Ticket** (`ContrastTicket`): two parts on one white shape with a hairline and card corners, torn along a dashed line between two round notches; the top holds header (status tag, title, one line), a from → to route row with an icon in the middle, and label-over-value facts; the stub holds the code mark, the reference (always left to right) and a hint.
- **Pass** (`ContrastPass`, `ContrastStubTicket`): a wide ticket with the code on a side stub that moves to the left in RTL; `ContrastPass.today` puts the time large on the day of use. **Voucher** (`ContrastVoucher`): the amount large, the code with Copy.
- `ContrastCodeMark` is a placeholder; render a real QR or barcode in its place in production.

### Messaging

- **Bubbles** (`ContrastChatBubble`): mine on the inverse fill at the end, theirs on the surface at the start (with name and avatar in groups); the corner toward the speaker is tight and mirrors in RTL; a `role` can follow the name and an `attachment` sit above the text; group a run with `grouped` and show the time once. Delivery is an icon (clock, faded tick, solid tick) and a spoken word.
- **Typing** (`ContrastTypingIndicator`): three dots, still under reduce motion, announced live.
- **Composer** (`ContrastChatComposer`): one white rounded body with attach inside its start, a field that grows to four lines and a round send button inside its end, solid only with text; `onStop` turns it into Stop while a reply is written; `docked` adds the frosted strip at the foot of a thread.
- **Around it:** `ContrastQuickReplies` for ready answers, `ContrastChatNote` for what happened in the thread, `ContrastConversationTile` for the inbox.

### Checkout & details

- **Action footer** (`ContrastActionFooter`): docked at the bottom — the total on one line (an optional struck original beside it), a full-width primary button under it, an optional text action; a hairline on top and the safe area below.
- **Price** (`ContrastPrice`): the amount, an optional unit and a struck-through original announced as “was …”; format amounts with `ContrastFormat.currency` first.
- **Basket line** (`ContrastCartLine`): thumbnail, name, option, price and stepper; the last minus is a bin that collapses the line. `ContrastSummaryRow` for costs and the total; `ContrastPromoCodeField` for one code.
- **Facts:** `ContrastInfoRow` for a fact with an icon (label over value), `ContrastKeyValueCard` for label–value details with an Edit action; `ContrastTimeline` for order tracking and agendas (done = solid dot, upcoming = ring, spoken); `ContrastResultHeader` for the outcome at the top of a confirmation; `ContrastAvatarGroup` for participants.

## Patterns

### Forms & validation

- **Do** ask only for what you need; every field costs completion.
- **Do** order fields the way people think about them (name, then email, then password).
- **Do** use one column on phones.
- **Do** validate on submit first, then live per field once a field has been touched or submitted.
- **Do** summarise errors in an error notice at the top (“Fix 2 errors to continue”) and move focus to it.
- **Do** keep the submit button enabled and explain what is missing.
- **Do** preserve entered data after an error.
- **Don’t** clear a field because its value is invalid.
- **Don’t** use placeholder text as instructions.

### Errors, empty, loading and offline

- **Do** distinguish four states for every data view: loading (skeleton), empty (empty state with next step), error (empty state with Retry), offline (offline empty state or notice).
- **Do** write errors in three parts: what happened, why if known, what to do now.
- **Do** keep cached content visible when offline and show an offline notice above it.
- **Do** retry automatically when the connection returns, and say so.
- **Don’t** show stack traces, codes or “Something went wrong” with no way forward.

### Feedback: toast vs notice vs dialog vs sheet

- **Toast** — confirms a completed action; disappears; optional Undo.
- **Notice** — persistent information about the page; stays until resolved or dismissed.
- **Field error** — a specific input is wrong; sits under the field.
- **Dialog** — the user must decide now; blocks the task.
- **Sheet** — a short sub-task in context; the page stays visible. Its primary action sits in the sticky footer.
- **Choosing between sheet and dialog:** a dialog asks one question and has two answers; a sheet holds a small task (choose, filter, fill two fields). If it needs scrolling or more than two actions, it is a sheet; if it is irreversible, it is a destructive dialog.
- **Do** pick the lightest pattern that does the job.
- **Don’t** use a dialog to report success.

### Destructive actions

- **Do** prefer undo (toast with Undo) for reversible deletions.
- **Do** confirm irreversible actions with `ContrastDialog.destructive`, naming the object and the consequence. Its confirm is the destructive pill (secondary style, strong 2dp rim, warning icon) next to a tertiary Cancel — never the filled primary.
- **Do** put destructive menu items last, after a divider, and destructive list rows at the bottom of settings.
- **Do** require typing the name for actions that destroy large amounts of data (delete workspace).
- **Don’t** make the destructive option the default focus in a dialog.

### Navigation & back

- **Do** keep top-level destinations in the bottom navigation island (or the rail on wide screens); everything else is reached by drilling in, with the title-form top bar and its back button.
- **Do** hide the island on drilled-in task pages that end in an action footer (checkout, compose); one bottom bar at a time.
- **Do** make system back and the top-bar back do the same thing.
- **Do** ask before leaving a page with unsaved changes (confirm dialog with “Leave” and “Keep editing”).
- **Don’t** trap people in flows without a way back or out.

### Search & filter

- **Do** place the search field at the top of the list it searches.
- **Do** show active filters as selected chips and a “Clear filters” action.
- **Do** show the result count in words and keep it in a live region.
- **Do** keep the query and filters when people return to the list.
- **Don’t** hide filters in a sheet when there are only two or three; use chips.

### Lists & pagination

- **Do** show 20–50 items per load, with a “Load more” button or infinite scroll plus a loading row.
- **Do** keep row height consistent within a list.
- **Do** support pull-to-refresh on phones for lists that change.
- **Don’t** reorder a list while people are reading it; show “New items” instead.

### Onboarding

- **Do** let people use the product before asking them to sign up, when possible.
- **Do** keep onboarding to three screens or fewer, each with one idea, with Skip always available.
- **Do** teach in context (empty states, first-use notices) rather than with tours.
- **Don’t** ask for permissions during onboarding without context.

### Permissions

- **Do** ask for a permission at the moment it is needed, after explaining why in your own UI.
- **Do** provide a way forward when permission is denied (an empty state with “Open settings”).
- **Don’t** ask for several permissions at once.

### Notifications

- **Do** let people choose notification types individually in settings.
- **Do** make every notification actionable and deep-link to the right place.
- **Do** show in-app unread counts with badges and clear them when seen.
- **Don’t** use notifications for marketing without explicit opt-in.

### Settings

- **Do** group settings by topic with section headers; most-used first.
- **Do** use switches for immediate settings and list rows with chevrons for sub-pages.
- **Do** show the current value on rows that open choices (“Language · English”).
- **Do** put sign out and delete account at the end.
- **Don’t** require a Save button for switch-based settings.

### Checkout & payment

- **Do** show a step indicator, the total at every step and the final amount on the pay button (“Pay USD 158.80”).
- **Do** show itemised costs (subtotal, delivery, tax) before payment; no surprises on the last step.
- **Do** use a lock icon and plain words to signal secure payment; never fake badges.
- **Do** keep the basket when payment fails, and explain how to fix the failure.
- **Don’t** pre-tick add-ons, insurance or subscriptions.

### Data display

- **Do** format numbers with grouping (`ContrastFormat.number`), compact large counts (`ContrastFormat.compact`), cap badges (`badgeCount`).
- **Do** format currency with the code or symbol and fixed decimals (`ContrastFormat.currency`); code and amount are bidi-isolated together so they stay in order inside RTL text.
- **Do** format dates and times with the app’s locale (`ContrastFormat.date`, `time`); use ISO dates in tables.
- **Do** use tabular figures for numbers that change or align.
- **Do** isolate phone numbers, codes, URLs and Latin names inside RTL text (`ContrastFormat.isolate`).
- **Do** use relative times for recent events (“5 min ago”) and absolute dates beyond a week.
- **Do** show the exact value on detail screens when a list shows a compact one.
- **Don’t** use colour to show positive or negative values; use a sign (+/−), words or an arrow icon.

### Content & tone

- **Do** write short, plain, active sentences; lead with what matters.
- **Do** use the same word for the same thing everywhere (pick “basket” or “cart”, not both).
- **Do** address people as “you”; refer to the product as “we” only when it acted.
- **Do** use numerals (“3 items”), not words (“three items”).
- **Do** write button labels as verbs and headings as nouns or questions.
- **Don’t** use jargon, internal names or blame (“You entered an invalid…”).
- **Don’t** use exclamation marks in errors.

### Accessibility

- **Contrast:** **Do** keep text at 4.5:1 and control boundaries at 3:1; the roles do this — do not override them with arbitrary greys.
- **Focus:** **Do** keep the visible focus ring (2dp in the inverse colour with a 2dp gap) on every interactive element; use `ContrastTappable` or `ContrastFocusRing` for custom controls.
- **Keyboard:** **Do** make every action reachable with Tab and activatable with Enter or Space, in a logical order.
- **Screen reader:** **Do** label every control, mark headings, group related content with `MergeSemantics`, and announce changes with live regions.
- **Screen reader:** **Do** say status in words (“Error: card declined”), not just with an icon.
- **Text scaling:** **Do** support 200% text scale without truncation or overlap; test at 1.0 and 2.0.
- **Reduce motion:** **Do** wrap durations in `ContrastMotion.of(context, …)`; spinners stop when reduce motion is on, and nothing else loops.
- **RTL:** **Do** use directional insets and alignments, let directional icons mirror, and test every screen in RTL.
- **Targets:** **Do** keep every target at 48 × 48dp or larger (page dots, at 24dp, are the one exception).
- **Time:** **Don’t** auto-dismiss anything people need to act on; a toast leaves after 5 seconds at most, so its action must also be reachable elsewhere.
- **Don’t** convey information by colour, shape or position alone.

### Motion

- Durations: fast 150ms (press, ticks), quick 200ms (a line collapsing), normal 250ms (segments, tabs, expanding), slow 350ms (sheets, pages, the navigation pill), loop 1200ms (typing dots, spinners).
- Curves: standard for on-screen changes, enter (decelerate) for arriving, exit (accelerate) for leaving.
- Spring (`ContrastMotion.spring`): for marks that travel between places and can be redirected on the way — the navigation pill, the selected segment, a slide let go of. It settles in about 300ms, keeps its speed when its target changes, and never bounces. Use `ContrastSpringBuilder` for a mark of your own.
- Moving between pages says how they relate:
  - a card opens **its own page**: `ContrastOpenCard` — the card grows into the page and shrinks back to its place. The page needs a back button, because this transition has no iOS back swipe;
  - the **next or previous step** of a flow: `ContrastStepSwitcher` under the step indicator — forward comes from the end side, back from the start side, mirrored in RTL;
  - **another section** of the app: `ContrastTabSwitcher` behind the bottom navigation or rail — one page fades out, the next fades in, and each keeps its scroll position;
  - anything else: push a route and keep the platform’s own transition.
- **Do** use motion to show where something came from or went.
- **Do** respect reduce motion everywhere.
- **Don’t** use a sideways slide between sections, or a fade between steps: the movement would tell people the wrong thing.
- **Don’t** animate for more than 350ms on interaction, animate decoration, or move anything on an idle screen (no autoplay, no shimmer).

## The Contrast logo

The logo marks Contrast itself: its website, gallery, plugin and documentation. A product built with Contrast uses its own logo, passed as `mark:` to `ContrastTopBar.home`.

- **The mark:** a half ring and the half disc that answers it, on one straight cut — the same shape in black and in white. **The logo:** the mark, then the name in lowercase, its letters as tall as the half disc.
- Files are in `docs/brand/` (SVG, black and white). They are drawn by `tool/generate_logo.py`, along with the favicons and app icons: change the drawing there, never in one file.
- **Do** write the name in lowercase only inside the logo. In text it is Contrast, with a capital.
- **Do** use the mark alone where the name is already on screen or there is no room for it: browser tabs, app icons, a navigation rail.
- **Do** keep it at 16px or taller, and at 16, 32 or 48px when you can: there every straight edge lands on a whole pixel.
- **Do** leave half the mark's height clear on every side.
- **Do** use the black files on light surfaces and the white files on dark ones. On a photo, put the mark on a solid black or white tile.
- **Don’t** mirror it in right-to-left layouts, rotate it, outline it, add a shadow, give it a colour or a grey, or type the name yourself beside the mark.

## Theming & extending

Contrast is a base. A product can add identity without breaking the monotone guarantees.

- **Do** change the font with `ContrastTypography.withFamily`; keep the scale, weights and leading.
- **Do** adjust neutral roles (e.g. a warmer off-white canvas) with `ContrastColors.copyWith`, then run the contrast tests.
- **Do** add a product accent through a separate `ThemeExtension` (for example `BrandAccent`) used only for brand moments: logo, illustrations, marketing surfaces, a single hero.
- **Do** keep every meaning-carrying state (selection, focus, status, disabled) on Contrast roles, so the product stays usable for people who cannot see the accent.
- **Do** check accent pairs against 4.5:1 (text) or 3:1 (shapes) on both canvases if an accent must sit on interactive elements.
- **Don’t** recolour `status` to red/green/amber; add icons and words instead, as Contrast does.
- **Don’t** fork components to restyle them; wrap them or extend the theme, and contribute missing options back.
- **Don’t** introduce new spacing, radius or type values in a product; propose a token.

```dart
final theme = ContrastTheme.light.copyWith(
  typography: ContrastTypography.withFamily('Inter'),
  colors: ContrastColors.light.copyWith(canvas: const Color(0xFFF7F7F7)),
);
MaterialApp(theme: ContrastTheme.material(theme));
```

## Contribution & versioning

- Contrast follows semantic versioning: patch for fixes, minor for new components, roles or options, major for removed or renamed APIs and changed token values.
- **Do** propose a new component only when it is needed by two or more products or patterns.
- **Do** include API docs (purpose, use for, don’t use for, tokens), tests in LTR and RTL at text scale 1 and 2, and a gallery entry for every new component.
- **Do** keep `flutter analyze`, `dart format` and `flutter test` clean before merging.
- **Do** record every change in CHANGELOG.md and update TOKENS.md, COMPONENTS.md and these guidelines in the same change.
- **Do** deprecate before removing; keep deprecated APIs for one minor version with a migration note.
- **Don’t** change a token value in a patch release.
