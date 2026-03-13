import 'package:flutter/foundation.dart';
import '../models/test_session.dart';

class TextTestViewModel extends ChangeNotifier {
  late TestSession _session;

  TextTestViewModel() {
    startNewSession();
  }

  void startNewSession() {
    _session = TestSession();
    notifyListeners();
  }

  double get currentFontSize => _session.currentFontSize;
  bool get isDone => _session.isDone;
  int get round => _session.round;
  
  // A rough estimate of maximum rounds for a binary search from 8 to 72 is ~6-7
  int get estimatedTotalRounds => 6; 

  double get minimumReadableFontSize {
    if (!isDone) throw StateError("Test is not yet complete.");
    return _session.currentFontSize;
  }

  void answerYes() {
    if (isDone) return;
    _session.userCanRead();
    notifyListeners();
  }

  void answerNo() {
    if (isDone) return;
    _session.userCannotRead();
    notifyListeners();
  }
}
