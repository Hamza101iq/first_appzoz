import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/admin_user.dart';
import '../../services/admin_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  bool _loading = true;
  String? _error;
  List<AdminUser> _users = const [];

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
      final users = await AdminService.fetchUsers();
      if (!mounted) return;
      setState(() {
        _users = users;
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

  Future<void> _toggleActive(AdminUser user) async {
    try {
      if (user.isActive) {
        await AdminService.suspendUser(user.id);
      } else {
        await AdminService.unsuspendUser(user.id);
      }
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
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
                  itemCount: _users.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return ListTile(
                      title: Text(user.fullName.isEmpty ? user.email : user.fullName),
                      subtitle: Text(
                        '${user.email} · ${user.roles.isEmpty ? 'Customer' : user.roles.join(', ')}'
                        '${user.isActive ? '' : ' · suspended'}',
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          user.isActive ? Icons.block : Icons.check_circle_outline,
                          color: user.isActive ? AppColors.error : AppColors.success,
                        ),
                        onPressed: () => _toggleActive(user),
                      ),
                    );
                  },
                ),
    );
  }
}
