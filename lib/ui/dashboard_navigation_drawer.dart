import 'package:flutter/material.dart';

import '../features/auth/auth_controller.dart';

/// Web-style sidebar used as a permanent panel or inside [Drawer].
class DashboardNavigationDrawer extends StatelessWidget {
  const DashboardNavigationDrawer({
    super.key,
    required this.auth,
    required this.selectedIndex,
    required this.onSelect,
  });

  final AuthController auth;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget navTile({
      required int index,
      required IconData icon,
      required IconData selectedIcon,
      required String label,
    }) {
      final selected = selectedIndex == index;
      final iconColor =
          selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Material(
          color:
              selected ? scheme.primaryContainer : Colors.transparent,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(selected ? selectedIcon : icon, color: iconColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            color: scheme.primary,
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rebook AI',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dashboard',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimary.withOpacity(0.88),
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              physics: const ClampingScrollPhysics(),
              children: [
                navTile(
                  index: 0,
                  icon: Icons.event_outlined,
                  selectedIcon: Icons.event,
                  label: 'Appointments',
                ),
                navTile(
                  index: 1,
                  icon: Icons.people_outline,
                  selectedIcon: Icons.people,
                  label: 'Clients',
                ),
                navTile(
                  index: 2,
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  label: 'Profile',
                ),
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          AnimatedBuilder(
            animation: auth,
            builder: (context, _) {
              final u = auth.user;
              final name = u?.displayName ?? 'Signed in';
              final email = u?.email ?? '';
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: Text(
                        _initial(name),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (email.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  static String _initial(String displayName) {
    final t = displayName.trim();
    if (t.isEmpty) return '?';
    return t.substring(0, 1).toUpperCase();
  }
}
