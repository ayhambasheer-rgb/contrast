---
name: contrast-design-system
description: Build, review and fix Flutter mobile UI with the Contrast design system (package:contrast): monotone black, white and grey, Material 3, RTL- and Arabic-ready, WCAG AA, 88 components, Hugeicons, pill controls, rounded cards, a floating island bottom navigation. Use whenever writing or editing Flutter widgets, screens, themes or tokens in an app that depends on `contrast`; when asked to apply Contrast or a monotone, neutral, product-agnostic design system to Flutter; when building sign-in, onboarding, home, feed, list, detail, form, settings, search, profile, checkout, chat, reviews, tickets, passes, notifications, filters, bottom sheets, dialogs, segmented controls (tabs) or empty/error/offline states; and when reviewing Flutter UI for design-system, accessibility, RTL, text-scaling, copy or state problems.
---

# Contrast design system

Contrast (`package:contrast`) is a Flutter design system: tokens, a Material 3 theme, foundations and 88 components. Everything is monotone — hierarchy by type weight and space, state by stroke, status by icon and words, never by hue. Single-line controls are pills; containers are rounded rectangles. Icons are Hugeicons stroke-rounded via `ContrastIcons` + `ContrastIcon`. Phone shells use a floating island bottom navigation.

This file is the always-on core: setup, rules, the component picker, tokens and the checklist. Load a reference only when the task needs it:

| When you are… | Read |
|---|---|
| Building a whole screen (home, list, detail, form, settings, checkout, sign-in, onboarding, search, profile, chat, empty first-run) or the app shell | [references/templates.md](references/templates.md) — copy the closest template |
| Adding a pattern: loading/empty/error/offline, segmented control or tab bar, filters sheet, permission prompt, notifications, infinite list, pull-to-refresh, dates, table, reviews, tickets/passes/vouchers, confirm-or-undo, a custom tappable | [references/recipes.md](references/recipes.md) |
| Shipping in Arabic or any RTL locale; fonts, bidi, numerals, mirroring | [references/rtl-arabic.md](references/rtl-arabic.md) |
| Adding a brand colour or font, or a component Contrast lacks | [references/theming.md](references/theming.md) |
| Reviewing code, or a checker finding needs explaining | [references/anti-patterns.md](references/anti-patterns.md) |
| Something renders wrong (content under the island, overflow, focus ring, Material icon leaks, dark mode) | [references/troubleshooting.md](references/troubleshooting.md) |
| Unsure how a component should behave (Do / Don’t), or which token value to use | [references/GUIDELINES.md](references/GUIDELINES.md) · [references/TOKENS.md](references/TOKENS.md) · [references/COMPONENTS.md](references/COMPONENTS.md) |

Every ```dart block in this skill compiles against Contrast and is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart` in the Contrast repository, and passes `dart run contrast:check`. Copy them rather than writing from memory. The `///` API docs on every class are in the pub cache once the package is a dependency.

## 1. Set up

```yaml
# pubspec.yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: 88d805ca198c58e8fb1642211a8528115f5e88b8  # 2.1.0; use main for unreleased changes
  flutter_localizations:
    sdk: flutter
```

Requires Flutter ≥ 3.35 / Dart ≥ 3.8. For a local checkout use `contrast: { path: ../contrast }`. Import everything with `import 'package:contrast/contrast.dart';` (it re-exports `HugeIcons` for one-off glyphs). `/contrast:setup` does all of this for you, and `templates/starter_app` in the plugin is a ready app.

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

