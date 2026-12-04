import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _orange = Color(0xFFFF6A00);
const _bg = Color(0xFF0A0A0A);
const _card = Color(0xFF151515);

class Workout {
  final String title, category, level, image;
  final int minutes;
  final List<String> exercises;
  const Workout(this.title, this.category, this.level, this.minutes, this.image, this.exercises);
}

const _workouts = [
  Workout('Push Day', 'Strength', 'Intermediate', 55, 'assets/images/push.jpg',
      ['Bench press 4x8', 'Overhead press 3x10', 'Incline dumbbell press 3x10', 'Triceps pushdown 3x12']),
  Workout('Pull Day', 'Strength', 'Intermediate', 50, 'assets/images/pull.jpg',
      ['Deadlift 4x5', 'Pull-ups 4x8', 'Barbell row 3x10', 'Biceps curl 3x12']),
  Workout('Leg Day', 'Strength', 'Advanced', 60, 'assets/images/legs.jpg',
      ['Squat 4x8', 'Romanian deadlift 3x10', 'Leg press 3x12', 'Calf raise 4x15']),
  Workout('Fat Burn Run', 'Cardio', 'Beginner', 30, 'assets/images/cardio.jpg',
      ['5 min warm-up walk', '20 min steady run', '5 min cool-down']),
  Workout('Tabata Blast', 'HIIT', 'Advanced', 25, 'assets/images/hiit.jpg',
      ['Burpees 20s/10s x8', 'Mountain climbers 20s/10s x8', 'Jump squats 20s/10s x8']),
  Workout('Morning Stretch', 'Mobility', 'Beginner', 15, 'assets/images/mobility.jpg',
      ['Cat-cow 1 min', 'Hip opener 2 min', 'Hamstring stretch 2 min', 'Shoulder rolls 1 min']),
];

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});
  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  static const _cats = ['All', 'Strength', 'Cardio', 'HIIT', 'Mobility'];
  String _cat = 'All';

  @override
  Widget build(BuildContext context) {
    final list = _cat == 'All' ? _workouts : _workouts.where((w) => w.category == _cat).toList();
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('WORKOUTS',
                style: GoogleFonts.bebasNeue(fontSize: 36, color: Colors.white, letterSpacing: 1.5)),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final on = _cats[i] == _cat;
                return GestureDetector(
                  onTap: () => setState(() => _cat = _cats[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? _orange : _card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(_cats[i],
                        style: TextStyle(
                            color: on ? Colors.black : Colors.white70, fontWeight: FontWeight.w600)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _WorkoutCard(w: list[i]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  final Workout w;
  const _WorkoutCard({required this.w});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openDetail(context, w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          height: 170,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(w.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: _card)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xE6000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(w.title.toUpperCase(),
                    style: GoogleFonts.bebasNeue(fontSize: 28, color: Colors.white, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text('${w.minutes} min  •  ${w.level}  •  ${w.category}',
                    style: const TextStyle(color: _orange, fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

void _openDetail(BuildContext context, Workout w) {
  showModalBottomSheet(
    context: context,
    backgroundColor: _card,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(w.title.toUpperCase(), style: GoogleFonts.bebasNeue(fontSize: 32, color: Colors.white)),
        Text('${w.minutes} min  •  ${w.level}', style: const TextStyle(color: _orange)),
        const SizedBox(height: 16),
        for (final e in w.exercises)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              const Icon(Icons.fitness_center, size: 16, color: _orange),
              const SizedBox(width: 12),
              Expanded(child: Text(e, style: const TextStyle(color: Colors.white, fontSize: 15))),
            ]),
          ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: _orange, foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: () => Navigator.pop(context),
            child: Text('START WORKOUT', style: GoogleFonts.bebasNeue(fontSize: 20, letterSpacing: 1)),
          ),
        ),
      ]),
    ),
  );
}