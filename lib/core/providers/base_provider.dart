import 'package:flutter/material.dart';
import 'package:simettrica/core/enums/loading_state.dart';

class BaseProvider extends ChangeNotifier {
  LoadingState _state = LoadingState.initial;
  LoadingState get state => _state;

  void setLoadingState(LoadingState state) {
    _state = state;
    notifyListeners();
  }
}
