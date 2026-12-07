import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Workouts per week, saved by the setup flow and Edit profile (profile_goal).
/// Call ref.invalidate(weeklyGoalProvider) after changing it.
final weeklyGoalProvider = FutureProvider<int>((ref) async {
  final p = await SharedPreferences.getInstance();
  return p.getInt('profile_goal') ?? 4;
});