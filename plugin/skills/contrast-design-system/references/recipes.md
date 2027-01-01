# Contrast recipes

Focused, compile-checked patterns to drop into a screen. Like the templates, every block is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart`.

**Recipes:** [States](#loading-empty-error-and-offline) · [Segmented control and tab bar](#segmented-control-the-default-tabs-and-the-tab-bar) · [Filters sheet](#filters-sheet-with-a-live-result-count) · [Permission prompt](#permission-prompt-pre-permission-sheet) · [Notifications](#notifications-list) · [Infinite list](#infinite-list-with-a-loading-footer) · [Pull-to-refresh](#pull-to-refresh-with-a-skeleton-first-load) · [Dates](#date-selection) · [Table](#table--data-display) · [Reviews](#reviews) · [Tickets, passes, vouchers](#tickets-passes-and-vouchers) · [Destructive: confirm or undo](#destructive-actions-confirm-or-undo) · [Custom control with `ContrastTappable`](#a-custom-control-with-contrasttappable)

### Loading, empty, error and offline

<!-- snippet: states -->
```dart
enum LoadState { loading, empty, error, offline }

Widget stateView(LoadState state, VoidCallback retry) => switch (state) {
  LoadState.loading => const ContrastSkeleton(height: ContrastSize.controlLg),
  LoadState.empty => const ContrastEmptyState(
    title: 'No messages yet',
    message: 'Messages from sellers appear here.',
  ),
  LoadState.error => ContrastEmptyState(
    kind: ContrastEmptyKind.error,
    title: 'We could not load your messages',
    message: 'Your data is safe. Try again in a moment.',
    actionLabel: 'Try again',
    onAction: retry,
  ),
  LoadState.offline => ContrastEmptyState(
    kind: ContrastEmptyKind.offline,
    title: 'You are offline',
    message: 'Connect to the internet to see new messages.',
    actionLabel: 'Retry',
    onAction: retry,
  ),
};
```

Keep cached content visible when offline and put an offline `ContrastNotice` above it instead of replacing the page.

## Segmented control (the default “tabs”) and the tab bar

<!-- snippet: segmented -->
```dart
class TripsSwitcher extends StatefulWidget {
  const TripsSwitcher({super.key});

  @override
  State<TripsSwitcher> createState() => _TripsSwitcherState();
}

class _TripsSwitcherState extends State<TripsSwitcher> {
  int _view = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ContrastSegmentedControl<int>(
        selected: _view,
        onChanged: (v) => setState(() => _view = v),
        segments: const [
          ContrastOption(value: 0, label: 'Upcoming'),
          ContrastOption(value: 1, label: 'Past'),
        ],
      ),
      ContrastSpace.gapLg,
      if (_view == 0)
        const ContrastEmptyState(title: 'No upcoming trips')
      else
        const ContrastEmptyState(title: 'No past trips'),
    ],
  );
}
```

Many or long-labelled peer views that swipe: `ContrastTabBar` in the top bar.

<!-- snippet: tabs -->
```dart
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const _views = ['Books', 'Audiobooks', 'Podcasts', 'Magazines'];

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: _views.length,
    child: Scaffold(
      appBar: const ContrastTopBar(
        title: 'Library',
        bottom: ContrastTabBar(labels: _views),
      ),
      body: TabBarView(children: [for (final v in _views) ContrastEmptyState(title: 'No $v yet')]),
    ),
  );
}
```

## Filters sheet with a live result count

<!-- snippet: filters -->
```dart
typedef Filters = ({Set<String> categories, bool inStockOnly});

