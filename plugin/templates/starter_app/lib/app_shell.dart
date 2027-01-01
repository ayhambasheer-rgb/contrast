import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

import 'data/orders_repository.dart';
import 'screens/account_screen.dart';
import 'screens/home_screen.dart';
import 'screens/orders_screen.dart';

/// Top-level sections: 3–5 destinations in the floating island.
const appDestinations = [
  ContrastDestination(icon: ContrastIcons.home, label: 'Home'),
  ContrastDestination(icon: ContrastIcons.ticket, label: 'Orders'),
  ContrastDestination(icon: ContrastIcons.person, label: 'Account'),
];

/// One shell Scaffold for the whole app. `extendBody` lets content scroll
/// under the island; each tab's scroll view clears it with
/// `SliverSafeArea(top: false)`.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.orders});

  final OrdersRepository orders;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: ContrastTabSwitcher(
      index: _tab, // fades, and keeps each tab's state and scroll position
      children: [
        HomeScreen(onSeeOrders: () => setState(() => _tab = 1)),
        OrdersScreen(repository: widget.orders),
        const AccountScreen(),
      ],
    ),
    bottomNavigationBar: ContrastBottomNav(
      destinations: appDestinations,
      selectedIndex: _tab,
      onSelected: (i) => setState(() => _tab = i),
    ),
  );
}
