import 'package:material_ui/material_ui.dart';

import '../../features/owner_bookings/screens/owner_bookings_screen.dart';
import '../../features/owner_bookings/screens/owner_qr_scanner_screen.dart';
import '../../features/owner_bookings/screens/owner_stats_screen.dart';
import '../../features/owner_schedule/screens/owner_schedule_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class OwnerNavigationShell extends StatefulWidget {
  const OwnerNavigationShell({super.key});

  @override
  State<OwnerNavigationShell> createState() => _OwnerNavigationShellState();
}

class _OwnerNavigationShellState extends State<OwnerNavigationShell> {
  int _currentIndex = 0;
  final Set<int> _activatedTabs = <int>{0};

  Widget _buildTab(int index) {
    if (!_activatedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    return switch (index) {
      0 => const OwnerScheduleScreen(),
      1 => const OwnerBookingsScreen(),
      2 => const OwnerQrScannerScreen(),
      _ => const OwnerStatsScreen(),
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
          onTap: (int index) {
            if (_currentIndex == index) {
              return;
            }
            setState(() {
              _activatedTabs.add(index);
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surface,
          elevation: 0,
          selectedItemColor: AppColors.navActive,
          unselectedItemColor: AppColors.navInactive,
          selectedLabelStyle: AppTextStyles.navLabelActive,
          unselectedLabelStyle: AppTextStyles.navLabelInactive,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Lịch sân',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment_rounded),
              label: 'Đơn đặt',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.qr_code_scanner_outlined),
              activeIcon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Quét QR',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart_rounded),
              label: 'Thống kê',
            ),
          ],
        ),
      ),
    );
  }
}
