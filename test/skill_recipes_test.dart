// dart format width=100
// GUARDS THE CLAUDE CODE SKILL — update the two together.
//
// Every ```dart block in the skill (plugin/skills/**/*.md, plugin/agents/*.md
// and the root SKILL.md pointer) is preceded by `<!-- snippet: id -->` and
// must equal (ignoring whitespace and trailing commas) the code between
// `// skill:begin id` and `// skill:end id` in this file; regions with the
// same id are joined in order, and each id is used in exactly one file. Edit
// the code here, run `dart format test`, then
// `python3 tool/sync_skill_snippets.py` to copy it into the skill. The tests
// below compile every snippet, run the guardrail checker on it, and pump it
// in light and dark, LTR and RTL (Arabic locale), at text scale 1 and 2,
// failing on any exception or overflow. The skill's references/GUIDELINES.md,
// TOKENS.md and COMPONENTS.md must be verbatim copies of docs/.

import 'dart:async';
import 'dart:io';

// skill:begin wrap-app
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// skill:end wrap-app
// ignore: directives_ordering
import 'package:contrast/src/check/checker.dart';
import 'package:flutter_test/flutter_test.dart';

// ── 3. Wrap the app ─────────────────────────────────────────────────────────

// skill:begin wrap-app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ContrastTheme.material(ContrastTheme.light),
    darkTheme: ContrastTheme.material(ContrastTheme.dark),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: const AppShell(),
  );
}
// skill:end wrap-app

// ── Screen templates ────────────────────────────────────────────────────────

// skill:begin app-shell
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
// skill:end app-shell

// skill:begin home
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
                    color: context.colors.skeleton, // your image here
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
// skill:end home

// skill:begin list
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
// skill:end list

// skill:begin detail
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
// skill:end detail

// skill:begin form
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
// skill:end form

// skill:begin settings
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
// skill:end settings

// skill:begin checkout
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
// skill:end checkout

// skill:begin sign-in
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
// skill:end sign-in

// skill:begin onboarding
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
// skill:end onboarding

// skill:begin search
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
// skill:end search

// skill:begin profile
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
// skill:end profile

// skill:begin chat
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
// skill:end chat

// skill:begin first-run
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
// skill:end first-run

// ── Recipes ─────────────────────────────────────────────────────────────────

// skill:begin states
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
// skill:end states

// skill:begin segmented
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
// skill:end segmented

// skill:begin tabs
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
// skill:end tabs

// skill:begin filters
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
// skill:end filters

// skill:begin permission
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
// skill:end permission

// skill:begin notifications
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
// skill:end notifications

// skill:begin infinite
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
// skill:end infinite

// skill:begin refresh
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
// skill:end refresh

// skill:begin date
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
// skill:end date

// skill:begin table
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
// skill:end table

// skill:begin reviews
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
// skill:end reviews

// skill:begin tickets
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
// skill:end tickets

// skill:begin destructive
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
// skill:end destructive

// skill:begin transitions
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
// skill:end transitions

// skill:begin tappable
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
// skill:end tappable

// skill:begin brand
@immutable
class BrandAccent extends ThemeExtension<BrandAccent> {
  const BrandAccent({required this.accent});

  final Color accent;

  @override
  BrandAccent copyWith({Color? accent}) => BrandAccent(accent: accent ?? this.accent);

  @override
  BrandAccent lerp(covariant BrandAccent? other, double t) =>
      BrandAccent(accent: Color.lerp(accent, other?.accent, t)!);
}

// `extensions:` replaces the list, so keep the ContrastTheme in it.
final brandedTheme = ContrastTheme.material(ContrastTheme.light).copyWith(
  extensions: [
    ContrastTheme.light,
    // contrast-ignore: hue-color — a brand moment, never state or status.
    const BrandAccent(accent: Color(0xFF0057FF)),
  ],
);

// Brand moments only (logo, illustration, one hero) — never state or status.
Widget brandMark(BuildContext context) => ContrastIcon(
  ContrastIcons.palette,
  size: ContrastSize.iconLg,
  color: Theme.of(context).extension<BrandAccent>()?.accent,
);
// skill:end brand

// skill:begin arabic
class ArabicApp extends StatelessWidget {
  const ArabicApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Declare the font under `flutter: fonts:` in pubspec.yaml first.
    final type = ContrastTypography.withFamily(
      'IBM Plex Sans Arabic',
      fallback: const ['Noto Sans Arabic'], // glyphs the first font lacks
    );
    return MaterialApp(
      locale: const Locale('ar'), // RTL layout + Arabic Material strings
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ContrastTheme.material(ContrastTheme.light.copyWith(typography: type)),
      darkTheme: ContrastTheme.material(ContrastTheme.dark.copyWith(typography: type)),
      home: const OrderSummaryAr(),
    );
  }
}
// skill:end arabic

