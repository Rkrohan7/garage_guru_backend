// API Response Models for Garage Guru
// Using String IDs for internal app compatibility while mapping to API field names

/// Authentication Response
class AuthResponse {
  final String token;
  final String type;
  final String id;
  final String name;
  final String email;
  final List<String> roles;
  final String? garageId;

  AuthResponse({
    required this.token,
    required this.type,
    required this.id,
    required this.name,
    required this.email,
    required this.roles,
    this.garageId,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] ?? '',
      type: json['type'] ?? 'Bearer',
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      roles: (json['roles'] as List?)?.map((e) => e.toString()).toList() ?? [],
      garageId: json['garageId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'type': type,
      'id': id,
      'name': name,
      'email': email,
      'roles': roles,
      'garageId': garageId,
    };
  }

  bool get isAdmin => roles.contains('ROLE_ADMIN');
}

/// Garage Model
class ApiGarage {
  final String id;
  final String name;
  final String? logoUrl;
  final String? address;
  final String? phoneNumber;
  final String? email;
  final String? googleMapLink;
  final List<ApiOwner> owners;
  // Additional fields for app compatibility
  final String? gstNumber;
  final String? termsAndConditions;
  final String? invoicePrefix;

  ApiGarage({
    required this.id,
    required this.name,
    this.logoUrl,
    this.address,
    this.phoneNumber,
    this.email,
    this.googleMapLink,
    List<ApiOwner>? owners,
    this.gstNumber,
    this.termsAndConditions,
    this.invoicePrefix,
  }) : owners = owners ?? [];

  // Alias for compatibility
  String? get phone => phoneNumber;

  factory ApiGarage.fromJson(Map<String, dynamic> json) {
    return ApiGarage(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      logoUrl: json['logoUrl'],
      address: json['address'],
      phoneNumber: json['phoneNumber'] ?? json['phone'],
      email: json['email'],
      googleMapLink: json['googleMapLink'],
      owners: (json['owners'] as List?)
              ?.map((e) => ApiOwner.fromJson(e))
              .toList() ??
          [],
      gstNumber: json['gstNumber'],
      termsAndConditions: json['termsAndConditions'],
      invoicePrefix: json['invoicePrefix'] ?? 'GG',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logoUrl': logoUrl,
      'address': address,
      'phoneNumber': phoneNumber,
      'email': email,
      'googleMapLink': googleMapLink,
      'gstNumber': gstNumber,
      'termsAndConditions': termsAndConditions,
      'invoicePrefix': invoicePrefix,
    };
  }

  ApiGarage copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? address,
    String? phoneNumber,
    String? email,
    String? googleMapLink,
    List<ApiOwner>? owners,
    String? gstNumber,
    String? termsAndConditions,
    String? invoicePrefix,
  }) {
    return ApiGarage(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      googleMapLink: googleMapLink ?? this.googleMapLink,
      owners: owners ?? this.owners,
      gstNumber: gstNumber ?? this.gstNumber,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
    );
  }
}

/// Owner Model
class ApiOwner {
  final String id;
  final String name;
  final String? phoneNumber;
  final String garageId;
  final String? garageName;

  ApiOwner({
    required this.id,
    required this.name,
    this.phoneNumber,
    required this.garageId,
    this.garageName,
  });

  factory ApiOwner.fromJson(Map<String, dynamic> json) {
    return ApiOwner(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phoneNumber'],
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
      'garageId': garageId,
    };
  }

  ApiOwner copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? garageId,
    String? garageName,
  }) {
    return ApiOwner(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
    );
  }
}

/// Team Member Model
class ApiTeamMember {
  final String id;
  final String name;
  final String? position;
  final String? address;
  final String? pan;
  final String? email;
  final String? contactNumber;
  final DateTime? joiningDate;
  final String garageId;
  final String? garageName;
  // Aliases for compatibility
  final String? phone;
  final String? role;
  final bool isActive;

  ApiTeamMember({
    required this.id,
    required this.name,
    this.position,
    this.address,
    this.pan,
    this.email,
    this.contactNumber,
    this.joiningDate,
    required this.garageId,
    this.garageName,
    this.phone,
    this.role,
    this.isActive = true,
  });

