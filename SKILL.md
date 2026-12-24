---
name: contrast-design-system
description: Build Flutter mobile UI with the Contrast design system — a monotone (black, white, neutral grey), Material 3, RTL-ready, WCAG AA baseline. Use when creating or reviewing Flutter screens, components or themes in a project that depends on the `contrast` package, when asked to apply "Contrast" to an app, or when a product needs a neutral, product-agnostic design system to start from.
---

# Contrast design system

Contrast is a Flutter package (`package:contrast`) with tokens, a Material 3 theme, foundations and 64 components. Everything is monotone: hierarchy by weight and space, state by fill and stroke, status by icon and words — never by hue. Single-line controls are pills; containers are rounded rectangles. Icons are Hugeicons stroke-rounded via `ContrastIcons` / `ContrastIcon`.

Docs in this repo (read the relevant one before building):

- `docs/GUIDELINES.md` — rules for every component and pattern (one rule per line, Do / Don’t).
- `docs/TOKENS.md` — every token and value.
- `docs/COMPONENTS.md` — component inventory and API summary.
- `example/` — a runnable gallery of every component and pattern.

## 1. Add the package

```yaml
# pubspec.yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: v1.1.0        # or main
  flutter_localizations:
    sdk: flutter
```

For a local checkout use `contrast: { path: ../contrast }`. Then `flutter pub get`.

## 2. Wrap the app

```dart
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

MaterialApp(
  theme: ContrastTheme.material(ContrastTheme.light),
  darkTheme: ContrastTheme.material(ContrastTheme.dark),
  themeMode: ThemeMode.system,
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: const [Locale('en'), Locale('ar')],
  home: const HomeScreen(),
);
```

Read the theme in widgets with `context.colors` (roles), `context.type` (type scale) and `context.isRtl`. Product font: `ContrastTheme.light.copyWith(typography: ContrastTypography.withFamily('Inter'))`.

## 3. Rules you must follow

