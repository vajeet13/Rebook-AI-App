import 'package:flutter/material.dart';

import '../core/api_exception.dart';
import '../features/clients/clients_api.dart';

class DashboardClientsTab extends StatefulWidget {
  const DashboardClientsTab({
    super.key,
    required this.api,
    required this.onError,
  });

  final ClientsApi api;
  final void Function(String message) onError;

  @override
  State<DashboardClientsTab> createState() => _DashboardClientsTabState();
}

class _DashboardClientsTabState extends State<DashboardClientsTab> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  String _idOf(Map<String, dynamic> map) => map['id']?.toString() ?? map['_id']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload({bool showGlobalSpinner = true}) async {
    if (showGlobalSpinner) {
      setState(() => _loading = true);
    }
    try {
      final list = await widget.api.list();
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onError(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      widget.onError('$e');
    }
  }

  Future<void> _add() async {
    final first = TextEditingController();
    final last = TextEditingController();
    final phone = TextEditingController();
    final email = TextEditingController();
    final notes = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New client'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: first,
                decoration: const InputDecoration(labelText: 'First name'),
              ),
              TextField(
                controller: last,
                decoration: const InputDecoration(labelText: 'Last name'),
              ),
              TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Phone(with country code)'),
              ),
              TextField(
                controller: email,
                decoration: const InputDecoration(labelText: 'Email (optional)'),
              ),
              TextField(
                controller: notes,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () async {
              try {
                final created = await widget.api.create(
                  firstName: first.text.trim(),
                  lastName: last.text.trim(),
                  phone: phone.text.trim(),
                  email: email.text.trim().isEmpty ? null : email.text.trim(),
                  notes: notes.text.trim().isEmpty ? null : notes.text.trim(),
                );
                if (!mounted) return;
                if (ctx.mounted) Navigator.pop(ctx);
                final id = _idOf(created);
                if (id.isNotEmpty) {
                  setState(() {
                    _items = [
                      created,
                      ..._items.where((c) => _idOf(c) != id),
                    ];
                  });
                }
                await _reload(showGlobalSpinner: false);
              } on ApiException catch (e) {
                widget.onError(e.message);
              } catch (e) {
                widget.onError('$e');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    first.dispose();
    last.dispose();
    phone.dispose();
    email.dispose();
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  Text('Clients', style: theme.textTheme.titleLarge),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _reload,
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.person_add),
                        label: const Text('Add client'),
                        onPressed: _loading ? null : _add,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_items.isEmpty)
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 40,
                      ),
                      child: Text(
                        'No clients',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final c = _items[i];
                  final theme = Theme.of(context);
                  final firstName = '${c['firstName'] ?? ''}'.trim();
                  final initial = firstName.isNotEmpty ? firstName[0].toUpperCase() : '?';
                  final notesText = '${c['notes'] ?? ''}'.trim();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Text(
                            initial,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        title: Text('${c['firstName']} ${c['lastName']}'.trim()),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.phone_outlined,
                                    size: 20,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${c['phone'] ?? ''}'.trim(),
                                      softWrap: true,
                                    ),
                                  ),
                                ],
                              ),
                              if (notesText.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.notes_outlined,
                                      size: 20,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        notesText,
                                        softWrap: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
