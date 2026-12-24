# Contrast screen templates

Complete, compile-checked screens: copy one, rename it, swap in your data. Every block compiles against Contrast and is pumped in light/dark, LTR/RTL and 200% text by `test/skill_recipes_test.dart` in the Contrast repository. Each data screen shows its loading, empty, error and offline states (see [recipes.md › Loading, empty, error and offline](recipes.md#loading-empty-error-and-offline)).

**Templates:** [App shell](#app-shell-island-navigation) · [Home / feed](#home--feed) · [List](#list-search-filter-count-states) · [Detail](#detail) · [Form](#form) · [Settings](#settings) · [Checkout](#checkout) · [Sign-in](#sign-in-with-errors) · [Onboarding](#onboarding) · [Search results](#search-results) · [Profile](#profile) · [Chat](#chat) · [Empty first-run](#empty-first-run)

Each template is a complete screen. Spacing: 16 page margin, 24 between groups, 32 between sections, 8–12 inside groups.

## App shell (island navigation)

Top-level tabs share one `Scaffold(extendBody: true)` with the island. Tab pages are their own `Scaffold` without `bottomNavigationBar`; the shell’s island height reaches them as bottom `MediaQuery` padding, which `SliverSafeArea(top: false)` (or a `ListView` with no `padding`) turns into scrollable space, so content scrolls under the island and the last item clears it.

<!-- snippet: app-shell -->
```dart
const appDestinations = [
  ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
  ContrastDestination(icon: ContrastIcons.ticket, label: 'Orders'),
  ContrastDestination(icon: ContrastIcons.bookmark, label: 'Saved'),
  ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
];

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true, // content scrolls under the floating island
    body: IndexedStack(
      index: _tab, // keeps each tab's scroll position
      children: const [HomeScreen(), OrdersScreen(), SavedFirstRunScreen(), ProfileScreen()],
    ),
    bottomNavigationBar: ContrastBottomNav(
      destinations: appDestinations,
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
    ),
  );
}
```

## Home / feed

Frosted sliver header · large heading · carousel · 32 · section header with “See all” · cards 12 apart.

<!-- snippet: home -->
```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        ContrastSliverHeader(
          title: 'Explore',
          revealTitle: true, // the page opens with its own large heading
          actions: [
            ContrastIconButton(
              icon: ContrastIcons.search,
              semanticLabel: 'Search',
              variant: ContrastIconButtonVariant.surface,
              onPressed: () {},
            ),
          ],
        ),
        SliverSafeArea(
          top: false, // bottom inset = the island, so the last card clears it
          sliver: SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ContrastSpace.lg,
              ContrastSpace.sm,
              ContrastSpace.lg,
              ContrastSpace.xxl,
            ),
            sliver: SliverList.list(
              children: [
                Semantics(header: true, child: Text('Explore', style: context.type.headlineMedium)),
                ContrastSpace.gapLg,
                ContrastCarousel(
                  count: 3,
                  itemBuilder: (context, i) => ColoredBox(
                    color: context.colors.surfaceMuted, // your image here
                    child: Center(child: Text('Slide ${i + 1}')),
                  ),
                ),
                ContrastSpace.gapXxl,
                ContrastSectionHeader(
                  title: 'Popular now',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
                ContrastSpace.gapSm,
                for (final title in const ['Desk lamp', 'Oak shelf']) ...[
                  ContrastCard(
                    onTap: () {},
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.type.titleMedium),
                        ContrastSpace.gapXs,
                        const ContrastRating(value: 4.6, count: 128),
                        ContrastSpace.gapSm,
                        ContrastPrice(amount: ContrastFormat.currency(49, 'USD')),
                      ],
                    ),
                  ),
                  ContrastSpace.gapMd,
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
```

## List (search, filter, count, states)

Search pill · 12 · filter chips · 12 · count in words (live region) · 8 · skeletons / no-results state / rows in one card.

<!-- snippet: list -->
```dart
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.loading = false});

  final bool loading;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  bool _openOnly = false;
  final _orders = [
    (title: 'Desk lamp', total: 120.0, date: DateTime(2027, 1, 5), open: true),
    (title: 'Oak shelf', total: 89.5, date: DateTime(2026, 12, 2), open: false),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.toLowerCase();
    final results = [
      for (final o in _orders)
        if (o.title.toLowerCase().contains(q) && (!_openOnly || o.open)) o,
    ];
    return Scaffold(
      appBar: const ContrastTopBar(title: 'Orders'),
      body: CustomScrollView(
        slivers: [
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.all(ContrastSpace.lg),
              sliver: SliverList.list(
                children: [
                  ContrastSearchField(
                    hint: 'Search orders',
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                  ),
                  ContrastSpace.gapMd,
                  Wrap(
                    spacing: ContrastSpace.sm,
                    runSpacing: ContrastSpace.sm,
                    children: [
                      ContrastChip(
                        label: 'Open',
                        selected: _openOnly,
                        onSelected: (v) => setState(() => _openOnly = v),
                      ),
                    ],
                  ),
                  ContrastSpace.gapMd,
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      ContrastFormat.plural(results.length, 'order'),
                      style: context.type.labelMedium,
                    ),
                  ),
                  ContrastSpace.gapSm,
                  if (widget.loading)
                    for (var i = 0; i < 4; i++) ...[
                      const ContrastSkeleton(height: ContrastSize.controlLg),
                      ContrastSpace.gapSm,
                    ]
                  else if (results.isEmpty)
                    ContrastEmptyState(
                      kind: ContrastEmptyKind.noResults,
                      title: 'No orders found',
                      message: 'Try another word or clear the filters.',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _openOnly = false;
                      }),
                    )
                  else
                    ContrastCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final o in results)
                            ContrastListTile(
                              title: o.title,
                              subtitle: ContrastFormat.date(context, o.date),
                              trailing: Text(
                                ContrastFormat.currency(o.total, 'USD'),
                                style: context.type.bodyMedium.tabular,
                              ),
                              onTap: () {},
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Detail

Back + ≤ 2 surface actions (rest in the menu) · status tag · title · price · 24 · facts card · 32 · timeline · one primary action pinned at the bottom.

<!-- snippet: detail -->
```dart
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Order #1042',
      onBack: () => Navigator.maybePop(context),
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.share,
          semanticLabel: 'Share',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
        ContrastMenu(
          variant: ContrastIconButtonVariant.surface,
          items: [
            ContrastMenuItem(label: 'Edit order', icon: ContrastIcons.edit, onSelected: () {}),
            ContrastMenuItem(
              label: 'Cancel order',
              destructive: true, // destructive items go last
              onSelected: () {},
            ),
          ],
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: ContrastTag(label: 'Shipped', status: ContrastStatus.success),
        ),
        ContrastSpace.gapMd,
        Text('Desk lamp', style: context.type.headlineSmall),
        ContrastSpace.gapXs,
        ContrastPrice(amount: ContrastFormat.currency(120, 'USD'), large: true),
        ContrastSpace.gapXl,
        const ContrastKeyValueCard(
          title: 'Delivery',
          rows: [('Carrier', 'Parcel Co.'), ('Arrives', 'Tuesday')],
        ),
        ContrastSpace.gapXxl,
        const ContrastSectionHeader(title: 'Tracking'),
        ContrastSpace.gapSm,
        const ContrastTimeline(
          items: [
            ContrastTimelineItem(title: 'Ordered', time: 'Jan 3', done: true),
            ContrastTimelineItem(title: 'Shipped', time: 'Jan 4', done: true),
            ContrastTimelineItem(title: 'Delivered', detail: 'Expected Tue'),
          ],
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        child: ContrastButton(
          label: 'Track parcel',
          expand: true,
          size: ContrastButtonSize.large,
          onPressed: () {},
        ),
      ),
    ),
  );
}
```

## Form

One column · error summary notice at the top after submit · label above every field · 16 between fields · optional fields marked · primary at the end, never disabled.

<!-- snippet: form -->
```dart
class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _name = TextEditingController();
  final _street = TextEditingController();
  bool _submitted = false; // validate on submit first, then live
  bool _isDefault = true;

  String? _required(TextEditingController c, String what) =>
      _submitted && c.text.trim().isEmpty ? 'Enter $what.' : null;

  @override
  void dispose() {
    _name.dispose();
    _street.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nameError = _required(_name, 'your full name');
    final streetError = _required(_street, 'a street and house number');
    final errors = [nameError, streetError].nonNulls.length;
    return Scaffold(
      appBar: ContrastTopBar(title: 'New address', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          if (errors > 0) ...[
            ContrastNotice(
              status: ContrastStatus.error,
              title: 'Fix ${ContrastFormat.plural(errors, 'error')} to continue',
              message: 'Each field below says what to change.',
            ),
            ContrastSpace.gapXl,
          ],
          ContrastTextField(
            label: 'Full name',
            controller: _name,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            error: nameError,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapLg,
          ContrastTextField(
            label: 'Street and number',
            controller: _street,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.streetAddressLine1],
            error: streetError,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapLg,
          const ContrastTextField(
            label: 'Postcode',
            optional: true, // mark the few optional fields, not required ones
            keyboardType: TextInputType.number,
            autofillHints: [AutofillHints.postalCode],
          ),
          ContrastSpace.gapLg,
          ContrastCheckbox(
            label: 'Use as my default address',
            value: _isDefault,
            onChanged: (v) => setState(() => _isDefault = v ?? false),
          ),
          ContrastSpace.gapXl,
          ContrastButton(
            label: 'Save address',
            expand: true,
            size: ContrastButtonSize.large,
            onPressed: () => setState(() => _submitted = true), // never disabled
          ),
        ],
      ),
    );
  }
}
```

## Settings

Section headers · switches in one card, navigation rows with current value and chevron in another · sign out and delete account last, delete confirmed.

<!-- snippet: settings -->
```dart
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push = true;
  bool _email = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(title: 'Settings', onBack: () => Navigator.maybePop(context)),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        const ContrastSectionHeader(title: 'Notifications'),
        ContrastSpace.gapSm,
        ContrastCard(
          // Switch rows have no side padding; list tiles bring their own 16.
          padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
          child: Column(
            children: [
              ContrastSwitch(
                label: 'Order updates',
                value: _push,
                onChanged: (v) => setState(() => _push = v),
              ),
              ContrastSwitch(
                label: 'Newsletter',
                description: 'Once a month',
                value: _email,
                onChanged: (v) => setState(() => _email = v),
              ),
            ],
          ),
        ),
        ContrastSpace.gapXxl,
        const ContrastSectionHeader(title: 'General'),
        ContrastSpace.gapSm,
        ContrastCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ContrastListTile(
                title: 'Language',
                subtitle: 'English', // show the current value
                leadingIcon: ContrastIcons.language,
                showChevron: true,
                onTap: () {},
              ),
              const ContrastDivider(indent: ContrastSpace.lg),
              ContrastListTile(
                title: 'Privacy',
                leadingIcon: ContrastIcons.lock,
                showChevron: true,
                onTap: () {},
              ),
            ],
          ),
        ),
        ContrastSpace.gapXxl,
        ContrastCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ContrastListTile(title: 'Sign out', leadingIcon: ContrastIcons.logout, onTap: () {}),
              const ContrastDivider(indent: ContrastSpace.lg),
              ContrastListTile(
                title: 'Delete account',
                destructive: true, // last, and confirmed
                onTap: () => ContrastDialog.destructive(
                  context,
                  title: 'Delete your account?',
                  message:
                      'Your orders and saved items will be removed. '
                      'This cannot be undone.',
                  confirmLabel: 'Delete account',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
```

## Checkout

Step indicator · choices · itemised summary · lock + plain words · sticky `ContrastActionFooter` (no island). On the final step the action names the amount (“Pay USD 129.00”).

<!-- snippet: checkout -->
```dart
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _delivery = 'standard';

  @override
  Widget build(BuildContext context) {
    final shipping = _delivery == 'express' ? 9.0 : 0.0;
    final total = 120 + shipping;
    return Scaffold(
      appBar: ContrastTopBar(title: 'Checkout', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          const ContrastStepIndicator(
            steps: ['Basket', 'Delivery', 'Payment'],
            current: 1, // 0-based
          ),
          ContrastSpace.gapXl,
          ContrastRadioGroup<String>(
            label: 'Delivery',
            value: _delivery,
            onChanged: (v) => setState(() => _delivery = v ?? _delivery),
            options: const [
              ContrastOption(value: 'standard', label: 'Standard', description: '3–5 days · Free'),
              ContrastOption(
                value: 'express',
                label: 'Express',
                description: 'Tomorrow · USD 9.00',
              ),
            ],
          ),
          ContrastSpace.gapXl,
          ContrastKeyValueCard(
            title: 'Summary',
            rows: [
              ('Subtotal', ContrastFormat.currency(120, 'USD')),
              ('Delivery', shipping == 0 ? 'Free' : ContrastFormat.currency(9, 'USD')),
            ],
          ),
          ContrastSpace.gapLg,
          Row(
            children: [
              const ContrastIcon(ContrastIcons.lock, size: ContrastSize.iconSm),
              ContrastSpace.gapSm,
              Expanded(
                child: Text(
                  'Payment is encrypted.',
                  style: context.type.bodySmall.copyWith(color: context.colors.textSecondary),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: ContrastActionFooter(
        totalLabel: 'Total',
        total: ContrastFormat.currency(total, 'USD'),
        actionLabel: 'Continue',
        onAction: () {},
      ),
    );
  }
}
```

## Sign-in (with errors)

Heading · error notice (field count, or the server’s sentence) · email · password with show/hide · “Forgot password?” tertiary · large primary · “or” divider · secondary “Create account”. Validates on submit, then live; keeps what was typed.

<!-- snippet: sign-in -->
```dart
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.signIn});

  /// Resolves with an error sentence from the server, or null on success.
  final Future<String?> Function(String email, String password) signIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitted = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _serverError;

  String? get _emailError {
    if (!_submitted) return null;
    if (_email.text.trim().isEmpty) return 'Enter your email address.';
    if (!_email.text.contains('@')) {
      return 'Enter an email address like name@example.com.';
    }
    return null;
  }

  String? get _passwordError =>
      _submitted && _password.text.isEmpty ? 'Enter your password.' : null;

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _serverError = null;
    });
    if (_emailError != null || _passwordError != null) return;
    setState(() => _busy = true);
    final error = await widget.signIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _serverError = error; // keep what they typed
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fieldErrors = [_emailError, _passwordError].nonNulls.length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(ContrastSpace.lg),
          children: [
            ContrastSpace.gapXxl,
            Semantics(header: true, child: Text('Sign in', style: context.type.headlineMedium)),
            ContrastSpace.gapSm,
            Text(
              'Welcome back.',
              style: context.type.bodyLarge.copyWith(color: context.colors.textSecondary),
            ),
            ContrastSpace.gapXl,
            if (fieldErrors > 0 || _serverError != null) ...[
              ContrastNotice(
                status: ContrastStatus.error,
                title: _serverError == null
                    ? 'Fix ${ContrastFormat.plural(fieldErrors, 'error')} '
                          'to continue'
                    : 'We could not sign you in',
                message: _serverError ?? 'Each field below says what to fix.',
              ),
              ContrastSpace.gapXl,
            ],
            ContrastTextField(
              label: 'Email',
              controller: _email,
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              error: _emailError,
              onChanged: (_) => setState(() {}),
            ),
            ContrastSpace.gapLg,
            ContrastTextField(
              label: 'Password',
              controller: _password,
              obscure: !_showPassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              error: _passwordError,
              suffix: ContrastIconButton(
                icon: _showPassword ? ContrastIcons.hidden : ContrastIcons.visible,
                semanticLabel: _showPassword ? 'Hide password' : 'Show password',
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ContrastButton(
                label: 'Forgot password?',
                variant: ContrastButtonVariant.tertiary,
                onPressed: () {},
              ),
            ),
            ContrastSpace.gapLg,
            ContrastButton(
              label: 'Sign in',
              expand: true,
              size: ContrastButtonSize.large,
              loading: _busy,
              onPressed: _submit,
            ),
            ContrastSpace.gapXl,
            const ContrastDivider(label: 'or'),
            ContrastSpace.gapXl,
            ContrastButton(
              label: 'Create account',
              variant: ContrastButtonVariant.secondary,
              expand: true,
              size: ContrastButtonSize.large,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
```

## Onboarding

≤ 3 pages, one idea each · Skip always visible (end edge) · icon 48 · `displaySmall` title · body · page dots · large primary “Next” → “Get started”. Each page scrolls at 200%. Ask for permissions later, in context ([recipes.md › Permission prompt](recipes.md#permission-prompt-pre-permission-sheet)).

<!-- snippet: onboarding -->
```dart
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      icon: ContrastIcons.search,
      title: 'Find what you need',
      body: 'Browse thousands of items from shops near you.',
    ),
    (
      icon: ContrastIcons.cart,
      title: 'Order in a few taps',
      body: 'Pay securely and follow every step of delivery.',
    ),
    (
      icon: ContrastIcons.notifications,
      title: 'Only what matters',
      body: 'We tell you when your order moves. Nothing else.',
    ),
  ];
  final _controller = PageController();
  int _page = 0;

  bool get _last => _page == _pages.length - 1;

  void _next() {
    if (_last) {
      widget.onDone();
      return;
    }
    final d = ContrastMotion.of(context, ContrastMotion.slow);
    d ==
            Duration
                .zero // reduce motion: animate* asserts on a zero duration
        ? _controller.jumpToPage(_page + 1)
        : _controller.nextPage(duration: d, curve: ContrastMotion.standard);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: ContrastSpace.sm),
              child: ContrastButton(
                label: 'Skip',
                variant: ContrastButtonVariant.tertiary,
                onPressed: widget.onDone,
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final p in _pages)
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(ContrastSpace.xl),
                    child: Column(
                      children: [
                        ContrastSpace.gapXxl,
                        ContrastIcon(p.icon, size: ContrastSize.iconXl),
                        ContrastSpace.gapXl,
                        Semantics(
                          header: true,
                          child: Text(
                            p.title,
                            textAlign: TextAlign.center,
                            style: context.type.displaySmall,
                          ),
                        ),
                        ContrastSpace.gapMd,
                        Text(
                          p.body,
                          textAlign: TextAlign.center,
                          style: context.type.bodyLarge.copyWith(
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          ContrastPageDots(
            count: _pages.length,
            index: _page,
            semanticLabel: 'Page',
            onTap: _controller.jumpToPage,
          ),
          Padding(
            padding: const EdgeInsets.all(ContrastSpace.lg),
            child: ContrastButton(
              label: _last ? 'Get started' : 'Next',
              expand: true,
              size: ContrastButtonSize.large,
              onPressed: _next,
            ),
          ),
        ],
      ),
    ),
  );
}
```

## Search results

Search pill with the query · chips · “2 results for ‘lamp’” in a live region · result cards (title, rating with count, price, sold-out tag) · no-results state with “Clear filters”.

<!-- snippet: search -->
```dart
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _query = TextEditingController(text: 'lamp');
  bool _inStock = false;
  final _products = [
    (name: 'Desk lamp', price: 49.0, rating: 4.6, reviews: 128, stock: true),
    (name: 'Floor lamp', price: 129.0, rating: 4.2, reviews: 40, stock: false),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    final results = [
      for (final p in _products)
        if (p.name.toLowerCase().contains(q) && (!_inStock || p.stock)) p,
    ];
    return Scaffold(
      appBar: ContrastTopBar(title: 'Search', onBack: () => Navigator.maybePop(context)),
      body: ListView(
        padding: const EdgeInsets.all(ContrastSpace.lg),
        children: [
          ContrastSearchField(
            hint: 'Search products',
            controller: _query,
            onChanged: (_) => setState(() {}),
          ),
          ContrastSpace.gapMd,
          Wrap(
            spacing: ContrastSpace.sm,
            runSpacing: ContrastSpace.sm,
            children: [
              ContrastChip(
                label: 'In stock',
                selected: _inStock,
                onSelected: (v) => setState(() => _inStock = v),
              ),
            ],
          ),
          ContrastSpace.gapMd,
          Semantics(
            liveRegion: true,
            child: Text(
              '${ContrastFormat.plural(results.length, 'result')} for '
              '“${ContrastFormat.isolate(_query.text.trim())}”',
              style: context.type.labelMedium,
            ),
          ),
          ContrastSpace.gapSm,
          if (results.isEmpty)
            ContrastEmptyState(
              kind: ContrastEmptyKind.noResults,
              title: 'No products found',
              message: 'Try a different word or clear the filters.',
              actionLabel: 'Clear filters',
              onAction: () => setState(() => _inStock = false),
            ),
          for (final p in results) ...[
            ContrastCard(
              onTap: () {},
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: context.type.titleMedium),
                  ContrastSpace.gapXs,
                  ContrastRating(value: p.rating, count: p.reviews),
                  ContrastSpace.gapSm,
                  Wrap(
                    spacing: ContrastSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ContrastPrice(amount: ContrastFormat.currency(p.price, 'USD')),
                      if (!p.stock)
                        const ContrastTag(label: 'Sold out', variant: ContrastTagVariant.outline),
                    ],
                  ),
                ],
              ),
            ),
            ContrastSpace.gapMd,
          ],
        ],
      ),
    );
  }
}
```

## Profile

Avatar 56 + name + isolated email · secondary “Edit profile” · 32 · section header · rows in one card.

<!-- snippet: profile -->
```dart
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Account',
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.settings,
          semanticLabel: 'Settings',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
      ],
    ),
    body: CustomScrollView(
      slivers: [
        SliverSafeArea(
          top: false,
          sliver: SliverPadding(
            padding: const EdgeInsets.all(ContrastSpace.lg),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const ContrastAvatar(name: 'Sara Ahmed', size: ContrastSize.avatarLg),
                    ContrastSpace.gapLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sara Ahmed', style: context.type.titleLarge),
                          Text(
                            ContrastFormat.isolate('sara@example.com'),
                            style: context.type.bodyMedium.copyWith(
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ContrastSpace.gapLg,
                ContrastButton(
                  label: 'Edit profile',
                  variant: ContrastButtonVariant.secondary,
                  expand: true,
                  onPressed: () {},
                ),
                ContrastSpace.gapXxl,
                const ContrastSectionHeader(title: 'Activity'),
                ContrastSpace.gapSm,
                ContrastCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (icon, label) in const [
                        (ContrastIcons.ticket, 'Orders'),
                        (ContrastIcons.location, 'Addresses'),
                        (ContrastIcons.card, 'Payment methods'),
                      ])
                        ContrastListTile(
                          title: label,
                          leadingIcon: icon,
                          showChevron: true,
                          onTap: () {},
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
```

## Chat

Top bar with the person and a call action · reversed list (newest at the bottom) · bubbles 8 apart · typing indicator · composer in a bottom `SafeArea` so the keyboard pushes it up.

<!-- snippet: chat -->
```dart
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messages = [
    (text: 'Is the lamp still available?', mine: true, time: '09:41'),
    (text: 'Yes — I can ship it today.', mine: false, time: '09:43'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'Alex Morgan',
      onBack: () => Navigator.maybePop(context),
      actions: [
        ContrastIconButton(
          icon: ContrastIcons.phone,
          semanticLabel: 'Call Alex',
          variant: ContrastIconButtonVariant.surface,
          onPressed: () {},
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: ListView(
            reverse: true, // newest at the bottom, stays put with the keyboard
            padding: const EdgeInsets.all(ContrastSpace.lg),
            children: [
              const ContrastTypingIndicator(label: 'Alex is typing'),
              for (final m in _messages.reversed)
                Padding(
                  padding: const EdgeInsets.only(top: ContrastSpace.sm),
                  child: ContrastChatBubble(
                    text: m.text,
                    mine: m.mine,
                    time: m.time,
                    status: m.mine ? ContrastMessageStatus.read : null,
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: ContrastChatComposer(
            onSend: (text) => setState(() => _messages.add((text: text, mine: true, time: 'Now'))),
            onAttach: () {},
          ),
        ),
      ],
    ),
  );
}
```

## Empty first-run

Centred empty state in the space above the island: icon, title that invites, one sentence, one action.

<!-- snippet: first-run -->
```dart
class SavedFirstRunScreen extends StatelessWidget {
  const SavedFirstRunScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const ContrastTopBar(title: 'Saved'),
    body: SafeArea(
      top: false, // centres the message in the space above the island
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ContrastSpace.xl),
          child: ContrastEmptyState(
            icon: ContrastIcons.bookmark,
            title: 'Save what you love',
            message: 'Tap the bookmark on any item to find it here later.',
            actionLabel: 'Browse items',
            onAction: () {},
          ),
        ),
      ),
    ),
  );
}
```
