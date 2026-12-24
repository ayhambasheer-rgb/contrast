---
name: states
description: Add the missing loading, empty, error and offline states to a Flutter screen with Contrast skeletons, empty states, notices and retry, plus tests for each state.
argument-hint: "<screen file or class name>"
disable-model-invocation: true
allowed-tools:
  - Bash(flutter analyze *)
  - Bash(flutter test *)
  - Bash(dart run contrast:check *)
  - Bash(dart format *)
---

# /contrast:states

Screen: `$ARGUMENTS` (find the file if a class name was given).

Read `${CLAUDE_PLUGIN_ROOT}/skills/contrast-design-system/references/recipes.md` — *Loading, empty, error and offline*, *Pull-to-refresh with a skeleton first load* and *Infinite list with a loading footer* — and the matching screen template in `references/templates.md`.

1. **Inventory.** List every data view on the screen (lists, grids, detail bodies, counts, images that load) and which of the four states each has today.
2. **Model the state** with an enum or sealed class (`loading`, `ready`, `empty`, `error`, `offline`) driven by the screen's data source; keep the last good data so offline can show it.
3. **Add each missing state:**
   - **Loading:** `ContrastSkeleton` shaped like the content (rows, cards, `ContrastSkeleton.circle` for avatars) — not a full-screen spinner; show nothing for waits under ~300ms; `ContrastSpinner` only inside a control or a footer.
   - **Empty:** `ContrastEmptyState(title:, message:, actionLabel:, onAction:)` that tells the next step (“Browse products”), not “No data”. Distinguish *no results for a filter* (offer to clear filters) from *nothing yet*.
   - **Error:** `ContrastEmptyState(kind: ContrastEmptyKind.error, …, actionLabel: 'Try again', onAction: retry)`; copy says what happened and that data is safe; never a raw exception.
   - **Offline:** with cached content, keep it and put `ContrastNotice(status: ContrastStatus.warning, …)` above it; without, `ContrastEmptyState(kind: ContrastEmptyKind.offline, actionLabel: 'Retry')`.
   - Pull-to-refresh and pagination failures: a toast or inline row, not a page replacement.
   - Changing counts and status text in `Semantics(liveRegion: true)`.
4. **Test** each state: pump with a fake data source per state (LTR and RTL, text scale 2), assert the key text, tap retry and assert the loader ran again.
5. **Verify:** `dart format`, `dart run contrast:check` on the file, `flutter analyze`, `flutter test`. Report the before/after state table.
