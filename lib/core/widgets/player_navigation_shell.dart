import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/profile_screen.dart';
import '../../features/my_bookings/screens/my_bookings_screen.dart';
import '../../features/player_home/screens/player_favorites_screen.dart';
import '../../features/player_home/screens/player_home_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class PlayerNavigationShell extends StatefulWidget {
  const PlayerNavigationShell({super.key});

  @override
  State<PlayerNavigationShell> createState() => _PlayerNavigationShellState();
}

class _PlayerNavigationShellState extends State<PlayerNavigationShell> {
  int _currentIndex = 0;
  final Set<int> _activatedTabs = <int>{0};

  Future<void> _onTabSelected(int index) async {
    if (_currentIndex == index) {
      return;
    }

    final bool requiresAuth = index == 1 || index == 2;
    if (requiresAuth) {
      final AuthProvider authProvider = context.read<AuthProvider>();
      if (authProvider.isGuest) {
        final bool loggedIn = await LoginScreen.show(context);
        if (!mounted || !loggedIn) {
          return;
        }
        if (context.read<AuthProvider>().isOwner) {
          return;
        }
      }
    }

    setState(() {
      _activatedTabs.add(index);
      _currentIndex = index;
    });
  }

  Widget _buildTab(int index) {
    if (!_activatedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    return switch (index) {
      0 => const PlayerHomeScreen(),
      1 => const MyBookingsScreen(),
      2 => const PlayerFavoritesScreen(),
      _ => const ProfileScreen(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          _buildTab(0),
          _buildTab(1),
          _buildTab(2),
          _buildTab(3),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabSelected,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          elevation: 0,
          selectedItemColor: AppColors.navActive,
          unselectedItemColor: AppColors.navInactive,
          selectedLabelStyle: AppTextStyles.navLabelActive,
          unselectedLabelStyle: AppTextStyles.navLabelInactive,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Lịch của tôi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_rounded),
              activeIcon: Icon(Icons.favorite_rounded),
              label: 'Yêu thích',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Hồ sơ',
            ),
          ],
        ),
      ),
    );
  }
}
