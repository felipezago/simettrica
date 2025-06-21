import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/ambassador_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/data/services/user_service.dart';

class AmbassadorProvider extends BaseProvider {
  final AmbassadorService _ambassadorService = AmbassadorService();
  final UserService _userService = UserService();
  List<Ambassador>? _ambassadors;
  List<Ambassador>? _filteredAmbassadors;
  bool _hasAccount = false;
  int _referredUsers = 0;

  List<Ambassador>? get ambassadors => _ambassadors;
  List<Ambassador>? get filteredAmbassadors => _filteredAmbassadors;
  bool get hasAcccount => _hasAccount;
  int get referredUsers => _referredUsers;

  Future<void> loadAmbassadors() async {
    setLoadingState(LoadingState.loading);

    try {
      _ambassadors = await _ambassadorService.get();
      _filteredAmbassadors = _ambassadors;
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  Future<Ambassador?> getByEmail(String email) async {
    setLoadingState(LoadingState.loading);

    Ambassador? amb;
    try {
      amb = await _ambassadorService.findAmbassadorByEmail(email);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }

    return amb;
  }

  Future<Ambassador?> getByIndicationCode(String code) async {
    setLoadingState(LoadingState.loading);

    Ambassador? amb;
    try {
      amb = await _ambassadorService.findByCode(code);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }

    return amb;
  }

  Future<String?> createOrUpdate(Ambassador ambassador) async {
    setLoadingState(LoadingState.loading);

    String? response;
    try {
      response = await _ambassadorService.createOrUpdate(ambassador);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }

    return response;
  }

  Future<void> delete(String uid) async {
    setLoadingState(LoadingState.loading);

    try {
      await _ambassadorService.delete(uid);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  void searchCustomers(String query) {
    if (query.isEmpty) {
      _filteredAmbassadors = _ambassadors;
    } else {
      _filteredAmbassadors = _ambassadors
          ?.where((ambassador) =>
              ambassador.email.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<void> lookForAccount(String email) async {
    setLoadingState(LoadingState.loading);

    try {
      _hasAccount = await _ambassadorService.accountExists(email);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  Future<void> setupAmbassador(String? email) async {
    if (email == null) return;

    Ambassador? amb = await _ambassadorService.findAmbassadorByEmail(email);
    if (amb == null || _userService.currentUser == null) return;

    await _userService.currentUser!.reload();
    final UserProfile user = await _userService.getUserDetails();

    if (user.permission != Permission.admin) {
      _userService.updateUser(user.copyWith(permission: Permission.ambassador));
    }
  }

  Future<void> countUsersWithIndicationCode(String code) async {
    setLoadingState(LoadingState.loading);

    try {
      _referredUsers = await _ambassadorService.getReferredUsersCount(code);
      setLoadingState(LoadingState.loaded);
    } catch (e) {
      setLoadingState(LoadingState.error);
    }
  }

  void reset() {
    _ambassadors = null;
    _filteredAmbassadors = null;
    notifyListeners();
  }
}
