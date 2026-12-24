---
name: contrast-design-system
description: Build and review Flutter mobile UI with the Contrast design system (package:contrast) — monotone black, white and neutral grey, Material 3, RTL- and Arabic-ready, WCAG AA, 64 components, Hugeicons, pill controls, rounded cards, a floating island bottom navigation and Safeer-style headers. Use when creating or reviewing Flutter screens, components, themes or tokens in an app that depends on `contrast`; when asked to apply "Contrast" or a monotone, neutral, product-agnostic design system to a Flutter app; when building sign-in, onboarding, home, list, detail, form, settings, search, profile, checkout, chat, reviews, tickets or notification screens with it; or when reviewing Flutter UI code for design-system, accessibility, RTL or text-scaling problems.
---

# Contrast design system

Contrast (`package:contrast`) is a Flutter design system: tokens, a Material 3 theme, foundations and 64 components. Everything is monotone — hierarchy by type weight and space, state by fill and stroke, status by icon and words, never by hue. Single-line controls are pills; containers are rounded rectangles. Icons are Hugeicons stroke-rounded via `ContrastIcons` + `ContrastIcon`. Phone shells use a floating island bottom navigation.

Every code block in this file compiles against Contrast 1.1.0 and is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart`. Copy them.

Reference docs (read the relevant part before building something new):

- [GUIDELINES.md](https://github.com/ayhambasheer-rgb/contrast/blob/main/docs/GUIDELINES.md) — the rule for every component and pattern (Do / Don’t).
- [TOKENS.md](https://github.com/ayhambasheer-rgb/contrast/blob/main/docs/TOKENS.md) — every token and value.
- [COMPONENTS.md](https://github.com/ayhambasheer-rgb/contrast/blob/main/docs/COMPONENTS.md) — inventory and API summary.
- [example/](https://github.com/ayhambasheer-rgb/contrast/tree/main/example) — runnable gallery of every component and pattern.
- Offline: once the package is a dependency, the same files and the API docs (`///` on every class) are in the pub cache — `find ~/.pub-cache/git -path '*contrast*' -name GUIDELINES.md`.

**Contents:** 1 Add the package · 2 Install this skill · 3 Wrap the app · 4 Rules · 5 Pick the right component · 6 Token cheat sheet · 7 Screen templates (app shell, home, list, detail, form, settings, checkout, sign-in, onboarding, search results, profile, chat, empty first-run) · 8 Recipes (states, segmented/tabs, filters sheet, permission prompt, notifications, infinite list, pull-to-refresh, dates, table, reviews, tickets, destructive/undo, custom tappable) · 9 Arabic / RTL · 10 Brand accent · 11 Anti-patterns · 12 Troubleshooting · 13 Review checklist · 14 Extending. Read §4–§6 always; then only the template or recipe you need.

## 1. Add the package

```yaml
# pubspec.yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: main          # pin a commit hash for reproducible builds
  flutter_localizations:
    sdk: flutter
```

The repository is private, so `flutter pub get` needs Git access to it (a signed-in `gh auth setup-git`, a credential helper or SSH with `url: git@github.com:ayhambasheer-rgb/contrast.git`). Requires Flutter ≥ 3.35 / Dart ≥ 3.8. For a local checkout use `contrast: { path: ../contrast }`. Then `flutter pub get`. Import everything with `import 'package:contrast/contrast.dart';` (it re-exports `HugeIcons` for one-off glyphs).

## 2. Install this skill in another project

- **One project:** copy this file to `.claude/skills/contrast-design-system/SKILL.md` in that project:

  ```sh
  mkdir -p .claude/skills/contrast-design-system
  # The repository is private: use the GitHub CLI (signed in) to fetch the file.
  gh api repos/ayhambasheer-rgb/contrast/contents/SKILL.md \
    -H 'Accept: application/vnd.github.raw' \
    > .claude/skills/contrast-design-system/SKILL.md
  ```

- **All your projects:** put it in `~/.claude/skills/contrast-design-system/SKILL.md` instead.
- **Docs alongside (optional, for offline use):** copy `docs/GUIDELINES.md`, `docs/TOKENS.md` and `docs/COMPONENTS.md` into `.claude/skills/contrast-design-system/references/` and change the three links above to `references/GUIDELINES.md` etc. Otherwise leave the links as they are — they are absolute GitHub URLs and work wherever the file is copied.
- Keep the skill’s version equal to the package `ref:` (re-download when you bump it).

## 3. Wrap the app

<!-- snippet: wrap-app -->
```dart
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ContrastTheme.material(ContrastTheme.light),
    darkTheme: ContrastTheme.material(ContrastTheme.dark),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: const AppShell(),
  );
}
```

Read the theme with `context.colors` (roles), `context.type` (type scale), `context.isRtl`. Change the product font with `ContrastTheme.light.copyWith(typography: ContrastTypography.withFamily('Inter'))` (same for dark). `ContrastTheme.material()` themes plain Material widgets too, but prefer Contrast components.

## 4. Rules you must follow

1. **Components first.** Find the component in §5 before writing a widget. Compose before you customise; never fork or restyle a component.
2. **Tokens only.** Spacing `ContrastSpace.*` and `gapXs…gapXxl`, radius `ContrastRadius.*` / `ContrastShape.*`, stroke `ContrastStroke.*`, size `ContrastSize.*`, motion `ContrastMotion.*`, opacity `ContrastOpacity.*`, colour `context.colors.*`, text `context.type.*`. No number, `Color(0x…)`, `Colors.*` or `TextStyle(fontSize:)` where a token exists. Never read `ContrastPalette` in UI code.
3. **Monotone.** Never add a hue — not red for errors, green for success or blue for links. Photography is the only colour on screen.
4. **Status is icon + words.** Use `ContrastStatus` with `ContrastNotice`, `ContrastToast.show(status:)`, `ContrastTag(status:)`, `ContrastResultHeader` and field `error:`. Write the status as a sentence that says how to fix it.
5. **Selected = fill or 2dp rim, plus a second cue.** Solid `selected` fill with `onSelected` content (segments, chips, nav), or a 2dp `borderSelected` rim (cards, choices); binary state also shows a check, bold label or thumb icon.
6. **Shapes:** controls are pills (`ContrastShape.pill`), icon buttons and avatars circles, containers rounded rectangles (`ContrastRadius.card` 20 / `field` 12 / `container` 12 / `menu` 8 / `dialog` 28). Never `BorderRadius.circular(n)`.
7. **48dp targets.** Every tappable thing has a ≥ 48×48 hit area and ≥ 8dp from its neighbour. Custom tappables use `ContrastTappable` (focus ring, Enter/Space, semantics) with `focusShape` matching the mark.
8. **Labelled.** Icon-only controls pass `semanticLabel`; meaningful images have alt text, decorative ones are excluded; headings use `Semantics(header: true)` (section headers do it for you); changing counts sit in `Semantics(liveRegion: true)`.
9. **Icons:** `ContrastIcons.x` in a component’s `icon:`, or `ContrastIcon(ContrastIcons.x, size: ContrastSize.iconSm)`. **Never** `Icon(Icons.x)`. Missing glyph: `ContrastIcon(HugeIcons.strokeRoundedX)`, promoted to `ContrastIcons` once used twice. `favoriteFilled`, `bookmarkFilled`, `starFilled` are `final`, not `const`.
10. **RTL-ready.** `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`, start/end — never left/right for content. `ContrastFormat.isolate` for codes, phones, emails and Latin names inside text. Test every screen in RTL.
11. **200% text.** No fixed heights around text; `Expanded`/`Flexible`/`Wrap` in rows; every page scrolls.
12. **Motion:** wrap every duration in `ContrastMotion.of(context, d)` (zero under reduce motion) and use `ContrastMotion.standard/enter/exit` curves.
13. **One primary action per view.** Secondary for alternatives, tertiary for inline/low emphasis, destructive (confirmed or undoable) for irreversible. Never disable a submit button to signal invalid input.
14. **Navigation:** top-level sections live in `ContrastBottomNav` — a floating island by default — in one shell `Scaffold(extendBody: true, bottomNavigationBar:)`; content must clear it (§7 App shell). `style: ContrastNavStyle.docked` only when nothing may scroll under it. Drilled-in pages use `ContrastTopBar(title:, onBack:)` with ≤ 2 `ContrastIconButtonVariant.surface` actions (more go in `ContrastMenu`); task pages that end in `ContrastActionFooter` hide the island.
15. **Data formatting:** numbers, prices, dates, plurals through `ContrastFormat`; prices and counts use `.tabular`.
16. **Every data view has four states:** loading (skeleton), empty (next step), error (Try again), offline.
17. **Check GUIDELINES.md** for the component or pattern before you build it.

## 5. Pick the right component

All 64, by need. “Not for” names the usual confusion.

**Actions**

| Need | Use | Not for |
|---|---|---|
| A labelled action | `ContrastButton` (`primary`/`secondary`/`tertiary`/`destructive`; `small`/`medium`/`large`; `expand`, `loading`, `icon`) | Navigation between sections (bottom nav), filters (chips) |
| A well-known icon-only action or toggle | `ContrastIconButton` (`standard`/`filled`/`outlined`/`surface`; `selected`, `selectedIcon`) | Rare actions people would not recognise — use a labelled button |

**Inputs**

