import '../../services/api_service.dart';

/// Repository for authentication operations.
class AuthRepository {
  final ApiService _api;

  AuthRepository({required ApiService api}) : _api = api;

  bool get isAuthenticated => _api.isAuthenticated;
  String? get garageId => _api.garageId;

  Future<void> init() async {
    await _api.init();
  }

  Future<bool> login({required String email, required String password}) async {
    await _api.login(email: email, password: password);
    return true;
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    await _api.signup(name: name, email: email, password: password);
    return true;
  }

  Future<void> logout() async {
    await _api.clearAuth();
  }
}
