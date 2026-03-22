class VehicleInfo {
  final String? id;
  final String userId;
  final String vehicleName;
  final String? registrationNumber;
  final double taxAmount;
  final DateTime nextTaxDueDate;
  final String? vehicleType; // car, motorcycle, truck, etc.
  final double? averageFuelConsumption; // km per liter
  final int? refuelReminderDays; // Remind every X days
  final double? tankCapacity; // in liters
  final String? notes;

  VehicleInfo({
    this.id,
    required this.userId,
    required this.vehicleName,
    this.registrationNumber,
    required this.taxAmount,
    required this.nextTaxDueDate,
    this.vehicleType,
    this.averageFuelConsumption,
    this.refuelReminderDays,
    this.tankCapacity,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'vehicleName': vehicleName,
      'registrationNumber': registrationNumber,
      'taxAmount': taxAmount,
      'nextTaxDueDate': nextTaxDueDate.millisecondsSinceEpoch,
      'vehicleType': vehicleType,
      'averageFuelConsumption': averageFuelConsumption,
      'refuelReminderDays': refuelReminderDays,
      'tankCapacity': tankCapacity,
      'notes': notes,
    };
  }

  factory VehicleInfo.fromMap(Map<String, dynamic> map, String id) {
    return VehicleInfo(
      id: id,
      userId: map['userId'] ?? '',
      vehicleName: map['vehicleName'] ?? '',
      registrationNumber: map['registrationNumber'],
      taxAmount: (map['taxAmount'] ?? 0.0).toDouble(),
      nextTaxDueDate: DateTime.fromMillisecondsSinceEpoch(
          map['nextTaxDueDate'] ?? DateTime.now().millisecondsSinceEpoch),
      vehicleType: map['vehicleType'],
      averageFuelConsumption: map['averageFuelConsumption']?.toDouble(),
      refuelReminderDays: map['refuelReminderDays'],
      tankCapacity: map['tankCapacity']?.toDouble(),
      notes: map['notes'],
    );
  }

  VehicleInfo copyWith({
    String? id,
    String? userId,
    String? vehicleName,
    String? registrationNumber,
    double? averageFuelConsumption,
    int? refuelReminderDays,
    double? tankCapacity,
    String? notes,
  }) {
    return VehicleInfo(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      vehicleName: vehicleName ?? this.vehicleName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      taxAmount: taxAmount ?? taxAmount,
      nextTaxDueDate: nextTaxDueDate ?? nextTaxDueDate,
      vehicleType: vehicleType ?? vehicleType,
      averageFuelConsumption: averageFuelConsumption ?? this.averageFuelConsumption,
      refuelReminderDays: refuelReminderDays ?? this.refuelReminderDays,
      tankCapacity: tankCapacity ?? this.tankCapacity,
      notes: notes ?? this.notes,
    );
  }
}

class FuelPurchase {
  final String? id;
  final String userId;
  final String vehicleId;
  final String vehicleName;
  final double liters;
  final double pricePerLiter;
  final double? currentOdometer; // Current km reading
  final DateTime purchaseDate;
  final String? fuelType; // petrol, diesel, electric
  final bool isFull; // Was tank filled completely?

  FuelPurchase({
    this.id,
    required this.userId,
    required this.vehicleId,
    required this.vehicleName,
    required this.liters,
    required this.pricePerLiter,
    this.currentOdometer,
    required this.purchaseDate,
    this.fuelType,
    this.isFull = true,
  });

  double get totalAmount => liters * pricePerLiter;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'vehicleId': vehicleId,
      'vehicleName': vehicleName,
      'liters': liters,
      'pricePerLiter': pricePerLiter,
      'currentOdometer': currentOdometer,
      'purchaseDate': purchaseDate.millisecondsSinceEpoch,
      'fuelType': fuelType,
      'isFull': isFull,
    };
  }

  factory FuelPurchase.fromMap(Map<String, dynamic> map, String id) {
    return FuelPurchase(
      id: id,
      userId: map['userId'] ?? '',
      vehicleId: map['vehicleId'] ?? '',
      vehicleName: map['vehicleName'] ?? '',
      liters: (map['liters'] ?? 0.0).toDouble(),
      pricePerLiter: (map['pricePerLiter'] ?? 0.0).toDouble(),
      currentOdometer: map['currentOdometer']?.toDouble(),
      purchaseDate: DateTime.fromMillisecondsSinceEpoch(
          map['purchaseDate'] ?? DateTime.now().millisecondsSinceEpoch),
      fuelType: map['fuelType'],
      isFull: map['isFull'] ?? true,
    );
  }
}
