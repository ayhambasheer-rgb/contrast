// contrast-ignore-file: multiple-primary — the gallery shows every button
// size and state side by side.
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

import 'demo.dart';

class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  bool _check = true;
  bool? _all;
  bool _terms = false;
  bool _switch = true;
  String _radio = 'standard';
  final Set<String> _filters = {'In stock'};
  String _size = 'M';
  int _segment = 0;
  int _segment2 = 0;
  int _qty = 1;
  double _slider = 40;
  bool _loading = false;
  bool _fav = false;
  int _page = 2;
  int _step = 1;
  int _nav = 0;
  int _rating = 0;

  static const _navDestinations = [
    ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
    ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
    ContrastDestination(
      icon: ContrastIcons.cart,
      label: 'Basket',
      badgeCount: 2,
    ),
    ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
  ];
  bool _cardSelected = true;
  DateTime? _date = DateTime(2027, 1, 5);
  final List<String> _recipients = ['Alex', 'Sam'];
  bool _noticeVisible = true;

  void _toast(String m, [ContrastStatus? s]) =>
      ContrastToast.show(context, m, status: s);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DemoPage(
      children: [
        DemoSection(
          title: 'Button',
          note:
              'Every control is a pill. One primary per view. Destructive is the secondary pill with a 2dp rim, bold label and icon — and always confirmed.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoLabel('Variants'),
              Wrap(
                spacing: ContrastSpace.sm,
                runSpacing: ContrastSpace.sm,
                children: [
                  ContrastButton(
                    label: 'Primary',
                    onPressed: () => _toast('Primary pressed'),
                  ),
                  ContrastButton(
                    label: 'Secondary',
                    variant: ContrastButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  ContrastButton(
                    label: 'Tertiary',
                    variant: ContrastButtonVariant.tertiary,
                    onPressed: () {},
                  ),
                  ContrastButton(
                    label: 'Delete',
                    variant: ContrastButtonVariant.destructive,
                    onPressed: () {},
                  ),
                ],
              ),
              const DemoLabel('Sizes'),
              Wrap(
                spacing: ContrastSpace.sm,
                runSpacing: ContrastSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ContrastButton(
                    label: 'Small',
                    size: ContrastButtonSize.small,
                    onPressed: () {},
                  ),
                  ContrastButton(label: 'Medium', onPressed: () {}),
                  ContrastButton(
                    label: 'Large',
                    size: ContrastButtonSize.large,
                    onPressed: () {},
                  ),
                ],
              ),
              const DemoLabel('Icon, loading, disabled'),
              Wrap(
                spacing: ContrastSpace.sm,
                runSpacing: ContrastSpace.sm,
                children: [
                  ContrastButton(
                    label: 'Continue',
                    trailingIcon: ContrastIcons.forward,
                    onPressed: () {},
                  ),
                  ContrastButton(
                    label: _loading ? 'Saving' : 'Save',
                    loading: _loading,
                    icon: ContrastIcons.check,
                    onPressed: () async {
                      setState(() => _loading = true);
                      await Future<void>.delayed(const Duration(seconds: 2));
                      if (mounted) setState(() => _loading = false);
                    },
                  ),
                  const ContrastButton(label: 'Disabled', onPressed: null),
                  const ContrastButton(
                    label: 'Disabled',
                    variant: ContrastButtonVariant.secondary,
                    onPressed: null,
                  ),
                ],
              ),
              const DemoLabel('Full width'),
              ContrastButton(
                label: 'Pay now',
                size: ContrastButtonSize.large,
                expand: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Icon button',
          note: 'Always labelled; the label is the tooltip.',
          child: Wrap(
            spacing: ContrastSpace.sm,
            children: [
              ContrastIconButton(
                icon: ContrastIcons.share,
                semanticLabel: 'Share',
                onPressed: () {},
              ),
              ContrastIconButton(
                icon: ContrastIcons.add,
                semanticLabel: 'Add',
                variant: ContrastIconButtonVariant.filled,
                onPressed: () {},
              ),
              ContrastIconButton(
                icon: ContrastIcons.edit,
                semanticLabel: 'Edit',
                variant: ContrastIconButtonVariant.outlined,
                onPressed: () {},
              ),
              ContrastIconButton(
                icon: ContrastIcons.favorite,
                selectedIcon: ContrastIcons.favoriteFilled,
                selected: _fav,
                semanticLabel: _fav
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: () => setState(() => _fav = !_fav),
              ),
              const ContrastIconButton(
                icon: ContrastIcons.delete,
                semanticLabel: 'Delete',
                onPressed: null,
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Text field',
          note:
              'Label above, always visible. Filled, no stroke at rest; 2dp ring on focus; error = 1dp strong stroke + icon + bold message.',
          child: Column(
            children: [
              ContrastTextField(
                label: 'Full name',
                hint: 'As on your ID',
                autofillHints: [AutofillHints.name],
              ),
              ContrastSpace.gapLg,
              ContrastTextField(
                label: 'Email',
                hint: 'name@example.com',
                helper: 'We send the receipt here.',
                prefixIcon: ContrastIcons.mail,
                keyboardType: TextInputType.emailAddress,
              ),
              ContrastSpace.gapLg,
              ContrastTextField(
                label: 'Password',
                obscure: true,
                initialValue: 'abc',
                error: 'Use at least 8 characters, including a number.',
              ),
              ContrastSpace.gapLg,
              ContrastTextField(label: 'Company', optional: true),
              ContrastSpace.gapLg,
              ContrastTextField(
                label: 'Account ID',
                initialValue: 'AC-20931',
                enabled: false,
              ),
              ContrastSpace.gapLg,
              ContrastTextField(
                label: 'Note',
                hint: 'Add delivery instructions',
                maxLines: 3,
                maxLength: 140,
                optional: true,
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Search field',
          child: ContrastSearchField(hint: 'Search products'),
        ),
        DemoSection(
          title: 'Checkbox',
          child: Column(
            children: [
              ContrastCheckbox(
                label: 'Select all',
                tristate: true,
                value: _all,
                onChanged: (v) => setState(() => _all = v),
              ),
              ContrastCheckbox(
                label: 'Email me order updates',
                description: 'At most one email per order.',
                value: _check,
                onChanged: (v) => setState(() => _check = v ?? false),
              ),
              ContrastCheckbox(
                label: 'I accept the terms',
                value: _terms,
                error: _terms ? null : 'Accept the terms to continue.',
                onChanged: (v) => setState(() => _terms = v ?? false),
              ),
              const ContrastCheckbox(
                label: 'Disabled',
                value: true,
                onChanged: null,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Radio group',
          child: ContrastRadioGroup<String>(
            label: 'Delivery speed',
            value: _radio,
            onChanged: (v) => setState(() => _radio = v ?? _radio),
            options: const [
              ContrastOption(
                value: 'standard',
                label: 'Standard',
                description: '3–5 working days · Free',
              ),
              ContrastOption(
                value: 'express',
                label: 'Express',
                description: 'Next working day',
              ),
              ContrastOption(
                value: 'pickup',
                label: 'Pick up',
                description: 'Unavailable for this order',
                enabled: false,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Switch',
          note: 'On shows a check in the thumb — never fill alone.',
          child: Column(
            children: [
              ContrastSwitch(
                label: 'Notifications',
                description: 'Order updates and reminders',
                value: _switch,
                onChanged: (v) => setState(() => _switch = v),
              ),
              const ContrastSwitch(
                label: 'Disabled',
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Chip',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoLabel('Filter'),
              Wrap(
                spacing: ContrastSpace.sm,
                children: [
                  for (final f in const [
                    'In stock',
                    'On sale',
                    'Free delivery',
                  ])
                    ContrastChip(
                      label: f,
                      selected: _filters.contains(f),
                      onSelected: (v) => setState(
                        () => v ? _filters.add(f) : _filters.remove(f),
                      ),
                    ),
                ],
              ),
              const DemoLabel('Choice'),
              Wrap(
                spacing: ContrastSpace.sm,
                children: [
                  for (final s in const ['S', 'M', 'L', 'XL'])
                    ContrastChip(
                      label: s,
                      kind: ContrastChipKind.choice,
                      selected: _size == s,
                      onSelected: (_) => setState(() => _size = s),
                    ),
                ],
              ),
              const DemoLabel('Input'),
              Wrap(
                spacing: ContrastSpace.sm,
                children: [
                  for (final r in _recipients)
                    ContrastChip(
                      label: r,
                      kind: ContrastChipKind.input,
                      onDeleted: () => setState(() => _recipients.remove(r)),
                    ),
                  const ContrastChip(label: 'Disabled'),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Segmented control',
          note:
              'The pill "tabs" of Contrast: a white track with a hairline; the selected segment is a solid black pill that slides to the choice.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContrastSegmentedControl<int>(
                selected: _segment,
                onChanged: (v) => setState(() => _segment = v),
                segments: const [
                  ContrastOption(value: 0, label: 'Day'),
                  ContrastOption(value: 1, label: 'Week'),
                  ContrastOption(value: 2, label: 'Month'),
                ],
              ),
              ContrastSpace.gapMd,
              ContrastSegmentedControl<int>(
                selected: _segment2,
                onChanged: (v) => setState(() => _segment2 = v),
                segments: const [
                  ContrastOption(value: 0, label: 'Upcoming'),
                  ContrastOption(value: 1, label: 'Past'),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Quantity stepper',
          child: Row(
            children: [
              Expanded(child: Text('Quantity', style: context.type.bodyLarge)),
              ContrastQuantityStepper(
                value: _qty,
                min: 1,
                max: 5,
                semanticLabel: 'Quantity',
                onChanged: (v) => setState(() => _qty = v),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Slider',
          child: ContrastSlider(
            label: 'Maximum distance',
            value: _slider,
            min: 0,
            max: 100,
            divisions: 20,
            format: (v) => '${v.round()} km',
            onChanged: (v) => setState(() => _slider = v),
          ),
        ),
        DemoSection(
          title: 'Card',
          note:
              'White on the grey canvas, hairline, 20dp corners, no shadow. Selected = 2dp rim drawn over the content, so nothing moves.',
          child: Column(
            children: [
              ContrastCard(
                selected: _cardSelected,
                onTap: () => setState(() => _cardSelected = !_cardSelected),
                child: Row(
                  children: [
                    const ContrastIcon(ContrastIcons.card),
                    ContrastSpace.gapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Card ending 4242',
                            style: context.type.titleSmall,
                          ),
                          Text(
                            'Expires 08/29',
                            style: context.type.bodyMedium.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_cardSelected)
                      const ContrastTag(
                        label: 'Default',
                        variant: ContrastTagVariant.strong,
                      ),
                  ],
                ),
              ),
              ContrastSpace.gapMd,
              ContrastCard(
                variant: ContrastCardVariant.filled,
                child: Text(
                  'A filled card groups quiet content without another outline.',
                  style: context.type.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'List tile',
          child: ContrastCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ContrastListTile(
                  title: 'Account',
                  subtitle: 'Name, email, password',
                  leadingIcon: ContrastIcons.person,
                  showChevron: true,
                  onTap: () {},
                ),
                const ContrastDivider(indent: ContrastSpace.lg),
                ContrastListTile(
                  title: 'Language',
                  leadingIcon: ContrastIcons.language,
                  trailing: const Text('English'),
                  onTap: () {},
                ),
                const ContrastDivider(indent: ContrastSpace.lg),
                ContrastListTile(
                  title: 'English (UK)',
                  selected: true,
                  onTap: () {},
                ),
                const ContrastDivider(indent: ContrastSpace.lg),
                ContrastListTile(
                  title: 'Sign out',
                  leadingIcon: ContrastIcons.logout,
                  onTap: () {},
                ),
                const ContrastDivider(indent: ContrastSpace.lg),
                const ContrastListTile(title: 'Disabled row', enabled: false),
              ],
            ),
          ),
        ),
        const DemoSection(
          title: 'Divider & section header',
          child: Column(
            children: [
              ContrastSectionHeader(
                title: 'Recent orders',
                subtitle: 'Last 30 days',
                actionLabel: 'See all',
              ),
              ContrastDivider(),
              ContrastSpace.gapMd,
              ContrastDivider(label: 'or'),
            ],
          ),
        ),
        DemoSection(
          title: 'Badge, tag, avatar',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: ContrastSpace.md,
                children: [
                  ContrastBadge(
                    count: 3,
                    semanticLabel: '3 items in basket',
                    child: ContrastIconButton(
                      icon: ContrastIcons.cart,
                      semanticLabel: 'Basket',
                      onPressed: () {},
                    ),
                  ),
                  ContrastBadge(
                    count: 120,
                    semanticLabel: '120 notifications',
                    child: ContrastIconButton(
                      icon: ContrastIcons.notifications,
                      semanticLabel: 'Notifications',
                      onPressed: () {},
                    ),
                  ),
                  ContrastBadge(
                    semanticLabel: 'New messages',
                    child: ContrastIconButton(
                      icon: ContrastIcons.mail,
                      semanticLabel: 'Messages',
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              ContrastSpace.gapMd,
              const Wrap(
                spacing: ContrastSpace.sm,
                runSpacing: ContrastSpace.sm,
                children: [
                  ContrastTag(label: 'Draft'),
                  ContrastTag(
                    label: 'Outline',
                    variant: ContrastTagVariant.outline,
                  ),
                  ContrastTag(label: 'New', variant: ContrastTagVariant.strong),
                  ContrastTag(label: 'Paid', status: ContrastStatus.success),
                  ContrastTag(
                    label: 'Due soon',
                    status: ContrastStatus.warning,
                  ),
                  ContrastTag(label: 'Overdue', status: ContrastStatus.error),
                ],
              ),
              ContrastSpace.gapMd,
              const Wrap(
                spacing: ContrastSpace.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ContrastAvatar(
                    name: 'Sam Rivera',
                    size: ContrastSize.avatarSm,
                  ),
                  ContrastAvatar(name: 'Ada Lovelace'),
                  ContrastAvatar(name: 'نور حسن', size: ContrastSize.avatarLg),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Notice',
          child: Column(
            children: [
              const ContrastNotice(message: 'Prices include tax and delivery.'),
              ContrastSpace.gapSm,
              const ContrastNotice(
                status: ContrastStatus.success,
                title: 'Order placed',
                message: 'We emailed your receipt.',
              ),
              ContrastSpace.gapSm,
              const ContrastNotice(
                status: ContrastStatus.warning,
                message: 'Only 2 left in stock.',
              ),
              ContrastSpace.gapSm,
              if (_noticeVisible)
                ContrastNotice(
                  status: ContrastStatus.error,
                  title: 'Payment failed',
                  message:
                      'Your card was declined. Try another card or contact your bank.',
                  actionLabel: 'Try again',
                  onAction: () {},
                  onDismiss: () => setState(() => _noticeVisible = false),
                )
              else
                ContrastButton(
                  label: 'Show error notice',
                  variant: ContrastButtonVariant.tertiary,
                  onPressed: () => setState(() => _noticeVisible = true),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Toast, dialog, bottom sheet',
          note: 'Toast confirms; dialog decides; sheet does a short sub-task.',
          child: Wrap(
            spacing: ContrastSpace.sm,
            runSpacing: ContrastSpace.sm,
            children: [
              ContrastButton(
                label: 'Toast',
                variant: ContrastButtonVariant.secondary,
                onPressed: () => ContrastToast.show(
                  context,
                  'Item removed',
                  status: ContrastStatus.success,
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
              ),
              ContrastButton(
                label: 'Confirm dialog',
                variant: ContrastButtonVariant.secondary,
                onPressed: () async {
                  final ok = await ContrastDialog.confirm(
                    context,
                    title: 'Leave checkout?',
                    message: 'Your basket is saved.',
                    confirmLabel: 'Leave',
                  );
                  if (ok) _toast('Left checkout');
                },
              ),
              ContrastButton(
                label: 'Destructive dialog',
                variant: ContrastButtonVariant.destructive,
                onPressed: () async {
                  final ok = await ContrastDialog.destructive(
                    context,
                    title: 'Delete this address?',
                    message: 'This cannot be undone.',
                    confirmLabel: 'Delete address',
                  );
                  if (ok) _toast('Address deleted', ContrastStatus.success);
                },
              ),
              ContrastButton(
                label: 'Canvas sheet',
                variant: ContrastButtonVariant.secondary,
                onPressed: () => ContrastBottomSheet.show<void>(
                  context,
                  title: 'Delivery details',
                  canvas: true,
                  actions: [
                    ContrastButton(
                      label: 'Save',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                  child: const Column(
                    children: [
                      ContrastTextField(label: 'Street address'),
                      ContrastSpace.gapLg,
                      ContrastTextField(
                        label: 'Notes for the driver',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              ContrastButton(
                label: 'Bottom sheet',
                variant: ContrastButtonVariant.secondary,
                onPressed: () => ContrastBottomSheet.show<void>(
                  context,
                  title: 'Sort by',
                  actions: [
                    ContrastButton(
                      label: 'Apply',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                  child: ContrastRadioGroup<String>(
                    value: 'new',
                    onChanged: (_) {},
                    options: const [
                      ContrastOption(value: 'new', label: 'Newest first'),
                      ContrastOption(value: 'low', label: 'Price: low to high'),
                      ContrastOption(
                        value: 'high',
                        label: 'Price: high to low',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Progress, spinner, skeleton',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContrastProgressBar(value: 0.62, label: 'Uploading photo'),
              ContrastSpace.gapLg,
              ContrastProgressBar(label: 'Preparing download'),
              ContrastSpace.gapLg,
              Row(
                children: [
                  ContrastSpinner(),
                  ContrastSpace.gapMd,
                  Text('Loading…'),
                ],
              ),
              ContrastSpace.gapLg,
              Row(
                children: [
                  ContrastSkeleton.circle(),
                  ContrastSpace.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ContrastSkeleton(width: 160),
                        ContrastSpace.gapSm,
                        ContrastSkeleton(height: ContrastSpace.md),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Empty state',
          child: ContrastCard(
            child: ContrastEmptyState(
              title: 'No orders yet',
              message: 'When you place an order, it appears here.',
              actionLabel: 'Start shopping',
              onAction: () {},
            ),
          ),
        ),
        DemoSection(
          title: 'Tooltip & menu',
          child: Row(
            children: [
              const ContrastTooltip(
                message: 'Free delivery over 50',
                child: ContrastIcon(
                  ContrastIcons.info,
                  semanticLabel: 'Delivery info',
                ),
              ),
              ContrastSpace.gapLg,
              ContrastMenu(
                items: [
                  ContrastMenuItem(
                    label: 'Edit',
                    icon: ContrastIcons.edit,
                    onSelected: () {},
                  ),
                  ContrastMenuItem(
                    label: 'Share',
                    icon: ContrastIcons.share,
                    onSelected: () {},
                  ),
                  ContrastMenuItem(
                    label: 'Delete',
                    destructive: true,
                    onSelected: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Tabs',
          child: DefaultTabController(
            length: 4,
            child: ContrastTabBar(
              labels: ['Overview', 'Reviews', 'Specs', 'Q&A'],
            ),
          ),
        ),
        DemoSection(
          title: 'Top bar',
          note:
              'Two forms. Title: back on the start edge, the title on the start side, up to two actions. Home: search, the centred mark, menu. 40dp discs in 48dp targets on the 16dp edge.',
          child: ContrastCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ContrastTopBar(
                  title: 'Order #1042',
                  onBack: () {},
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
                        ContrastMenuItem(label: 'Edit', onSelected: () {}),
                        ContrastMenuItem(
                          label: 'Delete',
                          destructive: true,
                          onSelected: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                const ContrastDivider(),
                ContrastTopBar.home(
                  title: 'Contrast',
                  onSearch: () => _toast('Search'),
                  onMenu: () => _toast('Menu'),
                  mark: const DemoMark(),
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: 'Bottom navigation',
          note:
              'The floating island is the default: a pill inset from the edges and the safe area, with the one shadow the system allows. Use Scaffold(extendBody: true) so content scrolls under it. Docked is opt-in.',
          // In the gallery the page already reserves room for the app's own
          // island, so the demos drop that bottom inset.
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DemoLabel('Island (default)'),
                ContrastBottomNav(
                  selectedIndex: _nav,
                  onSelected: (i) => setState(() => _nav = i),
                  destinations: _navDestinations,
                ),
                const DemoLabel('Docked'),
                ContrastBottomNav(
                  style: ContrastNavStyle.docked,
                  selectedIndex: _nav,
                  onSelected: (i) => setState(() => _nav = i),
                  destinations: _navDestinations,
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: 'Pagination & step indicator',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContrastPagination(
                page: _page,
                pageCount: 12,
                onPageChanged: (p) => setState(() => _page = p),
              ),
              ContrastSpace.gapXl,
              ContrastStepIndicator(
                steps: const ['Basket', 'Delivery', 'Payment', 'Review'],
                current: _step,
              ),
              ContrastSpace.gapMd,
              Row(
                children: [
                  ContrastButton(
                    label: 'Back',
                    variant: ContrastButtonVariant.secondary,
                    size: ContrastButtonSize.small,
                    onPressed: _step > 0 ? () => setState(() => _step--) : null,
                  ),
                  ContrastSpace.gapSm,
                  ContrastButton(
                    label: 'Next',
                    size: ContrastButtonSize.small,
                    onPressed: _step < 3 ? () => setState(() => _step++) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Carousel',
          note:
              'Loops and autoplays every 5s, holds still 8s after a touch, never moves under reduce motion. Tap a dot to jump.',
          child: DemoCarousel(),
        ),
        DemoSection(
          title: 'Reviews',
          note:
              'Solid stars: ink up to the score, grey after; averages round down. "More" appears only when the text is longer than two lines.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ContrastRatingSummary(
                average: 4.6,
                count: 1204,
                distribution: [0.72, 0.17, 0.06, 0.03, 0.02],
              ),
              ContrastSpace.gapMd,
              const ContrastReviewCard(
                name: 'Sam Rivera',
                date: 'Jan\u00A05, 2027',
                rating: 4,
                text:
                    'Arrived on time and exactly as described. The packaging was minimal and easy to recycle, and setup took five minutes. The only thing I would change is the length of the cable, which is a little short for my desk.',
              ),
              ContrastSpace.gapMd,
              const Row(
                children: [
                  ContrastRating(value: 4.6, count: 1204),
                  ContrastSpace.gapLg,
                  ContrastStars(rating: 3.8),
                ],
              ),
              const DemoLabel('Rate your order'),
              ContrastRatingInput(
                value: _rating,
                onChanged: (v) => setState(() => _rating = v),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Tickets & passes',
          note:
              'For things people keep or show. Two parts torn along a dashed line between round notches; the code is a placeholder for a real QR.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ContrastTicket(
                top: Column(
                  children: [
                    ContrastTicketHeader(
                      title: 'Order #1042',
                      subtitle: 'Paid with card ending 4242',
                      status: 'Confirmed',
                    ),
                    ContrastSpace.gapLg,
                    ContrastTicketRoute(
                      from: 'Warehouse',
                      to: 'Home',
                      fromDetail: 'Mon 09:00',
                      toDetail: 'Tue 18:00',
                      middle: '1 day',
                    ),
                    ContrastSpace.gapLg,
                    ContrastTicketFacts(
                      facts: [
                        ('Items', '3'),
                        ('Placed', 'Jan\u00A05'),
                        ('Total', '120.00'),
                      ],
                    ),
                  ],
                ),
                stub: ContrastTicketCode(
                  code: 'CX-1042-7Q',
                  hint: 'Show this at pickup',
                ),
              ),
              ContrastSpace.gapMd,
              ContrastPass(
                title: 'Design conference',
                status: 'Confirmed',
                code: 'DC-2027',
                onTap: () {},
                details: const [
                  (ContrastIcons.calendar, 'Jan\u00A05, 09:00'),
                  (ContrastIcons.location, 'Hall B, Level 2'),
                  (ContrastIcons.person, '2 people'),
                ],
              ),
              ContrastSpace.gapMd,
              const ContrastPass.today(
                when: 'Today · in 2 hours',
                time: '09:00',
                title: 'Design conference',
                code: 'DC-2027',
                hint: 'Show at the door',
                details: [(ContrastIcons.location, 'Hall B, Level 2')],
              ),
              ContrastSpace.gapMd,
              ContrastVoucher(
                amount: '20%',
                title: 'Off your next order',
                code: 'SAVE20',
                expiry: 'Ends Jan\u00A031',
                onCopy: () => _toast('Code copied', ContrastStatus.success),
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Messaging',
          note:
              'Mine on the inverse fill at the end; theirs on the surface at the start. The tail corner mirrors in RTL.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ContrastChatBubble(
                text: 'Hi! Is the blue one still available?',
                mine: false,
                author: 'Alex Kim',
                time: '09:41',
              ),
              const ContrastChatBubble(
                text: 'Yes — I can hold it for you until Friday.',
                mine: true,
                time: '09:42',
                status: ContrastMessageStatus.read,
              ),
              const ContrastTypingIndicator(label: 'Alex is typing…'),
              ContrastSpace.gapMd,
              ContrastChatComposer(
                onSend: (t) => _toast('Sent: $t'),
                onAttach: () {},
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Checkout & details',
          note:
              'Price with a struck original, key-value facts, a result header, a timeline and the sticky action footer.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ContrastResultHeader(
                title: 'Payment complete',
                message: 'A receipt is on its way to your inbox.',
              ),
              ContrastSpace.gapXl,
              const ContrastKeyValueCard(
                title: 'Order',
                rows: [
                  ('Order number', '#1042'),
                  ('Placed', 'Jan\u00A05, 2027'),
                  ('Delivery', 'Standard'),
                ],
              ),
              ContrastSpace.gapLg,
              const ContrastTimeline(
                items: [
                  ContrastTimelineItem(
                    title: 'Ordered',
                    time: 'Jan\u00A05, 09:12',
                    done: true,
                  ),
                  ContrastTimelineItem(
                    title: 'Shipped',
                    time: 'Jan\u00A06, 14:30',
                    detail: 'Tracking CX-88213',
                    done: true,
                  ),
                  ContrastTimelineItem(
                    title: 'Delivered',
                    detail: 'Expected Jan\u00A08',
                  ),
                ],
              ),
              ContrastSpace.gapLg,
              const Row(
                children: [
                  ContrastAvatarGroup(
                    names: [
                      'Sam Rivera',
                      'Alex Kim',
                      'Noor Haddad',
                      'Lee Park',
                      'Ana Silva',
                      'Kai Mori',
                    ],
                  ),
                  ContrastSpace.gapMd,
                  Expanded(
                    child: ContrastPrice(
                      amount: 'USD\u00A089.00',
                      original: 'USD\u00A0120.00',
                      unit: 'per month',
                    ),
                  ),
                ],
              ),
              ContrastSpace.gapLg,
              ContrastCard(
                padding: EdgeInsets.zero,
                child: ContrastActionFooter(
                  totalLabel: 'Total',
                  total: 'USD\u00A0120.00',
                  original: 'USD\u00A0150.00',
                  actionLabel: 'Pay now',
                  onAction: () => _toast('Paid', ContrastStatus.success),
                ),
              ),
            ],
          ),
        ),
        const DemoSection(
          title: 'Table',
          child: ContrastTable(
            sortColumnIndex: 0,
            columns: [
              ContrastColumn('Order'),
              ContrastColumn('Date'),
              ContrastColumn('Items', numeric: true),
              ContrastColumn('Total', numeric: true),
            ],
            rows: [
              ContrastDataRow(cells: ['#1042', '2027-01-05', '3', '120.00']),
              ContrastDataRow(cells: ['#1043', '2027-01-07', '1', '18.50']),
              ContrastDataRow(cells: ['#1044', '2027-01-09', '12', '1,204.90']),
            ],
          ),
        ),
        DemoSection(
          title: 'Date field',
          child: ContrastDateField(
            label: 'Delivery date',
            value: _date,
            first: DateTime(2026),
            last: DateTime(2028),
            helper: 'We deliver Monday to Saturday.',
            onChanged: (d) => setState(() => _date = d),
          ),
        ),
      ],
    );
  }
}
