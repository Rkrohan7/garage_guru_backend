import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../models/api_models.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();

  // Auth state
  bool _isAuthenticated = false;
  String? _authError;

  // API Data state
  List<ApiJobCard> _jobCards = [];
  List<ApiSparePart> _spareParts = [];
  List<ApiLube> _lubes = [];
  List<ApiServiceItem> _services = [];
  List<ApiTeamMember> _teamMembers = [];
  List<ApiOwner> _owners = [];
  List<ApiPayment> _payments = [];
  List<ApiExpense> _expenses = [];
  List<ApiInvoice> _invoices = [];
  ApiGarage? _garage;
  ApiRevenueReport _revenueReport = ApiRevenueReport.empty();
  ApiCashbook _apiCashbook = ApiCashbook.empty();

  // Cashbook (local storage - legacy)
  List<CashbookEntry> _cashbook = [];
  GarageProfile _profile = GarageProfile();

  bool _isLoading = true;
  String? _error;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get useApi => true; // Always API mode now
  String? get error => _error;
  String? get authError => _authError;

  // Job getters - API uses PENDING, IN_PROGRESS, COMPLETED
  List<ApiJobCard> get jobCards => _jobCards;
  List<ApiJobCard> get pendingJobCards =>
      _jobCards.where((j) => j.status.toUpperCase() == 'PENDING').toList();
  List<ApiJobCard> get inProgressJobCards =>
      _jobCards.where((j) => j.status.toUpperCase() == 'IN_PROGRESS').toList();
  List<ApiJobCard> get completedJobCards =>
      _jobCards.where((j) => j.status.toUpperCase() == 'COMPLETED').toList();
  // Aliases for backward compatibility
  List<ApiJobCard> get activeJobCards => inProgressJobCards;
  List<ApiJobCard> get estimateJobCards => pendingJobCards;
  List<ApiJobCard> get closedJobCards => completedJobCards;

  // Inventory getters
  List<ApiSparePart> get spareParts => _spareParts;
  List<ApiLube> get lubeItems => _lubes;
  List<ApiServiceItem> get serviceItems => _services;
  List<ApiTeamMember> get teamMembers => _teamMembers;
  List<ApiOwner> get owners => _owners;
  List<ApiPayment> get payments => _payments;
  List<ApiExpense> get expenses => _expenses;
  List<ApiInvoice> get invoices => _invoices;
  ApiGarage? get garage => _garage;
  ApiRevenueReport get revenueReport => _revenueReport;
  ApiCashbook get apiCashbook => _apiCashbook;

  // Low stock items
  List<dynamic> get lowStockItems {
    final List<dynamic> items = [];
    items.addAll(_spareParts.where((s) => s.isLowStock));
    items.addAll(_lubes.where((l) => l.isLowStock));
    return items;
  }

  // Cashbook & Profile
  List<CashbookEntry> get cashbook => _cashbook;
  GarageProfile get profile => _profile;

  // Financial calculations
  double get totalCreditThisMonth {
    final now = DateTime.now();
    return _cashbook
        .where(
          (e) =>
              e.type == CashbookEntryType.credit &&
              e.date.month == now.month &&
              e.date.year == now.year,
        )
        .fold(0, (sum, e) => sum + e.amount);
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
        .fold(0, (sum, e) => sum + e.amount);
  }

  double get netBalanceThisMonth => totalCreditThisMonth - totalDebitThisMonth;

  double get totalBalance {
    final credits = _cashbook
        .where((e) => e.type == CashbookEntryType.credit)
        .fold(0.0, (sum, e) => sum + e.amount);
    final debits = _cashbook
        .where((e) => e.type == CashbookEntryType.debit)
        .fold(0.0, (sum, e) => sum + e.amount);
    return credits - debits;
  }

  // ==================== INITIALIZATION ====================

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _storage.init();
      await _api.init();

      _isAuthenticated = _api.isAuthenticated;

      if (_isAuthenticated) {
        await _loadApiData();
      }

      // Load local cashbook
      _cashbook = await _storage.getCashbook();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadApiData() async {
    try {
      // Load garage info
      if (_api.garageId != null) {
        final garageData = await _api.getGarage(_api.garageId!);
        _garage = ApiGarage.fromJson(garageData);
        _profile = GarageProfile(
          shopName: _garage!.name,
          address: _garage!.address,
          phone: _garage!.phone,
          email: _garage!.email,
          logoUrl: _garage!.logoUrl,
          gstNumber: _garage!.gstNumber,
          termsAndConditions: _garage!.termsAndConditions,
          invoicePrefix: _garage!.invoicePrefix ?? 'GG',
        );
      }

      // Load job cards
      final jobsData = await _api.getJobCards();
      _jobCards = jobsData.map((j) => ApiJobCard.fromJson(j)).toList();
      _jobCards.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      // Load spare parts
      final sparesData = await _api.getSpareParts();
      _spareParts = sparesData.map((s) => ApiSparePart.fromJson(s)).toList();

      // Load lubes
      final lubesData = await _api.getLubes();
      _lubes = lubesData.map((l) => ApiLube.fromJson(l)).toList();

      // Load services
      final servicesData = await _api.getServices();
      _services = servicesData.map((s) => ApiServiceItem.fromJson(s)).toList();

      // Load team members
      final teamData = await _api.getTeamMembers();
      _teamMembers = teamData.map((t) => ApiTeamMember.fromJson(t)).toList();
      _profile = _profile.copyWith(
        mechanics: _teamMembers.map((t) => t.name).toList(),
      );

      // Load owners
      final ownersData = await _api.getOwnersByGarage();
      _owners = ownersData.map((o) => ApiOwner.fromJson(o)).toList();

      _error = null;
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> refreshData() async {
    if (_isAuthenticated) {
      _error = null;
      await _loadApiData();
    }
    notifyListeners();
  }

  /// Refresh only job cards for faster refresh on job list screen
  Future<void> refreshJobCards() async {
    if (!_isAuthenticated || _api.garageId == null) return;
    try {
      final jobsData = await _api.getJobCards();
      _jobCards = jobsData.map((j) => ApiJobCard.fromJson(j)).toList();
      _jobCards.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  // ==================== AUTH ====================

  Future<bool> login(String email, String password) async {
    _authError = null;
    try {
      await _api.login(email: email, password: password);
      _isAuthenticated = true;
      await _loadApiData();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _authError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _authError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> signup(
    String name,
    String email,
    String password, {
    String? garageName,
    String? garagePhone,
    String? garageAddress,
    String? garageEmail,
    String? googleMapLink,
  }) async {
    _authError = null;
    try {
      // Step 1: Create user account with garage details
      final signupResponse = await _api.signup(
        name: name,
        email: email,
        password: password,
        garageName: garageName ?? "$name's Garage",
        garagePhoneNumber: garagePhone,
        garageAddress: garageAddress,
        garageEmail: garageEmail,
        garageGoogleMapLink: googleMapLink,
      );

      // Step 2: Login to get auth token
      final loginSuccess = await login(email, password);
      if (!loginSuccess) {
        _authError = 'Login failed after signup';
        return false;
      }

      // Step 3: Store garageId from signup response
      final garageId = signupResponse['garageId'];
      if (garageId != null) {
        await _api.setGarageId(garageId.toString());
      }

      // Step 4: Load API data
      await _loadApiData();
      notifyListeners();

      return true;
    } on ApiException catch (e) {
      _authError = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _authError = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _api.clearAuth();
    _isAuthenticated = false;
    _jobCards = [];
    _spareParts = [];
    _lubes = [];
    _services = [];
    _teamMembers = [];
    _owners = [];
    _payments = [];
    _expenses = [];
    _invoices = [];
    _garage = null;
    _revenueReport = ApiRevenueReport.empty();
    _apiCashbook = ApiCashbook.empty();
    notifyListeners();
  }

  // ==================== JOB CARD OPERATIONS ====================

  Future<ApiJobCard?> createJobCard({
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
    bool flag = false,
    String? assignedMechanicId,
    bool isQuickBill = false,
    String status = 'PENDING', // API uses PENDING, IN_PROGRESS, COMPLETED
  }) async {
    try {
      // Match API field names exactly
      final data = {
        'vehicleType': vehicleType,
        'vehicleNumberPlate': vehicleNumber, // API uses vehicleNumberPlate
        'make': vehicleMake, // API uses make
        'model': vehicleModel, // API uses model
        'variant': variant,
        'kmReading': kmReading,
        'fuelLevel': fuelLevel,
        'jobNotes': complaints, // API uses jobNotes
        'flag': flag,
        'status': status, // API uses PENDING, IN_PROGRESS, COMPLETED
        'customerName': customerName,
        'customerPhone': customerPhone,
        // garageId is added by api_service
      };

      // Remove null values
      data.removeWhere((key, value) => value == null);

      final response = await _api.createJobCard(data);
      final jobCard = ApiJobCard.fromJson(response);
      _jobCards.insert(0, jobCard);
      notifyListeners();
      return jobCard;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateJobCard(ApiJobCard jobCard) async {
    try {
      await _api.updateJobCard(jobCard.id.toString(), jobCard.toJson());
      final index = _jobCards.indexWhere((j) => j.id == jobCard.id);
      if (index != -1) {
        _jobCards[index] = jobCard;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteJobCard(String id) async {
    try {
      await _api.deleteJobCard(id);
      _jobCards.removeWhere((j) => j.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update job card status using PATCH /api/job-cards/{id}/status?status=X
  /// Valid statuses: PENDING, IN_PROGRESS, COMPLETED
  Future<bool> updateJobCardStatus(String id, String status) async {
    try {
      final response = await _api.updateJobCardStatus(id, status);
      final updatedJobCard = ApiJobCard.fromJson(response);
      final index = _jobCards.indexWhere((j) => j.id == id);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  ApiJobCard? getJobCardById(String id) {
    try {
      return _jobCards.firstWhere((j) => j.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Start a job card (change status to IN_PROGRESS)
  Future<bool> startJobCard(String id) async {
    try {
      final response = await _api.startJobCard(id);
      final updatedJobCard = ApiJobCard.fromJson(response);
      final index = _jobCards.indexWhere((j) => j.id == id);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== JOB CARD ITEMS ====================

  /// Add a single item to a job card
  Future<ApiJobCard?> addJobCardItem(
    String jobCardId,
    Map<String, dynamic> itemData,
  ) async {
    try {
      final response = await _api.addJobCardItem(jobCardId, itemData);
      final updatedJobCard = ApiJobCard.fromJson(response);
      final index = _jobCards.indexWhere((j) => j.id == jobCardId);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return updatedJobCard;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Add multiple items to a job card (bulk)
  Future<ApiJobCard?> addJobCardItemsBulk(
    String jobCardId,
    List<Map<String, dynamic>> items, {
    double? labourCharges,
    double? discountAmount,
    double? taxAmount,
  }) async {
    try {
      final bulkData = {
        'items': items,
        if (labourCharges != null) 'labourCharges': labourCharges,
        if (discountAmount != null) 'discountAmount': discountAmount,
        if (taxAmount != null) 'taxAmount': taxAmount,
      };
      final response = await _api.addJobCardItemsBulk(jobCardId, bulkData);
      final updatedJobCard = ApiJobCard.fromJson(response);
      final index = _jobCards.indexWhere((j) => j.id == jobCardId);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return updatedJobCard;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Update an item in a job card
  Future<ApiJobCard?> updateJobCardItem(
    String jobCardId,
    String itemId,
    Map<String, dynamic> itemData,
  ) async {
    try {
      final response = await _api.updateJobCardItem(jobCardId, itemId, itemData);
      final updatedJobCard = ApiJobCard.fromJson(response);
      final index = _jobCards.indexWhere((j) => j.id == jobCardId);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return updatedJobCard;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Remove an item from a job card
  Future<bool> deleteJobCardItem(String jobCardId, String itemId) async {
    try {
      await _api.deleteJobCardItem(jobCardId, itemId);
      // Refresh the job card to get updated items
      final jobData = await _api.getJobCard(jobCardId);
      final updatedJobCard = ApiJobCard.fromJson(jobData);
      final index = _jobCards.indexWhere((j) => j.id == jobCardId);
      if (index != -1) {
        _jobCards[index] = updatedJobCard;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Complete a job card and generate invoice
  Future<Map<String, dynamic>?> completeJobCard(
    String jobCardId, {
    List<Map<String, dynamic>>? items,
    double? labourCharges,
    double? discountAmount,
    double? taxPercentage,
    double? taxAmount,
    String? notes,
    bool generateInvoice = true,
    double? invoiceDiscountAmount,
    double? invoiceTaxPercentage,
    String? invoiceNotes,
    String? termsAndConditions,
    int? dueDays,
  }) async {
    try {
      final completionData = <String, dynamic>{
        if (items != null && items.isNotEmpty) 'items': items,
        if (labourCharges != null) 'labourCharges': labourCharges,
        if (discountAmount != null) 'discountAmount': discountAmount,
        if (taxPercentage != null) 'taxPercentage': taxPercentage,
        if (taxAmount != null) 'taxAmount': taxAmount,
        if (notes != null) 'notes': notes,
        'generateInvoice': generateInvoice,
        if (invoiceDiscountAmount != null) 'invoiceDiscountAmount': invoiceDiscountAmount,
        if (invoiceTaxPercentage != null) 'invoiceTaxPercentage': invoiceTaxPercentage,
        if (invoiceNotes != null) 'invoiceNotes': invoiceNotes,
        if (termsAndConditions != null) 'termsAndConditions': termsAndConditions,
        if (dueDays != null) 'dueDays': dueDays,
      };

      final response = await _api.completeJobCard(jobCardId, completionData);

      // Update job card in local list
      if (response['jobCard'] != null) {
        final updatedJobCard = ApiJobCard.fromJson(response['jobCard']);
        final index = _jobCards.indexWhere((j) => j.id == jobCardId);
        if (index != -1) {
          _jobCards[index] = updatedJobCard;
        }
      }

      // Add invoice to local list if generated
      if (response['invoice'] != null) {
        final invoice = ApiInvoice.fromJson(response['invoice']);
        _invoices.insert(0, invoice);
      }

      notifyListeners();
      return response;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ==================== SPARE PARTS ====================

  Future<bool> createSparePart(Map<String, dynamic> data) async {
    try {
      final response = await _api.createSparePart(data);
      _spareParts.add(ApiSparePart.fromJson(response));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSparePart(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateSparePart(id, data);
      final index = _spareParts.indexWhere((s) => s.id == id);
      if (index != -1) {
        _spareParts[index] = ApiSparePart.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSparePart(String id) async {
    try {
      await _api.deleteSparePart(id);
      _spareParts.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== LUBES ====================

  Future<bool> createLube(Map<String, dynamic> data) async {
    try {
      final response = await _api.createLube(data);
      _lubes.add(ApiLube.fromJson(response));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLube(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateLube(id, data);
      final index = _lubes.indexWhere((l) => l.id == id);
      if (index != -1) {
        _lubes[index] = ApiLube.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteLube(String id) async {
    try {
      await _api.deleteLube(id);
      _lubes.removeWhere((l) => l.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== SERVICES ====================

  Future<bool> createService(Map<String, dynamic> data) async {
    try {
      final response = await _api.createService(data);
      _services.add(ApiServiceItem.fromJson(response));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateService(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateService(id, data);
      final index = _services.indexWhere((s) => s.id == id);
      if (index != -1) {
        _services[index] = ApiServiceItem.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteService(String id) async {
    try {
      await _api.deleteService(id);
      _services.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== TEAM MEMBERS ====================

  Future<List<ApiTeamMember>> getTeamMembers() async {
    try {
      final data = await _api.getTeamMembers();
      _teamMembers = data.map((t) => ApiTeamMember.fromJson(t)).toList();
      _profile = _profile.copyWith(
        mechanics: _teamMembers.map((t) => t.name).toList(),
      );
      notifyListeners();
      return _teamMembers;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<bool> createTeamMember(Map<String, dynamic> data) async {
    try {
      final response = await _api.createTeamMember(data);
      _teamMembers.add(ApiTeamMember.fromJson(response));
      _profile = _profile.copyWith(
        mechanics: _teamMembers.map((t) => t.name).toList(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTeamMember(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateTeamMember(id, data);
      final index = _teamMembers.indexWhere((t) => t.id == id);
      if (index != -1) {
        _teamMembers[index] = ApiTeamMember.fromJson(response);
      }
      _profile = _profile.copyWith(
        mechanics: _teamMembers.map((t) => t.name).toList(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTeamMember(String id) async {
    try {
      await _api.deleteTeamMember(id);
      _teamMembers.removeWhere((t) => t.id == id);
      _profile = _profile.copyWith(
        mechanics: _teamMembers.map((t) => t.name).toList(),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> addMechanic(String name) async {
    await createTeamMember({'name': name, 'position': 'Mechanic'});
  }

  Future<void> removeMechanic(String name) async {
    final member = _teamMembers.firstWhere(
      (t) => t.name == name,
      orElse: () => ApiTeamMember(id: '', garageId: '', name: ''),
    );
    if (member.id.isNotEmpty) {
      await deleteTeamMember(member.id);
    }
  }

  // ==================== OWNERS ====================

  Future<bool> loadOwners() async {
    try {
      final ownersData = await _api.getOwnersByGarage();
      _owners = ownersData.map((o) => ApiOwner.fromJson(o)).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> createOwner({
    required String name,
    String? email,
    String? phone,
    String? role,
  }) async {
    try {
      final response = await _api.createOwner({
        'name': name,
        'email': email,
        'phone': phone,
        'role': role ?? 'Owner',
      });
      _owners.add(ApiOwner.fromJson(response));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOwner(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateOwner(id, data);
      final index = _owners.indexWhere((o) => o.id == id);
      if (index != -1) {
        _owners[index] = ApiOwner.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteOwner(String id) async {
    try {
      await _api.deleteOwner(id);
      _owners.removeWhere((o) => o.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  ApiOwner? getOwnerById(String id) {
    try {
      return _owners.firstWhere((o) => o.id == id);
    } catch (e) {
      return null;
    }
  }

  // ==================== PAYMENTS ====================

  Future<List<ApiPayment>> getPayments() async {
    try {
      final data = await _api.getPaymentsByGarage();
      _payments = data.map((p) => ApiPayment.fromJson(p)).toList();
      notifyListeners();
      return _payments;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<ApiPayment>> getTodayPayments() async {
    try {
      final data = await _api.getTodayPayments();
      return data.map((p) => ApiPayment.fromJson(p)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<List<ApiPayment>> getPaymentsByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final data = await _api.getPaymentsByDateRange(startDate, endDate);
      return data.map((p) => ApiPayment.fromJson(p)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<List<ApiPayment>> getPaymentsByJobCard(String jobCardId) async {
    try {
      final data = await _api.getPaymentsByJobCard(jobCardId);
      return data.map((p) => ApiPayment.fromJson(p)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<ApiPayment?> createPayment(Map<String, dynamic> data) async {
    try {
      final response = await _api.createPayment(data);
      final payment = ApiPayment.fromJson(response);
      _payments.insert(0, payment);

      // When payment is done, automatically update job card status to COMPLETED
      final jobCardId = data['jobCardId']?.toString();
      if (jobCardId != null && jobCardId.isNotEmpty) {
        await updateJobCardStatus(jobCardId, 'COMPLETED');
      }

      // Refresh revenue report and cashbook after creating payment
      await loadRevenueReport();
      await loadCashbook(); // Refresh cashbook so revenue shows on dashboard
      notifyListeners();
      return payment;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updatePayment(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updatePayment(id, data);
      final index = _payments.indexWhere((p) => p.id == id);
      if (index != -1) {
        _payments[index] = ApiPayment.fromJson(response);
      }
      await loadRevenueReport();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePayment(String id) async {
    try {
      await _api.deletePayment(id);
      _payments.removeWhere((p) => p.id == id);
      await loadRevenueReport();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== REVENUE ====================

  Future<ApiRevenueReport> loadRevenueReport() async {
    try {
      final data = await _api.getRevenueReport();
      _revenueReport = ApiRevenueReport.fromJson(data);
      notifyListeners();
      return _revenueReport;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return ApiRevenueReport.empty();
    }
  }

  Future<ApiRevenueReport> getRevenueByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final data = await _api.getRevenueByDateRange(startDate, endDate);
      return ApiRevenueReport.fromJson(data);
    } catch (e) {
      _error = e.toString();
      return ApiRevenueReport.empty();
    }
  }

  // ==================== EXPENSES ====================

  Future<List<ApiExpense>> getExpenses() async {
    try {
      final data = await _api.getExpensesByGarage();
      _expenses = data.map((e) => ApiExpense.fromJson(e)).toList();
      notifyListeners();
      return _expenses;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<List<ApiExpense>> getTodayExpenses() async {
    try {
      final data = await _api.getTodayExpenses();
      return data.map((e) => ApiExpense.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<List<ApiExpense>> getExpensesByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final data = await _api.getExpensesByDateRange(startDate, endDate);
      return data.map((e) => ApiExpense.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<ApiExpense?> createExpense(Map<String, dynamic> data) async {
    try {
      final response = await _api.createExpense(data);
      final expense = ApiExpense.fromJson(response);
      _expenses.insert(0, expense);
      // Refresh cashbook after creating expense
      await loadCashbook();
      notifyListeners();
      return expense;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateExpense(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateExpense(id, data);
      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index] = ApiExpense.fromJson(response);
      }
      await loadCashbook();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(String id) async {
    try {
      await _api.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      await loadCashbook();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== CASHBOOK (API) ====================

  Future<ApiCashbook> loadCashbook() async {
    try {
      final data = await _api.getCashbook();
      _apiCashbook = ApiCashbook.fromJson(data);
      notifyListeners();
      return _apiCashbook;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return ApiCashbook.empty();
    }
  }

  Future<ApiCashbook> getCashbookByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final data = await _api.getCashbookByDateRange(startDate, endDate);
      return ApiCashbook.fromJson(data);
    } catch (e) {
      _error = e.toString();
      return ApiCashbook.empty();
    }
  }

  /// Create a cashbook credit entry for invoice payment
  Future<bool> createCashbookCreditEntry({
    required double amount,
    required String description,
    required String paymentMethod,
    String? referenceNumber,
    String? partyName,
    String? partyPhone,
    int? invoiceId,
    int? jobCardId,
    String? notes,
    String category = 'INVOICE_PAYMENT',
  }) async {
    try {
      final data = {
        'transactionType': 'CREDIT',
        'category': category,
        'amount': amount,
        'description': description,
        'paymentMethod': paymentMethod,
        if (referenceNumber != null) 'referenceNumber': referenceNumber,
        if (partyName != null) 'partyName': partyName,
        if (partyPhone != null) 'partyPhone': partyPhone,
        if (invoiceId != null) 'invoiceId': invoiceId,
        if (jobCardId != null) 'jobCardId': jobCardId,
        'transactionDate': DateTime.now().toIso8601String().split('T').first,
        if (notes != null) 'notes': notes,
      };

      await _api.createCashbookEntry(data);
      await loadCashbook(); // Refresh cashbook
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Create a cashbook debit entry for expense
  Future<bool> createCashbookDebitEntry({
    required double amount,
    required String description,
    required String paymentMethod,
    String? referenceNumber,
    String? partyName,
    String? partyPhone,
    int? expenseId,
    String? notes,
    String category = 'EXPENSE',
  }) async {
    try {
      final data = {
        'transactionType': 'DEBIT',
        'category': category,
        'amount': amount,
        'description': description,
        'paymentMethod': paymentMethod,
        if (referenceNumber != null) 'referenceNumber': referenceNumber,
        if (partyName != null) 'partyName': partyName,
        if (partyPhone != null) 'partyPhone': partyPhone,
        if (expenseId != null) 'expenseId': expenseId,
        'transactionDate': DateTime.now().toIso8601String().split('T').first,
        if (notes != null) 'notes': notes,
      };

      await _api.createCashbookEntry(data);
      await loadCashbook(); // Refresh cashbook
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== INVOICES ====================

  /// Load all invoices for the current garage
  Future<List<ApiInvoice>> loadInvoices() async {
    try {
      final data = await _api.getInvoicesByGarage();
      _invoices = data.map((i) => ApiInvoice.fromJson(i)).toList();
      _invoices.sort((a, b) {
        final aDate = a.createdAt ?? DateTime(1970);
        final bDate = b.createdAt ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });
      notifyListeners();
      return _invoices;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Get a specific invoice by ID
  Future<ApiInvoice?> getInvoiceById(String id) async {
    try {
      final data = await _api.getInvoice(id);
      return ApiInvoice.fromJson(data);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  /// Get invoices for a specific job card
  Future<List<ApiInvoice>> getInvoicesByJobCard(String jobCardId) async {
    try {
      final data = await _api.getInvoicesByJobCard(jobCardId);
      return data.map((i) => ApiInvoice.fromJson(i)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Create a new invoice
  Future<ApiInvoice?> createInvoice(Map<String, dynamic> data) async {
    try {
      final response = await _api.createInvoice(data);
      final invoice = ApiInvoice.fromJson(response);
      _invoices.insert(0, invoice);
      notifyListeners();
      return invoice;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Create invoice from an existing job card
  Future<ApiInvoice?> createInvoiceFromJobCard(String jobCardId) async {
    try {
      final response = await _api.createInvoiceFromJobCard(jobCardId);
      final invoice = ApiInvoice.fromJson(response);
      _invoices.insert(0, invoice);
      notifyListeners();
      return invoice;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Update an existing invoice
  Future<bool> updateInvoice(String id, Map<String, dynamic> data) async {
    try {
      final response = await _api.updateInvoice(id, data);
      final index = _invoices.indexWhere((i) => i.id == id);
      if (index != -1) {
        _invoices[index] = ApiInvoice.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update invoice status
  Future<bool> updateInvoiceStatus(String id, String status) async {
    try {
      final response = await _api.updateInvoiceStatus(id, status);
      final index = _invoices.indexWhere((i) => i.id == id);
      if (index != -1) {
        _invoices[index] = ApiInvoice.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Mark an invoice as paid
  Future<bool> markInvoicePaid(String id) async {
    try {
      final response = await _api.markInvoicePaid(id);
      final index = _invoices.indexWhere((i) => i.id == id);
      if (index != -1) {
        _invoices[index] = ApiInvoice.fromJson(response);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Add payment to an invoice
  Future<ApiInvoice?> addPaymentToInvoice(
    String invoiceId,
    Map<String, dynamic> paymentData,
  ) async {
    try {
      final response = await _api.addPaymentToInvoice(invoiceId, paymentData);
      final invoice = ApiInvoice.fromJson(response);
      final index = _invoices.indexWhere((i) => i.id == invoiceId);
      if (index != -1) {
        _invoices[index] = invoice;
      }
      notifyListeners();
      return invoice;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Delete an invoice
  Future<bool> deleteInvoice(String id) async {
    try {
      await _api.deleteInvoice(id);
      _invoices.removeWhere((i) => i.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Get invoices by status
  Future<List<ApiInvoice>> getInvoicesByStatus(String status) async {
    try {
      final data = await _api.getInvoicesByStatus(status);
      return data.map((i) => ApiInvoice.fromJson(i)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Get invoices by payment status
  Future<List<ApiInvoice>> getInvoicesByPaymentStatus(String paymentStatus) async {
    try {
      final data = await _api.getInvoicesByPaymentStatus(paymentStatus);
      return data.map((i) => ApiInvoice.fromJson(i)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Get overdue invoices
  Future<List<ApiInvoice>> getOverdueInvoices() async {
    try {
      final data = await _api.getOverdueInvoices();
      return data.map((i) => ApiInvoice.fromJson(i)).toList();
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  /// Get invoice summary
  Future<ApiInvoiceSummary?> getInvoiceSummary() async {
    try {
      final data = await _api.getInvoiceSummary();
      return ApiInvoiceSummary.fromJson(data);
    } catch (e) {
      _error = e.toString();
      return null;
    }
  }

  // ==================== GARAGE PROFILE ====================

  Future<bool> updateGarage(Map<String, dynamic> data) async {
    if (_api.garageId == null) return false;
    try {
      final response = await _api.updateGarage(_api.garageId!, data);
      _garage = ApiGarage.fromJson(response);
      _profile = GarageProfile(
        shopName: _garage!.name,
        address: _garage!.address,
        phone: _garage!.phone,
        email: _garage!.email,
        logoUrl: _garage!.logoUrl,
        gstNumber: _garage!.gstNumber,
        termsAndConditions: _garage!.termsAndConditions,
        invoicePrefix: _garage!.invoicePrefix ?? 'GG',
      );
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ==================== CASHBOOK (Local) ====================

  Future<void> addCashbookEntry(CashbookEntry entry) async {
    _cashbook.insert(0, entry);
    await _storage.saveCashbook(_cashbook);
    notifyListeners();
  }

  Future<void> updateCashbookEntry(CashbookEntry entry) async {
    final index = _cashbook.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _cashbook[index] = entry;
      await _storage.saveCashbook(_cashbook);
      notifyListeners();
    }
  }

  Future<void> deleteCashbookEntry(String entryId) async {
    _cashbook.removeWhere((e) => e.id == entryId);
    await _storage.saveCashbook(_cashbook);
    notifyListeners();
  }

  // ==================== SEARCH ====================

  List<ApiJobCard> searchJobCards(String query) {
    final q = query.toLowerCase();
    return _jobCards.where((job) {
      return (job.customerName?.toLowerCase().contains(q) ?? false) ||
          job.vehicleNumber.toLowerCase().contains(q) ||
          (job.jobNumber?.toLowerCase().contains(q) ?? false) ||
          (job.customerPhone?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  List<ApiSparePart> searchSpareParts(String query) {
    final q = query.toLowerCase();
    return _spareParts.where((item) {
      return item.name.toLowerCase().contains(q) ||
          (item.partNo?.toLowerCase().contains(q) ?? false) ||
          (item.manufacturer?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  // Vehicle history
  List<ApiJobCard> getVehicleHistory(String vehicleNumber) {
    return _jobCards
        .where(
          (j) => j.vehicleNumber.toLowerCase() == vehicleNumber.toLowerCase(),
        )
        .toList();
  }

  // ==================== BACKWARD COMPATIBILITY ALIASES ====================

  // Method aliases (old names -> new names)
  Future<ApiJobCard?> createJobCardApi({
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
    bool flag = false,
    String? assignedMechanicId,
    bool isQuickBill = false,
    String status = 'PENDING',
  }) => createJobCard(
    customerName: customerName,
    customerPhone: customerPhone,
    vehicleNumber: vehicleNumber,
    vehicleType: vehicleType,
    vehicleMake: vehicleMake,
    vehicleModel: vehicleModel,
    variant: variant,
    kmReading: kmReading,
    fuelLevel: fuelLevel,
    complaints: complaints,
    flag: flag,
    assignedMechanicId: assignedMechanicId,
    isQuickBill: isQuickBill,
    status: status,
  );

  Future<bool> updateJobCardApi(ApiJobCard jobCard) => updateJobCard(jobCard);
  Future<bool> deleteJobCardApi(String id) => deleteJobCard(id);
  Future<bool> updateSparePartApi(String id, Map<String, dynamic> data) =>
      updateSparePart(id, data);
  Future<bool> deleteSparePartApi(String id) => deleteSparePart(id);
  Future<bool> updateLubeApi(String id, Map<String, dynamic> data) =>
      updateLube(id, data);
  Future<bool> deleteLubeApi(String id) => deleteLube(id);
  Future<bool> deleteServiceApi(String id) => deleteService(id);

  // No-op for removed toggle
  void setUseApi(bool value) {}

  // Legacy inventory getters (return empty - use API getters instead)
  List<InventoryItem> get spares => [];
  List<InventoryItem> get lubes => [];
  List<InventoryItem> get services => [];
  List<InventoryItem> get inventory => [];

  // Legacy job method stubs (use API methods instead)
  Job? getJobById(String jobId) => null;

  Future<Job> createJob({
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
    throw UnimplementedError('Use createJobCard() for API mode');
  }

  Future<void> updateJob(Job job) async {
    throw UnimplementedError('Use updateJobCard() for API mode');
  }

  Future<void> deleteJob(String jobId) async {
    await deleteJobCard(jobId);
  }

  Future<void> updateJobStatus(String jobId, JobStatus newStatus) async {
    // Use the new API method
    await updateJobCardStatus(jobId, newStatus.apiValue);
  }

  Future<void> addJobItem(String jobId, JobItem item) async {
    throw UnimplementedError('Use updateJobCard() for API mode');
  }

  Future<void> updateJobItem(String jobId, JobItem item) async {
    throw UnimplementedError('Use updateJobCard() for API mode');
  }

  Future<void> removeJobItem(String jobId, String itemId) async {
    throw UnimplementedError('Use updateJobCard() for API mode');
  }

  Future<void> processPayment(
    String jobId,
    double amount,
    PaymentMethod method,
  ) async {
    throw UnimplementedError('Use updateJobCard() for API mode');
  }

  // Legacy inventory method stubs
  Future<void> addInventoryItem(InventoryItem item) async {
    throw UnimplementedError(
      'Use createSparePart/createLube/createService for API mode',
    );
  }

  Future<void> updateInventoryItem(InventoryItem item) async {
    throw UnimplementedError(
      'Use updateSparePart/updateLube/updateService for API mode',
    );
  }

  Future<void> deleteInventoryItem(String itemId) async {
    throw UnimplementedError(
      'Use deleteSparePart/deleteLube/deleteService for API mode',
    );
  }

  Future<void> updateStock(String itemId, double newStock) async {
    throw UnimplementedError('Use updateSparePart/updateLube for API mode');
  }

  // Legacy profile/backup stubs
  Future<void> updateProfile(GarageProfile newProfile) async {
    await updateGarage({
      'name': newProfile.shopName,
      'address': newProfile.address,
      'phoneNumber': newProfile.phone,
      'email': newProfile.email,
      'gstNumber': newProfile.gstNumber,
      'termsAndConditions': newProfile.termsAndConditions,
      'invoicePrefix': newProfile.invoicePrefix,
    });
  }

  Future<Map<String, dynamic>> exportData() async {
    return {'message': 'Export not available in API mode - data is on server'};
  }

  Future<void> importData(Map<String, dynamic> data) async {
    throw UnimplementedError('Import not available in API mode');
  }

  Future<void> factoryReset() async {
    await logout();
  }
}
