# Changelog

All notable changes to Contrast. The project follows [semantic versioning](https://semver.org): patch for fixes, minor for new components, roles or options, major for removed or renamed APIs and changed token values.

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
- `ContrastSectionHeader` with an action is now one 48dp row.

### Docs, gallery, tests

- GUIDELINES: shape section (pills vs rounded rectangles and why), iconography, navigation (island vs docked), headers, carousels and autoplay, overlays (sheet vs dialog vs toast, destructive), reviews, tickets, messaging, checkout. TOKENS regenerated with radius semantics and shapes; COMPONENTS and SKILL updated.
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
