---
name: setup
description: Set up the Contrast design system in a Flutter app — dependency, localizations, ContrastTheme light/dark, Arabic/RTL locales, an island app shell, then a clean checker run.
argument-hint: "[app-directory]"
disable-model-invocation: true
allowed-tools:
  - Bash(flutter pub get)
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart run contrast:check *)
  - Bash(dart format *)
---

# /contrast:setup

Set up Contrast in the Flutter app at `$ARGUMENTS` (default: the current project). Follow the `contrast-design-system` skill; its core is at `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/SKILL.md`.

## 0. Find or create the app

- Find the nearest `pubspec.yaml` with `flutter: sdk: flutter`. If there is none and the directory is empty or the user wants a new app, offer the starter: copy `${CLAUDE_PLUGIN_ROOT}/templates/starter_app/` (its `lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`) into the directory, rename `name:` in `pubspec.yaml` to the folder name in snake_case and fix the `package:` imports in `test/`, then run `flutter create --platforms=android,ios .` there to add the platform folders (it keeps existing files). Then skip to step 5.
- If `package:contrast` is already a dependency, check each step below and only do what is missing.

## 1. Dependencies

Add to `pubspec.yaml` (keep existing entries; keep the file's formatting):

```yaml
dependencies:
  contrast:
    git:
      url: https://github.com/ayhambasheer-rgb/contrast.git
      ref: 88d805ca198c58e8fb1642211a8528115f5e88b8  # 2.1.0; use main for unreleased changes
  flutter_localizations:
    sdk: flutter
```

Contrast needs Flutter ≥ 3.35 / Dart ≥ 3.8 — check `environment: sdk:` and raise the lower bound to `^3.8.0` if it is lower. Run `flutter pub get`. If the fetch fails on a private fork, tell the user to set up Git credentials (`gh auth setup-git`, a credential helper, or an SSH URL).

## 2. Theme and locales

In the `MaterialApp` (usually `lib/main.dart`), without losing existing routes or providers:

- `theme: ContrastTheme.material(ContrastTheme.light)` and `darkTheme: ContrastTheme.material(ContrastTheme.dark)`; remove `ColorScheme.fromSeed`, `useMaterial3`, custom `ThemeData` colours and text themes (move a product font to `ContrastTypography.withFamily`).
- `localizationsDelegates: GlobalMaterialLocalizations.delegates` (merge with existing delegates) and `supportedLocales` including `Locale('en')` and `Locale('ar')` (plus the app's own locales).
- `import 'package:contrast/contrast.dart';` and `import 'package:flutter_localizations/flutter_localizations.dart';`.

## 3. App shell

If the app has 3–5 top-level sections (or a Material `BottomNavigationBar` / `NavigationBar`), replace them with the island shell from `references/templates.md › App shell`: one `Scaffold(extendBody: true, body: IndexedStack(...), bottomNavigationBar: ContrastBottomNav(...))`, `ContrastIcons` for destinations. Make each tab's scroll view clear the island (no explicit `padding:` on a `ListView`, or `SliverSafeArea(top: false)`). If the app has a single screen, leave navigation alone.

## 4. Guardrails

- Add to `analysis_options.yaml` a comment pointing at the checker, e.g. `# Design-system rules: dart run contrast:check lib (see package:contrast)`.
- Offer a CI step: `dart run contrast:check lib` after `flutter analyze` (the Contrast README has a GitHub Actions example).

## 5. Verify

1. `dart format .`
2. `dart run contrast:check lib` — fix every error; fix warnings in code you touched.
3. `flutter analyze` — clean.
4. `flutter test` — if there is no widget test, add `test/app_test.dart` that pumps the app in light and Arabic (`locale: Locale('ar')`) and expects no exception.

Finish with a short report: what changed (files), the checker result before → after, and next steps (`/contrast:studio` for the brand, `/contrast:screen home Home`, `/contrast:audit`).
