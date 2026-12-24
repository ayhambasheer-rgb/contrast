import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

import 'demo.dart';

class PatternsPage extends StatelessWidget {
  const PatternsPage({super.key});

  @override
  Widget build(BuildContext context) => const DemoPage(
    children: [
      DemoSection(
        title: 'Form & validation',
        note:
            'Validate on submit, then live per field. Summarise errors at the top.',
        child: _FormPattern(),
      ),
      DemoSection(
        title: 'List with search & filter',
        note:
            'Filters as chips, the result count in words, an empty state for no results.',
        child: _ListPattern(),
      ),
      DemoSection(
        title: 'Loading, empty, error, offline',
        child: _StatesPattern(),
      ),
      DemoSection(
        title: 'Settings',
        note: 'Switches apply now; rows that open pages have a chevron.',
        child: _SettingsPattern(),
      ),
      DemoSection(
        title: 'Checkout summary',
        note: 'Tabular figures, isolated amounts, totals in bold — no colour.',
        child: _CheckoutPattern(),
      ),
    ],
  );
}

class _FormPattern extends StatefulWidget {
  const _FormPattern();

  @override
  State<_FormPattern> createState() => _FormPatternState();
}

class _FormPatternState extends State<_FormPattern> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _submitted = false;
  bool _terms = false;

  String? get _nameError =>
      _submitted && _name.text.trim().isEmpty ? 'Enter your name.' : null;
  String? get _emailError => _submitted && !_email.text.contains('@')
      ? 'Enter an email address like name@example.com.'
      : null;
  String? get _termsError =>
      _submitted && !_terms ? 'Accept the terms to continue.' : null;

  int get _errorCount =>
      [_nameError, _emailError, _termsError].whereType<String>().length;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_errorCount > 0) ...[
        ContrastNotice(
          status: ContrastStatus.error,
          title:
              'Fix ${ContrastFormat.plural(_errorCount, 'error')} to continue',
          message: 'Each field below says what to change.',
        ),
        ContrastSpace.gapLg,
      ],
      ContrastTextField(
        label: 'Full name',
        controller: _name,
        error: _nameError,
        onChanged: (_) => setState(() {}),
      ),
      ContrastSpace.gapLg,
      ContrastTextField(
        label: 'Email',
        controller: _email,
        hint: 'name@example.com',
        keyboardType: TextInputType.emailAddress,
        error: _emailError,
        onChanged: (_) => setState(() {}),
      ),
      ContrastSpace.gapSm,
      ContrastCheckbox(
        label: 'I accept the terms',
        value: _terms,
        error: _termsError,
        onChanged: (v) => setState(() => _terms = v ?? false),
      ),
      ContrastSpace.gapLg,
      ContrastButton(
        label: 'Create account',
        expand: true,
        onPressed: () {
          setState(() => _submitted = true);
          if (_errorCount == 0) {
            ContrastToast.show(
              context,
              'Account created',
              status: ContrastStatus.success,
            );
          }
        },
      ),
    ],
  );
}

class _ListPattern extends StatefulWidget {
  const _ListPattern();

  @override
  State<_ListPattern> createState() => _ListPatternState();
}

class _ListPatternState extends State<_ListPattern> {
  static const _items = [
    ('Notebook, A5', 'Stationery', 12.0, true),
    ('Desk lamp', 'Lighting', 45.5, false),
    ('Fountain pen', 'Stationery', 89.0, true),
    ('Floor lamp', 'Lighting', 129.0, true),
    ('Paper clips', 'Stationery', 2.5, false),
  ];

  String _query = '';
  bool _inStock = false;

