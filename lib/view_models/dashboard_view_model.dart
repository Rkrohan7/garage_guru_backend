import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';
import '../models/api_models.dart';

/// ViewModel for the Dashboard screen.
/// Handles all business logic for dashboard data.
class DashboardViewModel extends BaseViewModel {
  final _jobRepo = locator.jobRepository;
  final _inventoryRepo = locator.inventoryRepository;
  final _cashbookRepo = locator.cashbookRepository;
  final _profileRepo = locator.profileRepository;

  // State
  GarageProfile _profile = GarageProfile();
  List<Job> _localJobs = [];
  List<ApiJobCard> _apiJobs = [];
  List<InventoryItem> _localInventory = [];
  List<ApiSparePart> _spareParts = [];
  List<ApiLube> _lubes = [];
  List<CashbookEntry> _cashbook = [];

  // Getters
  bool get useApi => locator.isAuthenticated;
  GarageProfile get profile => _profile;

  // Job counts - API uses: PENDING, IN_PROGRESS, COMPLETED
  int get pendingCount => useApi
      ? _apiJobs.where((j) => j.status.toUpperCase() == 'PENDING').length
      : _localJobs.where((j) => j.status == JobStatus.pending).length;

  int get inProgressCount => useApi
      ? _apiJobs.where((j) => j.status.toUpperCase() == 'IN_PROGRESS').length
      : _localJobs.where((j) => j.status == JobStatus.inProgress).length;

  int get completedCount => useApi
      ? _apiJobs.where((j) => j.status.toUpperCase() == 'COMPLETED').length
      : _localJobs.where((j) => j.status == JobStatus.completed).length;

  // Legacy aliases
  int get activeCount => inProgressCount;
  int get closedCount => completedCount;

  // Recent jobs
  List<Job> get recentLocalJobs => _localJobs.take(5).toList();
  List<ApiJobCard> get recentApiJobs => _apiJobs.take(5).toList();

  // Jobs by status - API
  List<ApiJobCard> get pendingApiJobs =>
      _apiJobs.where((j) => j.status.toUpperCase() == 'PENDING').toList();
  List<ApiJobCard> get inProgressApiJobs =>
      _apiJobs.where((j) => j.status.toUpperCase() == 'IN_PROGRESS').toList();
  List<ApiJobCard> get completedApiJobs =>
      _apiJobs.where((j) => j.status.toUpperCase() == 'COMPLETED').toList();

  // Jobs by status - Local
  List<Job> get pendingLocalJobs =>
      _localJobs.where((j) => j.status == JobStatus.pending).toList();
  List<Job> get inProgressLocalJobs =>
      _localJobs.where((j) => j.status == JobStatus.inProgress).toList();
  List<Job> get completedLocalJobs =>
      _localJobs.where((j) => j.status == JobStatus.completed).toList();

  // Low stock items
  List<dynamic> get lowStockItems {
    if (useApi) {
      final List<dynamic> items = [];
      items.addAll(_spareParts.where((s) => s.isLowStock));
      items.addAll(_lubes.where((l) => l.isLowStock));
      return items;
    } else {
      return _localInventory.where((i) => i.isLowStock).toList();
    }
  }

  // Financial data
  double get totalCreditThisMonth {
    final now = DateTime.now();
    return _cashbook
        .where(
          (e) =>
              e.type == CashbookEntryType.credit &&
              e.date.month == now.month &&
              e.date.year == now.year,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get totalDebitThisMonth {
    final now = DateTime.now();
    return _cashbook
        .where(
          (e) =>
              e.type == CashbookEntryType.debit &&
              e.date.month == now.month &&
              e.date.year == now.year,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get netBalanceThisMonth => totalCreditThisMonth - totalDebitThisMonth;

  @override
  Future<void> init() async {
    await loadData();
  }

  @override
  Future<void> refresh() async {
    await loadData();
  }

  Future<void> loadData() async {
    await runBusyFuture(() async {
      // Load profile
      if (useApi) {
        final garage = await _profileRepo.getApiGarage();
        if (garage != null) {
          _profile = GarageProfile(
            shopName: garage.name.isNotEmpty ? garage.name : 'My Garage',
            address: garage.address,
            phone: garage.phone,
            email: garage.email,
            logoUrl: garage.logoUrl,
            gstNumber: garage.gstNumber,
            termsAndConditions: garage.termsAndConditions,
            invoicePrefix: garage.invoicePrefix ?? 'GG',
          );
        }
        // Load API data
        _apiJobs = await _jobRepo.getApiJobs();
        _spareParts = await _inventoryRepo.getApiSpareParts();
        _lubes = await _inventoryRepo.getApiLubes();
      } else {
        _profile = await _profileRepo.getLocalProfile();
        _localJobs = await _jobRepo.getLocalJobs();
        _localInventory = await _inventoryRepo.getLocalInventory();
      }

      // Load cashbook (always local for now)
      _cashbook = await _cashbookRepo.getCashbook();
    });
  }
}
