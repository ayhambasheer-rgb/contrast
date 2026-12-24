import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

void _noop() {}
void _noopV<T>(T _) {}

/// One sample of every component, by name, in its typical states. The
/// component tests render each in LTR and RTL at text scale 1 and 2.
final Map<String, Widget Function()> catalogue = {
  'Button': () => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ContrastButton(label: 'Continue', onPressed: _noop),
      ContrastButton(
        label: 'Cancel',
        onPressed: _noop,
        variant: ContrastButtonVariant.secondary,
      ),
      ContrastButton(
        label: 'Learn more',
        onPressed: _noop,
        variant: ContrastButtonVariant.tertiary,
      ),
      ContrastButton(
        label: 'Delete',
        onPressed: _noop,
        variant: ContrastButtonVariant.destructive,
      ),
      ContrastButton(
        label: 'Small',
        onPressed: _noop,
        size: ContrastButtonSize.small,
      ),
      ContrastButton(
        label: 'Pay now',
        onPressed: _noop,
        size: ContrastButtonSize.large,
        expand: true,
      ),
      ContrastButton(label: 'Saving', onPressed: _noop, loading: true),
      ContrastButton(label: 'Disabled', onPressed: null),
    ],
  ),
  'IconButton': () => const Wrap(
    children: [
      ContrastIconButton(
        icon: ContrastIcons.close,
        semanticLabel: 'Close',
        onPressed: _noop,
      ),
      ContrastIconButton(
        icon: ContrastIcons.add,
        semanticLabel: 'Add',
        onPressed: _noop,
        variant: ContrastIconButtonVariant.filled,
      ),
      ContrastIconButton(
        icon: ContrastIcons.favorite,
        selectedIcon: ContrastIcons.favoriteFilled,
        selected: true,
        semanticLabel: 'Favourite',
        onPressed: _noop,
        variant: ContrastIconButtonVariant.outlined,
      ),
    ],
  ),
  'TextField': () => const Column(
    children: [
      ContrastTextField(
        label: 'Email address',
        hint: 'name@example.com',
        helper: 'We send the receipt here.',
      ),
      ContrastTextField(
        label: 'Password',
        obscure: true,
        error: 'Use at least 8 characters, including a number.',
      ),
      ContrastTextField(label: 'Company', optional: true, enabled: false),
    ],
  ),
  'SearchField': () => const ContrastSearchField(hint: 'Search orders'),
  'Checkbox': () => const Column(
    children: [
      ContrastCheckbox(
        label: 'Email me updates',
        value: true,
        onChanged: _noopV,
      ),
      ContrastCheckbox(
        label: 'I accept the terms',
        value: false,
        onChanged: _noopV,
        error: 'Accept the terms to continue.',
      ),
    ],
  ),
  'RadioGroup': () => const ContrastRadioGroup<String>(
    label: 'Delivery',
    value: 'std',
    onChanged: _noopV,
    options: [
      ContrastOption(value: 'std', label: 'Standard', description: '3–5 days'),
      ContrastOption(value: 'exp', label: 'Express', description: 'Next day'),
    ],
  ),
  'Switch': () => const Column(
    children: [
      ContrastSwitch(label: 'Notifications', value: true, onChanged: _noopV),
      ContrastSwitch(
        label: 'Dark mode',
        description: 'Follows the system by default.',
        value: false,
        onChanged: _noopV,
      ),
    ],
  ),
  'Chip': () => const Wrap(
    spacing: ContrastSpace.sm,
    children: [
      ContrastChip(label: 'In stock', selected: true, onSelected: _noopV),
      ContrastChip(label: 'On sale', onSelected: _noopV),
      ContrastChip(
        label: 'Small',
        kind: ContrastChipKind.choice,
        selected: true,
        onSelected: _noopV,
      ),
      ContrastChip(
        label: 'Alex',
        kind: ContrastChipKind.input,
        onDeleted: _noop,
      ),
    ],
  ),
  'SegmentedControl': () => const ContrastSegmentedControl<int>(
    selected: 0,
    onChanged: _noopV,
    segments: [
      ContrastOption(value: 0, label: 'Day'),
      ContrastOption(value: 1, label: 'Week'),
      ContrastOption(value: 2, label: 'Month'),
    ],
  ),
  'QuantityStepper': () => const ContrastQuantityStepper(
    value: 2,
    onChanged: _noopV,
    semanticLabel: 'Quantity',
  ),
  'Slider': () =>
      const ContrastSlider(label: 'Distance', value: 0.4, onChanged: _noopV),
  'Card': () =>
      const ContrastCard(onTap: _noop, child: Text('Order #1042 · 3 items')),
  'ListTile': () => const Column(
    children: [
      ContrastListTile(
        title: 'Account',
        subtitle: 'Name, email, password',
        leadingIcon: ContrastIcons.person,
        showChevron: true,
        onTap: _noop,
      ),
      ContrastListTile(title: 'English', selected: true, onTap: _noop),
      ContrastListTile(
        title: 'Delete account',
        destructive: true,
        onTap: _noop,
      ),
    ],
  ),
  'Divider': () => const Column(
    children: [
      ContrastDivider(),
      ContrastDivider(label: 'or'),
    ],
  ),
  'SectionHeader': () => const ContrastSectionHeader(
    title: 'Recent orders',
    subtitle: 'Last 30 days',
    actionLabel: 'See all',
    onAction: _noop,
  ),
  'Badge': () => const ContrastBadge(
    count: 120,
    semanticLabel: '120 notifications',
    child: ContrastIconButton(
      icon: ContrastIcons.notifications,
      semanticLabel: 'Notifications',
      onPressed: _noop,
    ),
  ),
  'Tag': () => const Wrap(
    spacing: ContrastSpace.sm,
    runSpacing: ContrastSpace.sm,
    children: [
      ContrastTag(label: 'Draft'),
      ContrastTag(label: 'New', variant: ContrastTagVariant.strong),
      ContrastTag(label: 'Paid', status: ContrastStatus.success),
      ContrastTag(label: 'Overdue', status: ContrastStatus.error),
    ],
  ),
  'Avatar': () => const Row(
    children: [
      ContrastAvatar(name: 'Sam Rivera'),
      ContrastAvatar(name: 'نور', size: ContrastSize.avatarLg),
    ],
  ),
  'Notice': () => const Column(
    children: [
      ContrastNotice(message: 'Prices include tax.'),
      ContrastNotice(
        status: ContrastStatus.error,
        title: 'Payment failed',
        message: 'Your card was declined. Try another card.',
        actionLabel: 'Retry',
        onAction: _noop,
        onDismiss: _noop,
      ),
    ],
  ),
  'Dialog': () => const ContrastDialog(
    title: 'Delete this address?',
    message: 'You can add it again later.',
  ),
  'Sheet': () =>
      const ContrastSheet(title: 'Sort by', child: Text('Newest first')),
  'ProgressBar': () => const Column(
    children: [
      ContrastProgressBar(value: 0.6, label: 'Uploading'),
      ContrastProgressBar(),
    ],
  ),
  'Spinner': () => const ContrastSpinner(),
  'Skeleton': () => const Row(
    children: [
      ContrastSkeleton.circle(),
      Expanded(child: ContrastSkeleton()),
    ],
  ),
  'EmptyState': () => const ContrastEmptyState(
    kind: ContrastEmptyKind.offline,
    title: 'You are offline',
    message: 'Check your connection and try again.',
    actionLabel: 'Retry',
    onAction: _noop,
  ),
  'Tooltip': () => const ContrastTooltip(
    message: 'Shipping is free over 50',
    child: Icon(ContrastIcons.info),
  ),
  'TabBar': () => const DefaultTabController(
    length: 3,
    child: ContrastTabBar(labels: ['Overview', 'Reviews', 'Specs']),
  ),
  'TopBar': () => const ContrastTopBar(
    title: 'Settings',
    actions: [
      ContrastIconButton(
        icon: ContrastIcons.search,
        semanticLabel: 'Search',
        onPressed: _noop,
      ),
    ],
  ),
  'BottomNav': () => const ContrastBottomNav(
    selectedIndex: 0,
    onSelected: _noopV,
    destinations: [
      ContrastDestination(
        icon: ContrastIcons.homeOutline,
        selectedIcon: ContrastIcons.home,
        label: 'Home',
      ),
      ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
      ContrastDestination(
        icon: ContrastIcons.cart,
        label: 'Basket',
        badgeCount: 3,
      ),
    ],
  ),
  'NavigationRail': () => const SizedBox(
    height: 400,
    child: ContrastNavigationRail(
      selectedIndex: 1,
      onSelected: _noopV,
      destinations: [
        ContrastDestination(icon: ContrastIcons.homeOutline, label: 'Home'),
        ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
      ],
    ),
  ),
  'Menu': () => const ContrastMenu(
    items: [
      ContrastMenuItem(
        label: 'Edit',
        icon: ContrastIcons.edit,
        onSelected: _noop,
      ),
      ContrastMenuItem(label: 'Delete', destructive: true, onSelected: _noop),
    ],
  ),
  'Pagination': () =>
      ContrastPagination(page: 2, pageCount: 12, onPageChanged: (_) {}),
  'StepIndicator': () => const ContrastStepIndicator(
    steps: ['Basket', 'Delivery', 'Payment', 'Review'],
    current: 1,
  ),
  'Table': () => const ContrastTable(
    columns: [
      ContrastColumn('Order'),
      ContrastColumn('Items', numeric: true),
      ContrastColumn('Total', numeric: true),
    ],
    rows: [
      ContrastDataRow(cells: ['#1042', '3', '120.00']),
      ContrastDataRow(cells: ['#1043', '1', '18.50']),
    ],
  ),
  'DateField': () => ContrastDateField(
    label: 'Delivery date',
    value: DateTime(2027, 1, 5),
    onChanged: (_) {},
    first: DateTime(2026),
    last: DateTime(2028),
  ),
};
