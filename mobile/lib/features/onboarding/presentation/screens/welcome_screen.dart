import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _orange = Color(0xFFFF6A00);

class _Slide {
  final String image, title, sub;
  const _Slide(this.image, this.title, this.sub);
}

const _slides = [
  _Slide('assets/images/onb1.jpg', 'TRAIN\nLIKE A PRO', 'Programs built by real coaches.'),
  _Slide('assets/images/onb2.jpg', 'TRACK\nEVERY REP', 'See your progress week by week.'),
  _Slide('assets/images/onb3.jpg', 'STAY\nCONSISTENT', 'Small steps. Big results.'),
];

/// Photo-based onboarding. Saves the seen flag, then calls [onDone].
class WelcomeScreen extends StatefulWidget {
  final VoidCallback onDone;
  const WelcomeScreen({super.key, required this.onDone});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _page = PageController();
  int _i = 0;

  Future<void> _finish() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('seenOnboarding', true);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final last = _i == _slides.length - 1;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: _page,
          itemCount: _slides.length,
          onPageChanged: (v) => setState(() => _i = v),
          itemBuilder: (_, i) => Stack(fit: StackFit.expand, children: [
            Image.asset(_slides[i].image, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: const Color(0xFF151515))),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x66000000), Color(0x00000000), Color(0xF2000000)],
                  stops: [0, 0.35, 0.9],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 150),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_slides[i].title,
                    style: GoogleFonts.bebasNeue(fontSize: 64, height: 0.95, color: Colors.white)),
                const SizedBox(height: 10),
                Text(_slides[i].sub, style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ]),
            ),
          ]),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: TextButton(
              onPressed: _finish,
              child: const Text('Skip', style: TextStyle(color: Colors.white70)),
            ),
          ),
        ),
        Positioned(
          left: 28, right: 28, bottom: 40,
          child: Row(children: [
            Row(children: [
              for (var d = 0; d < _slides.length; d++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(right: 6),
                  height: 6, width: d == _i ? 26 : 6,
                  decoration: BoxDecoration(
                    color: d == _i ? _orange : Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ]),
            const Spacer(),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: _orange, foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                onPressed: last
                    ? _finish
                    : () => _page.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut),
                child: Text(last ? 'GET STARTED' : 'NEXT',
                    style: GoogleFonts.bebasNeue(fontSize: 20, letterSpacing: 1)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}