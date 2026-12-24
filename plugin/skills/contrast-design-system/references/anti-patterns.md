# Contrast anti-patterns

The mistakes that make an app stop looking and behaving like Contrast, with the fix. The checker (`dart run contrast:check`) and the plugin hook catch most of them automatically — the rule id is listed where one applies.

| Don’t | Do | Checker rule |
|---|---|---|
| `Icon(Icons.close)` | `ContrastIcon(ContrastIcons.close)`, or `icon: ContrastIcons.close` on a component | `material-icon` |
| `Colors.red` text or a red border for an error | `error:` on the field, `ContrastNotice(status: ContrastStatus.error, …)`, `ContrastToast.show(…, status:)` | `hue-color` |
| `BorderRadius.circular(8)`, `StadiumBorder()` literals | `ContrastRadius.cardAll` / `fieldAll` / `menuAll`, `ContrastShape.pill` | `raw-radius` |
| `GestureDetector(onTap: …)` around a label or icon | `ContrastButton` / `ContrastIconButton`, or `ContrastTappable` for a custom mark | `raw-gesture` |
| `Container(height: 40, child: Text(…))` | No height, or `ConstrainedBox(constraints: BoxConstraints(minHeight: ContrastSize.minTouch))` | `fixed-text-height` |
| `EdgeInsets.only(left: 16)`, `Alignment.centerLeft`, `Positioned(left:)` | `EdgeInsetsDirectional.only(start: ContrastSpace.lg)`, `AlignmentDirectional.centerStart`, `PositionedDirectional(start:)` | `non-directional` |
| `SizedBox(height: 20)`, `EdgeInsets.all(10)` | `ContrastSpace.gapXl`, `EdgeInsets.all(ContrastSpace.md)` (4/8 grid) | `raw-spacing`, `off-scale-spacing` |
| `TextStyle(fontSize: 18, fontWeight: FontWeight.bold)` | `context.type.titleMedium`, `.emphasized` | `raw-font` |
| `Color(0xFF666666)`, `Colors.grey` for secondary text | `context.colors.textSecondary` | `raw-color` |
| Two filled primary buttons side by side | One `primary`; the other `secondary` or `tertiary` | `multiple-primary` |
| `onPressed: isValid ? submit : null` with no explanation | Keep it enabled; on submit show an error notice and field errors | — (reviewer) |
| Selected shown only by a colour change | `selected` fill + `onSelected` content + bold/check (`ContrastChip`, `ContrastSegmentedControl`, `ContrastCard(selected:)`) | — (reviewer) |
| A custom `Row` of icons or Material `BottomNavigationBar` as the bottom bar | `ContrastBottomNav` (island) in a `Scaffold(extendBody: true)` shell | `material-nav` |
| Material `TabBar` / `ToggleButtons` for 2–4 options | `ContrastSegmentedControl` | `material-segmented` |
| `AlertDialog` with “OK” to report success | `ContrastToast.show`; dialogs only to decide, with verb labels | `material-widget` |
| `'\$$price'`, `price.toStringAsFixed(2)`, `'$n items'` | `ContrastFormat.currency(price, 'USD')`, `ContrastFormat.plural(n, 'item')` | — (reviewer) |
| A full-screen spinner for a section that is loading | Skeletons for that section; the rest stays usable | `material-widget` |
| `IconButton(icon: Icon(Icons.more_vert))` | `ContrastIconButton(icon: ContrastIcons.more, semanticLabel: 'More')` | `material-icon-button` |
| `Duration(milliseconds: 250)`, `Curves.easeInOut` | `ContrastMotion.of(context, ContrastMotion.normal)`, `ContrastMotion.standard` | `raw-duration`, `raw-curve` |
| `ContrastPalette.grey500` in a widget | `context.colors.borderStrong` (roles follow light/dark) | `palette-in-ui` |
| `Directionality(textDirection: TextDirection.ltr, …)` around a layout | Let the locale decide; `ContrastFormat.isolate` for codes and Latin names | `hard-coded-direction` |
| `ElevatedButton`, `TextField`, `Card`, `ListTile`, `Switch`, `SnackBar`, `AppBar` … | The Contrast component (`ContrastButton`, `ContrastTextField`, `ContrastCard` …) | `material-widget` |

## What the checker cannot see

The checker is lexical and fast; it cannot judge intent. These need a human or the `contrast-ui-reviewer` agent (`/contrast:audit`):

- **Hierarchy:** one primary action per view (the checker only counts static buttons in one `build`), one `headlineMedium` page title, secondary text in `textSecondary`.
- **States:** every data view has loading (skeleton), empty (next step), error (Try again) and offline (`/contrast:states`).
- **Copy and tone:** sentence case, verbs on buttons (“Save address”, not “OK”), errors that say how to fix them, no blame, no jargon.
- **Destructive safety:** irreversible actions are `destructive`, confirmed with `ContrastDialog.destructive` or undoable with a toast.
- **Selection cues:** selected shown by fill or 2dp rim *and* a second cue (check, bold, thumb icon).
- **Disabled submit:** `onPressed: isValid ? submit : null` — keep it enabled and explain on submit.
- **Formatting:** prices, counts, dates and plurals through `ContrastFormat`.

## Suppressing a finding

When a rule genuinely does not apply, say why next to the code:

```text
// contrast-ignore: hue-color — brand moment on the splash logo only
// contrast-ignore-file: material-widget — wraps a third-party map widget
```

A bare `// contrast-ignore` silences every rule on that line; prefer naming the rule.
