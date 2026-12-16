import 'package:flutter/material.dart';

import 'promo_service.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final _codeController = TextEditingController();
  final _totalController = TextEditingController();

  bool _loadingDetails = false;
  bool _loadingValidate = false;
  String? _error;
  Promotion? _promotion;
  PromoValidation? _validation;

  @override
  void dispose() {
    _codeController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  Future<void> _details() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _error = 'Enter a promo code first';
      });
      return;
    }

    setState(() {
      _loadingDetails = true;
      _error = null;
      _promotion = null;
    });

    final result = await PromoService.getPromotion(code);

    if (!mounted) return;

    setState(() {
      _loadingDetails = false;
      _error = result.error;
      _promotion = result.data;
    });
  }

  Future<void> _validate() async {
    final code = _codeController.text.trim();
    final total = double.tryParse(_totalController.text.trim());

    if (code.isEmpty || total == null) {
      setState(() {
        _error = 'Enter a promo code and your order total';
      });
      return;
    }

    setState(() {
      _loadingValidate = true;
      _error = null;
      _validation = null;
    });

    final result = await PromoService.validate(code, total);

    if (!mounted) return;

    setState(() {
      _loadingValidate = false;
      _error = result.error;
      _validation = result.data;
    });
  }

  Widget _loader() => const SizedBox(
    height: 20,
    width: 20,
    child: CircularProgressIndicator(strokeWidth: 2),
  );

  @override
  Widget build(BuildContext context) {
    final p = _promotion;
    final v = _validation;

    return Scaffold(
      appBar: AppBar(title: const Text('Promo codes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Promo code (e.g. WELCOME10)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _loadingDetails ? null : _details,
              child: _loadingDetails ? _loader() : const Text('Show details'),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _totalController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Order total',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loadingValidate ? null : _validate,
              child: _loadingValidate
                  ? _loader()
                  : const Text('Apply to order'),
            ),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          if (p != null)
            Card(
              child: ListTile(
                title: Text(p.code),
                subtitle: Text(
                  'Discount: ${p.discountText}\n'
                  'Min order: ${p.minOrderText}\n'
                  'Expires: ${p.expiryText}\n'
                  '${p.isActive ? 'Active' : 'Not active'}',
                ),
              ),
            ),
          if (v != null)
            Card(
              child: ListTile(
                title: Text(v.isValid ? 'Code is valid' : 'Code is not valid'),
                subtitle: Text(
                  v.isValid
                      ? 'Discount: ${v.discountAmount}\n'
                            'Final total: ${v.finalTotal}'
                      : (v.errorMessage ?? 'This code cannot be used'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
