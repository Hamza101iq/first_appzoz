import 'package:flutter/material.dart';

import '../addresses_screen.dart';
import '../auth_service.dart';
import '../login_screen.dart';
import '../profile_screen.dart';
import '../promotions_screen.dart';
import '../referrals_screen.dart';
import '../returns_screen.dart';
import '../services/session_service.dart';
import 'orders_screen.dart';
import 'admin/admin_home_screen.dart';
import 'seller/seller_home_screen.dart';

class MenuTab extends StatelessWidget {
  final bool isSeller;
  final bool isAdmin;

  const MenuTab({super.key, this.isSeller = false, this.isAdmin = false});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  void _logout(BuildContext context) {
    AuthService.token = null;
    AuthService.userName = null;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = AuthService.userName;
    final seller = isSeller || SessionService.isSeller;
    final admin = isAdmin || SessionService.isAdmin;
    return ListView(
      children: [
        if (name != null && name.isNotEmpty)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(name),
            subtitle: const Text('Signed in'),
          ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('My profile'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const ProfileScreen()),
        ),
        if (seller)
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('Seller panel'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const SellerHomeScreen()),
          ),
        if (admin)
          ListTile(
            leading: const Icon(Icons.admin_panel_settings_outlined),
            title: const Text('Admin panel'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(context, const AdminHomeScreen()),
          ),
        ListTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: const Text('My orders'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const OrdersScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: const Text('My addresses'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const AddressesScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.local_offer_outlined),
          title: const Text('Promotions'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const PromotionsScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.card_giftcard),
          title: const Text('Referrals'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const ReferralsScreen()),
        ),
        ListTile(
          leading: const Icon(Icons.assignment_return_outlined),
          title: const Text('Returns'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, const ReturnScreen()),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Log out', style: TextStyle(color: Colors.red)),
          onTap: () => _logout(context),
        ),
      ],
    );
  }
}
