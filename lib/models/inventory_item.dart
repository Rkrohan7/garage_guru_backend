import 'enums.dart';

class InventoryItem {
  final String id;
  final ItemType type;
  final String name;
  final String? partNumber;
  final String? manufacturer;
  final double stock;
  final double buyPrice;
  final double sellPrice;
  final double minStock;
  final UnitOfMeasurement unit;
  final DateTime createdAt;
  final DateTime updatedAt;

  InventoryItem({
    required this.id,
    required this.type,
    required this.name,
    this.partNumber,
    this.manufacturer,
    required this.stock,
    required this.buyPrice,
    required this.sellPrice,
    required this.minStock,
    this.unit = UnitOfMeasurement.piece,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isLowStock => type != ItemType.labor && stock <= minStock;
  bool get hasInfiniteStock => type == ItemType.labor;

  InventoryItem copyWith({
    String? id,
    ItemType? type,
    String? name,
    String? partNumber,
    String? manufacturer,
    double? stock,
    double? buyPrice,
    double? sellPrice,
    double? minStock,
    UnitOfMeasurement? unit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      partNumber: partNumber ?? this.partNumber,
      manufacturer: manufacturer ?? this.manufacturer,
      stock: stock ?? this.stock,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      minStock: minStock ?? this.minStock,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'name': name,
      'partNumber': partNumber,
      'manufacturer': manufacturer,
      'stock': stock,
      'buyPrice': buyPrice,
      'sellPrice': sellPrice,
      'minStock': minStock,
      'unit': unit.index,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'],
      type: ItemType.values[json['type']],
      name: json['name'],
      partNumber: json['partNumber'],
      manufacturer: json['manufacturer'],
      stock: (json['stock'] as num).toDouble(),
      buyPrice: (json['buyPrice'] as num).toDouble(),
      sellPrice: (json['sellPrice'] as num).toDouble(),
      minStock: (json['minStock'] as num).toDouble(),
      unit: json['unit'] != null
          ? UnitOfMeasurement.values[json['unit']]
          : UnitOfMeasurement.piece,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
