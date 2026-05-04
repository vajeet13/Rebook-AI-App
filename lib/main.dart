import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_scope.dart';
import 'core/app_theme.dart';
import 'core/storage_service.dart';
import 'features/auth/auth_controller.dart';
import 'routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  final auth = AuthController(storage);
  await auth.restoreSession();

  final router = createAppRouter(auth);

  runApp(RebookAiApp(auth: auth, router: router));
}

class RebookAiApp extends StatelessWidget {
  const RebookAiApp({
    super.key,
    required this.auth,
    required this.router,
  });

  final AuthController auth;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return AppRoot(
      auth: auth,
      child: MaterialApp.router(
        title: 'Rebook AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: router,
      ),
    );
  }
}
