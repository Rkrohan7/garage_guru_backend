import '../core/base/base_view_model.dart';
import '../core/locator.dart';

/// ViewModel for authentication screens (Login/Signup).
class AuthViewModel extends BaseViewModel {
  final _authRepo = locator.authRepository;

  String? _authError;

  String? get authError => _authError;
  bool get isAuthenticated => _authRepo.isAuthenticated;

  @override
  Future<void> init() async {
    await _authRepo.init();
  }

  Future<bool> login({required String email, required String password}) async {
    _authError = null;
    notifyListeners();

    final result = await runBusyFuture(() async {
      await _authRepo.login(email: email, password: password);
      return true;
    });

    if (result == null) {
      _authError = error;
    }

    return result ?? false;
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    _authError = null;
    notifyListeners();

    final result = await runBusyFuture(() async {
      await _authRepo.signup(name: name, email: email, password: password);
      // Auto login after signup
      await _authRepo.login(email: email, password: password);
      return true;
    });

    if (result == null) {
      _authError = error;
    }

    return result ?? false;
  }

  Future<void> logout() async {
    await _authRepo.logout();
    notifyListeners();
  }

  @override
  void clearError() {
    _authError = null;
    super.clearError();
  }
}
