import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/parsers.dart';
import '../../models/checkout.dart';
import '../../services/admin_service.dart';

class AdminShippingScreen extends StatefulWidget {
  const AdminShippingScreen({super.key});

  @override
  State<AdminShippingScreen> createState() => _AdminShippingScreenState();
}

class _AdminShippingScreenState extends State<AdminShippingScreen> {
  bool _loading = true;
  String? _error;
  List<ShippingMethod> _methods = const [];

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
      final methods = await AdminService.fetchShippingMethods();
      if (!mounted) return;
      setState(() {
        _methods = methods;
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

  Future<void> _openForm({ShippingMethod? method}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _ShippingFormDialog(method: method),
    );
    if (saved == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shipping methods')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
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
                  itemCount: _methods.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final method = _methods[index];
                    return ListTile(
                      title: Text(method.name),
                      subtitle: Text(
                        '${money(method.baseCost)} · ${method.estimatedDays} days'
                        '${method.isActive ? '' : ' · inactive'}',
                      ),
                      onTap: () => _openForm(method: method),
                    );
                  },
                ),
    );
  }
}

class _ShippingFormDialog extends StatefulWidget {
  final ShippingMethod? method;

  const _ShippingFormDialog({this.method});

  @override
  State<_ShippingFormDialog> createState() => _ShippingFormDialogState();
}

class _ShippingFormDialogState extends State<_ShippingFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _cost;
  late final TextEditingController _days;
  bool _active = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final method = widget.method;
    _name = TextEditingController(text: method?.name ?? '');
    _description = TextEditingController(text: method?.description ?? '');
    _cost = TextEditingController(text: method?.baseCost.toString() ?? '');
    _days = TextEditingController(text: method?.estimatedDays.toString() ?? '3');
    _active = method?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _cost.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cost = double.tryParse(_cost.text.trim());
    final days = int.tryParse(_days.text.trim());

    if (_name.text.trim().isEmpty || cost == null || days == null) {
      setState(() => _error = 'Fill every field with a valid value');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      if (widget.method == null) {
        await AdminService.createShippingMethod(
          name: _name.text.trim(),
          description: _description.text.trim(),
          baseCost: cost,
          estimatedDays: days,
          isActive: _active,
        );
      } else {
        await AdminService.updateShippingMethod(
          id: widget.method!.shippingMethodId,
          name: _name.text.trim(),
          description: _description.text.trim(),
          baseCost: cost,
          estimatedDays: days,
          isActive: _active,
        );
      }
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
      title: Text(widget.method == null ? 'New shipping method' : 'Edit shipping method'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: _cost,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Base cost'),
            ),
            TextField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Estimated days'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _active,
              onChanged: (value) => setState(() => _active = value),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: AppColors.error)),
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
