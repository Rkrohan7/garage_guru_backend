import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class StorageService {
  static const String _jobsKey = 'garage_guru_jobs';
  static const String _inventoryKey = 'garage_guru_inventory';
  static const String _cashbookKey = 'garage_guru_cashbook';
  static const String _profileKey = 'garage_guru_profile';
  static const String _lastBackupKey = 'garage_guru_last_backup';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Jobs
  Future<List<Job>> getJobs() async {
    final String? data = _prefs.getString(_jobsKey);
    if (data == null) return [];
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => Job.fromJson(json)).toList();
  }

  Future<void> saveJobs(List<Job> jobs) async {
    final String data = jsonEncode(jobs.map((job) => job.toJson()).toList());
    await _prefs.setString(_jobsKey, data);
  }

  // Inventory
  Future<List<InventoryItem>> getInventory() async {
    final String? data = _prefs.getString(_inventoryKey);
    if (data == null) return [];
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => InventoryItem.fromJson(json)).toList();
  }

  Future<void> saveInventory(List<InventoryItem> items) async {
    final String data =
        jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(_inventoryKey, data);
  }

  // Cashbook
  Future<List<CashbookEntry>> getCashbook() async {
    final String? data = _prefs.getString(_cashbookKey);
    if (data == null) return [];
    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((json) => CashbookEntry.fromJson(json)).toList();
  }

  Future<void> saveCashbook(List<CashbookEntry> entries) async {
    final String data =
        jsonEncode(entries.map((entry) => entry.toJson()).toList());
    await _prefs.setString(_cashbookKey, data);
  }

  // Profile
  Future<GarageProfile> getProfile() async {
    final String? data = _prefs.getString(_profileKey);
    if (data == null) return GarageProfile();
    return GarageProfile.fromJson(jsonDecode(data));
  }

  Future<void> saveProfile(GarageProfile profile) async {
    final String data = jsonEncode(profile.toJson());
    await _prefs.setString(_profileKey, data);
  }

  // Backup/Restore
  Future<Map<String, dynamic>> exportAllData() async {
    final jobs = await getJobs();
    final inventory = await getInventory();
    final cashbook = await getCashbook();
    final profile = await getProfile();

    return {
      'version': '1.0.0',
      'exportDate': DateTime.now().toIso8601String(),
      'jobs': jobs.map((job) => job.toJson()).toList(),
      'inventory': inventory.map((item) => item.toJson()).toList(),
      'cashbook': cashbook.map((entry) => entry.toJson()).toList(),
      'profile': profile.toJson(),
    };
  }

  Future<void> importAllData(Map<String, dynamic> data) async {
    if (data['jobs'] != null) {
      final jobs = (data['jobs'] as List)
          .map((json) => Job.fromJson(json))
          .toList();
      await saveJobs(jobs);
    }

    if (data['inventory'] != null) {
      final inventory = (data['inventory'] as List)
          .map((json) => InventoryItem.fromJson(json))
          .toList();
      await saveInventory(inventory);
    }

    if (data['cashbook'] != null) {
      final cashbook = (data['cashbook'] as List)
          .map((json) => CashbookEntry.fromJson(json))
          .toList();
      await saveCashbook(cashbook);
    }

    if (data['profile'] != null) {
      final profile = GarageProfile.fromJson(data['profile']);
      await saveProfile(profile);
    }
  }

  Future<void> factoryReset() async {
    await _prefs.remove(_jobsKey);
    await _prefs.remove(_inventoryKey);
    await _prefs.remove(_cashbookKey);
    await _prefs.remove(_profileKey);
    await _prefs.remove(_lastBackupKey);
  }

  // Auto backup
  Future<void> performAutoBackup() async {
    final lastBackup = _prefs.getString(_lastBackupKey);
    final now = DateTime.now();

    if (lastBackup != null) {
      final lastBackupDate = DateTime.parse(lastBackup);
      if (now.difference(lastBackupDate).inHours < 24) {
        return; // Skip if backed up within 24 hours
      }
    }

    await _prefs.setString(_lastBackupKey, now.toIso8601String());
  }
}
