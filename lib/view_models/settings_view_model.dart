import '../core/base/base_view_model.dart';
import '../core/locator.dart';
import '../models/models.dart';
import '../models/api_models.dart';

/// ViewModel for the Settings screen.
class SettingsViewModel extends BaseViewModel {
  final _profileRepo = locator.profileRepository;
  final _authRepo = locator.authRepository;

  // State
  GarageProfile _profile = GarageProfile();
  List<ApiTeamMember> _teamMembers = [];
  List<ApiOwner> _owners = [];

  // Getters
  bool get useApi => locator.isAuthenticated;
  bool get isAuthenticated => _authRepo.isAuthenticated;
  GarageProfile get profile => _profile;
  List<String> get mechanics => _profile.mechanics;
  List<ApiTeamMember> get teamMembers => _teamMembers;
  List<ApiOwner> get owners => _owners;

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
      if (useApi) {
        final garage = await _profileRepo.getApiGarage();
        if (garage != null) {
          _profile = GarageProfile(
            shopName: garage.name,
            address: garage.address,
            phone: garage.phone,
            email: garage.email,
            logoUrl: garage.logoUrl,
            gstNumber: garage.gstNumber,
            termsAndConditions: garage.termsAndConditions,
            invoicePrefix: garage.invoicePrefix ?? 'GG',
          );
        }
        _teamMembers = await _profileRepo.getApiTeamMembers();
        _owners = await _profileRepo.getApiOwners();
        _profile = _profile.copyWith(
          mechanics: _teamMembers.map((t) => t.name).toList(),
        );
      } else {
        _profile = await _profileRepo.getLocalProfile();
      }
    });
  }

  // Profile operations
  Future<bool> updateProfile(GarageProfile newProfile) async {
    final result = await runBusyFuture(() async {
      if (useApi) {
        await _profileRepo.updateApiGarage({
          'name': newProfile.shopName,
          'address': newProfile.address,
          'phone': newProfile.phone,
          'email': newProfile.email,
          'gstNumber': newProfile.gstNumber,
          'termsAndConditions': newProfile.termsAndConditions,
          'invoicePrefix': newProfile.invoicePrefix,
        });
      } else {
        await _profileRepo.updateLocalProfile(newProfile);
      }
      _profile = newProfile;
      return true;
    });
    return result ?? false;
  }

  // Mechanic operations
  Future<bool> addMechanic(String name, {String? phone, String? role}) async {
    final result = await runBusyFuture(() async {
      if (useApi) {
        final member = await _profileRepo.createApiTeamMember(
          name: name,
          phone: phone,
          role: role,
        );
        if (member != null) {
          _teamMembers.add(member);
          _profile = _profile.copyWith(
            mechanics: _teamMembers.map((t) => t.name).toList(),
          );
        }
      } else {
        final mechanics = [..._profile.mechanics, name];
        _profile = _profile.copyWith(mechanics: mechanics);
        await _profileRepo.updateLocalProfile(_profile);
      }
      return true;
    });
    return result ?? false;
  }

  Future<bool> removeMechanic(String name) async {
    final result = await runBusyFuture(() async {
      if (useApi) {
        final member = _teamMembers.firstWhere(
          (t) => t.name == name,
          orElse: () => ApiTeamMember(id: '', garageId: '', name: ''),
        );
        if (member.id.isNotEmpty) {
          await _profileRepo.deleteApiTeamMember(member.id);
          _teamMembers.removeWhere((t) => t.id == member.id);
          _profile = _profile.copyWith(
            mechanics: _teamMembers.map((t) => t.name).toList(),
          );
        }
      } else {
        final mechanics = _profile.mechanics.where((m) => m != name).toList();
        _profile = _profile.copyWith(mechanics: mechanics);
        await _profileRepo.updateLocalProfile(_profile);
      }
      return true;
    });
    return result ?? false;
  }

  // Owner operations
  Future<bool> addOwner({
    required String name,
    String? email,
    String? phone,
    String? role,
  }) async {
    final result = await runBusyFuture(() async {
      final owner = await _profileRepo.createApiOwner(
        name: name,
        email: email,
        phone: phone,
        role: role,
      );
      if (owner != null) {
        _owners.add(owner);
      }
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteOwner(String id) async {
    final result = await runBusyFuture(() async {
      await _profileRepo.deleteApiOwner(id);
      _owners.removeWhere((o) => o.id == id);
      return true;
    });
    return result ?? false;
  }

  // Backup/Restore
  Future<Map<String, dynamic>> exportData() async {
    return await _profileRepo.exportData();
  }

  Future<bool> importData(Map<String, dynamic> data) async {
    final result = await runBusyFuture(() async {
      await _profileRepo.importData(data);
      await loadData();
      return true;
    });
    return result ?? false;
  }

  Future<bool> factoryReset() async {
    final result = await runBusyFuture(() async {
      await _profileRepo.factoryReset();
      _profile = GarageProfile();
      return true;
    });
    return result ?? false;
  }

  // Auth operations
  Future<void> logout() async {
    await _authRepo.logout();
    notifyListeners();
  }
}
