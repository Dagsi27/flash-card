import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/add_txt_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/study_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/common/goal_celebration_overlay.dart';

void main() {
  runApp(const ProviderScope(child: FlashcardsApp()));
}

class FlashcardsApp extends StatelessWidget {
  const FlashcardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fiszki',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainShell(),
    );
  }
}

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _selectedIndex = 0;

  static const _screens = [
    StudyScreen(),
    AddTxtScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(appControllerProvider);

    ref.listen<AppController>(appControllerProvider, (_, next) {
      final msg = next.pendingInAppReminder;
      if (msg != null && mounted) {
        next.clearPendingInAppReminder();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 6),
              content: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: AppColors.onPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      msg,
                      style: const TextStyle(color: AppColors.onPrimary),
                    ),
                  ),
                ],
              ),
            ),
          );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: ctrl.isLoading
            ? const Center(child: CircularProgressIndicator())
            : GoalCelebrationOverlay(
                triggerToken: ctrl.goalCelebrationToken,
                streakCount: ctrl.studyStatus.streakCount,
                dailyGoal: ctrl.studyStatus.dailyGoal,
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _screens,
                ),
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primaryContainer,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.style_outlined),
              selectedIcon: Icon(Icons.style, color: AppColors.primary),
              label: 'Fiszki',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle, color: AppColors.primary),
              label: 'Dodaj / TXT',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: AppColors.primary),
              label: 'Ustawienia',
            ),
          ],
        ),
      ),
    );
  }
}
