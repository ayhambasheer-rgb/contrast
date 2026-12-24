# Contrast components

The inventory of everything in `package:contrast/contrast.dart`. Each entry lists the widget, its key API and when to use it. Full API docs (purpose, use for / don’t use for, anatomy, states, tokens) are on every public class; usage rules are in [GUIDELINES.md](GUIDELINES.md#components).

All components:

- read colour roles and type from the theme (`context.colors`, `context.type`) — no literals;
- keep every hit area at 48dp or larger;
- mirror in right-to-left (directional insets, mirrored chevrons);
- render without overflow at 200% text scale (tested in LTR and RTL);
- express state by fill/stroke and status by icon + words, never colour.

**36 components** plus 3 foundation primitives.

## Foundations

| Widget / API | Key API | Use for |
|---|---|---|
| `ContrastTappable` | `child`, `onTap`, `semanticLabel`, `selected`, `focusShape`, `focusNode` | Custom tappable marks (tiles, swatches, calendar cells): pressed, hover, focus ring, Enter/Space, disabled, button semantics. |
| `ContrastFocusRing` | `visible`, `shape`, `child` | Drawing the 2dp inverse-colour focus ring with a 2dp gap on a custom control. |
| `ContrastFocusHost` | `builder(context, node)`, `shape`, `focusNode` | Giving a Material control the Contrast focus ring (used by buttons and cards). |
| `ContrastIcons` | `back`, `close`, `delete`, `error`, … (`all`) | Every icon, named by meaning. |
| `ContrastStatus` | `info`, `success`, `warning`, `error`; `.icon`, `.label`, `.isStrong` | Status for notices, toasts, tags, field errors. |
| `ContrastFormat` | `number`, `currency`, `compact`, `badgeCount`, `percent`, `date`, `longDate`, `time`, `isoDate`, `relative`, `plural`, `isolate` | Formatting data for people. |

## Actions

| Component | Key API | Use for |
|---|---|---|
| `ContrastButton` | `label`, `onPressed`, `variant` (`primary`/`secondary`/`tertiary`/`destructive`), `size` (`small`/`medium`/`large`), `icon`, `trailingIcon`, `loading`, `expand`, `semanticLabel` | Labelled actions. One primary per view. |
| `ContrastIconButton` | `icon`, `semanticLabel` (required), `onPressed`, `variant` (`standard`/`filled`/`outlined`), `selected`, `selectedIcon` | Well-known icon-only actions and toggles. |

## Inputs & selection

| Component | Key API | Use for |
|---|---|---|
| `ContrastTextField` | `label`, `controller`/`initialValue`, `hint`, `helper`, `error`, `prefixIcon`, `suffix`, `optional`, `obscure`, `enabled`, `readOnly`, `maxLines`, `maxLength`, `keyboardType`, `textInputAction`, `autofillHints`, `inputFormatters`, `onChanged`, `onSubmitted` | Free text, numbers, email, passwords. |
| `ContrastFieldError` | `message` | The icon + bold error line (used by fields; reuse for custom inputs). |
| `ContrastSearchField` | `hint`, `controller`, `onChanged`, `onSubmitted`, `autofocus`, `enabled` | Searching and filtering lists. |
| `ContrastCheckbox` | `label`, `value`, `onChanged`, `description`, `tristate`, `error` | Independent on/off choices, consent. |
| `ContrastRadioGroup<T>` | `options` (`ContrastOption<T>`), `value`, `onChanged`, `label` | One of 2–6 visible options. |
| `ContrastSwitch` | `label`, `value`, `onChanged`, `description` | Settings that apply immediately. |
| `ContrastChip` | `label`, `kind` (`filter`/`choice`/`input`), `selected`, `onSelected`, `onDeleted`, `icon` | Filters, compact choice, entered values. |
| `ContrastSegmentedControl<T>` | `segments` (`ContrastOption<T>`), `selected`, `onChanged`, `expand` | Switching a view or mode in place. |
| `ContrastQuantityStepper` | `value`, `onChanged`, `semanticLabel`, `min`, `max`, `step` | Small integer quantities. |
| `ContrastSlider` | `label`, `value`, `onChanged`, `min`, `max`, `divisions`, `format` | Approximate values in a range. |
| `ContrastDateField` | `label`, `value`, `onChanged`, `first`, `last`, `hint`, `helper`, `error`, `optional` | Dates where a calendar helps. |
| `ContrastDatePicker.show` | `context`, `initial`, `first`, `last`, `helpText` → `Future<DateTime?>` | Opening the themed calendar directly. |

## Containers & content

| Component | Key API | Use for |
|---|---|---|
| `ContrastCard` | `child`, `onTap`, `variant` (`outlined`/`filled`), `selected`, `padding`, `semanticLabel` | One item in a collection, a group of facts. |
| `ContrastListTile` | `title`, `subtitle`, `leading`/`leadingIcon`, `trailing`, `onTap`, `selected`, `enabled`, `showChevron`, `destructive` | Rows in lists, settings, menus. |
| `ContrastDivider` | `indent`, `label` | Separating groups; “or” separators. |
| `ContrastSectionHeader` | `title`, `subtitle`, `actionLabel`, `onAction` | Titling a group (announced as a heading). |
| `ContrastBadge` | `child`, `semanticLabel`, `count`, `max`, `show` | Unread counts and “new” dots. |
| `ContrastTag` | `label`, `variant` (`neutral`/`outline`/`strong`), `status`, `icon` | Static metadata and item status. |
| `ContrastAvatar` | `name`, `image`, `size`; `initialsOf(name)` | People and organisations. |
| `ContrastTable` | `columns` (`ContrastColumn(label, numeric:, tooltip:)`), `rows` (`ContrastDataRow(cells:, selected:, onSelectChanged:)`), `sortColumnIndex`, `sortAscending`, `onSort` | Comparing records across attributes. |

## Feedback & overlays

| Component | Key API | Use for |
|---|---|---|
| `ContrastNotice` | `message`, `status`, `title`, `actionLabel`, `onAction`, `onDismiss` | Persistent inline messages (banner). |
| `ContrastToast.show` | `context`, `message`, `status`, `actionLabel`, `onAction`, `duration` | Transient confirmation (SnackBar), with Undo. |
| `ContrastDialog` | `title`, `message`, `content`, `actions`, `icon`; `ContrastDialog.confirm(...)`, `ContrastDialog.destructive(...)` → `Future<bool>` | Decisions that block the task; destructive confirmation. |
| `ContrastBottomSheet.show<T>` | `context`, `title`, `child`, `actions` → `Future<T?>` | Short sub-tasks in context. |
| `ContrastSheet` | `title`, `child`, `actions` | The sheet body layout, embeddable. |
| `ContrastProgressBar` | `value` (null = indeterminate), `label` | Measurable or long-running progress. |
| `ContrastSpinner` | `size`, `semanticLabel` | Short unknown waits. |
| `ContrastSkeleton` | `width`, `height`, `radius`; `.circle(size:)` | First loads of known layouts. |
| `ContrastEmptyState` | `title`, `message`, `kind` (`empty`/`error`/`offline`/`noResults`), `icon`, `actionLabel`, `onAction` | Empty, error, offline and no-results screens. |
| `ContrastTooltip` | `message`, `child` | Naming icon-only controls. |

## Navigation

| Component | Key API | Use for |
|---|---|---|
| `ContrastTopBar` | `title`, `actions`, `leading`, `bottom`, `centerTitle` | Every page’s title, back and actions. |
| `ContrastTabBar` | `labels`, `controller`, `scrollable`, `onTap` | 2–6 peer views of the same content. |
| `ContrastBottomNav` | `destinations` (`ContrastDestination(icon:, selectedIcon:, label:, badgeCount:)`), `selectedIndex`, `onSelected` | 3–5 top-level sections on phones. |
| `ContrastNavigationRail` | `destinations`, `selectedIndex`, `onSelected`, `leading` | The same sections at 600dp and wider. |
| `ContrastMenu` | `items` (`ContrastMenuItem(label:, onSelected:, icon:, destructive:)`), `icon`, `semanticLabel` | Secondary actions behind “More options”. |
| `ContrastPagination` | `page`, `pageCount`, `onPageChanged` | Paged tables and results. |
| `ContrastStepIndicator` | `steps`, `current` | Linear flows of 3–6 steps. |

## Count

36 components: Button, IconButton, TextField, SearchField, Checkbox, RadioGroup, Switch, Chip, SegmentedControl, QuantityStepper, Slider, DateField, Card, ListTile, Divider, SectionHeader, Badge, Tag, Avatar, Table, Notice, Toast, Dialog, BottomSheet, ProgressBar, Spinner, Skeleton, EmptyState, Tooltip, TopBar, TabBar, BottomNav, NavigationRail, Menu, Pagination, StepIndicator. Sub-parts (`ContrastFieldError`, `ContrastSheet`, `ContrastDatePicker`) and the three foundation primitives are listed above but not counted.
