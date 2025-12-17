import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'repositories/repositories.dart';

/// Service locator for dependency injection.
/// Provides singleton instances of repositories and services.
class Locator {
  static final Locator _instance = Locator._internal();
  factory Locator() => _instance;
  Locator._internal();

  // Services
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();

  // Repositories (lazy initialization)
  AuthRepository? _authRepository;
  JobRepository? _jobRepository;
  InventoryRepository? _inventoryRepository;
  CashbookRepository? _cashbookRepository;
  ProfileRepository? _profileRepository;

  // Service getters
  StorageService get storage => _storage;
  ApiService get api => _api;

  // Repository getters
  AuthRepository get authRepository {
    _authRepository ??= AuthRepository(api: _api);
    return _authRepository!;
  }

  JobRepository get jobRepository {
    _jobRepository ??= JobRepository(storage: _storage, api: _api);
    return _jobRepository!;
  }

  InventoryRepository get inventoryRepository {
    _inventoryRepository ??= InventoryRepository(storage: _storage, api: _api);
    return _inventoryRepository!;
  }

  CashbookRepository get cashbookRepository {
    _cashbookRepository ??= CashbookRepository(storage: _storage);
    return _cashbookRepository!;
  }

  ProfileRepository get profileRepository {
    _profileRepository ??= ProfileRepository(storage: _storage, api: _api);
    return _profileRepository!;
  }

  /// Initialize all services
  Future<void> init() async {
    await _storage.init();
    await _api.init();
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _api.isAuthenticated;
}

/// Global locator instance for easy access
final locator = Locator();
