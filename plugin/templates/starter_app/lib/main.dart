import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_shell.dart';
import 'data/orders_repository.dart';

void main() => runApp(StarterApp(orders: DemoOrdersRepository()));

/// The app: Contrast light/dark themes, English and Arabic (RTL), and the
/// island shell. Change the product font with
/// `ContrastTheme.light.copyWith(typography: ContrastTypography.withFamily('Inter'))`.
class StarterApp extends StatelessWidget {
  const StarterApp({super.key, required this.orders, this.locale});

  final OrdersRepository orders;

  /// Forces a locale (tests, previews); null follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Contrast starter',
    debugShowCheckedModeBanner: false,
    theme: ContrastTheme.material(ContrastTheme.light),
    darkTheme: ContrastTheme.material(ContrastTheme.dark),
    locale: locale,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    home: AppShell(orders: orders),
  );
}
