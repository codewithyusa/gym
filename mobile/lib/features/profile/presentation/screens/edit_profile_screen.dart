import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

/// Saves locally with shared_preferences.
/// Keys: profile_name, profile_height, profile_weight, profile_goal
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  int _goal = 4;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _name.text = p.getString('profile_name') ?? '';
    _height.text = p.getString('profile_height') ?? '';
    _weight.text = p.getString('profile_weight') ?? '';
    _goal = p.getInt('profile_goal') ?? 4;
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('profile_name', _name.text.trim());
    await p.setString('profile_height', _height.text.trim());
    await p.setString('profile_weight', _weight.text.trim());
    await p.setInt('profile_goal', _goal);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, {String? suffix}) => InputDecoration(
        labelText: label,
        suffixText: suffix,
        labelStyle: const TextStyle(color: Colors.white54),
        suffixStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: _surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _orange, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      );

  String? _optionalNumber(String? v, double min, double max) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    if (n == null || n < min || n > max) return 'Enter a valid number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Edit profile'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _orange))
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: Container(
                        width: 88,
                        height: 88,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1C1C1F),
                          border: Border.all(color: _orange, width: 2),
                        ),
                        child: Text(
                          _name.text.trim().isEmpty
                              ? '?'
                              : _name.text.trim()[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _name,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: _orange,
                      textCapitalization: TextCapitalization.words,
                      decoration: _dec('Full name'),
                      onChanged: (_) => setState(() {}),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Name is too short'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _height,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: _orange,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Height', suffix: 'cm'),
                      validator: (v) => _optionalNumber(v, 80, 250),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _weight,
                      style: const TextStyle(color: Colors.white),
                      cursorColor: _orange,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: _dec('Weight', suffix: 'kg'),
                      validator: (v) => _optionalNumber(v, 25, 400),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      initialValue: _goal,
                      dropdownColor: const Color(0xFF1C1C1F),
                      iconEnabledColor: Colors.white54,
                      style: const TextStyle(color: Colors.white),
                      decoration: _dec('Weekly workout goal'),
                      items: [
                        for (var i = 1; i <= 7; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text('$i days / week'),
                          ),
                      ],
                      onChanged: (v) => setState(() => _goal = v ?? 4),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _orange,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'SAVE',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}