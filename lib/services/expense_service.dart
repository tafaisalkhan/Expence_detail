// Firebase temporarily disabled
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../models/expense.dart';

class ExpenseService {
  // Firebase temporarily disabled
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Mock in-memory storage for demo mode
  final List<Expense> _mockExpenses = [];
  final StreamController<List<Expense>> _expensesController = StreamController<List<Expense>>.broadcast();

  // Add expense (Demo mode)
  Future<void> addExpense(Expense expense) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Create expense with generated ID
      final newExpense = Expense(
        id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
        userId: expense.userId,
        actualExpense: expense.actualExpense,
        extraPay: expense.extraPay,
        type: expense.type,
        notes: expense.notes,
        date: expense.date,
        createdAt: expense.createdAt,
      );
      
      _mockExpenses.add(newExpense);
      _expensesController.add(List.from(_mockExpenses));
    } catch (e) {
      throw Exception('Failed to add expense: ${e.toString()}');
    }
  }

  // Update expense (Demo mode)
  Future<void> updateExpense(Expense expense) async {
    try {
      if (expense.id == null) {
        throw Exception('Expense ID is required for update');
      }
      
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      final index = _mockExpenses.indexWhere((e) => e.id == expense.id);
      if (index != -1) {
        _mockExpenses[index] = expense;
        _expensesController.add(List.from(_mockExpenses));
      }
    } catch (e) {
      throw Exception('Failed to update expense: ${e.toString()}');
    }
  }

  // Delete expense (Demo mode)
  Future<void> deleteExpense(String expenseId) async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      _mockExpenses.removeWhere((e) => e.id == expenseId);
      _expensesController.add(List.from(_mockExpenses));
    } catch (e) {
      throw Exception('Failed to delete expense: ${e.toString()}');
    }
  }

  // Get expenses stream for a user (Demo mode)
  Stream<List<Expense>> getExpensesStream(String userId) {
    // Initial data emission
    Future.delayed(Duration.zero, () {
      final userExpenses = _mockExpenses
          .where((e) => e.userId == userId)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _expensesController.add(userExpenses);
    });
    
    return _expensesController.stream.map((expenses) {
      return expenses
          .where((e) => e.userId == userId)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  // Get expenses for a date range (Demo mode)
  Stream<List<Expense>> getExpensesByDateRange(
      String userId, DateTime startDate, DateTime endDate) {
    return _expensesController.stream.map((expenses) {
      return expenses
          .where((e) =>
              e.userId == userId &&
              e.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              e.date.isBefore(endDate.add(const Duration(days: 1))))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  // Get expenses by type (Demo mode)
  Stream<List<Expense>> getExpensesByType(String userId, ExpenseType type) {
    return _expensesController.stream.map((expenses) {
      return expenses
          .where((e) => e.userId == userId && e.type == type)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
  }
  
  // Clean up
  void dispose() {
    _expensesController.close();
  }
}
