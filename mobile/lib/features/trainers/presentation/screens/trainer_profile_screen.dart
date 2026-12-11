import 'package:flutter/material.dart';

import '../../data/trainers_data.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

class _Review {
  const _Review(this.name, this.text, this.stars);
  final String name, text;
  final int stars;
}

const _reviews = [
  _Review('Abel T.', 'Clear coaching and a great plan. I saw results in weeks.', 5),
  _Review('Meron S.', 'Very patient and always on time. Highly recommend.', 5),
  _Review('Samuel K.', 'Good sessions, and he fixed my form quickly.', 4),
];

Widget _label(String text) => Text(
      text,
      style: const TextStyle(
        color: Colors.white38,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );

class TrainerProfileScreen extends StatelessWidget {
  const TrainerProfileScreen({
    super.key,
    required this.trainer,
    required this.onBook,
  });

  final Trainer trainer;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final t = trainer;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Trainer profile'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1C1C1F),
                border: Border.all(color: _orange, width: 2),
              ),
              child: Text(
                t.initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              t.name,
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
              t.specialty,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              _Stat(value: '★ ${t.rating}', label: 'Rating'),
              const SizedBox(width: 10),
              _Stat(value: '${t.years} yrs', label: 'Experience'),
              const SizedBox(width: 10),
              _Stat(value: t.priceText, label: 'Per session'),
            ],
          ),
          const SizedBox(height: 26),
          _label('ABOUT'),
          const SizedBox(height: 10),
          Text(
            t.bio,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          _label('SPECIALTIES'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in t.tags)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _orange),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 26),
          _label('REVIEWS'),
          const SizedBox(height: 10),
          for (final r in _reviews) _ReviewCard(review: r),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: onBook,
            style: FilledButton.styleFrom(
              backgroundColor: _orange,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Book session',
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final _Review review;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  review.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '★' * review.stars,
                  style: const TextStyle(color: _orange, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              review.text,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
}