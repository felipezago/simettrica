import 'package:flutter/cupertino.dart';
import 'package:symface/model/user.dart';
import 'package:symface/resources/auth_methods.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _user;
  final AuthMethods _authMethods = AuthMethods();

  UserProfile? get getUser => _user;

  refreshUser() async {
    UserProfile user = await _authMethods.getUserDetails();
    _user = user;
    notifyListeners();
  }
}
