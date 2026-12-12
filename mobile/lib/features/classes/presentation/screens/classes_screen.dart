import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/providers/user_data_sync.dart';
import '../../../../shared/widgets/state_view.dart';
import '../../data/classes_data.dart';
import 'class_detail_screen.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);
const _prefKey = 'class_bookings';
const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');
String _dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

class ClassesScreen extends ConsumerStatefulWidget {
  const ClassesScreen({super.key});

  @override
  ConsumerState<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends ConsumerState<ClassesScreen> {
  late final List<DateTime> _days;
  int _sel = 0;
  Set<String> _booked = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _days = List.generate(
        7, (i) => DateTime(now.year, now.month, now.day + i));
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _booked = (p.getStringList(_prefKey) ?? []).toSet());
  }

  Future<void> _toggle(GymClass c, DateTime d) async {
    final k = '${c.id}|${_dateKey(d)}';
    final was = _booked.contains(k);
    setState(() {
      if (was) {
        _booked.remove(k);
      } else {
        _booked.add(k);
      }
    });
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_prefKey, _booked.toList());
    ref.read(userDataSyncProvider).push(_prefKey);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(was ? '${c.name} cancelled' : '${c.name} booked')),
    );
  }

  void _open(GymClass c, DateTime d, bool booked, int left) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ClassDetailScreen(
          gymClass: c,
          day: d,
          booked: booked,
          spotsLeft: left,
          onToggle: () => _toggle(c, d),
        ),
      ),
    );
  }

  List<MapEntry<DateTime, GymClass>> _mine() {
    final today = _days.first;
    final out = <MapEntry<DateTime, GymClass>>[];
    for (final b in _booked) {
      final parts = b.split('|');
      if (parts.length != 2) continue;
      final d = DateTime.tryParse(parts[1]);
      if (d == null || d.isBefore(today)) continue;
      final m = gymClasses.where((c) => c.id == parts[0]);
      if (m.isEmpty) continue;
      out.add(MapEntry(d, m.first));
    }
    out.sort((a, b) => a.key.compareTo(b.key));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final day = _days[_sel];
    final todays = gymClasses.where((c) => c.weekday == day.weekday).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    final mine = _mine();

    return Scaffold(
      appBar: AppBar(title: const Text('Classes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = _days[i];
                final on = i == _sel;
                return GestureDetector(
                  onTap: () => setState(() => _sel = i),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      color: on ? _orange : _surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: on ? _orange : _line),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_dayNames[d.weekday - 1],
                            style: TextStyle(
                                color: on ? Colors.black : Colors.white54,
                                fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('${d.day}',
                            style: TextStyle(
                                color: on ? Colors.black : Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (todays.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: StateView(
                icon: Icons.event_busy_rounded,
                title: 'No classes this day',
                message: 'Pick another day to see the schedule.',
              ),
            )
          else
            ...todays.map((c) {
              final booked = _booked.contains('${c.id}|${_dateKey(day)}');
              final left = c.spots - (booked ? 1 : 0);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _open(c, day, booked, left),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: booked ? _orange : _line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1C1F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(c.icon, color: _orange),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('${c.time} · ${c.minutes} min · ${c.coach}',
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                            Text('$left spots left',
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      booked
                          ? OutlinedButton(
                              onPressed: () => _toggle(c, day),
                              child: const Text('Cancel'),
                            )
                          : FilledButton(
                              style: FilledButton.styleFrom(
                                  backgroundColor: _orange,
                                  foregroundColor: Colors.black),
                              onPressed: () => _toggle(c, day),
                              child: const Text('Book'),
                            ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          const Text('My classes',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16)),
          const SizedBox(height: 8),
          if (mine.isEmpty)
            const Text('No booked classes yet',
                style: TextStyle(color: Colors.white54))
          else
            ...mine.map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(e.value.icon, color: _orange),
                title: Text(e.value.name,
                    style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                    '${_dayNames[e.key.weekday - 1]} ${e.key.day} ${_monthNames[e.key.month - 1]} · ${e.value.time}',
                    style: const TextStyle(color: Colors.white54)),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white54),
                  onPressed: () => _toggle(e.value, e.key),
                ),
              ),
            ),
        ],
      ),
    );
  }
}