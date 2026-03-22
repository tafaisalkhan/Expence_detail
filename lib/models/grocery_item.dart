class GroceryItem {
  final String? id;
  final String userId;
  final String name;
  final String? category; // e.g., vegetables, fruits, dairy, etc.
  final double? lastPrice;
  final DateTime? lastPurchaseDate;

  GroceryItem({
    this.id,
    required this.userId,
    required this.name,
    this.category,
    this.lastPrice,
    this.lastPurchaseDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'category': category,
      'lastPrice': lastPrice,
      'lastPurchaseDate': lastPurchaseDate?.millisecondsSinceEpoch,
    };
  }

  factory GroceryItem.fromMap(Map<String, dynamic> map, String id) {
    return GroceryItem(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'],
      lastPrice: map['lastPrice']?.toDouble(),
      lastPurchaseDate: map['lastPurchaseDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastPurchaseDate'])
          : null,
    );
  }

  GroceryItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    double? lastPrice,
    DateTime? lastPurchaseDate,
  }) {
    return GroceryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      lastPrice: lastPrice ?? this.lastPrice,
      lastPurchaseDate: lastPurchaseDate ?? this.lastPurchaseDate,
    );
  }
}

class GroceryPurchase {
  final String? id;
  final String userId;
  final String groceryItemId;
  final String itemName;
  final double quantity;
  final String unit; // kg, liter, pieces, etc.
  final double pricePerUnit;
  final DateTime purchaseDate;

  GroceryPurchase({
    this.id,
    required this.userId,
    required this.groceryItemId,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    required this.purchaseDate,
  });

  double get totalAmount => quantity * pricePerUnit;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'groceryItemId': groceryItemId,
      'itemName': itemName,
      'quantity': quantity,
      'unit': unit,
      'pricePerUnit': pricePerUnit,
      'purchaseDate': purchaseDate.millisecondsSinceEpoch,
    };
  }

  factory GroceryPurchase.fromMap(Map<String, dynamic> map, String id) {
    return GroceryPurchase(
      id: id,
      userId: map['userId'] ?? '',
      groceryItemId: map['groceryItemId'] ?? '',
      itemName: map['itemName'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? '',
      pricePerUnit: (map['pricePerUnit'] ?? 0.0).toDouble(),
      purchaseDate: DateTime.fromMillisecondsSinceEpoch(
          map['purchaseDate'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }
}
