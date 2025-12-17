import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import 'package:uuid/uuid.dart';

/// Repository for job-related data operations.
/// Handles both local and API-based storage.
class JobRepository {
  final StorageService _storage;
  final ApiService _api;
  final Uuid _uuid = const Uuid();

  JobRepository({
    required StorageService storage,
    required ApiService api,
  })  : _storage = storage,
        _api = api;

  bool get useApi => _api.isAuthenticated;

  // ==================== LOCAL OPERATIONS ====================

  Future<List<Job>> getLocalJobs() async {
    final jobs = await _storage.getJobs();
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs;
  }

  Future<Job> createLocalJob({
    required String jobNumber,
    required String customerName,
    String? customerPhone,
    required String vehicleNumber,
    VehicleType vehicleType = VehicleType.twoWheeler,
    String? vehicleMake,
    String? vehicleModel,
    int? kmReading,
    FuelLevel? fuelLevel,
    String? complaints,
    String? assignedMechanic,
    bool isQuickBill = false,
    JobStatus initialStatus = JobStatus.pending,
  }) async {
    final job = Job(
      id: _uuid.v4(),
      jobNumber: jobNumber,
      customerName: customerName,
      customerPhone: customerPhone,
      vehicleNumber: vehicleNumber,
      vehicleType: vehicleType,
      vehicleMake: vehicleMake,
      vehicleModel: vehicleModel,
      kmReading: kmReading,
      fuelLevel: fuelLevel,
      complaints: complaints,
      assignedMechanic: assignedMechanic,
      isQuickBill: isQuickBill,
      status: initialStatus,
    );

    final jobs = await _storage.getJobs();
    jobs.insert(0, job);
    await _storage.saveJobs(jobs);
    return job;
  }

  Future<void> updateLocalJob(Job job) async {
    final jobs = await _storage.getJobs();
    final index = jobs.indexWhere((j) => j.id == job.id);
    if (index != -1) {
      jobs[index] = job;
      await _storage.saveJobs(jobs);
    }
  }

  Future<void> deleteLocalJob(String jobId) async {
    final jobs = await _storage.getJobs();
    jobs.removeWhere((j) => j.id == jobId);
    await _storage.saveJobs(jobs);
  }

  Future<Job?> getLocalJobById(String jobId) async {
    final jobs = await _storage.getJobs();
    try {
      return jobs.firstWhere((j) => j.id == jobId);
    } catch (e) {
      return null;
    }
  }

  // ==================== API OPERATIONS ====================

  Future<List<ApiJobCard>> getApiJobs() async {
    final jobsData = await _api.getJobCards();
    final jobs = jobsData.map((j) => ApiJobCard.fromJson(j)).toList();
    jobs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return jobs;
  }

  Future<ApiJobCard?> createApiJob({
    required String customerName,
    String? customerPhone,
    required String vehicleNumber,
    String? vehicleType,
    String? vehicleMake,
    String? vehicleModel,
    String? variant,
    int? kmReading,
    String? fuelLevel,
    String? complaints,
    String? assignedMechanicId,
    bool isQuickBill = false,
    String status = 'estimate',
  }) async {
    final data = {
      'customerName': customerName,
      'customerPhone': customerPhone,
      'vehicleNumberPlate': vehicleNumber,
      'vehicleType': vehicleType,
      'make': vehicleMake,
      'model': vehicleModel,
      'variant': variant,
      'kmReading': kmReading,
      'fuelLevel': fuelLevel,
      'jobNotes': complaints,
      'assignedMechanicId': assignedMechanicId,
      'isQuickBill': isQuickBill,
      'status': status,
      'items': [],
    };

    final response = await _api.createJobCard(data);
    return ApiJobCard.fromJson(response);
  }

  Future<bool> updateApiJob(ApiJobCard jobCard) async {
    await _api.updateJobCard(jobCard.id.toString(), jobCard.toJson());
    return true;
  }

  Future<bool> deleteApiJob(String id) async {
    await _api.deleteJobCard(id);
    return true;
  }

  Future<ApiJobCard?> getApiJobById(String id) async {
    try {
      final data = await _api.getJobCard(id);
      return ApiJobCard.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<List<ApiJobCard>> searchApiJobs(String vehicleNumber) async {
    final data = await _api.searchJobCards(vehicleNumber);
    return data.map((j) => ApiJobCard.fromJson(j)).toList();
  }
}
