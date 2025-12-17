import 'enums.dart';

class CashbookEntry {
  final String id;
  final CashbookEntryType type;
  final double amount;
  final String category;
  final String? description;
  final String? linkedJobId;
  final DateTime date;
  final DateTime createdAt;

  CashbookEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    this.description,
    this.linkedJobId,
    DateTime? date,
    DateTime? createdAt,
  })  : date = date ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  CashbookEntry copyWith({
    String? id,
    CashbookEntryType? type,
    double? amount,
    String? category,
    String? description,
    String? linkedJobId,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return CashbookEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      description: description ?? this.description,
      linkedJobId: linkedJobId ?? this.linkedJobId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.index,
      'amount': amount,
      'category': category,
      'description': description,
      'linkedJobId': linkedJobId,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CashbookEntry.fromJson(Map<String, dynamic> json) {
    return CashbookEntry(
      id: json['id'],
      type: CashbookEntryType.values[json['type']],
      amount: (json['amount'] as num).toDouble(),
      category: json['category'],
      description: json['description'],
      linkedJobId: json['linkedJobId'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class ExpenseCategory {
  static const List<String> debitCategories = [
    'Rent',
    'Salary',
    'Electricity',
    'Water',
    'Tea/Snacks',
    'Tools & Equipment',
    'Supplies',
    'Transportation',
    'Maintenance',
    'Miscellaneous',
  ];

  static const List<String> creditCategories = [
    'Job Payment',
    'Advance Payment',
    'Other Income',
    'Loan Received',
  ];
}
