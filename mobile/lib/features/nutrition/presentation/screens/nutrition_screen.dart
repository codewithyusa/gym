import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/providers/user_data_sync.dart';
import '../../data/foods_data.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);
const _logKey = 'nutrition_log';
const _goalKey = 'calorie_goal';
const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');
String _dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

Food? _food(String id) {
  for (final f in foods) {
    if (f.id == id) return f;
  }
  return null;
}

class NutritionScreen extends ConsumerStatefulWidget {
  const NutritionScreen({super.key});

  @override
  ConsumerState<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends ConsumerState<NutritionScreen> {
  DateTime _day = _today();
  List<String> _log = [];
  int _goal = 2200;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _log = p.getStringList(_logKey) ?? [];
      _goal = p.getInt(_goalKey) ?? 2200;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_logKey, _log);
    ref.read(userDataSyncProvider).push(_logKey);
  }

  Future<void> _add() async {
    final f = await showModalBottomSheet<Food>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _FoodPicker(),
    );
    if (f == null) return;
    setState(() => _log.add('${_dateKey(_day)}|${f.id}'));
    await _save();
  }

  void _remove(String entry) {
    setState(() => _log.remove(entry));
    _save();
  }

  Future<void> _editGoal() async {
    final c = TextEditingController(text: '$_goal');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151515),
        title: const Text('Daily calorie goal'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (v == null) return;
    final g = v.clamp(800, 6000).toInt();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_goalKey, g);
    ref.read(userDataSyncProvider).push(_goalKey);
    if (!mounted) return;
    setState(() => _goal = g);
  }

  void _shiftDay(int delta) {
    final d = DateTime(_day.year, _day.month, _day.day + delta);
    if (d.isAfter(_today())) return;
    setState(() => _day = d);
  }

  String get _dayLabel {
    if (_dateKey(_day) == _dateKey(_today())) return 'Today';
    return '${_dayNames[_day.weekday - 1]} ${_day.day} ${_monthNames[_day.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final prefix = '${_dateKey(_day)}|';
    final entries = _log.where((e) => e.startsWith(prefix)).toList();
    double kcal = 0, protein = 0, carbs = 0, fat = 0;
    for (final e in entries) {
      final f = _food(e.substring(prefix.length));
      if (f == null) continue;
      kcal += f.kcal;
      protein += f.protein;
      carbs += f.carbs;
      fat += f.fat;
    }
    final eaten = kcal.round();
    final progress = (kcal / _goal).clamp(0.0, 1.0).toDouble();
    final diff = _goal - eaten;
    final isToday = _dateKey(_day) == _dateKey(_today());

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _shiftDay(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(_dayLabel,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
              IconButton(
                onPressed: isToday ? null : () => _shiftDay(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$eaten',
                        style: const TextStyle(
                            color: _orange,
                            fontSize: 34,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _editGoal,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('/ $_goal kcal  ✎',
                            style: const TextStyle(color: Colors.white54)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: const Color(0xFF232326),
                    valueColor: const AlwaysStoppedAnimation(_orange),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  diff >= 0 ? '$diff kcal left' : '${-diff} kcal over',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Macro('Protein', protein),
              const SizedBox(width: 10),
              _Macro('Carbs', carbs),
              const SizedBox(width: 10),
              _Macro('Fat', fat),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: _orange,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _add,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add food'),
          ),
          const SizedBox(height: 20),
          const Text('Meals',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            const Text('Nothing logged yet',
                style: TextStyle(color: Colors.white54))
          else
            ...entries.map((e) {
              final f = _food(e.substring(prefix.length));
              if (f == null) return const SizedBox.shrink();
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(f.name, style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                  '${f.serving} · ${f.kcal.round()} kcal · P ${f.protein.round()}g',
                  style: const TextStyle(color: Colors.white54),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                  onPressed: () => _remove(e),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.label, this.grams);
  final String label;
  final double grams;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _line),
          ),
          child: Column(
            children: [
              Text('${grams.round()}g',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ),
      );
}

class _FoodPicker extends StatefulWidget {
  const _FoodPicker();

  @override
  State<_FoodPicker> createState() => _FoodPickerState();
}

class _FoodPickerState extends State<_FoodPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = foods
        .where((f) => f.name.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: const InputDecoration(
                  hintText: 'Search food',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final f = list[i];
                  return ListTile(
                    title: Text(f.name,
                        style: const TextStyle(color: Colors.white)),
                    subtitle: Text('${f.serving} · ${f.kcal.round()} kcal',
                        style: const TextStyle(color: Colors.white54)),
                    trailing:
                        const Icon(Icons.add_circle_outline, color: _orange),
                    onTap: () => Navigator.pop(context, f),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}