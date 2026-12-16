import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'referral_service.dart';

class ReferralsScreen extends StatefulWidget {
  const ReferralsScreen({super.key});

  @override
  State<ReferralsScreen> createState() => _ReferralsScreenState();
}

class _ReferralsScreenState extends State<ReferralsScreen> {
  final _applyController = TextEditingController();
  final _inviteController = TextEditingController();

  bool _loading = true;
  bool _applying = false;
  bool _inviting = false;
  String? _loadError;
  String? _code;
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _applyController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });

    final codeResult = await ReferralService.getMyCode();
    final historyResult = await ReferralService.getHistory();

    if (!mounted) return;

    setState(() {
      _loading = false;
      _code = codeResult.data;
      _history = historyResult.data ?? [];
      _loadError = codeResult.error ?? historyResult.error;
    });
  }

  Future<void> _apply() async {
    final code = _applyController.text.trim();
    if (code.isEmpty) {
      _message('Enter a code first');
      return;
    }

    setState(() {
      _applying = true;
    });

    final result = await ReferralService.apply(code);

    if (!mounted) return;

    setState(() {
      _applying = false;
    });

    _message(result.error ?? result.data ?? 'Done');
    if (result.error == null) {
      _applyController.clear();
      _load();
    }
  }

  Future<void> _invite() async {
    final email = _inviteController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _message('Enter a valid email');
      return;
    }

    setState(() {
      _inviting = true;
    });

    final error = await ReferralService.invite(email);

    if (!mounted) return;

    setState(() {
      _inviting = false;
    });

    _message(error ?? 'Invitation sent');
    if (error == null) _inviteController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Referrals')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_loadError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _loadError!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                Card(
                  child: ListTile(
                    title: const Text('My referral code'),
                    subtitle: Text(
                      _code ?? '-',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: _code == null
                          ? null
                          : () {
                              Clipboard.setData(ClipboardData(text: _code!));
                              _message('Code copied');
                            },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Have a code?',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _applyController,
                  decoration: const InputDecoration(
                    labelText: 'Referral code',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _applying ? null : _apply,
                    child: _applying
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Apply code'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Invite a friend',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _inviteController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "Friend's email",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _inviting ? null : _invite,
                    child: _inviting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Send invitation'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'History',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (_history.isEmpty)
                  const Text('No referrals yet.')
                else
                  ..._history.map(
                    (item) => Card(
                      child: ListTile(
                        title: Text(
                          item.entries
                              .map((e) => '${e.key}: ${e.value}')
                              .join('\n'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
