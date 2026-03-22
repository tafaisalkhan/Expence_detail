import 'package:flutter/material.dart';
import 'grocery_list_screen.dart';
import 'add_expense_screen.dart';
import 'add_fuel_purchase_screen.dart';

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Categories'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCategoryCard(
              context,
              icon: Icons.shopping_cart,
              title: 'Grocery',
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GroceryListScreen(),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.directions_car,
              title: 'Car',
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddFuelPurchaseScreen(),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.school,
              title: 'School Fee',
              color: Colors.orange,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddExpenseScreen(initialCategory: 'School Fee'),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.home,
              title: 'House Rent',
              color: Colors.purple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddExpenseScreen(initialCategory: 'House Rent'),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.local_hospital,
              title: 'Medical',
              color: Colors.red,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddExpenseScreen(initialCategory: 'Medical'),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.shopping_bag,
              title: 'Shopping',
              color: Colors.pink,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddExpenseScreen(initialCategory: 'Shopping'),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.restaurant,
              title: 'Food & Dining',
              color: Colors.brown,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddExpenseScreen(
                      initialCategory: 'Food & Dining',
                    ),
                  ),
                );
              },
            ),
            _buildCategoryCard(
              context,
              icon: Icons.more_horiz,
              title: 'Other',
              color: Colors.grey,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AddExpenseScreen(initialCategory: 'Other'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.7), color],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
