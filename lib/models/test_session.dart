enum CalibrationPhase { distance, fontTest, done }

class TestSession {
  double lo = 8.0;
  double hi = 72.0;
  double _mid = 40.0;
  
  double get currentFontSize => _mid;
  bool isDone = false;
  int round = 1;

  TestSession() {
    _recalcMid();
  }

  void _recalcMid() {
    _mid = (lo + hi) / 2.0;
  }

  void userCanRead() {
    hi = _mid - 1.0;
    _advance();
  }

  void userCannotRead() {
    lo = _mid + 1.0;
    _advance();
  }

  void _advance() {
    if (lo > hi) {
      isDone = true;
      _mid = lo; // Minimum readable size is at least the lower bound
    } else {
      _recalcMid();
      round++;
    }
  }
}
