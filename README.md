# MyExpense - Expense Tracking App

A comprehensive Flutter application for tracking personal expenses with Firebase authentication and cloud storage.

## Features

### Authentication
- ✅ Email/Password registration and login
- ✅ Google Sign-In integration
- ✅ Secure Firebase Authentication
- ✅ User profile management

### Expense Management
- ✅ Add, edit, and delete expenses
- ✅ Multiple expense types:
  - Fee (late fees, penalties)
  - Grocery
  - Transport
  - Utilities
  - Entertainment
  - Healthcare
  - Education
  - Other
- ✅ Track actual expense amount
- ✅ Track extra payments (late fees, additional items)
- ✅ Optional notes for each expense
- ✅ Date selection for expenses
- ✅ Real-time expense updates

### Visualization & Statistics
- ✅ Pie chart showing expense distribution by category
- ✅ Bar chart showing category breakdown
- ✅ Multiple time period views:
  - This Week
  - This Month
  - Last 3 Months
  - This Year
- ✅ Summary cards showing:
  - Total expenses
  - Total expense count
  - Base expenses (actual amounts)
  - Extra payments

### User Interface
- ✅ Modern Material 3 design
- ✅ Intuitive navigation with bottom navigation bar
- ✅ Beautiful charts and visualizations
- ✅ Responsive layouts
- ✅ Color-coded expense categories
- ✅ Icon-based category representation

## Tech Stack

- **Framework**: Flutter 3.x
- **Language**: Dart
- **Backend**: Firebase
  - Firebase Authentication
  - Cloud Firestore
  - Google Sign-In
- **Charts**: fl_chart
- **State Management**: Provider
- **Date Formatting**: intl

## Project Structure

```
myexpense/
├── lib/
│   ├── models/
│   │   ├── expense.dart          # Expense data model
│   │   └── user_model.dart       # User data model
│   ├── screens/
│   │   ├── login_screen.dart     # Login UI
│   │   ├── signup_screen.dart    # Registration UI
│   │   ├── home_screen.dart      # Main navigation
│   │   ├── expense_list_screen.dart  # List of expenses
│   │   ├── add_expense_screen.dart   # Add/Edit expense
│   │   └── statistics_screen.dart    # Charts & stats
│   ├── services/
│   │   ├── auth_service.dart     # Authentication logic
│   │   └── expense_service.dart  # Expense CRUD operations
│   └── main.dart                 # App entry point
├── android/
├── ios/
└── pubspec.yaml
```

## Getting Started

### Prerequisites

- Flutter SDK (latest version)
- Dart SDK
- Android Studio / Xcode (for mobile development)
- Firebase account
- Google account (for Google Sign-In)

### Installation

1. **Install dependencies**
   ```bash
   flutter pub get
   ```

2. **Firebase Setup**
   
   Follow the detailed instructions in [FIREBASE_SETUP.md](FIREBASE_SETUP.md)
   
   Quick setup:
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase
   flutterfire configure
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Firebase Configuration

### Firestore Collections

#### users
```json
{
  "uid": "string",
  "email": "string",
  "displayName": "string",
  "photoURL": "string",
  "createdAt": "timestamp"
}
```

#### expenses
```json
{
  "userId": "string",
  "type": "string (fee|grocery|transport|utilities|entertainment|healthcare|education|other)",
  "actualExpense": "number",
  "extraPay": "number",
  "notes": "string (optional)",
  "date": "timestamp",
  "createdAt": "timestamp"
}
```

### Security Rules

See [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for recommended Firestore security rules.

## Usage

### Creating an Account
1. Launch the app
2. Tap "Sign Up"
3. Enter your name, email, and password
4. Or use "Sign in with Google"

### Adding an Expense
1. Navigate to the Expenses tab
2. Tap the + button
3. Select expense type
4. Enter actual expense amount (required)
5. Enter extra pay amount (optional - for late fees, extra items)
6. Add notes (optional)
7. Select date
8. Tap "Add Expense"

### Viewing Statistics
1. Navigate to the Statistics tab
2. Select a time period (This Week, This Month, etc.)
3. View pie chart for category distribution
4. View bar chart for detailed breakdown
5. See summary cards for totals

### Editing/Deleting Expenses
- **Edit**: Tap on any expense in the list
- **Delete**: Long press on an expense and confirm deletion

## Key Features Explained

### Expense Types
- **Fee**: Late fees, penalties, service charges
- **Grocery**: Food, household items
- **Transport**: Gas, public transport, taxi
- **Utilities**: Electricity, water, internet
- **Entertainment**: Movies, games, subscriptions
- **Healthcare**: Medical bills, medicines
- **Education**: Books, courses, tuition
- **Other**: Miscellaneous expenses

### Actual Expense vs Extra Pay
- **Actual Expense**: The base amount of the expense (required)
- **Extra Pay**: Additional charges like:
  - Late fees
  - Extra items not originally planned
  - Service charges
  - Tips

This separation helps you understand:
- Your planned spending vs actual spending
- Impact of extra charges on your budget
- Areas where you can save money

## Troubleshooting

### Firebase initialization error
- Ensure you've run `flutterfire configure`
- Check that `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are in the correct locations

### Google Sign-In not working
- Verify Google Sign-In is enabled in Firebase Console
- Check SHA-1 fingerprint is added in Firebase (Android)
- Verify URL scheme in Info.plist (iOS)

### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

## Future Enhancements

- [ ] Budget setting and tracking
- [ ] Expense categories customization
- [ ] Recurring expenses
- [ ] Export data to CSV/PDF
- [ ] Dark mode
- [ ] Multi-currency support
- [ ] Receipt photo attachment
- [ ] Expense sharing/splitting
- [ ] Push notifications for budget limits
- [ ] Offline mode support

## Contributing

Feel free to fork this project and submit pull requests for any improvements.

## License

This project is open source and available under the MIT License.

---

**Happy Expense Tracking! 💰📊**
