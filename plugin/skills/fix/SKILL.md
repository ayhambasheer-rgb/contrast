---
name: fix
description: Fix Contrast checker findings — run dart run contrast:check, apply the Contrast token or component for each finding, and re-run until clean.
argument-hint: "[path]"
disable-model-invocation: true
allowed-tools:
  - Bash(dart run contrast:check *)
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart format *)
---

# /contrast:fix

Fix findings in `$ARGUMENTS` (default `lib`).

1. Run `dart run contrast:check --json $ARGUMENTS` (default `lib`) from the project root.
2. Fix errors first, then warnings, file by file. Use the `fix` field of each finding and `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/references/anti-patterns.md`:
   - `material-icon` → `ContrastIcon(ContrastIcons.x)` / component `icon:`; find the closest glyph in `ContrastIcons` (or `HugeIcons.strokeRounded…`).
   - `hue-color` / `raw-color` / `palette-in-ui` → a `context.colors` role; status colour → `ContrastStatus` + words (`ContrastNotice`, `ContrastTag(status:)`, field `error:`).
   - `raw-radius` → `ContrastRadius.*All` / `ContrastShape.*`; `non-directional` → `…Directional`, start/end; `hard-coded-direction` → remove, or `ContrastFormat.isolate` for codes.
   - `raw-font` → a `context.type` style (+ `.emphasized`); `raw-spacing` → the named token; `off-scale-spacing` → the nearest token, checking the rhythm (8 related, 16 page/card, 24 groups, 32 sections).
   - `raw-gesture` → the Contrast component or `ContrastTappable(semanticLabel:, focusShape:)`; `material-icon-button` → `ContrastIconButton(semanticLabel:)`.
   - `fixed-text-height` → drop the height or use `minHeight`.
   - `multiple-primary` → keep the main action primary, others `secondary`/`tertiary` (check the screen's intent).
   - `raw-duration` / `raw-curve` → `ContrastMotion.of(context, ContrastMotion.fast/normal/slow)` and `ContrastMotion.standard/enter/exit` (leave timeouts and debounces that are not motion; suppress them with a reason).
   - `material-nav` → the island shell (`references/templates.md › App shell`); `material-segmented` → `ContrastSegmentedControl` (2–4 options) or `ContrastTabBar`; `material-widget` → the named Contrast component, keeping behaviour.
3. Preserve behaviour: callbacks, state, keys and tests keep working. Do not change copy except to fix tone the finding is about.
4. Suppress only when a rule truly does not apply, with a reason: `// contrast-ignore: rule-id — why`.
5. Re-run the checker until it reports no errors (and no warnings in files you touched), then `dart format`, `flutter analyze`, `flutter test`.
6. Report: findings before → after by rule, files changed, any suppressions with their reasons, anything left for a human decision.