// skill:begin bidi
class OrderSummaryAr extends StatelessWidget {
  const OrderSummaryAr({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ContrastTopBar(
      title: 'تفاصيل الطلب',
      onBack: () {}, // the back arrow mirrors by itself
    ),
    body: ListView(
      padding: const EdgeInsets.all(ContrastSpace.lg),
      children: [
        // Codes, phone numbers, emails and Latin names: isolate them.
        Text('رقم الطلب ${ContrastFormat.isolate('CX-1042')}'),
        Text('للتواصل ${ContrastFormat.isolate('+966 50 123 4567')}'),
        // Currency is already isolated; dates follow the locale.
        Text('المجموع ${ContrastFormat.currency(120, 'SAR')}'),
        Text('يصل ${ContrastFormat.date(context, DateTime(2027, 1, 5))}'),
        ContrastSpace.gapLg,
        ContrastListTile(
          title: 'العنوان',
          showChevron: true, // chevron points left in RTL
          onTap: () {},
        ),
      ],
    ),
  );
}
// skill:end bidi

// ── Harness ─────────────────────────────────────────────────────────────────

/// A button that runs [onPressed] with a context below the app's
/// navigator and scaffold messenger, for recipes that open overlays.
class _Launch extends StatelessWidget {
  const _Launch(this.label, this.onPressed);

  final String label;
  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) =>
      ContrastButton(label: label, onPressed: () => onPressed(context));
}

void _noop() {}

Future<List<String>> _page(int page) async =>
    page > 1 ? const [] : [for (var i = 0; i < 20; i++) 'Post ${page * 20 + i}'];

/// Every snippet as something to pump. `screen` recipes bring their own
/// Scaffold; the rest are placed on a scrolling page.
final Map<String, ({Widget Function() build, bool screen})> recipes = {
  'app-shell': (build: () => const AppShell(), screen: true),
  'home': (build: () => const HomeScreen(), screen: true),
  'list': (build: () => const OrdersScreen(), screen: true),
  'list (loading)': (build: () => const OrdersScreen(loading: true), screen: true),
  'detail': (build: () => const OrderDetailScreen(), screen: true),
  'form': (build: () => const AddressFormScreen(), screen: true),
  'settings': (build: () => const SettingsScreen(), screen: true),
  'checkout': (build: () => const CheckoutScreen(), screen: true),
  'sign-in': (build: () => SignInScreen(signIn: (_, _) async => null), screen: true),
  'onboarding': (build: () => OnboardingScreen(onDone: () {}), screen: true),
  'search': (build: () => const SearchResultsScreen(), screen: true),
  'profile': (build: () => const ProfileScreen(), screen: true),
  'chat': (build: () => const ChatScreen(), screen: true),
  'first-run': (build: () => const SavedFirstRunScreen(), screen: true),
  'states': (
    build: () => Column(children: [for (final s in LoadState.values) stateView(s, () {})]),
    screen: false,
  ),
  'segmented': (build: () => const TripsSwitcher(), screen: false),
  'tabs': (build: () => const LibraryScreen(), screen: true),
  'filters': (
    build: () => _Launch(
      'Filters',
      (c) => showFilters(c, (
        categories: const {},
        inStockOnly: false,
      ), (f) => 24 - f.categories.length * 6),
    ),
    screen: false,
  ),
  'permission': (
    build: () => _Launch('Near me', (c) => askForLocation(c, () async => false)),
    screen: false,
  ),
  'notifications': (build: () => const NotificationsScreen(), screen: true),
  'infinite': (build: () => const Scaffold(body: FeedList(loadPage: _page)), screen: true),
  'refresh': (build: () => Scaffold(body: InboxList(load: () async => ['Welcome'])), screen: true),
  'refresh (skeleton)': (
    build: () => Scaffold(body: InboxList(load: () => Completer<List<String>>().future)),
    screen: true,
  ),
  'date': (
    build: () => const Column(children: [DeliveryDate(), _Launch('Return date', pickReturnDate)]),
    screen: false,
  ),
  'table': (build: () => const InvoicesTable(), screen: false),
  'reviews': (build: () => const ProductReviews(), screen: false),
  'tickets': (build: () => const OrderTickets(), screen: false),
  'destructive': (
    build: () => Column(
      children: [
        _Launch('Delete', (c) => deleteAddress(c, () {})),
        _Launch('Archive', (c) => archiveOrder(c, () {}, () {})),
      ],
    ),
    screen: false,
  ),
  'transitions': (build: () => const SetupFlow(), screen: true),
  'tappable': (
    build: () => const Wrap(
      children: [
        SizeOption(label: 'S', selected: false, onTap: _noop),
        SizeOption(label: 'M', selected: true, onTap: _noop),
      ],
    ),
    screen: false,
  ),
  'brand': (build: () => const Builder(builder: brandMark), screen: false),
  'bidi': (build: () => const OrderSummaryAr(), screen: true),
};

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  ContrastTheme? theme,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool screen = true,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ContrastTheme.material(theme),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      locale: direction == TextDirection.rtl ? const Locale('ar') : const Locale('en'),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: screen
          ? child
          : Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(ContrastSpace.lg),
                child: child,
              ),
            ),
    ),
  );
  await tester.pump(ContrastMotion.slow);
}

