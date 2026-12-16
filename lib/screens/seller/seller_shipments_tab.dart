import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/constants/app_colors.dart';
import '../../models/shipment.dart';
import '../../services/seller_service.dart';

class SellerShipmentsTab extends StatefulWidget {
  const SellerShipmentsTab({super.key});

  @override
  State<SellerShipmentsTab> createState() => _SellerShipmentsTabState();
}

class _SellerShipmentsTabState extends State<SellerShipmentsTab> {
  bool _loading = true;
  String? _error;
  List<Shipment> _shipments = const [];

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
      final shipments = await SellerService.fetchMyShipments();
      if (!mounted) return;
      setState(() {
        _shipments = shipments;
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

  Future<void> _markShipped(Shipment shipment) async {
    final carrierController = TextEditingController();
    final trackingController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ship order #${shipment.orderId ?? ''}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: carrierController,
              decoration: const InputDecoration(labelText: 'Carrier (optional)'),
            ),
            TextField(
              controller: trackingController,
              decoration: const InputDecoration(labelText: 'Tracking number (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ship')),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await SellerService.markShipped(
        shipmentId: shipment.shipmentId,
        carrier: carrierController.text.trim().isEmpty ? null : carrierController.text.trim(),
        trackingNumber:
            trackingController.text.trim().isEmpty ? null : trackingController.text.trim(),
      );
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
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: _load, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    if (_shipments.isEmpty) {
      return const Center(child: Text('No shipments yet'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _shipments.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final shipment = _shipments[index];
          final canShip = shipment.status.toLowerCase() == 'pending';
          return ListTile(
            title: Text('Shipment #${shipment.shipmentId}'),
            subtitle: Text(
              'Order #${shipment.orderId ?? '-'} · ${shipment.status}'
              '${shipment.carrier == null ? '' : ' · ${shipment.carrier}'}',
            ),
            trailing: canShip
                ? TextButton(
                    onPressed: () => _markShipped(shipment),
                    child: const Text('Ship'),
                  )
                : Icon(Icons.check_circle_outline, color: AppColors.success),
          );
        },
      ),
    );
  }
}
