import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _orange = Color(0xFFFF6A00);
const _bg = Color(0xFF0A0A0A);
const _card = Color(0xFF151515);

/// Shown once after register. Saves answers locally, then calls [onDone].
class SetupFlowScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SetupFlowScreen({super.key, required this.onDone});
  @override
  State<SetupFlowScreen> createState() => _SetupFlowScreenState();
}

class _SetupFlowScreenState extends State<SetupFlowScreen> {
  final _page = PageController();
  int _step = 0;
  String? _goal, _level;
  int _days = 3;

  static const _goals = ['Build muscle', 'Lose fat', 'Get stronger', 'Stay active'];
  static const _levels = ['Beginner', 'Intermediate', 'Advanced'];

  bool get _canNext => _step == 0 ? _goal != null : _step == 1 ? _level != null : true;

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      _page.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      final p = await SharedPreferences.getInstance();
      await p.setString('setup_goal', _goal!);
      await p.setString('setup_level', _level!);
      await p.setInt('setup_days', _days);
      await p.setBool('setup_done', true);
      widget.onDone();
    }
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
    _page.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (_step > 0)
                IconButton(onPressed: _back, icon: const Icon(Icons.arrow_back, color: Colors.white))
              else
                const SizedBox(width: 48),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_step + 1) / 3, minHeight: 6,
                    backgroundColor: _card, valueColor: const AlwaysStoppedAnimation(_orange),
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ]),
            const SizedBox(height: 24),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _choices('WHAT IS YOUR GOAL?', _goals, _goal, (v) => setState(() => _goal = v)),
                  _choices('YOUR EXPERIENCE?', _levels, _level, (v) => setState(() => _level = v)),
                  _daysStep(),
                ],
              ),
            ),
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: _orange, foregroundColor: Colors.black,
                    disabledBackgroundColor: _card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: _canNext ? _next : null,
                child: Text(_step == 2 ? 'FINISH' : 'CONTINUE',
                    style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 1)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _title(String t) =>
      Text(t, style: GoogleFonts.bebasNeue(fontSize: 40, color: Colors.white, letterSpacing: 1));

  Widget _choices(String title, List<String> items, String? sel, ValueChanged<String> on) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _title(title),
      const SizedBox(height: 20),
      for (final it in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => on(it),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: sel == it ? _orange : Colors.transparent, width: 2),
              ),
              child: Text(it,
                  style: TextStyle(
                      color: sel == it ? _orange : Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
    ]);
  }

  Widget _daysStep() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _title('DAYS PER WEEK?'),
      const SizedBox(height: 40),
      Center(
        child: Text('$_days', style: GoogleFonts.bebasNeue(fontSize: 120, color: _orange)),
      ),
      Slider(
        value: _days.toDouble(), min: 1, max: 7, divisions: 6,
        activeColor: _orange, inactiveColor: _card,
        onChanged: (v) => setState(() => _days = v.round()),
      ),
    ]);
  }
}