| Need | Use | Not for |
|---|---|---|
| Free text, email, password, number | `ContrastTextField` | Searching a list (search field), picking from a few options (radios) |
| Searching / filtering a list | `ContrastSearchField` (pill) | Structured input with a label |
| A date where a calendar helps | `ContrastDateField`, or `ContrastDatePicker.show` from any control | Dates of birth — use a text field with a format hint |
| An approximate value in a range | `ContrastSlider` | Exact values — use a numeric field |
| A small integer quantity (≤ ~20) | `ContrastQuantityStepper` | Large numbers |
| Rating something 1–5 | `ContrastRatingInput` | Showing a rating (use `ContrastStars` / `ContrastRating`) |

**Selection**

| Need | Use | Not for |
|---|---|---|
| Independent on/off choices, consent | `ContrastCheckbox` | Settings that apply immediately (switch) |
| One of 2–6 visible options | `ContrastRadioGroup<T>` + `ContrastOption` | > 6 options (list page or menu) |
| A setting that applies now | `ContrastSwitch` | Choices that need a Save button |
| Filters, compact single choice, entered values | `ContrastChip` (`filter`/`choice`/`input`) | Primary actions or navigation |
| Switching a view or mode in place (2–4 short options) — the default “tabs” | `ContrastSegmentedControl<T>` | Page-level navigation (bottom nav); many or long views (tab bar) |

**Containers**

| Need | Use | Not for |
|---|---|---|
| One item in a collection, a group of facts, a tappable tile with media | `ContrastCard` (`outlined`/`filled`, `selected`, `media`, `onTap`) | Rows of a homogeneous list (list tile); nesting inside another card |
| A row in a list, settings or menu | `ContrastListTile` (`showChevron` opens a page, `destructive`, `selected`) | Rich content with media (card); more than one action per row |
| Separating groups; an “or” | `ContrastDivider` (`indent`, `label`) | Between every row |
| Titling a group, optionally with “See all” | `ContrastSectionHeader` | Page titles (top bar) |

**Labels & status**

| Need | Use | Not for |
|---|---|---|
| An unread count or “new” dot on an icon/avatar | `ContrastBadge` | Item status — use a tag |
| Static metadata or item status | `ContrastTag` (`neutral`/`outline`/`strong`, `status`) | Anything tappable — use a chip |
| A person or organisation | `ContrastAvatar` | Decorative images |
| Several participants | `ContrastAvatarGroup` | A list of people (list tiles with avatars) |

**Feedback & overlays**

| Need | Use | Not for |
|---|---|---|
| Persistent message about a page or section | `ContrastNotice` (banner) | Transient confirmation (toast) |
| Brief confirmation of what the user just did, optional Undo | `ContrastToast.show` | Errors that need action; anything to read later |
| A decision that blocks the task (one question, two answers) | `ContrastDialog`, `ContrastDialog.confirm`, `ContrastDialog.destructive` | Reporting success; anything that scrolls or has > 2 actions (sheet) |
| A short sub-task in context (filter, sort, pick, short form, pre-permission) | `ContrastBottomSheet.show` (`ContrastSheet` to embed) | Multi-step flows (page) |
| The outcome at the top of a confirmation page | `ContrastResultHeader` | In-page errors (notice) |
| Measurable or long progress | `ContrastProgressBar` | Steps in a flow (step indicator) |
| A short unknown wait in a control or section | `ContrastSpinner` | First load of a known layout (skeleton); blocking the whole screen |
| First load of a known layout | `ContrastSkeleton` (`.circle`) | Waits under ~300ms (show nothing) |
| Empty, no results, error, offline | `ContrastEmptyState` (`kind:`) | A blank screen or “Something went wrong” |
| Naming an icon-only control | `ContrastTooltip` (built into icon buttons) | Essential information |

**Navigation**

| Need | Use | Not for |
|---|---|---|
| The header of a page | `ContrastTopBar` (title form) / `ContrastTopBar.home` | In-content headings |
| A pinned header that frosts on scroll | `ContrastSliverHeader` (`revealTitle`) | Short pages |
| Many or long-labelled peer views that swipe | `ContrastTabBar` (in `ContrastTopBar(bottom:)`) | 2–4 short options (segmented control); sequential steps |
| 3–5 top-level sections on phones | `ContrastBottomNav` (island default, `docked`) | Actions; showing with a checkout footer |
| The same sections at ≥ 600dp | `ContrastNavigationRail` | Phones |
| Secondary actions behind “More” | `ContrastMenu` + `ContrastMenuItem` | The primary action |
| Paged tables and large result sets | `ContrastPagination` | Phone feeds (load more / infinite list) |
| A linear flow of 3–6 steps | `ContrastStepIndicator` (0-based `current`) | Loading progress |

**Data & content**

| Need | Use | Not for |
|---|---|---|
| Comparing records across attributes | `ContrastTable` (`ContrastColumn`, `ContrastDataRow`, sort) | Simple lists on phones (list tiles) |
| One label–value fact | `ContrastInfoRow` | Long text |
| A card of label–value facts | `ContrastKeyValueCard` | Editable values (fields) |
| A price, optional struck original | `ContrastPrice` (pass `ContrastFormat.currency`) | Totals in a footer (action footer has its own) |
| Order tracking, agendas, history | `ContrastTimeline` | Steps the user completes (step indicator) |
| 2–6 promotional slides at the top of a home | `ContrastCarousel` (autoplay, dots included) | Content people must read in full; the only path to a feature |
| Position in your own pager | `ContrastPageDots` | Carousels (built in) |

**Commerce, reviews, tickets, messaging**

| Need | Use | Not for |
|---|---|---|
| Sticky total + pay/continue at the bottom | `ContrastActionFooter` | Pages with the island |
| Read-only stars | `ContrastStars` | Input (rating input) |
| Star + average + count beside a title or price | `ContrastRating` | An average without its count |
| Average, stars, count, per-star bars | `ContrastRatingSummary` | Single reviews |
| One review with “More” | `ContrastReviewCard` | Testimonials without a rating |
| A receipt / confirmation people keep or show | `ContrastTicket` + `ContrastTicketHeader`, `ContrastTicketRoute`, `ContrastTicketFacts`, `ContrastTicketLines`, `ContrastTicketCode` | Browsing items (cards) |
| A wide pass with a side stub | `ContrastStubTicket`; ready-made `ContrastPass` / `ContrastPass.today` | — |
| A discount code to copy | `ContrastVoucher` | Prices (price) |
| A QR-style placeholder | `ContrastCodeMark` | Production codes — render a real QR/barcode |
| One chat message | `ContrastChatBubble` (`mine`, `status`, `grouped`) | Comments under content (list tiles) |
| “Someone is typing” | `ContrastTypingIndicator` | Loading |
| The message input | `ContrastChatComposer` | Forms (text field) |

**Primitives (not counted in the 64)**

| Need | Use |
|---|---|
| Any icon | `ContrastIcon` + `ContrastIcons` (`HugeIcons` for one-offs) |
| Status icon, spoken word, stroke | `ContrastStatus.info/success/warning/error` |
| A custom tappable mark | `ContrastTappable` (`focusShape`, `selected`, `semanticLabel`) |
| A focus ring on something you draw | `ContrastFocusRing` / `ContrastFocusHost` |
| Fields on a filled surface flip to white | `ContrastSurfaceScope` (filled cards and canvas sheets set it) |
| Formatting numbers, money, dates, plurals, bidi | `ContrastFormat` |
| Sub-parts | `ContrastFieldError`, `ContrastSheet`, `ContrastSheetHandle`, `ContrastTicketMeta`, `ContrastTicketCodeStack` |

Quick disambiguation: **segmented** (2–4 in-place views) vs **tabs** (many/long, swipeable) vs **chips** (filters that combine). **Toast** (done, transient) vs **notice** (persistent, about the page) vs **dialog** (decide now) vs **sheet** (small task in context). **Card** (an item, may hold media and several lines) vs **list tile** (a row in a homogeneous list). **Badge** (count/dot on an icon) vs **tag** (status/metadata on an item).

## 6. Token cheat sheet

