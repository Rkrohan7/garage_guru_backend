class GarageProfile {
  final String shopName;
  final String? address;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String? termsAndConditions;
  final String? gstNumber;
  final List<String> mechanics;
  final int nextJobNumber;
  final String invoicePrefix;
  final DateTime? lastBackup;

  GarageProfile({
    this.shopName = 'Garage Guru',
    this.address,
    this.phone,
    this.email,
    this.logoUrl,
    this.termsAndConditions,
    this.gstNumber,
    List<String>? mechanics,
    this.nextJobNumber = 1,
    this.invoicePrefix = 'GG',
    this.lastBackup,
  }) : mechanics = mechanics ?? [];

  String get formattedNextJobNumber =>
      '$invoicePrefix${nextJobNumber.toString().padLeft(5, '0')}';

  GarageProfile copyWith({
    String? shopName,
    String? address,
    String? phone,
    String? email,
    String? logoUrl,
    String? termsAndConditions,
    String? gstNumber,
    List<String>? mechanics,
    int? nextJobNumber,
    String? invoicePrefix,
    DateTime? lastBackup,
  }) {
    return GarageProfile(
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoUrl: logoUrl ?? this.logoUrl,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      gstNumber: gstNumber ?? this.gstNumber,
      mechanics: mechanics ?? this.mechanics,
      nextJobNumber: nextJobNumber ?? this.nextJobNumber,
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      lastBackup: lastBackup ?? this.lastBackup,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopName': shopName,
      'address': address,
      'phone': phone,
      'email': email,
      'logoUrl': logoUrl,
      'termsAndConditions': termsAndConditions,
      'gstNumber': gstNumber,
      'mechanics': mechanics,
      'nextJobNumber': nextJobNumber,
      'invoicePrefix': invoicePrefix,
      'lastBackup': lastBackup?.toIso8601String(),
    };
  }

  factory GarageProfile.fromJson(Map<String, dynamic> json) {
    return GarageProfile(
      shopName: json['shopName'] ?? 'Garage Guru',
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      logoUrl: json['logoUrl'],
      termsAndConditions: json['termsAndConditions'],
      gstNumber: json['gstNumber'],
      mechanics: json['mechanics'] != null
          ? List<String>.from(json['mechanics'])
          : [],
      nextJobNumber: json['nextJobNumber'] ?? 1,
      invoicePrefix: json['invoicePrefix'] ?? 'GG',
      lastBackup: json['lastBackup'] != null
          ? DateTime.parse(json['lastBackup'])
          : null,
    );
  }
}
