---
name: screen
description: Generate a Flutter screen from a Contrast template (home, list, detail, form, settings, checkout, sign-in, onboarding, search, profile, chat, empty) with loading, empty, error and offline states and a widget test.
argument-hint: "<type> <ScreenName> [notes]"
disable-model-invocation: true
allowed-tools:
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart run contrast:check *)
  - Bash(dart format *)
---

# /contrast:screen

Arguments: type `$0`, name `$1`, notes: $ARGUMENTS

## 1. Pick the template

Read `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/references/templates.md` and copy the section that matches the type:

| Type | Template section |
|---|---|
| `home` (feed, dashboard) | Home / feed |
| `list` (orders, results, inbox) | List (search, filter, count, states) |
| `detail` (product, item, booking) | Detail |
| `form` (address, profile edit, create) | Form |
| `settings` | Settings |
| `checkout` (cart, payment) | Checkout |
| `sign-in` (login, sign-up, OTP entry) | Sign-in (with errors) |
| `onboarding` | Onboarding |
| `search` | Search results |
| `profile` (account) | Profile |
| `chat` (messages, support) | Chat |
| `empty` (first run of a section) | Empty first-run |

If the type is missing or unknown, list these types and ask. Also read `references/recipes.md › Loading, empty, error and offline` and any recipe the notes call for (filters sheet, segmented control, reviews, tickets, infinite list, pull-to-refresh, permission prompt, destructive confirm/undo).

## 2. Write the screen

- File: follow the project's structure (look for `lib/screens/`, `lib/features/<x>/`, `lib/pages/`); default `lib/screens/<snake_name>_screen.dart`. Class `<Name>Screen`.
- Keep the template's structure, components and spacing exactly; rename and replace sample data with a small typed model and a constructor-injected data source (a `Future`/`Stream` or callback) so the screen is testable. No business logic in widgets.
- **Every data view has four states:** loading (`ContrastSkeleton` in the layout's shape), empty (`ContrastEmptyState` with the next step), error (`ContrastEmptyState(kind: error)` with “Try again”), offline (`ContrastEmptyState(kind: offline)`, or an offline `ContrastNotice` above cached content). Forms and sign-in show field errors plus an error notice on submit; never disable submit to signal invalid input.
- One primary action; ≤ 2 top-bar actions; drilled-in pages use `ContrastTopBar(onBack:)`; task pages that end in `ContrastActionFooter` hide the island.
- Copy: sentence case, verbs on buttons, errors that say how to fix them. Strings stay plain literals unless the project uses `intl`/ARB — then add keys.
- If the app has an island shell and the screen is a top-level section, wire it into the destinations (≤ 5).

## 3. Test

Create `test/<same path>/<snake_name>_screen_test.dart`: pump the screen inside `MaterialApp(theme: ContrastTheme.material(ContrastTheme.light), darkTheme: …, localizationsDelegates: GlobalMaterialLocalizations.delegates, supportedLocales: [en, ar])` for each state, in LTR and RTL (`locale: Locale('ar')`), at text scale 1 and 2 (`MediaQuery(data: …copyWith(textScaler: TextScaler.linear(2)))`), light and dark; expect no exception (`tester.takeException()` is null) and the key text for each state. Add one interaction test (retry calls the loader, submit shows errors, etc.).

## 4. Verify

`dart format`, `dart run contrast:check <file>` (no findings), `flutter analyze` (clean), `flutter test <test file>` (passes). Report the files created and how to navigate to the screen.
