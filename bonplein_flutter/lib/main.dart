import 'package:bonplein_flutter/routing/router.dart';
import 'package:bonplein_flutter/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const BonPleinApp());
}

class BonPleinApp extends StatelessWidget {
  const BonPleinApp({super.key});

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
