import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class RestTimerController extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    ref.onDispose(() => _timer?.cancel());
    return 0;
  }

  void start(int seconds) {
    _timer?.cancel();
    state = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state <= 1) {
        state = 0;
        t.cancel();
      } else {
        state = state - 1;
      }
    });
  }

  void add(int seconds) {
    if (state <= 0) return;
    final next = state + seconds;
    if (next <= 0) {
      skip();
    } else {
      state = next;
    }
  }

  void skip() {
    _timer?.cancel();
    state = 0;
  }
}

final restTimerProvider =
    NotifierProvider<RestTimerController, int>(RestTimerController.new);