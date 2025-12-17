import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _authToken;
  String? _garageId;

  String? get authToken => _authToken;
  String? get garageId => _garageId;
  bool get isAuthenticated => _authToken != null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    _garageId = prefs.getString('garage_id');
  }

  Future<void> setAuthToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> setGarageId(String id) async {
    _garageId = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('garage_id', id);
  }

  Future<void> clearAuth() async {
    _authToken = null;
    _garageId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('garage_id');
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  Future<dynamic> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      await clearAuth();
      throw ApiException('Unauthorized. Please login again.', statusCode: 401);
    } else if (response.statusCode == 404) {
      throw ApiException('Resource not found', statusCode: 404);
    } else {
      String message = 'Request failed';
      try {
        final body = jsonDecode(response.body);
        // Handle various error response formats
        if (body['message'] != null) {
          message = body['message'];
        } else if (body['error'] != null) {
          message = body['error'];
        } else if (body['errors'] != null) {
          // Handle validation errors array
          if (body['errors'] is List) {
            final errors = body['errors'] as List;
            if (errors.isNotEmpty) {
              // Extract field-specific messages if available
              final messages = errors.map((e) {
                if (e is Map) {
                  return e['defaultMessage'] ?? e['message'] ?? e.toString();
                }
                return e.toString();
              }).toList();
              message = messages.join('\n');
            }
          } else if (body['errors'] is Map) {
            final errorMap = body['errors'] as Map;
            final messages = errorMap.entries.map((e) => '${e.key}: ${e.value}').toList();
            message = messages.join('\n');
          }
        }
        // Handle Spring Boot validation error format
        if (body['fieldErrors'] != null && body['fieldErrors'] is List) {
          final fieldErrors = body['fieldErrors'] as List;
          final messages = fieldErrors.map((e) {
            if (e is Map) {
              final field = e['field'] ?? '';
              final msg = e['message'] ?? e['defaultMessage'] ?? '';
              return '$field: $msg';
            }
            return e.toString();
          }).toList();
          if (messages.isNotEmpty) {
            message = messages.join('\n');
          }
        }
      } catch (_) {}
      throw ApiException(message, statusCode: response.statusCode);
    }
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      final response = await http
          .get(uri, headers: _headers)
          .timeout(ApiConfig.connectionTimeout);
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<dynamic> post(String endpoint, {dynamic body}) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final response = await http
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(ApiConfig.connectionTimeout);
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<dynamic> put(String endpoint, {dynamic body}) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final response = await http
          .put(uri, headers: _headers, body: jsonEncode(body))
          .timeout(ApiConfig.connectionTimeout);
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<dynamic> delete(String endpoint) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final response = await http
          .delete(uri, headers: _headers)
          .timeout(ApiConfig.connectionTimeout);
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  Future<dynamic> patch(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
  }) async {
    try {
      var uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      if (queryParams != null) {
        uri = uri.replace(queryParameters: queryParams);
      }
      final response = await http
          .patch(
            uri,
            headers: _headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.connectionTimeout);
      return _handleResponse(response);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error: $e');
    }
  }

  // ==================== AUTH ====================

  Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String name,
    // Garage fields - create new garage during registration
    String? garageName,
    String? garageLogoUrl,
    String? garageAddress,
    String? garagePhoneNumber,
    String? garageEmail,
    String? garageGoogleMapLink,
  }) async {
    final body = <String, dynamic>{
      'name': name,  // API expects 'name'
      'email': email,
      'password': password,
    };

    // Add garage fields if provided
    if (garageName != null && garageName.isNotEmpty) {
      body['garageName'] = garageName;
    }
    if (garageLogoUrl != null && garageLogoUrl.isNotEmpty) {
      body['garageLogoUrl'] = garageLogoUrl;
    }
    if (garageAddress != null && garageAddress.isNotEmpty) {
      body['garageAddress'] = garageAddress;
    }
    if (garagePhoneNumber != null && garagePhoneNumber.isNotEmpty) {
      body['garagePhoneNumber'] = garagePhoneNumber;
    }
    if (garageEmail != null && garageEmail.isNotEmpty) {
      body['garageEmail'] = garageEmail;
    }
    if (garageGoogleMapLink != null && garageGoogleMapLink.isNotEmpty) {
      body['garageGoogleMapLink'] = garageGoogleMapLink;
    }

    return await post(ApiConfig.signup, body: body);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await post(
      ApiConfig.login,
      body: {'email': email, 'password': password},
    );

    if (response['token'] != null) {
      await setAuthToken(response['token']);
    }
    if (response['garageId'] != null) {
      await setGarageId(response['garageId'].toString());
    }

    return response;
  }

  /// Update the current user's garageId
  Future<Map<String, dynamic>> updateUserGarageId(
    String userId,
    int garageId,
  ) async {
    return await put(
      '${ApiConfig.users}/$userId',
      body: {'garageId': garageId},
    );
  }

  // ==================== GARAGE ====================

  Future<List<dynamic>> getGarages() async {
    return await get(ApiConfig.garages) ?? [];
  }

  Future<Map<String, dynamic>> getGarage(String id) async {
    return await get('${ApiConfig.garages}/$id');
  }

  Future<Map<String, dynamic>> createGarage(Map<String, dynamic> data) async {
    return await post(ApiConfig.garages, body: data);
  }

  Future<Map<String, dynamic>> updateGarage(
    String id,
    Map<String, dynamic> data,
  ) async {
    return await put('${ApiConfig.garages}/$id', body: data);
  }

  Future<void> deleteGarage(String id) async {
    await delete('${ApiConfig.garages}/$id');
  }

  // ==================== OWNERS ====================

  Future<List<dynamic>> getOwners() async {
    return await get(ApiConfig.owners) ?? [];
  }

  Future<List<dynamic>> getOwnersByGarage() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.owners}/garage/$_garageId') ?? [];
  }

  Future<Map<String, dynamic>> getOwner(String id) async {
    return await get('${ApiConfig.owners}/$id');
  }

  Future<Map<String, dynamic>> createOwner(Map<String, dynamic> data) async {
    data['garageId'] = _garageId;
    return await post(ApiConfig.owners, body: data);
  }

  Future<Map<String, dynamic>> updateOwner(
    String id,
    Map<String, dynamic> data,
  ) async {
    return await put('${ApiConfig.owners}/$id', body: data);
  }

  Future<void> deleteOwner(String id) async {
    await delete('${ApiConfig.owners}/$id');
  }

  // ==================== TEAM MEMBERS ====================

  Future<List<dynamic>> getAllTeamMembers() async {
    return await get(ApiConfig.teamMembers) ?? [];
  }

  Future<List<dynamic>> getTeamMembers() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.teamMembers}/garage/$_garageId') ?? [];
  }

  Future<Map<String, dynamic>> getTeamMember(String id) async {
    return await get('${ApiConfig.teamMembers}/$id');
  }

  Future<Map<String, dynamic>> createTeamMember(
    Map<String, dynamic> data,
  ) async {
    // garageId should be an integer for the API
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.teamMembers, body: data);
  }

  Future<Map<String, dynamic>> updateTeamMember(
    String id,
    Map<String, dynamic> data,
  ) async {
    // Ensure garageId is included in the update request
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.teamMembers}/$id', body: data);
  }

  Future<void> deleteTeamMember(String id) async {
    await delete('${ApiConfig.teamMembers}/$id');
  }

  // ==================== SPARE PARTS ====================

  Future<List<dynamic>> getSpareParts() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.spareParts}/garage/$_garageId') ?? [];
  }

  Future<List<dynamic>> getLowStockSpareParts() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.spareParts}/garage/$_garageId/low-stock') ??
        [];
  }

  Future<Map<String, dynamic>> getSparePart(String id) async {
    return await get('${ApiConfig.spareParts}/$id');
  }

  Future<Map<String, dynamic>> createSparePart(
    Map<String, dynamic> data,
  ) async {
    // API expects garageId as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.spareParts, body: data);
  }

  Future<Map<String, dynamic>> updateSparePart(
    String id,
    Map<String, dynamic> data,
  ) async {
    // Ensure garageId is included as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.spareParts}/$id', body: data);
  }

  Future<void> deleteSparePart(String id) async {
    await delete('${ApiConfig.spareParts}/$id');
  }

  // ==================== LUBES ====================

  Future<List<dynamic>> getLubes() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.lubes}/garage/$_garageId') ?? [];
  }

  Future<List<dynamic>> getLowStockLubes() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.lubes}/garage/$_garageId/low-stock') ?? [];
  }

  Future<Map<String, dynamic>> getLube(String id) async {
    return await get('${ApiConfig.lubes}/$id');
  }

  Future<Map<String, dynamic>> createLube(Map<String, dynamic> data) async {
    // API expects garageId as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.lubes, body: data);
  }

  Future<Map<String, dynamic>> updateLube(
    String id,
    Map<String, dynamic> data,
  ) async {
    // Ensure garageId is included as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.lubes}/$id', body: data);
  }

  Future<void> deleteLube(String id) async {
    await delete('${ApiConfig.lubes}/$id');
  }

  // ==================== SERVICES ====================

  Future<List<dynamic>> getServices() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.services}/garage/$_garageId') ?? [];
  }

  Future<Map<String, dynamic>> getService(String id) async {
    return await get('${ApiConfig.services}/$id');
  }

  Future<Map<String, dynamic>> createService(Map<String, dynamic> data) async {
    // API expects garageId as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.services, body: data);
  }

  Future<Map<String, dynamic>> updateService(
    String id,
    Map<String, dynamic> data,
  ) async {
    // Ensure garageId is included as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.services}/$id', body: data);
  }

  Future<void> deleteService(String id) async {
    await delete('${ApiConfig.services}/$id');
  }

  // ==================== JOB CARDS ====================

  Future<List<dynamic>> getJobCards() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.jobCards}/garage/$_garageId') ?? [];
  }

  Future<List<dynamic>> getFlaggedJobCards() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.jobCards}/garage/$_garageId/flagged') ?? [];
  }

  Future<List<dynamic>> getCompletedJobCards() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.jobCards}/garage/$_garageId/completed') ?? [];
  }

  Future<List<dynamic>> getPendingJobCards() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.jobCards}/garage/$_garageId/pending') ?? [];
  }

  Future<List<dynamic>> getInProgressJobCards() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.jobCards}/garage/$_garageId/in-progress') ??
        [];
  }

  Future<List<dynamic>> getJobCardsByStatus(String status) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.jobCards}/garage/$_garageId/status',
          queryParams: {'status': status},
        ) ??
        [];
  }

  Future<List<dynamic>> searchJobCards(String vehicleNumber) async {
    return await get(
          '${ApiConfig.jobCards}/search',
          queryParams: {'vehicleNumber': vehicleNumber},
        ) ??
        [];
  }

  Future<Map<String, dynamic>> getJobCard(String id) async {
    return await get('${ApiConfig.jobCards}/$id');
  }

  Future<Map<String, dynamic>> createJobCard(Map<String, dynamic> data) async {
    // API expects garageId as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.jobCards, body: data);
  }

  Future<Map<String, dynamic>> updateJobCard(
    String id,
    Map<String, dynamic> data,
  ) async {
    return await put('${ApiConfig.jobCards}/$id', body: data);
  }

  Future<Map<String, dynamic>> updateJobCardStatus(
    String id,
    String status,
  ) async {
    return await patch(
      '${ApiConfig.jobCards}/$id/status',
      queryParams: {'status': status},
    );
  }

  Future<void> deleteJobCard(String id) async {
    await delete('${ApiConfig.jobCards}/$id');
  }

  // Job Card Status APIs

  /// Start a job card (change status to IN_PROGRESS)
  Future<Map<String, dynamic>> startJobCard(String id) async {
    return await patch('${ApiConfig.jobCards}/$id/start');
  }

  // Job Card Item APIs

  /// Add a single item to a job card
  Future<Map<String, dynamic>> addJobCardItem(
    String jobCardId,
    Map<String, dynamic> itemData,
  ) async {
    return await post('${ApiConfig.jobCards}/$jobCardId/items', body: itemData);
  }

  /// Add multiple items to a job card (bulk)
  Future<Map<String, dynamic>> addJobCardItemsBulk(
    String jobCardId,
    Map<String, dynamic> bulkData,
  ) async {
    return await post('${ApiConfig.jobCards}/$jobCardId/items/bulk', body: bulkData);
  }

  /// Update an item in a job card
  Future<Map<String, dynamic>> updateJobCardItem(
    String jobCardId,
    String itemId,
    Map<String, dynamic> itemData,
  ) async {
    return await put('${ApiConfig.jobCards}/$jobCardId/items/$itemId', body: itemData);
  }

  /// Remove an item from a job card
  Future<void> deleteJobCardItem(String jobCardId, String itemId) async {
    await delete('${ApiConfig.jobCards}/$jobCardId/items/$itemId');
  }

  /// Complete a job card and optionally generate invoice
  Future<Map<String, dynamic>> completeJobCard(
    String id,
    Map<String, dynamic> completionData,
  ) async {
    return await post('${ApiConfig.jobCards}/$id/complete', body: completionData);
  }

  // ==================== PAYMENTS ====================

  Future<List<dynamic>> getPayments() async {
    return await get(ApiConfig.payments) ?? [];
  }

  Future<List<dynamic>> getPaymentsByGarage() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.payments}/garage/$_garageId') ?? [];
  }

  Future<List<dynamic>> getPaymentsByJobCard(String jobCardId) async {
    return await get('${ApiConfig.payments}/job-card/$jobCardId') ?? [];
  }

  Future<Map<String, dynamic>> getPayment(String id) async {
    return await get('${ApiConfig.payments}/$id');
  }

  Future<Map<String, dynamic>> createPayment(Map<String, dynamic> data) async {
    // API expects garageId as integer
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.payments, body: data);
  }

  Future<Map<String, dynamic>> updatePayment(
    String id,
    Map<String, dynamic> data,
  ) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.payments}/$id', body: data);
  }

  Future<void> deletePayment(String id) async {
    await delete('${ApiConfig.payments}/$id');
  }

  // Payment Filter APIs
  Future<List<dynamic>> getTodayPayments() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.payments}/garage/$_garageId/today') ?? [];
  }

  Future<List<dynamic>> getPaymentsByDate(String date) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.payments}/garage/$_garageId/date',
          queryParams: {'date': date},
        ) ??
        [];
  }

  Future<List<dynamic>> getPaymentsByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.payments}/garage/$_garageId/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        [];
  }

  Future<List<dynamic>> getPaymentsByType(String paymentType) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.payments}/garage/$_garageId/type/$paymentType',
        ) ??
        [];
  }

  Future<List<dynamic>> getPaymentsByMethod(String paymentMethod) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.payments}/garage/$_garageId/method/$paymentMethod',
        ) ??
        [];
  }

  // Revenue Report APIs
  Future<Map<String, dynamic>> getRevenueReport() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.payments}/garage/$_garageId/revenue') ?? {};
  }

  Future<Map<String, dynamic>> getRevenueByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return {};
    return await get(
          '${ApiConfig.payments}/garage/$_garageId/revenue/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        {};
  }

  // ==================== EXPENSES ====================

  Future<List<dynamic>> getExpenses() async {
    return await get(ApiConfig.expenses) ?? [];
  }

  Future<List<dynamic>> getExpensesByGarage() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.expenses}/garage/$_garageId') ?? [];
  }

  Future<Map<String, dynamic>> getExpense(String id) async {
    return await get('${ApiConfig.expenses}/$id');
  }

  Future<Map<String, dynamic>> createExpense(Map<String, dynamic> data) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.expenses, body: data);
  }

  Future<Map<String, dynamic>> updateExpense(
    String id,
    Map<String, dynamic> data,
  ) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.expenses}/$id', body: data);
  }

  Future<void> deleteExpense(String id) async {
    await delete('${ApiConfig.expenses}/$id');
  }

  // Expense Filter APIs
  Future<List<dynamic>> getTodayExpenses() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.expenses}/garage/$_garageId/today') ?? [];
  }

  Future<List<dynamic>> getExpensesByDate(String date) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/date',
          queryParams: {'date': date},
        ) ??
        [];
  }

  Future<List<dynamic>> getExpensesByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        [];
  }

  Future<List<dynamic>> getExpensesByCategory(String category) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/category/$category',
        ) ??
        [];
  }

  Future<List<dynamic>> getExpensesByMethod(String paymentMethod) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/method/$paymentMethod',
        ) ??
        [];
  }

  // Expense Summary APIs
  Future<Map<String, dynamic>> getExpenseSummary() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.expenses}/garage/$_garageId/summary') ?? {};
  }

  Future<Map<String, dynamic>> getExpenseSummaryByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return {};
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/summary/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        {};
  }

  // Cashbook APIs (Income vs Expenses)
  Future<Map<String, dynamic>> getCashbook() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.expenses}/garage/$_garageId/cashbook') ?? {};
  }

  Future<Map<String, dynamic>> getCashbookByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return {};
    return await get(
          '${ApiConfig.expenses}/garage/$_garageId/cashbook/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        {};
  }

  // ==================== CASHBOOK ENTRIES ====================

  /// Create a cashbook entry
  Future<Map<String, dynamic>> createCashbookEntry(Map<String, dynamic> data) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.cashbook, body: data);
  }

  /// Create a credit (income) entry
  Future<Map<String, dynamic>> createCashbookCredit(Map<String, dynamic> data) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post('${ApiConfig.cashbook}/credit', body: data);
  }

  /// Create a debit (expense) entry
  Future<Map<String, dynamic>> createCashbookDebit(Map<String, dynamic> data) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post('${ApiConfig.cashbook}/debit', body: data);
  }

  /// Get all cashbook entries for garage
  Future<List<dynamic>> getCashbookEntries() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.cashbook}/garage/$_garageId') ?? [];
  }

  /// Get cashbook entry by ID
  Future<Map<String, dynamic>> getCashbookEntry(String id) async {
    return await get('${ApiConfig.cashbook}/$id');
  }

  /// Update cashbook entry
  Future<Map<String, dynamic>> updateCashbookEntry(
    String id,
    Map<String, dynamic> data,
  ) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.cashbook}/$id', body: data);
  }

  /// Delete cashbook entry
  Future<void> deleteCashbookEntry(String id) async {
    await delete('${ApiConfig.cashbook}/$id');
  }

  /// Get credit (income) entries
  Future<List<dynamic>> getCashbookCreditEntries() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.cashbook}/garage/$_garageId/credit') ?? [];
  }

  /// Get debit (expense) entries
  Future<List<dynamic>> getCashbookDebitEntries() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.cashbook}/garage/$_garageId/debit') ?? [];
  }

  /// Get cashbook balance
  Future<Map<String, dynamic>> getCashbookBalance() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.cashbook}/garage/$_garageId/balance') ?? {};
  }

  /// Get cashbook summary
  Future<Map<String, dynamic>> getCashbookSummary() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.cashbook}/garage/$_garageId/summary') ?? {};
  }

  /// Get today's cashbook summary
  Future<Map<String, dynamic>> getCashbookSummaryToday() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.cashbook}/garage/$_garageId/summary/today') ?? {};
  }

  /// Get monthly cashbook summary
  Future<Map<String, dynamic>> getCashbookSummaryMonthly(int year, int month) async {
    if (_garageId == null) return {};
    return await get(
          '${ApiConfig.cashbook}/garage/$_garageId/summary/monthly',
          queryParams: {'year': year.toString(), 'month': month.toString()},
        ) ??
        {};
  }

  /// Get cashbook entries for today
  Future<List<dynamic>> getCashbookEntriesToday() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.cashbook}/garage/$_garageId/today') ?? [];
  }

  /// Get cashbook entries by date range
  Future<List<dynamic>> getCashbookEntriesByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.cashbook}/garage/$_garageId/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        [];
  }

  /// Get cashbook entries by category
  Future<List<dynamic>> getCashbookEntriesByCategory(String category) async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.cashbook}/garage/$_garageId/category/$category') ?? [];
  }

  // ==================== INVOICES ====================

  /// Get all invoices
  Future<List<dynamic>> getInvoices() async {
    return await get(ApiConfig.invoices) ?? [];
  }

  /// Get invoices by garage
  Future<List<dynamic>> getInvoicesByGarage() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.invoices}/garage/$_garageId') ?? [];
  }

  /// Get a specific invoice by ID
  Future<Map<String, dynamic>> getInvoice(String id) async {
    return await get('${ApiConfig.invoices}/$id');
  }

  /// Get invoices by job card ID
  Future<List<dynamic>> getInvoicesByJobCard(String jobCardId) async {
    return await get('${ApiConfig.invoices}/job-card/$jobCardId') ?? [];
  }

  /// Create a new invoice
  Future<Map<String, dynamic>> createInvoice(Map<String, dynamic> data) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await post(ApiConfig.invoices, body: data);
  }

  /// Create invoice from an existing job card
  Future<Map<String, dynamic>> createInvoiceFromJobCard(String jobCardId) async {
    return await post('${ApiConfig.invoices}/from-job-card/$jobCardId');
  }

  /// Update an existing invoice
  Future<Map<String, dynamic>> updateInvoice(
    String id,
    Map<String, dynamic> data,
  ) async {
    data['garageId'] = int.tryParse(_garageId ?? '') ?? _garageId;
    return await put('${ApiConfig.invoices}/$id', body: data);
  }

  /// Update invoice status
  Future<Map<String, dynamic>> updateInvoiceStatus(
    String id,
    String status,
  ) async {
    return await patch(
      '${ApiConfig.invoices}/$id/status',
      queryParams: {'status': status},
    );
  }

  /// Mark invoice as paid
  Future<Map<String, dynamic>> markInvoicePaid(String id) async {
    return await patch('${ApiConfig.invoices}/$id/mark-paid');
  }

  /// Add payment to invoice
  Future<Map<String, dynamic>> addPaymentToInvoice(
    String id,
    Map<String, dynamic> paymentData,
  ) async {
    return await post('${ApiConfig.invoices}/$id/payments', body: paymentData);
  }

  /// Delete an invoice
  Future<void> deleteInvoice(String id) async {
    await delete('${ApiConfig.invoices}/$id');
  }

  // Invoice Filter APIs

  /// Get invoices by status
  Future<List<dynamic>> getInvoicesByStatus(String status) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.invoices}/garage/$_garageId/status/$status',
        ) ??
        [];
  }

  /// Get invoices by payment status
  Future<List<dynamic>> getInvoicesByPaymentStatus(String paymentStatus) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.invoices}/garage/$_garageId/payment-status/$paymentStatus',
        ) ??
        [];
  }

  /// Get invoices by date range
  Future<List<dynamic>> getInvoicesByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return [];
    return await get(
          '${ApiConfig.invoices}/garage/$_garageId/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        [];
  }

  /// Get overdue invoices
  Future<List<dynamic>> getOverdueInvoices() async {
    if (_garageId == null) return [];
    return await get('${ApiConfig.invoices}/garage/$_garageId/overdue') ?? [];
  }

  // Invoice Summary APIs

  /// Get invoice summary for garage
  Future<Map<String, dynamic>> getInvoiceSummary() async {
    if (_garageId == null) return {};
    return await get('${ApiConfig.invoices}/garage/$_garageId/summary') ?? {};
  }

  /// Get invoice summary by date range
  Future<Map<String, dynamic>> getInvoiceSummaryByDateRange(
    String startDate,
    String endDate,
  ) async {
    if (_garageId == null) return {};
    return await get(
          '${ApiConfig.invoices}/garage/$_garageId/summary/date-range',
          queryParams: {'startDate': startDate, 'endDate': endDate},
        ) ??
        {};
  }
}
