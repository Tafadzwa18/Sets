import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'providers/active_workout_provider.dart';
import 'providers/profile_provider.dart';
import 'screens/active_workout_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/library_screen.dart';
import 'screens/nutrition_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/progress_screen.dart';

class SetsApp extends StatelessWidget {
  const SetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SETS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      home: Consumer<ProfileProvider>(
        builder: (_, p, _) =>
            p.isOnboarded ? const HomeShell() : const OnboardingScreen(),
      ),
    );
  }
}

/// Tab index helper so screens can jump to another tab.
class HomeShellScope extends InheritedWidget {
  const HomeShellScope({super.key, required this.goTo, required super.child});
  final void Function(int index) goTo;

  static HomeShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HomeShellScope>();

  @override
  bool updateShouldNotify(HomeShellScope oldWidget) => false;
}

class HomeTab {
  static const home = 0;
  static const plan = 1;
  static const library = 2;
  static const progress = 3;
  static const nutrition = 4;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    DashboardScreen(),
    PlanScreen(),
    LibraryScreen(),
    ProgressScreen(),
    NutritionScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return HomeShellScope(
      goTo: (i) => setState(() => _index = i),
      child: Scaffold(
        body: IndexedStack(index: _index, children: _pages),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _ActiveWorkoutBanner(),
            NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Plan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fitness_center_outlined),
                  selectedIcon: Icon(Icons.fitness_center),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights),
                  label: 'Progress',
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_outlined),
                  selectedIcon: Icon(Icons.restaurant),
                  label: 'Nutrition',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveWorkoutBanner extends StatelessWidget {
  const _ActiveWorkoutBanner();

  @override
  Widget build(BuildContext context) {
    final active = context.watch<ActiveWorkoutProvider>();
    if (!active.hasActive) return const SizedBox.shrink();
    return Material(
      color: AppColors.accent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(ActiveWorkoutScreen.route()),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.play_circle_fill, color: Colors.black),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${active.template!.name} in progress · '
                    '${active.completedCount}/${active.totalCount} sets',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Text(
                  'RESUME',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
