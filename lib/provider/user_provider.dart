import 'package:flutter/cupertino.dart';
import 'package:symface/model/user.dart';
import 'package:symface/services/auth_service.dart';
import 'package:symface/widgets/utils.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _user;
  LoadingState _state = LoadingState.initial;
  final AuthService _authService = AuthService();

  LoadingState get state => _state;

  UserProfile? get user => _user;

  refreshUser() async {
    _state = LoadingState.loading;
    UserProfile user = await _authService.getUserDetails();
    _user = user;
    _state = LoadingState.loaded;
    notifyListeners();
  }
}