const _skillDir = 'plugin/skills';
const _refs = '$_skillDir/contrast-design-system/references';
const _copiedDocs = ['GUIDELINES.md', 'TOKENS.md', 'COMPONENTS.md'];

/// Markdown files whose ```dart blocks must be checked snippets.
List<File> _skillFiles() {
  final copies = {for (final d in _copiedDocs) '$_refs/$d'};
  final files =
      [...Directory(_skillDir).listSync(recursive: true), ...Directory('plugin/agents').listSync()]
          .whereType<File>()
          .where((f) => f.path.endsWith('.md') && !copies.contains(f.path))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [...files, File('SKILL.md')];
}

/// The ```dart blocks of the skill by snippet id, with the file each is in.
Map<String, List<(String, String)>> _skillBlocks() {
  final blocks = <String, List<(String, String)>>{};
  final re = RegExp(r'<!-- snippet: ([\w-]+) -->\n```dart\n([\s\S]*?)\n```');
  for (final f in _skillFiles()) {
    for (final m in re.allMatches(f.readAsStringSync())) {
      blocks.putIfAbsent(m.group(1)!, () => []).add((f.path, m.group(2)!));
    }
  }
  return blocks;
}

/// The `// skill:begin` regions of this file by id, joined per id.
Map<String, String> _regions() {
  final lines = File('test/skill_recipes_test.dart').readAsLinesSync();
  final out = <String, List<String>>{};
  String? id;
  for (final line in lines) {
    final begin = RegExp(r'^\s*// skill:begin ([\w-]+)$').firstMatch(line);
    if (begin != null) {
      id = begin.group(1);
      out.putIfAbsent(id!, () => []);
      if (out[id]!.isNotEmpty) out[id]!.add('');
      continue;
    }
    if (RegExp(r'^\s*// skill:end ').hasMatch(line)) {
      id = null;
      continue;
    }
    if (id != null) out[id]!.add(line);
  }
  return out.map((k, v) => MapEntry(k, v.join('\n')));
}

String _normalise(String code) => code
    .replaceAllMapped(RegExp(r',(\s*[)\]}])'), (m) => m.group(1)!)
    .replaceAll(RegExp(r'\s+'), '');

