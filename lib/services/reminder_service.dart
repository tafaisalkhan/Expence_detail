import '../models/reminder.dart';
import 'user_profile_service.dart';

class ReminderService {
  final UserProfileService _profileService;

  ReminderService(this._profileService);

  Future<List<Reminder>> getAllReminders(String userId) async {
    final List<Reminder> reminders = [];
    final now = DateTime.now();

    // Get child fee reminders
    final children = await _profileService.getChildren(userId).first;
    for (var child in children) {
      if (child.feePaymentDate != null) {
        final daysUntilDue = child.feePaymentDate!.difference(now).inDays;
        if (daysUntilDue <= 60) { // Show reminders 2 months before
          reminders.add(
            Reminder(
              id: 'child_fee_${child.id}',
              title: '${child.name} - School Fee',
              description: '${child.schoolName} - Annual Fee Due',
              type: ReminderType.childFee,
              dueDate: child.feePaymentDate!,
              amount: child.annualFee,
              isOverdue: child.feePaymentDate!.isBefore(now),
              itemId: child.id,
            ),
          );
        }
      }
    }

    // Get vehicle tax reminders
    final vehicles = await _profileService.getVehicles(userId).first;
    for (var vehicle in vehicles) {
      final daysUntilDue = vehicle.nextTaxDueDate.difference(now).inDays;
      if (daysUntilDue <= 60) { // Show reminders 2 months before
        reminders.add(
          Reminder(
            id: 'vehicle_tax_${vehicle.id}',
            title: '${vehicle.vehicleName} - Tax Due',
            description: 'Registration: ${vehicle.registrationNumber ?? "N/A"}',
            type: ReminderType.vehicleTax,
            dueDate: vehicle.nextTaxDueDate,
            amount: vehicle.taxAmount,
            isOverdue: vehicle.nextTaxDueDate.isBefore(now),
            itemId: vehicle.id,
          ),
        );
      }
    }

    // Get fuel refill reminders
    for (var vehicle in vehicles) {
      if (vehicle.refuelReminderDays != null) {
        final reminderDate = _profileService.getNextRefuelReminder(vehicle.id!);
        if (reminderDate != null && reminderDate.difference(now).inDays <= 7) {
          reminders.add(
            Reminder(
              id: 'fuel_${vehicle.id}',
              title: '${vehicle.vehicleName} - Fuel Reminder',
              description: 'Time to refuel (Every ${vehicle.refuelReminderDays} days)',
              type: ReminderType.fuelRefill,
              dueDate: reminderDate,
              amount: null,
              isOverdue: reminderDate.isBefore(now),
              itemId: vehicle.id,
            ),
          );
        }
      }
    }

    // Get grocery reminders (items not purchased recently)
    final groceryItems = await _profileService.getGroceryItems(userId).first;
    final groceryPurchases = await _profileService.getGroceryPurchases(userId).first;
    
    for (var item in groceryItems) {
      final lastPurchase = groceryPurchases
          .where((p) => p.groceryItemId == item.id)
          .fold<DateTime?>(
            null,
            (latest, current) =>
                latest == null || current.purchaseDate.isAfter(latest)
                    ? current.purchaseDate
                    : latest,
          );

      // Remind if not purchased in last 30 days
      if (lastPurchase == null || now.difference(lastPurchase).inDays >= 30) {
        final nextSuggestedDate = lastPurchase?.add(const Duration(days: 30)) ?? now;
        reminders.add(
          Reminder(
            id: 'grocery_${item.id}',
            title: 'Buy ${item.name}',
            description: item.category != null 
                ? 'Category: ${item.category}${item.lastPrice != null ? " - Last price: \$${item.lastPrice}" : ""}'
                : item.lastPrice != null ? 'Last price: \$${item.lastPrice}' : 'Add to shopping list',
            type: ReminderType.grocery,
            dueDate: nextSuggestedDate,
            amount: item.lastPrice,
            isOverdue: lastPurchase != null && now.difference(lastPurchase).inDays > 35,
            itemId: item.id,
          ),
        );
      }
    }

    // Sort by urgency: overdue first, then by date
    reminders.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      return a.dueDate.compareTo(b.dueDate);
    });

    return reminders;
  }

  Future<int> getUrgentRemindersCount(String userId) async {
    final reminders = await getAllReminders(userId);
    return reminders.where((r) => r.isUrgent).length;
  }
}
