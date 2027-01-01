# Changelog

All notable changes to Contrast. The project follows [semantic versioning](https://semver.org): patch for fixes, minor for new components, roles or options, major for removed or renamed APIs and changed token values.

## Plugin 2.2.1 — 2027-01-01

- `/contrast:setup`, the starter app and the install instructions use `v2.2.0`. The Flutter package itself is unchanged.

## 2.2.0 — 2027-01-01

### Edges you can see

Every control now has an edge of 3:1 or more against what is around it, as WCAG 1.4.11 (AA) asks: text, search and date fields, secondary buttons, icon discs, chips, segmented controls, choice cards, quick replies and the chat composer. They had a hairline of about 1.3:1, or only a fill on cards. Cards, dividers and tags keep the hairline. The same in Flutter and on the web.

- `borderStrong` is the edge of every control at rest; `borderSubtle` is for cards, dividers and tags.
- `ContrastSurfaceScope.fieldSide` is the same edge on the canvas and on a card. It used to be none on a card.
- Nothing to change in your code. If your app has screenshot tests, update them.

### Website

- **Fixed:** the web components can be added to a project from the live site (`npx shadcn@latest add https://contrast-design-system.vercel.app/r/contrast-all.json`). The entries pointed at `localhost`, the carousel pointed at itself, and new shadcn projects, which use Base UI, got broken menus, dialogs, tooltips and date fields.
- **Fixed:** a dialog or bottom sheet opened without a `trigger` returns the keyboard to what opened it. It used to jump to the top of the page.
- **Added:** the web components speak the page's language. `<ContrastScope dir="rtl" words={arabicWords}>` puts "Send", "Error", "loading" and about 70 other phrases in Arabic, most of them heard only by screen readers.
- **Added:** `--border-control` changes the edge of every control in one place.
- The web theme now also sets the page background, the text colour and the system font.

## 2.1.0 — 2027-01-01

### Contrast Studio

See the design system in your own brand, and generate it. Run `/contrast:studio` in Claude Code, or `dart run contrast:studio` in a Flutter project: a wizard opens in your browser, served from your own computer.

- **It reads your brand** from a logo, a website or the project itself: colours, fonts, the name.
- **It shows the system in that brand** as you choose, in light and dark, left to right and right to left.
- **It keeps everything readable.** Every colour pair is measured, and anything that has to change is said. The brand colour stays exact; the main button moves only as far as it must. Status, selection and focus stay black and white.
- **It writes the design system:** `Brand` themes, `BrandAccent`, `BrandLogo`, fonts, design tokens for Figma, a Flutter preview app and a test that fails if something becomes hard to read.
- **Claude does the project work:** a new or existing GitHub project, a test branch, checks and a draft pull request. Your main branch is not touched.
- The server listens on 127.0.0.1 only and asks for a key that changes every time.

### Motion

- **Moving between pages.** `ContrastOpenCard` grows a card into the page it opens; `ContrastStepSwitcher` slides between the steps of a flow, mirrored in RTL; `ContrastTabSwitcher` fades between top-level sections and keeps each one's scroll position. They use Contrast's durations and colours, and swap at once under reduce motion.
- **A spring without bounce.** `ContrastMotion.spring` moves the navigation pill, the selected segment and a carousel slide let go of. They carry on smoothly when redirected on the way. `ContrastSpringBuilder` does the same for a mark of your own.
- New dependency: [`animations`](https://pub.dev/packages/animations) 2.2, from the Flutter team. It stays on 2.x because 3.0 does not read `ContrastTheme`.
- The starter app's tabs use `ContrastTabSwitcher`.

## 2.0.0 — 2027-01-01

Contrast catches up with Safeer: the same shapes, sizes, type scale, selection rules, motion and component set, still in black, white and grey. Token values and a few APIs change, so this is a major version.

### The rules that changed

- **A choice is an outline.** Chips, segments, tabs, options, checkboxes and cards mark the chosen one with a 1.5dp ink outline (small controls add a pale fill), never a solid black shape. Solid ink is left to the one primary action, to where you are, and to what is measured. New roles `surfaceSelected` / `onSurfaceSelected` and `ContrastStroke.selected`.
- **Nothing moves on an idle screen.** The carousel has no autoplay and skeletons do not pulse.
- **Nothing changes on hover.** `ContrastOpacity.hover` is gone; focus and press stay.
- **One grey for the canvas and the neutral fill** (`#F5F5F5`). Fields, secondary buttons and tiles are white with a hairline on the canvas and take the neutral fill on a card, sheet or dialog. `ContrastSurfaceScope` decides; outside any scope it now assumes the canvas.

### Tokens

- Type: the Material 3 sizes (57/45/36, 32/28/24, 22/16/14, 16/14/12, 14/12/11), line heights 1.4–1.5, headings semibold, labels medium. `.emphasized` turns regular into semibold and anything heavier into bold.
- Motion: `fast` 150, `quick` 200 (new), `normal` 250, `slow` 350ms, the Material 3 curves, `toast`, `toastWithAction`, `tooltipWait`. Removed `carouselInterval`, `carouselResume`.
- Radius: toasts and tooltips 4, checkboxes 2, tables 12; new `pressed` (16) and `xs` (2).
- Size: small buttons 40, chips 32, list rows 56, island 72, docked bar 80, avatars 28/32/48/56/72/80, badges 16 and 6, page dots 12 and 32 × 6; new sizes for marks, thumbnails, icons (12, 18, 28, 44), the action bar and media. Spacing gains `lgPlus` (20) and `section` (40).
- Greys 50–300 move to `#F5F5F5`, `#EBEBEB`, `#E2E2E2`, `#D2D2D2`; the scrim is 32% in light. New `ContrastScrim` shades for photos.

### Components

- **Button:** the primary is 56dp by default, the rest 48dp; filled and outlined buttons round off to 16dp while pressed; loading keeps the width; `secondary` is a quiet fill with a hairline, the new `outlined` has the strong outline; `tertiary` is no longer underlined. Haptics on tap.
- **Icon button:** every variant is a 40dp disc in a 48dp target, and its focus ring hugs the disc; new `tonal`, `badge`, `onImage`, `compact`.
- **Text field:** the label sits inside and floats. New `textDirection`, `textCapitalization`, `autocorrect`. Search is white with a hairline.
- **Bottom navigation:** the island is a frosted ink pill that hugs its tabs; a white pill slides to the current one, which alone writes its label (the others keep their name for screen readers and long press). The docked bar is ink too.
- **Top bar:** the home form has the menu at the start and search at the end, with room for one more button (`beside`).
- **Quantity stepper:** two outlined discs, minus always on the left; with `min: 0` the last minus is a bin.
- **Action footer:** the total on one line over a full-width button. **Key–value card:** `onEdit`, `footer`. **Info row:** label over value, `onTap`, `card`. **Result header:** an 80dp mark, `reference`. **Empty state:** a card. **Stars:** half stars. **Price:** `from`. **Tag:** white with a hairline, `dot`. **Switch:** `icon`.
- **Sheets:** `ContrastBottomSheet.show` and `ContrastSheet` take a `title` or a `ContrastSheetHeader`.
- **Chat:** bubbles take `role`, `avatar` and `attachment`; the composer is one rounded body, with `docked` and `onStop`.
- **Toast:** 3s, 5s with an action, at most 600dp wide.
- **Fixed:** choosing a chip no longer shifts the row by 1dp; a table hugs its columns instead of leaving an empty strip beside them; a one-word place on a ticket no longer breaks inside the word; avatars in a group overlap less, so the initials stay readable.

### New components (24)

`ContrastFavoriteButton`, `ContrastActionBar`, `ContrastPromoCodeField`, `ContrastChecklistItem`, `ContrastAddOnCard`, `ContrastOptionTile`, `ContrastSelectCard`, `ContrastOptionChip`, `ContrastSuggestionChip`, `ContrastChipGroup`, `ContrastRangeSlider`, `ContrastIconBubble`, `ContrastAccordion`, `ContrastSummaryRow`, `ContrastFactsGrid`, `ContrastMeterRow`, `ContrastLevelMeter`, `ContrastInclusionList`, `ContrastCartLine`, `ContrastChatNote`, `ContrastQuickReplies`, `ContrastConversationTile`, `ContrastListPage`, `ContrastDetailPage`; and the parts `ContrastRadio`, `ContrastSheetHeader`, `ContrastFrosted`.

### A new logo

A half ring and the half disc that answers it replace the half-filled circle, with the name in lowercase beside them. It is one drawing everywhere: `docs/brand/`, the website, the gallery, the favicons, the app icons and the plugin icon, all written by `tool/generate_logo.py`. The guidelines say how to use it.

### Moving from 1.x

| 1.x | 2.0 |
|---|---|
| `ContrastCarousel(autoplay:, interval:, pauseAfterTouch:)` | Remove them; it stays still. |
| `ContrastInfoRow(emphasize: true)` | `ContrastSummaryRow(emphasized: true)`; use it for any label … value line. |
| `ContrastOpacity.hover`, `ContrastMotion.carouselInterval` / `carouselResume` | Removed. |
| `ContrastButtonVariant.secondary` for a strong outline | `ContrastButtonVariant.outlined`. |
| A primary button that should stay 48dp | `size: ContrastButtonSize.medium`. |
| Fields in a white container of your own | Wrap it in `ContrastSurfaceScope(filled: false)`. |
| `find.text('Search')` on the island in tests | Tabs other than the current one have no visible label; find them by semantics label. |
| `ContrastColors(...)` built from scratch | Add `surfaceSelected` and `onSurfaceSelected`. |

## 1.2.1 — 2026-12-24

- **Fixed:** the `ContrastSectionHeader` action ("See all") sits at the trailing edge of the row, in LTR and RTL. It was drawn from the middle of the row when the label was short.

## 1.2.0 — 2026-12-24

Contrast becomes a Claude Code workbench: install it as a plugin and Claude builds on-system UI, catches its own design-system mistakes as it writes, and generates complete screens with every state. No library API changes.

### Claude Code plugin

- **Install:** `/plugin marketplace add ayhambasheer-rgb/contrast` then `/plugin install contrast@contrast`. The repository is a marketplace (`.claude-plugin/marketplace.json`, name `contrast`) listing one plugin in `plugin/` (`plugin.json`, MIT, version 1.2.0); the Flutter package at the root is unchanged as a git dependency.
- **Skill, progressive disclosure:** `plugin/skills/contrast-design-system/SKILL.md` is a lean core (under 300 lines: rules, component picker, tokens, checker, checklist, workflow, and a "when to read which reference" table). Everything else moved to `references/`: `templates.md` (13 screens), `recipes.md` (13 patterns), `rtl-arabic.md`, `theming.md`, `anti-patterns.md` (now with the checker rule for each row and what only a reviewer can see), `troubleshooting.md`, and copies of `GUIDELINES.md`, `TOKENS.md` and `COMPONENTS.md`. The root `SKILL.md` is now a short pointer, so there is one source of truth.
- **Commands:** `/contrast:setup`, `/contrast:screen <type> <Name>` (home, list, detail, form, settings, checkout, sign-in, onboarding, search, profile, chat, empty — with loading/empty/error/offline states and a widget test), `/contrast:component <Name>`, `/contrast:audit [path]`, `/contrast:fix [path]`, `/contrast:states <screen>`, `/contrast:rtl [path]`.
- **Agent:** `contrast-ui-reviewer`, a read-only reviewer (Read, Grep, Glob) for hierarchy, one primary action, states, copy and tone, accessibility, RTL, 48dp targets, text scaling, destructive safety and navigation; findings with `file:line`, P0–P2 and a concrete fix.
- **Hook:** a `PostToolUse` hook on `Write|Edit|MultiEdit` runs the checker on each edited `.dart` file in a project that depends on Contrast (POSIX `sh`, cached kernel snapshot, ~0.1 s). Errors go back to Claude on stderr with exit 2; warnings as `additionalContext`. A no-op for tests, generated files, other projects or without `dart`. `CONTRAST_HOOK=off` disables it, `CONTRAST_HOOK=errors` limits it to errors.
- **Starter app:** `plugin/templates/starter_app` — island shell with Home, Orders (every state, injectable repository) and Account (confirmed sign-out), light/dark, English/Arabic, and a widget test across LTR/RTL × text scale 1/2 × light/dark.

### Guardrail checker

- `dart run contrast:check [paths]` (`bin/check.dart`, dependency-free Dart) with 19 rules: `material-icon`, `hue-color`, `raw-color`, `palette-in-ui`, `raw-radius`, `non-directional`, `hard-coded-direction`, `raw-font`, `raw-spacing`, `off-scale-spacing`, `raw-gesture`, `fixed-text-height`, `multiple-primary`, `material-icon-button`, `raw-duration`, `raw-curve`, `material-nav`, `material-segmented`, `material-widget`. Each finding has `file:line:column`, severity, message and the Contrast fix; `--json`, `--fatal-warnings`, `--no-warnings`, `--list-rules`; exit 1 on errors. Suppress with `// contrast-ignore: rule-id — reason` or `// contrast-ignore-file: …`.
- Contrast's own `lib/` and the gallery pass clean; the few suppressions (token definitions, components built on Material primitives, LTR codes) carry their reason in place. The gallery's icon tooltips now use `ContrastTooltip`, and the elevation demo boxes use a minimum height instead of a fixed one.

### Tests and CI

- `test/check_test.dart`: a bad and a good fixture for every rule, suppressions, masking of comments and strings, CLI exit codes and JSON, and `test/fixtures/bad_screen.dart`, which trips all 19 rules.
- `test/skill_recipes_test.dart` now guards every skill file (core, references, commands, agent), checks each snippet with the checker, keeps the core under 400 lines and the copied docs identical to `docs/`. `tool/sync_skill_snippets.py` syncs snippets and docs into the plugin.
- `.github/workflows/contrast-check.yml`: format, analyze, tests, checker (clean on the library and gallery, findings on the bad fixture), skill sync, gallery, starter app, a hook smoke test and `claude plugin validate`.

## 1.1.0 — 2026-12-24

### Shape: pills for controls

- New semantic radius tokens — `ContrastRadius.control` (= full), `field` (12), `card` (20), `container` (12), `dialog` (28), `toast` (28), `tooltip` (16), `media` (16), `menu` (8), with `…All` presets — new steps `xxl` (20) and `xxxl` (28), and `ContrastShape` (`pill`, `circle`, `field`, `card`, `container`, `toast`, `dialog`, `menu`, `small`).
- Every single-line control is a pill: all button variants and sizes (including loading), chips, the segmented control (white pill track with a hairline; the selected segment a solid inverse pill that slides), tabs (a filled pill indicator, no underline or divider), search, the quantity stepper (one pill), tags, badges, menu-item highlights (pills inset 4dp), navigation indicators, step segments, page dots and the pagination readout. Icon buttons stay circles.
- Containers keep finite radii: cards 20, fields and notices 12, menus and tables 8, dialogs, the date picker and sheet tops 28. Toasts (28) and tooltips (16) are pills at one line and rounded rectangles when they wrap.
- Focus rings follow the shape (pills, circles, rounded rectangles grown by the gap). `ContrastFocusHost` defaults to a pill.
- `ContrastSwitch` draws its own pill track and thumb so the "on" check is a Hugeicon.

### Icons: Hugeicons

- Depends on `hugeicons: ^4.5.0`. `ContrastIconData` (Hugeicons vector data), `ContrastIcons` with the same semantic names mapped to Hugeicons stroke-rounded glyphs plus new ones (`starFilled`, `send`, `attach`, `ticket`, `discount`, `route`, `link`, `textDirection`, `palette`, `grid`, `layout`, `book`), filled variants (`favoriteFilled`, `bookmarkFilled`, `starFilled`), and `directional` / `isDirectional`.
- `ContrastIcon`: token size (or `IconTheme`), colour from `IconTheme` or roles, one stroke weight scaled by size, RTL mirroring for directional icons, image semantics when labelled.
- Every component and the gallery use `ContrastIcon`; no Material `Icons` remain in `lib/` (enforced by a test). Status icons are four distinct silhouettes (error is now a diamond).
- **Breaking for icon call sites:** component `icon:` parameters take `ContrastIconData` instead of `IconData`; `favoriteFilled` / `bookmarkFilled` are `final`, not `const`.

### Navigation and headers

- `ContrastBottomNav` is a floating island by default (`ContrastNavStyle.island`): a 64dp surface pill inset from the edges and the safe area with the floating shadow; use `Scaffold(extendBody: true)`. The docked bar is `style: ContrastNavStyle.docked`. `islandExtent(context)` helper.
- `ContrastTopBar` follows Safeer: 64dp, title form (back on the start edge, mirrored in RTL; title start-aligned in title-large emphasized; ≤ 2 actions) and `ContrastTopBar.home` (search · centred mark · menu); 40dp surface icon buttons in 48dp targets on the 16dp edge. New `ContrastIconButtonVariant.surface`.
- `ContrastSliverHeader`: a pinned header that frosts (90% canvas + blur + hairline) and can reveal its title when content scrolls under it.
- `ContrastCarousel` and `ContrastPageDots`: looping, autoplaying rounded media that pauses 8s after a touch, never moves under reduce motion or when hidden, with pill page dots (one adjustable control for screen readers). Motion tokens `carouselInterval`, `carouselResume`; size tokens `topBar` (64), `navIsland`, `iconButton`, `carousel`, `pageDot`, `pageDotActive`.

### Inputs, cards, sheets and dialogs

- Fields are filled (muted fill, no stroke at rest), 56dp, 12dp corners, with a 2dp focus ring and a 1dp strong error stroke plus icon and words. The fill flips to white on filled surfaces via the new `ContrastSurfaceScope`. Search is the filled pill and keeps focus when cleared.
- Cards: white surface, hairline, 20dp, no shadow, ripple clipped to the radius, focus ring following it, selection rim drawn over the content (no layout shift), new `media` slot.
- Light canvas is now grey 50 so white cards and sheets separate without shadows.
- Sheets: 28dp tops, pill handle, title on the start side and close on the end, content hugging up to 85% and scrolling inside, sticky footer with a hairline, `canvas` variant, keyboard inset. New `ContrastSheetHandle`.
- Dialogs: 28dp, headline-small title, tertiary cancel; the destructive confirm is the destructive (secondary) pill with a warning icon, never the filled primary.
- `ContrastFormat` dates and times use no-break spaces (`nbsp`, `keepTogether`).

### New components

- Reviews: `ContrastStars`, `ContrastRating`, `ContrastRatingSummary`, `ContrastReviewCard`, `ContrastRatingInput`.
- Tickets: `ContrastTicket` (+ `ContrastTicketHeader`, `ContrastTicketRoute`, `ContrastTicketFacts`, `ContrastTicketLines`, `ContrastTicketCode`, `ContrastTicketMeta`, `ContrastTicketCodeStack`), `ContrastStubTicket`, `ContrastPass` (+ `.today`), `ContrastVoucher`, `ContrastCodeMark`, `ContrastTicketMetrics`.
- Messaging: `ContrastChatBubble`, `ContrastTypingIndicator`, `ContrastChatComposer`.
- Checkout and details: `ContrastPrice`, `ContrastActionFooter`, `ContrastInfoRow`, `ContrastKeyValueCard`, `ContrastAvatarGroup`, `ContrastResultHeader`, `ContrastTimeline`.
- `ContrastSectionHeader` with an action is now one 48dp row; a long action label wraps instead of overflowing at 200% text.
- `ContrastTabBar.preferredSize` counts the tab bar's 2dp indicator weight, so it fits `ContrastTopBar(bottom:)` without a 2dp overflow.

### Docs, gallery, tests

- GUIDELINES: shape section (pills vs rounded rectangles and why), iconography, navigation (island vs docked), headers, carousels and autoplay, overlays (sheet vs dialog vs toast, destructive), reviews, tickets, messaging, checkout. TOKENS regenerated with radius semantics and shapes; COMPONENTS and SKILL updated.
- SKILL.md expanded; recipes compile-checked by test. New sections: installing the skill in another project, a component picker for all 64 components with “not for” notes, a token cheat sheet, twelve screen templates (app shell, home, list, detail, form, settings, checkout, sign-in, onboarding, search results, profile, chat, empty first-run), recipes (states, segmented vs tabs, filters sheet with live count, pre-permission sheet, notifications, infinite list, pull-to-refresh with skeletons, dates, tables, reviews, tickets, destructive/undo, custom tappable), Arabic/RTL products, brand accents, anti-patterns and troubleshooting. Docs links are absolute GitHub URLs. `test/skill_recipes_test.dart` pumps every snippet in light/dark × LTR/RTL (Arabic locale) × text scale 1/2 and fails when SKILL.md drifts from it; `tool/sync_skill_snippets.py` copies the snippets over.
- Fixed SKILL.md recipes that were wrong: the list recipe used an explicit `ListView` padding under the island (which drops the automatic inset, so the last rows hid behind it); the app-shell recipe read the bottom inset with `MediaQuery.paddingOf` from the context that builds the `Scaffold` (always the outer padding, never the island's); `_open` was used as both a bool and a callback; several recipes were fragments with `...` placeholders that could not compile; the settings recipe mixed 16dp-padded list tiles into a padded card (32dp inset).
- Gallery uses the island, the new top bar and every new component; screenshots replaced.
- Tests for pill shapes, focus rings, icon mirroring and semantics, no Material icons, island insets at 2× text in LTR/RTL, top-bar back, sliver header, carousel autoplay and reduce motion, page dots, sheets, destructive dialog, rating input, review overflow, ticket geometry, card selection and field fill.

## 1.0.0 — 2026-12-24

First release.

### Tokens

- Monotone palette: black, white and a ten-step neutral grey ramp (`ContrastPalette`).
- 25 semantic colour roles (`ContrastColors`) with light (white canvas) and dark (black canvas) sets, a `pairs` list of promised foreground/background pairs and a WCAG `contrastRatio` helper.
- 15-role type scale (`ContrastTypography`) in the system font, configurable family and fallbacks, line heights ≥ 1.4; `ContrastWeight`, `ContrastLeading`, `.emphasized` and `.tabular` helpers.
- Spacing on a 4/8 grid with gap widgets, radius, stroke, size (48dp touch minimum, icon and avatar scales, breakpoints), elevation (flat by default, floating shadow/outline), motion (durations, curves, reduce-motion helper) and opacity tokens.

### Theme

- `ContrastTheme` `ThemeExtension` with `light` and `dark`, `context.colors`, `context.type`, `context.contrast`, `context.isRtl`.
- `ContrastTheme.material()` builds a complete Material 3 `ThemeData`: colour scheme, text theme and component themes for buttons, inputs, checkbox, radio, switch (check in the thumb), chips, segmented button, slider, date/time pickers, cards, list tiles, dividers, badges, data tables, snack bars, dialogs, bottom sheets, progress, tooltips, menus, app bar, tabs, navigation bar and rail, drawer and scrollbars.

### Foundations

- `ContrastFormat`: numbers, currency (bidi-isolated), compact counts, badge caps, percentages, locale dates and times, ISO dates, relative times, plurals and bidi isolation.
- `ContrastIcons`: Material Symbols Rounded named by meaning. `ContrastStatus`: info, success, warning, error with icon, spoken label and stroke weight.
- `ContrastTappable`, `ContrastFocusRing`, `ContrastFocusHost`: pressed, hover, focus ring (2dp inverse colour, 2dp gap), Enter/Space activation, disabled and button semantics.

### Components (36)

Button, IconButton, TextField, SearchField, Checkbox, RadioGroup, Switch, Chip (filter/choice/input), SegmentedControl, QuantityStepper, Slider, DateField and DatePicker, Card, ListTile, Divider, SectionHeader, Badge, Tag, Avatar, Table, Notice, Toast, Dialog (confirm, destructive), BottomSheet, ProgressBar, Spinner, Skeleton, EmptyState, Tooltip, TopBar, TabBar, BottomNav, NavigationRail, Menu, Pagination, StepIndicator.

### Quality

- Strict analysis options (strict casts, inference and raw types; public API docs required).
- Tests: theme builds, achromatic roles, custom colours and typography reaching Material and components, every contrast pair in light and dark, token rules, formatting, keyboard focus and activation, every component in LTR and RTL at text scale 1.0 and 2.0 and in dark theme, tap-target, labelled-target and text-contrast guidelines.

### Docs and tooling

- `docs/GUIDELINES.md`, `docs/TOKENS.md` (generated by `tool/generate_tokens_md.py`), `docs/COMPONENTS.md`, `SKILL.md`.
- Gallery app in `example/` (web) with foundations, components, patterns and guidelines, light/dark and LTR/RTL toggles.
