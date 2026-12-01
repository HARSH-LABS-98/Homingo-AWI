import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router.dart';
import 'core/theme.dart';

void main() {
  runApp(const ProviderScope(child: AwiApp()));
}

class AwiApp extends StatelessWidget {
  const AwiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AWI — Agentic Workforce Intelligence',
      debugShowCheckedModeBanner: false,
      theme: AwiTheme.build(),
      routerConfig: router,
    );
  }
}
