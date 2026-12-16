import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/utils/parsers.dart';
import '../../models/order.dart';
import '../../services/admin_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const List<String> _statuses = [
    'Pending',
    'Confirmed',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];

  bool _loading = true;
  String? _error;
  List<Order> _orders = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final orders = await AdminService.fetchOrders();
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _changeStatus(Order order) async {
    final status = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Change order status', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ..._statuses.map(
              (status) => ListTile(
                title: Text(status),
                trailing: order.status.toLowerCase() == status.toLowerCase()
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, status),
              ),
            ),
          ],
        ),
      ),
    );

    if (status == null || status == order.status) return;

    try {
      await AdminService.updateOrderStatus(orderId: order.id, status: status);
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: _orders.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      return ListTile(
                        title: Text('Order #${order.id}'),
                        subtitle: Text(
                          order.shortDate.isEmpty
                              ? order.status
                              : '${order.shortDate} · ${order.status}',
                        ),
                        trailing: Text(
                          money(order.totalAmount),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _changeStatus(order),
                      );
                    },
                  ),
                ),
    );
  }
}
