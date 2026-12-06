import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WeightUnit { kg, lb }

const _prefKey = 'weight_unit';
const _lbPerKg = 2.2046226218;

/// Workouts are always stored in kg. This only changes how weights are shown.
class WeightUnitController extends Notifier<WeightUnit> {
  @override
  WeightUnit build() {
    _load();
    return WeightUnit.kg;
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (p.getString(_prefKey) == 'lb') state = WeightUnit.lb;
  }

  Future<void> set(WeightUnit unit) async {
    state = unit;
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefKey, unit.name);
  }
}

final weightUnitProvider =
    NotifierProvider<WeightUnitController, WeightUnit>(
  WeightUnitController.new,
);

extension WeightUnitX on WeightUnit {
  String get label => name;

  /// kg (stored) -> shown unit.
  double fromKg(double kg) => this == WeightUnit.kg ? kg : kg * _lbPerKg;

  /// shown unit -> kg (to store).
  double toKg(double value) => this == WeightUnit.kg ? value : value / _lbPerKg;

  /// e.g. "1,650 kg" (whole number, thousands separated).
  String formatVolume(double kg) {
    final n = fromKg(kg).round().toString();
    final grouped =
        n.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '$grouped $label';
  }

  /// e.g. "55 kg" or "121.3 lb".
  String format(double kg) {
    final v = fromKg(kg);
    final s = v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
    return '$s $label';
  }
}