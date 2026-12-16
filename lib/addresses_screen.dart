import 'package:flutter/material.dart';

import 'user_service.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
  List<Address> _addresses = [];
  bool _loading = true;
  String? _error;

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

    final result = await UserService.getAddresses();

    if (!mounted) return;

    setState(() {
      _loading = false;
      _error = result.error;
      _addresses = result.addresses;
    });
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openForm([Address? address]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AddressDialog(address: address),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(Address address) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete address?'),
        content: Text(address.label),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final error = await UserService.deleteAddress(address.id);
    if (!mounted) return;

    if (error != null) {
      _message(error);
      return;
    }
    _load();
  }

  Future<void> _makeDefault(Address address) async {
    final error = await UserService.setDefaultAddress(address.id);
    if (!mounted) return;

    if (error != null) {
      _message(error);
      return;
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My addresses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_addresses.isEmpty) {
      return const Center(child: Text('No addresses yet. Tap + to add one.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _addresses.length,
      itemBuilder: (context, index) {
        final a = _addresses[index];
        return Card(
          child: ListTile(
            leading: Icon(a.isDefault ? Icons.home : Icons.location_on),
            title: Text(a.isDefault ? '${a.label} (Default)' : a.label),
            subtitle: Text(a.fullText),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') _openForm(a);
                if (value == 'default') _makeDefault(a);
                if (value == 'delete') _delete(a);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                if (!a.isDefault)
                  const PopupMenuItem(
                    value: 'default',
                    child: Text('Set as default'),
                  ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AddressDialog extends StatefulWidget {
  final Address? address;

  const AddressDialog({super.key, this.address});

  @override
  State<AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<AddressDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _label;
  late final TextEditingController _street;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _postal;
  late final TextEditingController _country;

  bool _isDefault = false;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _label = TextEditingController(text: a?.label ?? '');
    _street = TextEditingController(text: a?.street ?? '');
    _city = TextEditingController(text: a?.city ?? '');
    _state = TextEditingController(text: a?.state ?? '');
    _postal = TextEditingController(text: a?.postalCode ?? '');
    _country = TextEditingController(text: a?.country ?? '');
  }

  @override
  void dispose() {
    _label.dispose();
    _street.dispose();
    _city.dispose();
    _state.dispose();
    _postal.dispose();
    _country.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    final body = {
      'label': _label.text.trim(),
      'street': _street.text.trim(),
      'city': _city.text.trim(),
      'state': _state.text.trim(),
      'postalCode': _postal.text.trim(),
      'country': _country.text.trim(),
    };

    final String? error;
    if (_isEdit) {
      error = await UserService.updateAddress(widget.address!.id, body);
    } else {
      error = await UserService.addAddress({...body, 'isDefault': _isDefault});
    }

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }

    Navigator.pop(context, true);
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit address' : 'Add address'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_label, 'Label (Home, Work...)'),
              _field(_street, 'Street'),
              _field(_city, 'City'),
              _field(_state, 'State'),
              _field(_postal, 'Postal code'),
              _field(_country, 'Country'),
              if (!_isEdit)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set as default'),
                  value: _isDefault,
                  onChanged: (v) {
                    setState(() {
                      _isDefault = v ?? false;
                    });
                  },
                ),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
