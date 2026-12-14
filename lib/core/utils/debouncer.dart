import 'dart:async';
import 'dart:ui';

/// Debounces rapid text-input changes for <100ms SQLite search responsiveness.
class Debouncer {
  Debouncer({this.milliseconds = 180});

  final int milliseconds;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

