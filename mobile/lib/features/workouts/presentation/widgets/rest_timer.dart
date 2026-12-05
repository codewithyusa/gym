import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/rest_timer_controller.dart';

const _orange = Color(0xFFFF6A00);

class RestTimer extends ConsumerWidget {
  const RestTimer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secs = ref.watch(restTimerProvider);
    if (secs == 0) return const SizedBox.shrink();

    final controller = ref.read(restTimerProvider.notifier);
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: _orange),
          const SizedBox(width: 10),
          Text('REST  $mm:$ss',
              style: GoogleFonts.bebasNeue(fontSize: 24, color: Colors.white)),
          const Spacer(),
          TextButton(
            onPressed: () => controller.add(15),
            child: const Text('+15s', style: TextStyle(color: _orange)),
          ),
          TextButton(
            onPressed: controller.skip,
            child: const Text('Skip', style: TextStyle(color: Colors.white54)),
          ),
        ],
      ),
    );
  }
}