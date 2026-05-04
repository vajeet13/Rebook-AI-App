import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/api_exception.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/auth_user.dart';

class DashboardProfileTab extends StatelessWidget {
  const DashboardProfileTab({
    super.key,
    required this.auth,
    required this.onError,
  });

  final AuthController auth;
  final void Function(String message) onError;

  Future<void> _editName(BuildContext context) async {
    final u = auth.user!;
    final fn = TextEditingController(text: u.firstName ?? '');
    final ln = TextEditingController(text: u.lastName ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: fn,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            TextField(
              controller: ln,
              decoration: const InputDecoration(labelText: 'Last name'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              try {
                AuthUser au;
                try {
                  au = await auth.usersApi.updateProfile(
                    firstName: fn.text.trim().isEmpty ? null : fn.text.trim(),
                    lastName: ln.text.trim().isEmpty ? null : ln.text.trim(),
                  );
                } catch (_) {
                  au = await auth.usersApi.fetchMe();
                }
                await auth.applyProfile(au);
                if (ctx.mounted) Navigator.pop(ctx);
              } on ApiException catch (e) {
                onError(e.message);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _password(BuildContext context) async {
    final cur = TextEditingController();
    final nw = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cur,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Current password'),
            ),
            TextField(
              controller: nw,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              try {
                await auth.usersApi.changePassword(
                  currentPassword: cur.text,
                  newPassword: nw.text,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password updated')),
                );
              } on ApiException catch (e) {
                onError(e.message);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _health(BuildContext context) async {
    try {
      final h = await auth.apiClient.get('health');
      if (!context.mounted) return;
      final msg = h is Map ? jsonEncode(h) : h.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Health: $msg')),
      );
    } on ApiException catch (e) {
      onError(e.message);
    } catch (e) {
      onError('$e');
    }
  }

  Future<void> _signOut(BuildContext context) async {
    await auth.logout();
    if (!context.mounted) return;
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Profile', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            final usr = auth.user!;
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 3,
                    color: theme.colorScheme.primary,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usr.displayName,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          usr.email,
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          'Role: ${usr.role}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const Divider(height: 24),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _editName(context),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit name'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _password(context),
                              icon: const Icon(Icons.password),
                              label: const Text('Change password'),
                            ),
                            TextButton.icon(
                              onPressed: () => _signOut(context),
                              icon: Icon(
                                Icons.logout,
                                color: theme.colorScheme.error,
                              ),
                              label: Text(
                                'Sign out',
                                style: TextStyle(color: theme.colorScheme.error),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
