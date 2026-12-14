import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../admin/presentation/providers/admin_provider.dart';
import '../../../admin/presentation/screens/admin_screen.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../workouts/domain/entities/workout_record.dart';
import '../../../workouts/presentation/providers/history_controller.dart';
import '../../../settings/presentation/providers/weekly_goal_provider.dart';
import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../../membership/presentation/providers/membership_provider.dart';
import '../../../membership/presentation/screens/membership_screen.dart';
import '../../../membership/presentation/screens/qr_scanner_screen.dart';
import '../../../trainers/presentation/screens/trainers_screen.dart';
import '../../../classes/presentation/screens/classes_screen.dart';
import '../../../nutrition/presentation/screens/nutrition_screen.dart';
import '../../../community/presentation/screens/community_screen.dart';
import '../../../settings/presentation/screens/notifications_screen.dart';
import '../../../settings/presentation/screens/units_screen.dart';
import 'edit_profile_screen.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

int _streak(List<WorkoutRecord> records) {
  final days = records
      .map((r) => DateTime(r.date.year, r.date.month, r.date.day))
      .toSet();
  final now = DateTime.now();
  var d = DateTime(now.year, now.month, now.day);
  if (!days.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
  var n = 0;
  while (days.contains(d)) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _savedName;

  @override
  void initState() {
    super.initState();
    _loadSavedName();
  }

  Future<void> _loadSavedName() async {
    final p = await SharedPreferences.getInstance();
    final n = p.getString('profile_name')?.trim();
    if (!mounted) return;
    setState(() => _savedName = (n == null || n.isEmpty) ? null : n);
  }

  Future<void> _openEditProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    ref.invalidate(weeklyGoalProvider);
    _loadSavedName();
  }

  void _open(Widget screen) => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => screen),
      );

  Future<void> _clearUserData() async {
    final p = await SharedPreferences.getInstance();
    for (final key in p.getKeys().toList()) {
      final k = key.toLowerCase();
      if (k.contains('onboard') || k.contains('unit')) continue;
      await p.remove(key);
    }
    ref.invalidate(historyProvider);
    ref.invalidate(weeklyGoalProvider);
    ref.invalidate(membershipProvider);
    ref.invalidate(adminStatsProvider);
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151515),
        title: const Text('Log out?', style: TextStyle(color: Colors.white)),
        content: const Text('You can log back in anytime.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).logout();
      await _clearUserData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authName =
        (ref.watch(authControllerProvider).user?.name ?? '').trim();
    final name = _savedName ?? (authName.isEmpty ? 'Athlete' : authName);
    final records =
        ref.watch(historyProvider).value ?? const <WorkoutRecord>[];
    final unit = ref.watch(weightUnitProvider);
    final isAdmin = ref.watch(adminStatsProvider).value != null;
    final vol = unit.fromKg(records.fold(0.0, (s, r) => s + r.volumeKg));
    final volText = vol >= 1000
        ? '${(vol / 1000).toStringAsFixed(1)}k'
        : vol.round().toString();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1C1C1F),
              border: Border.all(color: _orange, width: 2),
            ),
            child: Text(
              name[0].toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            _Stat('${records.length}', 'Workouts'),
            const SizedBox(width: 10),
            _Stat(volText, '${unit == WeightUnit.kg ? 'Kg' : 'Lb'} lifted'),
            const SizedBox(width: 10),
            _Stat('${_streak(records)}', 'Day streak'),
          ],
        ),
        const SizedBox(height: 26),
        const _SectionLabel('ACCOUNT'),
        _MenuRow(
            Icons.person_outline_rounded, 'Edit profile', _openEditProfile),
        _MenuRow(Icons.card_membership_rounded, 'Membership',
            () => _open(const MembershipScreen())),
        if (isAdmin)
          _MenuRow(Icons.admin_panel_settings_rounded, 'Admin dashboard',
              () => _open(const AdminScreen())),
        const SizedBox(height: 14),
        const _SectionLabel('GYM'),
        _MenuRow(Icons.qr_code_scanner_rounded, 'Check-in scanner',
            () => _open(const QrScannerScreen())),
        _MenuRow(Icons.groups_rounded, 'Trainers',
            () => _open(const TrainersScreen())),
        _MenuRow(Icons.event_available_rounded, 'Classes',
            () => _open(const ClassesScreen())),
        _MenuRow(Icons.restaurant_rounded, 'Nutrition',
            () => _open(const NutritionScreen())),
        _MenuRow(Icons.forum_rounded, 'Community',
            () => _open(const CommunityScreen())),
        const SizedBox(height: 14),
        const _SectionLabel('SETTINGS'),
        _MenuRow(Icons.straighten_rounded, 'Units (${unit.label})',
            () => _open(const UnitsScreen())),
        _MenuRow(Icons.notifications_none_rounded, 'Notifications',
            () => _open(const NotificationsScreen())),
        _MenuRow(
          Icons.info_outline_rounded,
          'About',
          () => showAboutDialog(
            context: context,
            applicationName: 'YUSAGYM',
            applicationVersion: '1.0.0',
          ),
        ),
        const SizedBox(height: 14),
        _MenuRow(Icons.logout_rounded, 'Log out', _confirmLogout,
            danger: true),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 0, 10),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _line),
          ),
          child: Column(
            children: [
              Text(value,
                  style: const TextStyle(
                      color: _orange,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ),
      );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, this.onTap, {this.danger = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFFF5252) : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: danger ? const Color(0x55FF5252) : _line,
              ),
            ),
            child: Row(
              children: [
                Icon(icon,
                    color: danger ? color : Colors.white70, size: 20),
                const SizedBox(width: 12),
                Text(label,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.w600)),
                const Spacer(),
                if (!danger)
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white38),
              ],
            ),
          ),
        ),
      ),
    );
  }
}