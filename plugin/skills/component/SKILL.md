---
name: component
description: Compose a product component from Contrast primitives following the Contrast contribution rules, with API docs and a widget test.
argument-hint: "<ComponentName> [what it shows / does]"
disable-model-invocation: true
allowed-tools:
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart run contrast:check *)
  - Bash(dart format *)
---

# /contrast:component

Build `$0` — $ARGUMENTS

## 1. Do not build what exists

Check the component picker (§3 of `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/SKILL.md`), `references/COMPONENTS.md` and `references/recipes.md`. If an existing component or recipe covers the need (even with composition), say so, show the composition and stop unless the user still wants a wrapper. Never fork or restyle a Contrast component.

## 2. Compose

- File `lib/widgets/<snake_name>.dart` (or the project's widget folder); a `StatelessWidget` unless it owns ephemeral state.
- Compose Contrast components first (`ContrastCard`, `ContrastListTile`, `ContrastTag`, `ContrastPrice`, `ContrastRating`, `ContrastAvatar` …). Only draw custom marks when nothing fits, then: colours from `context.colors`, text from `context.type`, spacing `ContrastSpace`, radius `ContrastRadius`/`ContrastShape` (pills for controls, rounded rectangles for containers), stroke `ContrastStroke`, sizes `ContrastSize`, motion `ContrastMotion.of`.
- Interaction: a Contrast button/tile/card `onTap`, or `ContrastTappable(semanticLabel:, focusShape:)` for a custom mark — never a bare `GestureDetector`/`InkWell`. ≥ 48dp hit area.
- Selection: a 1.5dp `borderSelected` outline plus a second cue (check, radio, tick); small controls add the `surfaceSelected` fill. Never a solid fill.
- Status: `ContrastStatus` (icon + words), never hue.
- RTL: start/end only; directional icons from `ContrastIcons`; `ContrastFormat.isolate` for codes and Latin names; numbers and money via `ContrastFormat` with `.tabular`.
- Text scaling: no fixed heights around text; `Expanded`/`Flexible`/`Wrap` in rows.
- Strings come in as parameters (no hard-coded copy inside the component).

## 3. Document

A `///` doc comment on the class: what it is (one sentence), **Use for**, **Don’t use for** (name the alternative), the tokens it uses, and an example. Doc each public parameter.

## 4. Test

`test/widgets/<snake_name>_test.dart`: pump in LTR/RTL × text scale 1/2 × light/dark with no exception; semantics (label, button/selected flags) via `tester.getSemantics`; one interaction (tap calls back; keyboard Enter/Space if custom tappable).

## 5. Verify

`dart format`, `dart run contrast:check` on the new file (no findings), `flutter analyze`, `flutter test`. Report the API and where to use it.