`AppShell` is the island shell in [templates.md › App shell](references/templates.md#app-shell-island-navigation). Read the theme with `context.colors` (roles), `context.type` (type scale), `context.isRtl`. Change the product font with `ContrastTheme.light.copyWith(typography: ContrastTypography.withFamily('Inter'))` (same for dark). `ContrastTheme.material()` themes plain Material widgets too, but prefer Contrast components.

## 2. Rules you must follow

1. **Components first.** Find the component in the picker below before writing a widget. Compose before you customise; never fork or restyle a component.
2. **Tokens only.** Spacing `ContrastSpace.*` and `gapXs…gapXxl`, radius `ContrastRadius.*` / `ContrastShape.*`, stroke `ContrastStroke.*`, size `ContrastSize.*`, motion `ContrastMotion.*`, opacity `ContrastOpacity.*`, colour `context.colors.*`, text `context.type.*`. No number, `Color(0x…)`, `Colors.*` or `TextStyle(fontSize:)` where a token exists. Never read `ContrastPalette` in UI code.
3. **Monotone.** Never add a hue — not red for errors, green for success or blue for links. Photography is the only colour on screen.
4. **Status is icon + words.** Use `ContrastStatus` with `ContrastNotice`, `ContrastToast.show(status:)`, `ContrastTag(status:)`, `ContrastResultHeader` and field `error:`. Write the status as a sentence that says how to fix it.
5. **A choice is an outline.** A chosen chip, segment, option, card or checkbox takes a 1.5dp `borderSelected` outline (small controls add the pale `surfaceSelected` fill) plus a check, radio or tick — never a solid fill. Solid ink is only for the one primary action, where you are (navigation) and what is measured (progress, sliders, a switch that is on).
6. **Shapes:** controls are pills (`ContrastShape.pill`), icon buttons and avatars circles, containers rounded rectangles (`ContrastRadius.card` 20 / `field` 12 / `container` 12 / `menu` 8 / `dialog` 28). Never `BorderRadius.circular(n)`.
7. **48dp targets.** Every tappable thing has a ≥ 48×48 hit area and ≥ 8dp from its neighbour. Custom tappables use `ContrastTappable` (focus ring, Enter/Space, semantics) with `focusShape` matching the mark.
8. **Labelled.** Icon-only controls pass `semanticLabel`; meaningful images have alt text, decorative ones are excluded; headings use `Semantics(header: true)` (section headers do it for you); changing counts sit in `Semantics(liveRegion: true)`.
9. **Icons:** `ContrastIcons.x` in a component’s `icon:`, or `ContrastIcon(ContrastIcons.x, size: ContrastSize.iconSm)`. **Never** `Icon(Icons.x)`. Missing glyph: `ContrastIcon(HugeIcons.strokeRoundedX)`, promoted to `ContrastIcons` once used twice. `favoriteFilled`, `bookmarkFilled`, `starFilled` are `final`, not `const`.
10. **RTL-ready.** `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`, start/end — never left/right for content. `ContrastFormat.isolate` for codes, phones, emails and Latin names inside text. Test every screen in RTL.
11. **200% text.** No fixed heights around text; `Expanded`/`Flexible`/`Wrap` in rows; every page scrolls.
12. **Motion:** wrap every duration in `ContrastMotion.of(context, d)` (zero under reduce motion) and use `ContrastMotion.standard/enter/exit` curves. Nothing moves while a screen is idle: no autoplay, no shimmer. Nothing changes on hover.
13. **One primary action per view.** Secondary for alternatives, tertiary for inline/low emphasis, destructive (confirmed or undoable) for irreversible. Never disable a submit button to signal invalid input.
14. **Navigation:** top-level sections live in `ContrastBottomNav` — a floating island by default — in one shell `Scaffold(extendBody: true, bottomNavigationBar:)`; content must clear it ([templates.md › App shell](references/templates.md#app-shell-island-navigation)). `style: ContrastNavStyle.docked` only when nothing may scroll under it. Drilled-in pages use `ContrastTopBar(title:, onBack:)` with ≤ 2 `ContrastIconButtonVariant.surface` actions (more go in `ContrastMenu`); task pages that end in `ContrastActionFooter` hide the island.
15. **Data formatting:** numbers, prices, dates, plurals through `ContrastFormat`; prices and counts use `.tabular`.
16. **Every data view has four states:** loading (skeleton), empty (next step), error (Try again), offline.
17. **Check [GUIDELINES.md](references/GUIDELINES.md)** for the component or pattern before you build it.

## 3. Pick the right component

All 88, by need. “Not for” names the usual confusion.

**Actions**

| Need | Use | Not for |
|---|---|---|
| A labelled action | `ContrastButton` (`primary`/`secondary`/`outlined`/`tertiary`/`destructive`; the size follows the variant: primary 56dp, the rest 48dp; `expand`, `loading`, `icon`) | Navigation between sections (bottom nav), filters (chips) |
| A well-known icon-only action or toggle | `ContrastIconButton` (`standard`/`tonal`/`filled`/`outlined`/`surface`; `selected`, `selectedIcon`, `badge`, `onImage`, `compact`) | Rare actions people would not recognise — use a labelled button |
| Saving to favourites | `ContrastFavoriteButton` | Any other toggle |
| The one action of a product or detail page, floating, with its price | `ContrastActionBar` (`style:` `arrow`/`label`/`full`; `quantity`) | Pages with the island; two actions (action footer) |

**Inputs**

| Need | Use | Not for |
|---|---|---|
| Free text, email, password, number | `ContrastTextField` | Searching a list (search field), picking from a few options (radios) |
| Searching / filtering a list | `ContrastSearchField` (pill) | Structured input with a label |
| A date where a calendar helps | `ContrastDateField`, or `ContrastDatePicker.show` from any control | Dates of birth — use a text field with a format hint |
| An approximate value in a range | `ContrastSlider` | Exact values — use a numeric field |
| A from–to range in a filter | `ContrastRangeSlider` | One value (slider); a few fixed bands (chips) |
| One discount code | `ContrastPromoCodeField` | Other short text |
| A small integer quantity (≤ ~20) | `ContrastQuantityStepper` | Large numbers |
| Rating something 1–5 | `ContrastRatingInput` | Showing a rating (use `ContrastStars` / `ContrastRating`) |

**Selection**

| Need | Use | Not for |
|---|---|---|
| Independent on/off choices, consent | `ContrastCheckbox` | Settings that apply immediately (switch) |
| One of 2–6 visible options | `ContrastRadioGroup<T>` + `ContrastOption` | > 6 options (list page or menu) |
| One of a few, each with an icon, a line or a price | `ContrastOptionTile` | Options with a picture (select card) |
| One of a few, each with a picture and details | `ContrastSelectCard` (`leading`, `tag`, `onInfo`) | Simple options |
| A product’s size or variant | `ContrastOptionChip` (`detail`, `available`) | Filters (chip) |
| A paid extra at checkout, off by default | `ContrastAddOnCard` | Free settings (switch) |
| A to-do to tick off | `ContrastChecklistItem` | Consent in a form (checkbox) |
| A setting that applies now | `ContrastSwitch` | Choices that need a Save button |
| Filters, compact single choice, entered values | `ContrastChip` (`filter`/`choice`/`input`) in a `ContrastChipGroup` | Primary actions or navigation |
| A search to run with one tap | `ContrastSuggestionChip` (`.recent`/`.popular`) | Filters |
| Switching a view or mode in place (2–4 short options) — the default “tabs” | `ContrastSegmentedControl<T>` | Page-level navigation (bottom nav); many or long views (tab bar) |

**Containers**

| Need | Use | Not for |
|---|---|---|
| One item in a collection, a group of facts, a tappable tile with media | `ContrastCard` (`outlined`/`filled`, `selected`, `media`, `onTap`) | Rows of a homogeneous list (list tile); nesting inside another card |
| A row in a list, settings or menu | `ContrastListTile` (`showChevron` opens a page, `destructive`, `selected`) | Rich content with media (card); more than one action per row |
| Separating groups; an “or” | `ContrastDivider` (`indent`, `label`) | Between every row |
| Titling a group, optionally with “See all” | `ContrastSectionHeader` | Page titles (top bar) |
| Details most people skip, opened in place | `ContrastAccordion` (`summary`, `flat`) | Prices, conditions, errors |
| The glyph at the start of a row | `ContrastIconBubble` (built into list tiles) | People (avatar), actions (icon button) |
| A whole titled page, or one that opens with a photo | `ContrastListPage` (`.pinned`), `ContrastDetailPage` | The app shell |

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
| A short sub-task in context (filter, sort, pick, short form, pre-permission) | `ContrastBottomSheet.show` (`title:` or `header:` `ContrastSheetHeader` with `.lead`/`.centered`/`.photo`; `ContrastSheet` to embed) | Multi-step flows (page) |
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
| One fact with an icon, optionally opening something | `ContrastInfoRow` | Amounts (summary row) |
| One line of a cost summary, or its total | `ContrastSummaryRow` (`caption`, `emphasized`) | Facts with an icon |
| Three or six key facts of a thing | `ContrastFactsGrid` + `ContrastFact` | Long values |
| A share with its reading / a named level | `ContrastMeterRow` / `ContrastLevelMeter` | Task progress (progress bar) |
| What a price covers and what it does not | `ContrastInclusionList` | To-dos |
| A card of label–value facts | `ContrastKeyValueCard` (`onEdit`, `footer`) | Editable values (fields) |
| A price, optional struck original | `ContrastPrice` (pass `ContrastFormat.currency`) | Totals in a footer (action footer has its own) |
| Order tracking, agendas, history | `ContrastTimeline` | Steps the user completes (step indicator) |
| 2–6 promotional slides at the top of a home | `ContrastCarousel` (dots included; never moves on its own) | Content people must read in full; the only path to a feature |
| Position in your own pager | `ContrastPageDots` | Carousels (built in) |

**Commerce, reviews, tickets, messaging**

| Need | Use | Not for |
|---|---|---|
| Sticky total + pay/continue at the bottom | `ContrastActionFooter` | Pages with the island |
| One line of a basket | `ContrastCartLine` | Browsing (card, list tile) |
| Read-only stars | `ContrastStars` | Input (rating input) |
| Star + average + count beside a title or price | `ContrastRating` | An average without its count |
| Average, stars, count, per-star bars | `ContrastRatingSummary` | Single reviews |
| One review with “More” | `ContrastReviewCard` | Testimonials without a rating |
| A receipt / confirmation people keep or show | `ContrastTicket` + `ContrastTicketHeader`, `ContrastTicketRoute`, `ContrastTicketFacts`, `ContrastTicketLines`, `ContrastTicketCode` | Browsing items (cards) |
| A wide pass with a side stub | `ContrastStubTicket`; ready-made `ContrastPass` / `ContrastPass.today` | — |
| A discount code to copy | `ContrastVoucher` | Prices (price) |
| A QR-style placeholder | `ContrastCodeMark` | Production codes — render a real QR/barcode |
| One chat message | `ContrastChatBubble` (`mine`, `status`, `grouped`, `role`, `attachment`) | Comments under content (list tiles) |
| A date or event in a thread / ready answers / an inbox row | `ContrastChatNote` / `ContrastQuickReplies` / `ContrastConversationTile` | Warnings (notice) / filters (chips) / other lists (list tile) |
| “Someone is typing” | `ContrastTypingIndicator` | Loading |
| The message input | `ContrastChatComposer` (`docked`, `onStop`) | Forms (text field) |

**Primitives (not counted in the 88)**

| Need | Use |
|---|---|
| Any icon | `ContrastIcon` + `ContrastIcons` (`HugeIcons` for one-offs) |
| Status icon, spoken word, stroke | `ContrastStatus.info/success/warning/error` |
| A custom tappable mark | `ContrastTappable` (`focusShape`, `selected`, `semanticLabel`) |
| A focus ring on something you draw | `ContrastFocusRing` / `ContrastFocusHost` (`shape`, `inset`) |
| A frosted surface over scrolling content | `ContrastFrosted` |
| A card that opens its own page / steps of a flow / the pages behind the bottom navigation | `ContrastOpenCard` / `ContrastStepSwitcher` / `ContrastTabSwitcher` |
| A mark of your own that slides between places | `ContrastSpringBuilder` |
| Fields and quiet buttons that always show on what is behind them | `ContrastSurfaceScope` (the canvas is the default; cards, sheets and dialogs set it) |
| Formatting numbers, money, dates, plurals, bidi | `ContrastFormat` |
| Sub-parts | `ContrastFieldError`, `ContrastRadio`, `ContrastSheet`, `ContrastSheetHeader`, `ContrastSheetHandle`, `ContrastTicketMeta`, `ContrastTicketCodeStack` |

Quick disambiguation: **segmented** (2–4 in-place views) vs **tabs** (many/long, swipeable) vs **chips** (filters that combine). **Toast** (done, transient) vs **notice** (persistent, about the page) vs **dialog** (decide now) vs **sheet** (small task in context). **Card** (an item, may hold media and several lines) vs **list tile** (a row in a homogeneous list). **Badge** (count/dot on an icon) vs **tag** (status/metadata on an item).

## 4. Token cheat sheet

Values are from `lib/src/tokens`; full list in [TOKENS.md](references/TOKENS.md).

**Space** (`ContrastSpace`, 4/8 grid): `xxs` 2 (optical nudge only) · `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `lgPlus` 20 · `xl` 24 · `xxl` 32 · `section` 40 · `xxxl` 48 · `huge` 64. Gaps: `gapXs` 4, `gapSm` 8, `gapMd` 12, `gapLg` 16, `gapXl` 24, `gapXxl` 32. `pageInsets` = 16 start/end.
Rhythm: page margin 16 · card and sheet padding 16 · related items 8 · inside compact containers 12 · between groups 24 · between sections 32–40 · dialog padding 24.

**Radius** (`ContrastRadius`, `…All` for `BorderRadius`): `control` = full (pill) · `field` 12 · `container` 12 (notices, options, tables) · `menu` 8 · `card` 20 · `media` 16 · `tooltip` and `toast` 4 · `dialog` 28 · `pressed` 16 (a held button) · `sheet` (28 top corners). Shapes (`ContrastShape`): `pill`, `circle`, `field`, `card`, `container`, `toast`, `dialog`, `menu`, `small`, `pressed`.

**Size** (`ContrastSize`): `minTouch` 48 · `chip` 32, `controlSm` 40 and `iconButton` 40 (drawn size; the hit area stays 48) · `controlMd` 48 (buttons) · `controlLg` 56 (the primary button, fields, search) · `listOneLine` 56 · `topBar` 64 · `navIsland` 72 · `bottomNav` 80 (docked) · `actionBar` 64 · `carousel` 208 · `heroMedia` 320 · `maxContentWidth` 640 · `maxDialogWidth` 560 · `railBreakpoint` 600.
Icons, by the text beside them: `iconXs` 16 (meta, tags) · `iconControl` 18 (in buttons, chips) · `iconSm` 20 (tiles, notices) · `iconMd` 24 (default, nav, fields) · `iconFeature` 28 (empty-state mark) · `iconLg` 32 (dialogs) · `iconXl` 48 (onboarding). Avatars: `avatarXs` 28 · `avatarSm` 32 · `avatarMd` 48 · `avatarLg` 56 · `avatarXl` 72 · `avatarHero` 80.

**Stroke** (`ContrastStroke`): `hairline` 1 (dividers, cards, resting controls) · `selected` 1.5 (what you chose) · `strong` 2 (focused/error, warning, checkbox and radio rings) · `focus` 2 + `focusGap` 2 · `bar` 4 (error notice bar).

**Type** (`context.type`; size/weight; the Material 3 sizes, line height 1.4–1.5):

| Style | Size/weight | Use for |
|---|---|---|
| `displayLarge/Medium/Small` | 57/45/36 · 600 | Hero numbers; onboarding statements (`displaySmall`) |
| `headlineLarge/Medium/Small` | 32/28/24 · 600 | Page titles in content (`headlineMedium`), dialog titles (`headlineSmall`) |
| `titleLarge/Medium/Small` | 22/16/14 · 600 | Top bar, section and sheet titles / card titles (`.emphasized`) / group headers |
| `bodyLarge` | 16 · 400 | Reading text, field values |
| `bodyMedium` | 14 · 400 | Supporting text, subtitles |
| `bodySmall` | 12 · 400 | Captions, row subtitles, helper and error text, metadata |
| `labelLarge/Medium/Small` | 14/12/11 · 500 | Buttons, chips, segments, row titles / tags, nav labels / badge counts, times |

Helpers: `.emphasized` (regular → semibold, anything heavier → bold; instead of colour), `.tabular` (prices, counts, timers). Weights `ContrastWeight.regular/medium/semibold/bold`.

**Colour roles** (`context.colors`; light / dark generated from the same roles):

| Role | Meaning |
|---|---|
| `canvas` | Page background (grey 50 / black) |
| `surface` | Cards, sheets, dialogs, chips (white / grey 900) |
| `surfaceMuted` | The neutral fill on a surface: fields, tonal buttons, tiles. Same grey as the canvas in light, so never on the canvas |
| `surfaceSunken` · `surfaceHover` | Recessed areas · pressed fills |
| `textPrimary` · `textSecondary` · `textDisabled` | Headings and body · supporting text (AA everywhere) · disabled only |
| `borderSubtle` · `borderStrong` · `borderSelected` · `borderDisabled` | Hairlines of cards and labelled controls · outlines that identify a control alone (3:1) · the “this one” outline · disabled outlines |
| `action` / `onAction` · `actionDisabled` / `onActionDisabled` | Primary fill and its content · disabled fill and content |
| `surfaceSelected` / `onSurfaceSelected` | The pale fill of a chosen chip, segment, tab or checkbox, always with a `borderSelected` outline |
| `selected` / `onSelected` | Solid ink for where you are and what is measured; never for a choice |
| `surfaceInverse` / `onSurfaceInverse` | Toasts, tooltips, the island, the action bar |
| `status` | Status icons and strokes (always with words) |
| `focus` · `scrim` · `skeleton` · `shadow` | Focus ring · overlay dim · loading placeholder · floating shadow (none in dark) |

**Motion** (`ContrastMotion`, always via `ContrastMotion.of(context, d)`): `fast` 150ms (press, ticks) · `quick` 200ms (a line collapsing) · `normal` 250ms (segments, tabs, expanding) · `slow` 350ms (sheets, pages, the nav pill) · `loop` 1200ms (typing dots, spinners) · `toast` 3s · `toastWithAction` 5s. Curves `standard`, `enter`, `exit`; `spring` (no bounce) for marks that slide, through `ContrastSpringBuilder`. `ContrastMotion.reduced(context)` tells you reduce motion is on.

**Opacity** (`ContrastOpacity`): focus 0.10 · pressed 0.10 · dragged 0.16 · disabled 0.38 · frosted 0.85 · unavailable 0.45.

## 5. Guardrails: the checker

`dart run contrast:check [paths]` (default `lib`) scans Dart files and prints `file:line:col severity rule: message` plus the fix; `--json` for tools, exit code 1 on errors. With the Contrast Claude Code plugin installed, a hook runs it on every `.dart` file you write or edit and reports findings back to you — fix them before moving on. Rules (error unless marked *warning*):

`material-icon` · `hue-color` · `raw-color` *warning* · `palette-in-ui` · `raw-radius` · `non-directional` · `hard-coded-direction` *warning* · `raw-font` · `raw-spacing` *warning* · `off-scale-spacing` · `raw-gesture` *warning* · `fixed-text-height` · `multiple-primary` *warning* · `material-icon-button` · `raw-duration` *warning* · `raw-curve` *warning* · `material-nav` · `material-segmented` · `material-widget` *warning*.

Each maps to a row in [anti-patterns.md](references/anti-patterns.md). When a rule genuinely does not apply, suppress it with a reason: `// contrast-ignore: rule-id — why` on the line or the line above, or `// contrast-ignore-file: rule-id — why`. Never suppress to make a finding go away. The checker cannot judge hierarchy, states, copy or destructive safety — that is what the checklist below and the `contrast-ui-reviewer` agent are for.

## 6. Review checklist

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
- [ ] `dart run contrast:check lib` reports no errors.

## 7. Workflow

1. Find the closest template or recipe and copy it; pick components from §3.
2. Build with tokens only (§4); data views get all four states.
3. Run `dart run contrast:check` (the hook does it per file) and `flutter analyze`; fix every finding.
4. Pump new screens in a widget test in LTR and RTL at text scale 1 and 2, light and dark.
5. Walk the checklist (§6). For a larger change, ask the `contrast-ui-reviewer` agent (or run `/contrast:audit`).

Commands in the plugin: `/contrast:studio` (see the system in a brand, generate it on a test branch), `/contrast:setup`, `/contrast:screen <type> <Name>`, `/contrast:component <Name>`, `/contrast:audit [path]`, `/contrast:fix [path]`, `/contrast:states <screen>`, `/contrast:rtl [path]`.
