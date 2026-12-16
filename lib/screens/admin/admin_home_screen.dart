import 'package:flutter/material.dart';

import 'admin_categories_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_promo_codes_screen.dart';
import 'admin_shipping_screen.dart';
import 'admin_users_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin panel')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Orders'),
            subtitle: const Text('Every order in the store, change its status'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminOrdersScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categories'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminCategoriesScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.local_offer_outlined),
            title: const Text('Promo codes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminPromoCodesScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.local_shipping_outlined),
            title: const Text('Shipping methods'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminShippingScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Users'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminUsersScreen()),
          ),
        ],
      ),
    );
  }
}
