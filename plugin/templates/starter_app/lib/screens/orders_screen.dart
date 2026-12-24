import 'package:contrast/contrast.dart';
import 'package:flutter/material.dart';

import '../data/orders_repository.dart';

enum _Load { loading, ready, error, offline }

/// List: search, a filter chip, a live count and all four states —
/// loading (skeleton), empty (next step), error (Try again), offline.
/// From the Contrast skill's List template.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, required this.repository});

  final OrdersRepository repository;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  bool _openOnly = false;
  _Load _state = _Load.loading;
  List<Order> _orders = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _state = _Load.loading);
    try {
      final orders = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _state = _Load.ready;
      });
    } on OrdersException catch (e) {
      if (!mounted) return;
      setState(
        () => _state = e.failure == OrdersFailure.offline
            ? _Load.offline
            : _Load.error,
      );
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.toLowerCase();
    final results = [
      for (final o in _orders)
        if (o.title.toLowerCase().contains(q) && (!_openOnly || o.open)) o,
    ];
    return Scaffold(
      appBar: const ContrastTopBar(title: 'Orders'),
      body: CustomScrollView(
        slivers: [
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: const EdgeInsets.all(ContrastSpace.lg),
              sliver: SliverList.list(
                children: switch (_state) {
                  _Load.loading => [
                    for (var i = 0; i < 4; i++) ...[
                      const ContrastSkeleton(height: ContrastSize.controlLg),
                      ContrastSpace.gapSm,
                    ],
                  ],
                  _Load.error => [
                    ContrastEmptyState(
                      kind: ContrastEmptyKind.error,
                      title: 'We could not load your orders',
                      message: 'Your orders are safe. Try again in a moment.',
                      actionLabel: 'Try again',
                      onAction: _load,
                    ),
                  ],
                  _Load.offline => [
                    ContrastEmptyState(
                      kind: ContrastEmptyKind.offline,
                      title: 'You are offline',
                      message: 'Connect to the internet to see your orders.',
                      actionLabel: 'Retry',
                      onAction: _load,
                    ),
                  ],
                  _Load.ready when _orders.isEmpty => [
                    const ContrastEmptyState(
                      title: 'No orders yet',
                      message: 'Orders you place appear here.',
                    ),
                  ],
                  _Load.ready => [
                    ContrastSearchField(
                      hint: 'Search orders',
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                    ),
                    ContrastSpace.gapMd,
                    Wrap(
                      spacing: ContrastSpace.sm,
                      runSpacing: ContrastSpace.sm,
                      children: [
                        ContrastChip(
                          label: 'Open',
                          selected: _openOnly,
                          onSelected: (v) => setState(() => _openOnly = v),
                        ),
                      ],
                    ),
                    ContrastSpace.gapMd,
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        ContrastFormat.plural(results.length, 'order'),
                        style: context.type.labelMedium,
                      ),
                    ),
                    ContrastSpace.gapSm,
                    if (results.isEmpty)
                      ContrastEmptyState(
                        kind: ContrastEmptyKind.noResults,
                        title: 'No orders found',
                        message: 'Try another word or clear the filters.',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() {
                          _search.clear();
                          _openOnly = false;
                        }),
                      )
                    else
                      ContrastCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final o in results)
                              ContrastListTile(
                                title: o.title,
                                subtitle: ContrastFormat.date(context, o.date),
                                trailing: Text(
                                  ContrastFormat.currency(o.total, 'USD'),
                                  style: context.type.bodyMedium.tabular,
                                ),
                                onTap: () {},
                              ),
                          ],
                        ),
                      ),
                  ],
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
