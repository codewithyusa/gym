import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

const _orange = Color(0xFFFF6A00);
const _orangeLight = Color(0xFFFF8A33);
const _bg = Color(0xFF0A0A0A);
const _card = Color(0xFF151515);

TextStyle _bebas(double size,
        {Color color = Colors.white, double spacing = 0, double height = 1}) =>
    GoogleFonts.bebasNeue(
        fontSize: size, color: color, letterSpacing: spacing, height: height);

BoxDecoration _cardDeco({double radius = 22}) => BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
    );

String _initial(String name) =>
    name.trim().isEmpty ? 'A' : name.trim()[0].toUpperCase();

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(authControllerProvider).user?.name ?? '';
    final tabs = [
      _HomeTab(name: name),
      const _SoonTab(title: 'WORKOUTS', icon: Icons.fitness_center),
      const _SoonTab(title: 'PROGRESS', icon: Icons.show_chart),
      _ProfileTab(
        name: name,
        onLogout: () => ref.read(authControllerProvider.notifier).logout(),
      ),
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
    (Icons.home_rounded, 'HOME'),
    (Icons.fitness_center, 'WORKOUTS'),
    (Icons.show_chart, 'PROGRESS'),
    (Icons.person_rounded, 'PROFILE'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(
                            color: i == index
                                ? _orange.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _items[i].$1,
                            size: 24,
                            color: i == index ? _orange : Colors.white38,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _items[i].$2,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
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

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final first =
        name.trim().isEmpty ? 'ATHLETE' : name.trim().split(' ').first.toUpperCase();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'WELCOME BACK',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  Text('HI, $first', style: _bebas(38)),
                ],
              ),
            ),
            _Avatar(letter: _initial(name), size: 48),
          ],
        ),
        const SizedBox(height: 22),
        const _TodayCard(),
        const SizedBox(height: 26),
        const _SectionTitle('THIS WEEK'),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(
                child: _StatTile(
                    Icons.local_fire_department_rounded, '4', 'WORKOUTS')),
            SizedBox(width: 12),
            Expanded(child: _StatTile(Icons.timer_outlined, '180', 'MINUTES')),
            SizedBox(width: 12),
            Expanded(child: _StatTile(Icons.bolt_rounded, '1.6K', 'KCAL')),
          ],
        ),
        const SizedBox(height: 14),
        const _StreakCard(),
        const SizedBox(height: 26),
        const _SectionTitle('QUICK START'),
        const SizedBox(height: 12),
        SizedBox(
          height: 104,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              _CategoryCard(Icons.fitness_center, 'STRENGTH'),
              _CategoryCard(Icons.directions_run_rounded, 'CARDIO'),
              _CategoryCard(Icons.bolt_rounded, 'HIIT'),
              _CategoryCard(Icons.self_improvement_rounded, 'MOBILITY'),
            ],
          ),
        ),
      ],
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
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [_orangeLight, _orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(letter, style: _bebas(size * 0.55, color: Colors.black)),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: _orange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(text, style: _bebas(26, spacing: 0.5)),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_orangeLight, _orange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              bottom: -24,
              child: Icon(
                Icons.fitness_center,
                size: 170,
                color: Colors.black.withValues(alpha: 0.12),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "TODAY'S WORKOUT",
                      style: TextStyle(
                        color: _orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('PUSH DAY',
                      style: _bebas(52, color: Colors.black, height: 0.95)),
                  const Text(
                    'Chest · Shoulders · Triceps',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      _Meta(Icons.timer_outlined, '45 MIN'),
                      SizedBox(width: 16),
                      _Meta(Icons.list_alt_rounded, '6 EXERCISES'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Material(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        height: 52,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('START WORKOUT',
                                style: _bebas(21, color: _orange, spacing: 1.5)),
                            const SizedBox(width: 8),
                            const Icon(Icons.play_arrow_rounded, color: _orange),
                          ],
                        ),
                      ),
                    ),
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

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.black87),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.value, this.label);
  final IconData icon;
  final String value, label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _orange, size: 22),
          const SizedBox(height: 10),
          Text(value, style: _bebas(32)),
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
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDeco(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: const LinearGradient(
                    colors: [_orangeLight, _orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.local_fire_department_rounded,
                    color: Colors.black, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('12 DAY STREAK', style: _bebas(26, height: 1)),
                    const Text(
                      'Keep it going, 2 days to your best',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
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

class _CategoryCard extends StatelessWidget {
  const _CategoryCard(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      margin: const EdgeInsets.only(right: 12),
      decoration: _cardDeco(radius: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _orange.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: _orange, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────── Other tabs ─────────

class _SoonTab extends StatelessWidget {
  const _SoonTab({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: _orange.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(title, style: _bebas(40)),
          const SizedBox(height: 4),
          const Text(
            'COMING SOON',
            style: TextStyle(
              color: _orange,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.name, required this.onLogout});
  final String name;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _Avatar(letter: _initial(name), size: 96),
          const SizedBox(height: 16),
          Text(name.toUpperCase(), style: _bebas(36)),
          const SizedBox(height: 28),
          Material(
            color: _card,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.logout_rounded, color: _orange),
                    SizedBox(width: 12),
                    Text(
                      'LOG OUT',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Spacer(),
                    Icon(Icons.chevron_right_rounded, color: Colors.white38),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}