  factory ApiTeamMember.fromJson(Map<String, dynamic> json) {
    return ApiTeamMember(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      position: json['position'],
      address: json['address'],
      pan: json['pan'],
      email: json['email'],
      contactNumber: json['contactNumber'] ?? json['phone'],
      joiningDate: json['joiningDate'] != null
          ? DateTime.tryParse(json['joiningDate'])
          : null,
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      phone: json['contactNumber'] ?? json['phone'],
      role: json['position'] ?? json['role'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'position': position ?? role,
      'address': address,
      'pan': pan,
      'email': email,
      'contactNumber': contactNumber ?? phone,
      'joiningDate': joiningDate?.toIso8601String().split('T').first,
      'garageId': garageId,
    };
  }

  ApiTeamMember copyWith({
    String? id,
    String? name,
    String? position,
    String? address,
    String? pan,
    String? email,
    String? contactNumber,
    DateTime? joiningDate,
    String? garageId,
    String? garageName,
    String? phone,
    String? role,
    bool? isActive,
  }) {
    return ApiTeamMember(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      address: address ?? this.address,
      pan: pan ?? this.pan,
      email: email ?? this.email,
      contactNumber: contactNumber ?? this.contactNumber,
      joiningDate: joiningDate ?? this.joiningDate,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Spare Parts Stock Model
class ApiSparePart {
  final String id;
  final String itemName;
  final String? manufacturer;
  final String? partNo;
  final double stockQuantity;
  final double? minStockAlert;
  final double? purchasePrice;
  final double? sellingPrice;
  final String garageId;
  final String? garageName;
  final bool lowStock;
  final String? unit;

  ApiSparePart({
    required this.id,
    required this.itemName,
    this.manufacturer,
    this.partNo,
    required this.stockQuantity,
    this.minStockAlert,
    this.purchasePrice,
    this.sellingPrice,
    required this.garageId,
    this.garageName,
    this.lowStock = false,
    this.unit,
  });

  // Aliases for compatibility
  String get name => itemName;
  String? get partNumber => partNo;
  bool get isLowStock => lowStock || stockQuantity <= (minStockAlert ?? 0);
  double get stock => stockQuantity;
  double? get minStock => minStockAlert;
  double? get buyPrice => purchasePrice;
  double? get sellPrice => sellingPrice;

  factory ApiSparePart.fromJson(Map<String, dynamic> json) {
    return ApiSparePart(
      id: json['id']?.toString() ?? '',
      itemName: json['itemName'] ?? json['name'] ?? '',
      manufacturer: json['manufacturer'],
      partNo: json['partNo'] ?? json['partNumber'],
      stockQuantity: (json['stockQuantity'] ?? json['stock'] as num?)?.toDouble() ?? 0,
      minStockAlert: (json['minStockAlert'] ?? json['minStock'] as num?)?.toDouble(),
      purchasePrice: (json['purchasePrice'] ?? json['buyPrice'] as num?)?.toDouble(),
      sellingPrice: (json['sellingPrice'] ?? json['sellPrice'] as num?)?.toDouble(),
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      lowStock: json['lowStock'] ?? false,
      unit: json['unit'],
    );
  }

  /// Convert to JSON for API request (POST/PUT /api/spare-parts)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'itemName': itemName,
      'manufacturer': manufacturer,
      'partNo': partNo,
      'stockQuantity': stockQuantity.toInt(),
      'minStockAlert': minStockAlert?.toInt(),
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'garageId': int.tryParse(garageId) ?? garageId,
    };
    data.removeWhere((key, value) => value == null);
    return data;
  }

  ApiSparePart copyWith({
    String? id,
    String? itemName,
    String? manufacturer,
    String? partNo,
    double? stockQuantity,
    double? minStockAlert,
    double? purchasePrice,
    double? sellingPrice,
    String? garageId,
    String? garageName,
    bool? lowStock,
    String? unit,
  }) {
    return ApiSparePart(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      manufacturer: manufacturer ?? this.manufacturer,
      partNo: partNo ?? this.partNo,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      lowStock: lowStock ?? this.lowStock,
      unit: unit ?? this.unit,
    );
  }
}

/// Lubes Stock Model
class ApiLube {
  final String id;
  final String itemName;
  final String? manufacturer;
  final String? partNo;
  final double stockQuantity;
  final double? minStockAlert;
  final double? purchasePrice;
  final double? sellingPrice;
  final String garageId;
  final String? garageName;
  final bool lowStock;
  final String? unit;

  ApiLube({
    required this.id,
    required this.itemName,
    this.manufacturer,
    this.partNo,
    required this.stockQuantity,
    this.minStockAlert,
    this.purchasePrice,
    this.sellingPrice,
    required this.garageId,
    this.garageName,
    this.lowStock = false,
    this.unit,
  });

  // Aliases for compatibility
  String get name => itemName;
  String? get partNumber => partNo;
  bool get isLowStock => lowStock || stockQuantity <= (minStockAlert ?? 0);
  double get stock => stockQuantity;
  double? get minStock => minStockAlert;
  double? get buyPrice => purchasePrice;
  double? get sellPrice => sellingPrice;

  factory ApiLube.fromJson(Map<String, dynamic> json) {
    return ApiLube(
      id: json['id']?.toString() ?? '',
      itemName: json['itemName'] ?? json['name'] ?? '',
      manufacturer: json['manufacturer'],
      partNo: json['partNo'] ?? json['partNumber'],
      stockQuantity: (json['stockQuantity'] ?? json['stock'] as num?)?.toDouble() ?? 0,
      minStockAlert: (json['minStockAlert'] ?? json['minStock'] as num?)?.toDouble(),
      purchasePrice: (json['purchasePrice'] ?? json['buyPrice'] as num?)?.toDouble(),
      sellingPrice: (json['sellingPrice'] ?? json['sellPrice'] as num?)?.toDouble(),
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      lowStock: json['lowStock'] ?? false,
      unit: json['unit'] ?? 'L',
    );
  }

  /// Convert to JSON for API request (POST/PUT /api/lubes)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'itemName': itemName,
      'manufacturer': manufacturer,
      'partNo': partNo,
      'stockQuantity': stockQuantity.toInt(),
      'minStockAlert': minStockAlert?.toInt(),
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'garageId': int.tryParse(garageId) ?? garageId,
    };
    data.removeWhere((key, value) => value == null);
    return data;
  }

  ApiLube copyWith({
    String? id,
    String? itemName,
    String? manufacturer,
    String? partNo,
    double? stockQuantity,
    double? minStockAlert,
    double? purchasePrice,
    double? sellingPrice,
    String? garageId,
    String? garageName,
    bool? lowStock,
    String? unit,
  }) {
    return ApiLube(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      manufacturer: manufacturer ?? this.manufacturer,
      partNo: partNo ?? this.partNo,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      lowStock: lowStock ?? this.lowStock,
      unit: unit ?? this.unit,
    );
  }
}

/// Service Model
class ApiServiceItem {
  final String id;
  final String name;
  final double? price;
  final String garageId;
  final String? garageName;
  final String? description;

  ApiServiceItem({
    required this.id,
    required this.name,
    this.price,
    required this.garageId,
    this.garageName,
    this.description,
  });

  factory ApiServiceItem.fromJson(Map<String, dynamic> json) {
    return ApiServiceItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble(),
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      description: json['description'],
    );
  }

  /// Convert to JSON for API request (POST/PUT /api/services)
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'name': name,
      'price': price,
      'garageId': int.tryParse(garageId) ?? garageId,
    };
    data.removeWhere((key, value) => value == null);
    return data;
  }

  ApiServiceItem copyWith({
    String? id,
    String? name,
    double? price,
    String? garageId,
    String? garageName,
    String? description,
  }) {
    return ApiServiceItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      description: description ?? this.description,
    );
  }
}

