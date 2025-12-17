import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';
import '../models/api_models.dart';
import '../providers/app_state.dart';

/// ViewModel for the Job List screen.
class JobListViewModel extends BaseViewModel {
  final _jobRepo = locator.jobRepository;
  AppState? _appState;

  // State
  List<Job> _localJobs = [];
  String _searchQuery = '';
  final JobStatus? _filterStatus;

  // Constructor
  JobListViewModel({JobStatus? filterStatus}) : _filterStatus = filterStatus;

  // Set AppState reference to listen for changes
  void setAppState(AppState appState) {
    if (_appState != null) {
      _appState!.removeListener(_onAppStateChanged);
    }
    _appState = appState;
    _appState!.addListener(_onAppStateChanged);
  }

  void _onAppStateChanged() {
    notifyListeners();
  }

  // Getters
  bool get useApi => locator.isAuthenticated;
  String get searchQuery => _searchQuery;

  // Get API jobs directly from AppState
  List<ApiJobCard> get _apiJobs => _appState?.jobCards ?? [];

  // Local jobs filtered - uses new status: pending, inProgress, completed
  List<Job> get allLocalJobs => _filterJobs(_localJobs);
  List<Job> get pendingLocalJobs =>
      _filterJobs(_localJobs.where((j) => j.status == JobStatus.pending).toList());
  List<Job> get inProgressLocalJobs =>
      _filterJobs(_localJobs.where((j) => j.status == JobStatus.inProgress).toList());
  List<Job> get completedLocalJobs =>
      _filterJobs(_localJobs.where((j) => j.status == JobStatus.completed).toList());

  // API jobs filtered - uses status: PENDING, IN_PROGRESS, COMPLETED
  List<ApiJobCard> get allApiJobs => _filterApiJobs(_apiJobs);
  List<ApiJobCard> get pendingApiJobs =>
      _filterApiJobs(_apiJobs.where((j) => j.status.toUpperCase() == 'PENDING').toList());
  List<ApiJobCard> get inProgressApiJobs =>
      _filterApiJobs(_apiJobs.where((j) => j.status.toUpperCase() == 'IN_PROGRESS').toList());
  List<ApiJobCard> get completedApiJobs =>
      _filterApiJobs(_apiJobs.where((j) => j.status.toUpperCase() == 'COMPLETED').toList());

  // Get initial tab index based on filter status
  // API uses: PENDING (0), IN_PROGRESS (1), COMPLETED (2)
  int get initialTabIndex {
    if (_filterStatus == null) return 0;
    switch (_filterStatus) {
      case JobStatus.pending:
        return 1;
      case JobStatus.inProgress:
        return 2;
      case JobStatus.completed:
        return 3;
    }
  }

  @override
  Future<void> init() async {
    await loadJobs();
  }

  @override
  Future<void> refresh() async {
    await loadJobs();
  }

  Future<void> loadJobs() async {
    await runBusyFuture(() async {
      if (useApi) {
        // API jobs are now loaded from AppState, just trigger refresh
        await _appState?.refreshJobCards();
      } else {
        _localJobs = await _jobRepo.getLocalJobs();
      }
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  List<Job> _filterJobs(List<Job> jobs) {
    if (_searchQuery.isEmpty) return jobs;
    final q = _searchQuery.toLowerCase();
    return jobs.where((job) {
      return job.customerName.toLowerCase().contains(q) ||
          job.vehicleNumber.toLowerCase().contains(q) ||
          job.jobNumber.toLowerCase().contains(q) ||
          (job.customerPhone?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<ApiJobCard> _filterApiJobs(List<ApiJobCard> jobs) {
    if (_searchQuery.isEmpty) return jobs;
    final q = _searchQuery.toLowerCase();
    return jobs.where((job) {
      return (job.customerName?.toLowerCase().contains(q) ?? false) ||
          job.vehicleNumber.toLowerCase().contains(q) ||
          (job.jobNumber?.toLowerCase().contains(q) ?? false) ||
          (job.customerPhone?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  void dispose() {
    _appState?.removeListener(_onAppStateChanged);
    super.dispose();
  }
}