Future<Filters?> showFilters(
  BuildContext context,
  Filters initial,
  int Function(Filters) countFor,
) {
  final filters = ValueNotifier<Filters>(initial);
  return ContrastBottomSheet.show<Filters>(
    context,
    title: 'Filters',
    child: ValueListenableBuilder<Filters>(
      valueListenable: filters,
      builder: (context, f, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Category', style: context.type.titleSmall),
          ContrastSpace.gapSm,
          Wrap(
            spacing: ContrastSpace.sm,
            runSpacing: ContrastSpace.sm,
            children: [
              for (final c in const ['Lighting', 'Furniture', 'Textiles'])
                ContrastChip(
                  label: c,
                  selected: f.categories.contains(c),
                  onSelected: (on) => filters.value = (
                    categories: on ? {...f.categories, c} : ({...f.categories}..remove(c)),
                    inStockOnly: f.inStockOnly,
                  ),
                ),
            ],
          ),
          ContrastSpace.gapXl,
          ContrastSwitch(
            label: 'In stock only',
            value: f.inStockOnly,
            onChanged: (v) => filters.value = (categories: f.categories, inStockOnly: v),
          ),
        ],
      ),
    ),
    actions: [
      ValueListenableBuilder<Filters>(
        valueListenable: filters,
        builder: (context, f, _) => ContrastButton(
          label: 'Show ${ContrastFormat.plural(countFor(f), 'result')}',
          onPressed: () => Navigator.pop(context, f),
        ),
      ),
      ContrastButton(
        label: 'Clear all',
        variant: ContrastButtonVariant.tertiary,
        onPressed: () => filters.value = (categories: const {}, inStockOnly: false),
      ),
    ],
  ).whenComplete(filters.dispose);
}
```

Two or three filters? Show chips on the page instead of a sheet.

## Permission prompt (pre-permission sheet)

Ask when the feature needs it, explain why in your own UI first, then call the system prompt; on denial give a way forward.

<!-- snippet: permission -->
```dart
/// Explains why in your own UI first; only then shows the system prompt.
Future<void> askForLocation(
  BuildContext context,
  Future<bool> Function() requestSystemPermission,
) async {
  final proceed = await ContrastBottomSheet.show<bool>(
    context,
    title: 'Find shops near you',
    actions: [
      ContrastButton(label: 'Continue', onPressed: () => Navigator.pop(context, true)),
      ContrastButton(
        label: 'Not now',
        variant: ContrastButtonVariant.tertiary,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ContrastIcon(ContrastIcons.location, size: ContrastSize.iconLg),
        ContrastSpace.gapLg,
        Text(
          'We use your location only to show shops that deliver to you. '
          'We never share it. You can change this in Settings.',
          style: context.type.bodyLarge,
        ),
      ],
    ),
  );
  if (proceed != true) return;
  final granted = await requestSystemPermission();
  if (!granted && context.mounted) {
    ContrastToast.show(
      context,
      'Location is off. Turn it on in Settings to see nearby shops.',
      status: ContrastStatus.info,
      actionLabel: 'Settings',
      onAction: () {}, // open the app's system settings page
    );
  }
}
```

## Notifications list

<!-- snippet: notifications -->
```dart
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _items = [
    (id: 1, title: 'Your order has shipped', body: 'Desk lamp', unread: true),
    (id: 2, title: 'Rate your purchase', body: 'Oak shelf', unread: false),
  ];
  final _read = <int>{};

  bool _isUnread(({int id, String title, String body, bool unread}) n) =>
      n.unread && !_read.contains(n.id);

  Widget _tile(({int id, String title, String body, bool unread}) n) => ContrastListTile(
    leading: ContrastBadge(
      show: _isUnread(n), // a dot plus the spoken word, not colour
      semanticLabel: 'Unread',
      child: const ContrastIcon(ContrastIcons.ticket),
    ),
    title: n.title,
    subtitle: n.body,
    onTap: () => setState(() => _read.add(n.id)), // then deep-link
  );

  @override
  Widget build(BuildContext context) {
    final fresh = _items.where(_isUnread).toList();
    final earlier = _items.where((n) => !_isUnread(n)).toList();
    return Scaffold(
      appBar: ContrastTopBar(
        title: 'Notifications',
        onBack: () => Navigator.maybePop(context),
        actions: [
          ContrastIconButton(
            icon: ContrastIcons.settings,
            semanticLabel: 'Notification settings',
            variant: ContrastIconButtonVariant.surface,
            onPressed: () {},
          ),
        ],
      ),
      body: fresh.isEmpty && earlier.isEmpty
          ? const ContrastEmptyState(
              icon: ContrastIcons.notifications,
              title: 'No notifications yet',
              message: 'Updates about your orders appear here.',
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: ContrastSpace.lg),
              children: [
                if (fresh.isNotEmpty) ...[
                  Padding(
                    padding: ContrastSpace.pageInsets,
                    child: ContrastSectionHeader(
                      title: 'New',
                      actionLabel: 'Mark all as read',
                      onAction: () => setState(() => _read.addAll(_items.map((n) => n.id))),
                    ),
                  ),
                  for (final n in fresh) _tile(n),
                  ContrastSpace.gapXl,
                ],
                if (earlier.isNotEmpty) ...[
                  const Padding(
                    padding: ContrastSpace.pageInsets,
                    child: ContrastSectionHeader(title: 'Earlier'),
                  ),
                  for (final n in earlier) _tile(n),
                ],
              ],
            ),
    );
  }
}
```

## Infinite list with a loading footer

Load 20–50 per page; prefetch before the end; the footer is a spinner, an end note or a retry.

<!-- snippet: infinite -->
```dart
class FeedList extends StatefulWidget {
  const FeedList({super.key, required this.loadPage});

