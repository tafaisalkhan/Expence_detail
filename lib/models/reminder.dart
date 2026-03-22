enum ReminderType {
  childFee,
  vehicleTax,
  fuelRefill,
  grocery,
  other,
}

class Reminder {
  final String id;
  final String title;
  final String description;
  final ReminderType type;
  final DateTime dueDate;
  final double? amount;
  final bool isOverdue;
  final String? itemId; // Reference to child, vehicle, or grocery item

  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.dueDate,
    this.amount,
    required this.isOverdue,
    this.itemId,
  });

  int get daysUntilDue {
    final now = DateTime.now();
    final difference = dueDate.difference(DateTime(now.year, now.month, now.day));
    return difference.inDays;
  }

  String get urgencyLevel {
    if (isOverdue) return 'Overdue';
    final days = daysUntilDue;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    if (days <= 7) return 'This Week';
    if (days <= 30) return 'This Month';
    return 'Later';
  }

  bool get isUrgent {
    return isOverdue || daysUntilDue <= 7;
  }
}
