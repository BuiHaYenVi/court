import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../booking/providers/booking_payment_provider.dart';
import '../../booking/providers/booking_provider.dart';
import '../../booking/screens/court_detail_screen.dart';
import '../../my_bookings/providers/my_bookings_provider.dart';
import '../../owner_bookings/providers/owner_bookings_provider.dart';
import '../../owner_bookings/providers/owner_qr_provider.dart';
import '../../owner_bookings/providers/owner_stats_provider.dart';
import '../../owner_schedule/providers/owner_schedule_provider.dart';
import '../../player_home/models/court_model.dart';
import '../../player_home/providers/player_home_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/favorite_courts_preview_card.dart';
import '../widgets/notification_settings_card.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/role_switcher_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _handleSwitchRole(BuildContext context, UserRole targetRole) {
    final AuthProvider authProvider = context.read<AuthProvider>();
    final PlayerHomeProvider playerHomeProvider =
        context.read<PlayerHomeProvider>();
    final BookingProvider bookingProvider = context.read<BookingProvider>();
    final BookingPaymentProvider bookingPaymentProvider =
        context.read<BookingPaymentProvider>();
    final MyBookingsProvider myBookingsProvider =
        context.read<MyBookingsProvider>();
    final OwnerScheduleProvider ownerScheduleProvider =
        context.read<OwnerScheduleProvider>();
    final OwnerBookingsProvider ownerBookingsProvider =
        context.read<OwnerBookingsProvider>();
    final OwnerQrProvider ownerQrProvider = context.read<OwnerQrProvider>();
    final OwnerStatsProvider ownerStatsProvider =
        context.read<OwnerStatsProvider>();

    authProvider.switchRole(
      targetRole,
      onClearRoleState: () {
        playerHomeProvider.resetState();
        bookingProvider.resetState();
        bookingPaymentProvider.resetState();
        myBookingsProvider.resetState();
        ownerScheduleProvider.resetState();
        ownerBookingsProvider.resetState();
        ownerQrProvider.resetState();
        ownerStatsProvider.resetState();
      },
    );
  }

  void _openCourtDetail(BuildContext context, CourtModel court) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourtDetailScreen(courtId: court.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider authProvider = context.watch<AuthProvider>();
    final UserRole currentRole = authProvider.currentRole;
    final UserRole nextRole =
        currentRole == UserRole.player ? UserRole.owner : UserRole.player;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ProfileHeaderCard(
                userProfile: authProvider.userProfile,
                currentRole: currentRole,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RoleSwitcherCard(
                      currentRole: currentRole,
                      onSwitchTap: () => _handleSwitchRole(context, nextRole),
                    ),
                    if (authProvider.isPlayer) ...<Widget>[
                      const SizedBox(height: 16),
                      _PlayerFavoritesPreviewSection(
                        onCourtTap: (CourtModel court) =>
                            _openCourtDetail(context, court),
                      ),
                    ],
                    const SizedBox(height: 16),
                    NotificationSettingsCard(
                      remindBeforeOneHour: authProvider.remindBeforeOneHour,
                      goldenHourOffers: authProvider.goldenHourOffers,
                      onRemindChanged: authProvider.setRemindBeforeOneHour,
                      onGoldenHourChanged: authProvider.setGoldenHourOffers,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerFavoritesPreviewSection extends StatelessWidget {
  const _PlayerFavoritesPreviewSection({required this.onCourtTap});

  final ValueChanged<CourtModel> onCourtTap;

  @override
  Widget build(BuildContext context) {
    final List<CourtModel> favoriteCourts =
        context.select<PlayerHomeProvider, List<CourtModel>>(
      (PlayerHomeProvider provider) => provider.favoriteCourts,
    );

    return FavoriteCourtsPreviewCard(
      favoriteCourts: favoriteCourts,
      onCourtTap: onCourtTap,
    );
  }
}
