import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pages/components_page.dart';
import 'pages/demo.dart';
import 'pages/foundations_page.dart';
import 'pages/guidelines_page.dart';
import 'pages/patterns_page.dart';

void main() => runApp(const GalleryApp());

/// The Contrast gallery: foundations, components, patterns and guidelines,
/// with light/dark and LTR/RTL toggles.
class GalleryApp extends StatefulWidget {
  const GalleryApp({
    super.key,
    this.initialDark = false,
    this.initialRtl = false,
  });

  final bool initialDark;
  final bool initialRtl;

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late bool _dark = widget.initialDark;
  late bool _rtl = widget.initialRtl;

  @override
  void initState() {
    super.initState();
    // Screenshot / deep-link support: ?theme=dark&dir=rtl&page=1
    final q = Uri.base.queryParameters;
    if (q['theme'] == 'dark') _dark = true;
    if (q['dir'] == 'rtl') _rtl = true;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Contrast',
    debugShowCheckedModeBanner: false,
    theme: ContrastTheme.material(ContrastTheme.light),
    darkTheme: ContrastTheme.material(ContrastTheme.dark),
    themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
    locale: _rtl ? const Locale('ar') : const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: GalleryHome(
      dark: _dark,
      rtl: _rtl,
      onToggleDark: () => setState(() => _dark = !_dark),
      onToggleRtl: () => setState(() => _rtl = !_rtl),
    ),
  );
}

class GalleryHome extends StatefulWidget {
  const GalleryHome({
    super.key,
    required this.dark,
    required this.rtl,
    required this.onToggleDark,
    required this.onToggleRtl,
  });

  final bool dark;
  final bool rtl;
  final VoidCallback onToggleDark;
  final VoidCallback onToggleRtl;

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

class _GalleryHomeState extends State<GalleryHome> {
  int _index = int.tryParse(Uri.base.queryParameters['page'] ?? '') ?? 0;

  static const _destinations = [
    ContrastDestination(icon: ContrastIcons.palette, label: 'Foundations'),
    ContrastDestination(icon: ContrastIcons.grid, label: 'Components'),
    ContrastDestination(icon: ContrastIcons.layout, label: 'Patterns'),
    ContrastDestination(icon: ContrastIcons.book, label: 'Guidelines'),
  ];

  static const _titles = [
    'Foundations',
    'Components',
    'Patterns',
    'Guidelines',
  ];

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= ContrastSize.railBreakpoint;
    final body = Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ContrastSize.maxContentWidth + ContrastSpace.xxl * 2,
        ),
        child: ContrastTabSwitcher(
          index: _index.clamp(0, 3),
          children: const [
            FoundationsPage(),
            ComponentsPage(),
            PatternsPage(),
            GuidelinesPage(),
          ],
        ),
      ),
    );
    return Scaffold(
      // The floating island: content scrolls under it.
      extendBody: !wide,
      appBar: ContrastTopBar(
        title: _titles[_index.clamp(0, 3)],
        leading: const SizedBox.square(
          dimension: ContrastSize.minTouch,
          child: Center(child: DemoMark()),
        ),
        actions: [
          ContrastIconButton(
            icon: ContrastIcons.textDirection,
            variant: ContrastIconButtonVariant.surface,
            semanticLabel: widget.rtl
                ? 'Switch to left-to-right'
                : 'Switch to right-to-left',
            onPressed: widget.onToggleRtl,
          ),
          ContrastIconButton(
            variant: ContrastIconButtonVariant.surface,
            icon: widget.dark
                ? ContrastIcons.lightMode
                : ContrastIcons.darkMode,
            semanticLabel: widget.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: widget.onToggleDark,
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                ContrastNavigationRail(
                  destinations: _destinations,
                  selectedIndex: _index.clamp(0, 3),
                  onSelected: (i) => setState(() => _index = i),
                ),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : ContrastBottomNav(
              destinations: _destinations,
              selectedIndex: _index.clamp(0, 3),
              onSelected: (i) => setState(() => _index = i),
            ),
    );
  }
}
