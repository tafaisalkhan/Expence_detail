import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/grocery_item.dart';
import 'add_grocery_purchase_screen.dart';

class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({super.key});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen> {
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();
  String _selectedCategory = 'All';
  final List<GroceryItem> _selectedItems = [];

  final List<String> _categories = [
    'All',
    'Grocery',
    'Vegetables',
    'Fruits',
    'Dairy',
    'Snacks',
    'Beverages',
  ];

  void _toggleItemSelection(GroceryItem item) {
    setState(() {
      final index = _selectedItems.indexWhere((i) => i.id == item.id);
      if (index >= 0) {
        _selectedItems.removeAt(index);
      } else {
        _selectedItems.add(item);
      }
    });
  }

  bool _isItemSelected(GroceryItem item) {
    return _selectedItems.any((i) => i.id == item.id);
  }

  void _proceedToPurchase() {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one item')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddGroceryPurchaseScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Grocery Items'),
        actions: [
          if (_selectedItems.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Chip(
                  label: Text(
                    '${_selectedItems.length} selected',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Theme.of(context).primaryColor,
                ),
              ),
            ),
        ],
      ),
      body: userId == null
          ? const Center(child: Text('Please login first'))
          : Column(
              children: [
                // Category Filter
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          selectedColor: Theme.of(context).primaryColor,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Grocery Items List
                Expanded(
                  child: StreamBuilder<List<GroceryItem>>(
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
                              return category ==
                                  _selectedCategory.toLowerCase();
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
                              Text(
                                _selectedCategory == 'All'
                                    ? 'No grocery items found'
                                    : 'No items in $_selectedCategory category',
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Please add items in your profile first',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final isSelected = _isItemSelected(item);

                          return Card(
                            elevation: isSelected ? 4 : 1,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey.shade300,
                                child: Icon(
                                  isSelected
                                      ? Icons.check
                                      : Icons.shopping_basket,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
                                ),
                              ),
                              title: Text(
                                item.name,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              subtitle: item.category != null
                                  ? Text(
                                      item.category!,
                                      style: TextStyle(
                                        color: Theme.of(context).primaryColor,
                                      ),
                                    )
                                  : null,
                              trailing: item.lastPrice != null
                                  ? Text(
                                      '\$${item.lastPrice!.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    )
                                  : null,
                              selected: isSelected,
                              selectedTileColor: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.1),
                              onTap: () => _toggleItemSelection(item),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: _selectedItems.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _proceedToPurchase,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Add Purchase'),
            )
          : null,
    );
  }
}
