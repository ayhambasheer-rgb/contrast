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

- Light uses a white canvas and black ink; dark uses a black canvas, grey-900 surfaces and white ink.
- Both themes are generated from the same roles, so components never branch on brightness.
- **Do** test every screen in both themes.
- **Don’t** use shadows to separate surfaces in dark theme; floating surfaces use a `borderSubtle` outline there.

### Contrast ratios (WCAG 2.2 AA)

- Light: textPrimary/canvas 21:1; textSecondary/canvas 7.8:1; textSecondary/surfaceMuted 7.0:1; onAction/action 21:1; onActionDisabled/actionDisabled 6.2:1; borderStrong/canvas 4.7:1; borderStrong/surfaceMuted 4.2:1.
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

### Radius, stroke and elevation

- Radius: 4 (checkboxes, tags), 8 (buttons, fields, chips, menus), 12 (cards, notices, toasts), 16 (dialogs, sheet tops), full (pills, avatars, switches).
- Stroke: 1 for structure, 2 for selected, error, warning and focus, 3 for active tab underlines, 4 for the error bar.
- Elevation: flat everywhere; floating surfaces (menus, dialogs, sheets, toasts) cast one soft shadow in light and use an outline in dark.
- **Do** keep inner radius = outer radius − inset when nesting rounded shapes.
- **Don’t** add shadows to cards, buttons or bars.

### Touch targets and density

- **Do** give every interactive element a hit area of at least 48 × 48dp, even when it draws smaller (small buttons draw 36 and pad to 48).
- **Do** leave at least 8dp between adjacent targets.
- **Don’t** stack more than one small button per row on phones.

## Iconography & imagery

- Icons come from `ContrastIcons` (Material Symbols Rounded), named by meaning: `back`, `delete`, `error`.
- Icon sizes: 16 (inline, badges), 20 (inside buttons, chips, fields), 24 (default), 32 (feature), 48 (empty states).
- **Do** use outlined glyphs for idle and filled glyphs for selected (nav, favourites).
- **Do** give icon-only buttons a `semanticLabel`; it doubles as the tooltip.
- **Do** let directional icons (back, forward, chevrons) mirror in RTL; do not mirror clocks, checkmarks, media controls or logos.
- **Do** keep imagery in its own colour; the system around it stays monotone. Photography supplies the only colour on screen.
- **Do** give informative images alt text and mark decorative images as excluded from semantics.
- **Don’t** use an icon without a label for an action people use rarely.
- **Don’t** tint icons with a hue to signal meaning.

## Components

Every component lives in `package:contrast/contrast.dart`, reads tokens from the theme and documents its tokens in its API docs. Use them before writing a custom widget.

### Button

- **When to use:** an action that changes something or moves forward. **Anatomy:** optional icon, label (a verb), optional trailing icon. **States:** enabled, hover, focus (ring), pressed, disabled, loading.
- **Do** use one `primary` per view, `secondary` for alternatives, `tertiary` for low-emphasis inline actions, `destructive` for irreversible actions.
- **Do** write labels as verbs that say the outcome: “Save address”, “Delete order”.
- **Do** use `loading: true` while the action runs; keep the label so the button does not jump.
- **Do** use `size: large, expand: true` for the bottom-of-screen primary action on phones.
- **Don’t** use “OK”, “Yes” or “Submit” when a specific verb exists.
- **Don’t** disable a submit button to signal invalid input; let people press it and show what to fix.
- **Don’t** put a destructive and a primary button side by side outside a confirmation dialog.

### Icon button

- **When to use:** universally recognised actions (close, back, search, share, more, favourite). **States:** standard, filled, outlined; selected for toggles.
- **Do** always pass `semanticLabel`.
- **Don’t** use more than three icon buttons in a top bar; move the rest into a `ContrastMenu`.

### Text field

- **When to use:** free text, numbers, email, passwords. **Anatomy:** label above, field, helper or error below. **States:** idle, focus (2dp), error (2dp + icon + bold message), disabled, read-only.
- **Do** keep the label visible above the field at all times.
- **Do** mark the few optional fields “(optional)” rather than the many required ones.
- **Do** set `keyboardType`, `textInputAction` and `autofillHints`.
- **Do** write errors that say how to fix it: “Enter an email address like name@example.com.”
- **Don’t** use the hint as the label.
- **Don’t** validate on every keystroke before the first submit.

### Search field

- **When to use:** searching or filtering a list. **States:** empty, typing (clear button), focus, disabled.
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

- **When to use:** settings that take effect immediately. **States:** off, on (check in thumb), disabled.
- **Do** name the setting, not the action: “Notifications”, not “Turn on notifications”.
- **Don’t** require a Save button after a switch.

### Chip

