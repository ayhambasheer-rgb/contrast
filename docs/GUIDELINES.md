# Contrast design guidelines

Contrast is a monotone baseline design system for mobile products: black, white and a neutral grey ramp. These guidelines are product-agnostic. Each rule is one line. **Do** lines describe the expected practice; **Don’t** lines describe a known failure. When a rule and a deadline disagree, the rule wins; when a rule and a real user need disagree, raise it (see Contribution & versioning).

> Use a component before building a custom widget. Use a token before typing a number. Never use colour to say something words and icons can say.

## Principles

- **Clarity over decoration.** Every element earns its place by helping someone finish a task.
- **Hierarchy by weight, size and space.** With no hue to lean on, type weight, size and whitespace carry importance.
- **State by fill and stroke.** Selected is a solid fill or a 2dp outline; idle is a hairline or nothing.
- **Status by icon and words.** Errors, warnings, successes and info always have an icon and a sentence, never just a tint.
- **One primary action per view.** If two actions compete, one of them is secondary.
- **Accessible by construction.** Every pair of ink and surface meets WCAG 2.2 AA; every target is at least 48dp; every control has a name.
- **Ready for every language.** Layouts mirror in right-to-left, text wraps at 200% scale, line heights fit tall scripts.
- **Calm motion.** Motion explains change; it never decorates or delays.
- **Extend, don’t fork.** Products add identity on top through documented extension points (see Theming & extending).

## Colour in monotone

### The palette

- Contrast uses pure black `#000000`, pure white `#FFFFFF` and a neutral grey ramp: 50 `#FAFAFA`, 100 `#F2F2F2`, 200 `#E5E5E5`, 300 `#D4D4D4`, 400 `#A3A3A3`, 500 `#737373`, 600 `#525252`, 700 `#404040`, 800 `#262626`, 900 `#1A1A1A`.
- Greys are used only for surfaces, borders, disabled states and secondary text.
- **Do** read colours through roles: `context.colors.textPrimary`, `context.colors.surface`.
- **Don’t** use `ContrastPalette` values or `Color(0x…)` literals in screens or components.
- **Don’t** introduce a hue for meaning anywhere in the base system — not red for errors, not green for success, not blue for links.

### Roles

- `canvas` is the page; `surface` holds content (cards, sheets, dialogs); `surfaceMuted` fills quiet controls (fields, chips, tracks); `surfaceSunken` recesses areas (table headers, code).
- `textPrimary` is for headings, body and primary icons; `textSecondary` for supporting text; `textDisabled` for disabled content only.
- `borderSubtle` is decorative (dividers, card outlines); `borderStrong` outlines controls and meets 3:1; `borderSelected` is the 2dp “this one” stroke.
- `action`/`onAction` are the primary button; `selected`/`onSelected` mark the active item; `surfaceInverse`/`onSurfaceInverse` are toasts and tooltips.
- `status` inks status icons and strokes; `focus` is the focus ring; `scrim` dims behind overlays.
- **Do** pick the role by meaning, not by the colour it happens to be today.
- **Don’t** use `borderSubtle` as the only boundary of an interactive control — it is below 3:1.

### Hierarchy without hue

- **Do** create hierarchy with type role first (headline → title → body → caption), then weight, then `textSecondary`.
- **Do** separate regions with spacing first, a surface step second and a hairline third.
- **Don’t** use more than two text inks (`textPrimary`, `textSecondary`) in one component.
- **Don’t** use grey text below `textSecondary` for anything a person must read.

### State without hue

- **Do** show selected items as a solid `selected` fill with `onSelected` content (tabs, nav items, chips, segments), or a 2dp `borderSelected` outline (cards, choices).
- **Do** show hover, focus and press as an ink layer at 6%, 10% and 12% of the content colour.
- **Do** show disabled controls with `actionDisabled` fills and `textDisabled` content, and remove them from focus order.
- **Don’t** rely on a fill change alone for binary state: switches show a check in the thumb, chips show a check mark, segments bold their label.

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

