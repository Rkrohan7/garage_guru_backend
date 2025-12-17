import 'enums.dart';

class JobItem {
  final String id;
  final String inventoryItemId;
  final String name;
  final ItemType type;
  final double quantity;
  final double unitPrice;
  final UnitOfMeasurement unit;

  JobItem({
    required this.id,
    required this.inventoryItemId,
    required this.name,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    this.unit = UnitOfMeasurement.piece,
  });

  double get total => quantity * unitPrice;

  JobItem copyWith({
    String? id,
    String? inventoryItemId,
    String? name,
    ItemType? type,
    double? quantity,
    double? unitPrice,
    UnitOfMeasurement? unit,
  }) {
    return JobItem(
      id: id ?? this.id,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      name: name ?? this.name,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inventoryItemId': inventoryItemId,
      'name': name,
      'type': type.index,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'unit': unit.index,
    };
  }

  factory JobItem.fromJson(Map<String, dynamic> json) {
    return JobItem(
      id: json['id'],
      inventoryItemId: json['inventoryItemId'],
      name: json['name'],
      type: ItemType.values[json['type']],
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      unit: json['unit'] != null
          ? UnitOfMeasurement.values[json['unit']]
          : UnitOfMeasurement.piece,
    );
  }
}
