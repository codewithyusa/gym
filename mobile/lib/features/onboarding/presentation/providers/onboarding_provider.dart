import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError('Override in bootstrap'),
);

class SeenOnboarding extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPrefsProvider).getBool('seenOnboarding') ?? false;

  Future<void> markSeen() async {
    await ref.read(sharedPrefsProvider).setBool('seenOnboarding', true);
    state = true;
  }
}

final seenOnboardingProvider =
    NotifierProvider<SeenOnboarding, bool>(SeenOnboarding.new);