/// Job Card Item Model (for line items in job cards)
class ApiJobCardItem {
  final String? id;
  final String itemId;
  final String itemType; // 'spare', 'lube', 'service'
  final String name;
  final double quantity;
  final double unitPrice;
  final String? unit;

  ApiJobCardItem({
    this.id,
    required this.itemId,
    required this.itemType,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.unit,
  });

  double get total => quantity * unitPrice;

  factory ApiJobCardItem.fromJson(Map<String, dynamic> json) {
    return ApiJobCardItem(
      id: json['id']?.toString(),
      itemId: json['itemId']?.toString() ?? '',
      itemType: json['itemType'] ?? 'service',
      name: json['name'] ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      unit: json['unit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemType': itemType,
      'name': name,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unit': unit,
    };
  }
}

/// Job Card Model
class ApiJobCard {
  final String id;
  final String? vehicleType;
  final String vehicleNumberPlate;
  final String? make;
  final String? model;
  final String? variant;
  final int? kmReading;
  final String? fuelLevel;
  final String? jobNotes;
  final bool flag;
  final String? customerName;
  final String? customerPhone;
  final String garageId;
  final String? garageName;
  // Additional fields for app compatibility
  final String? jobNumber;
  final String status;
  final List<ApiJobCardItem> items;
  final double discount;
  final double amountPaid;
  final String? paymentMethod;
  final String? assignedMechanicId;
  final String? assignedMechanicName;
  final bool isQuickBill;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final DateTime? closedAt;
  // Stored total from backend (for completed jobs where items might not be returned)
  final double? _storedTotal;
  final double? _storedSubtotal;

  ApiJobCard({
    required this.id,
    this.vehicleType,
    required this.vehicleNumberPlate,
    this.make,
    this.model,
    this.variant,
    this.kmReading,
    this.fuelLevel,
    this.jobNotes,
    this.flag = false,
    this.customerName,
    this.customerPhone,
    required this.garageId,
    this.garageName,
    this.jobNumber,
    this.status = 'PENDING',  // API uses PENDING, IN_PROGRESS, COMPLETED
    List<ApiJobCardItem>? items,
    this.discount = 0,
    this.amountPaid = 0,
    this.paymentMethod,
    this.assignedMechanicId,
    this.assignedMechanicName,
    this.isQuickBill = false,
    DateTime? createdAt,
    this.updatedAt,
    this.completedAt,
    this.closedAt,
    double? storedTotal,
    double? storedSubtotal,
  })  : items = items ?? [],
        createdAt = createdAt ?? DateTime.now(),
        _storedTotal = storedTotal,
        _storedSubtotal = storedSubtotal;

  // Aliases for compatibility
  String get vehicleNumber => vehicleNumberPlate;
  String? get vehicleMake => make;
  String? get vehicleModel => model;
  String? get complaints => jobNotes;
  bool get isFlagged => flag;

  // Calculate subtotal from items, or use stored value if items are empty
  double get subtotal {
    final calculated = items.fold(0.0, (sum, item) => sum + item.total);
    if (calculated > 0) return calculated;
    return _storedSubtotal ?? calculated;
  }

  // Calculate total, or use stored value if items are empty
  double get total {
    final calculated = subtotal - discount;
    if (calculated > 0) return calculated;
    return _storedTotal ?? calculated;
  }

  double get balanceDue => total - amountPaid;
  bool get isPaid => status.toUpperCase() == 'COMPLETED' && balanceDue <= 0;

  // Status helpers - API uses PENDING, IN_PROGRESS, COMPLETED
  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isInProgress => status.toUpperCase() == 'IN_PROGRESS';
  bool get isCompleted => status.toUpperCase() == 'COMPLETED';

  List<ApiJobCardItem> get spares =>
      items.where((i) => i.itemType == 'spare').toList();
  List<ApiJobCardItem> get lubes =>
      items.where((i) => i.itemType == 'lube').toList();
  List<ApiJobCardItem> get services =>
      items.where((i) => i.itemType == 'service').toList();

  String get documentTitle {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'ESTIMATE';
      case 'IN_PROGRESS':
        return 'JOB CARD';
      case 'COMPLETED':
        return 'INVOICE';
      default:
        return 'JOB CARD';
    }
  }

