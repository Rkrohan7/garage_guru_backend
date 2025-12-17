import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';

/// Repository for garage profile and team member operations.
class ProfileRepository {
  final StorageService _storage;
  final ApiService _api;

  ProfileRepository({
    required StorageService storage,
    required ApiService api,
  })  : _storage = storage,
        _api = api;

  bool get useApi => _api.isAuthenticated;
  String? get garageId => _api.garageId;

  // ==================== LOCAL PROFILE OPERATIONS ====================

  Future<GarageProfile> getLocalProfile() async {
    return await _storage.getProfile();
  }

  Future<void> updateLocalProfile(GarageProfile profile) async {
    await _storage.saveProfile(profile);
  }

  // ==================== API GARAGE OPERATIONS ====================

  Future<ApiGarage?> getApiGarage() async {
    if (_api.garageId == null) return null;
    final data = await _api.getGarage(_api.garageId!);
    return ApiGarage.fromJson(data);
  }

  Future<ApiGarage?> updateApiGarage(Map<String, dynamic> data) async {
    if (_api.garageId == null) return null;
    final response = await _api.updateGarage(_api.garageId!, data);
    return ApiGarage.fromJson(response);
  }

  // ==================== TEAM MEMBERS ====================

  Future<List<ApiTeamMember>> getApiTeamMembers() async {
    final data = await _api.getTeamMembers();
    return data.map((t) => ApiTeamMember.fromJson(t)).toList();
  }

  Future<ApiTeamMember?> createApiTeamMember({
    required String name,
    String? phone,
    String? role,
  }) async {
    final response = await _api.createTeamMember({
      'name': name,
      'phone': phone,
      'role': role ?? 'Mechanic',
    });
    return ApiTeamMember.fromJson(response);
  }

  Future<bool> updateApiTeamMember(String id, Map<String, dynamic> data) async {
    await _api.updateTeamMember(id, data);
    return true;
  }

  Future<bool> deleteApiTeamMember(String id) async {
    await _api.deleteTeamMember(id);
    return true;
  }

  // ==================== OWNERS ====================

  Future<List<ApiOwner>> getApiOwners() async {
    final data = await _api.getOwnersByGarage();
    return data.map((o) => ApiOwner.fromJson(o)).toList();
  }

  Future<ApiOwner?> createApiOwner({
    required String name,
    String? email,
    String? phone,
    String? role,
  }) async {
    final response = await _api.createOwner({
      'name': name,
      'email': email,
      'phone': phone,
      'role': role ?? 'Owner',
    });
    return ApiOwner.fromJson(response);
  }

  Future<bool> updateApiOwner(String id, Map<String, dynamic> data) async {
    await _api.updateOwner(id, data);
    return true;
  }

  Future<bool> deleteApiOwner(String id) async {
    await _api.deleteOwner(id);
    return true;
  }

  // ==================== BACKUP/RESTORE ====================

  Future<Map<String, dynamic>> exportData() async {
    return await _storage.exportAllData();
  }

  Future<void> importData(Map<String, dynamic> data) async {
    await _storage.importAllData(data);
  }

  Future<void> factoryReset() async {
    await _storage.factoryReset();
  }
}
