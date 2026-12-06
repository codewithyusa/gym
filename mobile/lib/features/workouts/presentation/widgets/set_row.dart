import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/set_log.dart';

const _orange = Color(0xFFFF6A00);

class SetRow extends StatelessWidget {
  final int number;
  final SetLog log;
  final ValueChanged<double> onWeight;
  final ValueChanged<int> onReps;
  final VoidCallback onToggle;

  const SetRow({
    super.key,
    required this.number,
    required this.log,
    required this.onWeight,
    required this.onReps,
    required this.onToggle,
  });

  String get _weightText => log.weightKg == 0
      ? ''
      : (log.weightKg % 1 == 0
          ? log.weightKg.toInt().toString()
          : log.weightKg.toString());

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: log.done ? _orange.withValues(alpha: 0.12) : Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text('$number',
                style: GoogleFonts.bebasNeue(fontSize: 22, color: _orange)),
          ),
          Expanded(
            child: _Field(
              initial: _weightText,
              hint: '0',
              decimal: true,
              onChanged: (v) => onWeight(double.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Field(
              initial: log.reps.toString(),
              hint: '0',
              decimal: false,
              onChanged: (v) => onReps(int.tryParse(v) ?? 0),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: log.done ? _orange : const Color(0xFF1C1C1F),
              ),
              child: Icon(
                Icons.check,
                size: 22,
                color: log.done ? Colors.black : Colors.white38,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String initial, hint;
  final bool decimal;
  final ValueChanged<String> onChanged;

  const _Field({
    required this.initial,
    required this.hint,
    required this.decimal,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initial,
      onChanged: onChanged,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(decimal ? r'[0-9.]' : r'[0-9]'),
        ),
      ],
      style: const TextStyle(
          color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: const Color(0xFF151515),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}