  /// Loads page [page] (0-based); an empty list means there is no more.
  final Future<List<String>> Function(int page) loadPage;

  @override
  State<FeedList> createState() => _FeedListState();
}

class _FeedListState extends State<FeedList> {
  final _items = <String>[];
  int _page = 0;
  bool _loading = false;
  bool _done = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || _done) return;
    _loading = true;
    try {
      final next = await widget.loadPage(_page);
      _page++;
      _items.addAll(next);
      _done = next.isEmpty;
      _failed = false;
    } catch (_) {
      _failed = true;
    } finally {
      _loading = false;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: (n) {
      if (!_failed && n.metrics.extentAfter < 600) _loadMore(); // prefetch
      return false;
    },
    child: ListView.builder(
      itemCount: _items.length + 1, // the last row is the footer
      itemBuilder: (context, i) {
        if (i < _items.length) {
          return ContrastListTile(title: _items[i], onTap: () {});
        }
        return Padding(
          padding: const EdgeInsets.all(ContrastSpace.lg),
          child: Center(
            child: _failed
                ? ContrastButton(
                    label: 'Try again',
                    icon: ContrastIcons.refresh,
                    variant: ContrastButtonVariant.secondary,
                    onPressed: () {
                      setState(() => _failed = false);
                      _loadMore();
                    },
                  )
                : _done
                ? Text(
                    'You’re all caught up',
                    style: context.type.bodySmall.copyWith(color: context.colors.textSecondary),
                  )
                : const ContrastSpinner(semanticLabel: 'Loading more'),
          ),
        );
      },
    ),
  );
}
```

For tables and large result sets where position matters use `ContrastPagination` (see Table).

## Pull-to-refresh with a skeleton first load

<!-- snippet: refresh -->
```dart
class InboxList extends StatefulWidget {
  const InboxList({super.key, required this.load});

  final Future<List<String>> Function() load;

  @override
  State<InboxList> createState() => _InboxListState();
}

class _InboxListState extends State<InboxList> {
  List<String>? _items; // null until the first load ends

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final items = await widget.load();
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return RefreshIndicator(
      onRefresh: _refresh, // old rows stay visible while it reloads
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(), // pull on short lists
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: items == null
            ? [
                for (var i = 0; i < 6; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: ContrastSpace.lg),
                    child: Row(
                      children: [
                        ContrastSkeleton.circle(),
                        ContrastSpace.gapMd,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FractionallySizedBox(widthFactor: 0.5, child: ContrastSkeleton()),
                              ContrastSpace.gapSm,
                              ContrastSkeleton(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ]
            : [for (final item in items) ContrastListTile(title: item, onTap: () {})],
      ),
    );
  }
}
```

## Date selection

<!-- snippet: date -->
```dart
class DeliveryDate extends StatefulWidget {
  const DeliveryDate({super.key});

  @override
  State<DeliveryDate> createState() => _DeliveryDateState();
}

class _DeliveryDateState extends State<DeliveryDate> {
  DateTime? _date;
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContrastDateField(
          label: 'Delivery date',
          value: _date,
          first: today,
          last: today.add(const Duration(days: 60)),
          helper: 'We deliver Monday to Saturday.',
          error: _submitted && _date == null ? 'Choose a delivery date.' : null,
          onChanged: (d) => setState(() => _date = d),
        ),
        ContrastSpace.gapXl,
        ContrastButton(label: 'Confirm date', onPressed: () => setState(() => _submitted = true)),
      ],
    );
  }
}

