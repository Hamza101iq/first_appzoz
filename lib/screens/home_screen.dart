import 'package:flutter/material.dart';

import '../services/session_service.dart';
import 'cart_tab.dart';
import 'categories_tab.dart';
import 'home_tab.dart';
import 'menu_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  bool _isSeller = false;
  bool _isAdmin = false;
  final GlobalKey<CartTabState> _cartKey = GlobalKey<CartTabState>();

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    await SessionService.refresh();
    if (!mounted) return;
    setState(() {
      _isSeller = SessionService.isSeller;
      _isAdmin = SessionService.isAdmin;
    });
  }

  static const List<String> _titles = ['Elara', 'Categories', 'My cart', 'Account'];

  void _select(int index) {
    setState(() => _index = index);
    if (index == 2) {
      _cartKey.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: [
          const HomeTab(),
          const CategoriesTab(),
          CartTab(key: _cartKey),
          MenuTab(isSeller: _isSeller, isAdmin: _isAdmin),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
