import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';

/// ViewModel for the Job Form screen.
class JobFormViewModel extends BaseViewModel {
  final _jobRepo = locator.jobRepository;
  final _profileRepo = locator.profileRepository;

  // Form state
  final Job? editJob;
  bool _isQuickBill;
  VehicleType _vehicleType = VehicleType.twoWheeler;
  FuelLevel? _fuelLevel;
  String? _assignedMechanic;
  JobStatus _initialStatus = JobStatus.pending;

  // Profile data
  GarageProfile _profile = GarageProfile();

  // Constructor
  JobFormViewModel({this.editJob, bool isQuickBill = false}) : _isQuickBill = isQuickBill {
    if (editJob != null) {
      _vehicleType = editJob!.vehicleType;
      _fuelLevel = editJob!.fuelLevel;
      _assignedMechanic = editJob!.assignedMechanic;
      _isQuickBill = editJob!.isQuickBill;
    }
  }

  // Getters
  bool get useApi => locator.isAuthenticated;
  bool get isQuickBill => _isQuickBill;
  VehicleType get vehicleType => _vehicleType;
  FuelLevel? get fuelLevel => _fuelLevel;
  String? get assignedMechanic => _assignedMechanic;
  JobStatus get initialStatus => _initialStatus;
  GarageProfile get profile => _profile;
  List<String> get mechanics => _profile.mechanics;
  bool get isEditing => editJob != null;

  @override
  Future<void> init() async {
    await loadProfile();
  }

  Future<void> loadProfile() async {
    if (useApi) {
      final garage = await _profileRepo.getApiGarage();
      if (garage != null) {
        _profile = GarageProfile(
          shopName: garage.name,
          invoicePrefix: garage.invoicePrefix ?? 'GG',
        );
      }
      // Load team members for mechanics list
      final teamMembers = await _profileRepo.getApiTeamMembers();
      _profile = _profile.copyWith(
        mechanics: teamMembers.map((t) => t.name).toList(),
      );
    } else {
      _profile = await _profileRepo.getLocalProfile();
    }
    notifyListeners();
  }

  void toggleQuickBill() {
    _isQuickBill = !_isQuickBill;
    notifyListeners();
  }

  void setVehicleType(VehicleType type) {
    _vehicleType = type;
    notifyListeners();
  }

  void setFuelLevel(FuelLevel? level) {
    _fuelLevel = level;
    notifyListeners();
  }

  void setAssignedMechanic(String? mechanic) {
    _assignedMechanic = mechanic;
    notifyListeners();
  }

  void setInitialStatus(JobStatus status) {
    _initialStatus = status;
    notifyListeners();
  }

  /// Create a new job and return the job ID
  Future<String?> createJob({
    required String customerName,
    String? customerPhone,
    required String vehicleNumber,
    String? vehicleMake,
    String? vehicleModel,
    int? kmReading,
    String? complaints,
  }) async {
    final result = await runBusyFuture(() async {
      if (useApi) {
        final jobCard = await _jobRepo.createApiJob(
          customerName: customerName.isEmpty ? 'Walk-in' : customerName,
          customerPhone: customerPhone?.isEmpty == true ? null : customerPhone,
          vehicleNumber: vehicleNumber.isEmpty ? 'COUNTER SALE' : vehicleNumber.toUpperCase(),
          vehicleType: _vehicleType.name,
          vehicleMake: vehicleMake?.isEmpty == true ? null : vehicleMake,
          vehicleModel: vehicleModel?.isEmpty == true ? null : vehicleModel,
          kmReading: kmReading,
          fuelLevel: _fuelLevel?.name,
          complaints: complaints?.isEmpty == true ? null : complaints,
          assignedMechanicId: _assignedMechanic,
          isQuickBill: _isQuickBill,
          status: _initialStatus.name,
        );
        return jobCard?.id;
      } else {
        final job = await _jobRepo.createLocalJob(
          jobNumber: _profile.formattedNextJobNumber,
          customerName: customerName.isEmpty ? 'Walk-in' : customerName,
          customerPhone: customerPhone?.isEmpty == true ? null : customerPhone,
          vehicleNumber: vehicleNumber.isEmpty ? 'COUNTER SALE' : vehicleNumber.toUpperCase(),
          vehicleType: _vehicleType,
          vehicleMake: vehicleMake?.isEmpty == true ? null : vehicleMake,
          vehicleModel: vehicleModel?.isEmpty == true ? null : vehicleModel,
          kmReading: kmReading,
          fuelLevel: _fuelLevel,
          complaints: complaints?.isEmpty == true ? null : complaints,
          assignedMechanic: _assignedMechanic,
          isQuickBill: _isQuickBill,
          initialStatus: _initialStatus,
        );
        // Update profile with next job number
        final updatedProfile = _profile.copyWith(nextJobNumber: _profile.nextJobNumber + 1);
        await _profileRepo.updateLocalProfile(updatedProfile);
        return job.id;
      }
    });
    return result;
  }

  /// Update an existing job
  Future<bool> updateJob({
    required String customerName,
    String? customerPhone,
    required String vehicleNumber,
    String? vehicleMake,
    String? vehicleModel,
    int? kmReading,
    String? complaints,
  }) async {
    if (editJob == null) return false;

    final result = await runBusyFuture(() async {
      final updatedJob = editJob!.copyWith(
        customerName: customerName.isEmpty ? 'Walk-in' : customerName,
        customerPhone: customerPhone?.isEmpty == true ? null : customerPhone,
        vehicleNumber: vehicleNumber.isEmpty ? 'COUNTER SALE' : vehicleNumber.toUpperCase(),
        vehicleType: _vehicleType,
        vehicleMake: vehicleMake?.isEmpty == true ? null : vehicleMake,
        vehicleModel: vehicleModel?.isEmpty == true ? null : vehicleModel,
        kmReading: kmReading,
        fuelLevel: _fuelLevel,
        complaints: complaints?.isEmpty == true ? null : complaints,
        assignedMechanic: _assignedMechanic,
        isQuickBill: _isQuickBill,
      );
      await _jobRepo.updateLocalJob(updatedJob);
      return true;
    });
    return result ?? false;
  }
}
