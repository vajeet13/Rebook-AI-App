import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/error_dialog.dart';
import '../features/appointments/appointments_api.dart';
import '../features/auth/auth_controller.dart';
import '../features/clients/clients_api.dart';
import '../features/internal/internal_api.dart';
import 'dashboard_appointments_tab.dart';
import 'dashboard_clients_tab.dart';
import 'dashboard_navigation_drawer.dart';
import 'dashboard_profile_tab.dart';

class UserDashboardPage extends StatefulWidget {
  const UserDashboardPage({super.key, required this.auth});

  final AuthController auth;

  @override
  State<UserDashboardPage> createState() => _UserDashboardPageState();
}

class _UserDashboardPageState extends State<UserDashboardPage> {
  final GlobalKey<ScaffoldState> _drawerScaffoldKey = GlobalKey<ScaffoldState>();

  int _railIndex = 0;

  late final ClientsApi _clientsApi;
  late final AppointmentsApi _appointmentsApi;
  late final InternalApi _internalApi;

  @override
  void initState() {
    super.initState();
    final c = widget.auth.apiClient;
    _clientsApi = ClientsApi(c);
    _appointmentsApi = AppointmentsApi(c);
    _internalApi = InternalApi(c);
  }

  void _onError(String message) {
    if (!mounted) return;
    showAppErrorDialog(context, message);
  }

  void _selectTab(int index) {
    setState(() => _railIndex = index);
    /** Close modal drawer after choosing a section (web narrow). */
    _drawerScaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    const drawerWidth = 280.0;

    Widget body() {
      switch (_railIndex) {
        case 0:
          return DashboardAppointmentsTab(
            api: _appointmentsApi,
            clientsApi: _clientsApi,
            internal: _internalApi,
            onError: _onError,
          );
        case 1:
          return DashboardClientsTab(api: _clientsApi, onError: _onError);
        case 2:
          return DashboardProfileTab(auth: widget.auth, onError: _onError);
        default:
          return const SizedBox.shrink();
      }
    }

    const destinations = <NavigationRailDestination>[
      NavigationRailDestination(
        icon: Icon(Icons.event_outlined),
        selectedIcon: Icon(Icons.event),
        label: Text('Appointments'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.people_outline),
        selectedIcon: Icon(Icons.people),
        label: Text('Clients'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.person_outline),
        selectedIcon: Icon(Icons.person),
        label: Text('Profile'),
      ),
    ];

    const titles = [
      'Appointments',
      'Clients',
      'Profile',
    ];

    /** Web wide: branded sidebar drawer panel. */
    if (wide && kIsWeb) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: drawerWidth,
              child: DashboardNavigationDrawer(
                auth: widget.auth,
                selectedIndex: _railIndex.clamp(0, destinations.length - 1),
                onSelect: _selectTab,
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: body()),
          ],
        ),
      );
    }

    if (wide) {
      final extended = MediaQuery.sizeOf(context).width >= 1100;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extended,
              selectedIndex: _railIndex.clamp(0, destinations.length - 1),
              onDestinationSelected: (i) => setState(() => _railIndex = i),
              labelType:
                  extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              destinations: destinations,
              leading: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: Text(
                  'Rebook AI',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: body()),
          ],
        ),
      );
    }

    /** Web narrow: slide-over drawer and app bar menu. */
    if (kIsWeb) {
      final idx = _railIndex.clamp(0, titles.length - 1);
      return Scaffold(
        key: _drawerScaffoldKey,
        appBar: AppBar(
          title: Text(titles[idx]),
          leading: IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => _drawerScaffoldKey.currentState?.openDrawer(),
          ),
        ),
        drawer: Drawer(
          width: drawerWidth,
          child: DashboardNavigationDrawer(
            auth: widget.auth,
            selectedIndex: idx,
            onSelect: _selectTab,
          ),
        ),
        body: body(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_railIndex.clamp(0, titles.length - 1)]),
      ),
      body: body(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _railIndex.clamp(0, 2),
        onDestinationSelected: (i) => setState(() => _railIndex = i),
        destinations: [
          for (var i = 0; i < destinations.length; i++)
            NavigationDestination(
              icon: destinations[i].icon,
              selectedIcon: destinations[i].selectedIcon,
              label: titles[i],
            ),
        ],
      ),
    );
  }
}
