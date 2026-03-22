import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../models/vehicle_info.dart';

class AddFuelPurchaseScreen extends StatefulWidget {
  const AddFuelPurchaseScreen({super.key});

  @override
  State<AddFuelPurchaseScreen> createState() => _AddFuelPurchaseScreenState();
}

class _AddFuelPurchaseScreenState extends State<AddFuelPurchaseScreen> {
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();
  final _litersController = TextEditingController();
  final _priceController = TextEditingController();
  final _odometerController = TextEditingController();

  VehicleInfo? _selectedVehicle;
  String _selectedFuelType = 'Petrol';
  bool _isFull = true;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  final List<String> _fuelTypes = ['Petrol', 'Diesel', 'CNG', 'Electric'];

  @override
  void dispose() {
    _litersController.dispose();
    _priceController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _savePurchase() async {
    if (_selectedVehicle == null ||
        _litersController.text.isEmpty ||
        _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) throw Exception('User not logged in');

      final purchase = FuelPurchase(
        userId: userId,
        vehicleId: _selectedVehicle!.id!,
        vehicleName: _selectedVehicle!.vehicleName,
        liters: double.parse(_litersController.text),
        pricePerLiter: double.parse(_priceController.text),
        currentOdometer: _odometerController.text.isNotEmpty
            ? double.parse(_odometerController.text)
            : null,
        purchaseDate: _selectedDate,
        fuelType: _selectedFuelType,
        isFull: _isFull,
      );

      await _profileService.addFuelPurchase(purchase);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fuel purchase added successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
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
      appBar: AppBar(
        title: const Text('Add Fuel Purchase'),
      ),
      body: userId == null
          ? const Center(child: Text('Please login first'))
          : StreamBuilder<List<VehicleInfo>>(
              stream: _profileService.getVehicles(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final vehicles = snapshot.data ?? [];

                if (vehicles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.directions_car_outlined,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No vehicles found'),
                        const SizedBox(height: 8),
                        const Text(
                          'Please add vehicles in your profile first',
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
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Vehicle',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<VehicleInfo>(
                                value: _selectedVehicle,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  hintText: 'Choose vehicle',
                                ),
                                items: vehicles.map((vehicle) {
                                  return DropdownMenuItem(
                                    value: vehicle,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(vehicle.vehicleName),
                                        if (vehicle.registrationNumber != null)
                                          Text(
                                            vehicle.registrationNumber!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (vehicle) {
                                  setState(() => _selectedVehicle = vehicle);
                                },
                              ),
                              if (_selectedVehicle != null &&
                                  _selectedVehicle!.refuelReminderDays !=
                                      null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.info_outline,
                                          size: 16, color: Colors.blue),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Reminder set for every ${_selectedVehicle!.refuelReminderDays} days',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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
                                'Fuel Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _selectedFuelType,
                                decoration: const InputDecoration(
                                  labelText: 'Fuel Type',
                                  border: OutlineInputBorder(),
                                ),
                                items: _fuelTypes.map((type) {
                                  return DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedFuelType = value);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _litersController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Liters',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: _priceController,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                        labelText: 'Price/Liter',
                                        border: OutlineInputBorder(),
                                        prefixText: '\$ ',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _odometerController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Current Odometer (km) - Optional',
                                  border: OutlineInputBorder(),
                                  hintText: 'Current km reading',
                                ),
                              ),
                              const SizedBox(height: 16),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Tank Filled Completely?'),
                                value: _isFull,
                                onChanged: (value) {
                                  setState(() => _isFull = value);
                                },
                              ),
                              const SizedBox(height: 8),
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Purchase Date'),
                                subtitle: Text(
                                  DateFormat('MMM dd, yyyy')
                                      .format(_selectedDate),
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
                              if (_litersController.text.isNotEmpty &&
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
                                      '\$${((double.tryParse(_litersController.text) ?? 0) * (double.tryParse(_priceController.text) ?? 0)).toStringAsFixed(2)}',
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
                                'Save Fuel Purchase',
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
