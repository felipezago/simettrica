import 'package:flutter/cupertino.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/model/user_device.dart';
import 'package:simettrica/data/services/daily_usage_service.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';

class UserProvider extends BaseProvider {
  UserProfile? _user;
  int _qtyUsed = 0;
  bool _isPremium = false;
  List<UserDevice> _availableDevices = [];
  final UserService _userService = UserService();
  final DailyUsageService _usageService = DailyUsageService();

  UserProfile? get user => _user;
  bool get isRegularUser => user?.permission == Permission.regular;
  int get qtyUsed => _qtyUsed;
  int get maxUsage => _usageService.maxUsageLimit;
  int get remainingAttempts => _usageService.maxUsageLimit - qtyUsed;
  List<UserDevice> get availableDevices => _availableDevices;
  bool get isPremium => _isPremium;

  Future<void> refreshUser() async {
    // Evitar múltiplas chamadas simultâneas
    if (state == LoadingState.loading) {
      return;
    }

    setLoadingState(LoadingState.loading);

    try {
      // Verificar se há usuário autenticado
      if (_userService.currentUser == null) {
        _user = null;
        setLoadingState(LoadingState.loaded);
        return;
      }

      await _userService.currentUser?.reload();

      // Tentar buscar dados do usuário com retry limitado
      int retryCount = 0;
      const maxRetries = 2; // Reduzir tentativas

      while (retryCount < maxRetries) {
        try {
          _user = await _userService.getUserDetails();
          break; // Sucesso, sair do loop
        } catch (e) {
          retryCount++;
          if (retryCount >= maxRetries) {
            debugPrint(
                "Falha ao buscar dados do usuário após $maxRetries tentativas: $e");
            // Se não conseguir buscar os dados, pelo menos manter o usuário básico
            _user = UserProfile(
              uid: _userService.currentUser!.uid,
              name: _userService.currentUser!.displayName ?? "Usuário",
              email: _userService.currentUser!.email ?? "",
              preferredLang: Locale('pt', 'BR'),
            );
            break;
          } else {
            await Future.delayed(Duration(milliseconds: 500)); // Reduzir delay
          }
        }
      }
    } catch (e) {
      debugPrint("Erro geral ao atualizar usuário: $e");
      // Em caso de erro, verificar se ainda há usuário autenticado
      if (_userService.currentUser != null) {
        _user = UserProfile(
          uid: _userService.currentUser!.uid,
          name: _userService.currentUser!.displayName ?? "Usuário",
          email: _userService.currentUser!.email ?? "",
          preferredLang: Locale('pt', 'BR'),
        );
      } else {
        _user = null;
      }
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  Future<String?> register({
    required String email,
    required String name,
    required String password,
    required Locale preferredLang,
    String? indicationCode,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.registerUser(
      email: email,
      name: name,
      password: password,
      preferredLang: preferredLang,
      indicationCode: indicationCode,
    );
    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.loginUser(
      email: email,
      password: password,
    );

    if (response == null) {
      await refreshUser();
      if (user != null && user!.email != email) {
        update(user!.copyWith(email: email));
      }
    }

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> update(UserProfile profile) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.updateUser(profile);

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> updateEmail({
    required String email,
    required String password,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.changeUserEmail(
      email: email,
      password: password,
    );

    if (user != null) {
      await _userService.updateUser(user!.copyWith(email: email));
    }

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> deleteCurrentUser({required String password}) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.deleteCurrentUser(password: password);

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> resetPassword({required String email}) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.resetPassword(email: email);

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<void> signOut() async {
    setLoadingState(LoadingState.loading);

    try {
      // Primeiro limpa os dados locais
      reset();

      // Executa o logout do Firebase
      await _userService.signOut();

      // Aguarda um pouco para garantir que o Firebase processou o logout
      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e) {
      // Em caso de erro, ainda assim limpa os dados locais
      reset();
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  Future<void> getQtyUsed() async {
    setLoadingState(LoadingState.loading);
    _qtyUsed = await _usageService.getUsageCount();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> updateQty(int amount) async {
    setLoadingState(LoadingState.loading);
    _qtyUsed = await _usageService.updateUsage(amount: amount);
    setLoadingState(LoadingState.loaded);
  }

  Future<bool> isRewarded() async {
    return await _usageService.isRewarded();
  }

  Future<bool> canUse() async {
    return !isRegularUser || await _usageService.canUse();
  }

  void setRewarded() {
    _usageService.setRewarded();
    notifyListeners();
  }

  Future<void> fetchAvailableDevices() async {
    setLoadingState(LoadingState.loading);
    _availableDevices = await _userService.getAvailableDevices();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> setCurrentDevice() async {
    setLoadingState(LoadingState.loading);
    await _userService.saveDevice();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> checkUserPermission() async {
    await Purchases.invalidateCustomerInfoCache();
    final CustomerInfo customerInfo = await Purchases.getCustomerInfo();
    _isPremium = !isRegularUser || customerInfo.entitlements.active.isNotEmpty;
  }

  void reset() {
    _user = null;
    notifyListeners();
  }
}
