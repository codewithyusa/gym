import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/providers/dio_provider.dart';

const _orange = Color(0xFFFF6B00);

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final _controller = MobileScannerController();
  final _manual = TextEditingController();
  static final _idRe = RegExp(r'YG\d{6}');

  bool _locked = false;
  String? _checkedIn;
  List<String> _log = [];

  @override
  void initState() {
    super.initState();
    _loadLog();
  }

  @override
  void dispose() {
    _controller.dispose();
    _manual.dispose();
    super.dispose();
  }

  Future<void> _loadLog() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _log = p.getStringList('checkins') ?? []);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 6)),
    );
  }

  Future<void> _process(String raw) async {
    if (_locked) return;
    _locked = true;
    final match = _idRe.firstMatch(raw.toUpperCase());
    if (match == null) {
      _toast('Invalid QR code');
      await Future.delayed(const Duration(seconds: 2));
      _locked = false;
      return;
    }
    final id = match.group(0)!;
    String label = id;
    try {
      final res = await ref
          .read(dioProvider)
          .post('/checkins', data: {'memberId': id});
      final d = res.data['data'];
      label = '${d['name']} ($id)';
    } on DioException catch (e) {
      _toast('Server: ${e.response?.statusCode} ${e.response?.data ?? e.message}');
    } catch (e) {
      _toast('Error: $e');
    }
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('checkins') ?? [];
    list.insert(0, '$id|${DateTime.now().toIso8601String()}');
    await p.setStringList('checkins', list.take(30).toList());
    if (!mounted) return;
    setState(() {
      _checkedIn = label;
      _log = list.take(30).toList();
    });
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _checkedIn = null);
    _locked = false;
  }

  String _fmt(String entry) {
    final parts = entry.split('|');
    final t = DateTime.tryParse(parts.length > 1 ? parts[1] : '');
    if (t == null) return parts.first;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${parts.first}  ·  ${two(t.day)}/${two(t.month)}  ${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check-in scanner')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 280,
              child: MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  final v = capture.barcodes.isNotEmpty
                      ? capture.barcodes.first.rawValue
                      : null;
                  if (v != null) _process(v);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_checkedIn != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _orange.withValues(alpha: 0.15),
                border: Border.all(color: _orange),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: _orange),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Checked in: $_checkedIn',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          else
            const Text(
              'Point the camera at a member QR code',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manual,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    hintText: 'Or type member ID (YG123456)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _orange),
                onPressed: () {
                  _process(_manual.text.trim());
                  _manual.clear();
                },
                child: const Text('Check in'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent check-ins',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (_log.isEmpty)
            const Text('None yet')
          else
            ..._log.take(8).map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(_fmt(e)),
                  ),
                ),
        ],
      ),
    );
  }
}