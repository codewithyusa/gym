import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/providers/user_data_sync.dart';
import '../../data/membership_plans.dart';

const _planKey = 'membership_plan';
const _startKey = 'membership_start';
const _idKey = 'member_id';

class Membership {
  const Membership({
    required this.planId,
    required this.start,
    required this.memberId,
  });

  final String planId, memberId;
  final DateTime start;

  MembershipPlan? get plan => membershipPlanById(planId);
  DateTime get end => start.add(Duration(days: plan?.days ?? 0));
  bool get active => end.isAfter(DateTime.now());
  int get daysLeft =>
      (end.difference(DateTime.now()).inHours / 24).ceil().clamp(0, 9999);

  /// What the check-in QR code contains.
  String get qrData =>
      'YUSAGYM|$memberId|$planId|${end.toIso8601String().substring(0, 10)}';
}

/// Local-first membership (no payment yet). null = never joined.
class MembershipController extends Notifier<Membership?> {
  @override
  Membership? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final plan = p.getString(_planKey);
    final start = DateTime.tryParse(p.getString(_startKey) ?? '');
    final id = p.getString(_idKey);
    if (plan != null && start != null && id != null) {
      state = Membership(planId: plan, start: start, memberId: id);
    }
  }

  Future<void> join(MembershipPlan plan) async {
    final p = await SharedPreferences.getInstance();
    var id = p.getString(_idKey);
    if (id == null) {
      id = 'YG${100000 + Random().nextInt(900000)}';
      await p.setString(_idKey, id);
    }
    final start = DateTime.now();
    await p.setString(_planKey, plan.id);
    await p.setString(_startKey, start.toIso8601String());
    state = Membership(planId: plan.id, start: start, memberId: id);
    final sync = ref.read(userDataSyncProvider);
    sync.push(_idKey);
    sync.push(_planKey);
    sync.push(_startKey);
  }

  Future<void> cancel() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_planKey);
    await p.remove(_startKey);
    state = null;
    final sync = ref.read(userDataSyncProvider);
    sync.push(_planKey);
    sync.push(_startKey);
  }
}

final membershipProvider =
    NotifierProvider<MembershipController, Membership?>(
  MembershipController.new,
);