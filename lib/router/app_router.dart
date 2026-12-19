import 'package:flutter/material.dart';
import 'package:calor_ai/screens/add_meal.dart';
import 'package:calor_ai/screens/signup.dart';
import 'package:calor_ai/screens/welcome_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:calor_ai/screens/home_screen.dart';
import 'package:calor_ai/screens/login.dart';
import 'package:calor_ai/screens/nutrition_profile.dart';
import 'package:calor_ai/screens/nutrition_plan_screen.dart';
import 'package:calor_ai/screens/coach_screen.dart';
import 'package:calor_ai/screens/food_search_screen.dart';
import 'package:calor_ai/theme/app_theme.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: "/welcome",
  routes: [
    GoRoute(
      path: "/",
      builder: (context, state) {
        return const WelcomeScreen();
      },
    ),
    GoRoute(
      path: "/welcome",
      builder: (context, state) {
        return const WelcomeScreen();
      },
    ),
    GoRoute(
      path: "/signup",
      builder: (context, state) {
        return const Signup();
      },
    ),
    GoRoute(
      path: "/login",
      builder: (context, state) {
        return const Login();
      },
    ),
    GoRoute(
      path: "/nutrition-profile",
      builder: (context, state) {
        return const NutritionProfileScreen();
      },
    ),
    GoRoute(path: "/add-meal", redirect: (context, state) => '/snap'),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        final bool isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            height: 55,
            backgroundColor: isDark
                ? const Color(0xFF203127)
                : Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(index);
            },
            destinations: [
              NavigationDestination(
                icon: Icon(
                  Icons.home_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                selectedIcon: Icon(
                  Icons.home,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.camera_alt_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                selectedIcon: Icon(
                  Icons.camera_alt,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                label: 'Snap',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.restaurant_menu_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                selectedIcon: Icon(
                  Icons.restaurant_menu,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                label: 'Plan',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.search_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                selectedIcon: Icon(
                  Icons.search_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.smart_toy_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                selectedIcon: Icon(
                  Icons.smart_toy_outlined,
                  color: isDark
                      ? AppTheme.secondaryGreen
                      : AppTheme.primaryGreen,
                ),
                label: 'Coach',
              ),
            ],
          ),
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/snap',
              builder: (context, state) => const AddMeal(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: "/nutrition-plan",
              builder: (context, state) => const NutritionPlanScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/food-search',
              builder: (context, state) => const FoodSearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: "/coach",
              builder: (context, state) => const CoachScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
