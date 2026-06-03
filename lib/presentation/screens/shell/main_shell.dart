import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    if (loc.startsWith('/home')) return 0;
    if (loc.startsWith('/transactions')) return 1;
    if (loc.startsWith('/investments')) return 2;
    if (loc.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 20,
                offset: const Offset(0, 8))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BottomNavigationBar(
            currentIndex: _currentIndex(context),
            onTap: (i) {
              switch (i) {
                case 0:
                  context.go('/home');
                case 1:
                  context.go('/transactions');
                case 2:
                  context.go('/investments');
                case 3:
                  context.go('/profile');
              }
            },
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Iconsax.home_2),
                  activeIcon: Icon(Iconsax.home),
                  label: 'Início'),
              BottomNavigationBarItem(
                  icon: Icon(Iconsax.receipt),
                  activeIcon: Icon(Iconsax.receipt_add),
                  label: 'Transações'),
              BottomNavigationBarItem(
                  icon: Icon(Iconsax.chart),
                  activeIcon: Icon(Iconsax.chart_2),
                  label: 'Investimentos'),
              BottomNavigationBarItem(
                  icon: Icon(Iconsax.profile_circle), label: 'Perfil'),
            ],
          ),
        ),
      ),
    );
  }
}
