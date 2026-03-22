import 'package:flutter/material.dart';
// Firebase temporarily disabled
// import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'package:intl/intl.dart';
import '../services/expense_service.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;
  final String? initialCategory;

  const AddExpenseScreen({super.key, this.expense, this.initialCategory});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _actualExpenseController = TextEditingController();
  final _extraPayController = TextEditingController();
  final _notesController = TextEditingController();
  final _expenseService = ExpenseService();
  final _authService = AuthService();

  ExpenseType _selectedType = ExpenseType.grocery;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Set initial category if provided
    if (widget.initialCategory != null) {
      _selectedType = _getCategoryType(widget.initialCategory!);
    }

    if (widget.expense != null) {
      _actualExpenseController.text = widget.expense!.actualExpense
          .toStringAsFixed(2);
      _extraPayController.text = widget.expense!.extraPay.toStringAsFixed(2);
      _notesController.text = widget.expense!.notes ?? '';
      _selectedType = widget.expense!.type;
      _selectedDate = widget.expense!.date;
    }
  }

  ExpenseType _getCategoryType(String category) {
    switch (category.toLowerCase()) {
      case 'school fee':
      case 'education':
        return ExpenseType.education;
      case 'house rent':
      case 'utilities':
        return ExpenseType.utilities;
      case 'medical':
      case 'healthcare':
        return ExpenseType.healthcare;
      case 'shopping':
      case 'grocery':
        return ExpenseType.grocery;
      case 'food & dining':
      case 'entertainment':
        return ExpenseType.entertainment;
      default:
        return ExpenseType.other;
    }
  }

  @override
  void dispose() {
    _actualExpenseController.dispose();
    _extraPayController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final userId = _authService.currentUser?.uid;
        if (userId == null) {
          throw Exception('User not logged in');
        }

        final expense = Expense(
          id: widget.expense?.id,
          userId: userId,
          type: _selectedType,
          actualExpense: double.parse(_actualExpenseController.text),
          extraPay: _extraPayController.text.isEmpty
              ? 0.0
              : double.parse(_extraPayController.text),
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          date: _selectedDate,
          createdAt: widget.expense?.createdAt ?? DateTime.now(),
        );

        if (widget.expense == null) {
          await _expenseService.addExpense(expense);
        } else {
          await _expenseService.updateExpense(expense);
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.expense == null
                    ? 'Expense added successfully'
                    : 'Expense updated successfully',
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add Expense' : 'Edit Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Expense Type Dropdown
              DropdownButtonFormField<ExpenseType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Expense Type',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: ExpenseType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Date Picker
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 16),

              // Actual Expense Field
              TextFormField(
                controller: _actualExpenseController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Actual Expense',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                  helperText: 'Required: Base amount of the expense',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the actual expense';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  if (double.parse(value) <= 0) {
                    return 'Amount must be greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Extra Pay Field (Optional)
              TextFormField(
                controller: _extraPayController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Extra Pay (Optional)',
                  prefixIcon: Icon(Icons.add_circle_outline),
                  border: OutlineInputBorder(),
                  helperText: 'Optional: Late fee, extra items, etc.',
                ),
                validator: (value) {
                  if (value != null &&
                      value.isNotEmpty &&
                      double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  if (value != null &&
                      value.isNotEmpty &&
                      double.parse(value) < 0) {
                    return 'Amount cannot be negative';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Notes Field (Optional)
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                  helperText: 'Optional: Extra items, description, etc.',
                ),
              ),
              const SizedBox(height: 24),

              // Total Display
              if (_actualExpenseController.text.isNotEmpty &&
                  double.tryParse(_actualExpenseController.text) != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Total Expense',
                        style: TextStyle(color: Colors.grey[700], fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${_calculateTotal().toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveExpense,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.expense == null
                            ? 'Add Expense'
                            : 'Update Expense',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateTotal() {
    final actual = double.tryParse(_actualExpenseController.text) ?? 0;
    final extra = double.tryParse(_extraPayController.text) ?? 0;
    return actual + extra;
  }
}