1. **Tokens only.** Spacing `ContrastSpace.*` (and `gapSm`…), radius `ContrastRadius.*`, stroke `ContrastStroke.*`, size `ContrastSize.*`, motion `ContrastMotion.*`, opacity `ContrastOpacity.*`, colour `context.colors.*`, text `context.type.*`. No numeric or `Color(0x…)` literals where a token exists.
2. **Monotone.** Never introduce a hue. Never read `ContrastPalette` in UI code; read roles.
3. **Status is never colour.** Use `ContrastStatus` (icon + words + stroke weight) with `ContrastNotice`, `ContrastToast.show`, `ContrastTag`, field `error:`. Write the status as a sentence.
4. **Selected / active** = solid `selected` fill with `onSelected` content, or a 2dp `borderSelected` outline. Binary state also shows a check or bold label.
5. **48dp targets.** Every tappable thing has a hit area ≥ 48×48. Custom tappables use `ContrastTappable` (gives focus ring, Enter/Space, semantics).
6. **Labelled.** Icon-only controls pass `semanticLabel`; images have alt text or are excluded; headings are marked.
7. **RTL-ready.** Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`, start/end — never left/right for content. Use `ContrastFormat.isolate` for numbers, codes and Latin names inside RTL text.
8. **Text scaling.** Layouts must work at 200%: no fixed heights around text, wrap rows, let pages scroll.
9. **Reduce motion.** Wrap durations in `ContrastMotion.of(context, d)`.
10. **Components first.** Use a Contrast component before writing a custom widget; compose before you customise; never fork a component to restyle it.
11. **One primary action per view.** Secondary for alternatives, tertiary for inline, destructive (always confirmed) for irreversible.
12. **Icons: `ContrastIcons` + `ContrastIcon` only.** Pass `ContrastIcons.x` to a component's `icon:`; draw standalone icons with `ContrastIcon(ContrastIcons.x, size: ContrastSize.iconSm)`. **Never** use Material `Icon(...)` / `Icons.*`. Missing glyph? `ContrastIcon(HugeIcons.strokeRoundedX)`, and promote it to `ContrastIcons` once used twice. Directional icons mirror in RTL automatically.
13. **Shapes from tokens.** Controls are pills (`ContrastShape.pill`, `ContrastRadius.controlAll`); containers use `ContrastRadius.card` / `field` / `container` / `dialog` / `menu`. Never `BorderRadius.circular(n)`; pass the control's shape to `ContrastTappable.focusShape` so the focus ring follows it.
14. **Navigation:** `ContrastBottomNav` is a floating island by default — put it in `Scaffold(bottomNavigationBar:)` with `extendBody: true`. Use `style: ContrastNavStyle.docked` only when content must not run under it. Headers are `ContrastTopBar` (title form) or `ContrastTopBar.home`; top-bar actions use `ContrastIconButtonVariant.surface`, at most two.
15. **Check GUIDELINES.md** for the component or pattern you are building before you write it.

## 4. Recipes

### Form with validation

```dart
final _email = TextEditingController();
bool _submitted = false;
String? get _emailError =>
    _submitted && !_email.text.contains('@') ? 'Enter an email address like name@example.com.' : null;

Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
  if (_emailError != null) ...[
    const ContrastNotice(status: ContrastStatus.error, title: 'Fix 1 error to continue',
        message: 'Each field below says what to change.'),
    ContrastSpace.gapLg,
  ],
  ContrastTextField(label: 'Email', controller: _email, hint: 'name@example.com',
      keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email],
      error: _emailError, onChanged: (_) => setState(() {})),
  ContrastSpace.gapXl,
  ContrastButton(label: 'Create account', expand: true, size: ContrastButtonSize.large,
      onPressed: () => setState(() => _submitted = true)),
]);
```

Validate on submit, then live. Keep the button enabled. Mark optional fields, not required ones.

### List screen (search, filter, states)

```dart
Scaffold(
  extendBody: true, // the island floats over the list; ListView pads for it
  appBar: const ContrastTopBar(title: 'Orders'),
  body: ListView(padding: ContrastSpace.pageInsets, children: [
    ContrastSpace.gapLg,
    ContrastSearchField(hint: 'Search orders', onChanged: _search),
    ContrastSpace.gapSm,
    Wrap(spacing: ContrastSpace.sm, children: [
      ContrastChip(label: 'Open', selected: _open, onSelected: (v) => setState(() => _open = v)),
    ]),
    Text(ContrastFormat.plural(results.length, 'result'), style: context.type.labelMedium),
    if (loading) ...List.generate(3, (_) => const ContrastSkeleton(height: ContrastSize.controlMd))
    else if (results.isEmpty)
      ContrastEmptyState(kind: ContrastEmptyKind.noResults, title: 'No orders found',
          message: 'Try another word or clear the filters.', actionLabel: 'Clear filters', onAction: _clear)
    else
      for (final o in results)
        ContrastListTile(title: o.title, subtitle: ContrastFormat.date(context, o.date),
            trailing: Text(ContrastFormat.currency(o.total, 'USD')), showChevron: true, onTap: () => _open(o)),
  ]),
  bottomNavigationBar: ContrastBottomNav(destinations: _destinations, selectedIndex: 1, onSelected: _go),
);
```

### Detail screen

```dart
Scaffold(
  appBar: ContrastTopBar(title: 'Order #1042', actions: [
    ContrastIconButton(icon: ContrastIcons.share, semanticLabel: 'Share',
        variant: ContrastIconButtonVariant.surface, onPressed: _share),
    ContrastMenu(variant: ContrastIconButtonVariant.surface, items: [
      ContrastMenuItem(label: 'Edit', icon: ContrastIcons.edit, onSelected: _edit),
      ContrastMenuItem(label: 'Cancel order', destructive: true, onSelected: _confirmCancel),
    ]),
  ]),
  body: ListView(padding: const EdgeInsets.all(ContrastSpace.lg), children: [
    const ContrastTag(label: 'Shipped', status: ContrastStatus.success),
    ContrastSpace.gapMd,
    Text('Desk lamp', style: context.type.headlineSmall),
    const ContrastSectionHeader(title: 'Delivery'),
    const ContrastCard(child: Text('Arrives Tuesday')),
  ]),
  bottomNavigationBar: SafeArea(child: Padding(padding: const EdgeInsets.all(ContrastSpace.lg),
      child: ContrastButton(label: 'Track parcel', expand: true, size: ContrastButtonSize.large, onPressed: _track))),
);
```

### Settings

```dart
ContrastCard(padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.lg), child: Column(children: [
  ContrastSwitch(label: 'Notifications', value: _push, onChanged: (v) => setState(() => _push = v)),
  ContrastListTile(title: 'Language', leadingIcon: ContrastIcons.language,
      trailing: const Text('English'), showChevron: true, onTap: _language),
  const ContrastDivider(),
  ContrastListTile(title: 'Delete account', destructive: true, onTap: _confirmDelete),
]));
```

### Empty, error and offline states

```dart
const ContrastEmptyState(title: 'No messages yet', message: 'Messages from sellers appear here.');
ContrastEmptyState(kind: ContrastEmptyKind.error, title: 'Could not load messages',
    message: 'Your data is safe. Try again in a moment.', actionLabel: 'Try again', onAction: _reload);
ContrastEmptyState(kind: ContrastEmptyKind.offline, title: 'You are offline',
    message: 'Connect to the internet to see new messages.', actionLabel: 'Retry', onAction: _reload);
