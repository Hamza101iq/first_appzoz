import 'package:flutter/material.dart';

import '../auth_service.dart';
import '../core/api/api_client.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/parsers.dart';
import '../models/cart.dart';
import '../models/checkout.dart';
import '../services/checkout_service.dart';
import 'orders_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Cart cart;

  const CheckoutScreen({super.key, required this.cart});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _postalController = TextEditingController();
  final _countryController = TextEditingController(text: 'Egypt');
  final _promoController = TextEditingController();

  List<ShippingMethod> _methods = const [];
  ShippingMethod? _selectedMethod;
  CheckoutPreview? _preview;
  PromoResult? _promo;
  String _paymentMethod = 'CashOnDelivery';

  bool _loadingMethods = true;
  bool _placing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController.text = AuthService.userName ?? '';
    _loadMethods();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalController.dispose();
    _countryController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _loadMethods() async {
    setState(() {
      _loadingMethods = true;
      _error = null;
    });
    try {
      final methods = await CheckoutService.fetchShippingMethods();
      if (!mounted) return;
      setState(() {
        _methods = methods;
        _selectedMethod = methods.isEmpty ? null : methods.first;
        _loadingMethods = false;
      });
      if (_selectedMethod != null) {
        await _refreshPreview();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingMethods = false;
      });
    }
  }

  ShippingAddress _address() {
    return ShippingAddress(
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      postalCode: _postalController.text.trim(),
      country: _countryController.text.trim(),
    );
  }

  /// Totals come from the server. If the address is still incomplete the call
  /// fails with a validation error, so we keep the local estimate instead.
  Future<void> _refreshPreview() async {
    final method = _selectedMethod;
    if (method == null) return;

    try {
      final preview = await CheckoutService.preview(
        cartId: widget.cart.cartId,
        shippingMethodId: method.shippingMethodId,
        address: _address(),
        promoCode: _promo?.isValid == true ? _promoController.text.trim() : null,
      );
      if (!mounted) return;
      setState(() => _preview = preview);
    } catch (_) {
      if (!mounted) return;
      setState(() => _preview = null);
    }
  }

  Future<void> _applyPromo() async {
    final code = _promoController.text.trim();
    if (code.isEmpty) {
      setState(() => _promo = null);
      return;
    }

    try {
      final result = await CheckoutService.validatePromo(
        code: code,
        orderSubTotal: widget.cart.totalAmount,
      );
      if (!mounted) return;
      setState(() => _promo = result);
      if (result.isValid) {
        await _refreshPreview();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _promo = PromoResult(
          isValid: false,
          errorMessage: e.message,
          discountAmount: 0,
          finalTotal: 0,
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final method = _selectedMethod;
    if (method == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a shipping method first.')),
      );
      return;
    }

    setState(() => _placing = true);
    try {
      final result = await CheckoutService.placeOrder(
        cartId: widget.cart.cartId,
        shippingMethodId: method.shippingMethodId,
        address: _address(),
        paymentMethod: _paymentMethod,
        promoCode: _promo?.isValid == true ? _promoController.text.trim() : null,
      );

      if (!mounted) return;
      setState(() => _placing = false);

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Order placed'),
          content: Text(result.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OrdersScreen()),
        (route) => route.isFirst,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: _loadingMethods
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: _loadMethods, child: const Text('Try again')),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const _SectionTitle('Shipping address'),
                      _field(_nameController, 'Full name'),
                      _field(_phoneController, 'Phone', keyboard: TextInputType.phone),
                      _field(_streetController, 'Street'),
                      _field(_cityController, 'City'),
                      Row(
                        children: [
                          Expanded(child: _field(_stateController, 'State')),
                          const SizedBox(width: 12),
                          Expanded(child: _field(_postalController, 'Postal code')),
                        ],
                      ),
                      _field(_countryController, 'Country'),
                      const SizedBox(height: 12),
                      const _SectionTitle('Shipping method'),
                      if (_methods.isEmpty)
                        const Text('No shipping methods available')
                      else
                        ..._methods.map(
                          (method) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              _selectedMethod?.shippingMethodId == method.shippingMethodId
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: AppColors.primary,
                            ),
                            title: Text(method.name),
                            subtitle: Text(
                              '${money(method.baseCost)} · ${method.estimatedDays} days',
                            ),
                            onTap: () {
                              setState(() => _selectedMethod = method);
                              _refreshPreview();
                            },
                          ),
                        ),
                      const SizedBox(height: 12),
                      const _SectionTitle('Promo code'),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _promoController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Enter code',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(onPressed: _applyPromo, child: const Text('Apply')),
                        ],
                      ),
                      if (_promo != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _promo!.isValid
                                ? 'Code applied: -${money(_promo!.discountAmount)}'
                                : (_promo!.errorMessage ?? 'This code is not valid'),
                            style: TextStyle(
                              color: _promo!.isValid ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      const _SectionTitle('Payment'),
                      _paymentTile('CashOnDelivery', 'Cash on delivery'),
                      _paymentTile('Wallet', 'Wallet balance'),
                      _paymentTile('PayPal', 'PayPal'),
                      const SizedBox(height: 12),
                      const _SectionTitle('Summary'),
                      _summaryRow('Items', money(_preview?.subTotal ?? widget.cart.totalAmount)),
                      _summaryRow(
                        'Shipping',
                        money(_preview?.shippingCost ?? _selectedMethod?.baseCost ?? 0),
                      ),
                      if ((_preview?.discountAmount ?? 0) > 0)
                        _summaryRow('Discount', '-${money(_preview!.discountAmount)}'),
                      const Divider(),
                      _summaryRow(
                        'Total',
                        money(
                          _preview?.totalAmount ??
                              widget.cart.totalAmount + (_selectedMethod?.baseCost ?? 0),
                        ),
                        bold: true,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _placing ? null : _placeOrder,
                          child: _placing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Place order'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return '$label is required';
          return null;
        },
      ),
    );
  }

  Widget _paymentTile(String value, String title) {
    final selected = _paymentMethod == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: AppColors.primary,
      ),
      title: Text(title),
      onTap: () => setState(() => _paymentMethod = value),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontSize: bold ? 17 : 14,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: style),
          const Spacer(),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
