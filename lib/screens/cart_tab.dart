import 'package:flutter/material.dart';

import '../auth_service.dart';
import '../core/api/api_client.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/parsers.dart';
import '../models/cart.dart';
import '../services/cart_service.dart';
import 'checkout_screen.dart';

class CartTab extends StatefulWidget {
  const CartTab({super.key});

  @override
  CartTabState createState() => CartTabState();
}

class CartTabState extends State<CartTab> {
  Cart? _cart;
  bool _loading = true;
  String? _error;
  final Set<int> _busy = <int>{};

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    if (AuthService.token == null) {
      setState(() {
        _loading = false;
        _error = 'Please sign in to see your cart.';
        _cart = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cart = await CartService.fetchCart();
      if (!mounted) return;
      setState(() {
        _cart = cart;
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

  Future<void> _changeQuantity(CartItem item, int quantity) async {
    if (_busy.contains(item.productId)) return;

    if (quantity <= 0) {
      await _remove(item);
      return;
    }

    setState(() => _busy.add(item.productId));
    try {
      await CartService.updateQuantity(productId: item.productId, quantity: quantity);
      await reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(item.productId));
    }
  }

  Future<void> _remove(CartItem item) async {
    setState(() => _busy.add(item.productId));
    try {
      await CartService.removeItem(item.productId);
      await reload();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _busy.remove(item.productId));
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
              const Icon(Icons.shopping_cart_outlined, size: 40, color: AppColors.textSecondary),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: reload, child: const Text('Refresh')),
            ],
          ),
        ),
      );
    }

    final cart = _cart;
    if (cart == null || cart.isEmpty) {
      return const Center(child: Text('Your cart is empty'));
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: reload,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: cart.items.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = cart.items[index];
                final busy = _busy.contains(item.productId);
                return ListTile(
                  title: Text(item.productName, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text(money(item.unitPrice)),
                  trailing: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => _changeQuantity(item, item.quantity - 1),
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: item.canIncrease
                                  ? () => _changeQuantity(item, item.quantity + 1)
                                  : null,
                            ),
                            IconButton(
                              icon: Icon(Icons.delete_outline, color: AppColors.error),
                              onPressed: () => _remove(item),
                            ),
                          ],
                        ),
                );
              },
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Total'),
                    const Spacer(),
                    Text(
                      money(cart.totalAmount),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () async {
                      final cart = _cart;
                      if (cart == null) return;
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CheckoutScreen(cart: cart),
                        ),
                      );
                      reload();
                    },
                    child: const Text('Checkout'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
