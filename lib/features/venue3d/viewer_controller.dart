import 'package:flutter/foundation.dart';

/// Lets the screen around the viewer switch it into first-person view.
class VenueViewerController extends ChangeNotifier {
  String? _povTableId;

  String? get povTableId => _povTableId;
  bool get inPov => _povTableId != null;

  void enterPov(String tableId) {
    _povTableId = tableId;
    notifyListeners();
  }

  void exitPov() {
    if (_povTableId == null) return;
    _povTableId = null;
    notifyListeners();
  }
}
