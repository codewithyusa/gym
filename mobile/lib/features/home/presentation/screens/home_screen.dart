import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../programs/data/programs_data.dart';
import '../../../programs/presentation/providers/active_program_provider.dart';
import '../../../programs/presentation/screens/programs_screen.dart';
import '../../../progress/presentation/screens/progress_screen.dart';
import '../../../settings/presentation/providers/weekly_goal_provider.dart';
import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../../settings/presentation/screens/notifications_screen.dart';
import '../../../workouts/domain/entities/workout_record.dart';
import '../../../workouts/presentation/providers/history_controller.dart';
import '../../../workouts/data/datasources/preset_workouts.dart';
import '../../../workouts/presentation/providers/active_workout_controller.dart';
import '../../../workouts/presentation/screens/active_workout_screen.dart';
import '../../../workouts/presentation/screens/exercise_library_screen.dart';

const _orange = Color(0xFFFF6A00);
const _bg = Color(0xFF0B0B0C);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

BoxDecoration _cardDeco() => BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _line),
    );

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 18) return 'Good afternoon';
  return 'Good evening';
}

String _firstName(String name) =>
    name.trim().isEmpty ? 'Athlete' : name.trim().split(' ').first;

String _initial(String name) =>
    name.trim().isEmpty ? 'A' : name.trim()[0].toUpperCase();

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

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

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  void _startPreset(PresetWorkout p) {
    ref.read(activeWorkoutProvider.notifier).start(p.build());
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ActiveWorkoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(authControllerProvider).user?.name ?? '';
    final tabs = [
      _HomeTab(
        name: name,
        onStart: _startPreset,
        onProfile: () => setState(() => _tab = 3),
      ),
      const ExerciseLibraryScreen(),
      const ProgressScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _tab, children: tabs),
      ),
      bottomNavigationBar:
          _BottomNav(index: _tab, onTap: (i) => setState(() => _tab = i)),
    );
  }
}

