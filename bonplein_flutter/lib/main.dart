import 'package:bonplein_flutter/config/dependencies.dart';
import 'package:bonplein_flutter/routing/router.dart';
import 'package:bonplein_flutter/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(BonPleinApp(router: buildRouter(AppDependencies())));
}

class BonPleinApp extends StatelessWidget {
  const BonPleinApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BonPlein',
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
    );
  }
}
