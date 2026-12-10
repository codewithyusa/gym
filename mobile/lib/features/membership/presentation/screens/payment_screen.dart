import 'package:flutter/material.dart';

const _orange = Color(0xFFFF6A00);

class PaymentScreen extends StatefulWidget {
  final String planName;
  final int priceEtb;
  const PaymentScreen({super.key, required this.planName, required this.priceEtb});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'Telebirr';
  final _phone = TextEditingController();
  bool _paying = false;

  Future<void> _pay() async {
    if (_method != 'Card' && _phone.text.trim().length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number')),
      );
      return;
    }
    setState(() => _paying = true);
    await Future.delayed(const Duration(seconds: 2)); // demo
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: const Text('Payment')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF151515),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.planName,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                Text('${widget.priceEtb} ETB',
                    style: const TextStyle(
                        color: _orange, fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          for (final m in ['Telebirr', 'Chapa', 'Card'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => setState(() => _method = m),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: _method == m ? _orange : Colors.white24),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Icon(
                      _method == m
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _method == m ? _orange : Colors.white54,
                    ),
                    const SizedBox(width: 12),
                    Text(m, style: const TextStyle(color: Colors.white)),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 10),
          if (_method != 'Card')
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: '$_method phone number',
                labelStyle: const TextStyle(color: Colors.white54),
                enabledBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: Colors.white24),
                    borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: _orange),
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          else
            const Text('Demo mode: no card details needed.',
                style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 28),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _paying ? null : _pay,
              child: _paying
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.black))
                  : Text('Pay ${widget.priceEtb} ETB'),
            ),
          ),
        ],
      ),
    );
  }
}