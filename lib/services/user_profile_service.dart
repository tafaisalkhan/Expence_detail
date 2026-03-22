import 'dart:async';
import '../models/grocery_item.dart';
import '../models/child_info.dart';
import '../models/vehicle_info.dart';

class UserProfileService {
  // Mock in-memory storage for demo mode
  final List<GroceryItem> _groceryItems = [];
  final List<ChildInfo> _children = [];
  final List<VehicleInfo> _vehicles = [];
  final List<GroceryPurchase> _groceryPurchases = [];
  final List<FuelPurchase> _fuelPurchases = [];

  final StreamController<List<GroceryItem>> _groceryController =
      StreamController<List<GroceryItem>>.broadcast();
  final StreamController<List<ChildInfo>> _childrenController =
      StreamController<List<ChildInfo>>.broadcast();
  final StreamController<List<VehicleInfo>> _vehiclesController =
      StreamController<List<VehicleInfo>>.broadcast();
  final StreamController<List<GroceryPurchase>> _purchasesController =
      StreamController<List<GroceryPurchase>>.broadcast();
  final StreamController<List<FuelPurchase>> _fuelController =
      StreamController<List<FuelPurchase>>.broadcast();

  // Grocery Items Management
  Future<void> addGroceryItem(GroceryItem item) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newItem = GroceryItem(
      id: 'grocery_${DateTime.now().millisecondsSinceEpoch}',
      userId: item.userId,
      name: item.name,
      category: item.category,
      lastPrice: item.lastPrice,
      lastPurchaseDate: item.lastPurchaseDate,
    );
    _groceryItems.add(newItem);
    _groceryController.add(List.from(_groceryItems));
  }

  Future<void> updateGroceryItem(GroceryItem item) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _groceryItems.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _groceryItems[index] = item;
      _groceryController.add(List.from(_groceryItems));
    }
  }

  Future<void> deleteGroceryItem(String itemId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _groceryItems.removeWhere((i) => i.id == itemId);
    _groceryController.add(List.from(_groceryItems));
  }

  Stream<List<GroceryItem>> getGroceryItems(String userId) {
    Future.delayed(Duration.zero, () {
      final items = _groceryItems.where((i) => i.userId == userId).toList();
      _groceryController.add(items);
    });
    return _groceryController.stream
        .map((items) => items.where((i) => i.userId == userId).toList());
  }

  // Grocery Purchase Management
  Future<void> addGroceryPurchase(GroceryPurchase purchase) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newPurchase = GroceryPurchase(
      id: 'purchase_${DateTime.now().millisecondsSinceEpoch}',
      userId: purchase.userId,
      groceryItemId: purchase.groceryItemId,
      itemName: purchase.itemName,
      quantity: purchase.quantity,
      unit: purchase.unit,
      pricePerUnit: purchase.pricePerUnit,
      purchaseDate: purchase.purchaseDate,
    );
    _groceryPurchases.add(newPurchase);
    _purchasesController.add(List.from(_groceryPurchases));

    // Update last price in grocery item
    final itemIndex =
        _groceryItems.indexWhere((i) => i.id == purchase.groceryItemId);
    if (itemIndex != -1) {
      _groceryItems[itemIndex] = _groceryItems[itemIndex].copyWith(
        lastPrice: purchase.pricePerUnit,
        lastPurchaseDate: purchase.purchaseDate,
      );
      _groceryController.add(List.from(_groceryItems));
    }
  }

  Stream<List<GroceryPurchase>> getGroceryPurchases(String userId) {
    Future.delayed(Duration.zero, () {
      final purchases =
          _groceryPurchases.where((p) => p.userId == userId).toList()
            ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      _purchasesController.add(purchases);
    });
    return _purchasesController.stream.map((purchases) =>
        purchases.where((p) => p.userId == userId).toList()
          ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate)));
  }

  // Children Management
  Future<void> addChild(ChildInfo child) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newChild = ChildInfo(
      id: 'child_${DateTime.now().millisecondsSinceEpoch}',
      userId: child.userId,
      name: child.name,
      schoolName: child.schoolName,
      annualFee: child.annualFee,
      feePaymentDate: child.feePaymentDate,
      grade: child.grade,
      notes: child.notes,
    );
    _children.add(newChild);
    _childrenController.add(List.from(_children));
  }

  Future<void> updateChild(ChildInfo child) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _children.indexWhere((c) => c.id == child.id);
    if (index != -1) {
      _children[index] = child;
      _childrenController.add(List.from(_children));
    }
  }

  Future<void> deleteChild(String childId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _children.removeWhere((c) => c.id == childId);
    _childrenController.add(List.from(_children));
  }

  Stream<List<ChildInfo>> getChildren(String userId) {
    Future.delayed(Duration.zero, () {
      final children = _children.where((c) => c.userId == userId).toList();
      _childrenController.add(children);
    });
    return _childrenController.stream
        .map((children) => children.where((c) => c.userId == userId).toList());
  }

  // Vehicle Management
  Future<void> addVehicle(VehicleInfo vehicle) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newVehicle = VehicleInfo(
      id: 'vehicle_${DateTime.now().millisecondsSinceEpoch}',
      userId: vehicle.userId,
      vehicleName: vehicle.vehicleName,
      registrationNumber: vehicle.registrationNumber,
      taxAmount: vehicle.taxAmount,
      nextTaxDueDate: vehicle.nextTaxDueDate,
      vehicleType: vehicle.vehicleType,
      notes: vehicle.notes,
    );
    _vehicles.add(newVehicle);
    _vehiclesController.add(List.from(_vehicles));
  }

  Future<void> updateVehicle(VehicleInfo vehicle) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      _vehicles[index] = vehicle;
      _vehiclesController.add(List.from(_vehicles));
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _vehicles.removeWhere((v) => v.id == vehicleId);
    _vehiclesController.add(List.from(_vehicles));
  }

  Stream<List<VehicleInfo>> getVehicles(String userId) {
    Future.delayed(Duration.zero, () {
      final vehicles = _vehicles.where((v) => v.userId == userId).toList();
      _vehiclesController.add(vehicles);
    });
    return _vehiclesController.stream
        .map((vehicles) => vehicles.where((v) => v.userId == userId).toList());
  }

  // Fuel Purchase Management
  Future<void> addFuelPurchase(FuelPurchase purchase) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newPurchase = FuelPurchase(
      id: 'fuel_${DateTime.now().millisecondsSinceEpoch}',
      userId: purchase.userId,
      vehicleId: purchase.vehicleId,
      vehicleName: purchase.vehicleName,
      liters: purchase.liters,
      pricePerLiter: purchase.pricePerLiter,
      currentOdometer: purchase.currentOdometer,
      purchaseDate: purchase.purchaseDate,
      fuelType: purchase.fuelType,
      isFull: purchase.isFull,
    );
    _fuelPurchases.add(newPurchase);
    _fuelController.add(List.from(_fuelPurchases));
  }

  Stream<List<FuelPurchase>> getFuelPurchases(String userId, {String? vehicleId}) {
    Future.delayed(Duration.zero, () {
      var purchases = _fuelPurchases.where((p) => p.userId == userId);
      if (vehicleId != null) {
        purchases = purchases.where((p) => p.vehicleId == vehicleId);
      }
      final sorted = purchases.toList()
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      _fuelController.add(sorted);
    });
    return _fuelController.stream.map((purchases) {
      var filtered = purchases.where((p) => p.userId == userId);
      if (vehicleId != null) {
        filtered = filtered.where((p) => p.vehicleId == vehicleId);
      }
      return filtered.toList()
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    });
  }

  DateTime? getNextRefuelReminder(String vehicleId) {
    final vehicle = _vehicles.firstWhere((v) => v.id == vehicleId);
    if (vehicle.refuelReminderDays == null) return null;

    final lastPurchase = _fuelPurchases
        .where((p) => p.vehicleId == vehicleId)
        .fold<FuelPurchase?>(
          null,
          (latest, current) =>
              latest == null || current.purchaseDate.isAfter(latest.purchaseDate)
                  ? current
                  : latest,
        );

    if (lastPurchase == null) return null;

    return lastPurchase.purchaseDate.add(Duration(days: vehicle.refuelReminderDays!));
  }

  bool needsRefuelReminder(String vehicleId) {
    final reminderDate = getNextRefuelReminder(vehicleId);
    if (reminderDate == null) return false;
    return DateTime.now().isAfter(reminderDate);
  }

  void dispose() {
    _groceryController.close();
    _childrenController.close();
    _vehiclesController.close();
    _purchasesController.close();
    _fuelController.close();
  }
}
