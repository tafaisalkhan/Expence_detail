import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../services/reminder_service.dart';
import '../models/reminder.dart';
import 'add_grocery_purchase_screen.dart';
import 'add_fuel_purchase_screen.dart';

class RemindersScreen extends StatelessWidget {
  RemindersScreen({super.key});

  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();

  Color _getReminderColor(Reminder reminder) {
    if (reminder.isOverdue) return Colors.red;
    if (reminder.daysUntilDue <= 3) return Colors.orange;
    if (reminder.daysUntilDue <= 7) return Colors.amber;
    return Colors.blue;
  }

  IconData _getReminderIcon(ReminderType type) {
    switch (type) {
      case ReminderType.childFee:
        return Icons.school;
      case ReminderType.vehicleTax:
        return Icons.directions_car;
      case ReminderType.fuelRefill:
        return Icons.local_gas_station;
      case ReminderType.grocery:
        return Icons.shopping_cart;
      case ReminderType.other:
        return Icons.notifications;
    }
  }

  void _handleReminderTap(BuildContext context, Reminder reminder) {
    if (reminder.type == ReminderType.grocery) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AddGroceryPurchaseScreen(),
        ),
      );
    } else if (reminder.type == ReminderType.fuelRefill) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const AddFuelPurchaseScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _authService.currentUser?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Please login first')),
      );
    }

    final reminderService = ReminderService(_profileService);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders & Alerts'),
      ),
      body: FutureBuilder<List<Reminder>>(
        future: reminderService.getAllReminders(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final reminders = snapshot.data ?? [];

          if (reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Reminders',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'re all caught up!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            );
          }

          // Group reminders by urgency
          final overdueReminders = reminders.where((r) => r.isOverdue).toList();
          final upcomingReminders = reminders.where((r) => !r.isOverdue).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Summary Card
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Reminder Summary',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSummaryItem(
                            'Overdue',
                            overdueReminders.length,
                            Colors.red,
                          ),
                          _buildSummaryItem(
                            'Upcoming',
                            upcomingReminders.length,
                            Colors.orange,
                          ),
                          _buildSummaryItem(
                            'Total',
                            reminders.length,
                            Colors.blue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Overdue Section
              if (overdueReminders.isNotEmpty) ...[
                _buildSectionHeader('Overdue', overdueReminders.length, Colors.red),
                const SizedBox(height: 8),
                ...overdueReminders.map((reminder) => _buildReminderCard(context, reminder)),
                const SizedBox(height: 16),
              ],

              // Upcoming Section
              if (upcomingReminders.isNotEmpty) ...[
                _buildSectionHeader('Upcoming', upcomingReminders.length, Colors.blue),
                const SizedBox(height: 8),
                ...upcomingReminders.map((reminder) => _buildReminderCard(context, reminder)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          '$title ($count)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(BuildContext context, Reminder reminder) {
    final color = _getReminderColor(reminder);
    final icon = _getReminderIcon(reminder.type);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _handleReminderTap(context, reminder),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reminder.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color, width: 1),
                    ),
                    child: Text(
                      reminder.urgencyLevel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM dd, yyyy').format(reminder.dueDate),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  if (reminder.amount != null)
                    Row(
                      children: [
                        Icon(Icons.attach_money, size: 16, color: Colors.grey.shade600),
                        Text(
                          reminder.amount!.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (reminder.daysUntilDue >= 0 && !reminder.isOverdue) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: reminder.daysUntilDue <= 30
                      ? 1 - (reminder.daysUntilDue / 30)
                      : 0,
                  backgroundColor: Colors.grey.shade200,
                  color: color,
                ),
                const SizedBox(height: 4),
                Text(
                  '${reminder.daysUntilDue} days remaining',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ] else if (reminder.isOverdue) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: color),
                    const SizedBox(width: 4),
                    Text(
                      '${reminder.daysUntilDue.abs()} days overdue',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
