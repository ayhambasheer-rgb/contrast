---
name: audit
description: Audit Flutter UI against Contrast — run the guardrail checker, have the contrast-ui-reviewer agent review the screens, and produce a prioritised report with fixes. Read-only.
argument-hint: "[path]"
disable-model-invocation: true
allowed-tools:
  - Bash(dart run contrast:check *)
  - Bash(flutter analyze *)
---

# /contrast:audit

Audit `$ARGUMENTS` (default `lib`). Do not edit files.

1. **Checker.** Run `dart run contrast:check --json $ARGUMENTS` (default path `lib`) from the project root. If the command is unavailable (old Contrast or not a Contrast app), say so and continue with the review only. Count findings by rule and severity.
2. **Review.** Delegate to the `contrast-ui-reviewer` agent (plugin agent `contrast:contrast-ui-reviewer`) with the path and the list of screen files (files that build a `Scaffold`, or live under `screens/`, `pages/`, `features/`). For many screens, split them across up to three reviewer runs in parallel. Pass the checker summary so it does not repeat lexical findings.
3. **Report.** Merge both into one report, most important first:
   - **P0 — blocks users:** accessibility (missing labels, < 48dp targets, text that clips at 200%), RTL breakage, destructive actions without confirm/undo, missing error/offline states, hue used for status.
   - **P1 — inconsistent with Contrast:** Material widgets/icons, raw tokens, more than one primary action, wrong component for the job, copy and tone.
   - **P2 — polish:** spacing rhythm, warnings, naming, small copy edits.

   For each finding: `file:line`, what is wrong, why it matters (one line), and the fix as a concrete Contrast change (component, token or code). Group repeated checker findings (`raw-spacing ×14 in lib/screens/home.dart`) instead of listing each.
4. End with totals (checker errors/warnings, reviewer findings by priority), a score per area (hierarchy, states, copy, accessibility, RTL, tokens, navigation) and the next step: `/contrast:fix <path>` for checker findings, `/contrast:states <screen>` for missing states, `/contrast:rtl` for RTL.
