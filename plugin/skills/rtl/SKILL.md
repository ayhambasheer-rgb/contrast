---
name: rtl
description: RTL and Arabic pass over Flutter code — directional layout, bidi isolation, mirroring, Arabic locale and font, numerals, and RTL tests at 200% text.
argument-hint: "[path]"
disable-model-invocation: true
allowed-tools:
  - Bash(dart run contrast:check *)
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart format *)
---

# /contrast:rtl

RTL/Arabic pass over `$ARGUMENTS` (default `lib`). Read `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/references/rtl-arabic.md` first.

1. **Checker:** `dart run contrast:check --json $ARGUMENTS` (default `lib`) and fix every `non-directional` and `hard-coded-direction` finding: `EdgeInsetsDirectional`, `AlignmentDirectional`, `BorderDirectional`, `BorderRadiusDirectional`, `PositionedDirectional`, `TextAlign.start/end`. Keep a pinned `TextDirection.ltr` only around codes or source text, with a `// contrast-ignore: hard-coded-direction — why`.
2. **Search beyond the checker** (Grep): `Row(` children whose order encodes direction (leading icon vs trailing chevron — use `ContrastListTile`/`showChevron`); `Transform.rotate`/`Matrix4` on arrows; `HugeIcons.strokeRounded*Arrow*`/`Chevron*` used directly (wrap in `Transform.flip(flipX: context.isRtl)` or use `ContrastIcons.back/forward/chevronBack/chevronForward`); `textDirection:` parameters; `'\u200E'`/`'\u200F'` hacks.
3. **Bidi:** wrap codes, order numbers, phones, emails, URLs and Latin names interpolated into translatable text in `ContrastFormat.isolate(...)`; money via `ContrastFormat.currency`, dates via `ContrastFormat.date(context, …)`, plurals via `ContrastFormat.plural`.
4. **App level:** `MaterialApp` has `localizationsDelegates: GlobalMaterialLocalizations.delegates` and `supportedLocales` with `Locale('ar')`; an Arabic-capable font through `ContrastTypography.withFamily(family, fallback: [...])` declared in `pubspec.yaml`; no lowered `height`, no all caps or italics for Arabic; decide Western vs Arabic-Indic digits once and apply everywhere.
5. **Tests:** for each screen touched, a widget test with `locale: Locale('ar')` at text scale 2.0 in light and dark that expects no exception (no overflow) and that directional icons point the right way where it matters.
6. **Verify:** `dart format`, checker clean for `non-directional`/`hard-coded-direction`, `flutter analyze`, `flutter test`. Report changes by category and anything that needs translation or a product decision (digits, font licence).