  factory ApiJobCard.fromJson(Map<String, dynamic> json) {
    return ApiJobCard(
      id: json['id']?.toString() ?? '',
      vehicleType: json['vehicleType'],
      vehicleNumberPlate:
          json['vehicleNumberPlate'] ?? json['vehicleNumber'] ?? '',
      make: json['make'] ?? json['vehicleMake'],
      model: json['model'] ?? json['vehicleModel'],
      variant: json['variant'],
      kmReading: json['kmReading'],
      fuelLevel: json['fuelLevel'],
      jobNotes: json['jobNotes'] ?? json['complaints'],
      flag: json['flag'] ?? json['isFlagged'] ?? false,
      customerName: json['customerName'] ?? 'Walk-in',
      customerPhone: json['customerPhone'],
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      jobNumber: json['jobNumber'],
      status: json['status'] ?? 'estimate',
      items: (json['items'] as List?)
              ?.map((i) => ApiJobCardItem.fromJson(i))
              .toList() ??
          [],
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['paymentMethod'],
      assignedMechanicId: json['assignedMechanicId']?.toString(),
      assignedMechanicName: json['assignedMechanicName'],
      isQuickBill: json['isQuickBill'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      updatedAt:
          json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt']) : null,
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'])
          : null,
      closedAt:
          json['closedAt'] != null ? DateTime.tryParse(json['closedAt']) : null,
      // Store total/subtotal from backend for completed jobs
      storedTotal: (json['total'] as num?)?.toDouble(),
      storedSubtotal: (json['subtotal'] as num?)?.toDouble(),
    );
  }

  /// Convert to JSON for API request (PUT /api/job-cards/{id})
  /// Only includes fields accepted by the API
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'vehicleType': vehicleType,
      'vehicleNumberPlate': vehicleNumberPlate,
      'make': make,
      'model': model,
      'variant': variant,
      'kmReading': kmReading,
      'fuelLevel': fuelLevel,
      'jobNotes': jobNotes,
      'flag': flag,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'garageId': int.tryParse(garageId) ?? garageId,
    };
    // Remove null values
    data.removeWhere((key, value) => value == null);
    return data;
  }

  /// Convert to JSON with all app fields (for local storage/state)
  Map<String, dynamic> toFullJson() {
    return {
      'id': id,
      'vehicleType': vehicleType,
      'vehicleNumberPlate': vehicleNumberPlate,
      'make': make,
      'model': model,
      'variant': variant,
      'kmReading': kmReading,
      'fuelLevel': fuelLevel,
      'jobNotes': jobNotes,
      'flag': flag,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'garageId': garageId,
      'garageName': garageName,
      'jobNumber': jobNumber,
      'status': status,
      'items': items.map((i) => i.toJson()).toList(),
      'discount': discount,
      'amountPaid': amountPaid,
      'paymentMethod': paymentMethod,
      'assignedMechanicId': assignedMechanicId,
      'assignedMechanicName': assignedMechanicName,
      'isQuickBill': isQuickBill,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
    };
  }

  ApiJobCard copyWith({
    String? id,
    String? vehicleType,
    String? vehicleNumberPlate,
    String? make,
    String? model,
    String? variant,
    int? kmReading,
    String? fuelLevel,
    String? jobNotes,
    bool? flag,
    String? customerName,
    String? customerPhone,
    String? garageId,
    String? garageName,
    String? jobNumber,
    String? status,
    List<ApiJobCardItem>? items,
    double? discount,
    double? amountPaid,
    String? paymentMethod,
    String? assignedMechanicId,
    String? assignedMechanicName,
    bool? isQuickBill,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? closedAt,
    double? storedTotal,
    double? storedSubtotal,
  }) {
    return ApiJobCard(
      id: id ?? this.id,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleNumberPlate: vehicleNumberPlate ?? this.vehicleNumberPlate,
      make: make ?? this.make,
      model: model ?? this.model,
      variant: variant ?? this.variant,
      kmReading: kmReading ?? this.kmReading,
      fuelLevel: fuelLevel ?? this.fuelLevel,
      jobNotes: jobNotes ?? this.jobNotes,
      flag: flag ?? this.flag,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      garageId: garageId ?? this.garageId,
      garageName: garageName ?? this.garageName,
      jobNumber: jobNumber ?? this.jobNumber,
      status: status ?? this.status,
      items: items ?? this.items,
      discount: discount ?? this.discount,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      assignedMechanicId: assignedMechanicId ?? this.assignedMechanicId,
      assignedMechanicName: assignedMechanicName ?? this.assignedMechanicName,
      isQuickBill: isQuickBill ?? this.isQuickBill,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      storedTotal: storedTotal ?? _storedTotal,
      storedSubtotal: storedSubtotal ?? _storedSubtotal,
    );
  }
}

/// Payment Model
class ApiPayment {
  final String id;
  final String? jobCardId;
  final String? vehicleNumberPlate;
  final double amount;
  final String paymentMethod; // CASH, CARD, UPI, BANK_TRANSFER
  final String paymentType; // SERVICE, SPARE_PART, LUBE, OTHER
  final String? description;
  final String? customerName;
  final String? customerPhone;
  final String? vehicleNumber;
  final String? invoiceNumber;
  final DateTime? paymentDate;
  final DateTime? createdAt;
  final String garageId;
  final String? garageName;

  ApiPayment({
    required this.id,
    this.jobCardId,
    this.vehicleNumberPlate,
    required this.amount,
    required this.paymentMethod,
    required this.paymentType,
    this.description,
    this.customerName,
    this.customerPhone,
    this.vehicleNumber,
    this.invoiceNumber,
    this.paymentDate,
    this.createdAt,
    required this.garageId,
    this.garageName,
  });