  @override
  Widget build(BuildContext context) {
    final results = _items
        .where((i) => i.$1.toLowerCase().contains(_query.toLowerCase()))
        .where((i) => !_inStock || i.$4)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContrastSearchField(
          hint: 'Search products',
          onChanged: (v) => setState(() => _query = v),
        ),
        ContrastSpace.gapSm,
        Wrap(
          spacing: ContrastSpace.sm,
          children: [
            ContrastChip(
              label: 'In stock',
              selected: _inStock,
              onSelected: (v) => setState(() => _inStock = v),
            ),
          ],
        ),
        ContrastSpace.gapSm,
        Semantics(
          liveRegion: true,
          child: Text(
            ContrastFormat.plural(results.length, 'result'),
            style: context.type.labelMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        ContrastSpace.gapSm,
        ContrastCard(
          padding: EdgeInsets.zero,
          child: results.isEmpty
              ? ContrastEmptyState(
                  kind: ContrastEmptyKind.noResults,
                  title: 'No products found',
                  message: 'Try a different word or clear the filters.',
                  actionLabel: 'Clear filters',
                  onAction: () => setState(() => _inStock = false),
                )
              : Column(
                  children: [
                    for (var i = 0; i < results.length; i++) ...[
                      if (i > 0)
                        const ContrastDivider(indent: ContrastSpace.lg),
                      ContrastListTile(
                        title: results[i].$1,
                        subtitle: results[i].$2,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              ContrastFormat.currency(results[i].$3, 'USD'),
                              style: context.type.labelLarge.tabular,
                            ),
                            if (!results[i].$4)
                              const ContrastTag(
                                label: 'Sold out',
                                variant: ContrastTagVariant.outline,
                              ),
                          ],
                        ),
                        onTap: () {},
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _StatesPattern extends StatefulWidget {
  const _StatesPattern();

  @override
  State<_StatesPattern> createState() => _StatesPatternState();
}

class _StatesPatternState extends State<_StatesPattern> {
  int _state = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ContrastSegmentedControl<int>(
        selected: _state,
        onChanged: (v) => setState(() => _state = v),
        segments: const [
          ContrastOption(value: 0, label: 'Loading'),
          ContrastOption(value: 1, label: 'Empty'),
          ContrastOption(value: 2, label: 'Error'),
          ContrastOption(value: 3, label: 'Offline'),
        ],
      ),
      ContrastSpace.gapLg,
      ContrastCard(
        child: switch (_state) {
          0 => Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: ContrastSpace.sm),
                  child: Row(
                    children: [
                      ContrastSkeleton.circle(),
                      ContrastSpace.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ContrastSkeleton(width: 140),
                            ContrastSpace.gapSm,
                            ContrastSkeleton(height: ContrastSpace.md),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          1 => ContrastEmptyState(
            title: 'No messages yet',
            message: 'Messages from sellers appear here.',
            actionLabel: 'Browse products',
            onAction: () {},
          ),
          2 => ContrastEmptyState(
            kind: ContrastEmptyKind.error,
            title: 'Could not load messages',
            message: 'Something went wrong on our side. Your data is safe.',
            actionLabel: 'Try again',
            onAction: () {},
          ),
          _ => ContrastEmptyState(
            kind: ContrastEmptyKind.offline,
            title: 'You are offline',
            message: 'Connect to the internet to see new messages.',
            actionLabel: 'Retry',
            onAction: () {},
          ),
        },
      ),
    ],
  );
}

class _SettingsPattern extends StatefulWidget {
  const _SettingsPattern();

  @override
  State<_SettingsPattern> createState() => _SettingsPatternState();
}

class _SettingsPatternState extends State<_SettingsPattern> {
  bool _push = true;
  bool _email = false;

  @override
  Widget build(BuildContext context) => ContrastCard(
    padding: const EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
    child: Column(
      children: [
        ContrastSwitch(
          label: 'Push notifications',
          value: _push,
          onChanged: (v) => setState(() => _push = v),
        ),
        ContrastSwitch(
          label: 'Email newsletter',
          description: 'Once a month',
          value: _email,
          onChanged: (v) => setState(() => _email = v),
        ),
        const ContrastDivider(),
        ContrastListTile(
          title: 'Privacy',
          leadingIcon: ContrastIcons.lock,
          showChevron: true,
          onTap: () {},
        ),
        ContrastListTile(
          title: 'Delete account',
          destructive: true,
          onTap: () => ContrastDialog.destructive(
            context,
            title: 'Delete your account?',
            message:
                'Your orders and saved items will be removed. This cannot be undone.',
            confirmLabel: 'Delete account',
          ),
        ),
      ],
    ),
  );
}

class _CheckoutPattern extends StatelessWidget {
  const _CheckoutPattern();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    Widget line(String label, num amount, {bool total = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: ContrastSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: total ? t.titleMedium : t.bodyLarge),
          ),
          Text(
            ContrastFormat.currency(amount, 'USD'),
            style: (total ? t.titleMedium : t.bodyLarge).tabular,
          ),
        ],
      ),
    );
    return ContrastCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ContrastStepIndicator(
            steps: ['Basket', 'Delivery', 'Payment', 'Review'],
            current: 3,
          ),
          ContrastSpace.gapLg,
          line('Subtotal · ${ContrastFormat.plural(3, 'item')}', 146.5),
          line('Delivery', 0),
          line('Tax', 12.3),
          const ContrastDivider(),
          line('Total', 158.8, total: true),
          ContrastSpace.gapLg,
          ContrastButton(
            label: 'Pay ${ContrastFormat.currency(158.8, 'USD')}',
            icon: ContrastIcons.lock,
            size: ContrastButtonSize.large,
            expand: true,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