// Or open the calendar from any control:
Future<void> pickReturnDate(BuildContext context) async {
  final today = DateUtils.dateOnly(DateTime.now());
  final picked = await ContrastDatePicker.show(
    context,
    initial: today,
    first: today,
    last: today.add(const Duration(days: 30)),
    helpText: 'Return by',
  );
  if (picked != null && context.mounted) {
    ContrastToast.show(context, 'Return by ${ContrastFormat.date(context, picked)}');
  }
}
```

## Table / data display

Tables scroll sideways by themselves; on phones prefer list tiles unless people compare columns.

<!-- snippet: table -->
```dart
class InvoicesTable extends StatefulWidget {
  const InvoicesTable({super.key});

  @override
  State<InvoicesTable> createState() => _InvoicesTableState();
}

class _InvoicesTableState extends State<InvoicesTable> {
  int _sortColumn = 1;
  bool _ascending = false;
  int _page = 1;
  final _rows = [
    (id: 'INV-1042', date: DateTime(2027, 1, 5), amount: 120.0),
    (id: 'INV-1039', date: DateTime(2026, 12, 2), amount: 1289.5),
  ];

  @override
  Widget build(BuildContext context) {
    final rows = [..._rows]
      ..sort((a, b) {
        final c = switch (_sortColumn) {
          0 => a.id.compareTo(b.id),
          1 => a.date.compareTo(b.date),
          _ => a.amount.compareTo(b.amount),
        };
        return _ascending ? c : -c;
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContrastTable(
          columns: const [
            ContrastColumn('Invoice'),
            ContrastColumn('Date'),
            ContrastColumn('Amount', numeric: true), // end-aligned, tabular
          ],
          sortColumnIndex: _sortColumn,
          sortAscending: _ascending,
          onSort: (column, ascending) => setState(() {
            _sortColumn = column;
            _ascending = ascending;
          }),
          rows: [
            for (final r in rows)
              ContrastDataRow(
                cells: [
                  r.id,
                  ContrastFormat.isoDate(r.date), // ISO dates in tables
                  ContrastFormat.currency(r.amount, 'USD'),
                ],
              ),
          ],
        ),
        ContrastSpace.gapLg,
        ContrastPagination(
          page: _page,
          pageCount: 12,
          onPageChanged: (p) => setState(() => _page = p),
        ),
      ],
    );
  }
}
```

## Reviews

<!-- snippet: reviews -->
```dart
class ProductReviews extends StatefulWidget {
  const ProductReviews({super.key});

  @override
  State<ProductReviews> createState() => _ProductReviewsState();
}

class _ProductReviewsState extends State<ProductReviews> {
  int _stars = 0; // 0 = not rated yet

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ContrastRatingSummary(
        average: 4.6,
        count: 1204,
        distribution: [0.72, 0.17, 0.06, 0.03, 0.02], // 5 stars first
      ),
      ContrastSpace.gapXl,
      ContrastReviewCard(
        name: 'Lina K.',
        date: ContrastFormat.date(context, DateTime(2027, 1, 5)),
        rating: 5,
        text:
            'Warm, even light and simple to assemble. The base is heavy '
            'enough that it never tips, and the switch is easy to find.',
      ),
      ContrastSpace.gapXxl,
      const ContrastSectionHeader(title: 'Rate this product'),
      ContrastRatingInput(value: _stars, onChanged: (v) => setState(() => _stars = v)),
    ],
  );
}
```

## Tickets, passes and vouchers

<!-- snippet: tickets -->
```dart
class OrderTickets extends StatelessWidget {
  const OrderTickets({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ContrastTicket(
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ContrastTicketHeader(title: 'Order #1042', status: 'Ready'),
            ContrastSpace.gapLg,
            const ContrastTicketRoute(from: 'Warehouse', to: 'Home', middle: '1 day'),
            ContrastSpace.gapLg,
            ContrastTicketFacts(
              facts: [('Items', '3'), ('Total', ContrastFormat.currency(120, 'USD'))],
            ),
          ],
        ),
        stub: const ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show this at pickup'),
      ),
      ContrastSpace.gapXl,
      const ContrastPass(
        title: 'Design conference',
        status: 'Confirmed',
        code: 'DC-2027',
        details: [(ContrastIcons.calendar, 'Jan 5, 09:00'), (ContrastIcons.location, 'Hall B')],
      ),
      ContrastSpace.gapXl,
      ContrastVoucher(
        amount: '20%',
        title: 'Off your next order',
        code: 'WELCOME20',
        expiry: 'Valid until Feb 1',
        onCopy: () => ContrastToast.show(context, 'Code copied'),
      ),
    ],
  );
}
```

## Destructive actions: confirm or undo

<!-- snippet: destructive -->
```dart
Future<void> deleteAddress(BuildContext context, VoidCallback delete) async {
  final ok = await ContrastDialog.destructive(
    context,
    title: 'Delete this address?',
    message: 'It will be removed from your account. This cannot be undone.',
    confirmLabel: 'Delete address', // repeat the verb, never "OK"
  );
  if (!ok || !context.mounted) return;
  delete();
  ContrastToast.show(context, 'Address deleted', status: ContrastStatus.success);
}

