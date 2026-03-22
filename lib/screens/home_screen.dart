import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../services/reminder_service.dart';
import 'add_expense_screen.dart';
import 'add_grocery_purchase_screen.dart';
import 'add_fuel_purchase_screen.dart';
import 'expense_list_screen.dart';
import 'statistics_screen.dart';
import 'reminders_screen.dart';
import 'profile_setup_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final _authService = AuthService();
  final _profileService = UserProfileService();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      ExpenseListScreen(),
      const StatisticsScreen(),
      RemindersScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _signOut() async {
    try {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MyExpense'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Quick Add',
            onSelected: (value) {
              if (value == 'expense') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                );
              } else if (value == 'grocery') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddGroceryPurchaseScreen(),
                  ),
                );
              } else if (value == 'fuel') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddFuelPurchaseScreen(),
                  ),
                );
              } else if (value == 'profile') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'expense',
                child: ListTile(
                  leading: Icon(Icons.attach_money),
                  title: Text('Add Expense'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'grocery',
                child: ListTile(
                  leading: Icon(Icons.shopping_cart),
                  title: Text('Grocery Purchase'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'fuel',
                child: ListTile(
                  leading: Icon(Icons.local_gas_station),
                  title: Text('Fuel Purchase'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Manage Profile'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Account'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Name: ${user?.displayName ?? 'N/A'}'),
                      const SizedBox(height: 8),
                      Text('Email: ${user?.email ?? 'N/A'}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _signOut();
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: FutureBuilder<int>(
        future: _authService.currentUser?.uid != null
            ? ReminderService(
                _profileService,
              ).getUrgentRemindersCount(_authService.currentUser!.uid)
            : Future.value(0),
        builder: (context, snapshot) {
          final urgentCount = snapshot.data ?? 0;

          return BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.list),
                label: 'Expenses',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Statistics',
              ),
              BottomNavigationBarItem(
                icon: urgentCount > 0
                    ? Badge(
                        label: Text(urgentCount.toString()),
                        child: const Icon(Icons.notifications),
                      )
                    : const Icon(Icons.notifications_outlined),
                label: 'Reminders',
              ),
            ],
          );
        },
      ),
    );
  }
}
