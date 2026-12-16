import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/parsers.dart';
import '../../models/promo_code.dart';
import '../../services/admin_service.dart';

class AdminPromoCodesScreen extends StatefulWidget {
  const AdminPromoCodesScreen({super.key});

  @override
  State<AdminPromoCodesScreen> createState() => _AdminPromoCodesScreenState();
}

class _AdminPromoCodesScreenState extends State<AdminPromoCodesScreen> {
  bool _loading = true;
  String? _error;
  List<PromoCode> _codes = const [];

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
      final codes = await AdminService.fetchPromoCodes();
      if (!mounted) return;
      setState(() {
        _codes = codes;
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

  Future<void> _openForm() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => const _PromoFormDialog(),
    );
    if (saved == true) _load();
  }

  Future<void> _toggle(PromoCode code) async {
    try {
      await AdminService.setPromoActive(code.promoCodeId, !code.isActive);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(PromoCode code) async {
    try {
      await AdminService.deletePromoCode(code.promoCodeId);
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
      appBar: AppBar(title: const Text('Promo codes')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : ListView.separated(
                  itemCount: _codes.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final code = _codes[index];
                    final value = code.discountType == 'Percentage'
                        ? '${code.discountValue.toStringAsFixed(0)}%'
                        : money(code.discountValue);
                    return ListTile(
                      title: Text(code.code),
                      subtitle: Text(
                        '$value off · min ${money(code.minOrderAmount)} · '
                        'expires ${code.shortExpiry}',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'toggle') _toggle(code);
                          if (value == 'delete') _delete(code);
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'toggle',
                            child: Text(code.isActive ? 'Deactivate' : 'Activate'),
                          ),
                          const PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

class _PromoFormDialog extends StatefulWidget {
  const _PromoFormDialog();

  @override
  State<_PromoFormDialog> createState() => _PromoFormDialogState();
}

class _PromoFormDialogState extends State<_PromoFormDialog> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _minAmount = TextEditingController(text: '0');
  final _expiry = TextEditingController(text: '2027-01-01');
  final _usageLimit = TextEditingController(text: '100');

  String _discountType = 'Percentage';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _minAmount.dispose();
    _expiry.dispose();
    _usageLimit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final code = _code.text.trim();
    final value = double.tryParse(_value.text.trim());
    final minAmount = double.tryParse(_minAmount.text.trim());
    final usageLimit = int.tryParse(_usageLimit.text.trim());
    final expiry = _expiry.text.trim();

    if (code.isEmpty || value == null || minAmount == null || usageLimit == null) {
      setState(() => _error = 'Fill every field with a valid value');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await AdminService.createPromoCode(
        code: code,
        discountType: _discountType,
        discountValue: value,
        minOrderAmount: minAmount,
        // The API wants a full date-time, so a plain yyyy-MM-dd becomes midnight.
        expiryDate: expiry.contains('T') ? expiry : '${expiry}T00:00:00',
        usageLimit: usageLimit,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New promo code'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Code'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _discountType,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(value: 'Percentage', child: Text('Percentage')),
                      DropdownMenuItem(value: 'FixedAmount', child: Text('Fixed amount')),
                    ],
                    onChanged: (value) => setState(() => _discountType = value ?? 'Percentage'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _value,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Value'),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _minAmount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Minimum order'),
            ),
            TextField(
              controller: _expiry,
              decoration: const InputDecoration(
                labelText: 'Expiry (yyyy-mm-dd)',
                helperText: 'Example: 2027-01-01',
              ),
            ),
            TextField(
              controller: _usageLimit,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Usage limit'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!, style: TextStyle(color: AppColors.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _saving ? null : _save, child: const Text('Save')),
      ],
    );
  }
}
