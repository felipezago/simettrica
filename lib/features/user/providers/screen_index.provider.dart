import 'package:flutter/cupertino.dart';
import 'package:simettrica/core/enums/screen_index.dart';

class ScreenIndexProvider extends ChangeNotifier {
  ScreenIndex _currentIndex = ScreenIndex.home;

  ScreenIndex get currentIndex => _currentIndex;

  updateIndex(ScreenIndex index) {
    _currentIndex = index;
    notifyListeners();
  }

  void reset() {
    _currentIndex = ScreenIndex.home;
    notifyListeners();
  }
}
