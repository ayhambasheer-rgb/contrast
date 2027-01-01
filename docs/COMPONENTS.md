# Contrast components

The inventory of everything in `package:contrast/contrast.dart`. Each entry lists the widget, its key API and when to use it. Full API docs (purpose, use for / don’t use for, anatomy, states, tokens) are on every public class; usage rules are in [GUIDELINES.md](GUIDELINES.md#components).

All components:

- read colour roles and type from the theme (`context.colors`, `context.type`) — no literals;
- take their shape from `ContrastRadius` / `ContrastShape`: **pills for single-line controls, rounded rectangles for containers**; focus rings follow the shape;
- draw icons with `ContrastIcon` from `ContrastIcons` (Hugeicons stroke-rounded) — no Material glyphs;
- keep every hit area at 48dp or larger (page dots, at 24dp, are the one exception);
- mirror in right-to-left (directional insets, mirrored directional icons);
- render without overflow at 200% text scale (tested in LTR and RTL);
- show a choice as a 1.5dp outline, status by icon + words, never colour; nothing moves on an idle screen.

**88 components** plus 12 foundation primitives.

## Foundations

| Widget / API | Key API | Use for |
|---|---|---|
| `ContrastIcon` | `icon`, `size`, `color`, `semanticLabel` | Drawing every icon: token size, `IconTheme` colour, one stroke weight, RTL mirroring for directional icons, image semantics when labelled. |
| `ContrastIcons` | `back`, `close`, `delete`, `error`, … (`all`, `directional`, `isDirectional`, `filled`) | Every icon, named by meaning (Hugeicons stroke-rounded, `ContrastIconData`). `HugeIcons` is re-exported for one-offs. |
| `ContrastStatus` | `info`, `success`, `warning`, `error`; `.icon`, `.label`, `.isStrong` | Status for notices, toasts, tags, field errors, result headers. Four distinct icon silhouettes. |
| `ContrastTappable` | `child`, `onTap`, `semanticLabel`, `selected`, `focusShape`, `focusNode` | Custom tappable marks: pressed, hover, focus ring, Enter/Space, disabled, button semantics. |
| `ContrastFocusRing` / `ContrastFocusHost` | `visible`, `shape`, `inset`, `child` / `builder(context, node)`, `shape`, `inset` | The 2dp inverse-colour focus ring with a 2dp gap, following a pill, circle or rounded rectangle (`inset`: how far the drawn control sits inside its target). |
| `ContrastSurfaceScope` | `filled`, `child`; `fieldFill(context)`, `fieldSide(context)` | Telling fields and quiet buttons what they sit on: white with a hairline on the grey canvas, the neutral fill on a card, sheet or dialog. |
| `ContrastFrosted` | `child`, `borderRadius`, `enabled` | Blurring what scrolls behind a floating surface, clipped to its shape. |
| `ContrastOpenCard<T>` | `cardBuilder(context, open)`, `pageBuilder(context, close)`, `borderRadius`, `onClosed`, `useRootNavigator`, `routeSettings` | A card that grows into the page it opens, and shrinks back. |
| `ContrastStepSwitcher` | `index`, `child` | Sliding between the steps of a flow; mirrors in RTL. |
| `ContrastTabSwitcher` | `index`, `children` | Fading between top-level sections; each keeps its state. |
| `ContrastSpringBuilder` | `value`, `builder(context, value, child)`, `child` | A mark of your own that slides between places on `ContrastMotion.spring`. |
| `ContrastFormat` | `number`, `currency`, `compact`, `badgeCount`, `percent`, `date`, `longDate`, `time`, `isoDate`, `relative`, `plural`, `isolate`, `nbsp`, `keepTogether` | Formatting data for people (dates and times use no-break spaces). |

## Actions

| Component | Key API | Use for |
|---|---|---|
| `ContrastButton` | `label`, `onPressed`, `variant` (`primary`/`secondary`/`outlined`/`tertiary`/`destructive`), `size` (`small`/`medium`/`large`; the variant's own by default), `icon`, `trailingIcon`, `loading`, `expand`, `semanticLabel` | Labelled actions — pills that round off while pressed. One 56dp primary per view; the rest 48dp. |
| `ContrastIconButton` | `icon`, `semanticLabel` (required), `onPressed`, `variant` (`standard`/`tonal`/`filled`/`outlined`/`surface`), `selected`, `selectedIcon`, `badge`, `onImage`, `compact` | Well-known icon-only actions and toggles — 40dp discs in 48dp targets. `surface` is the white disc for top bars and media. |
| `ContrastFavoriteButton` | `selected`, `onChanged`, `onImage`, `addLabel`, `removeLabel` | Saving to favourites. |
| `ContrastActionBar` | `actionLabel`, `onAction`, `price`, `unit`, `original`, `style` (`arrow`/`label`/`full`), `quantity`, `onQuantity`, `maxQuantity`, `loading`, `quiet`; `extent(context)` | The one action of a product or detail page: a floating frosted ink pill. |

## Inputs & selection

| Component | Key API | Use for |
|---|---|---|
| `ContrastTextField` | `label`, `controller`/`initialValue`, `hint`, `helper`, `error`, `prefixIcon`, `suffix`, `optional`, `obscure`, `enabled`, `readOnly`, `maxLines`, `maxLength`, `keyboardType`, `textInputAction`, `textDirection`, `textCapitalization`, `autocorrect`, `autofillHints`, `inputFormatters`, `onChanged`, `onSubmitted` | Free text, numbers, email, passwords. 56dp, 12dp corners, a label that floats, a 2dp focus ring. |
| `ContrastFieldError` | `message` | The icon + bold error line (used by fields; reuse for custom inputs). |
| `ContrastSearchField` | `hint`, `controller`, `focusNode`, `onChanged`, `onSubmitted`, `autofocus`, `enabled` | Searching and filtering — a white pill with a hairline; clearing keeps focus. |
| `ContrastPromoCodeField` | `onApply`, `applied`, `appliedSummary`, `onRemove`, `error`, `onChanged`, `label`, `applyLabel`, `removeLabel` | One discount code: typed, refused or applied. |
| `ContrastCheckbox` | `label`, `value`, `onChanged`, `description`, `tristate`, `error` | Independent on/off choices, consent. |
| `ContrastChecklistItem` | `title`, `subtitle`, `done`, `onChanged` | To-dos to tick off. |
| `ContrastAddOnCard` | `title`, `price`, `unit`, `image`, `value`, `onTap` | One paid extra at checkout, off by default. |
| `ContrastRadioGroup<T>` | `options` (`ContrastOption<T>`), `value`, `onChanged`, `label` | One of 2–6 visible options. |
| `ContrastOptionTile` | `title`, `subtitle`, `icon`, `trailing`, `selected`, `onTap` | One of a few options with a line or a price. |
| `ContrastSelectCard` | `title`, `subtitle`, `leading`, `tag`, `selected`, `onTap`, `onInfo`, `infoLabel` | One of a few options with a picture and details. |
| `ContrastOptionChip` | `label`, `detail`, `selected`, `available`, `soldOutLabel`, `onTap` | A product's size or variant. |
| `ContrastRadio` | `selected`, `size` | The radio mark, for option rows of your own. |
| `ContrastSwitch` | `label`, `value`, `onChanged`, `description`, `icon` | Settings that apply immediately. Pill track, Hugeicons check in the thumb. |
| `ContrastChip` | `label`, `kind` (`filter`/`choice`/`input`), `selected`, `onSelected`, `onDeleted`, `icon`, `elevated` | Filters, compact choice, entered values — 32dp pills. |
| `ContrastSuggestionChip` | `label`, `icon`, `onPressed`; `.recent`, `.popular` | A search or prompt to run with one tap. |
| `ContrastChipGroup` | `children` | Chips in wrapping rows, 8dp apart. |
| `ContrastSegmentedControl<T>` | `segments` (`ContrastOption<T>`), `selected`, `onChanged`, `expand` | Switching a view or mode in place: a white 40dp track, the selected segment a sliding outlined pill. |
| `ContrastQuantityStepper` | `value`, `onChanged`, `semanticLabel`, `min`, `max`, `step`, `compact` | Small integer quantities — two outlined discs; the last minus is a bin when `min` is 0. |
| `ContrastSlider` | `label`, `value`, `onChanged`, `min`, `max`, `divisions`, `format` | Approximate values in a range. Round thumb on a rounded track. |
| `ContrastRangeSlider` | `label`, `values`, `onChanged`, `min`, `max`, `divisions`, `format`, `rangeLabel` | A from–to range in a filter, written in words. |
| `ContrastRatingInput` | `value`, `onChanged`, `labels`, `prompt` | Rating something: five 48dp solid stars and a word for the score. |
| `ContrastDateField` | `label`, `value`, `onChanged`, `first`, `last`, `hint`, `helper`, `error`, `optional` | Dates where a calendar helps. |
| `ContrastDatePicker.show` | `context`, `initial`, `first`, `last`, `helpText` → `Future<DateTime?>` | Opening the themed calendar directly. |

## Containers & content

| Component | Key API | Use for |
|---|---|---|
| `ContrastCard` | `child`, `onTap`, `variant` (`outlined`/`filled`), `selected`, `padding`, `media`, `semanticLabel` | One item in a collection, a group of facts. 20dp, hairline, a 1.5dp selection rim over the content. |
| `ContrastListTile` | `title`, `subtitle`, `leading`/`leadingIcon`, `trailing`, `onTap`, `selected`, `enabled`, `showChevron`, `destructive` | Rows in lists, settings, menus. 56dp, the icon in a neutral circle. |
| `ContrastIconBubble` | `icon`, `size`, `iconSize` | An icon in a neutral circle at the start of a row. |
| `ContrastAccordion` | `title`, `summary`, `trailing`, `child`, `initiallyOpen`, `flat`, `onChanged` | Details that open in place. |
| `ContrastDivider` | `indent`, `label` | Separating groups; “or” separators. |
| `ContrastSectionHeader` | `title`, `subtitle`, `actionLabel`, `onAction` | Titling a group; with an action the whole header is a 48dp row. |
| `ContrastBadge` | `child`, `semanticLabel`, `count`, `max`, `show` | Unread counts and “new” dots. |
| `ContrastTag` | `label`, `variant` (`neutral`/`outline`/`strong`), `status`, `icon`, `dot` | Static metadata and item status — pills, 24dp at least. |
| `ContrastAvatar` | `name`, `image`, `size`; `initialsOf(name)` | People and organisations. |
| `ContrastAvatarGroup` | `names`, `max`, `size` | Overlapping avatars with “+n”. |
| `ContrastTable` | `columns` (`ContrastColumn(label, numeric:, tooltip:)`), `rows` (`ContrastDataRow(cells:, selected:, onSelectChanged:)`), `sortColumnIndex`, `sortAscending`, `onSort` | Comparing records across attributes. |
| `ContrastInfoRow` | `label`, `value`, `icon`, `onTap`, `card` | One fact: an icon, a small label, the value under it. |
| `ContrastSummaryRow` | `label`, `value`, `caption`, `emphasized` | One line of a summary, or its total. |
| `ContrastKeyValueCard` | `rows` (`(label, value)`), `title`, `onEdit`, `editLabel`, `footer` | A card of label–value facts. |
| `ContrastFactsGrid` | `facts` (`ContrastFact(icon:, value:, label:)`) | Three or six key facts as equal tiles. |
| `ContrastMeterRow` | `label`, `value`, `reading`, `showReading`, `labelWidth`, `semanticLabel` | A share of a whole with its reading. |
| `ContrastLevelMeter` | `label`, `level`, `levels`, `note`, `icon` | A named level out of a few. |
| `ContrastInclusionList` | `included`, `excluded`, `title`, `excludedTitle` | What a price covers and what it does not. |
| `ContrastPrice` | `amount`, `original`, `unit`, `from`, `large` | A price with an optional struck original. |
| `ContrastCartLine` | `title`, `price`, `original`, `variant`, `image`, `icon`, `quantity`, `onQuantity`, `onRemove`, `maxQuantity` | One line of a basket. |
| `ContrastTimeline` | `items` (`ContrastTimelineItem(title:, time:, detail:, done:)`) | Order tracking, agendas, history. |
| `ContrastCarousel` | `count`, `itemBuilder`, `height`, `semanticLabel`, `onPageChanged` | The hero slider: rounded media that loops both ways and never moves on its own. |
| `ContrastPageDots` | `count`, `index`, `onTap`, `onPhoto` | Carousel position: a 32 × 6dp ink pill and 12 × 6dp dots. |

## Reviews

| Component | Key API | Use for |
|---|---|---|
| `ContrastStars` | `rating`, `size` | Read-only solid stars (to the nearest half). |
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
| `ContrastChatBubble` | `text`, `mine`, `time`, `author`, `role`, `avatar`, `attachment`, `status` (`ContrastMessageStatus`), `grouped` | One message. |
| `ContrastChatNote` | `text`, `icon` | A date or an event in a thread. |
| `ContrastTypingIndicator` | `label` | “Someone is typing”. |
| `ContrastChatComposer` | `onSend`, `onAttach`, `onStop`, `hint`, `controller`, `maxLines`, `docked` | The message composer: one rounded body, or a frosted dock. |
| `ContrastQuickReplies` | `options`, `onSelected`, `wrap`, `padding` | Ready answers above the composer. |
| `ContrastConversationTile` | `title`, `preview`, `time`, `onTap`, `image`, `icon`, `unread`, `tag`, `muted` | One thread in an inbox. |

## Feedback & overlays

| Component | Key API | Use for |
|---|---|---|
| `ContrastNotice` | `message`, `status`, `title`, `actionLabel`, `onAction`, `onDismiss` | Persistent inline messages (banner). |
| `ContrastToast.show` | `context`, `message`, `status`, `actionLabel`, `onAction`, `duration` | Transient confirmation, with Undo. 3s, or 5s with an action. |
| `ContrastDialog` | `title`, `message`, `content`, `actions`, `icon`; `ContrastDialog.confirm(...)`, `ContrastDialog.destructive(...)` → `Future<bool>` | Decisions that block the task. 28dp corners; tertiary cancel; destructive confirm is never the filled primary. |
| `ContrastBottomSheet.show<T>` | `context`, `title` or `header`, `child`, `actions`, `canvas` → `Future<T?>`; `maxHeightFactor` | Short sub-tasks in context: hugs content up to 85%, scrolls inside, sticky footer. |
| `ContrastSheet` / `ContrastSheetHandle` | `title` or `header`, `child`, `actions`, `canvas`, `showHandle` | The sheet body layout and its pill handle, embeddable. |
| `ContrastSheetHeader` | `title`, `subtitle`, `onBack`, `actionLabel`, `onAction`, `bottom`; `.lead(leading:, detail:)`, `.centered(icon:)`, `.photo(image:, detail:)` | The top of a sheet, one form per kind of content. |
| `ContrastResultHeader` | `title`, `message`, `reference` (`(label, value)`), `status` | The outcome at the top of a confirmation. |
| `ContrastActionFooter` | `actionLabel`, `onAction`, `totalLabel`, `total`, `original`, `secondaryLabel`, `onSecondary`, `loading` | The docked checkout footer: total, full-width button, text action. |
| `ContrastProgressBar` | `value` (null = indeterminate), `label` | Measurable or long-running progress. |
| `ContrastSpinner` | `size`, `semanticLabel` | Short unknown waits. |
| `ContrastSkeleton` | `width`, `height`, `radius`; `.circle(size:)` | First loads of known layouts: one flat, still tone. |
| `ContrastEmptyState` | `title`, `message`, `kind` (`empty`/`error`/`offline`/`noResults`), `icon`, `actionLabel`, `onAction` | Empty, error, offline and no-results screens, as a card. |
| `ContrastTooltip` | `message`, `child` | Naming icon-only controls. |

## Navigation

| Component | Key API | Use for |
|---|---|---|
| `ContrastTopBar` | `title`, `onBack`, `actions` (≤ 2), `leading`, `bottom`, `centerTitle`; `ContrastTopBar.home(onMenu:, onSearch:, beside:, mark:, title:)` | The 64dp header: title form or home form. |
| `ContrastSliverHeader` | `title`, `onBack`, `actions`, `revealTitle`; `.custom(bar:)` | A pinned header that frosts (and reveals its title) once content scrolls under it. |
| `ContrastTabBar` | `labels`, `controller`, `scrollable`, `onTap` | Many peer views; an outlined pill slides behind the selected tab. |
| `ContrastBottomNav` | `destinations` (`ContrastDestination(icon:, selectedIcon:, label:, badgeCount:)`), `selectedIndex`, `onSelected`, `style` (`island` default / `docked`); `islandExtent(context)` | 3–5 top-level sections on phones: a frosted ink island, the current tab a sliding white pill. |
| `ContrastNavigationRail` | `destinations`, `selectedIndex`, `onSelected`, `leading` | The same sections at 600dp and wider. |
| `ContrastMenu` | `items` (`ContrastMenuItem(label:, onSelected:, icon:, destructive:)`), `icon`, `semanticLabel`, `variant` | Secondary actions behind “More options”; pill item highlights. |
| `ContrastPagination` | `page`, `pageCount`, `onPageChanged` | Paged tables and results. |
| `ContrastStepIndicator` | `steps`, `current` | Linear flows of 3–6 steps (pill segments, “Step n of m · Name”). |

## Page templates

| Component | Key API | Use for |
|---|---|---|
| `ContrastListPage` | `title`, `onBack`, `actions`, `header`, `children` or `body`, `padding`, `controller`, `bottomBar` or `floatingBar`; `.pinned(slivers:)` | A titled page: lists, forms, settings, checkout steps. |
| `ContrastDetailPage` | `media`, `children`, `mediaHeight`, `onBack`, `backIcon`, `backLabel`, `actions(context, onImage)`, `floatingBar`, `padding` | A page that opens with a photo; its bar frosts once the photo has passed. |

## Count

88 components: Button, IconButton, FavoriteButton, ActionBar, TextField, SearchField, PromoCodeField, Checkbox, ChecklistItem, AddOnCard, RadioGroup, OptionTile, SelectCard, OptionChip, Switch, Chip, SuggestionChip, ChipGroup, SegmentedControl, QuantityStepper, Slider, RangeSlider, RatingInput, DateField, Card, ListTile, IconBubble, Accordion, Divider, SectionHeader, Badge, Tag, Avatar, AvatarGroup, Table, InfoRow, SummaryRow, KeyValueCard, FactsGrid, MeterRow, LevelMeter, InclusionList, Price, CartLine, Timeline, Carousel, PageDots, Stars, Rating, RatingSummary, ReviewCard, Ticket, TicketHeader, TicketRoute, TicketFacts, TicketLines, TicketCode, StubTicket, Pass, Voucher, CodeMark, ChatBubble, TypingIndicator, ChatNote, ChatComposer, QuickReplies, ConversationTile, Notice, Toast, Dialog, BottomSheet, ResultHeader, ActionFooter, ProgressBar, Spinner, Skeleton, EmptyState, Tooltip, TopBar, SliverHeader, TabBar, BottomNav, NavigationRail, Menu, Pagination, StepIndicator, ListPage, DetailPage. Sub-parts (`ContrastFieldError`, `ContrastRadio`, `ContrastSheet`, `ContrastSheetHeader`, `ContrastSheetHandle`, `ContrastDatePicker`, `ContrastTicketMeta`, `ContrastTicketCodeStack`) are listed above but not counted.

## Material fallbacks

Contrast draws every icon itself. Three glyphs inside Flutter widgets it themes but does not draw can still come from Material: the data-table sort arrow and the date picker's month chevrons and input-mode glyph.
