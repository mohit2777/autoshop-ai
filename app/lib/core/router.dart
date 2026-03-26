import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../screens/welcome_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/contacts_screen.dart';
import '../screens/provisioning_screen.dart';
import '../screens/home_screen.dart';
import '../screens/strategy_screen.dart';
import '../screens/campaign_preview_screen.dart';
import '../screens/inbox_screen.dart';
import '../screens/thread_screen.dart';
import '../screens/wallet_screen.dart';
import '../screens/customers_screen.dart';
import '../screens/qr_screen.dart';
import '../widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/welcome',
    routes: [
      // ── Onboarding Flow (no bottom nav) ──
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/contacts',
        builder: (context, state) => const ContactsScreen(),
      ),
      GoRoute(
        path: '/provisioning',
        builder: (context, state) => const ProvisioningScreen(),
      ),

      // ── Main App (with bottom nav shell) ──
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/strategy',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const StrategyScreen(),
            ),
          ),
          GoRoute(
            path: '/inbox',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const InboxScreen(),
            ),
          ),
          GoRoute(
            path: '/customers',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const CustomersScreen(),
            ),
          ),
          GoRoute(
            path: '/wallet',
            pageBuilder: (context, state) => NoTransitionPage(
              child: const WalletScreen(),
            ),
          ),
        ],
      ),

      // ── Detail screens (no bottom nav) ──
      GoRoute(
        path: '/thread/:threadId',
        builder: (context, state) => ThreadScreen(
          threadId: state.pathParameters['threadId']!,
        ),
      ),
      GoRoute(
        path: '/campaign-preview/:campaignId',
        builder: (context, state) => CampaignPreviewScreen(
          campaignId: state.pathParameters['campaignId']!,
        ),
      ),
      GoRoute(
        path: '/qr',
        builder: (context, state) => const QrScreen(),
      ),
    ],
  );
});
