import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/grocery_item.dart';

class AddGroceryPurchaseScreen extends StatefulWidget {
  const AddGroceryPurchaseScreen({super.key});

  @override
  State<AddGroceryPurchaseScreen> createState() =>
      _AddGroceryPurchaseScreenState();
}

class _AddGroceryPurchaseScreenState extends State<AddGroceryPurchaseScreen> {
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();

  GroceryItem? _selectedItem;
  String _selectedUnit = 'kg';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String _selectedCategory = 'Grocery'; // Default to Grocery only

  final List<String> _units = ['kg', 'gram', 'liter', 'ml', 'pieces', 'pack'];
  final List<String> _categories = [
    'All',
    'Grocery',
    'Vegetables',
    'Fruits',
    'Dairy',
    'Snacks',
    'Beverages',
  ];

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _savePurchase() async {
    if (_selectedItem == null ||
        _quantityController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception('User not logged in');

      final purchase = GroceryPurchase(
        userId: userId,
        groceryItemId: _selectedItem!.id!,
        itemName: _selectedItem!.name,
        quantity: double.parse(_quantityController.text),
        unit: _selectedUnit,
        pricePerUnit: double.parse(_priceController.text),
        purchaseDate: _selectedDate,
      );

      await _profileService.addGroceryPurchase(purchase);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchase added successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Grocery Purchase')),
      body: userId == null
          ? const Center(child: Text('Please login first'))
          : StreamBuilder<List<GroceryItem>>(
              stream: _profileService.getGroceryItems(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allItems = snapshot.data ?? [];

                // Filter items based on selected category
                final items = _selectedCategory == 'All'
                    ? allItems
                    : allItems.where((item) {
                        final category =
                            item.category?.toLowerCase() ?? 'grocery';
                        return category == _selectedCategory.toLowerCase();
                      }).toList();

                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_basket_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text('No grocery items found'),
                        const SizedBox(height: 8),
                        const Text(
                          'Please add items in your profile first',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Go Back'),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Category Filter Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Category',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                value: _selectedCategory,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText: 'Select category',
                                  prefixIcon: Icon(Icons.category),
                                ),
                                items: _categories.map((category) {
                                  return DropdownMenuItem(
                                    value: category,
                                    child: Text(category),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedCategory = value!;
                                    _selectedItem =
                                        null; // Reset selection when category changes
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Item',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<GroceryItem>(
                                value: _selectedItem,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText: 'Choose grocery item',
                                  prefixIcon: Icon(Icons.shopping_basket),
                                ),
                                items: items.map((item) {
                                  return DropdownMenuItem(
                                    value: item,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(child: Text(item.name)),
                                            if (item.category != null)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: Colors.blue.shade100,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  item.category!,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.blue.shade900,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        if (item.lastPrice != null)
                                          Text(
                                            'Last: \$${item.lastPrice!.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (item) {
                                  setState(() {
                                    _selectedItem = item;
                                    // Pre-fill price if available
                                    if (item?.lastPrice != null) {
                                      _priceController.text = item!.lastPrice
                                          .toString();
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Purchase Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: _quantityController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Quantity',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DropdownButtonFormField<String>(
                                      value: _selectedUnit,
                                      decoration: const InputDecoration(
                                        labelText: 'Unit',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: _units.map((unit) {
                                        return DropdownMenuItem(
                                          value: unit,
                                          child: Text(unit),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _selectedUnit = value);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Price per Unit',
                                  border: OutlineInputBorder(),
                                  prefixText: '\$ ',
                                ),
                              ),
                              const SizedBox(height: 16),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Purchase Date'),
                                subtitle: Text(
                                  DateFormat(
                                    'MMM dd, yyyy',
                                  ).format(_selectedDate),
                                ),
                                trailing: const Icon(Icons.calendar_today),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _selectedDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() => _selectedDate = date);
                                  }
                                },
                              ),
                              if (_quantityController.text.isNotEmpty &&
                                  _priceController.text.isNotEmpty) ...[
                                const Divider(),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Total Amount:',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '\$${(double.tryParse(_quantityController.text) ?? 0) * (double.tryParse(_priceController.text) ?? 0)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _savePurchase,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : const Text(
                                'Save Purchase',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
