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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: _orange),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'REST  $mm:$ss',
                style: GoogleFonts.bebasNeue(fontSize: 24, color: Colors.white),
              ),
            ),
          ),
          _RestButton('-15s', _orange, () => controller.add(-15)),
          _RestButton('+15s', _orange, () => controller.add(15)),
          _RestButton('Skip', Colors.white54, controller.skip),
        ],
      ),
    );
  }
}

class _RestButton extends StatelessWidget {
  const _RestButton(this.label, this.color, this.onPressed);

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label, style: TextStyle(color: color)),
      );
}