// ───────── Bottom navigation ─────────

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.fitness_center_rounded, 'Workouts'),
    (Icons.insights_rounded, 'Progress'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _bg,
        border: Border(top: BorderSide(color: _line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_items[i].$1,
                            size: 24,
                            color: i == index ? _orange : Colors.white38),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: i == index ? _orange : Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────── Home tab ─────────

class _HomeTab extends ConsumerWidget {
  const _HomeTab({
    required this.name,
    required this.onStart,
    required this.onProfile,
  });

  final String name;
  final ValueChanged<PresetWorkout> onStart;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = programById(ref.watch(activeProgramProvider));
    final planned = program?.workoutOn(DateTime.now().weekday);
    final isRest = program != null && planned == null;
    final heroPreset = planned ?? todayPreset();

    return RefreshIndicator(
      color: _orange,
      onRefresh: () {
        ref.invalidate(historyProvider);
        return ref.read(historyProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_greeting(),
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(
                      _firstName(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const NotificationsScreen()),
                ),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _surface,
                    border: Border.all(color: _line),
                  ),
                  child: const Icon(Icons.notifications_none_rounded,
                      color: Colors.white70, size: 22),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onProfile,
                customBorder: const CircleBorder(),
                child: _Avatar(letter: _initial(name), size: 44),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _HeroCard(preset: heroPreset, rest: isRest, onStart: onStart),
          const SizedBox(height: 14),
          _QuickStart(onStart: onStart),
          const SizedBox(height: 22),
          const _WeekStrip(),
          const SizedBox(height: 22),
          const _SummaryCard(),
          const SizedBox(height: 28),
          _SectionHeader(
            'Programs',
            onSeeAll: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProgramsScreen()),
            ),
          ),
          const SizedBox(height: 14),
          const SizedBox(
            height: 190,
            child: _Programs(),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter, required this.size});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1C1C1F),
        border: Border.all(color: _line),
      ),
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.path);

  final String path;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, error, _) {
        debugPrint('IMAGE ERROR $path: $error');
        return Container(
          color: const Color(0xFF1B1B1E),
          alignment: Alignment.center,
          child: const Icon(Icons.fitness_center,
              color: Colors.white12, size: 40),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: onSeeAll,
          child: const Text(
            'See all',
            style: TextStyle(
              color: _orange,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.preset,
    required this.rest,
    required this.onStart,
  });

  final PresetWorkout preset;
  final bool rest;
  final ValueChanged<PresetWorkout> onStart;

  @override
  Widget build(BuildContext context) {
    final label = rest ? 'Today · Rest day' : 'Today · ${preset.title}';
    final headline = rest ? 'Recover or train anyway' : preset.focus;
    final meta = rest ? 'Rest day in your program' : preset.meta;
    final button = rest ? 'Train anyway' : 'Start workout';

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 240,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _Photo('assets/images/hero.jpg'),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x1A000000), Color(0xEB000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    headline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    meta,
                    style: const TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Material(
                        color: _orange,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          onTap: () => onStart(preset),
                          customBorder: const StadiumBorder(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 13),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  button,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 18, color: Colors.black),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────── Week strip ─────────

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(historyProvider).value ?? const <WorkoutRecord>[];
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _DayCell(
              label: labels[i],
              date: DateTime(monday.year, monday.month, monday.day + i).day,
              today: i == now.weekday - 1,
              done: records.any((r) => _sameDay(
                  r.date,
                  DateTime(monday.year, monday.month, monday.day + i))),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.date,
    required this.today,
    required this.done,
  });

  final String label;
  final int date;
  final bool today, done;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 54,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: today ? _orange : _surface,
            borderRadius: BorderRadius.circular(16),
            border: today ? null : Border.all(color: _line),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$date',
                style: TextStyle(
                  color: today ? Colors.black : Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? (today ? Colors.black : _orange)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────── Summary ─────────

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(historyProvider).value ?? const <WorkoutRecord>[];
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    final week = records.where((r) => !r.date.isBefore(monday)).toList();
    final secs = week.fold(0, (s, r) => s + r.durationSeconds);
    final unit = ref.watch(weightUnitProvider);
    final vol = unit.fromKg(week.fold(0.0, (s, r) => s + r.volumeKg));
    final timeText = secs >= 3600
        ? '${secs ~/ 3600}h ${((secs % 3600) ~/ 60).toString().padLeft(2, '0')}m'
        : '${secs ~/ 60}m';
    final volText = vol >= 1000
        ? '${(vol / 1000).toStringAsFixed(1)}k ${unit.label}'
        : '${vol.round()} ${unit.label}';
    final streak = _streak(records);
    final goal = ref.watch(weeklyGoalProvider).value ?? 4;
    final progress = (week.length / goal).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDeco(),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CustomPaint(painter: _RingPainter(progress)),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${week.length}/$goal',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text('workouts',
                        style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              children: [
                _StatRow('Active time', timeText),
                const _Divider(),
                _StatRow('Volume', volText),
                const _Divider(),
                _StatRow('Streak', '$streak ${streak == 1 ? 'day' : 'days'}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);

  final String label, value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: Colors.white.withValues(alpha: 0.06));
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Paint()
      ..color = _orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

// ───────── Programs ─────────

class _Programs extends StatelessWidget {
  const _Programs();

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final p in programs)
          _ProgramCard(
            p.title,
            p.meta,
            p.image,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => ProgramDetailScreen(program: p)),
            ),
          ),
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard(this.title, this.meta, this.image, {required this.onTap});

  final String title, meta, image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _Photo(image),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xE6000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(meta,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 11)),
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

// ───────── Quick start ─────────

class _QuickStart extends StatelessWidget {
  const _QuickStart({required this.onStart});

  final ValueChanged<PresetWorkout> onStart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < presetWorkouts.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: _surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => onStart(presetWorkouts[i]),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _line),
                  ),
                  child: Column(
                    children: [
                      Text(
                        presetWorkouts[i].short,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${presetWorkouts[i].plan.length} exercises',
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}