/// One order. Replace with your own model.
class Order {
  const Order({
    required this.title,
    required this.total,
    required this.date,
    required this.open,
  });

  final String title;
  final double total;
  final DateTime date;
  final bool open;
}

/// Why loading failed; the screen shows a different state for each.
enum OrdersFailure { offline, server }

/// Thrown by [OrdersRepository.load].
class OrdersException implements Exception {
  const OrdersException(this.failure);

  final OrdersFailure failure;
}

/// The screen's data source. Swap [DemoOrdersRepository] for your API.
abstract class OrdersRepository {
  Future<List<Order>> load();
}

/// Sample data so the app runs before the backend exists.
class DemoOrdersRepository implements OrdersRepository {
  @override
  Future<List<Order>> load() async => [
    Order(
      title: 'Desk lamp',
      total: 120,
      date: DateTime(2027, 1, 5),
      open: true,
    ),
    Order(
      title: 'Oak shelf',
      total: 89.5,
      date: DateTime(2026, 12, 2),
      open: false,
    ),
  ];
}
