import 'package:flutter/cupertino.dart';
import 'package:simettrica/model/user.dart';
import 'package:simettrica/services/daily_usage_service.dart';
import 'package:simettrica/services/user_service.dart';
import 'package:simettrica/tools/misc.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _user;
  LoadingState _state = LoadingState.initial;
  int _qtyUsed = 0;
  final UserService _userService = UserService();
  final DailyUsageService _usageService = DailyUsageService();

  LoadingState get state => _state;
  UserProfile? get user => _user;
  int get qtyUsed => _qtyUsed;
  int get maxUsage => _usageService.maxUsageLimit;
  int get remainingAttempts => _usageService.maxUsageLimit - qtyUsed;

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

  Future<String?> resetPassword({required String email}) async {
    _state = LoadingState.loading;
    String? response = await _userService.resetPassword(email: email);

    _state = LoadingState.loaded;
    notifyListeners();
    return response;
  }

  Future<void> signOut() async {
    reset();
    _state = LoadingState.loading;
    await _userService.signOut();
    _state = LoadingState.loaded;
  }

  Future<void> getQtyUsed() async {
    _state = LoadingState.loading;
    _qtyUsed = await _usageService.getUsageCount();
    _state = LoadingState.loaded;
    notifyListeners();
  }

  Future<void> updateQty(int amount) async {
    _state = LoadingState.loading;
    _qtyUsed = await _usageService.updateUsage(amount: amount);
    _state = LoadingState.loaded;
    notifyListeners();
  }

  Future<bool> isRewarded() async {
    return await _usageService.isRewarded();
  }

  Future<bool> canUse() async {
    return await _usageService.canUse();
  }

  void setRewarded() {
    _usageService.setRewarded();
    notifyListeners();
  }

  void reset() {
    _user = null;
    notifyListeners();
  }
}
