import '../core/base/base_view_model.dart';
import '../core/locator.dart';

/// Global ViewModel for app-wide state management.
/// Manages authentication state and global loading state.
class AppViewModel extends BaseViewModel {
  bool _useApi = false;

  bool get useApi => _useApi;
  bool get isAuthenticated => locator.isAuthenticated;
  bool get showLogin => _useApi && !isAuthenticated;

  @override
  Future<void> init() async {
    setLoading(true);
    try {
      await locator.init();
    } catch (e) {
      setError(e.toString());
    }
    setLoading(false);
  }

  void setUseApi(bool value) {
    _useApi = value;
    notifyListeners();
  }

  Future<void> onAuthenticationChanged() async {
    notifyListeners();
  }
}