- **When to use:** filters (`filter`), compact single choice (`choice`), entered values (`input`). **States:** unselected, selected (solid fill + check), disabled.
- **Do** keep chip labels to one or two words.
- **Don’t** use chips as primary actions or navigation.

### Segmented control

- **When to use:** switching a view or mode in place (Day / Week / Month). **States:** selected (solid fill, bold), unselected, disabled.
- **Do** keep 2–4 short segments.
- **Don’t** use it for page-level navigation; use tabs.

### Quantity stepper

- **When to use:** small integer quantities. **States:** idle, at minimum, at maximum, disabled.
- **Do** set `min` and `max`; the buttons disable at the bounds and screen readers can adjust the value.
- **Don’t** use it for values above ~20; use a numeric field.

### Slider

- **When to use:** approximate values in a range. **States:** idle, dragging, disabled, focus (arrow keys).
- **Do** show the formatted value next to the label.
- **Don’t** use a slider when the exact value matters.

### Card

- **When to use:** one item in a collection or a group of related facts. **States:** idle, pressed, focus, selected (2dp), disabled.
- **Do** make the whole card the tap target when it opens one thing.
- **Don’t** nest cards inside cards; use spacing or a divider.

### List tile

- **When to use:** rows in lists, settings and menus. **States:** idle, pressed, focus, selected (bold + check), disabled.
- **Do** add `showChevron` when the row opens a new page.
- **Do** keep the title to one idea and the subtitle to supporting detail.
- **Don’t** put more than one action in a row.

### Divider & section header

- **Do** use dividers between groups, not between every row.
- **Do** title groups with `ContrastSectionHeader`; it is announced as a heading.

### Badge

- **When to use:** unread counts or “something new” on an icon. **States:** count (capped at 99+), dot, hidden at 0.
- **Do** pass a `semanticLabel` that says what the number means.
- **Don’t** use badges for item status; use a tag.

### Tag

- **When to use:** static metadata and item status. **Variants:** neutral, outline, strong; optional status icon.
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

- **When to use:** brief confirmation of an action the user just took. **Anatomy:** inverse surface, optional status icon, one line, optional single action.
- **Do** offer “Undo” for reversible destructive actions instead of a confirmation dialog.
- **Don’t** put errors that need action, or anything people must read later, in a toast.

### Dialog

- **When to use:** a decision that blocks the task, especially destructive confirmation. **Anatomy:** optional icon, title, message, dismiss then confirm.
- **Do** repeat the verb in the confirm label: “Delete address”, never “OK”.
- **Do** use `ContrastDialog.destructive` for irreversible actions; it adds the warning icon and the destructive button.
- **Don’t** stack dialogs or open one on page load.

### Bottom sheet

- **When to use:** short sub-tasks in context — sort, filter, share, pick an option. **Anatomy:** handle, title, close, content, sticky actions.
- **Do** let people dismiss by swipe, scrim tap, close button and system back.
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

- **When to use:** secondary actions behind “More options”. **Anatomy:** items with optional icons; destructive last after a divider.
- **Don’t** put the primary action in a menu.

### Tabs

- **When to use:** 2–6 peer views of the same content. **States:** selected (bold + 3dp underline), unselected, focus.
- **Do** keep labels to one or two words.
- **Don’t** use tabs for sequential steps.

### Top bar

- **Do** show the page title start-aligned, a back button when the page can go back, and at most three actions.
- **Don’t** repeat the app name as every page’s title.

### Bottom navigation & navigation rail

- **When to use:** 3–5 top-level sections. Bottom bar below 600dp, rail at 600dp and wider.
- **Do** keep labels visible, one word each.
- **Do** preserve each section’s scroll position and sub-navigation when switching.
- **Don’t** use the bottom bar for actions or for more than five destinations.

### Pagination

- **Do** use pagination for tables and large result sets where position matters; use “Load more” for feeds on phones.
- **Do** announce the new page (“Page 3 of 12”).

### Step indicator

- **When to use:** linear flows of 3–6 steps. **Anatomy:** segments plus “Step 2 of 4 · Delivery”.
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
- **Sheet** — a short sub-task in context; the page stays visible.
- **Do** pick the lightest pattern that does the job.
- **Don’t** use a dialog to report success.

### Destructive actions

- **Do** prefer undo (toast with Undo) for reversible deletions.
- **Do** confirm irreversible actions with `ContrastDialog.destructive`, naming the object and the consequence.
- **Do** put destructive menu items last, after a divider, and destructive list rows at the bottom of settings.
- **Do** require typing the name for actions that destroy large amounts of data (delete workspace).
- **Don’t** make the destructive option the default focus in a dialog.

### Navigation & back

- **Do** keep top-level destinations in the bottom bar or rail; everything else is reached by drilling in.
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