```

### App shell with the island and a frosted header

```dart
Scaffold(
  extendBody: true,
  body: CustomScrollView(slivers: [
    ContrastSliverHeader(title: 'Explore', revealTitle: true, actions: [
      ContrastIconButton(icon: ContrastIcons.search, semanticLabel: 'Search',
          variant: ContrastIconButtonVariant.surface, onPressed: _search),
    ]),
    SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.all(ContrastSpace.lg),
        child: ContrastCarousel(count: slides.length, itemBuilder: (c, i) => SlideImage(slides[i])))),
    SliverPadding(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom), // clears the island
      sliver: SliverList.list(children: [...]),
    ),
  ]),
  bottomNavigationBar: ContrastBottomNav(destinations: _destinations, selectedIndex: 0, onSelected: _go),
);
```

### Segmented switch (the "tabs" of Contrast)

```dart
ContrastSegmentedControl<int>(
  selected: _view,
  onChanged: (v) => setState(() => _view = v),
  segments: const [ContrastOption(value: 0, label: 'Upcoming'), ContrastOption(value: 1, label: 'Past')],
);
```

### Bottom sheet with a sticky action

```dart
ContrastBottomSheet.show<void>(context, title: 'Filters',
    actions: [ContrastButton(label: 'Show 24 results', onPressed: () => Navigator.pop(context))],
    child: Column(children: [/* chips, radios, fields */]));
```

### Reviews

```dart
const ContrastRatingSummary(average: 4.6, count: 1204, distribution: [0.72, 0.17, 0.06, 0.03, 0.02]);
ContrastReviewCard(name: r.author, date: ContrastFormat.date(context, r.date), rating: r.stars, text: r.body);
ContrastRatingInput(value: _stars, onChanged: (v) => setState(() => _stars = v));
```

### Ticket, pass and voucher

```dart
ContrastTicket(
  top: Column(children: [
    const ContrastTicketHeader(title: 'Order #1042', status: 'Confirmed'),
    ContrastSpace.gapLg,
    const ContrastTicketRoute(from: 'Warehouse', to: 'Home', middle: '1 day'),
    ContrastSpace.gapLg,
    const ContrastTicketFacts(facts: [('Items', '3'), ('Total', '120.00')]),
  ]),
  stub: const ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show this at pickup'),
);
ContrastPass(title: 'Design conference', status: 'Confirmed', code: 'DC-2027',
    details: const [(ContrastIcons.calendar, 'Jan 5, 09:00'), (ContrastIcons.location, 'Hall B')]);
```

### Messaging

```dart
ListView(children: [
  for (final m in messages) ContrastChatBubble(text: m.text, mine: m.mine, time: m.time, author: m.author),
  if (typing) const ContrastTypingIndicator(label: 'Alex is typing…'),
]);
ContrastChatComposer(onSend: _send, onAttach: _attach);
```

### Checkout footer

```dart
Scaffold(
  bottomNavigationBar: ContrastActionFooter(totalLabel: 'Total',
      total: ContrastFormat.currency(120, 'USD'), actionLabel: 'Pay now', onAction: _pay),
  body: ...,
);
```

### Confirm a destructive action

```dart
final ok = await ContrastDialog.destructive(context,
    title: 'Delete this address?', message: 'This cannot be undone.', confirmLabel: 'Delete address');
if (ok) ContrastToast.show(context, 'Address deleted', status: ContrastStatus.success);
```

Prefer Undo (`ContrastToast.show(..., actionLabel: 'Undo', onAction: _restore)`) when the action is reversible.

## 5. Review checklist

Before you hand work back, check every item:

- [ ] No `Color(0x…)`, `Colors.*` hue, raw padding numbers, raw font sizes, raw radii or `ContrastPalette` reads in UI code.
- [ ] No Material `Icon`/`Icons.*`; every icon is `ContrastIcons` via `ContrastIcon` or a component `icon:`.
- [ ] Controls are pills, containers rounded rectangles; custom focus rings follow the shape.
- [ ] Phone shells use the floating island with `extendBody: true`, and nothing hides behind it.
- [ ] Status shown with `ContrastStatus` (icon + words), never colour; errors say how to fix.
- [ ] One primary button per view; destructive actions confirmed or undoable.
- [ ] Every interactive element ≥ 48dp and has an accessible name; icon buttons have `semanticLabel`.
- [ ] Directional insets/alignments only; checked in RTL (`Directionality(textDirection: TextDirection.rtl)`).
- [ ] Works at 200% text scale without overflow or truncation of meaning.
- [ ] Works in light and dark (`ContrastTheme.dark`).
- [ ] Loading, empty, error and offline states exist for every data view.
- [ ] Numbers, prices and dates go through `ContrastFormat`; prices use tabular figures.
- [ ] Animations use `ContrastMotion.of`.
- [ ] Used existing components; any new custom widget uses `ContrastTappable`/`ContrastFocusRing` for interaction.
- [ ] `flutter analyze` clean, `dart format` clean, widget tests for new UI pass.

## 6. Extending

Products add identity through a font (`ContrastTypography.withFamily`), neutral role tweaks (`ContrastColors.copyWith`) and a separate brand `ThemeExtension` for brand moments only. Selection, focus, status and disabled always stay on Contrast roles. See GUIDELINES.md › Theming & extending.
