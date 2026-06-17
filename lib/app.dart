import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/app_state.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/shell.dart';

class NovaFitApp extends StatelessWidget {
  const NovaFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NOVA FIT',
      theme: AppTheme.dark,
      home: Consumer<AppState>(
        builder: (context, state, _) {
          if (!state.isReady) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return state.canOpenApp ? const AppShell() : const OnboardingScreen();
        },
      ),
    );
  }
}