- Light: textPrimary/canvas 20.1:1; textSecondary/canvas 7.5:1; textSecondary/surfaceMuted 7.0:1; onAction/action 21:1; onActionDisabled/actionDisabled 6.2:1; borderStrong/canvas 4.5:1; borderStrong/surfaceMuted 4.2:1.
- Dark: textPrimary/canvas 21:1; textSecondary/canvas 8.3:1; textSecondary/surfaceMuted 6.0:1; onAction/action 21:1; onActionDisabled/actionDisabled 6.0:1; borderStrong/surface 3.7:1; borderStrong/surfaceMuted 3.2:1.
- **Do** keep every text pair at 4.5:1 or more and every control boundary at 3:1 or more; the test suite checks every promised pair.
- **Don’t** place `textSecondary` on `surfaceHover` or any image without checking the ratio.

## Typography

- The default family is the platform system font; set a product family with `ContrastTypography.withFamily('Family', fallback: [...])`.
- The scale has 15 roles: display (48/40/34), headline (30/26/22), title (20/17/15), body (16/14/13), label (15/13/12).
- Every role has a line height of at least 1.4 (body 1.5), so Arabic, Hebrew, Thai, Devanagari and Vietnamese never clip.
- Weights are 400 (body), 500 (emphasis), 600 (titles, labels) and 700 (display, headlines, selected and error emphasis).
- **Do** use `bodyLarge` for reading text and field values, `bodyMedium` for supporting text, `bodySmall` for helper and error text.
- **Do** use `.emphasized` to step one weight up instead of changing colour.
- **Do** use `.tabular` for prices, counts, timers and table numbers.
- **Do** write in sentence case: “Save changes”, not “Save Changes” or “SAVE CHANGES”.
- **Do** keep reading lines between 45 and 75 characters; cap content at `ContrastSize.maxContentWidth` on large screens.
- **Don’t** set font sizes inline; if a size is missing, the design needs a different role.
- **Don’t** use all caps for more than a few words (table headers and overlines only), and never in scripts without case.
- **Don’t** use italics for emphasis in multilingual products; many scripts have no italic.
- **Don’t** truncate titles or labels that carry meaning; wrap to two lines first.

## Layout & spacing

- Spacing is a 4/8 grid: 4, 8, 12, 16, 24, 32, 48, 64 (and 2 for optical nudges only).
- The phone page margin is 16; cards pad 16; dialogs and sheets pad 24; sections are 32 apart.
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

- **Pills for controls.** Every single-line thing you press, toggle or read as a label is fully rounded (`ContrastRadius.control` = full, `ContrastShape.pill`): buttons of every variant and size (including loading), chips, the segmented control (track *and* selected segment), tab indicators, search, the quantity stepper, tags and badges, menu-item highlights (pills inset 4dp from the menu edge), the bottom-navigation island and its indicators, the rail indicator, step segments, page dots, the pagination readout, progress tracks. Icon buttons, avatars and dots are circles.
- **Rounded rectangles for containers.** Anything that holds content of unknown height keeps a finite radius: text fields 12 (`field`), notices 12 (`container`), menus and tables 8 (`menu`), cards 20 (`card`), dialogs, the date picker and sheet tops 28 (`dialog` / `sheet`), carousel media 16 (`media`).
- **Why.** A pill is the strongest "press me" signal a monotone system has — it needs no colour. On a box that may grow (a card, a dialog, a field with a label, helper and error), a stadium turns into a blob and wastes its corners, so containers stay rectangles and the two families never blur.
- **Toasts and tooltips** use a radius of half their one-line height (28 and 16): exactly a pill at one line, a rounded rectangle — not a blob — when the text wraps at large sizes.
- **Single-line text fields** are filled rounded rectangles (12), not pills: they carry a label above and helper or error text below and share their shape with multi-line fields. Search, which is one line with no label, is the pill version of the same filled field.
- **Focus rings follow the shape**: 2dp, 2dp outside the control, a pill around pills, a circle around circles, a 22dp-radius rounded rectangle around a 20dp card.
- **Do** use `ContrastRadius` semantic names and `ContrastShape` — never `BorderRadius.circular(n)` in a component.
- **Do** keep inner radius = outer radius − inset when nesting rounded shapes.
- **Don’t** pill a container, or square a control.

### Stroke and elevation

