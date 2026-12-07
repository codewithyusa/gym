import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../programs/data/programs_data.dart';
import '../../../programs/presentation/providers/active_program_provider.dart';
import '../../../settings/presentation/providers/weekly_goal_provider.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

/// Shows the setup questions once (per device), then the app.
class SetupGate extends StatefulWidget {
  const SetupGate({super.key, required this.child});

  final Widget child;

  @override
  State<SetupGate> createState() => _SetupGateState();
}

class _SetupGateState extends State<SetupGate> {
  bool? _done;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _done = p.getBool('setup_done') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    if (done == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: _orange)),
      );
    }
    if (!done) {
      return SetupScreen(onDone: () => setState(() => _done = true));
    }
    return widget.child;
  }
}

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  static const _goals = [
    ('muscle', 'Build muscle', 'Grow size with higher volume'),
    ('strength', 'Get stronger', 'Lift heavier on the main lifts'),
    ('fat', 'Lose fat', 'Burn more and keep muscle'),
  ];
  static const _levels = [
    ('beginner', 'Beginner', 'New, or getting back into it'),
    ('intermediate', 'Intermediate', 'Training for 6+ months'),
  ];

  int _step = 0;
  String? _goal;
  String? _level;
  int _days = 4;

  String get _programId {
    if (_goal == 'fat') return 'fat-loss';
    if (_goal == 'muscle' && _level == 'intermediate' && _days >= 4) {
      return 'hypertrophy-split';
    }
    return 'strength-foundations';
  }

  bool get _canNext => switch (_step) {
        0 => _goal != null,
        1 => _level != null,
        _ => true,
      };

  Future<void> _finish({required bool apply}) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('setup_done', true);
    if (apply) {
      await p.setInt('profile_goal', _days);
      ref.invalidate(weeklyGoalProvider);
      await ref.read(activeProgramProvider.notifier).set(_programId);
    }
    widget.onDone();
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
    } else {
      _finish(apply: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      onPressed: () => setState(() => _step--),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                    )
                  else
                    const SizedBox(height: 48),
                  const Spacer(),
                  TextButton(
                    onPressed: () => _finish(apply: false),
                    child: const Text('Skip',
                        style: TextStyle(color: Colors.white54)),
                  ),
                ],
              ),
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                        decoration: BoxDecoration(
                          color: i <= _step ? _orange : _line,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Expanded(child: _stepBody()),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _canNext ? _next : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: _surface,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    _step < 2 ? 'Next' : 'Start my plan',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0:
        return _Page(
          title: "What's your goal?",
          subtitle: 'We will pick a program that fits.',
          children: [
            for (final g in _goals)
              _Choice(
                title: g.$2,
                subtitle: g.$3,
                selected: _goal == g.$1,
                onTap: () => setState(() => _goal = g.$1),
              ),
          ],
        );
      case 1:
        return _Page(
          title: 'Your level?',
          subtitle: 'Be honest, you can change programs anytime.',
          children: [
            for (final l in _levels)
              _Choice(
                title: l.$2,
                subtitle: l.$3,
                selected: _level == l.$1,
                onTap: () => setState(() => _level = l.$1),
              ),
          ],
        );
      default:
        final program = programById(_programId);
        return _Page(
          title: 'Days per week?',
          subtitle: 'How many days can you train?',
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final d in const [2, 3, 4, 5, 6])
                  ChoiceChip(
                    label: Text('$d days'),
                    selected: _days == d,
                    onSelected: (_) => setState(() => _days = d),
                    showCheckmark: false,
                    backgroundColor: _surface,
                    selectedColor: _orange,
                    labelStyle: TextStyle(
                      color: _days == d ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    side: const BorderSide(color: _line),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (program != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _orange),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR PROGRAM',
                      style: TextStyle(
                        color: _orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      program.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${program.meta} · ${program.daysPerWeek} days/week',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),
          ],
        );
    }
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title, subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
          const SizedBox(height: 24),
          ...children,
        ],
      );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title, subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? _orange : _line,
                  width: selected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(subtitle,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: selected ? _orange : Colors.white24,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}