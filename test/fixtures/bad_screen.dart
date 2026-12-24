// A deliberately bad screen: compiles, but breaks every Contrast rule.
// test/check_test.dart asserts that `dart run contrast:check` reports each
// rule here. Run it by hand to see the report:
//
//   dart run contrast:check test/fixtures/bad_screen.dart

// ignore_for_file: use_decorated_box, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

/// Bad: Material widgets, raw values, left/right, two primaries.
class BadScreen extends StatefulWidget {
  /// Creates the bad screen.
  const BadScreen({super.key});

  @override
  State<BadScreen> createState() => _BadScreenState();
}

class _BadScreenState extends State<BadScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Orders'),
      actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.search))],
    ),
    body: ListView(
      padding: const EdgeInsets.only(left: 16, right: 10),
      children: [
        Container(
          height: 40,
          alignment: Alignment.centerLeft,
          child: const Text(
            'Status',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.red,
            border: Border.all(color: const Color(0xFF666666)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Payment failed',
            style: TextStyle(color: ContrastPalette.grey500),
          ),
        ),
        GestureDetector(onTap: () {}, child: const Text('Details')),
        AnimatedOpacity(
          opacity: 1,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: SegmentedButton<int>(
              segments: [ButtonSegment(value: 0, label: Text('All'))],
              selected: {0},
            ),
          ),
        ),
        ContrastButton(label: 'Pay now', onPressed: () {}),
        ContrastButton(label: 'Pay later', onPressed: () {}),
      ],
    ),
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: _tab,
      onTap: (i) => setState(() => _tab = i),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
      ],
    ),
  );
}
