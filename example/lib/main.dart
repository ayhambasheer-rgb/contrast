import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pages/components_page.dart';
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
    ContrastDestination(
      icon: Icons.palette_outlined,
      selectedIcon: Icons.palette,
      label: 'Foundations',
    ),
    ContrastDestination(
      icon: Icons.widgets_outlined,
      selectedIcon: Icons.widgets,
      label: 'Components',
    ),
    ContrastDestination(
      icon: Icons.view_quilt_outlined,
      selectedIcon: Icons.view_quilt,
      label: 'Patterns',
    ),
    ContrastDestination(
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      label: 'Guidelines',
    ),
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
    final page = switch (_index.clamp(0, 3)) {
      0 => const FoundationsPage(),
      1 => const ComponentsPage(),
      2 => const PatternsPage(),
      _ => const GuidelinesPage(),
    };
    final body = Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: ContrastSize.maxContentWidth + ContrastSpace.xxl * 2,
        ),
        child: page,
      ),
    );
    return Scaffold(
      appBar: ContrastTopBar(
        title: _titles[_index.clamp(0, 3)],
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: ContrastSpace.lg),
          child: Center(child: _Mark()),
        ),
        actions: [
          ContrastIconButton(
            icon: widget.rtl
                ? Icons.format_textdirection_l_to_r
                : Icons.format_textdirection_r_to_l,
            semanticLabel: widget.rtl
                ? 'Switch to left-to-right'
                : 'Switch to right-to-left',
            onPressed: widget.onToggleRtl,
          ),
          ContrastIconButton(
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

/// The Contrast mark: a half-black, half-white disc.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: ContrastSize.iconMd,
        height: ContrastSize.iconMd,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: c.textPrimary,
            width: ContrastStroke.strong,
          ),
          gradient: LinearGradient(
            colors: [c.textPrimary, c.textPrimary, c.canvas, c.canvas],
            stops: const [0, 0.5, 0.5, 1],
          ),
        ),
      ),
    );
  }
}
