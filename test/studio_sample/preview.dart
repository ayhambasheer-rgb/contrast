// Written by Contrast Studio. The design system in your brand, as a real app:
//
//   flutter run -t lib/design_system/preview.dart
//
// It is safe to delete, and `dart run contrast:studio generate` writes it
// again.
import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'brand.dart';

void main() => runApp(const DesignSystemPreview());

/// The preview app: brand, components and screens, in both themes and both
/// reading directions.
class DesignSystemPreview extends StatefulWidget {
  /// The preview.
  const DesignSystemPreview({super.key});

  @override
  State<DesignSystemPreview> createState() => _DesignSystemPreviewState();
}

class _DesignSystemPreviewState extends State<DesignSystemPreview> {
  bool _dark = false;
  bool _rtl = false;
  int _tab = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '${Brand.name} design system',
    debugShowCheckedModeBanner: false,
    theme: Brand.lightTheme,
    darkTheme: Brand.darkTheme,
    themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    locale: Locale(_rtl ? 'ar' : 'en'),
    home: Scaffold(
      extendBody: true,
      appBar: ContrastTopBar(
        title: const ['Brand', 'Components', 'Screens'][_tab],
        actions: [
          ContrastIconButton(
            icon: ContrastIcons.textDirection,
            semanticLabel: 'Switch reading direction',
            variant: ContrastIconButtonVariant.surface,
            onPressed: () => setState(() => _rtl = !_rtl),
          ),
          ContrastIconButton(
            icon: _dark ? ContrastIcons.lightMode : ContrastIcons.darkMode,
            semanticLabel: 'Switch theme',
            variant: ContrastIconButtonVariant.surface,
            onPressed: () => setState(() => _dark = !_dark),
          ),
        ],
      ),
      body: ContrastTabSwitcher(
        index: _tab,
        children: const [_BrandPage(), _ComponentsPage(), _ScreensPage()],
      ),
      bottomNavigationBar: ContrastBottomNav(
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
        destinations: const [
          ContrastDestination(icon: ContrastIcons.palette, label: 'Brand'),
          ContrastDestination(icon: ContrastIcons.grid, label: 'Components'),
          ContrastDestination(icon: ContrastIcons.layout, label: 'Screens'),
        ],
      ),
    ),
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsetsDirectional.fromSTEB(
      ContrastSpace.lg,
      ContrastSpace.sm,
      ContrastSpace.lg,
      ContrastSpace.xl + MediaQuery.paddingOf(context).bottom,
    ),
    children: children,
  );
}

class _BrandPage extends StatelessWidget {
  const _BrandPage();

