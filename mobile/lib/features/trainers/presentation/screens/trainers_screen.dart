import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/trainers_data.dart';
import '../providers/bookings_provider.dart';
import 'trainer_profile_screen.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _two(int n) => n.toString().padLeft(2, '0');

String _when(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]} · ${_two(d.hour)}:${_two(d.minute)}';

Widget _label(String text) => Text(
      text,
      style: const TextStyle(
        color: Colors.white38,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );

class _Avatar extends StatelessWidget {
  const _Avatar(this.letter, {this.size = 56});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1C1C1F),
          border: Border.all(color: _orange, width: 2),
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

// ───────── Trainers list ─────────

class TrainersScreen extends ConsumerWidget {
  const TrainersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(bookingsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Trainers'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (bookings.isNotEmpty) ...[
            _label('UPCOMING SESSIONS'),
            const SizedBox(height: 10),
            for (final b in bookings)
              _BookingRow(
                booking: b,
                onCancel: () =>
                    ref.read(bookingsProvider.notifier).cancel(b),
              ),
            const SizedBox(height: 14),
          ],
          _label('PERSONAL TRAINERS'),
          const SizedBox(height: 10),
          for (final t in trainers)
            _TrainerCard(
              trainer: t,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (profileContext) => TrainerProfileScreen(
                    trainer: t,
                    onBook: () => Navigator.of(profileContext).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => TrainerDetailScreen(trainer: t),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({required this.booking, required this.onCancel});

  final Booking booking;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = trainerById(booking.trainerId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _orange),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_available_rounded, color: _orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t?.name ?? 'Trainer',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(_when(booking.when),
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              onPressed: onCancel,
              icon: const Icon(Icons.close_rounded, color: Colors.white38),
              tooltip: 'Cancel session',
            ),
          ],
        ),
      ),
    );
  }
}

class _TrainerCard extends StatelessWidget {
  const _TrainerCard({required this.trainer, required this.onTap});

  final Trainer trainer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: _surface,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _line),
              ),
              child: Row(
                children: [
                  _Avatar(trainer.initial),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trainer.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(trainer.specialty,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          '★ ${trainer.rating} · ${trainer.years} yrs · ${trainer.priceText}',
                          style: const TextStyle(
                              color: _orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white38),
                ],
              ),
            ),
          ),
        ),
      );
}

// ───────── Trainer detail + booking ─────────

class TrainerDetailScreen extends ConsumerStatefulWidget {
  const TrainerDetailScreen({super.key, required this.trainer});

  final Trainer trainer;

  @override
  ConsumerState<TrainerDetailScreen> createState() =>
      _TrainerDetailScreenState();
}

class _TrainerDetailScreenState extends ConsumerState<TrainerDetailScreen> {
  static const _times = ['07:00', '09:00', '11:00', '14:00', '16:00', '18:00'];

  int _day = 0;
  String? _time;

  List<DateTime> get _days {
    final now = DateTime.now();
    return [
      for (var i = 1; i <= 7; i++)
        DateTime(now.year, now.month, now.day + i),
    ];
  }

  Future<void> _book() async {
    final d = _days[_day];
    final parts = _time!.split(':');
    final when = DateTime(
        d.year, d.month, d.day, int.parse(parts[0]), int.parse(parts[1]));
    final booking = Booking(trainerId: widget.trainer.id, when: when);
    final controller = ref.read(bookingsProvider.notifier);

    if (controller.exists(booking)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You already booked this slot')),
      );
      return;
    }
    await controller.add(booking);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Session booked with ${widget.trainer.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.trainer;
    final days = _days;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(t.name),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              _Avatar(t.initial, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.specialty,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      '★ ${t.rating} · ${t.years} yrs · ${t.priceText} / session',
                      style: const TextStyle(color: _orange, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(t.bio,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.4)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in t.tags)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _line),
                  ),
                  child: Text(tag,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          _label('PICK A DAY'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < days.length; i++)
                _Chip(
                  label:
                      '${_weekdays[days[i].weekday - 1]} ${days[i].day}',
                  selected: _day == i,
                  onTap: () => setState(() => _day = i),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _label('PICK A TIME'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final time in _times)
                _Chip(
                  label: time,
                  selected: _time == time,
                  onTap: () => setState(() => _time = time),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: _time == null ? null : _book,
            style: FilledButton.styleFrom(
              backgroundColor: _orange,
              foregroundColor: Colors.black,
              disabledBackgroundColor: _surface,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            child: const Text('Book session',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: _surface,
        selectedColor: _orange,
        labelStyle: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: _line),
      );
}