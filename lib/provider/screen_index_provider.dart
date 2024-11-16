import 'package:flutter/cupertino.dart';
import 'package:simettrica/pages/root.page.dart';

class ScreenIndexProvider extends ChangeNotifier {
  ScreenIndex _currentIndex = ScreenIndex.home;

  ScreenIndex get currentIndex => _currentIndex;

  updateIndex(ScreenIndex index) async {
    _currentIndex = index;
    notifyListeners();
  }

  void reset() {
    _currentIndex = ScreenIndex.home;
    notifyListeners();
  }
}
