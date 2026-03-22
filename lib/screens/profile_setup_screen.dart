import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/grocery_item.dart';
import '../models/child_info.dart';
import '../models/vehicle_info.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();
  int _currentStep = 0;
  bool _isSaving = false;

  // Grocery Items
  final List<Map<String, String>> _groceryItems = [];
  final _groceryNameController = TextEditingController();
  final _groceryCategoryController = TextEditingController();
  
  // Default grocery items with categories
  final Map<String, bool> _selectedDefaultItems = {};
  final List<Map<String, String>> _defaultGroceryItems = [
    {'name': 'Rice', 'category': 'Grains'},
    {'name': 'Wheat Flour', 'category': 'Grains'},
    {'name': 'Sugar', 'category': 'Sweeteners'},
    {'name': 'Salt', 'category': 'Spices'},
    {'name': 'Cooking Oil', 'category': 'Oils'},
    {'name': 'Ghee', 'category': 'Dairy'},
    {'name': 'Milk', 'category': 'Dairy'},
    {'name': 'Tea', 'category': 'Beverages'},
    {'name': 'Masala Mix', 'category': 'Spices'},
    {'name': 'Turmeric Powder', 'category': 'Spices'},
    {'name': 'Red Chili Powder', 'category': 'Spices'},
    {'name': 'Garam Masala', 'category': 'Spices'},
    {'name': 'Coriander Powder', 'category': 'Spices'},
    {'name': 'Cumin Seeds', 'category': 'Spices'},
    {'name': 'Hand Wash', 'category': 'Hygiene'},
    {'name': 'Dish Wash Soap', 'category': 'Cleaning'},
    {'name': 'Shampoo', 'category': 'Personal Care'},
    {'name': 'Toothpaste', 'category': 'Personal Care'},
    {'name': 'Soap', 'category': 'Hygiene'},
    {'name': 'Detergent', 'category': 'Cleaning'},
    {'name': 'Toilet Cleaner', 'category': 'Cleaning'},
    {'name': 'Pulses (Dal)', 'category': 'Grains'},
    {'name': 'Onions', 'category': 'Vegetables'},
    {'name': 'Potatoes', 'category': 'Vegetables'},
    {'name': 'Tomatoes', 'category': 'Vegetables'},
  ];

  // Children
  final List<Map<String, dynamic>> _children = [];
  final _childNameController = TextEditingController();
  final _schoolNameController = TextEditingController();
  final _annualFeeController = TextEditingController();
  final _gradeController = TextEditingController();

  // Vehicles
  final List<Map<String, dynamic>> _vehicles = [];
  final _vehicleNameController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _taxAmountController = TextEditingController();
  final _fuelConsumptionController = TextEditingController();
  final _tankCapacityController = TextEditingController();
  final _refuelReminderController = TextEditingController();
  DateTime? _selectedTaxDueDate;

  @override
  void dispose() {
    _groceryNameController.dispose();
    _groceryCategoryController.dispose();
    _childNameController.dispose();
    _schoolNameController.dispose();
    _annualFeeController.dispose();
    _gradeController.dispose();
    _vehicleNameController.dispose();
    _regNumberController.dispose();
    _taxAmountController.dispose();
    _fuelConsumptionController.dispose();
    _tankCapacityController.dispose();
    _refuelReminderController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Save selected default grocery items
      for (var entry in _selectedDefaultItems.entries) {
        if (entry.value) {
          final item = _defaultGroceryItems.firstWhere(
            (item) => item['name'] == entry.key,
          );
          await _profileService.addGroceryItem(
            GroceryItem(
              userId: userId,
              name: item['name']!,
              category: item['category'],
            ),
          );
        }
      }
      
      // Save custom grocery items
      for (var item in _groceryItems) {
        await _profileService.addGroceryItem(
          GroceryItem(
            userId: userId,
            name: item['name']!,
            category: item['category'],
          ),
        );
      }

      // Save children
      for (var child in _children) {
        await _profileService.addChild(
          ChildInfo(
            userId: userId,
            name: child['name'],
            schoolName: child['schoolName'],
            annualFee: child['annualFee'],
            grade: child['grade'],
          ),
        );
      }

      // Save vehicles
      for (var vehicle in _vehicles) {
        await _profileService.addVehicle(
          VehicleInfo(
            userId: userId,
            vehicleName: vehicle['vehicleName'],
            registrationNumber: vehicle['regNumber'],
            taxAmount: vehicle['taxAmount'],
            nextTaxDueDate: vehicle['taxDueDate'],
            averageFuelConsumption: vehicle['fuelConsumption'],
            tankCapacity: vehicle['tankCapacity'],
            refuelReminderDays: vehicle['refuelReminder'],
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!')),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Your Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _isSaving ? null : () {
          if (_currentStep < 3) {
            setState(() => _currentStep++);
          } else if (_currentStep == 3) {
            _saveProfile();
          }
        },
        onStepCancel: _isSaving ? null : () {
          if (_currentStep > 0) {
            setState(() => _currentStep--);
          }
        },
        steps: [
          Step(
            title: const Text('Welcome'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Let\'s set up your expense tracking profile!',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                const Text(
                  'We\'ll help you:\n'
                  '• Create your grocery shopping list\n'
                  '• Add children\'s school information\n'
                  '• Track vehicle tax payments\n'
                  '• And more!',
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    );
                  },
                  child: const Text('Skip Setup (Do Later)'),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Grocery Items'),
            content: _buildGroceryStep(),
          ),
          Step(
            title: const Text('Children & School'),
            content: _buildChildrenStep(),
          ),
          Step(
            title: const Text('Vehicle & Tax'),
            content: _buildVehicleStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildGroceryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select common grocery items:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Check the items you regularly buy, or add custom items below.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        
        // Quick select buttons
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  for (var item in _defaultGroceryItems) {
                    _selectedDefaultItems[item['name']!] = true;
                  }
                });
              },
              icon: const Icon(Icons.check_box, size: 18),
              label: const Text('Select All'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {
                setState(() => _selectedDefaultItems.clear());
              },
              icon: const Icon(Icons.check_box_outline_blank, size: 18),
              label: const Text('Clear All'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Default items with checkboxes in a scrollable container
        Container(
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListView.builder(
            itemCount: _defaultGroceryItems.length,
            itemBuilder: (context, index) {
              final item = _defaultGroceryItems[index];
              final itemName = item['name']!;
              final isSelected = _selectedDefaultItems[itemName] ?? false;
              
              return CheckboxListTile(
                dense: true,
                value: isSelected,
                onChanged: (bool? value) {
                  setState(() {
                    if (value == true) {
                      _selectedDefaultItems[itemName] = true;
                    } else {
                      _selectedDefaultItems.remove(itemName);
                    }
                  });
                },
                title: Text(itemName),
                subtitle: Text(
                  item['category'] ?? '',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
                secondary: Icon(
                  Icons.shopping_basket,
                  size: 20,
                  color: Colors.grey.shade600,
                ),
              );
            },
          ),
        ),
        
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 12),
        const Text(
          'Add custom items:',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _groceryNameController,
          decoration: const InputDecoration(
            labelText: 'Item Name (e.g., Brown Rice)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _groceryCategoryController,
          decoration: const InputDecoration(
            labelText: 'Category (e.g., Organic)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (_groceryNameController.text.isNotEmpty) {
              setState(() {
                _groceryItems.add({
                  'name': _groceryNameController.text,
                  'category': _groceryCategoryController.text,
                });
                _groceryNameController.clear();
                _groceryCategoryController.clear();
              });
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Custom Item'),
        ),
        const SizedBox(height: 16),
        if (_groceryItems.isNotEmpty) ...[
          const Text('Custom Items:',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._groceryItems.asMap().entries.map((entry) {
            return ListTile(
              dense: true,
              leading: const Icon(Icons.add_shopping_cart, size: 20),
              title: Text(entry.value['name']!),
              subtitle: Text(entry.value['category'] ?? 'No category'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, size: 20),
                onPressed: () {
                  setState(() => _groceryItems.removeAt(entry.key));
                },
              ),
            );
          }),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Selected: ${_selectedDefaultItems.length} default + ${_groceryItems.length} custom items',
                  style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChildrenStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add your children\'s information:'),
        const SizedBox(height: 16),
        TextField(
          controller: _childNameController,
          decoration: const InputDecoration(
            labelText: 'Child Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _schoolNameController,
          decoration: const InputDecoration(
            labelText: 'School Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _gradeController,
          decoration: const InputDecoration(
            labelText: 'Grade/Class',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _annualFeeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Annual Fee',
            border: OutlineInputBorder(),
            prefixText: '\$ ',
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (_childNameController.text.isNotEmpty &&
                _schoolNameController.text.isNotEmpty &&
                _annualFeeController.text.isNotEmpty) {
              setState(() {
                _children.add({
                  'name': _childNameController.text,
                  'schoolName': _schoolNameController.text,
                  'grade': _gradeController.text,
                  'annualFee': double.tryParse(_annualFeeController.text) ?? 0,
                });
                _childNameController.clear();
                _schoolNameController.clear();
                _gradeController.clear();
                _annualFeeController.clear();
              });
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Child'),
        ),
        const SizedBox(height: 16),
        if (_children.isNotEmpty) ...[
          const Text('Your Children:',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._children.asMap().entries.map((entry) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.school),
                title: Text(entry.value['name']),
                subtitle: Text(
                    '${entry.value['schoolName']} - ${entry.value['grade']}\n'
                    'Fee: \$${entry.value['annualFee']}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    setState(() => _children.removeAt(entry.key));
                  },
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildVehicleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Add your vehicle information:'),
        const SizedBox(height: 16),
        TextField(
          controller: _vehicleNameController,
          decoration: const InputDecoration(
            labelText: 'Vehicle Name (e.g., Toyota Corolla)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _regNumberController,
          decoration: const InputDecoration(
            labelText: 'Registration Number',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _taxAmountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tax Amount',
            border: OutlineInputBorder(),
            prefixText: '\$ ',
          ),
        ),
        const SizedBox(height: 12),
        ListTile(
          title: const Text('Next Tax Due Date'),
          subtitle: Text(_selectedTaxDueDate != null
              ? _selectedTaxDueDate.toString().split(' ')[0]
              : 'Select date'),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now().add(const Duration(days: 365)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 3650)),
            );
            if (date != null) {
              setState(() => _selectedTaxDueDate = date);
            }
          },
        ),
        const Divider(),
        const Text(
          'Fuel Tracking (Optional)',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _fuelConsumptionController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Average Fuel Consumption (km/liter)',
            border: OutlineInputBorder(),
            hintText: 'e.g., 15',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _tankCapacityController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Tank Capacity (liters)',
            border: OutlineInputBorder(),
            hintText: 'e.g., 50',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _refuelReminderController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Refuel Reminder (days)',
            border: OutlineInputBorder(),
            hintText: 'Remind me every X days',
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (_vehicleNameController.text.isNotEmpty &&
                _taxAmountController.text.isNotEmpty &&
                _selectedTaxDueDate != null) {
              setState(() {
                _vehicles.add({
                  'vehicleName': _vehicleNameController.text,
                  'regNumber': _regNumberController.text,
                  'taxAmount': double.tryParse(_taxAmountController.text) ?? 0,
                  'taxDueDate': _selectedTaxDueDate,
                  'fuelConsumption': _fuelConsumptionController.text.isNotEmpty
                      ? double.tryParse(_fuelConsumptionController.text)
                      : null,
                  'tankCapacity': _tankCapacityController.text.isNotEmpty
                      ? double.tryParse(_tankCapacityController.text)
                      : null,
                  'refuelReminder': _refuelReminderController.text.isNotEmpty
                      ? int.tryParse(_refuelReminderController.text)
                      : null,
                });
                _vehicleNameController.clear();
                _regNumberController.clear();
                _taxAmountController.clear();
                _fuelConsumptionController.clear();
                _tankCapacityController.clear();
                _refuelReminderController.clear();
                _selectedTaxDueDate = null;
              });
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Vehicle'),
        ),
        const SizedBox(height: 16),
        if (_vehicles.isNotEmpty) ...[
          const Text('Your Vehicles:',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._vehicles.asMap().entries.map((entry) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.directions_car),
                title: Text(entry.value['vehicleName']),
                subtitle: Text(
                    '${entry.value['regNumber']}\n'
                    'Tax: \$${entry.value['taxAmount']} - Due: ${entry.value['taxDueDate'].toString().split(' ')[0]}',
                    maxLines: 2),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    setState(() => _vehicles.removeAt(entry.key));
                  },
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
