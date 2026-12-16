import 'package:flutter/material.dart';

import 'seller_orders_tab.dart';
import 'seller_products_tab.dart';
import 'seller_shipments_tab.dart';
import 'seller_store_screen.dart';

class SellerHomeScreen extends StatelessWidget {
  const SellerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Seller panel'),
          actions: [
            IconButton(
              icon: const Icon(Icons.storefront_outlined),
              tooltip: 'My store',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SellerStoreScreen()),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Products'),
              Tab(text: 'Orders'),
              Tab(text: 'Shipments'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            SellerProductsTab(),
            SellerOrdersTab(),
            SellerShipmentsTab(),
          ],
        ),
      ),
    );
  }
}
