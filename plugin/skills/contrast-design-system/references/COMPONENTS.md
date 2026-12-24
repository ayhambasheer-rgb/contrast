# Contrast components

The inventory of everything in `package:contrast/contrast.dart`. Each entry lists the widget, its key API and when to use it. Full API docs (purpose, use for / don’t use for, anatomy, states, tokens) are on every public class; usage rules are in [GUIDELINES.md](GUIDELINES.md#components).

All components:

- read colour roles and type from the theme (`context.colors`, `context.type`) — no literals;
- take their shape from `ContrastRadius` / `ContrastShape`: **pills for single-line controls, rounded rectangles for containers**; focus rings follow the shape;
- draw icons with `ContrastIcon` from `ContrastIcons` (Hugeicons stroke-rounded) — no Material glyphs;
- keep every hit area at 48dp or larger;
- mirror in right-to-left (directional insets, mirrored directional icons);
- render without overflow at 200% text scale (tested in LTR and RTL);
- express state by fill/stroke and status by icon + words, never colour.

**64 components** plus 7 foundation primitives.

## Foundations

| Widget / API | Key API | Use for |
|---|---|---|
| `ContrastIcon` | `icon`, `size`, `color`, `semanticLabel` | Drawing every icon: token size, `IconTheme` colour, one stroke weight, RTL mirroring for directional icons, image semantics when labelled. |
| `ContrastIcons` | `back`, `close`, `delete`, `error`, … (`all`, `directional`, `isDirectional`, `filled`) | Every icon, named by meaning (Hugeicons stroke-rounded, `ContrastIconData`). `HugeIcons` is re-exported for one-offs. |
| `ContrastStatus` | `info`, `success`, `warning`, `error`; `.icon`, `.label`, `.isStrong` | Status for notices, toasts, tags, field errors, result headers. Four distinct icon silhouettes. |
| `ContrastTappable` | `child`, `onTap`, `semanticLabel`, `selected`, `focusShape`, `focusNode` | Custom tappable marks: pressed, hover, focus ring, Enter/Space, disabled, button semantics. |
| `ContrastFocusRing` / `ContrastFocusHost` | `visible`, `shape`, `child` / `builder(context, node)`, `shape` | The 2dp inverse-colour focus ring with a 2dp gap, following a pill, circle or rounded rectangle. |
| `ContrastSurfaceScope` | `filled`, `child`; `fieldFill(context)` | Telling fields they sit on a filled surface so they flip to a white fill. |
| `ContrastFormat` | `number`, `currency`, `compact`, `badgeCount`, `percent`, `date`, `longDate`, `time`, `isoDate`, `relative`, `plural`, `isolate`, `nbsp`, `keepTogether` | Formatting data for people (dates and times use no-break spaces). |

## Actions

| Component | Key API | Use for |
|---|---|---|
| `ContrastButton` | `label`, `onPressed`, `variant` (`primary`/`secondary`/`tertiary`/`destructive`), `size` (`small`/`medium`/`large`), `icon`, `trailingIcon`, `loading`, `expand`, `semanticLabel` | Labelled actions — pills. One primary per view. |
| `ContrastIconButton` | `icon`, `semanticLabel` (required), `onPressed`, `variant` (`standard`/`filled`/`outlined`/`surface`), `selected`, `selectedIcon` | Well-known icon-only actions and toggles — circles. `surface` is the 40dp white disc for top bars and media. |

## Inputs & selection

| Component | Key API | Use for |
|---|---|---|
| `ContrastTextField` | `label`, `controller`/`initialValue`, `hint`, `helper`, `error`, `prefixIcon`, `suffix`, `optional`, `obscure`, `enabled`, `readOnly`, `maxLines`, `maxLength`, `keyboardType`, `textInputAction`, `autofillHints`, `inputFormatters`, `onChanged`, `onSubmitted` | Free text, numbers, email, passwords. 56dp filled field, 12dp corners, 2dp focus ring. |
| `ContrastFieldError` | `message` | The icon + bold error line (used by fields; reuse for custom inputs). |
| `ContrastSearchField` | `hint`, `controller`, `focusNode`, `onChanged`, `onSubmitted`, `autofocus`, `enabled` | Searching and filtering — the filled pill; clearing keeps focus. |
| `ContrastCheckbox` | `label`, `value`, `onChanged`, `description`, `tristate`, `error` | Independent on/off choices, consent. |
| `ContrastRadioGroup<T>` | `options` (`ContrastOption<T>`), `value`, `onChanged`, `label` | One of 2–6 visible options. |
| `ContrastSwitch` | `label`, `value`, `onChanged`, `description` | Settings that apply immediately. Pill track, Hugeicons check in the thumb. |
| `ContrastChip` | `label`, `kind` (`filter`/`choice`/`input`), `selected`, `onSelected`, `onDeleted`, `icon` | Filters, compact choice, entered values — pills. |
| `ContrastSegmentedControl<T>` | `segments` (`ContrastOption<T>`), `selected`, `onChanged`, `expand` | Switching a view or mode in place: a white pill track, the selected segment a sliding black pill. |
| `ContrastQuantityStepper` | `value`, `onChanged`, `semanticLabel`, `min`, `max`, `step` | Small integer quantities — one pill. |
| `ContrastSlider` | `label`, `value`, `onChanged`, `min`, `max`, `divisions`, `format` | Approximate values in a range. Round thumb on a rounded track. |
| `ContrastRatingInput` | `value`, `onChanged`, `labels`, `prompt` | Rating something: five 48dp solid stars and a word for the score. |
| `ContrastDateField` | `label`, `value`, `onChanged`, `first`, `last`, `hint`, `helper`, `error`, `optional` | Dates where a calendar helps. |
| `ContrastDatePicker.show` | `context`, `initial`, `first`, `last`, `helpText` → `Future<DateTime?>` | Opening the themed calendar directly. |

## Containers & content

| Component | Key API | Use for |
|---|---|---|
| `ContrastCard` | `child`, `onTap`, `variant` (`outlined`/`filled`), `selected`, `padding`, `media`, `semanticLabel` | One item in a collection, a group of facts. 20dp, hairline, selection rim over the content. |
| `ContrastListTile` | `title`, `subtitle`, `leading`/`leadingIcon`, `trailing`, `onTap`, `selected`, `enabled`, `showChevron`, `destructive` | Rows in lists, settings, menus. |
| `ContrastDivider` | `indent`, `label` | Separating groups; “or” separators. |
| `ContrastSectionHeader` | `title`, `subtitle`, `actionLabel`, `onAction` | Titling a group; with an action the whole header is a 48dp row. |
| `ContrastBadge` | `child`, `semanticLabel`, `count`, `max`, `show` | Unread counts and “new” dots. |
| `ContrastTag` | `label`, `variant` (`neutral`/`outline`/`strong`), `status`, `icon` | Static metadata and item status — pills. |
| `ContrastAvatar` | `name`, `image`, `size`; `initialsOf(name)` | People and organisations. |
| `ContrastAvatarGroup` | `names`, `max`, `size` | Overlapping avatars with “+n”. |
| `ContrastTable` | `columns` (`ContrastColumn(label, numeric:, tooltip:)`), `rows` (`ContrastDataRow(cells:, selected:, onSelectChanged:)`), `sortColumnIndex`, `sortAscending`, `onSort` | Comparing records across attributes. |
| `ContrastInfoRow` | `label`, `value`, `icon`, `emphasize` | One label–value fact. |
| `ContrastKeyValueCard` | `rows` (`(label, value)`), `title` | A card of label–value facts. |
| `ContrastPrice` | `amount`, `original`, `unit`, `large` | A price with an optional struck original. |
| `ContrastTimeline` | `items` (`ContrastTimelineItem(title:, time:, detail:, done:)`) | Order tracking, agendas, history. |
| `ContrastCarousel` | `count`, `itemBuilder`, `height`, `interval`, `pauseAfterTouch`, `autoplay`, `onPageChanged` | The hero slider: rounded media that loops, autoplays and pauses after touch. |
| `ContrastPageDots` | `count`, `index`, `onTap` | Carousel position: an elongated black pill and small dots. |

## Reviews

| Component | Key API | Use for |
|---|---|---|
| `ContrastStars` | `rating`, `size` | Read-only solid stars (rounded down). |
| `ContrastRating` | `value`, `count` | The small meta: star, average, count. |
| `ContrastRatingSummary` | `average`, `count`, `distribution` | Average, stars, counted reviews and per-star bars. |
| `ContrastReviewCard` | `name`, `date`, `rating`, `text`, `avatar`, `collapsedLines` | One review; “More” only when it overflows. |

## Tickets & passes

| Component | Key API | Use for |
|---|---|---|
| `ContrastTicket` | `top`, `stub`, `onTap`, `semanticLabel`, `topPadding`, `stubPadding` | A tall ticket torn between two notches (receipts, confirmations). |
| `ContrastTicketHeader` / `ContrastTicketRoute` / `ContrastTicketFacts` / `ContrastTicketLines` / `ContrastTicketCode` / `ContrastTicketMeta` / `ContrastTicketCodeStack` | `title`, `status` / `from`, `to`, `fromDetail`, `toDetail`, `middle`, `icon` / `facts` / `lines`, `total` / `code`, `hint` | The parts of a ticket. |
| `ContrastStubTicket` | `main`, `stub`, `stubWidth`, `onTap` | A wide pass with a side stub (mirrors in RTL). |
| `ContrastPass` | `title`, `details`, `code`, `status`; `.today(when:, time:, …)` | A ready-made pass and its day-of form. |
| `ContrastVoucher` | `amount`, `title`, `code`, `expiry`, `onCopy` | A discount to keep. |
| `ContrastCodeMark` | `data`, `size` | A QR-style placeholder mark. |

## Messaging

| Component | Key API | Use for |
|---|---|---|
| `ContrastChatBubble` | `text`, `mine`, `time`, `author`, `status` (`ContrastMessageStatus`), `grouped` | One message. |
| `ContrastTypingIndicator` | `label` | “Someone is typing”. |
| `ContrastChatComposer` | `onSend`, `onAttach`, `hint`, `controller`, `maxLines` | The message composer. |

## Feedback & overlays

| Component | Key API | Use for |
|---|---|---|
| `ContrastNotice` | `message`, `status`, `title`, `actionLabel`, `onAction`, `onDismiss` | Persistent inline messages (banner). |
| `ContrastToast.show` | `context`, `message`, `status`, `actionLabel`, `onAction`, `duration` | Transient confirmation, with Undo. A pill at one line. |
| `ContrastDialog` | `title`, `message`, `content`, `actions`, `icon`; `ContrastDialog.confirm(...)`, `ContrastDialog.destructive(...)` → `Future<bool>` | Decisions that block the task. 28dp corners; tertiary cancel; destructive confirm is never the filled primary. |
| `ContrastBottomSheet.show<T>` | `context`, `title`, `child`, `actions`, `canvas` → `Future<T?>`; `maxHeightFactor` | Short sub-tasks in context: hugs content up to 85%, scrolls inside, sticky footer. |
| `ContrastSheet` / `ContrastSheetHandle` | `title`, `child`, `actions`, `canvas`, `showHandle` | The sheet body layout and its pill handle, embeddable. |
| `ContrastResultHeader` | `title`, `message`, `status` | The outcome at the top of a confirmation. |
| `ContrastActionFooter` | `actionLabel`, `onAction`, `totalLabel`, `total`, `original`, `secondaryLabel`, `onSecondary`, `loading` | The sticky checkout footer. |
| `ContrastProgressBar` | `value` (null = indeterminate), `label` | Measurable or long-running progress. |
| `ContrastSpinner` | `size`, `semanticLabel` | Short unknown waits. |
| `ContrastSkeleton` | `width`, `height`, `radius`; `.circle(size:)` | First loads of known layouts. |
| `ContrastEmptyState` | `title`, `message`, `kind` (`empty`/`error`/`offline`/`noResults`), `icon`, `actionLabel`, `onAction` | Empty, error, offline and no-results screens. |
| `ContrastTooltip` | `message`, `child` | Naming icon-only controls. |

## Navigation

| Component | Key API | Use for |
|---|---|---|
| `ContrastTopBar` | `title`, `onBack`, `actions` (≤ 2), `leading`, `bottom`, `centerTitle`; `ContrastTopBar.home(onSearch:, onMenu:, mark:, title:)` | The 64dp header: title form or home form. |
| `ContrastSliverHeader` | `title`, `onBack`, `actions`, `revealTitle`; `.custom(bar:)` | A pinned header that frosts (and reveals its title) once content scrolls under it. |
| `ContrastTabBar` | `labels`, `controller`, `scrollable`, `onTap` | Many peer views; a filled pill slides behind the selected tab. |
| `ContrastBottomNav` | `destinations` (`ContrastDestination(icon:, selectedIcon:, label:, badgeCount:)`), `selectedIndex`, `onSelected`, `style` (`island` default / `docked`); `islandExtent(context)` | 3–5 top-level sections on phones. |
| `ContrastNavigationRail` | `destinations`, `selectedIndex`, `onSelected`, `leading` | The same sections at 600dp and wider. |
| `ContrastMenu` | `items` (`ContrastMenuItem(label:, onSelected:, icon:, destructive:)`), `icon`, `semanticLabel`, `variant` | Secondary actions behind “More options”; pill item highlights. |
| `ContrastPagination` | `page`, `pageCount`, `onPageChanged` | Paged tables and results. |
| `ContrastStepIndicator` | `steps`, `current` | Linear flows of 3–6 steps (pill segments, “Step n of m · Name”). |

## Count

64 components: Button, IconButton, TextField, SearchField, Checkbox, RadioGroup, Switch, Chip, SegmentedControl, QuantityStepper, Slider, RatingInput, DateField, Card, ListTile, Divider, SectionHeader, Badge, Tag, Avatar, AvatarGroup, Table, InfoRow, KeyValueCard, Price, Timeline, Carousel, PageDots, Stars, Rating, RatingSummary, ReviewCard, Ticket, TicketHeader, TicketRoute, TicketFacts, TicketLines, TicketCode, StubTicket, Pass, Voucher, CodeMark, ChatBubble, TypingIndicator, ChatComposer, Notice, Toast, Dialog, BottomSheet, ResultHeader, ActionFooter, ProgressBar, Spinner, Skeleton, EmptyState, Tooltip, TopBar, SliverHeader, TabBar, BottomNav, NavigationRail, Menu, Pagination, StepIndicator. Sub-parts (`ContrastFieldError`, `ContrastSheet`, `ContrastSheetHandle`, `ContrastDatePicker`, `ContrastTicketMeta`, `ContrastTicketCodeStack`) are listed above but not counted.

## Material fallbacks

Contrast draws every icon itself. Three glyphs inside Flutter widgets it themes but does not draw can still come from Material: the data-table sort arrow and the date picker's month chevrons and input-mode glyph.
