import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/onboarding_provider.dart';

const _orange = Color(0xFFFF6A00);
const _orangeLight = Color(0xFFFF8A33);
const _bg = Color(0xFF0A0A0A);
const _card = Color(0xFF151515);

TextStyle _bebas(double size,
        {Color color = Colors.white, double spacing = 0, double height = 1}) =>
    GoogleFonts.bebasNeue(
        fontSize: size, color: color, letterSpacing: spacing, height: height);

BoxDecoration _cardDeco() => BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      boxShadow: [
        BoxShadow(
          color: _orange.withValues(alpha: 0.18),
          blurRadius: 50,
          offset: const Offset(0, 24),
        ),
      ],
    );

class _Slide {
  final String white, orange, text;
  final Widget visual;
  const _Slide(this.white, this.orange, this.text, this.visual);
}

const _slides = [
  _Slide('TRAIN', 'HARDER',
      'Follow powerful workout plans built for every level.', _WorkoutVisual()),
  _Slide('TRACK', 'PROGRESS',
      'Log every set and watch your strength grow.', _ProgressVisual()),
  _Slide('STAY', 'CONSISTENT',
      'Build streaks, hit your goals and never skip a day.', _StreakVisual()),
];

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});
  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() =>
      ref.read(seenOnboardingProvider.notifier).markSeen();

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
          Positioned(
            top: 40,
            left: -120,
            right: -120,
            child: IgnorePointer(
              child: Container(
                height: 480,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.55,
                    colors: [
                      _orange.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 20, 0),
                  child: Row(
                    children: [
                      Text.rich(TextSpan(
                        style: _bebas(28),
                        children: const [
                          TextSpan(
                              text: 'YUSA',
                              style: TextStyle(color: Colors.white)),
                          TextSpan(
                              text: 'GYM', style: TextStyle(color: _orange)),
                        ],
                      )),
                      const Spacer(),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: last ? 0 : 1,
                        child: IgnorePointer(
                          ignoring: last,
                          child: GestureDetector(
                            onTap: _finish,
                            behavior: HitTestBehavior.opaque,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              child: Text(
                                'SKIP',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: Row(
                    children: List.generate(
                      _slides.length,
                      (i) => Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 4,
                          margin: EdgeInsets.only(
                              right: i == _slides.length - 1 ? 0 : 6),
                          decoration: BoxDecoration(
                            color: i <= _index ? _orange : Colors.white12,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) =>
                        _SlideView(slide: _slides[i], number: i + 1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: _PrimaryButton(
                    label: last ? 'GET STARTED' : 'CONTINUE',
                    onTap: _next,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.number});
  final _Slide slide;
  final int number;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 320,
                  height: 340,
                  child: _Entrance(child: slide.visual),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Container(width: 28, height: 3, color: _orange),
              const SizedBox(width: 10),
              Text(
                '0$number / 0${_slides.length}',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(slide.white, style: _bebas(64, height: 0.95)),
          Text(slide.orange, style: _bebas(64, color: _orange, height: 0.95)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              slide.text,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 36 * (1 - t)), child: c),
      ),
      child: child,
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: _orange,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 58,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: _bebas(24, color: Colors.black, spacing: 1.5)),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_rounded, color: Colors.black),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.05);
    for (double x = 12; x < size.width; x += 26) {
      for (double y = 12; y < size.height; y += 26) {
        canvas.drawCircle(Offset(x, y), 1.2, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _chip(String t) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _orange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        t,
        style: const TextStyle(
          color: _orange,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
    );

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [_orangeLight, _orange]),
        boxShadow: [
          BoxShadow(
            color: _orange.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.black),
          const SizedBox(width: 6),
          Text(text, style: _bebas(18, color: Colors.black, spacing: 1)),
        ],
      ),
    );
  }
}

// ───────── Slide 1: workout card ─────────

class _WorkoutVisual extends StatelessWidget {
  const _WorkoutVisual();

  static const _rows = [
    ('01', 'Bench Press', '4 × 8'),
    ('02', 'Incline Dumbbell', '3 × 10'),
    ('03', 'Cable Fly', '3 × 12'),
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: const Offset(14, 16),
            child: Transform.rotate(
              angle: 0.09,
              child: Container(
                width: 280,
                height: 290,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    colors: [_orangeLight, _orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 292,
            padding: const EdgeInsets.all(18),
            decoration: _cardDeco(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _chip('TODAY'),
                    const Spacer(),
                    const Icon(Icons.timer_outlined,
                        size: 15, color: Colors.white54),
                    const SizedBox(width: 4),
                    const Text(
                      '45 MIN',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('PUSH DAY', style: _bebas(40)),
                const SizedBox(height: 6),
                for (final r in _rows)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                            color: Colors.white.withValues(alpha: 0.06)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(r.$1, style: _bebas(24, color: _orange)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            r.$2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          r.$3,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text('START WORKOUT',
                      style: _bebas(20, color: Colors.black, spacing: 1.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Slide 2: progress chart ─────────

class _ProgressVisual extends StatelessWidget {
  const _ProgressVisual();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: _cardDeco(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'BENCH PRESS',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    _chip('+12%'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('100', style: _bebas(84)),
                    const SizedBox(width: 6),
                    Text('KG', style: _bebas(30, color: _orange)),
                  ],
                ),
                const SizedBox(height: 12),
                const SizedBox(
                  height: 100,
                  width: double.infinity,
                  child: CustomPaint(painter: _ChartPainter()),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final w in ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'])
                      Text(
                        w,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Positioned(
            bottom: -22,
            right: 14,
            child: _Badge(Icons.emoji_events_rounded, 'NEW PR'),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter();
  static const _v = [0.10, 0.25, 0.20, 0.42, 0.38, 0.66, 0.85];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final pts = <Offset>[
      for (var i = 0; i < _v.length; i++)
        Offset(size.width * i / (_v.length - 1), size.height * (1 - _v[i])),
    ];

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i];
      final b = pts[i + 1];
      final mx = (a.dx + b.dx) / 2;
      line.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }

    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _orange.withValues(alpha: 0.35),
            _orange.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = _orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    final last = pts.last;
    canvas.drawCircle(last, 11, Paint()..color = _orange.withValues(alpha: 0.25));
    canvas.drawCircle(last, 6, Paint()..color = Colors.white);
    canvas.drawCircle(last, 3.5, Paint()..color = _orange);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ───────── Slide 3: streak card ─────────

class _StreakVisual extends StatelessWidget {
  const _StreakVisual();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: _cardDeco(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [_orangeLight, _orange],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Icon(Icons.local_fire_department_rounded,
                          size: 36, color: Colors.black),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('12', style: _bebas(52, height: 0.9)),
                        const Text(
                          'DAY STREAK',
                          style: TextStyle(
                            color: _orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < 7; i++)
                      _DayDot(
                        label: 'MTWTFSS'[i],
                        state: i < 5 ? 2 : (i == 5 ? 1 : 0),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                const Row(
                  children: [
                    Text(
                      'WEEKLY GOAL',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    Spacer(),
                    Text(
                      '5 / 6',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 8,
                    color: Colors.white12,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 5 / 6,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient:
                              LinearGradient(colors: [_orangeLight, _orange]),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
                const SizedBox(height: 14),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Stat('48', 'WORKOUTS'),
                    _Stat('36H', 'TRAINED'),
                    _Stat('12K', 'KCAL'),
                  ],
                ),
              ],
            ),
          ),
          const Positioned(
            top: -16,
            right: 12,
            child: _Badge(Icons.bolt_rounded, '+250 XP'),
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.state});
  final String label;
  final int state; // 0 future, 1 today, 2 done

  @override
  Widget build(BuildContext context) {
    final done = state == 2;
    final today = state == 1;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: today ? _orange : Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? _orange : Colors.white.withValues(alpha: 0.06),
            border: today ? Border.all(color: _orange, width: 2) : null,
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 18, color: Colors.black)
              : null,
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: _bebas(26)),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }
}