  factory ApiPayment.fromJson(Map<String, dynamic> json) {
    return ApiPayment(
      id: json['id']?.toString() ?? '',
      jobCardId: json['jobCardId']?.toString(),
      vehicleNumberPlate: json['vehicleNumberPlate'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: json['paymentMethod'] ?? 'CASH',
      paymentType: json['paymentType'] ?? 'SERVICE',
      description: json['description'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      vehicleNumber: json['vehicleNumber'],
      invoiceNumber: json['invoiceNumber'],
      paymentDate: json['paymentDate'] != null
          ? DateTime.tryParse(json['paymentDate'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'amount': amount,
      'paymentMethod': paymentMethod,
      'paymentType': paymentType,
    };
    if (jobCardId != null) data['jobCardId'] = int.tryParse(jobCardId!) ?? jobCardId;
    if (description != null) data['description'] = description;
    if (customerName != null) data['customerName'] = customerName;
    if (customerPhone != null) data['customerPhone'] = customerPhone;
    if (vehicleNumber != null) data['vehicleNumber'] = vehicleNumber;
    if (invoiceNumber != null) data['invoiceNumber'] = invoiceNumber;
    if (paymentDate != null) {
      data['paymentDate'] = paymentDate!.toIso8601String().split('T').first;
    }
    return data;
  }

  // Helper to get payment method display name
  String get paymentMethodDisplay {
    switch (paymentMethod) {
      case 'CASH':
        return 'Cash';
      case 'CARD':
        return 'Card';
      case 'UPI':
        return 'UPI';
      case 'BANK_TRANSFER':
        return 'Bank Transfer';
      default:
        return paymentMethod;
    }
  }

  // Helper to get payment type display name
  String get paymentTypeDisplay {
    switch (paymentType) {
      case 'SERVICE':
        return 'Service';
      case 'SPARE_PART':
        return 'Spare Part';
      case 'LUBE':
        return 'Lube';
      case 'OTHER':
        return 'Other';
      default:
        return paymentType;
    }
  }
}

/// Revenue Report Model
class ApiRevenueReport {
  final String garageId;
  final String? garageName;
  final double totalRevenue;
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;
  final double yearRevenue;
  final int totalTransactions;
  final int todayTransactions;
  final double serviceRevenue;
  final double sparePartRevenue;
  final double lubeRevenue;
  final double otherRevenue;
  final double cashRevenue;
  final double cardRevenue;
  final double upiRevenue;
  final double bankTransferRevenue;
  final DateTime? fromDate;
  final DateTime? toDate;

  ApiRevenueReport({
    required this.garageId,
    this.garageName,
    this.totalRevenue = 0,
    this.todayRevenue = 0,
    this.weekRevenue = 0,
    this.monthRevenue = 0,
    this.yearRevenue = 0,
    this.totalTransactions = 0,
    this.todayTransactions = 0,
    this.serviceRevenue = 0,
    this.sparePartRevenue = 0,
    this.lubeRevenue = 0,
    this.otherRevenue = 0,
    this.cashRevenue = 0,
    this.cardRevenue = 0,
    this.upiRevenue = 0,
    this.bankTransferRevenue = 0,
    this.fromDate,
    this.toDate,
  });

  factory ApiRevenueReport.fromJson(Map<String, dynamic> json) {
    return ApiRevenueReport(
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0,
      todayRevenue: (json['todayRevenue'] as num?)?.toDouble() ?? 0,
      weekRevenue: (json['weekRevenue'] as num?)?.toDouble() ?? 0,
      monthRevenue: (json['monthRevenue'] as num?)?.toDouble() ?? 0,
      yearRevenue: (json['yearRevenue'] as num?)?.toDouble() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      todayTransactions: (json['todayTransactions'] as num?)?.toInt() ?? 0,
      serviceRevenue: (json['serviceRevenue'] as num?)?.toDouble() ?? 0,
      sparePartRevenue: (json['sparePartRevenue'] as num?)?.toDouble() ?? 0,
      lubeRevenue: (json['lubeRevenue'] as num?)?.toDouble() ?? 0,
      otherRevenue: (json['otherRevenue'] as num?)?.toDouble() ?? 0,
      cashRevenue: (json['cashRevenue'] as num?)?.toDouble() ?? 0,
      cardRevenue: (json['cardRevenue'] as num?)?.toDouble() ?? 0,
      upiRevenue: (json['upiRevenue'] as num?)?.toDouble() ?? 0,
      bankTransferRevenue: (json['bankTransferRevenue'] as num?)?.toDouble() ?? 0,
      fromDate: json['fromDate'] != null ? DateTime.tryParse(json['fromDate']) : null,
      toDate: json['toDate'] != null ? DateTime.tryParse(json['toDate']) : null,
    );
  }

  // Empty report for default state
  factory ApiRevenueReport.empty() {
    return ApiRevenueReport(garageId: '');
  }

  bool get isEmpty => totalRevenue == 0 && totalTransactions == 0;
}

/// Expense Model
class ApiExpense {
  final String id;
  final String title;
  final String? description;
  final double amount;
  final String category; // RENT, SALARY, UTILITIES, MAINTENANCE, INVENTORY, FUEL, TOOLS, MARKETING, INSURANCE, TAX, OTHER
  final String paymentMethod; // CASH, CARD, UPI, BANK_TRANSFER
  final String? vendorName;
  final String? receiptNumber;
  final DateTime? expenseDate;
  final DateTime? createdAt;
  final String garageId;
  final String? garageName;

  ApiExpense({
    required this.id,
    required this.title,
    this.description,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    this.vendorName,
    this.receiptNumber,
    this.expenseDate,
    this.createdAt,
    required this.garageId,
    this.garageName,
  });

  factory ApiExpense.fromJson(Map<String, dynamic> json) {
    return ApiExpense(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      category: json['category'] ?? 'OTHER',
      paymentMethod: json['paymentMethod'] ?? 'CASH',
      vendorName: json['vendorName'],
      receiptNumber: json['receiptNumber'],
      expenseDate: json['expenseDate'] != null
          ? DateTime.tryParse(json['expenseDate'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'title': title,
      'amount': amount,
      'category': category,
      'paymentMethod': paymentMethod,
    };
    if (description != null) data['description'] = description;
    if (vendorName != null) data['vendorName'] = vendorName;
    if (receiptNumber != null) data['receiptNumber'] = receiptNumber;
    if (expenseDate != null) {
      data['expenseDate'] = expenseDate!.toIso8601String().split('T').first;
    }
    return data;
  }

  String get categoryDisplay {
    switch (category) {
      case 'RENT': return 'Rent';
      case 'SALARY': return 'Salary';
      case 'UTILITIES': return 'Utilities';
      case 'MAINTENANCE': return 'Maintenance';
      case 'INVENTORY': return 'Inventory';
      case 'FUEL': return 'Fuel';
      case 'TOOLS': return 'Tools';
      case 'MARKETING': return 'Marketing';
      case 'INSURANCE': return 'Insurance';
      case 'TAX': return 'Tax';
      case 'OTHER': return 'Other';
      default: return category;
    }
  }

  String get paymentMethodDisplay {
    switch (paymentMethod) {
      case 'CASH': return 'Cash';
      case 'CARD': return 'Card';
      case 'UPI': return 'UPI';
      case 'BANK_TRANSFER': return 'Bank Transfer';
      default: return paymentMethod;
    }
  }
}

/// Expense Summary Model
class ApiExpenseSummary {
  final String garageId;
  final String? garageName;
  final double totalExpenses;
  final double todayExpenses;
  final double weekExpenses;
  final double monthExpenses;
  final double yearExpenses;
  final int totalTransactions;
  final int todayTransactions;
  final double rentExpenses;
  final double salaryExpenses;
  final double utilitiesExpenses;
  final double maintenanceExpenses;
  final double inventoryExpenses;
  final double fuelExpenses;
  final double toolsExpenses;
  final double marketingExpenses;
  final double insuranceExpenses;
  final double taxExpenses;
  final double otherExpenses;
  final double cashExpenses;
  final double cardExpenses;
  final double upiExpenses;
  final double bankTransferExpenses;
  final DateTime? fromDate;
  final DateTime? toDate;

  ApiExpenseSummary({
    required this.garageId,
    this.garageName,
    this.totalExpenses = 0,
    this.todayExpenses = 0,
    this.weekExpenses = 0,
    this.monthExpenses = 0,
    this.yearExpenses = 0,
    this.totalTransactions = 0,
    this.todayTransactions = 0,
    this.rentExpenses = 0,
    this.salaryExpenses = 0,
    this.utilitiesExpenses = 0,
    this.maintenanceExpenses = 0,
    this.inventoryExpenses = 0,
    this.fuelExpenses = 0,
    this.toolsExpenses = 0,
    this.marketingExpenses = 0,
    this.insuranceExpenses = 0,
    this.taxExpenses = 0,
    this.otherExpenses = 0,
    this.cashExpenses = 0,
    this.cardExpenses = 0,
    this.upiExpenses = 0,
    this.bankTransferExpenses = 0,
    this.fromDate,
    this.toDate,
  });

  factory ApiExpenseSummary.fromJson(Map<String, dynamic> json) {
    return ApiExpenseSummary(
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
      todayExpenses: (json['todayExpenses'] as num?)?.toDouble() ?? 0,
      weekExpenses: (json['weekExpenses'] as num?)?.toDouble() ?? 0,
      monthExpenses: (json['monthExpenses'] as num?)?.toDouble() ?? 0,
      yearExpenses: (json['yearExpenses'] as num?)?.toDouble() ?? 0,
      totalTransactions: (json['totalTransactions'] as num?)?.toInt() ?? 0,
      todayTransactions: (json['todayTransactions'] as num?)?.toInt() ?? 0,
      rentExpenses: (json['rentExpenses'] as num?)?.toDouble() ?? 0,
      salaryExpenses: (json['salaryExpenses'] as num?)?.toDouble() ?? 0,
      utilitiesExpenses: (json['utilitiesExpenses'] as num?)?.toDouble() ?? 0,
      maintenanceExpenses: (json['maintenanceExpenses'] as num?)?.toDouble() ?? 0,
      inventoryExpenses: (json['inventoryExpenses'] as num?)?.toDouble() ?? 0,
      fuelExpenses: (json['fuelExpenses'] as num?)?.toDouble() ?? 0,
      toolsExpenses: (json['toolsExpenses'] as num?)?.toDouble() ?? 0,
      marketingExpenses: (json['marketingExpenses'] as num?)?.toDouble() ?? 0,
      insuranceExpenses: (json['insuranceExpenses'] as num?)?.toDouble() ?? 0,
      taxExpenses: (json['taxExpenses'] as num?)?.toDouble() ?? 0,
      otherExpenses: (json['otherExpenses'] as num?)?.toDouble() ?? 0,
      cashExpenses: (json['cashExpenses'] as num?)?.toDouble() ?? 0,
      cardExpenses: (json['cardExpenses'] as num?)?.toDouble() ?? 0,
      upiExpenses: (json['upiExpenses'] as num?)?.toDouble() ?? 0,
      bankTransferExpenses: (json['bankTransferExpenses'] as num?)?.toDouble() ?? 0,
      fromDate: json['fromDate'] != null ? DateTime.tryParse(json['fromDate']) : null,
      toDate: json['toDate'] != null ? DateTime.tryParse(json['toDate']) : null,
    );
  }

  factory ApiExpenseSummary.empty() {
    return ApiExpenseSummary(garageId: '');
  }
}

/// Cashbook Model (Income vs Expenses)
class ApiCashbook {
  final String garageId;
  final String? garageName;
  final double totalIncome;
  final double todayIncome;
  final double weekIncome;
  final double monthIncome;
  final double yearIncome;
  final int totalIncomeTransactions;
  final double totalExpenses;
  final double todayExpenses;
  final double weekExpenses;
  final double monthExpenses;
  final double yearExpenses;
  final int totalExpenseTransactions;
  final double totalNet;
  final double todayNet;
  final double weekNet;
  final double monthNet;
  final double yearNet;
  final bool totalProfit;
  final bool todayProfit;
  final bool weekProfit;
  final bool monthProfit;
  final bool yearProfit;
  final DateTime? fromDate;
  final DateTime? toDate;

  ApiCashbook({
    required this.garageId,
    this.garageName,
    this.totalIncome = 0,
    this.todayIncome = 0,
    this.weekIncome = 0,
    this.monthIncome = 0,
    this.yearIncome = 0,
    this.totalIncomeTransactions = 0,
    this.totalExpenses = 0,
    this.todayExpenses = 0,
    this.weekExpenses = 0,
    this.monthExpenses = 0,
    this.yearExpenses = 0,
    this.totalExpenseTransactions = 0,
    this.totalNet = 0,
    this.todayNet = 0,
    this.weekNet = 0,
    this.monthNet = 0,
    this.yearNet = 0,
    this.totalProfit = true,
    this.todayProfit = true,
    this.weekProfit = true,
    this.monthProfit = true,
    this.yearProfit = true,
    this.fromDate,
    this.toDate,
  });

  factory ApiCashbook.fromJson(Map<String, dynamic> json) {
    return ApiCashbook(
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      totalIncome: (json['totalIncome'] as num?)?.toDouble() ?? 0,
      todayIncome: (json['todayIncome'] as num?)?.toDouble() ?? 0,
      weekIncome: (json['weekIncome'] as num?)?.toDouble() ?? 0,
      monthIncome: (json['monthIncome'] as num?)?.toDouble() ?? 0,
      yearIncome: (json['yearIncome'] as num?)?.toDouble() ?? 0,
      totalIncomeTransactions: (json['totalIncomeTransactions'] as num?)?.toInt() ?? 0,
      totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0,
      todayExpenses: (json['todayExpenses'] as num?)?.toDouble() ?? 0,
      weekExpenses: (json['weekExpenses'] as num?)?.toDouble() ?? 0,
      monthExpenses: (json['monthExpenses'] as num?)?.toDouble() ?? 0,
      yearExpenses: (json['yearExpenses'] as num?)?.toDouble() ?? 0,
      totalExpenseTransactions: (json['totalExpenseTransactions'] as num?)?.toInt() ?? 0,
      totalNet: (json['totalNet'] as num?)?.toDouble() ?? 0,
      todayNet: (json['todayNet'] as num?)?.toDouble() ?? 0,
      weekNet: (json['weekNet'] as num?)?.toDouble() ?? 0,
      monthNet: (json['monthNet'] as num?)?.toDouble() ?? 0,
      yearNet: (json['yearNet'] as num?)?.toDouble() ?? 0,
      totalProfit: json['totalProfit'] ?? true,
      todayProfit: json['todayProfit'] ?? true,
      weekProfit: json['weekProfit'] ?? true,
      monthProfit: json['monthProfit'] ?? true,
      yearProfit: json['yearProfit'] ?? true,
      fromDate: json['fromDate'] != null ? DateTime.tryParse(json['fromDate']) : null,
      toDate: json['toDate'] != null ? DateTime.tryParse(json['toDate']) : null,
    );
  }

  factory ApiCashbook.empty() {
    return ApiCashbook(garageId: '');
  }

  bool get isEmpty => totalIncome == 0 && totalExpenses == 0;
}

/// Invoice Item Model
class ApiInvoiceItem {
  final String? id;
  final String itemType; // SPARE_PART, LUBE, SERVICE, LABOUR, OTHER
  final String itemName;
  final String? itemCode;
  final String? description;
  final double quantity;
  final double unitPrice;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final String? sparePartStockId;
  final String? lubeStockId;
  final String? serviceStockId;

  ApiInvoiceItem({
    this.id,
    required this.itemType,
    required this.itemName,
    this.itemCode,
    this.description,
    this.quantity = 1,
    required this.unitPrice,
    this.discountAmount = 0,
    this.taxAmount = 0,
    double? totalAmount,
    this.sparePartStockId,
    this.lubeStockId,
    this.serviceStockId,
  }) : totalAmount = totalAmount ?? (quantity * unitPrice - discountAmount + taxAmount);

  factory ApiInvoiceItem.fromJson(Map<String, dynamic> json) {
    return ApiInvoiceItem(
      id: json['id']?.toString(),
      itemType: json['itemType'] ?? 'OTHER',
      itemName: json['itemName'] ?? '',
      itemCode: json['itemCode'],
      description: json['description'],
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble(),
      sparePartStockId: json['sparePartStockId']?.toString(),
      lubeStockId: json['lubeStockId']?.toString(),
      serviceStockId: json['serviceStockId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'itemType': itemType,
      'itemName': itemName,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
    if (itemCode != null) data['itemCode'] = itemCode;
    if (description != null) data['description'] = description;
    if (discountAmount > 0) data['discountAmount'] = discountAmount;
    if (taxAmount > 0) data['taxAmount'] = taxAmount;
    if (sparePartStockId != null) data['sparePartStockId'] = int.tryParse(sparePartStockId!) ?? sparePartStockId;
    if (lubeStockId != null) data['lubeStockId'] = int.tryParse(lubeStockId!) ?? lubeStockId;
    if (serviceStockId != null) data['serviceStockId'] = int.tryParse(serviceStockId!) ?? serviceStockId;
    return data;
  }

  String get itemTypeDisplay {
    switch (itemType) {
      case 'SPARE_PART': return 'Spare Part';
      case 'LUBE': return 'Lube';
      case 'SERVICE': return 'Service';
      case 'LABOUR': return 'Labour';
      case 'OTHER': return 'Other';
      default: return itemType;
    }
  }
}

/// Invoice Model
class ApiInvoice {
  final String id;
  final String invoiceNumber;
  final String? jobCardId;
  final String garageId;
  final String? garageName;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? customerAddress;
  final String? vehicleNumber;
  final String? vehicleMake;
  final String? vehicleModel;
  final List<ApiInvoiceItem> items;
  final int totalItems;
  final double subtotal;
  final double discountAmount;
  final double discountPercentage;
  final double taxAmount;
  final double taxPercentage;
  final double totalAmount;
  final double paidAmount;
  final double dueAmount;
  final String status; // DRAFT, SENT, PAID, PARTIALLY_PAID, OVERDUE, CANCELLED
  final String paymentStatus; // UNPAID, PARTIAL, PAID
  final DateTime? invoiceDate;
  final DateTime? dueDate;
  final DateTime? paidDate;
  final String? notes;
  final String? termsAndConditions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ApiInvoice({
    required this.id,
    required this.invoiceNumber,
    this.jobCardId,
    required this.garageId,
    this.garageName,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.customerAddress,
    this.vehicleNumber,
    this.vehicleMake,
    this.vehicleModel,
    List<ApiInvoiceItem>? items,
    this.totalItems = 0,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.discountPercentage = 0,
    this.taxAmount = 0,
    this.taxPercentage = 0,
    this.totalAmount = 0,
    this.paidAmount = 0,
    this.dueAmount = 0,
    this.status = 'DRAFT',
    this.paymentStatus = 'UNPAID',
    this.invoiceDate,
    this.dueDate,
    this.paidDate,
    this.notes,
    this.termsAndConditions,
    this.createdAt,
    this.updatedAt,
  }) : items = items ?? [];

  factory ApiInvoice.fromJson(Map<String, dynamic> json) {
    return ApiInvoice(
      id: json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber'] ?? '',
      jobCardId: json['jobCardId']?.toString(),
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      customerEmail: json['customerEmail'],
      customerAddress: json['customerAddress'],
      vehicleNumber: json['vehicleNumber'],
      vehicleMake: json['vehicleMake'],
      vehicleModel: json['vehicleModel'],
      items: (json['items'] as List?)
              ?.map((i) => ApiInvoiceItem.fromJson(i))
              .toList() ??
          [],
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0,
      discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0,
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0,
      status: json['status'] ?? 'DRAFT',
      paymentStatus: json['paymentStatus'] ?? 'UNPAID',
      invoiceDate: json['invoiceDate'] != null
          ? DateTime.tryParse(json['invoiceDate'])
          : null,
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'])
          : null,
      paidDate: json['paidDate'] != null
          ? DateTime.tryParse(json['paidDate'])
          : null,
      notes: json['notes'],
      termsAndConditions: json['termsAndConditions'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'garageId': int.tryParse(garageId) ?? garageId,
      'items': items.map((i) => i.toJson()).toList(),
    };
    if (jobCardId != null) data['jobCardId'] = int.tryParse(jobCardId!) ?? jobCardId;
    if (customerName != null) data['customerName'] = customerName;
    if (customerPhone != null) data['customerPhone'] = customerPhone;
    if (customerEmail != null) data['customerEmail'] = customerEmail;
    if (customerAddress != null) data['customerAddress'] = customerAddress;
    if (vehicleNumber != null) data['vehicleNumber'] = vehicleNumber;
    if (vehicleMake != null) data['vehicleMake'] = vehicleMake;
    if (vehicleModel != null) data['vehicleModel'] = vehicleModel;
    if (discountAmount > 0) data['discountAmount'] = discountAmount;
    if (taxPercentage > 0) data['taxPercentage'] = taxPercentage;
    if (invoiceDate != null) data['invoiceDate'] = invoiceDate!.toIso8601String().split('T').first;
    if (dueDate != null) data['dueDate'] = dueDate!.toIso8601String().split('T').first;
    if (notes != null) data['notes'] = notes;
    if (termsAndConditions != null) data['termsAndConditions'] = termsAndConditions;
    return data;
  }

  String get statusDisplay {
    switch (status) {
      case 'DRAFT': return 'Draft';
      case 'SENT': return 'Sent';
      case 'PAID': return 'Paid';
      case 'PARTIALLY_PAID': return 'Partially Paid';
      case 'OVERDUE': return 'Overdue';
      case 'CANCELLED': return 'Cancelled';
      default: return status;
    }
  }

  String get paymentStatusDisplay {
    switch (paymentStatus) {
      case 'UNPAID': return 'Unpaid';
      case 'PARTIAL': return 'Partial';
      case 'PAID': return 'Paid';
      default: return paymentStatus;
    }
  }

  bool get isPaid => paymentStatus == 'PAID';
  bool get isPartiallyPaid => paymentStatus == 'PARTIAL';
  bool get isUnpaid => paymentStatus == 'UNPAID';
  bool get isOverdue => status == 'OVERDUE';
  bool get isCancelled => status == 'CANCELLED';
}

/// Invoice Summary Model
class ApiInvoiceSummary {
  final String garageId;
  final String? garageName;
  final int totalInvoices;
  final int draftInvoices;
  final int sentInvoices;
  final int paidInvoices;
  final int partiallyPaidInvoices;
  final int overdueInvoices;
  final int cancelledInvoices;
  final double totalInvoiceAmount;
  final double totalPaidAmount;
  final double totalDueAmount;
  final double totalOverdueAmount;
  final double todayInvoiceTotal;
  final double weekInvoiceTotal;
  final double monthInvoiceTotal;
  final double yearInvoiceTotal;
  final DateTime? fromDate;
  final DateTime? toDate;

  ApiInvoiceSummary({
    required this.garageId,
    this.garageName,
    this.totalInvoices = 0,
    this.draftInvoices = 0,
    this.sentInvoices = 0,
    this.paidInvoices = 0,
    this.partiallyPaidInvoices = 0,
    this.overdueInvoices = 0,
    this.cancelledInvoices = 0,
    this.totalInvoiceAmount = 0,
    this.totalPaidAmount = 0,
    this.totalDueAmount = 0,
    this.totalOverdueAmount = 0,
    this.todayInvoiceTotal = 0,
    this.weekInvoiceTotal = 0,
    this.monthInvoiceTotal = 0,
    this.yearInvoiceTotal = 0,
    this.fromDate,
    this.toDate,
  });

  factory ApiInvoiceSummary.fromJson(Map<String, dynamic> json) {
    return ApiInvoiceSummary(
      garageId: json['garageId']?.toString() ?? '',
      garageName: json['garageName'],
      totalInvoices: (json['totalInvoices'] as num?)?.toInt() ?? 0,
      draftInvoices: (json['draftInvoices'] as num?)?.toInt() ?? 0,
      sentInvoices: (json['sentInvoices'] as num?)?.toInt() ?? 0,
      paidInvoices: (json['paidInvoices'] as num?)?.toInt() ?? 0,
      partiallyPaidInvoices: (json['partiallyPaidInvoices'] as num?)?.toInt() ?? 0,
      overdueInvoices: (json['overdueInvoices'] as num?)?.toInt() ?? 0,
      cancelledInvoices: (json['cancelledInvoices'] as num?)?.toInt() ?? 0,
      totalInvoiceAmount: (json['totalInvoiceAmount'] as num?)?.toDouble() ?? 0,
      totalPaidAmount: (json['totalPaidAmount'] as num?)?.toDouble() ?? 0,
      totalDueAmount: (json['totalDueAmount'] as num?)?.toDouble() ?? 0,
      totalOverdueAmount: (json['totalOverdueAmount'] as num?)?.toDouble() ?? 0,
      todayInvoiceTotal: (json['todayInvoiceTotal'] as num?)?.toDouble() ?? 0,
      weekInvoiceTotal: (json['weekInvoiceTotal'] as num?)?.toDouble() ?? 0,
      monthInvoiceTotal: (json['monthInvoiceTotal'] as num?)?.toDouble() ?? 0,
      yearInvoiceTotal: (json['yearInvoiceTotal'] as num?)?.toDouble() ?? 0,
      fromDate: json['fromDate'] != null ? DateTime.tryParse(json['fromDate']) : null,
      toDate: json['toDate'] != null ? DateTime.tryParse(json['toDate']) : null,
    );
  }

  factory ApiInvoiceSummary.empty() {
    return ApiInvoiceSummary(garageId: '');
  }

  bool get isEmpty => totalInvoices == 0;
}
