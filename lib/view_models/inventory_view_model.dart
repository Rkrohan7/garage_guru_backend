import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';
import '../models/api_models.dart';

/// ViewModel for the Inventory screen.
class InventoryViewModel extends BaseViewModel {
  final _inventoryRepo = locator.inventoryRepository;

  // State
  List<InventoryItem> _localInventory = [];
  List<ApiSparePart> _spareParts = [];
  List<ApiLube> _lubes = [];
  List<ApiServiceItem> _services = [];
  String _searchQuery = '';

  // Getters
  bool get useApi => locator.isAuthenticated;
  String get searchQuery => _searchQuery;

  // Local inventory filtered
  List<InventoryItem> get spares => _filterLocalItems(
    _localInventory.where((i) => i.type == ItemType.spare).toList(),
  );
  List<InventoryItem> get lubes => _filterLocalItems(
    _localInventory.where((i) => i.type == ItemType.lube).toList(),
  );
  List<InventoryItem> get services => _filterLocalItems(
    _localInventory.where((i) => i.type == ItemType.labor).toList(),
  );

  // API inventory filtered
  List<ApiSparePart> get apiSpares => _filterApiSpares(_spareParts);
  List<ApiLube> get apiLubes => _filterApiLubes(_lubes);
  List<ApiServiceItem> get apiServices => _filterApiServices(_services);

  @override
  Future<void> init() async {
    await loadInventory();
  }

  @override
  Future<void> refresh() async {
    await loadInventory();
  }

  Future<void> loadInventory() async {
    await runBusyFuture(() async {
      if (useApi) {
        _spareParts = await _inventoryRepo.getApiSpareParts();
        _lubes = await _inventoryRepo.getApiLubes();
        _services = await _inventoryRepo.getApiServices();
      } else {
        _localInventory = await _inventoryRepo.getLocalInventory();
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

  // Local item CRUD
  Future<bool> addLocalItem(InventoryItem item) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.addLocalItem(item);
      _localInventory = await _inventoryRepo.getLocalInventory();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateLocalItem(InventoryItem item) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.updateLocalItem(item);
      _localInventory = await _inventoryRepo.getLocalInventory();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteLocalItem(String itemId) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.deleteLocalItem(itemId);
      _localInventory = await _inventoryRepo.getLocalInventory();
      return true;
    });
    return result ?? false;
  }

  // API Spare Parts CRUD
  Future<bool> createSparePart(Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.createApiSparePart(data);
      _spareParts = await _inventoryRepo.getApiSpareParts();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateSparePart(String id, Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.updateApiSparePart(id, data);
      _spareParts = await _inventoryRepo.getApiSpareParts();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteSparePart(String id) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.deleteApiSparePart(id);
      _spareParts.removeWhere((s) => s.id == id);
      return true;
    });
    return result ?? false;
  }

  // API Lubes CRUD
  Future<bool> createLube(Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.createApiLube(data);
      _lubes = await _inventoryRepo.getApiLubes();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateLube(String id, Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.updateApiLube(id, data);
      _lubes = await _inventoryRepo.getApiLubes();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteLube(String id) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.deleteApiLube(id);
      _lubes.removeWhere((l) => l.id == id);
      return true;
    });
    return result ?? false;
  }

  // API Services CRUD
  Future<bool> createService(Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.createApiService(data);
      _services = await _inventoryRepo.getApiServices();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateService(String id, Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.updateApiService(id, data);
      _services = await _inventoryRepo.getApiServices();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteService(String id) async {
    final result = await runBusyFuture(() async {
      await _inventoryRepo.deleteApiService(id);
      _services.removeWhere((s) => s.id == id);
      return true;
    });
    return result ?? false;
  }

  // Filter helpers
  List<InventoryItem> _filterLocalItems(List<InventoryItem> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          (item.partNumber?.toLowerCase().contains(q) ?? false) ||
          (item.manufacturer?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<ApiSparePart> _filterApiSpares(List<ApiSparePart> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          (item.partNumber?.toLowerCase().contains(q) ?? false) ||
          (item.manufacturer?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<ApiLube> _filterApiLubes(List<ApiLube> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.name.toLowerCase().contains(q) ||
          (item.partNumber?.toLowerCase().contains(q) ?? false) ||
          (item.manufacturer?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<ApiServiceItem> _filterApiServices(List<ApiServiceItem> items) {
    if (_searchQuery.isEmpty) return items;
    final q = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.name.toLowerCase().contains(q);
    }).toList();
  }
}
