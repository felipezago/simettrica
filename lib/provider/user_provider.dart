import 'package:flutter/cupertino.dart';
import 'package:simettrica/model/user.dart';
import 'package:simettrica/services/user_service.dart';
import 'package:simettrica/widgets/utils.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _user;
  LoadingState _state = LoadingState.initial;
  final UserService _userService = UserService();

  LoadingState get state => _state;
  UserProfile? get user => _user;

  Future<void> refreshUser() async {
    _state = LoadingState.loading;

    await _userService.currentUser?.reload();
    _user = await _userService.getUserDetails();

    _state = LoadingState.loaded;
    notifyListeners();
  }

  Future<String?> register({
    required String email,
    required String name,
    required String password,
    required Locale preferredLang,
  }) async {
    _state = LoadingState.loading;
    String? response = await _userService.registerUser(
      email: email,
      name: name,
      password: password,
      preferredLang: preferredLang,
    );

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _state = LoadingState.loading;
    String? response = await _userService.loginUser(
      email: email,
      password: password,
    );

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<String?> update(UserProfile profile) async {
    _state = LoadingState.loading;
    String? response = await _userService.updateUser(profile);

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<String?> updateEmail({
    required String email,
    required String password,
  }) async {
    _state = LoadingState.loading;
    String? response = await _userService.changeUserEmail(
      email: email,
      password: password,
    );

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<String?> deleteCurrentUser({required String password}) async {
    _state = LoadingState.loading;
    String? response = await _userService.deleteCurrentUser(password: password);

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<void> signOut() async {
    _state = LoadingState.loading;
    await _userService.signOut();
    _state = LoadingState.loaded;
  }

  void reset() {
    _user = null;
    notifyListeners();
  }
}
