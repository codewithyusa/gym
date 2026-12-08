import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/notification_service.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _workout = true;
  bool _streak = true;
  bool _weekly = false;
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _workout = p.getBool('notif_workout') ?? true;
      _streak = p.getBool('notif_streak') ?? true;
      _weekly = p.getBool('notif_weekly') ?? false;
      _time = TimeOfDay(
        hour: p.getInt('notif_hour') ?? 18,
        minute: p.getInt('notif_minute') ?? 0,
      );
      _loaded = true;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);
  }

  Future<void> _apply({bool ask = false}) async {
    final svc = NotificationService.instance;
    if (ask) await svc.requestPermission();
    await svc.rescheduleAll();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _orange,
            surface: Color(0xFF1A1A1A),
          ),
        ),
        child: child!,
      ),
    );
    if (t == null) return;
    setState(() => _time = t);
    final p = await SharedPreferences.getInstance();
    await p.setInt('notif_hour', t.hour);
    await p.setInt('notif_minute', t.minute);
    await _apply();
  }

  Future<void> _sendTest() async {
    final svc = NotificationService.instance;
    await svc.requestPermission();
    await svc.showTest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Notifications'),
        centerTitle: true,
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator(color: _orange))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'REMINDERS',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                _SwitchRow(
                  icon: Icons.fitness_center_rounded,
                  title: 'Workout reminders',
                  subtitle: 'A daily nudge to train',
                  value: _workout,
                  onChanged: (v) async {
                    setState(() => _workout = v);
                    await _saveBool('notif_workout', v);
                    await _apply(ask: v);
                  },
                ),
                if (_workout)
                  _TimeRow(
                    time: _time.format(context),
                    onTap: _pickTime,
                  ),
                _SwitchRow(
                  icon: Icons.local_fire_department_rounded,
                  title: 'Streak alerts',
                  subtitle: "Don't lose your streak",
                  value: _streak,
                  onChanged: (v) async {
                    setState(() => _streak = v);
                    await _saveBool('notif_streak', v);
                    await _apply(ask: v);
                  },
                ),
                _SwitchRow(
                  icon: Icons.bar_chart_rounded,
                  title: 'Weekly summary',
                  subtitle: 'Your week in numbers, every Sunday',
                  value: _weekly,
                  onChanged: (v) async {
                    setState(() => _weekly = v);
                    await _saveBool('notif_weekly', v);
                    await _apply(ask: v);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _sendTest,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Send test notification'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Settings are saved on this device.',
                  style: TextStyle(
                      color: Colors.white38, fontSize: 13, height: 1.4),
                ),
              ],
            ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _line),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: _orange,
              ),
            ],
          ),
        ),
      );
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.time, required this.onTap});

  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _line),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded,
                      color: Colors.white70, size: 20),
                  const SizedBox(width: 12),
                  const Text('Reminder time',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(time,
                      style: const TextStyle(
                          color: _orange, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      );
}