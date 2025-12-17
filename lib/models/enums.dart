/// Job card status values matching API: PENDING, IN_PROGRESS, COMPLETED
enum JobStatus {
  pending,      // PENDING - Job card created, work not started
  inProgress,   // IN_PROGRESS - Work is in progress
  completed;    // COMPLETED - Job completed

  String get displayName {
    switch (this) {
      case JobStatus.pending:
        return 'Pending';
      case JobStatus.inProgress:
        return 'In Progress';
      case JobStatus.completed:
        return 'Completed';
    }
  }

  /// API value for this status (PENDING, IN_PROGRESS, COMPLETED)
  String get apiValue {
    switch (this) {
      case JobStatus.pending:
        return 'PENDING';
      case JobStatus.inProgress:
        return 'IN_PROGRESS';
      case JobStatus.completed:
        return 'COMPLETED';
    }
  }

  String get documentTitle {
    switch (this) {
      case JobStatus.pending:
        return 'ESTIMATE';
      case JobStatus.inProgress:
        return 'JOB CARD';
      case JobStatus.completed:
        return 'INVOICE';
    }
  }

  /// Parse status from API string value
  static JobStatus fromApiValue(String? value) {
    switch (value?.toUpperCase()) {
      case 'PENDING':
        return JobStatus.pending;
      case 'IN_PROGRESS':
        return JobStatus.inProgress;
      case 'COMPLETED':
        return JobStatus.completed;
      // Legacy value support
      case 'ESTIMATE':
        return JobStatus.pending;
      case 'OPEN':
        return JobStatus.inProgress;
      case 'CLOSED':
        return JobStatus.completed;
      default:
        return JobStatus.pending;
    }
  }
}

enum ItemType {
  spare,
  lube,
  labor;

  String get displayName {
    switch (this) {
      case ItemType.spare:
        return 'Spare';
      case ItemType.lube:
        return 'Lube';
      case ItemType.labor:
        return 'Labor/Service';
    }
  }

  String get pluralName {
    switch (this) {
      case ItemType.spare:
        return 'Spares';
      case ItemType.lube:
        return 'Lubes';
      case ItemType.labor:
        return 'Services';
    }
  }
}

enum PaymentMethod {
  cash,
  upi,
  card,
  credit;

  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.credit:
        return 'Credit';
    }
  }
}

enum CashbookEntryType {
  credit,
  debit;

  String get displayName {
    switch (this) {
      case CashbookEntryType.credit:
        return 'Credit (In)';
      case CashbookEntryType.debit:
        return 'Debit (Out)';
    }
  }
}

enum FuelLevel {
  empty,
  quarter,
  half,
  threeQuarter,
  full;

  String get displayName {
    switch (this) {
      case FuelLevel.empty:
        return 'Empty';
      case FuelLevel.quarter:
        return '1/4';
      case FuelLevel.half:
        return '1/2';
      case FuelLevel.threeQuarter:
        return '3/4';
      case FuelLevel.full:
        return 'Full';
    }
  }
}

enum VehicleType {
  twoWheeler,
  fourWheeler;

  String get displayName {
    switch (this) {
      case VehicleType.twoWheeler:
        return '2-Wheeler';
      case VehicleType.fourWheeler:
        return '4-Wheeler';
    }
  }
}

enum UnitOfMeasurement {
  piece,
  liter,
  ml,
  kg,
  gram,
  set,
  pair,
  service;

  String get displayName {
    switch (this) {
      case UnitOfMeasurement.piece:
        return 'Pc';
      case UnitOfMeasurement.liter:
        return 'L';
      case UnitOfMeasurement.ml:
        return 'ml';
      case UnitOfMeasurement.kg:
        return 'Kg';
      case UnitOfMeasurement.gram:
        return 'g';
      case UnitOfMeasurement.set:
        return 'Set';
      case UnitOfMeasurement.pair:
        return 'Pair';
      case UnitOfMeasurement.service:
        return 'Service';
    }
  }
}