Values are from `lib/src/tokens`; full list in [TOKENS.md](https://github.com/ayhambasheer-rgb/contrast/blob/main/docs/TOKENS.md).

**Space** (`ContrastSpace`, 4/8 grid): `xxs` 2 (optical nudge only) · `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `xl` 24 · `xxl` 32 · `xxxl` 48 · `huge` 64. Gaps: `gapXs` 4, `gapSm` 8, `gapMd` 12, `gapLg` 16, `gapXl` 24, `gapXxl` 32. `pageInsets` = 16 start/end.
Rhythm: page margin 16 · card padding 16 · related items 8 · inside compact containers 12 · between groups 24 · between sections 32 · dialog/sheet padding 24.

**Radius** (`ContrastRadius`, `…All` for `BorderRadius`): `control` = full (pill) · `field` 12 · `container` 12 (notices) · `menu` 8 (menus, tables) · `card` 20 · `media` 16 · `tooltip` 16 · `dialog` 28 · `toast` 28 · `sheet` (28 top corners). Shapes (`ContrastShape`): `pill`, `circle`, `field`, `card`, `container`, `toast`, `dialog`, `menu`, `small`.

**Size** (`ContrastSize`): `minTouch` 48 · `controlSm` 36 (draws 36, hit 48) · `controlMd` 48 (buttons, rows) · `controlLg` 56 (large buttons, fields, search) · `iconButton` 40 · `topBar` 64 · `navIsland` 64 · `bottomNav` 72 (docked) · `carousel` 208 · `maxContentWidth` 640 · `maxDialogWidth` 560 · `railBreakpoint` 600.
Icons: `iconXs` 16 (inline, tags) · `iconSm` 20 (in buttons, chips, fields) · `iconMd` 24 (default, nav) · `iconLg` 32 (feature, notices) · `iconXl` 48 (empty states, onboarding). Avatars: `avatarXs` 24 · `avatarSm` 32 · `avatarMd` 40 · `avatarLg` 56.

**Stroke** (`ContrastStroke`): `hairline` 1 (dividers, card outlines) · `strong` 2 (selected, focused/error, warning) · `focus` 2 + `focusGap` 2 · `bar` 4 (error notice bar).

**Type** (`context.type`; size/weight; line height 1.4, body 1.5):

| Style | Size/weight | Use for |
|---|---|---|
| `displayLarge/Medium/Small` | 48/40/34 · 700 | Hero numbers; onboarding and empty-state statements (`displaySmall`) |
| `headlineLarge/Medium/Small` | 30/26/22 · 700 | Page titles in content (`headlineMedium`), section and dialog titles (`headlineSmall`) |
| `titleLarge/Medium/Small` | 20/17/15 · 600 | Top bar and card titles / list and sheet titles / group headers |
| `bodyLarge` | 16 · 400 | Reading text, field values |
| `bodyMedium` | 14 · 400 | Supporting text, subtitles |
| `bodySmall` | 13 · 400 | Captions, helper and error text, metadata |
| `labelLarge/Medium/Small` | 15/13/12 · 600 | Buttons / chips, tags, counts / badges, overlines, table headers |

Helpers: `.emphasized` (one weight up, instead of colour), `.tabular` (prices, counts, timers). Weights `ContrastWeight.regular/medium/semibold/bold`.

**Colour roles** (`context.colors`; light / dark generated from the same roles):

| Role | Meaning |
|---|---|
| `canvas` | Page background (grey 50 / black) |
| `surface` | Cards, sheets, dialogs, bars, the island (white / grey 900) |
| `surfaceMuted` | Filled fields, unselected chips, tracks |
| `surfaceSunken` · `surfaceHover` | Recessed areas · hover/pressed fills |
| `textPrimary` · `textSecondary` · `textDisabled` | Headings and body · supporting text (AA everywhere) · disabled only |
| `borderSubtle` · `borderStrong` · `borderSelected` · `borderDisabled` | Decorative dividers (not for controls) · control outlines (3:1) · the 2dp “this one” rim · disabled outlines |
| `action` / `onAction` · `actionDisabled` / `onActionDisabled` | Primary fill and its content · disabled fill and content |
| `selected` / `onSelected` | Selected segment, chip, nav item and its content |
| `surfaceInverse` / `onSurfaceInverse` | Toasts, tooltips |
| `status` | Status icons and strokes (always with words) |
| `focus` · `scrim` · `skeleton` · `shadow` | Focus ring · overlay dim · loading placeholder · floating shadow (none in dark) |

**Motion** (`ContrastMotion`, always via `ContrastMotion.of(context, d)`): `fast` 100ms (press, focus, ticks) · `normal` 200ms (toggles, tabs, fades) · `slow` 300ms (sheets, dialogs, pages) · `loop` 1200ms (shimmer) · `carouselInterval` 5s · `carouselResume` 8s. Curves `standard`, `enter`, `exit`. `ContrastMotion.reduced(context)` tells you reduce motion is on.

**Opacity** (`ContrastOpacity`): hover 0.06 · focus 0.10 · pressed 0.12 · dragged 0.16 · disabled 0.38.

## 7. Screen templates

Each template is a complete screen. Spacing: 16 page margin, 24 between groups, 32 between sections, 8–12 inside groups.

### App shell (island navigation)

Top-level tabs share one `Scaffold(extendBody: true)` with the island. Tab pages are their own `Scaffold` without `bottomNavigationBar`; the shell’s island height reaches them as bottom `MediaQuery` padding, which `SliverSafeArea(top: false)` (or a `ListView` with no `padding`) turns into scrollable space, so content scrolls under the island and the last item clears it.

<!-- snippet: app-shell -->
```dart
const appDestinations = [
  ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
  ContrastDestination(icon: ContrastIcons.ticket, label: 'Orders'),
  ContrastDestination(icon: ContrastIcons.bookmark, label: 'Saved'),
  ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true, // content scrolls under the floating island
    body: IndexedStack(
      index: _tab, // keeps each tab's scroll position
      children: const [HomeScreen(), OrdersScreen(), SavedFirstRunScreen(), ProfileScreen()],
    ),
    bottomNavigationBar: ContrastBottomNav(
      destinations: appDestinations,
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
    ),
  );
}
```

### Home / feed

Frosted sliver header · large heading · carousel · 32 · section header with “See all” · cards 12 apart.

<!-- snippet: home -->
```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        ContrastSliverHeader(
          title: 'Explore',
          revealTitle: true, // the page opens with its own large heading
          actions: [
            ContrastIconButton(
              icon: ContrastIcons.search,
              semanticLabel: 'Search',
              variant: ContrastIconButtonVariant.surface,
              onPressed: () {},
            ),
          ],
        ),
        SliverSafeArea(
          top: false, // bottom inset = the island, so the last card clears it
          sliver: SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ContrastSpace.lg,
              ContrastSpace.sm,
              ContrastSpace.lg,
              ContrastSpace.xxl,
            ),
            sliver: SliverList.list(
              children: [
                Semantics(header: true, child: Text('Explore', style: context.type.headlineMedium)),
                ContrastSpace.gapLg,
                ContrastCarousel(
                  count: 3,
                  itemBuilder: (context, i) => ColoredBox(
                    color: context.colors.surfaceMuted, // your image here
                    child: Center(child: Text('Slide ${i + 1}')),
                  ),
                ),
                ContrastSpace.gapXxl,
                ContrastSectionHeader(
                  title: 'Popular now',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
                ContrastSpace.gapSm,
                for (final title in const ['Desk lamp', 'Oak shelf']) ...[
                  ContrastCard(
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.type.titleMedium),
                        ContrastSpace.gapXs,
                        const ContrastRating(value: 4.6, count: 128),
                        ContrastSpace.gapSm,
                        ContrastPrice(amount: ContrastFormat.currency(49, 'USD')),
                      ],
                    ),
                  ),
                  ContrastSpace.gapMd,
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
```

### List (search, filter, count, states)

Search pill · 12 · filter chips · 12 · count in words (live region) · 8 · skeletons / no-results state / rows in one card.

<!-- snippet: list -->
```dart
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.loading = false});

  final bool loading;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  bool _openOnly = false;
  final _orders = [
    (title: 'Desk lamp', total: 120.0, date: DateTime(2027, 1, 5), open: true),
    (title: 'Oak shelf', total: 89.5, date: DateTime(2026, 12, 2), open: false),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.toLowerCase();
    final results = [
      for (final o in _orders)
        if (o.title.toLowerCase().contains(q) && (!_openOnly || o.open)) o,
    ];
    return Scaffold(
      appBar: const ContrastTopBar(title: 'Orders'),
      body: CustomScrollView(
        slivers: [
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.all(ContrastSpace.lg),
              sliver: SliverList.list(
                children: [
                  ContrastSearchField(
                    hint: 'Search orders',
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                  ),
                  ContrastSpace.gapMd,
                  Wrap(
                    spacing: ContrastSpace.sm,
                    runSpacing: ContrastSpace.sm,
                    children: [
                      ContrastChip(
                        label: 'Open',
                        selected: _openOnly,
                        onSelected: (v) => setState(() => _openOnly = v),
                      ),
                    ],
                  ),
                  ContrastSpace.gapMd,
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      ContrastFormat.plural(results.length, 'order'),
                      style: context.type.labelMedium,
                    ),
                  ),
                  ContrastSpace.gapSm,
                  if (widget.loading)
                    for (var i = 0; i < 4; i++) ...[
                      const ContrastSkeleton(height: ContrastSize.controlLg),
                      ContrastSpace.gapSm,
                    ]
                  else if (results.isEmpty)
                    ContrastEmptyState(
                      kind: ContrastEmptyKind.noResults,
                      title: 'No orders found',
                      message: 'Try another word or clear the filters.',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _openOnly = false;
                      }),
                    )
                  else
                    ContrastCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final o in results)
                            ContrastListTile(
                              title: o.title,
                              subtitle: ContrastFormat.date(context, o.date),
                              trailing: Text(
                                ContrastFormat.currency(o.total, 'USD'),
                                style: context.type.bodyMedium.tabular,
                              ),
                              onTap: () {},
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

### Detail

Back + ≤ 2 surface actions (rest in the menu) · status tag · title · price · 24 · facts card · 32 · timeline · one primary action pinned at the bottom.

<!-- snippet: detail -->
```dart
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Order #1042',
      onBack: () => Navigator.maybePop(context),
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.share,
          semanticLabel: 'Share',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
        ContrastMenu(
          variant: ContrastIconButtonVariant.surface,
          items: [
            ContrastMenuItem(label: 'Edit order', icon: ContrastIcons.edit, onSelected: () {}),
            ContrastMenuItem(
              label: 'Cancel order',
              destructive: true, // destructive items go last
              onSelected: () {},
            ),
          ],
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: ContrastTag(label: 'Shipped', status: ContrastStatus.success),
        ),
        ContrastSpace.gapMd,
        Text('Desk lamp', style: context.type.headlineSmall),
        ContrastSpace.gapXs,
        ContrastPrice(amount: ContrastFormat.currency(120, 'USD'), large: true),
        ContrastSpace.gapXl,
        const ContrastKeyValueCard(
          title: 'Delivery',
          rows: [('Carrier', 'Parcel Co.'), ('Arrives', 'Tuesday')],
        ),
        ContrastSpace.gapXxl,
        const ContrastSectionHeader(title: 'Tracking'),
        ContrastSpace.gapSm,
        const ContrastTimeline(
          items: [
            ContrastTimelineItem(title: 'Ordered', time: 'Jan 3', done: true),
            ContrastTimelineItem(title: 'Shipped', time: 'Jan 4', done: true),
            ContrastTimelineItem(title: 'Delivered', detail: 'Expected Tue'),
          ],
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        child: ContrastButton(
          label: 'Track parcel',
          expand: true,
          size: ContrastButtonSize.large,
          onPressed: () {},
        ),
      ),
    ),
  );
}
```

### Form

One column · error summary notice at the top after submit · label above every field · 16 between fields · optional fields marked · primary at the end, never disabled.

<!-- snippet: form -->
```dart
class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _name = TextEditingController();
  final _street = TextEditingController();
  bool _submitted = false; // validate on submit first, then live
  bool _isDefault = true;

  String? _required(TextEditingController c, String what) =>
      _submitted && c.text.trim().isEmpty ? 'Enter $what.' : null;

  @override
  void dispose() {
    _name.dispose();
    _street.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nameError = _required(_name, 'your full name');
    final streetError = _required(_street, 'a street and house number');
    final errors = [nameError, streetError].nonNulls.length;
    return Scaffold(
      appBar: ContrastTopBar(title: 'New address', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          if (errors > 0) ...[
            ContrastNotice(
              status: ContrastStatus.error,
              title: 'Fix ${ContrastFormat.plural(errors, 'error')} to continue',
              message: 'Each field below says what to change.',
            ),
            ContrastSpace.gapXl,
          ],
          ContrastTextField(
            label: 'Full name',
            controller: _name,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            error: nameError,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapLg,
          ContrastTextField(
            label: 'Street and number',
            controller: _street,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.streetAddressLine1],
            error: streetError,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapLg,
          const ContrastTextField(
            label: 'Postcode',
            optional: true, // mark the few optional fields, not required ones
            keyboardType: TextInputType.number,
            autofillHints: [AutofillHints.postalCode],
          ),
          ContrastSpace.gapLg,
          ContrastCheckbox(
            label: 'Use as my default address',
            value: _isDefault,
            onChanged: (v) => setState(() => _isDefault = v ?? false),
          ),
          ContrastSpace.gapXl,
          ContrastButton(
            label: 'Save address',
            expand: true,
            size: ContrastButtonSize.large,
            onPressed: () => setState(() => _submitted = true), // never disabled
          ),
        ],
      ),
    );
  }
}
```

### Settings

Section headers · switches in one card, navigation rows with current value and chevron in another · sign out and delete account last, delete confirmed.

<!-- snippet: settings -->
```dart
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push = true;
  bool _email = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(title: 'Settings', onBack: () => Navigator.maybePop(context)),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        const ContrastSectionHeader(title: 'Notifications'),
        ContrastSpace.gapSm,
        ContrastCard(
          // Switch rows have no side padding; list tiles bring their own 16.
          padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
          child: Column(
            children: [
              ContrastSwitch(
                label: 'Order updates',
                value: _push,
                onChanged: (v) => setState(() => _push = v),
              ),
              ContrastSwitch(
                label: 'Newsletter',
                description: 'Once a month',
                value: _email,
                onChanged: (v) => setState(() => _email = v),
              ),
            ],
          ),
        ),
        ContrastSpace.gapXxl,
        const ContrastSectionHeader(title: 'General'),
        ContrastSpace.gapSm,
        ContrastCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ContrastListTile(
                title: 'Language',
                subtitle: 'English', // show the current value
                leadingIcon: ContrastIcons.language,
                showChevron: true,
                onTap: () {},
              ),
              const ContrastDivider(indent: ContrastSpace.lg),
              ContrastListTile(
                title: 'Privacy',
                leadingIcon: ContrastIcons.lock,
                showChevron: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        ContrastSpace.gapXxl,
        ContrastCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ContrastListTile(title: 'Sign out', leadingIcon: ContrastIcons.logout, onTap: () {}),
              const ContrastDivider(indent: ContrastSpace.lg),
              ContrastListTile(
                title: 'Delete account',
                destructive: true, // last, and confirmed
                onTap: () => ContrastDialog.destructive(
                  context,
                  title: 'Delete your account?',
                  message:
                      'Your orders and saved items will be removed. '
                      'This cannot be undone.',
                  confirmLabel: 'Delete account',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
```

### Checkout

Step indicator · choices · itemised summary · lock + plain words · sticky `ContrastActionFooter` (no island). On the final step the action names the amount (“Pay USD 129.00”).

<!-- snippet: checkout -->
```dart
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _delivery = 'standard';

  @override
  Widget build(BuildContext context) {
    final shipping = _delivery == 'express' ? 9.0 : 0.0;
    final total = 120 + shipping;
    return Scaffold(
      appBar: ContrastTopBar(title: 'Checkout', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          const ContrastStepIndicator(
            steps: ['Basket', 'Delivery', 'Payment'],
            current: 1, // 0-based
          ),
          ContrastSpace.gapXl,
          ContrastRadioGroup<String>(
            label: 'Delivery',
            value: _delivery,
            onChanged: (v) => setState(() => _delivery = v ?? _delivery),
            options: const [
              ContrastOption(value: 'standard', label: 'Standard', description: '3–5 days · Free'),
              ContrastOption(
                value: 'express',
                label: 'Express',
                description: 'Tomorrow · USD 9.00',
              ),
            ],
          ),
          ContrastSpace.gapXl,
          ContrastKeyValueCard(
            title: 'Summary',
            rows: [
              ('Subtotal', ContrastFormat.currency(120, 'USD')),
              ('Delivery', shipping == 0 ? 'Free' : ContrastFormat.currency(9, 'USD')),
            ],
          ),
          ContrastSpace.gapLg,
          Row(
            children: [
              const ContrastIcon(ContrastIcons.lock, size: ContrastSize.iconSm),
              ContrastSpace.gapSm,
              Expanded(
                child: Text(
                  'Payment is encrypted.',
                  style: context.type.bodySmall.copyWith(color: context.colors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: ContrastActionFooter(
        totalLabel: 'Total',
        total: ContrastFormat.currency(total, 'USD'),
        actionLabel: 'Continue',
        onAction: () {},
      ),
    );
  }
}
```

### Sign-in (with errors)

Heading · error notice (field count, or the server’s sentence) · email · password with show/hide · “Forgot password?” tertiary · large primary · “or” divider · secondary “Create account”. Validates on submit, then live; keeps what was typed.

<!-- snippet: sign-in -->
```dart
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.signIn});

  /// Resolves with an error sentence from the server, or null on success.
  final Future<String?> Function(String email, String password) signIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _serverError;

  String? get _emailError {
    if (!_submitted) return null;
    if (_email.text.trim().isEmpty) return 'Enter your email address.';
    if (!_email.text.contains('@')) {
      return 'Enter an email address like name@example.com.';
    }
    return null;
  }

  String? get _passwordError =>
      _submitted && _password.text.isEmpty ? 'Enter your password.' : null;

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _serverError = null;
    });
    if (_emailError != null || _passwordError != null) return;
    setState(() => _busy = true);
    final error = await widget.signIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _serverError = error; // keep what they typed
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldErrors = [_emailError, _passwordError].nonNulls.length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(ContrastSpace.lg),
          children: [
            ContrastSpace.gapXxl,
            Semantics(header: true, child: Text('Sign in', style: context.type.headlineMedium)),
            ContrastSpace.gapSm,
            Text(
              'Welcome back.',
              style: context.type.bodyLarge.copyWith(color: context.colors.textSecondary),
            ),
            ContrastSpace.gapXl,
            if (fieldErrors > 0 || _serverError != null) ...[
              ContrastNotice(
                status: ContrastStatus.error,
                title: _serverError == null
                    ? 'Fix ${ContrastFormat.plural(fieldErrors, 'error')} '
                          'to continue'
                    : 'We could not sign you in',
                message: _serverError ?? 'Each field below says what to fix.',
              ),
              ContrastSpace.gapXl,
            ],
            ContrastTextField(
              label: 'Email',
              controller: _email,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              error: _emailError,
              onChanged: (_) => setState(() {}),
            ),
            ContrastSpace.gapLg,
            ContrastTextField(
              label: 'Password',
              controller: _password,
              obscure: !_showPassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              error: _passwordError,
              suffix: ContrastIconButton(
                icon: _showPassword ? ContrastIcons.hidden : ContrastIcons.visible,
                semanticLabel: _showPassword ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ContrastButton(
                label: 'Forgot password?',
                variant: ContrastButtonVariant.tertiary,
                onPressed: () {},
              ),
            ),
            ContrastSpace.gapLg,
            ContrastButton(
              label: 'Sign in',
              expand: true,
              size: ContrastButtonSize.large,
              loading: _busy,
              onPressed: _submit,
            ),
            ContrastSpace.gapXl,
            const ContrastDivider(label: 'or'),
            ContrastSpace.gapXl,
            ContrastButton(
              label: 'Create account',
              variant: ContrastButtonVariant.secondary,
              expand: true,
              size: ContrastButtonSize.large,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
```

### Onboarding

≤ 3 pages, one idea each · Skip always visible (end edge) · icon 48 · `displaySmall` title · body · page dots · large primary “Next” → “Get started”. Each page scrolls at 200%. Ask for permissions later, in context (§8 Permission prompt).

<!-- snippet: onboarding -->
```dart
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      icon: ContrastIcons.search,
      title: 'Find what you need',
      body: 'Browse thousands of items from shops near you.',
    ),
    (
      icon: ContrastIcons.cart,
      title: 'Order in a few taps',
      body: 'Pay securely and follow every step of delivery.',
    ),
    (
      icon: ContrastIcons.notifications,
      title: 'Only what matters',
      body: 'We tell you when your order moves. Nothing else.',
    ),
  ];
  final _controller = PageController();
  int _page = 0;

  bool get _last => _page == _pages.length - 1;

  void _next() {
    if (_last) {
      widget.onDone();
      return;
    }
    final d = ContrastMotion.of(context, ContrastMotion.slow);
    d ==
            Duration
                .zero // reduce motion: animate* asserts on a zero duration
        ? _controller.jumpToPage(_page + 1)
        : _controller.nextPage(duration: d, curve: ContrastMotion.standard);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: ContrastSpace.sm),
              child: ContrastButton(
                label: 'Skip',
                variant: ContrastButtonVariant.tertiary,
                onPressed: widget.onDone,
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final p in _pages)
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(ContrastSpace.xl),
                    child: Column(
                      children: [
                        ContrastSpace.gapXxl,
                        ContrastIcon(p.icon, size: ContrastSize.iconXl),
                        ContrastSpace.gapXl,
                        Semantics(
                          header: true,
                          child: Text(
                            p.title,
                            textAlign: TextAlign.center,
                            style: context.type.displaySmall,
                          ),
                        ),
                        ContrastSpace.gapMd,
                        Text(
                          p.body,
                          textAlign: TextAlign.center,
                          style: context.type.bodyLarge.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          ContrastPageDots(
            count: _pages.length,
            index: _page,
            semanticLabel: 'Page',
            onTap: _controller.jumpToPage,
          ),
          Padding(
            padding: const EdgeInsets.all(ContrastSpace.lg),
            child: ContrastButton(
              label: _last ? 'Get started' : 'Next',
              expand: true,
              size: ContrastButtonSize.large,
              onPressed: _next,
            ),
          ),
        ],
      ),
    ),
  );
}
```

### Search results

Search pill with the query · chips · “2 results for ‘lamp’” in a live region · result cards (title, rating with count, price, sold-out tag) · no-results state with “Clear filters”.

<!-- snippet: search -->
```dart
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _query = TextEditingController(text: 'lamp');
  bool _inStock = false;
  final _products = [
    (name: 'Desk lamp', price: 49.0, rating: 4.6, reviews: 128, stock: true),
    (name: 'Floor lamp', price: 129.0, rating: 4.2, reviews: 40, stock: false),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    final results = [
      for (final p in _products)
        if (p.name.toLowerCase().contains(q) && (!_inStock || p.stock)) p,
    ];
    return Scaffold(
      appBar: ContrastTopBar(title: 'Search', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          ContrastSearchField(
            hint: 'Search products',
            controller: _query,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapMd,
          Wrap(
            spacing: ContrastSpace.sm,
            runSpacing: ContrastSpace.sm,
            children: [
              ContrastChip(
                label: 'In stock',
                selected: _inStock,
                onSelected: (v) => setState(() => _inStock = v),
              ),
            ],
          ),
          ContrastSpace.gapMd,
          Semantics(
            liveRegion: true,
            child: Text(
              '${ContrastFormat.plural(results.length, 'result')} for '
              '“${ContrastFormat.isolate(_query.text.trim())}”',
              style: context.type.labelMedium,
            ),
          ),
          ContrastSpace.gapSm,
          if (results.isEmpty)
            ContrastEmptyState(
              kind: ContrastEmptyKind.noResults,
              title: 'No products found',
              message: 'Try a different word or clear the filters.',
              actionLabel: 'Clear filters',
              onAction: () => setState(() => _inStock = false),
            ),
          for (final p in results) ...[
            ContrastCard(
              onTap: () {},
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: context.type.titleMedium),
                  ContrastSpace.gapXs,
                  ContrastRating(value: p.rating, count: p.reviews),
                  ContrastSpace.gapSm,
                  Wrap(
                    spacing: ContrastSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ContrastPrice(amount: ContrastFormat.currency(p.price, 'USD')),
                      if (!p.stock)
                        const ContrastTag(label: 'Sold out', variant: ContrastTagVariant.outline),
                    ],
                  ),
                ],
              ),
            ),
            ContrastSpace.gapMd,
          ],
        ],
      ),
    );
  }
}
```

### Profile

Avatar 56 + name + isolated email · secondary “Edit profile” · 32 · section header · rows in one card.

<!-- snippet: profile -->
```dart
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Account',
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.settings,
          semanticLabel: 'Settings',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
      ],
    ),
    body: CustomScrollView(
      slivers: [
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.all(ContrastSpace.lg),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const ContrastAvatar(name: 'Sara Ahmed', size: ContrastSize.avatarLg),
                    ContrastSpace.gapLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sara Ahmed', style: context.type.titleLarge),
                          Text(
                            ContrastFormat.isolate('sara@example.com'),
                            style: context.type.bodyMedium.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ContrastSpace.gapLg,
                ContrastButton(
                  label: 'Edit profile',
                  variant: ContrastButtonVariant.secondary,
                  expand: true,
                  onPressed: () {},
                ),
                ContrastSpace.gapXxl,
                const ContrastSectionHeader(title: 'Activity'),
                ContrastSpace.gapSm,
                ContrastCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (icon, label) in const [
                        (ContrastIcons.ticket, 'Orders'),
                        (ContrastIcons.location, 'Addresses'),
                        (ContrastIcons.card, 'Payment methods'),
                      ])
                        ContrastListTile(
                          title: label,
                          leadingIcon: icon,
                          showChevron: true,
                          onTap: () {},
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
```

### Chat

Top bar with the person and a call action · reversed list (newest at the bottom) · bubbles 8 apart · typing indicator · composer in a bottom `SafeArea` so the keyboard pushes it up.

<!-- snippet: chat -->
```dart
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messages = [
    (text: 'Is the lamp still available?', mine: true, time: '09:41'),
    (text: 'Yes — I can ship it today.', mine: false, time: '09:43'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Alex Morgan',
      onBack: () => Navigator.maybePop(context),
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.phone,
          semanticLabel: 'Call Alex',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView(
            reverse: true, // newest at the bottom, stays put with the keyboard
            padding: const EdgeInsets.all(ContrastSpace.lg),
            children: [
              const ContrastTypingIndicator(label: 'Alex is typing'),
              for (final m in _messages.reversed)
                Padding(
                  padding: const EdgeInsets.only(top: ContrastSpace.sm),
                  child: ContrastChatBubble(
                    text: m.text,
                    mine: m.mine,
                    time: m.time,
                    status: m.mine ? ContrastMessageStatus.read : null,
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: ContrastChatComposer(
            onSend: (text) => setState(() => _messages.add((text: text, mine: true, time: 'Now'))),
            onAttach: () {},
          ),
        ),
      ],
    ),
  );
}
```

### Empty first-run

Centred empty state in the space above the island: icon, title that invites, one sentence, one action.

<!-- snippet: first-run -->
```dart
class SavedFirstRunScreen extends StatelessWidget {
  const SavedFirstRunScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const ContrastTopBar(title: 'Saved'),
    body: SafeArea(
      top: false, // centres the message in the space above the island
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ContrastSpace.xl),
          child: ContrastEmptyState(
            icon: ContrastIcons.bookmark,
            title: 'Save what you love',
            message: 'Tap the bookmark on any item to find it here later.',
            actionLabel: 'Browse items',
            onAction: () {},
          ),
        ),
      ),
    ),
  );
}
```

## 8. Recipes

### Loading, empty, error and offline

<!-- snippet: states -->
```dart
enum LoadState { loading, empty, error, offline }

Widget stateView(LoadState state, VoidCallback retry) => switch (state) {
  LoadState.loading => const ContrastSkeleton(height: ContrastSize.controlLg),
  LoadState.empty => const ContrastEmptyState(
    title: 'No messages yet',
    message: 'Messages from sellers appear here.',
  ),
  LoadState.error => ContrastEmptyState(
    kind: ContrastEmptyKind.error,
    title: 'We could not load your messages',
    message: 'Your data is safe. Try again in a moment.',
    actionLabel: 'Try again',
    onAction: retry,
  ),
  LoadState.offline => ContrastEmptyState(
    kind: ContrastEmptyKind.offline,
    title: 'You are offline',
    message: 'Connect to the internet to see new messages.',
    actionLabel: 'Retry',
    onAction: retry,
  ),
};
```

Keep cached content visible when offline and put an offline `ContrastNotice` above it instead of replacing the page.

### Segmented control (the default “tabs”) and the tab bar

<!-- snippet: segmented -->
```dart
class TripsSwitcher extends StatefulWidget {
  const TripsSwitcher({super.key});

  @override
  State<TripsSwitcher> createState() => _TripsSwitcherState();
}

class _TripsSwitcherState extends State<TripsSwitcher> {
  int _view = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ContrastSegmentedControl<int>(
        selected: _view,
        onChanged: (v) => setState(() => _view = v),
        segments: const [
          ContrastOption(value: 0, label: 'Upcoming'),
          ContrastOption(value: 1, label: 'Past'),
        ],
      ),
      ContrastSpace.gapLg,
      if (_view == 0)
        const ContrastEmptyState(title: 'No upcoming trips')
      else
        const ContrastEmptyState(title: 'No past trips'),
    ],
  );
}
```

Many or long-labelled peer views that swipe: `ContrastTabBar` in the top bar.

<!-- snippet: tabs -->
```dart
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const _views = ['Books', 'Audiobooks', 'Podcasts', 'Magazines'];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _views.length,
    child: Scaffold(
      appBar: const ContrastTopBar(
        title: 'Library',
        bottom: ContrastTabBar(labels: _views),
      ),
      body: TabBarView(children: [for (final v in _views) ContrastEmptyState(title: 'No $v yet')]),
    ),
  );
}
```

### Filters sheet with a live result count

<!-- snippet: filters -->
```dart
typedef Filters = ({Set<String> categories, bool inStockOnly});

Future<Filters?> showFilters(
  BuildContext context,
  Filters initial,
  int Function(Filters) countFor,
) {
  final filters = ValueNotifier<Filters>(initial);
  return ContrastBottomSheet.show<Filters>(
    context,
    title: 'Filters',
    child: ValueListenableBuilder<Filters>(
      valueListenable: filters,
      builder: (context, f, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Category', style: context.type.titleSmall),
          ContrastSpace.gapSm,
          Wrap(
            spacing: ContrastSpace.sm,
            runSpacing: ContrastSpace.sm,
            children: [
              for (final c in const ['Lighting', 'Furniture', 'Textiles'])
                ContrastChip(
                  label: c,
                  selected: f.categories.contains(c),
                  onSelected: (on) => filters.value = (
                    categories: on ? {...f.categories, c} : ({...f.categories}..remove(c)),
                    inStockOnly: f.inStockOnly,
                  ),
                ),
            ],
          ),
          ContrastSpace.gapXl,
          ContrastSwitch(
            label: 'In stock only',
            value: f.inStockOnly,
            onChanged: (v) => filters.value = (categories: f.categories, inStockOnly: v),
          ),
        ],
      ),
    ),
    actions: [
      ValueListenableBuilder<Filters>(
        valueListenable: filters,
        builder: (context, f, _) => ContrastButton(
          label: 'Show ${ContrastFormat.plural(countFor(f), 'result')}',
          onPressed: () => Navigator.pop(context, f),
        ),
      ),
      ContrastButton(
        label: 'Clear all',
        variant: ContrastButtonVariant.tertiary,
        onPressed: () => filters.value = (categories: const {}, inStockOnly: false),
      ),
    ],
  ).whenComplete(filters.dispose);
}
```

Two or three filters? Show chips on the page instead of a sheet.

### Permission prompt (pre-permission sheet)

Ask when the feature needs it, explain why in your own UI first, then call the system prompt; on denial give a way forward.

<!-- snippet: permission -->
```dart
/// Explains why in your own UI first; only then shows the system prompt.
Future<void> askForLocation(
  BuildContext context,
  Future<bool> Function() requestSystemPermission,
) async {
  final proceed = await ContrastBottomSheet.show<bool>(
    context,
    title: 'Find shops near you',
    actions: [
      ContrastButton(label: 'Continue', onPressed: () => Navigator.pop(context, true)),
      ContrastButton(
        label: 'Not now',
        variant: ContrastButtonVariant.tertiary,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ContrastIcon(ContrastIcons.location, size: ContrastSize.iconLg),
        ContrastSpace.gapLg,
        Text(
          'We use your location only to show shops that deliver to you. '
          'We never share it. You can change this in Settings.',
          style: context.type.bodyLarge,
        ),
      ],
    ),
  );
  if (proceed != true) return;
  final granted = await requestSystemPermission();
  if (!granted && context.mounted) {
    ContrastToast.show(
      context,
      'Location is off. Turn it on in Settings to see nearby shops.',
      status: ContrastStatus.info,
      actionLabel: 'Settings',
      onAction: () {}, // open the app's system settings page
    );
  }
}
```

### Notifications list

<!-- snippet: notifications -->
```dart
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _items = [
    (id: 1, title: 'Your order has shipped', body: 'Desk lamp', unread: true),
    (id: 2, title: 'Rate your purchase', body: 'Oak shelf', unread: false),
  ];
  final _read = <int>{};

  bool _isUnread(({int id, String title, String body, bool unread}) n) =>
      n.unread && !_read.contains(n.id);

  Widget _tile(({int id, String title, String body, bool unread}) n) => ContrastListTile(
    leading: ContrastBadge(
      show: _isUnread(n), // a dot plus the spoken word, not colour
      semanticLabel: 'Unread',
      child: const ContrastIcon(ContrastIcons.ticket),
    ),
    title: n.title,
    subtitle: n.body,
    onTap: () => setState(() => _read.add(n.id)), // then deep-link
  );

  @override
  Widget build(BuildContext context) {
    final fresh = _items.where(_isUnread).toList();
    final earlier = _items.where((n) => !_isUnread(n)).toList();
    return Scaffold(
      appBar: ContrastTopBar(
        title: 'Notifications',
        onBack: () => Navigator.maybePop(context),
        actions: [
          ContrastIconButton(
            icon: ContrastIcons.settings,
            semanticLabel: 'Notification settings',
            variant: ContrastIconButtonVariant.surface,
            onPressed: () {},
          ),
        ],
      ),
      body: fresh.isEmpty && earlier.isEmpty
          ? const ContrastEmptyState(
              icon: ContrastIcons.notifications,
              title: 'No notifications yet',
              message: 'Updates about your orders appear here.',
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: ContrastSpace.lg),
              children: [
                if (fresh.isNotEmpty) ...[
                  Padding(
                    padding: ContrastSpace.pageInsets,
                    child: ContrastSectionHeader(
                      title: 'New',
                      actionLabel: 'Mark all as read',
                      onAction: () => setState(() => _read.addAll(_items.map((n) => n.id))),
                    ),
                  ),
                  for (final n in fresh) _tile(n),
                  ContrastSpace.gapXl,
                ],
                if (earlier.isNotEmpty) ...[
                  const Padding(
                    padding: ContrastSpace.pageInsets,
                    child: ContrastSectionHeader(title: 'Earlier'),
                  ),
                  for (final n in earlier) _tile(n),
                ],
              ],
            ),
    );
  }
}
```

### Infinite list with a loading footer

Load 20–50 per page; prefetch before the end; the footer is a spinner, an end note or a retry.

<!-- snippet: infinite -->
```dart
class FeedList extends StatefulWidget {
  const FeedList({super.key, required this.loadPage});

  /// Loads page [page] (0-based); an empty list means there is no more.
  final Future<List<String>> Function(int page) loadPage;

  @override
  State<FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<FeedList> {
  final _items = <String>[];
  int _page = 0;
  bool _loading = false;
  bool _done = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || _done) return;
    _loading = true;
    try {
      final next = await widget.loadPage(_page);
      _page++;
      _items.addAll(next);
      _done = next.isEmpty;
      _failed = false;
    } catch (_) {
      _failed = true;
    } finally {
      _loading = false;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: (n) {
      if (!_failed && n.metrics.extentAfter < 600) _loadMore(); // prefetch
      return false;
    },
    child: ListView.builder(
      itemCount: _items.length + 1, // the last row is the footer
      itemBuilder: (context, i) {
        if (i < _items.length) {
          return ContrastListTile(title: _items[i], onTap: () {});
        }
        return Padding(
          padding: const EdgeInsets.all(ContrastSpace.lg),
          child: Center(
            child: _failed
                ? ContrastButton(
                    label: 'Try again',
                    icon: ContrastIcons.refresh,
                    variant: ContrastButtonVariant.secondary,
                    onPressed: () {
                      setState(() => _failed = false);
                      _loadMore();
                    },
                  )
                : _done
                ? Text(
                    'You’re all caught up',
                    style: context.type.bodySmall.copyWith(color: context.colors.textSecondary),
                  )
                : const ContrastSpinner(semanticLabel: 'Loading more'),
          ),
        );
      },
    ),
  );
}
```

For tables and large result sets where position matters use `ContrastPagination` (see Table).

### Pull-to-refresh with a skeleton first load

<!-- snippet: refresh -->
```dart
class InboxList extends StatefulWidget {
  const InboxList({super.key, required this.load});

  final Future<List<String>> Function() load;

  @override
  State<InboxList> createState() => _InboxListState();
}

class _InboxListState extends State<InboxList> {
  List<String>? _items; // null until the first load ends

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final items = await widget.load();
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return RefreshIndicator(
      onRefresh: _refresh, // old rows stay visible while it reloads
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(), // pull on short lists
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: items == null
            ? [
                for (var i = 0; i < 6; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: ContrastSpace.lg),
                    child: Row(
                      children: [
                        ContrastSkeleton.circle(),
                        ContrastSpace.gapMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FractionallySizedBox(widthFactor: 0.5, child: ContrastSkeleton()),
                              ContrastSpace.gapSm,
                              ContrastSkeleton(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ]
            : [for (final item in items) ContrastListTile(title: item, onTap: () {})],
      ),
    );
  }
}
```

### Date selection

<!-- snippet: date -->
```dart
class DeliveryDate extends StatefulWidget {
  const DeliveryDate({super.key});

  @override
  State<DeliveryDate> createState() => _DeliveryDateState();
}

class _DeliveryDateState extends State<DeliveryDate> {
  DateTime? _date;
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContrastDateField(
          label: 'Delivery date',
          value: _date,
          first: today,
          last: today.add(const Duration(days: 60)),
          helper: 'We deliver Monday to Saturday.',
          error: _submitted && _date == null ? 'Choose a delivery date.' : null,
          onChanged: (d) => setState(() => _date = d),
        ),
        ContrastSpace.gapXl,
        ContrastButton(label: 'Confirm date', onPressed: () => setState(() => _submitted = true)),
      ],
    );
  }
}

// Or open the calendar from any control:
Future<void> pickReturnDate(BuildContext context) async {
  final today = DateUtils.dateOnly(DateTime.now());
  final picked = await ContrastDatePicker.show(
    context,
    initial: today,
    first: today,
    last: today.add(const Duration(days: 30)),
    helpText: 'Return by',
  );
  if (picked != null && context.mounted) {
    ContrastToast.show(context, 'Return by ${ContrastFormat.date(context, picked)}');
  }
}
```

### Table / data display

Tables scroll sideways by themselves; on phones prefer list tiles unless people compare columns.

<!-- snippet: table -->
```dart
class InvoicesTable extends StatefulWidget {
  const InvoicesTable({super.key});

  @override
  State<InvoicesTable> createState() => _InvoicesTableState();
}

class _InvoicesTableState extends State<InvoicesTable> {
  int _sortColumn = 1;
  bool _ascending = false;
  int _page = 1;
  final _rows = [
    (id: 'INV-1042', date: DateTime(2027, 1, 5), amount: 120.0),
    (id: 'INV-1039', date: DateTime(2026, 12, 2), amount: 1289.5),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = [..._rows]
      ..sort((a, b) {
        final c = switch (_sortColumn) {
          0 => a.id.compareTo(b.id),
          1 => a.date.compareTo(b.date),
          _ => a.amount.compareTo(b.amount),
        };
        return _ascending ? c : -c;
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContrastTable(
          columns: const [
            ContrastColumn('Invoice'),
            ContrastColumn('Date'),
            ContrastColumn('Amount', numeric: true), // end-aligned, tabular
          ],
          sortColumnIndex: _sortColumn,
          sortAscending: _ascending,
          onSort: (column, ascending) => setState(() {
            _sortColumn = column;
            _ascending = ascending;
          }),
          rows: [
            for (final r in rows)
              ContrastDataRow(
                cells: [
                  r.id,
                  ContrastFormat.isoDate(r.date), // ISO dates in tables
                  ContrastFormat.currency(r.amount, 'USD'),
                ],
              ),
          ],
        ),
        ContrastSpace.gapLg,
        ContrastPagination(
          page: _page,
          pageCount: 12,
          onPageChanged: (p) => setState(() => _page = p),
        ),
      ],
    );
  }
}
```

### Reviews

<!-- snippet: reviews -->
```dart
class ProductReviews extends StatefulWidget {
  const ProductReviews({super.key});

  @override
  State<ProductReviews> createState() => _ProductReviewsState();
}

class _ProductReviewsState extends State<ProductReviews> {
  int _stars = 0; // 0 = not rated yet

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ContrastRatingSummary(
        average: 4.6,
        count: 1204,
        distribution: [0.72, 0.17, 0.06, 0.03, 0.02], // 5 stars first
      ),
      ContrastSpace.gapXl,
      ContrastReviewCard(
        name: 'Lina K.',
        date: ContrastFormat.date(context, DateTime(2027, 1, 5)),
        rating: 5,
        text:
            'Warm, even light and simple to assemble. The base is heavy '
            'enough that it never tips, and the switch is easy to find.',
      ),
      ContrastSpace.gapXxl,
      const ContrastSectionHeader(title: 'Rate this product'),
      ContrastRatingInput(value: _stars, onChanged: (v) => setState(() => _stars = v)),
    ],
  );
}
```

### Tickets, passes and vouchers

<!-- snippet: tickets -->
```dart
class OrderTickets extends StatelessWidget {
  const OrderTickets({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ContrastTicket(
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ContrastTicketHeader(title: 'Order #1042', status: 'Ready'),
            ContrastSpace.gapLg,
            const ContrastTicketRoute(from: 'Warehouse', to: 'Home', middle: '1 day'),
            ContrastSpace.gapLg,
            ContrastTicketFacts(
              facts: [('Items', '3'), ('Total', ContrastFormat.currency(120, 'USD'))],
            ),
          ],
        ),
        stub: const ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show this at pickup'),
      ),
      ContrastSpace.gapXl,
      const ContrastPass(
        title: 'Design conference',
        status: 'Confirmed',
        code: 'DC-2027',
        details: [(ContrastIcons.calendar, 'Jan 5, 09:00'), (ContrastIcons.location, 'Hall B')],
      ),
      ContrastSpace.gapXl,
      ContrastVoucher(
        amount: '20%',
        title: 'Off your next order',
        code: 'WELCOME20',
        expiry: 'Valid until Feb 1',
        onCopy: () => ContrastToast.show(context, 'Code copied'),
      ),
    ],
  );
}
```

### Destructive actions: confirm or undo

<!-- snippet: destructive -->
```dart
Future<void> deleteAddress(BuildContext context, VoidCallback delete) async {
  final ok = await ContrastDialog.destructive(
    context,
    title: 'Delete this address?',
    message: 'It will be removed from your account. This cannot be undone.',
    confirmLabel: 'Delete address', // repeat the verb, never "OK"
  );
  if (!ok || !context.mounted) return;
  delete();
  ContrastToast.show(context, 'Address deleted', status: ContrastStatus.success);
}

// Reversible? Skip the dialog and offer Undo.
void archiveOrder(BuildContext context, VoidCallback archive, VoidCallback undo) {
  archive();
  ContrastToast.show(context, 'Order archived', actionLabel: 'Undo', onAction: undo);
}
```

### A custom control with `ContrastTappable`

Only when no component fits. Fill + bold for selected, the focus ring follows the shape, 48dp target, spoken name and state.

<!-- snippet: tappable -->
```dart
class SizeOption extends StatelessWidget {
  const SizeOption({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ContrastTappable(
      onTap: onTap,
      selected: selected, // announced as selected
      semanticLabel: 'Size $label',
      focusShape: ContrastShape.circle, // the focus ring follows the mark
      child: SizedBox.square(
        dimension: ContrastSize.minTouch,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: selected ? c.selected : c.surface,
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? c.borderSelected : c.borderStrong,
                width: selected ? ContrastStroke.strong : ContrastStroke.hairline,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style:
                  (selected
                          ? context
                                .type
                                .labelLarge
                                .emphasized // not fill alone
                          : context.type.labelLarge)
                      .copyWith(color: selected ? c.onSelected : c.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
```

## 9. Arabic / RTL products

<!-- snippet: arabic -->
```dart
class ArabicApp extends StatelessWidget {
  const ArabicApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Declare the font under `flutter: fonts:` in pubspec.yaml first.
    final type = ContrastTypography.withFamily(
      'IBM Plex Sans Arabic',
      fallback: const ['Noto Sans Arabic'], // glyphs the first font lacks
    );
    return MaterialApp(
      locale: const Locale('ar'), // RTL layout + Arabic Material strings
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ContrastTheme.material(ContrastTheme.light.copyWith(typography: type)),
      darkTheme: ContrastTheme.material(ContrastTheme.dark.copyWith(typography: type)),
      home: const OrderSummaryAr(),
    );
  }
}
```

- **Locale:** `locale: Locale('ar')` (or follow the device with `supportedLocales`) gives RTL layout and Arabic Material strings. Supply your own translated copy; Contrast components take strings as parameters.
- **Font:** pick an Arabic-capable family (IBM Plex Sans Arabic, Noto Sans Arabic, Cairo, Tajawal…) through `ContrastTypography.withFamily(family, fallback: [...])`; declare it under `flutter: fonts:` (or load it with your font package). Use one family for both scripts when possible.
- **Line height:** Contrast styles are ≥ 1.4 (body 1.5) with even leading so Arabic ascenders and diacritics never clip. Don’t override `height` lower, don’t set fixed heights, and don’t use all caps or italics (Arabic has neither).
- **Bidi:** wrap codes, phone numbers, emails, URLs and Latin names inside Arabic text in `ContrastFormat.isolate`; `ContrastFormat.currency` is already isolated; ticket codes render LTR by themselves.

<!-- snippet: bidi -->
```dart
class OrderSummaryAr extends StatelessWidget {
  const OrderSummaryAr({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'تفاصيل الطلب',
      onBack: () {}, // the back arrow mirrors by itself
    ),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        // Codes, phone numbers, emails and Latin names: isolate them.
        Text('رقم الطلب ${ContrastFormat.isolate('CX-1042')}'),
        Text('للتواصل ${ContrastFormat.isolate('+966 50 123 4567')}'),
        // Currency is already isolated; dates follow the locale.
        Text('المجموع ${ContrastFormat.currency(120, 'SAR')}'),
        Text('يصل ${ContrastFormat.date(context, DateTime(2027, 1, 5))}'),
        ContrastSpace.gapLg,
        ContrastListTile(
          title: 'العنوان',
          showChevron: true, // chevron points left in RTL
          onTap: () {},
        ),
      ],
    ),
  );
}
```

- **Mirroring:** `ContrastIcons.directional` glyphs (back, forward, chevrons, external, logout, send) mirror automatically; clocks, checks, media controls and logos never mirror. A one-off directional `HugeIcons` glyph does not mirror — wrap it in `Transform.flip(flipX: context.isRtl, child: …)`. Never hard-code `TextDirection.ltr` on a layout.
- **Numerals:** `ContrastFormat` and Material dates produce Western digits (0–9), the common choice in Gulf and Levant apps. If your market expects Arabic-Indic digits (٠–٩), convert after formatting, everywhere, consistently. Keep tabular figures for prices and counts; keep minus as a sign, never as colour.
- **Check:** run every screen with `locale: Locale('ar')` at text scale 2.0.

## 10. Adding a brand accent safely

Identity comes from a font (`withFamily`), neutral role tweaks (`ContrastColors.light.copyWith(canvas: …)`, then run the contrast tests) and — only if needed — an accent in your own `ThemeExtension` for brand moments: logo, illustration, a marketing hero. Selection, focus, status and disabled stay on Contrast roles. If an accent must touch an interactive element, check 4.5:1 (text) or 3:1 (shapes) on both canvases. Full rules: [GUIDELINES.md › Theming & extending](https://github.com/ayhambasheer-rgb/contrast/blob/main/docs/GUIDELINES.md#theming--extending).

<!-- snippet: brand -->
```dart
@immutable
class BrandAccent extends ThemeExtension<BrandAccent> {
  const BrandAccent({required this.accent});

  final Color accent;

  @override
  BrandAccent copyWith({Color? accent}) => BrandAccent(accent: accent ?? this.accent);

  @override
  BrandAccent lerp(covariant BrandAccent? other, double t) =>
      BrandAccent(accent: Color.lerp(accent, other?.accent, t)!);
}

// `extensions:` replaces the list, so keep the ContrastTheme in it.
final brandedTheme = ContrastTheme.material(ContrastTheme.light).copyWith(
  extensions: [
    ContrastTheme.light,
    const BrandAccent(accent: Color(0xFF0057FF)),
  ],
);

// Brand moments only (logo, illustration, one hero) — never state or status.
Widget brandMark(BuildContext context) => ContrastIcon(
  ContrastIcons.palette,
  size: ContrastSize.iconLg,
  color: Theme.of(context).extension<BrandAccent>()?.accent,
);
```

## 11. Anti-patterns

| Don’t | Do |
|---|---|
| `Icon(Icons.close)` | `ContrastIcon(ContrastIcons.close)`, or `icon: ContrastIcons.close` on a component |
| `Colors.red` text or a red border for an error | `error:` on the field, `ContrastNotice(status: ContrastStatus.error, …)`, `ContrastToast.show(…, status:)` |
| `BorderRadius.circular(8)`, `StadiumBorder()` literals | `ContrastRadius.cardAll` / `fieldAll` / `menuAll`, `ContrastShape.pill` |
| `GestureDetector(onTap: …)` around a label or icon | `ContrastButton` / `ContrastIconButton`, or `ContrastTappable` for a custom mark |
| `Container(height: 40, child: Text(…))` | No height, or `ConstrainedBox(constraints: BoxConstraints(minHeight: ContrastSize.minTouch))` |
| `EdgeInsets.only(left: 16)`, `Alignment.centerLeft`, `Positioned(left:)` | `EdgeInsetsDirectional.only(start: ContrastSpace.lg)`, `AlignmentDirectional.centerStart`, `PositionedDirectional(start:)` |
| `SizedBox(height: 20)`, `EdgeInsets.all(10)` | `ContrastSpace.gapXl`, `EdgeInsets.all(ContrastSpace.md)` (4/8 grid) |
| `TextStyle(fontSize: 18, fontWeight: FontWeight.bold)` | `context.type.titleMedium`, `.emphasized` |
| `Color(0xFF666666)`, `Colors.grey` for secondary text | `context.colors.textSecondary` |
| Two filled primary buttons side by side | One `primary`; the other `secondary` or `tertiary` |
| `onPressed: isValid ? submit : null` with no explanation | Keep it enabled; on submit show an error notice and field errors |
| Selected shown only by a colour change | `selected` fill + `onSelected` content + bold/check (`ContrastChip`, `ContrastSegmentedControl`, `ContrastCard(selected:)`) |
| A custom `Row` of icons or Material `BottomNavigationBar` as the bottom bar | `ContrastBottomNav` (island) in a `Scaffold(extendBody: true)` shell |
| Material `TabBar` / `ToggleButtons` for 2–4 options | `ContrastSegmentedControl` |
| `AlertDialog` with “OK” to report success | `ContrastToast.show`; dialogs only to decide, with verb labels |
| `'\$$price'`, `price.toStringAsFixed(2)`, `'$n items'` | `ContrastFormat.currency(price, 'USD')`, `ContrastFormat.plural(n, 'item')` |
| A full-screen spinner for a section that is loading | Skeletons for that section; the rest stays usable |

## 12. Troubleshooting

- **Content hidden behind the island.** The shell needs `Scaffold(extendBody: true)`. In the body, a `ListView` with explicit `padding:` drops the automatic inset — leave `padding` null, or use a `CustomScrollView` whose content sliver is wrapped in `SliverSafeArea(top: false)`. `MediaQuery.paddingOf(context)` read in the widget that *builds* the Scaffold is the outer padding, not the island’s; read it below the Scaffold (a `Builder`, or the child widget), or use `ContrastBottomNav.islandExtent(context)` for overlays such as a floating button in a `Stack`.
- **Focus ring not following the shape.** `ContrastTappable.focusShape` defaults to the 8dp menu rectangle; pass `ContrastShape.pill`, `circle` or `card` to match what you draw. For marks that manage their own focus use `ContrastFocusHost(shape:, builder:)` or `ContrastFocusRing(visible:, shape:)`.
- **Overflow at 200% text.** Remove fixed heights around text; wrap text in rows with `Expanded`/`Flexible` or use `Wrap`; make each page (and each onboarding page) scroll; test with `MediaQuery(data: …copyWith(textScaler: TextScaler.linear(2)))`. The island clamps its own labels to 1.5×.
- **Arrows not mirrored in RTL.** Only `ContrastIcons.directional` glyphs mirror. Use `ContrastIcons.back`/`forward`/`chevronBack`/`chevronForward`; flip one-off `HugeIcons` arrows with `Transform.flip(flipX: context.isRtl)`; look for a hard-coded `textDirection: TextDirection.ltr` above the widget.
- **A Material icon still appears.** It comes from a raw Material widget: `AppBar`/`BackButton` (use `ContrastTopBar`), `PopupMenuButton` (`ContrastMenu`), `DropdownButton` / `ExpansionTile` / `Chip` (pass `icon: ContrastIcon(ContrastIcons.expand)` or use the Contrast component), `SearchBar` (`ContrastSearchField`). Known leftovers Contrast cannot replace: the data-table sort arrow and the date picker’s month chevrons and edit glyph.
- **Switches and list tiles misaligned in one card.** `ContrastSwitch` and `ContrastCheckbox` rows have no side padding; `ContrastListTile` has 16. Give a card of switches `padding: EdgeInsets.symmetric(horizontal: ContrastSpace.lg)` and a card of tiles `EdgeInsets.zero` (see Settings).
- **Dark mode shows light components after adding a theme extension.** `ThemeData.copyWith(extensions: […])` replaces the list; include the `ContrastTheme` in it (see §10).
- **`animateTo`/`nextPage` assertion under reduce motion.** `ContrastMotion.of` returns zero, which animations reject; jump instead when it is zero (see Onboarding).
- **Toast or sheet after `await` throws.** Check `context.mounted` before using the context; toasts need a `ScaffoldMessenger` (from `MaterialApp`) and a `Scaffold`.

## 13. Review checklist

Before you hand work back:

- [ ] Every element is a Contrast component or composed from them; custom marks use `ContrastTappable`/`ContrastFocusRing`.
- [ ] No `Color(0x…)`, `Colors.*`, raw padding/gap numbers, raw font sizes, raw radii or `ContrastPalette` in UI code.
- [ ] No Material `Icon`/`Icons.*`; every icon is `ContrastIcons` via `ContrastIcon` or a component `icon:`.
- [ ] Controls are pills, containers rounded rectangles; focus rings follow the shape.
- [ ] Phone shell: island in a `Scaffold(extendBody: true)`; the last item of every tab scrolls clear of it.
- [ ] Status uses `ContrastStatus` (icon + words), never colour; errors say how to fix them.
- [ ] One primary button per view; submit never disabled to signal invalid input; destructive actions confirmed or undoable.
- [ ] Every interactive element ≥ 48dp with an accessible name; icon buttons have `semanticLabel`; headings marked; counts in live regions.
- [ ] Directional insets and alignments only; checked with `locale: Locale('ar')` (RTL).
- [ ] Works at 200% text without overflow or truncated meaning.
- [ ] Works in light and dark.
- [ ] Loading, empty, error and offline states exist for every data view.
- [ ] Numbers, prices, dates and plurals go through `ContrastFormat`; prices and counts use `.tabular`.
- [ ] Animations use `ContrastMotion.of` and token curves.
- [ ] `flutter analyze` clean, `dart format` clean, widget tests for new UI pass (pump in LTR/RTL × text scale 1/2 × light/dark).

## 14. Extending Contrast

- **In a product:** change the font (`ContrastTypography.withFamily`), adjust neutral roles (`ContrastColors.copyWith`, then re-check contrast), add brand moments through your own `ThemeExtension` (§10). Don’t introduce new spacing, radius or type values — propose a token.
- **Missing pattern:** compose existing components first; if you must build a widget, read tokens from `context.colors`/`context.type`, use `ContrastTappable` for interaction, pills for controls and `ContrastRadius` containers, and test it in LTR/RTL at 1× and 2× in both themes.
- **In this repository:** a new component needs API docs (purpose, use for, don’t use for, tokens), tests in LTR/RTL at text scale 1 and 2, a gallery entry, and updates to CHANGELOG, COMPONENTS, GUIDELINES and TOKENS (`python3 tool/generate_tokens_md.py`). Changing a snippet in this file means editing `test/skill_recipes_test.dart`, then `dart format test && python3 tool/sync_skill_snippets.py && flutter test`.
