import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/strategy')) return 1;
    if (location.startsWith('/inbox')) return 2;
    if (location.startsWith('/customers')) return 3;
    if (location.startsWith('/wallet')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _getSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) {
                switch (index) {
                  case 0: context.go('/home');
                  case 1: context.go('/strategy');
                  case 2: context.go('/inbox');
                  case 3: context.go('/customers');
                  case 4: context.go('/wallet');
                }
              },
              items: [
                BottomNavigationBarItem(
                  icon: Icon(selectedIndex == 0 ? Icons.home_rounded : Icons.home_outlined),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(selectedIndex == 1 ? Icons.auto_awesome : Icons.auto_awesome_outlined),
                  label: 'Strategy',
                ),
                BottomNavigationBarItem(
                  icon: Badge(
                    label: const Text('2'),
                    child: Icon(selectedIndex == 2 ? Icons.chat_rounded : Icons.chat_outlined),
                  ),
                  label: 'Inbox',
                ),
                BottomNavigationBarItem(
                  icon: Icon(selectedIndex == 3 ? Icons.people_rounded : Icons.people_outlined),
                  label: 'Customers',
                ),
                BottomNavigationBarItem(
                  icon: Icon(selectedIndex == 4 ? Icons.account_balance_wallet_rounded : Icons.account_balance_wallet_outlined),
                  label: 'Wallet',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
