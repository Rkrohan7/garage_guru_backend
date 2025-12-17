import 'enums.dart';
import 'job_item.dart';

class Job {
  final String id;
  final String jobNumber;
  final String customerName;
  final String? customerPhone;
  final String vehicleNumber;
  final VehicleType vehicleType;
  final String? vehicleMake;
  final String? vehicleModel;
  final int? kmReading;
  final FuelLevel? fuelLevel;
  final String? complaints;
  final JobStatus status;
  final List<JobItem> items;
  final double discount;
  final double amountPaid;
  final PaymentMethod? paymentMethod;
  final String? assignedMechanic;
  final bool isQuickBill;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? closedAt;

  Job({
    required this.id,
    required this.jobNumber,
    required this.customerName,
    this.customerPhone,
    required this.vehicleNumber,
    this.vehicleType = VehicleType.twoWheeler,
    this.vehicleMake,
    this.vehicleModel,
    this.kmReading,
    this.fuelLevel,
    this.complaints,
    this.status = JobStatus.pending,
    List<JobItem>? items,
    this.discount = 0,
    this.amountPaid = 0,
    this.paymentMethod,
    this.assignedMechanic,
    this.isQuickBill = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.completedAt,
    this.closedAt,
  })  : items = items ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get total => subtotal - discount;
  double get balanceDue => total - amountPaid;
  bool get isPaid => status == JobStatus.completed && balanceDue <= 0;

  List<JobItem> get spares =>
      items.where((item) => item.type == ItemType.spare).toList();
  List<JobItem> get lubes =>
      items.where((item) => item.type == ItemType.lube).toList();
  List<JobItem> get services =>
      items.where((item) => item.type == ItemType.labor).toList();

  Job copyWith({
    String? id,
    String? jobNumber,
    String? customerName,
    String? customerPhone,
    String? vehicleNumber,
    VehicleType? vehicleType,
    String? vehicleMake,
    String? vehicleModel,
    int? kmReading,
    FuelLevel? fuelLevel,
    String? complaints,
    JobStatus? status,
    List<JobItem>? items,
    double? discount,
    double? amountPaid,
    PaymentMethod? paymentMethod,
    String? assignedMechanic,
    bool? isQuickBill,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? closedAt,
  }) {
    return Job(
      id: id ?? this.id,
      jobNumber: jobNumber ?? this.jobNumber,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      kmReading: kmReading ?? this.kmReading,
      fuelLevel: fuelLevel ?? this.fuelLevel,
      complaints: complaints ?? this.complaints,
      status: status ?? this.status,
      items: items ?? this.items,
      discount: discount ?? this.discount,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      assignedMechanic: assignedMechanic ?? this.assignedMechanic,
      isQuickBill: isQuickBill ?? this.isQuickBill,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'jobNumber': jobNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'vehicleNumber': vehicleNumber,
      'vehicleType': vehicleType.index,
      'vehicleMake': vehicleMake,
      'vehicleModel': vehicleModel,
      'kmReading': kmReading,
      'fuelLevel': fuelLevel?.index,
      'complaints': complaints,
      'status': status.index,
      'items': items.map((item) => item.toJson()).toList(),
      'discount': discount,
      'amountPaid': amountPaid,
      'paymentMethod': paymentMethod?.index,
      'assignedMechanic': assignedMechanic,
      'isQuickBill': isQuickBill,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
    };
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      jobNumber: json['jobNumber'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      vehicleNumber: json['vehicleNumber'],
      vehicleType: json['vehicleType'] != null
          ? VehicleType.values[json['vehicleType']]
          : VehicleType.twoWheeler,
      vehicleMake: json['vehicleMake'],
      vehicleModel: json['vehicleModel'],
      kmReading: json['kmReading'],
      fuelLevel: json['fuelLevel'] != null
          ? FuelLevel.values[json['fuelLevel']]
          : null,
      complaints: json['complaints'],
      status: JobStatus.values[json['status']],
      items: (json['items'] as List)
          .map((item) => JobItem.fromJson(item))
          .toList(),
      discount: (json['discount'] as num).toDouble(),
      amountPaid: (json['amountPaid'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] != null
          ? PaymentMethod.values[json['paymentMethod']]
          : null,
      assignedMechanic: json['assignedMechanic'],
      isQuickBill: json['isQuickBill'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      closedAt:
          json['closedAt'] != null ? DateTime.parse(json['closedAt']) : null,
    );
  }
}