// Reversible? Skip the dialog and offer Undo.
void archiveOrder(BuildContext context, VoidCallback archive, VoidCallback undo) {
  archive();
  ContrastToast.show(context, 'Order archived', actionLabel: 'Undo', onAction: undo);
}
```

## Moving between pages

A card that opens its own page grows into it; steps slide; top-level sections fade (`ContrastTabSwitcher`, in the starter app's shell). Anything else: push a route.

<!-- snippet: transitions -->
```dart
/// A card that grows into its own page. `onBack` shrinks it back.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.number, required this.summary});

  final String number;
  final String summary;

  @override
  Widget build(BuildContext context) => ContrastOpenCard<void>(
    useRootNavigator: true, // cover the bottom navigation
    cardBuilder: (context, open) => ContrastCard(
      onTap: open,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order $number', style: context.type.titleSmall),
          Text(summary, style: context.type.bodyMedium),
        ],
      ),
    ),
    pageBuilder: (context, close) => ContrastListPage(
      title: 'Order $number',
      onBack: close, // this transition has no iOS back swipe
      children: [
        ContrastKeyValueCard(title: 'Summary', rows: [('Items', summary)]),
      ],
    ),
  );
}

/// Steps that slide. Typed values live here: a step that leaves is disposed.
class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key});

  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  int _step = 0;
  String _name = '';

  @override
  Widget build(BuildContext context) => ContrastListPage(
    title: 'Set up',
    onBack: _step == 0 ? () => Navigator.maybePop(context) : () => setState(() => _step--),
    bottomBar: ContrastActionFooter(
      actionLabel: _step == 0 ? 'Next' : 'Finish',
      onAction: () => _step == 0 ? setState(() => _step++) : Navigator.maybePop(context),
    ),
    children: [
      ContrastStepIndicator(steps: const ['Your name', 'Check'], current: _step),
      ContrastSpace.gapXl,
      ContrastStepSwitcher(
        index: _step,
        child: _step == 0
            ? ContrastTextField(label: 'Name', initialValue: _name, onChanged: (v) => _name = v)
            : ContrastInfoRow(label: 'Name', value: _name.isEmpty ? 'Not given' : _name),
      ),
    ],
  );
}
```

## A custom control with `ContrastTappable`

Only when no component fits. An outline on the pale fill for selected, the focus ring follows the shape, 48dp target, spoken name and state.

<!-- snippet: tappable -->
```dart
class SizeOption extends StatelessWidget {
  const SizeOption({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ContrastTappable(
      onTap: onTap,
      selected: selected, // announced as selected
      semanticLabel: 'Size $label',
      focusShape: ContrastShape.circle, // the focus ring follows the mark
      child: SizedBox.square(
        dimension: ContrastSize.minTouch,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: selected ? c.surfaceSelected : c.surface,
            shape: CircleBorder(
              side: BorderSide(
                color: selected ? c.borderSelected : c.borderStrong,
                width: selected ? ContrastStroke.selected : ContrastStroke.hairline,
              ),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: context.type.labelLarge.copyWith(
                color: selected ? c.onSurfaceSelected : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```
