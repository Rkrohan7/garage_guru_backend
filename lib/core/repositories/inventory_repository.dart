import '../../models/models.dart';
import '../../models/api_models.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';

/// Repository for inventory-related data operations.
/// Handles both local and API-based storage.
class InventoryRepository {
  final StorageService _storage;
  final ApiService _api;

  InventoryRepository({
    required StorageService storage,
    required ApiService api,
  })  : _storage = storage,
        _api = api;

  bool get useApi => _api.isAuthenticated;

  // ==================== LOCAL OPERATIONS ====================

  Future<List<InventoryItem>> getLocalInventory() async {
    return await _storage.getInventory();
  }

  Future<void> addLocalItem(InventoryItem item) async {
    final inventory = await _storage.getInventory();
    inventory.add(item);
    await _storage.saveInventory(inventory);
  }

  Future<void> updateLocalItem(InventoryItem item) async {
    final inventory = await _storage.getInventory();
    final index = inventory.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      inventory[index] = item;
      await _storage.saveInventory(inventory);
    }
  }

  Future<void> deleteLocalItem(String itemId) async {
    final inventory = await _storage.getInventory();
    inventory.removeWhere((i) => i.id == itemId);
    await _storage.saveInventory(inventory);
  }

  Future<void> updateLocalStock(String itemId, double newStock) async {
    final inventory = await _storage.getInventory();
    final index = inventory.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      inventory[index] = inventory[index].copyWith(stock: newStock);
      await _storage.saveInventory(inventory);
    }
  }

  // ==================== SPARE PARTS API OPERATIONS ====================

  Future<List<ApiSparePart>> getApiSpareParts() async {
    final data = await _api.getSpareParts();
    return data.map((s) => ApiSparePart.fromJson(s)).toList();
  }

  Future<ApiSparePart?> createApiSparePart(Map<String, dynamic> data) async {
    final response = await _api.createSparePart(data);
    return ApiSparePart.fromJson(response);
  }

  Future<bool> updateApiSparePart(String id, Map<String, dynamic> data) async {
    await _api.updateSparePart(id, data);
    return true;
  }

  Future<bool> deleteApiSparePart(String id) async {
    await _api.deleteSparePart(id);
    return true;
  }

  // ==================== LUBES API OPERATIONS ====================

  Future<List<ApiLube>> getApiLubes() async {
    final data = await _api.getLubes();
    return data.map((l) => ApiLube.fromJson(l)).toList();
  }

  Future<ApiLube?> createApiLube(Map<String, dynamic> data) async {
    final response = await _api.createLube(data);
    return ApiLube.fromJson(response);
  }

  Future<bool> updateApiLube(String id, Map<String, dynamic> data) async {
    await _api.updateLube(id, data);
    return true;
  }

  Future<bool> deleteApiLube(String id) async {
    await _api.deleteLube(id);
    return true;
  }

  // ==================== SERVICES API OPERATIONS ====================

  Future<List<ApiServiceItem>> getApiServices() async {
    final data = await _api.getServices();
    return data.map((s) => ApiServiceItem.fromJson(s)).toList();
  }

  Future<ApiServiceItem?> createApiService(Map<String, dynamic> data) async {
    final response = await _api.createService(data);
    return ApiServiceItem.fromJson(response);
  }

  Future<bool> updateApiService(String id, Map<String, dynamic> data) async {
    await _api.updateService(id, data);
    return true;
  }

  Future<bool> deleteApiService(String id) async {
    await _api.deleteService(id);
    return true;
  }
}