- Stroke: 1 for structure, 2 for selected, error (focused), warning and focus, 4 for the error bar. Selected rims are drawn over the content, so selection never shifts layout.
- Elevation: flat everywhere. Floating surfaces — menus, dialogs, sheets, toasts and the navigation island — are the one place a shadow is allowed: one soft shadow in light, an outline in dark (shadows vanish on black).
- Surfaces: a grey-50 canvas with white cards, sheets and the island on it in light; black canvas with grey-900 surfaces in dark.
- **Don’t** add shadows to cards, buttons or bars.

### Touch targets and density

- **Do** give every interactive element a hit area of at least 48 × 48dp, even when it draws smaller (small buttons draw 36 and pad to 48).
- **Do** leave at least 8dp between adjacent targets.
- **Don’t** stack more than one small button per row on phones.

## Iconography & imagery

- Icons are **Hugeicons stroke-rounded**, named by meaning in `ContrastIcons` (`back`, `delete`, `error`) and drawn with `ContrastIcon`. Contrast ships no Material glyphs: never use `Icon(Icons.x)`. The full Hugeicons set is reachable through `HugeIcons` for one-offs; promote anything used twice into `ContrastIcons`.
- Icon sizes come from `ContrastSize`: 16 (inline, badges, tags), 20 (inside buttons, chips), 24 (default, fields, navigation), 32 (feature, rating input), 48 (empty states).
- One stroke weight everywhere — 1.5dp at 24, scaled gently with size so small icons stay legible and large ones refined. Icons never get heavier for emphasis; colour, containers and fill carry state.
- Colour follows the nearest `IconTheme` (so icons take a button's, chip's or navigation item's foreground) or a colour role — never a literal.
- **Do** keep the glyph outlined when selected and let the container carry the state (the inverse pill in navigation); fill only closed shapes that mean "on" (`favoriteFilled`, `bookmarkFilled`, `starFilled`).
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

- **When to use:** an action that changes something or moves forward. **Anatomy:** a pill holding an optional icon, the label (a verb) and an optional trailing icon. **States:** enabled, hover, focus (ring following the pill), pressed, disabled, loading.
- **Do** use one `primary` per view, `secondary` for alternatives, `tertiary` for low-emphasis inline actions, `destructive` for irreversible actions.
- **Do** write labels as verbs that say the outcome: “Save address”, “Delete order”.
- **Do** use `loading: true` while the action runs; keep the label so the button does not jump.
- **Do** use `size: large, expand: true` for the bottom-of-screen primary action on phones.
- **Don’t** use “OK”, “Yes” or “Submit” when a specific verb exists.
- **Don’t** disable a submit button to signal invalid input; let people press it and show what to fix.
- **Don’t** put a destructive and a primary button side by side outside a confirmation dialog.

### Icon button

- **When to use:** universally recognised actions (close, back, search, share, more, favourite). **Variants:** standard, filled, outlined, surface (a 40dp white disc in a 48dp target — top bars and media); selected for toggles.
- **Do** always pass `semanticLabel`.
- **Don’t** use more than two actions in a top bar; move the rest into a `ContrastMenu`.

### Text field

- **When to use:** free text, numbers, email, passwords. **Anatomy:** label above; a 56dp filled field (neutral fill, no stroke at rest, 12dp corners, 16dp side padding); helper or error below. **States:** idle, focus (2dp ink ring), error (1dp strong stroke + diamond icon + bold message; 2dp while focused), disabled, read-only.
- **The fill flip:** fields use the muted fill on the canvas and on white surfaces, and flip to white on a filled surface (a filled card, a canvas sheet). `ContrastSurfaceScope` carries this; filled cards and canvas sheets set it.
- **Do** keep the label visible above the field at all times.
- **Do** mark the few optional fields “(optional)” rather than the many required ones.
- **Do** set `keyboardType`, `textInputAction` and `autofillHints`.
- **Do** write errors that say how to fix it: “Enter an email address like name@example.com.”
- **Don’t** use the hint as the label.
- **Don’t** validate on every keystroke before the first submit.

### Search field

- **When to use:** searching or filtering a list. **Anatomy:** the pill form of the filled field: leading search glyph, hint, clear button. **States:** empty, typing (clear button; clearing keeps focus and the keyboard), focus (2dp ring following the pill), disabled.
- **Do** say what is searched in the hint: “Search orders”.
- **Do** show the result count in words below and an empty state for no results.
- **Don’t** use a search field for structured input.

### Checkbox

- **When to use:** independent on/off choices, multi-select, consent. **States:** unchecked, checked, indeterminate, disabled, error.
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

- **When to use:** filters (`filter`), compact single choice (`choice`), entered values (`input`). **Anatomy:** a pill. **States:** unselected (hairline), selected (solid fill + check), disabled.
- **Do** keep chip labels to one or two words.
- **Don’t** use chips as primary actions or navigation.

### Segmented control

- **When to use:** switching a view or mode in place (Day / Week / Month, Upcoming / Past, List / Map). **Anatomy:** a 48dp white pill track with a hairline; the selected segment is a solid black (inverse) pill with a bold white label that slides to the choice. **States:** selected, unselected, disabled, pressed, focus. Every segment's hit area is the full 48dp height.
- **Do** keep 2–4 short segments; labels stay on one line and ellipsize at large text sizes.
- **Do** prefer it over tabs for in-place switches inside a page, a card or a sheet — it is the default "tabs" control of Contrast.
- **Don’t** use it for page-level navigation; use bottom navigation.

### Quantity stepper

- **When to use:** small integer quantities. **Anatomy:** one pill with a hairline holding minus, the value and plus. **States:** idle, at minimum, at maximum, disabled.
- **Do** set `min` and `max`; the buttons disable at the bounds and screen readers can adjust the value.
- **Don’t** use it for values above ~20; use a numeric field.

### Slider

- **When to use:** approximate values in a range. **Anatomy:** a fully rounded 4dp track with a round thumb; the value bubble is a pill. **States:** idle, dragging, disabled, focus (arrow keys).
- **Do** show the formatted value next to the label.
- **Don’t** use a slider when the exact value matters.

### Card

- **When to use:** one item in a collection or a group of related facts. **Anatomy:** optional media clipped to the top corners, content with 16dp padding, a white surface with a hairline and 20dp corners, no shadow. **States:** idle, pressed (ripple clipped to the radius), focus (ring following the radius), selected (2dp rim drawn over the content — layout never shifts), disabled. **Variants:** outlined (default), filled (quiet grouping; fields inside flip to white).
- **Do** make the whole card the tap target when it opens one thing.
- **Don’t** nest cards inside cards; use spacing or a divider.

### List tile

- **When to use:** rows in lists, settings and menus. **States:** idle, pressed, focus, selected (bold + check), disabled.
- **Do** add `showChevron` when the row opens a new page.
- **Do** keep the title to one idea and the subtitle to supporting detail.
- **Don’t** put more than one action in a row.

### Divider & section header

- **Do** use dividers between groups, not between every row.
- **Do** title groups with `ContrastSectionHeader`; it is announced as a heading. With an action ("See all") the whole header becomes one 48dp row that opens it.

### Badge

- **When to use:** unread counts or “something new” on an icon. **States:** count (capped at 99+), dot, hidden at 0.
- **Do** pass a `semanticLabel` that says what the number means.
- **Don’t** use badges for item status; use a tag.

### Tag

- **When to use:** static metadata and item status. **Anatomy:** a pill. **Variants:** neutral, outline, strong; optional status icon.
- **Do** use at most one `strong` tag per item.
- **Don’t** make tags tappable; use chips.

### Avatar

- **When to use:** people and organisations. **Anatomy:** photo, or initials on a muted circle.
- **Do** always pass the name; it becomes the accessible label and the initials.

### Notice (banner)

- **When to use:** persistent messages about a page or section. **States:** info, success, warning, error; dismissible; with action.
- **Do** place it above the content it refers to.
- **Do** keep one notice per region; combine messages.
- **Don’t** use a notice for transient confirmation; use a toast.

### Toast

- **When to use:** brief confirmation of an action the user just took. **Anatomy:** inverse surface, optional status icon, one line, optional single action; a pill at one line, a rounded rectangle when it wraps.
- **Do** offer “Undo” for reversible destructive actions instead of a confirmation dialog.
- **Don’t** put errors that need action, or anything people must read later, in a toast.

### Dialog

- **When to use:** a decision that blocks the task, especially destructive confirmation. **Anatomy:** 28dp corners, title in headline-small, supporting text, actions at the end: a tertiary pill to dismiss, then the confirm pill.
- **Do** repeat the verb in the confirm label: “Delete address”, never “OK”.
- **Do** make the confirm the primary pill — except for destructive actions: `ContrastDialog.destructive` uses the destructive pill (secondary style with a strong 2dp rim and a warning icon), never the filled primary, so the dangerous choice is never the most inviting one.
- **Do** keep dates and amounts together with no-break spaces (`ContrastFormat.date` does).
- **Don’t** stack dialogs or open one on page load.

### Bottom sheet

- **When to use:** short sub-tasks in context — sort, filter, share, pick an option, a short form. **Anatomy:** 28dp top corners, a pill drag handle, a header with the title on the start side and a close button on the end side, content that hugs its height up to 85% of the screen and scrolls inside beyond it, an optional sticky footer (hairline on top) with the primary pill. `canvas: true` draws the sheet in the grey canvas so white rows and cards read on it (fields flip to white).
- **Do** let people dismiss by swipe, scrim tap, close button, Escape and system back.
- **Do** keep the keyboard from covering fields (the sheet adds the keyboard inset).
- **Don’t** put multi-step flows in a sheet; use a page.

### Progress bar, spinner, skeleton

- **Do** use a determinate progress bar when the amount is known, a spinner for short unknown waits, and skeletons for first loads of known layouts.
- **Do** show nothing for waits under ~300ms.
- **Don’t** block the whole screen with a spinner when only a section is loading.

### Empty state

- **When to use:** nothing to show — first use, no results, error, offline. **Anatomy:** icon, title, message, one action.
- **Do** say what is going on and offer the next step (“Clear filters”, “Retry”).
- **Don’t** blame the user or show raw error codes.

### Tooltip

- **Do** use tooltips to name icon-only controls (built into icon buttons).
- **Don’t** hide essential information in a tooltip; touch users rarely see it.

### Menu

- **When to use:** secondary actions behind “More options”. **Anatomy:** a rounded-rectangle surface; items with optional icons whose press and focus highlight is a pill inset 4dp from the edge; destructive last after a divider.
- **Don’t** put the primary action in a menu.

### Tabs

- **When to use:** 2–6 peer views of the same content that scroll sideways. **Anatomy:** labels on the page with a solid pill behind the selected one — no underline, no track (a track would read as a segmented control and clips when tabs scroll). **States:** selected (white bold label on the black pill), unselected, focus.
- **Do** prefer the segmented control for 2–4 fixed options; use the tab bar only when the views are many or their labels long.
- **Don’t** use tabs for sequential steps.

### Top bar & headers

- **Forms:** *title* — back on the start edge (mirrors in RTL), the title on the start side in title-large emphasized (one line, ellipsis), up to two actions on the end edge; *home* (`ContrastTopBar.home`) — search on the start edge, the product mark or name centred, menu on the end edge.
- **Anatomy:** 64dp; back and actions are 40dp white discs (`ContrastIconButtonVariant.surface`) inside 48dp targets, placed so the disc edge sits on the 16dp content edge.
- **Frosted header:** on long scrolling pages use `ContrastSliverHeader` as the first sliver: solid at rest, it turns translucent (canvas at 90% over a blur, hairline underneath) once content scrolls under it; `revealTitle: true` fades the title in only then, for pages that open with their own large heading.
- **Do** show a back button whenever the page can go back.
- **Don’t** repeat the app name as every page’s title, or put more than two actions in the bar.

### Bottom navigation & navigation rail

- **When to use:** 3–5 top-level sections. Bottom navigation below 600dp, rail at 600dp and wider.
- **Island (default):** a 64dp white pill floating 16dp from the screen edges and above the bottom safe area, with the floating shadow (outline in dark). Selected = a solid black pill behind a white icon and a bold label. Use `Scaffold(extendBody: true)`: content scrolls under the island and the scaffold adds its height to the body's bottom padding, so the last item always clears it. Every destination is at least 48 × 48dp; labels scale up to 1.5× and stay on one line.
- **Docked (`style: ContrastNavStyle.docked`):** a 72dp full-width bar with a hairline on top. Use it when content must never run under navigation (full-bleed maps, editors with bottom toolbars) or for dense, tool-like apps.
- **Do** keep labels visible, one word each.
- **Do** preserve each section’s scroll position and sub-navigation when switching.
- **Don’t** use bottom navigation for actions, or show it together with a checkout `ContrastActionFooter`.

### Carousel & page dots

- **When to use:** a few (2–6) promotional or editorial slides at the top of a home or catalogue. **Anatomy:** full-width rounded media (16dp), page dots below — the current page an elongated black pill, others small grey dots.
- **Autoplay rules:** advances every 5s, loops forwards; any touch (swipe, press, dot tap) holds it still for 8s; it never moves under reduce motion or while its screen or tab is hidden. Each slide is announced as “Slide n of m”; the dots are one adjustable control for screen readers and 24 × 48dp tap targets for touch.
- **Do** make every slide make sense on its own and lead to something.
- **Don’t** put content people must read in full, or the only path to a feature, in a carousel.

### Pagination

- **Anatomy:** circular previous / next buttons around the readout in a muted pill.
- **Do** use pagination for tables and large result sets where position matters; use “Load more” for feeds on phones.
- **Do** announce the new page (“Page 3 of 12”).

### Step indicator

- **When to use:** linear flows of 3–6 steps. **Anatomy:** pill segments plus “Step 2 of 4 · Delivery”.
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

- **Stars** (`ContrastStars`) are solid: ink up to the score, grey after it; fractions round down (4.6 shows four). No outline stars — they read as “favourite”.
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

- **Bubbles** (`ContrastChatBubble`): mine on the inverse fill at the end, theirs on the surface at the start (with name and avatar in groups); the corner toward the speaker is tight and mirrors in RTL; group a run with `grouped` and show the time once. Delivery is an icon (clock, faded tick, solid tick) and a spoken word.
- **Typing** (`ContrastTypingIndicator`): three dots, still under reduce motion, announced live.
- **Composer** (`ContrastChatComposer`): optional attach, a filled field that grows to five lines, and a solid send button enabled only with text.

### Checkout & details

- **Action footer** (`ContrastActionFooter`): sticky at the bottom — the total (label over a large price, optional struck original) on the start side, the large primary pill on the end, an optional tertiary action; a hairline on top and the safe area below.
- **Price** (`ContrastPrice`): the amount, an optional unit and a struck-through original announced as “was …”; format amounts with `ContrastFormat.currency` first.
- **Facts:** `ContrastInfoRow` and `ContrastKeyValueCard` for label–value details; `ContrastTimeline` for order tracking and agendas (done = solid dot, upcoming = ring, spoken); `ContrastResultHeader` for the outcome at the top of a confirmation; `ContrastAvatarGroup` for participants.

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
- **Reduce motion:** **Do** wrap durations in `ContrastMotion.of(context, …)`; spinners and skeletons stop when reduce motion is on.
- **RTL:** **Do** use directional insets and alignments, let directional icons mirror, and test every screen in RTL.
- **Targets:** **Do** keep every target at 48 × 48dp or larger.
- **Time:** **Don’t** auto-dismiss anything people need to act on; toasts with actions stay 10 seconds.
- **Don’t** convey information by colour, shape or position alone.

### Motion

- Durations: fast 100ms (press, focus, ticks), normal 200ms (toggles, tabs, fades), slow 300ms (sheets, dialogs, pages), loop 1200ms (skeletons).
- Curves: standard for on-screen changes, enter (decelerate) for arriving, exit (accelerate) for leaving.
- **Do** use motion to show where something came from or went.
- **Do** respect reduce motion everywhere.
- **Don’t** animate for more than 300ms on interaction, or animate decoration.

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
  colors: ContrastColors.light.copyWith(canvas: const Color(0xFFFAFAFA)),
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
