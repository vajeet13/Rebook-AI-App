// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rebook_ai_app/core/storage_service.dart';
import 'package:rebook_ai_app/features/auth/auth_controller.dart';
import 'package:rebook_ai_app/main.dart';
import 'package:rebook_ai_app/routing/app_router.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Landing shows titles and CTAs', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final auth = AuthController(storage);
    await auth.restoreSession();
    final router = createAppRouter(auth);

    await tester.pumpWidget(RebookAiApp(auth: auth, router: router));
    await tester.pumpAndSettle();

    expect(find.text('Rebook AI'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });
}