  @override
  Widget build(BuildContext context) {
    final brand = BrandAccent.of(context);
    return _Page(
      children: [
        const ContrastCard(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: ContrastSpace.xl),
            child: Center(child: BrandLogo(height: ContrastSize.avatarXl)),
          ),
        ),
        ContrastSpace.gapMd,
        DecoratedBox(
          decoration: BoxDecoration(
            color: brand.accent,
            borderRadius: ContrastRadius.cardAll,
          ),
          child: Padding(
            padding: const EdgeInsets.all(ContrastSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Brand.name,
                  style: context.type.headlineSmall.copyWith(
                    color: brand.onAccent,
                  ),
                ),
                ContrastSpace.gapXs,
                Text(
                  'A brand moment: your colour, with text that stays readable.',
                  style: context.type.bodyMedium.copyWith(
                    color: brand.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ),
        ContrastSpace.gapXl,
        const ContrastSectionHeader(title: 'Type'),
        Text('Headline', style: context.type.headlineMedium),
        ContrastSpace.gapSm,
        Text('Title of a card', style: context.type.titleMedium),
        ContrastSpace.gapSm,
        Text(
          'Body text stays easy to read at every size. النص العربي واضح أيضًا.',
          style: context.type.bodyLarge,
        ),
        ContrastSpace.gapXl,
        const ContrastSectionHeader(title: 'Contrast'),
        ContrastCard(
          child: Column(
            children: [
              for (final p in context.colors.pairs)
                ContrastSummaryRow(
                  label: p.name,
                  value: '${p.ratio.toStringAsFixed(1)}:1',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComponentsPage extends StatefulWidget {
  const _ComponentsPage();

  @override
  State<_ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<_ComponentsPage> {
  String _range = 'week';
  String _speed = 'standard';
  bool _updates = true;
  bool _stock = true;

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      ContrastButton(
        label: 'Main action',
        expand: true,
        onPressed: () => ContrastToast.show(
          context,
          'Saved',
          status: ContrastStatus.success,
        ),
      ),
      ContrastSpace.gapMd,
      Wrap(
        spacing: ContrastSpace.sm,
        runSpacing: ContrastSpace.sm,
        children: [
          ContrastButton(
            label: 'Secondary',
            variant: ContrastButtonVariant.secondary,
            onPressed: () {},
          ),
          ContrastButton(
            label: 'Delete',
            variant: ContrastButtonVariant.destructive,
            onPressed: () {},
          ),
          ContrastChip(
            label: 'In stock',
            selected: _stock,
            onSelected: (v) => setState(() => _stock = v),
          ),
        ],
      ),
      ContrastSpace.gapLg,
      ContrastSegmentedControl<String>(
        selected: _range,
        onChanged: (v) => setState(() => _range = v),
        segments: const [
          ContrastOption(value: 'day', label: 'Day'),
          ContrastOption(value: 'week', label: 'Week'),
          ContrastOption(value: 'month', label: 'Month'),
        ],
      ),
      ContrastSpace.gapLg,
      const ContrastTextField(
        label: 'Email',
        helper: 'We send the receipt here.',
        prefixIcon: ContrastIcons.mail,
      ),
      ContrastSpace.gapLg,
      for (final (id, title, price) in const [
        ('standard', 'Standard', 'Free'),
        ('express', 'Express', '9.00'),
      ]) ...[
        ContrastOptionTile(
          title: title,
          trailing: ContrastPrice(amount: price),
          selected: _speed == id,
          onTap: () => setState(() => _speed = id),
        ),
        ContrastSpace.gapSm,
      ],
      ContrastSpace.gapSm,
      ContrastCard(
        child: ContrastSwitch(
          label: 'Order updates',
          value: _updates,
          onChanged: (v) => setState(() => _updates = v),
        ),
      ),
      ContrastSpace.gapLg,
      const ContrastNotice(
        status: ContrastStatus.success,
        message: 'Your address was saved.',
      ),
      ContrastSpace.gapSm,
      const ContrastNotice(
        status: ContrastStatus.error,
        title: 'Payment failed',
        message: 'Try another card. Status never uses the brand colour.',
      ),
    ],
  );
}

class _ScreensPage extends StatelessWidget {
  const _ScreensPage();

  @override
  Widget build(BuildContext context) => _Page(
    children: [
      for (final (title, text, screen) in const [
        ('Checkout', 'A summary, a choice and one main action', _Checkout()),
        ('Empty list', 'What people see before there is anything', _Empty()),
      ]) ...[
        ContrastOpenCard<void>(
          useRootNavigator: true,
          cardBuilder: (context, open) => ContrastCard(
            onTap: open,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: context.type.titleSmall),
                Text(text, style: context.type.bodyMedium),
              ],
            ),
          ),
          pageBuilder: (context, close) => screen,
        ),
        ContrastSpace.gapMd,
      ],
    ],
  );
}

class _Checkout extends StatelessWidget {
  const _Checkout();

  @override
  Widget build(BuildContext context) => ContrastListPage(
    title: 'Checkout',
    onBack: () => Navigator.maybePop(context),
    bottomBar: ContrastActionFooter(
      totalLabel: 'Total',
      total: '72.00',
      actionLabel: 'Pay now',
      onAction: () => Navigator.maybePop(context),
    ),
    children: const [
      ContrastStepIndicator(steps: ['Cart', 'Delivery', 'Payment'], current: 2),
      ContrastSpace.gapLg,
      ContrastKeyValueCard(
        title: 'Delivery',
        rows: [('Address', '12 Palm St'), ('Arrives', 'Tuesday')],
      ),
      ContrastSpace.gapMd,
      ContrastKeyValueCard(
        title: 'Summary',
        rows: [('Items', '68.00'), ('Delivery', '4.00')],
      ),
    ],
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => ContrastListPage(
    title: 'Orders',
    onBack: () => Navigator.maybePop(context),
    children: [
      ContrastEmptyState(
        title: 'No orders yet',
        message: 'When you buy something it shows up here.',
        actionLabel: 'Start shopping',
        onAction: () => Navigator.maybePop(context),
      ),
    ],
  );
}
