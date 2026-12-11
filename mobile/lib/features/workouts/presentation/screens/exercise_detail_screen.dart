import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout_record.dart';
import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../providers/history_controller.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);
const _line = Color(0xFF232326);

/// One point on the chart: the heaviest completed set of a session.
class _Session {
  final DateTime date;
  final double topKg;
  const _Session(this.date, this.topKg);
}

List<_Session> _sessionsFor(String exerciseName, List<WorkoutRecord> records) {
  final target = exerciseName.trim().toLowerCase();
  final out = <_Session>[];
  for (final r in records) {
    double? top;
    for (final e in r.exercises) {
      if (e.name.trim().toLowerCase() != target) continue;
      for (final s in e.sets) {
        if (!s.done || s.weightKg <= 0) continue;
        if (top == null || s.weightKg > top) top = s.weightKg;
      }
    }
    if (top != null) out.add(_Session(r.date, top));
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out.length > 12 ? out.sublist(out.length - 12) : out;
}

String _kg(double v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

String _short(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${m[d.month - 1]} ${d.day}';
}

class ExerciseDetailScreen extends ConsumerWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records =
        ref.watch(historyProvider).value ?? const <WorkoutRecord>[];
    final sessions = _sessionsFor(exercise.name, records);
    final unit = ref.watch(weightUnitProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(
            exercise.name.toUpperCase(),
            style: GoogleFonts.bebasNeue(
              fontSize: 44,
              height: 1,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(exercise.muscle.label),
              _Tag(exercise.equipment),
              _Tag(exercise.difficulty),
            ],
          ),
          const SizedBox(height: 28),
          _sectionTitle('YOUR PROGRESS'),
          const SizedBox(height: 12),
          _ProgressCard(sessions: sessions, unit: unit),
          const SizedBox(height: 28),
          _sectionTitle('HOW TO DO IT'),
          const SizedBox(height: 12),
          for (var i = 0; i < exercise.steps.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _dark,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${i + 1}',
                    style: GoogleFonts.bebasNeue(fontSize: 26, color: _orange),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      exercise.steps[i],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: GoogleFonts.bebasNeue(
          fontSize: 24,
          color: Colors.white,
          letterSpacing: 1,
        ),
      );
}

class _ProgressCard extends StatelessWidget {
  final List<_Session> sessions;
  final WeightUnit unit;
  const _ProgressCard({required this.sessions, required this.unit});

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _dark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _line),
        ),
        child: const Text(
          'Log this exercise with weight in a workout to see your progress here.',
          style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.4),
        ),
      );
    }

    final values = sessions.map((s) => s.topKg).toList();
    final best = values.reduce(math.max);
    final last = values.last;
    final change = values.length > 1 ? last - values.first : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: _dark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _Mini('${_kg(unit.fromKg(best))} ${unit.label}', 'Best'),
              _Mini('${_kg(unit.fromKg(last))} ${unit.label}', 'Last'),
              _Mini(
                '${change >= 0 ? '+' : ''}${_kg(unit.fromKg(change))} ${unit.label}',
                'Change',
              ),
              _Mini('${sessions.length}', 'Sessions'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(painter: _LineChartPainter(values)),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_short(sessions.first.date),
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
              if (sessions.length > 1)
                Text(_short(sessions.last.date),
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final String value, label;
  const _Mini(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: _orange,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
      );
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  _LineChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const padX = 12.0, padY = 14.0;
    final w = size.width - padX * 2;
    final h = size.height - padY * 2;
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final flat = maxV == minV;

    // Grid lines.
    final grid = Paint()
      ..color = _line
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = padY + h * i / 3;
      canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), grid);
    }

    Offset point(int i) {
      final x = values.length == 1
          ? padX + w / 2
          : padX + w * i / (values.length - 1);
      final t = flat ? 0.5 : (values[i] - minV) / (maxV - minV);
      return Offset(x, padY + h * (1 - t));
    }

    final pts = [for (var i = 0; i < values.length; i++) point(i)];

    // Area under the line.
    if (pts.length > 1) {
      final area = Path()..moveTo(pts.first.dx, size.height - padY);
      for (final p in pts) {
        area.lineTo(p.dx, p.dy);
      }
      area
        ..lineTo(pts.last.dx, size.height - padY)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_orange.withValues(alpha: 0.28), _orange.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );

      // Line.
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Dots.
    for (final p in pts) {
      canvas.drawCircle(p, 5, Paint()..color = Colors.black);
      canvas.drawCircle(p, 4, Paint()..color = _orange);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter old) => old.values != values;
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: _orange),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: _orange, fontSize: 13)),
    );
  }
}