void main() {
  group('skill snippets match this file', () {
    final blocks = _skillBlocks();
    final regions = _regions();

    test('every dart block in the skill is a checked snippet', () {
      for (final f in _skillFiles()) {
        final md = f.readAsStringSync();
        final marked = RegExp(r'<!-- snippet: [\w-]+ -->\n```dart\n').allMatches(md).length;
        expect(
          RegExp(r'```dart\n').allMatches(md).length,
          marked,
          reason: 'a ```dart block in ${f.path} lacks its <!-- snippet: id --> marker',
        );
      }
      expect(blocks.keys.toSet(), regions.keys.toSet());
      for (final e in blocks.entries) {
        expect(e.value, hasLength(1), reason: 'snippet "${e.key}" is used in ${e.value}');
      }
    });

    for (final id in regions.keys) {
      test(id, () {
        expect(
          _normalise(blocks[id]?.first.$2 ?? ''),
          _normalise(regions[id]!),
          reason:
              'skill snippet "$id" drifted from '
              'test/skill_recipes_test.dart; run tool/sync_skill_snippets.py',
        );
      });
    }

    test('every snippet passes the guardrail checker', () {
      for (final e in regions.entries) {
        final findings = checkSource(e.value, path: 'snippet ${e.key}');
        expect(findings, isEmpty, reason: findings.join('\n'));
      }
    });

    test('the skill core stays lean (progressive disclosure)', () {
      final core = File('$_skillDir/contrast-design-system/SKILL.md').readAsLinesSync();
      expect(core.length, lessThan(400));
    });

    for (final doc in _copiedDocs) {
      test('references/$doc is a copy of docs/$doc', () {
        expect(
          File('$_refs/$doc').readAsStringSync(),
          File('docs/$doc').readAsStringSync(),
          reason: 'run python3 tool/sync_skill_snippets.py',
        );
      });
    }
  });

  group('recipes render', () {
    for (final entry in recipes.entries) {
      for (final theme in [ContrastTheme.light, ContrastTheme.dark]) {
        for (final dir in TextDirection.values) {
          for (final scale in const [1.0, 2.0]) {
            final name =
                '${entry.key} · ${theme == ContrastTheme.light ? 'light' : 'dark'}'
                ' · ${dir.name} · ${scale}x';
            testWidgets(name, (tester) async {
              await _pump(
                tester,
                entry.value.build(),
                theme: theme,
                direction: dir,
                textScale: scale,
                screen: entry.value.screen,
              );
              expect(tester.takeException(), isNull);
            });
          }
        }
      }
    }

    testWidgets('wrap-app and the Arabic app build', (tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump(ContrastMotion.slow);
      expect(find.byType(AppShell), findsOneWidget);
      await tester.pumpWidget(const ArabicApp());
      await tester.pump(ContrastMotion.slow);
      expect(Directionality.of(tester.element(find.byType(OrderSummaryAr))), TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  });

  group('recipes behave', () {
    for (final dir in TextDirection.values) {
      testWidgets('the last order clears the island · ${dir.name}', (tester) async {
        await _pump(tester, const AppShell(), direction: dir, textScale: 2);
        await tester.tap(find.byKey(const ValueKey('nav-tab-1')));
        await tester.pump(ContrastMotion.slow);
        await tester.drag(find.byType(CustomScrollView).hitTestable(), const Offset(0, -2000));
        await tester.pump(ContrastMotion.slow);
        final island = tester.getRect(find.byKey(const ValueKey('nav-island')));
        expect(tester.getRect(find.text('Oak shelf')).bottom, lessThan(island.top));
      });
    }

    testWidgets('sign-in summarises errors, then shows the server error', (tester) async {
      await _pump(
        tester,
        SignInScreen(
          signIn: (_, _) async =>
              'That email and password do not '
              'match. Check them or reset your password.',
        ),
      );
      await tester.tap(find.text('Sign in').last);
      await tester.pump();
      expect(find.text('Fix 2 errors to continue'), findsOneWidget);
      expect(find.text('Enter your email address.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'a@b.co');
      await tester.enterText(find.byType(TextField).last, 'secret');
      await tester.tap(find.text('Sign in').last);
      await tester.pump();
      await tester.pump();
      expect(find.text('We could not sign you in'), findsOneWidget);
    });

    testWidgets('onboarding pages forward and finishes', (tester) async {
      var done = false;
      await _pump(tester, OnboardingScreen(onDone: () => done = true));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Order in a few taps'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get started'));
      expect(done, isTrue);
    });

    testWidgets('filters sheet counts results live', (tester) async {
      await _pump(tester, recipes['filters']!.build(), screen: false);
      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();
      expect(find.text('Show 24 results'), findsOneWidget);
      await tester.tap(find.text('Lighting'));
      await tester.pump();
      expect(find.text('Show 18 results'), findsOneWidget);
      await tester.tap(find.text('Clear all'));
      await tester.pump();
      expect(find.text('Show 24 results'), findsOneWidget);
    });

    testWidgets('permission: explain first, then a way forward', (tester) async {
      await _pump(tester, recipes['permission']!.build(), screen: false);
      await tester.tap(find.text('Near me'));
      await tester.pumpAndSettle();
      expect(find.text('Find shops near you'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Location is off'), findsOneWidget);
    });

    testWidgets('transitions: steps keep what was typed, a card opens its page', (tester) async {
      await _pump(tester, const SetupFlow());
      await tester.enterText(find.byType(EditableText), 'Noor');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Noor'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
      expect(find.text('Noor'), findsOneWidget);

      await _pump(tester, const OrderCard(number: '#1042', summary: '3 items'), screen: false);
      await tester.tap(find.text('Order #1042'));
      await tester.pumpAndSettle();
      expect(find.text('Summary'), findsOneWidget);
    });

    testWidgets('destructive: confirm, then toast', (tester) async {
      await _pump(tester, recipes['destructive']!.build(), screen: false);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete address'));
      await tester.pumpAndSettle();
      expect(find.text('Address deleted'), findsOneWidget);
    });

    testWidgets('infinite list loads more and ends', (tester) async {
      await _pump(tester, recipes['infinite']!.build());
      await tester.pump();
      expect(find.text('Post 0'), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pump();
        await tester.pump();
      }
      expect(find.text('You’re all caught up'), findsOneWidget);
    });

    testWidgets('notifications: mark all as read', (tester) async {
      await _pump(tester, const NotificationsScreen());
      expect(find.text('New'), findsOneWidget);
      await tester.tap(find.text('Mark all as read'));
      await tester.pump();
      expect(find.text('New'), findsNothing);
    });

    testWidgets('date field opens the calendar', (tester) async {
      await _pump(tester, const DeliveryDate(), screen: false);
      await tester.tap(find.text('Select a date'));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });
}
