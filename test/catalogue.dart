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
        label: 'Compare',
        onPressed: _noop,
        variant: ContrastButtonVariant.outlined,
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
  'IconButton': () => Wrap(
    children: [
      const ContrastIconButton(
        icon: ContrastIcons.close,
        semanticLabel: 'Close',
        onPressed: _noop,
      ),
      const ContrastIconButton(
        icon: ContrastIcons.filter,
        semanticLabel: 'Filter, 2 active',
        onPressed: _noop,
        badge: 2,
        variant: ContrastIconButtonVariant.tonal,
      ),
      const ContrastFavoriteButton(selected: true, onChanged: _noopV),
      const ContrastIconButton(
        icon: ContrastIcons.add,
        semanticLabel: 'Add',
        onPressed: _noop,
        variant: ContrastIconButtonVariant.filled,
      ),
      const ContrastIconButton(
        icon: ContrastIcons.back,
        semanticLabel: 'Back',
        onPressed: _noop,
        variant: ContrastIconButtonVariant.surface,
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
    child: ContrastIcon(ContrastIcons.info, semanticLabel: 'Shipping info'),
  ),
  'TabBar': () => const DefaultTabController(
    length: 3,
    child: ContrastTabBar(labels: ['Overview', 'Reviews', 'Specs']),
  ),
  'TopBar': () => const Column(
    children: [
      ContrastTopBar(
        title: 'Order details for a very long order name',
        onBack: _noop,
        actions: [
          ContrastIconButton(
            icon: ContrastIcons.share,
            semanticLabel: 'Share',
            variant: ContrastIconButtonVariant.surface,
            onPressed: _noop,
          ),
          ContrastIconButton(
            icon: ContrastIcons.more,
            semanticLabel: 'More',
            variant: ContrastIconButtonVariant.surface,
            onPressed: _noop,
          ),
        ],
      ),
      ContrastTopBar.home(onSearch: _noop, onMenu: _noop, title: 'Contrast'),
    ],
  ),
  'BottomNavDocked': () => const ContrastBottomNav(
    style: ContrastNavStyle.docked,
    selectedIndex: 0,
    onSelected: _noopV,
    destinations: [
      ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
      ContrastDestination(icon: ContrastIcons.search, label: 'Search'),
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
  'Carousel': () => ContrastCarousel(
    count: 3,
    itemBuilder: (context, i) => ColoredBox(
      color: ContrastColors.light.surfaceMuted,
      child: Center(child: Text('Slide ${i + 1}')),
    ),
  ),
  'PageDots': () => ContrastPageDots(count: 4, index: 1, onTap: (_) {}),
  'Stars': () => const ContrastStars(rating: 4.6),
  'Rating': () => const ContrastRating(value: 4.6, count: 1204),
  'RatingSummary': () => const ContrastRatingSummary(
    average: 4.6,
    count: 1204,
    distribution: [0.7, 0.18, 0.06, 0.04, 0.02],
  ),
  'ReviewCard': () => const ContrastReviewCard(
    name: 'Sam Rivera',
    date: 'Jan 5, 2027',
    rating: 4,
    text:
        'Arrived on time and exactly as described. The packaging was minimal '
        'and easy to recycle, and setup took five minutes. Would order again.',
  ),
  'RatingInput': () => const ContrastRatingInput(value: 3, onChanged: _noopV),
  'Ticket': () => const ContrastTicket(
    top: Column(
      children: [
        ContrastTicketHeader(
          title: 'Order #1042',
          subtitle: 'Paid with card ending 4242',
          status: 'Confirmed',
        ),
        SizedBox(height: ContrastSpace.lg),
        ContrastTicketRoute(
          from: 'Store',
          to: 'Home',
          fromDetail: 'Mon 09:00',
          toDetail: 'Tue 18:00',
          middle: '1 day',
        ),
        SizedBox(height: ContrastSpace.lg),
        ContrastTicketFacts(
          facts: [('Items', '3'), ('Date', 'Jan 5'), ('Total', '120.00')],
        ),
      ],
    ),
    stub: ContrastTicketCode(code: 'CX-1042-7Q', hint: 'Show at pickup'),
  ),
  'Pass': () => const Column(
    children: [
      ContrastPass(
        title: 'Design conference',
        status: 'Confirmed',
        code: 'DC-2027',
        details: [
          (ContrastIcons.calendar, 'Jan 5, 09:00'),
          (ContrastIcons.location, 'Hall B'),
        ],
      ),
      SizedBox(height: ContrastSpace.md),
      ContrastPass.today(
        when: 'Today · in 2 hours',
        time: '09:00',
        title: 'Design conference',
        code: 'DC-2027',
        hint: 'Show at the door',
        details: [(ContrastIcons.location, 'Hall B')],
      ),
    ],
  ),
  'Voucher': () => const ContrastVoucher(
    amount: '20%',
    title: 'Off your next order',
    code: 'SAVE20',
    expiry: 'Ends Jan 31',
    onCopy: _noop,
  ),
  'ChatBubble': () => const Column(
    children: [
      ContrastChatBubble(
        text: 'Is the blue one still available?',
        mine: false,
        author: 'Alex Kim',
        time: '09:41',
      ),
      ContrastChatBubble(
        text: 'Yes — I can hold it until Friday.',
        mine: true,
        time: '09:42',
        status: ContrastMessageStatus.read,
      ),
      ContrastTypingIndicator(label: 'Alex is typing…'),
    ],
  ),
  'ChatComposer': () => ContrastChatComposer(onSend: (_) {}, onAttach: _noop),
  'Price': () => const ContrastPrice(
    amount: 'USD 89.00',
    original: 'USD 120.00',
    unit: 'per month',
  ),
  'ActionFooter': () => const ContrastActionFooter(
    actionLabel: 'Pay now',
    onAction: _noop,
    totalLabel: 'Total',
    total: 'USD 120.00',
  ),
  'KeyValueCard': () => const ContrastKeyValueCard(
    title: 'Order',
    rows: [('Order number', '#1042'), ('Placed', 'Jan 5, 2027')],
  ),
  'InfoRow': () => const ContrastInfoRow(
    icon: ContrastIcons.calendar,
    label: 'Delivery',
    value: 'Tue, Jan 6',
  ),
  'SummaryRow': () => const Column(
    children: [
      ContrastSummaryRow(
        label: 'Subtotal',
        value: 'USD 100.00',
        caption: '3 items',
      ),
      ContrastSummaryRow(label: 'Total', value: 'USD 120.00', emphasized: true),
    ],
  ),
  'AvatarGroup': () => const ContrastAvatarGroup(
    names: ['Sam Rivera', 'Alex Kim', 'Noor Haddad', 'Lee Park', 'Ana Silva'],
  ),
  'ResultHeader': () => const ContrastResultHeader(
    title: 'Payment complete',
    message: 'A receipt is on its way to your inbox.',
  ),
  'Timeline': () => const ContrastTimeline(
    items: [
      ContrastTimelineItem(title: 'Ordered', time: 'Jan 5', done: true),
      ContrastTimelineItem(title: 'Shipped', time: 'Jan 6', done: true),
      ContrastTimelineItem(title: 'Delivered', detail: 'Expected Jan 8'),
    ],
  ),
  'ChipGroup': () => const ContrastChipGroup(
    children: [
      ContrastChip(
        label: 'Nature',
        icon: ContrastIcons.image,
        selected: true,
        onSelected: _noopV,
      ),
      ContrastChip(label: 'Elevated', elevated: true, onSelected: _noopV),
      ContrastChip(label: 'Disabled'),
      ContrastSuggestionChip.recent(label: 'running shoes', onPressed: _noop),
      ContrastSuggestionChip.popular(label: 'rain jacket', onPressed: _noop),
    ],
  ),
  'RangeSlider': () => const ContrastRangeSlider(
    label: 'Price',
    values: RangeValues(20, 80),
    min: 0,
    max: 100,
    onChanged: _noopV,
  ),
  'OptionTile': () => const Column(
    children: [
      ContrastOptionTile(
        title: 'Card ending 4242',
        subtitle: 'Expires 08/28',
        icon: ContrastIcons.card,
        selected: true,
        onTap: _noop,
      ),
      ContrastSpace.gapSm,
      ContrastOptionTile(
        title: 'Express',
        trailing: Text('USD 12'),
        selected: false,
        onTap: _noop,
      ),
    ],
  ),
  'SelectCard': () => const ContrastSelectCard(
    title: 'Sam Rivera',
    subtitle: 'Replies within an hour',
    leading: ContrastAvatar(name: 'Sam Rivera'),
    tag: ContrastTag(label: 'Top rated'),
    selected: true,
    onTap: _noop,
    onInfo: _noop,
  ),
  'OptionChip': () => const Wrap(
    spacing: ContrastSpace.sm,
    runSpacing: ContrastSpace.sm,
    children: [
      ContrastOptionChip(label: 'S', selected: false, onTap: _noop),
      ContrastOptionChip(
        label: 'M',
        detail: 'USD 24',
        selected: true,
        onTap: _noop,
      ),
      ContrastOptionChip(
        label: 'L',
        selected: false,
        available: false,
        onTap: _noop,
      ),
    ],
  ),
  'AddOnCard': () => const ContrastAddOnCard(
    title: 'Gift wrap',
    price: '+USD 4.00',
    unit: 'per item',
    value: true,
    onTap: _noop,
  ),
  'ChecklistItem': () => const Column(
    children: [
      ContrastChecklistItem(
        title: 'Add a photo',
        subtitle: 'People reply faster',
        done: false,
        onChanged: _noopV,
      ),
      ContrastSpace.gapSm,
      ContrastChecklistItem(
        title: 'Confirm your email',
        done: true,
        onChanged: _noopV,
      ),
    ],
  ),
  'PromoCodeField': () => const Column(
    children: [
      ContrastPromoCodeField(onApply: _noopV, error: 'This code has ended.'),
      ContrastSpace.gapLg,
      ContrastPromoCodeField(
        onApply: _noopV,
        applied: 'SAVE20',
        appliedSummary: '20% off',
        onRemove: _noop,
      ),
    ],
  ),
  'Accordion': () => const Column(
    children: [
      ContrastAccordion(
        title: 'Delivery and returns',
        summary: 'Free over USD 50',
        initiallyOpen: true,
        child: Text('Returns are free for 30 days.'),
      ),
      ContrastAccordion(title: 'Flat', flat: true, child: Text('Inside')),
    ],
  ),
  'ActionBar': () => const Column(
    children: [
      ContrastActionBar(
        actionLabel: 'Book now',
        price: 'USD 89',
        unit: '/ night',
        original: 'USD 120',
        onAction: _noop,
      ),
      ContrastActionBar(
        actionLabel: 'Add to basket',
        price: 'USD 24',
        style: ContrastActionBarStyle.label,
        onAction: _noop,
      ),
      ContrastActionBar(
        actionLabel: 'Sold out',
        price: 'USD 24',
        style: ContrastActionBarStyle.label,
        onAction: null,
      ),
      ContrastActionBar(
        actionLabel: 'Linen shirt',
        price: 'USD 48',
        quantity: 2,
        onQuantity: _noopV,
        onAction: null,
      ),
      ContrastActionBar(
        actionLabel: 'Confirm booking',
        style: ContrastActionBarStyle.full,
        onAction: _noop,
      ),
    ],
  ),
  'SheetHeader': () => const Column(
    children: [
      ContrastSheetHeader(
        title: 'Filters',
        subtitle: '24 results',
        onBack: _noop,
        actionLabel: 'Clear all',
        onAction: _noop,
      ),
      ContrastSheetHeader.lead(
        title: 'Sam Rivera',
        subtitle: 'Seller since 2021',
        leading: ContrastAvatar(name: 'Sam Rivera'),
        detail: ContrastRating(value: 4.9, count: 120),
      ),
      ContrastSheetHeader.centered(
        title: 'Turn on notifications',
        subtitle: 'We only write about your orders.',
        icon: ContrastIcons.notifications,
      ),
    ],
  ),
  'FactsGrid': () => const ContrastFactsGrid(
    facts: [
      ContrastFact(icon: ContrastIcons.time, value: '3 h', label: 'Duration'),
      ContrastFact(icon: ContrastIcons.route, value: '8 km', label: 'Distance'),
      ContrastFact(icon: ContrastIcons.person, value: '2–8', label: 'Group'),
      ContrastFact(icon: ContrastIcons.language, value: 'EN', label: 'Guide'),
    ],
  ),
  'MeterRow': () => const ContrastMeterRow(label: 'Match', value: 0.82),
  'LevelMeter': () => const ContrastLevelMeter(
    label: 'Difficulty',
    level: 2,
    levels: ['Easy', 'Moderate', 'Hard'],
    note: 'Some steep steps.',
    icon: ContrastIcons.route,
  ),
  'InclusionList': () => const ContrastInclusionList(
    included: ['Delivery', 'Setup at home'],
    excluded: ['Removal of the old one'],
  ),
  'CartLine': () => const ContrastCartLine(
    title: 'Linen shirt, relaxed fit',
    variant: 'Large, white',
    price: 'USD 48.00',
    original: 'USD 60.00',
    quantity: 1,
    onQuantity: _noopV,
    onRemove: _noop,
  ),
  'QuickReplies': () => const Column(
    children: [
      ContrastQuickReplies(
        options: ['Yes', 'On my way', 'Can we move it to Friday?'],
        onSelected: _noopV,
      ),
      ContrastQuickReplies(
        options: ['Yes', 'On my way'],
        onSelected: _noopV,
        wrap: true,
      ),
      ContrastChatNote(text: 'Alex joined', icon: ContrastIcons.person),
    ],
  ),
  'ConversationTile': () => const Column(
    children: [
      ContrastConversationTile(
        title: 'Alex Kim',
        preview: 'See you at nine.',
        time: '09:41',
        unread: 3,
        tag: 'Order',
        onTap: _noop,
      ),
      ContrastConversationTile(
        title: 'Support',
        preview: 'Your ticket is closed.',
        time: 'Mon',
        icon: ContrastIcons.help,
        muted: true,
        onTap: _noop,
      ),
    ],
  ),
  'ChatComposerDocked': () => ContrastChatComposer(
    onSend: (_) {},
    onAttach: _noop,
    onStop: _noop,
    docked: true,
  ),
  'ListPage': () => const SizedBox(
    height: 700,
    child: ContrastListPage(
      title: 'Checkout',
      onBack: _noop,
      header: Padding(
        padding: EdgeInsets.symmetric(horizontal: ContrastSpace.lg),
        child: ContrastSearchField(),
      ),
      floatingBar: ContrastActionBar(
        actionLabel: 'Pay USD 120',
        style: ContrastActionBarStyle.full,
        onAction: _noop,
      ),
      children: [Text('First'), Text('Second')],
    ),
  ),
  'DetailPage': () => SizedBox(
    height: 700,
    child: ContrastDetailPage(
      onBack: _noop,
      media: ColoredBox(color: ContrastColors.light.skeleton),
      actions: (context, onImage) => [
        ContrastFavoriteButton(
          selected: false,
          onImage: onImage,
          onChanged: _noopV,
        ),
      ],
      floatingBar: const ContrastActionBar(
        actionLabel: 'Buy',
        price: 'USD 89',
        onAction: _noop,
      ),
      children: const [Text('Linen shirt'), Text('Relaxed fit.')],
    ),
  ),
};
