import 'package:flutter/material.dart';

import '../../data/classes_data.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);
const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monthNames = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

class _Info {
  const _Info(this.about, this.level, this.bring);
  final String about, level, bring;
}

const _fallback = _Info(
  'A group class led by one of our coaches.',
  'All levels',
  'Water',
);

const _info = <String, _Info>{
  'Yoga Flow': _Info(
    'A gentle flowing session linking breath and movement. Builds flexibility, balance and calm.',
    'All levels',
    'Mat, water',
  ),
  'HIIT Blast': _Info(
    'Short, intense intervals to burn fat and build stamina. Every move can be scaled to your level.',
    'Intermediate',
    'Towel, water',
  ),
  'Boxing Basics': _Info(
    'Learn stance, punches and footwork with pad work and light bag drills. Great for cardio and coordination.',
    'Beginner',
    'Hand wraps, water',
  ),
  'Spin Ride': _Info(
    'Indoor cycling with hills, sprints and rhythm. Low impact, high energy.',
    'All levels',
    'Towel, water',
  ),
  'Strength Circuit': _Info(
    'Rotating stations with weights and bodyweight moves to build strength and endurance.',
    'Intermediate',
    'Towel, water',
  ),
  'Zumba': _Info(
    'Dance fitness to upbeat music. No experience needed, just move and have fun.',
    'All levels',
    'Water, sneakers',
  ),
  'Mobility & Stretch': _Info(
    'Slow stretching and mobility work to loosen tight muscles and recover faster.',
    'All levels',
    'Mat',
  ),
};

Widget _label(String text) => Text(
      text,
      style: const TextStyle(
        color: Colors.white38,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );

class ClassDetailScreen extends StatelessWidget {
  const ClassDetailScreen({
    super.key,
    required this.gymClass,
    required this.day,
    required this.booked,
    required this.spotsLeft,
    required this.onToggle,
  });

  final GymClass gymClass;
  final DateTime day;
  final bool booked;
  final int spotsLeft;
  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context) {
    final c = gymClass;
    final info = _info[c.name] ?? _fallback;
    final when =
        '${_dayNames[day.weekday - 1]} ${day.day} ${_monthNames[day.month - 1]} · ${c.time}';

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Class details'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1C1C1F),
                border: Border.all(color: _orange, width: 2),
              ),
              child: Icon(c.icon, color: _orange, size: 40),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              c.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              when,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _Stat(value: '${c.minutes} min', label: 'Duration'),
              const SizedBox(width: 10),
              _Stat(value: '$spotsLeft', label: 'Spots left'),
              const SizedBox(width: 10),
              _Stat(value: info.level, label: 'Level'),
            ],
          ),
          const SizedBox(height: 26),
          _label('ABOUT'),
          const SizedBox(height: 10),
          Text(
            info.about,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          _label('COACH'),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.person_rounded, text: c.coach),
          const SizedBox(height: 22),
          _label('WHAT TO BRING'),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.backpack_rounded, text: info.bring),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: booked
              ? OutlinedButton(
                  onPressed: () async {
                    await onToggle();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: _orange),
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Cancel booking',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : FilledButton(
                  onPressed: () async {
                    await onToggle();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Book class',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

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
              Text(
                value,
                style: const TextStyle(
                  color: _orange,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _line),
        ),
        child: Row(
          children: [
            Icon(icon, color: _orange, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
      );
}