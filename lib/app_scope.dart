import 'package:flutter/material.dart';

import 'features/auth/auth_controller.dart';

/// Provides [AuthController] below [MaterialApp] for route builders.
class AppRoot extends InheritedWidget {
  const AppRoot({
    super.key,
    required this.auth,
    required super.child,
  });

  final AuthController auth;

  static AuthController authOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppRoot>();
    assert(scope != null, 'AppRoot not found in context');
    return scope!.auth;
  }

  @override
  bool updateShouldNotify(covariant AppRoot oldWidget) => oldWidget.auth != auth;
}
