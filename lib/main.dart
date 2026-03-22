import 'package:flutter/material.dart';
// Firebase temporarily disabled
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/category_selection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase temporarily disabled
  bool firebaseInitialized = false;
  // try {
  //   await Firebase.initializeApp(
  //     options: DefaultFirebaseOptions.currentPlatform,
  //   );
  //   firebaseInitialized = true;
  //   print('✅ Firebase initialized successfully');
  // } catch (e) {
  //   print('⚠️  Firebase initialization error: $e');
  //   print('📝 Running in DEMO mode - Firebase features disabled');
  //   print('💡 To enable Firebase, run: flutterfire configure');
  // }

  print('📝 Running in DEMO mode - Firebase disabled');
  runApp(MyApp(firebaseEnabled: firebaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool firebaseEnabled;

  const MyApp({super.key, this.firebaseEnabled = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyExpense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
        ),
      ),
      // Show login screen first
      home: const LoginScreen(),
      // home: const CategorySelectionScreen(),
      // home: const DemoModeScreen(),
      // home: firebaseEnabled
      //     ? StreamBuilder<User?>(
      //         stream: FirebaseAuth.instance.authStateChanges(),
      //         builder: (context, snapshot) {
      //           if (snapshot.connectionState == ConnectionState.waiting) {
      //             return const Scaffold(
      //               body: Center(child: CircularProgressIndicator()),
      //             );
      //           }

      //           if (snapshot.hasData) {
      //             return const HomeScreen();
      //           }

      //           return const LoginScreen();
      //         },
      //       )
      //     : const DemoModeScreen(),
    );
  }
}

// Demo Mode Screen when Firebase is not configured
class DemoModeScreen extends StatelessWidget {
  const DemoModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyExpense - Demo Mode'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 100,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),
              Text(
                'Firebase Not Configured',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'The app is running in demo mode without Firebase backend.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'To enable full functionality:',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildStep('1', 'Open terminal in project directory'),
                      _buildStep('2', 'Run: flutterfire configure'),
                      _buildStep('3', 'Select your Firebase project'),
                      _buildStep('4', 'Choose platforms (Linux, Web, Android)'),
                      _buildStep(
                        '5',
                        'Enable Authentication in Firebase Console',
                      ),
                      _buildStep('6', 'Create Firestore Database'),
                      _buildStep('7', 'Restart the app'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.preview),
                label: const Text('Preview UI (No Backend)'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'You can preview the UI, but login/signup won\'t work',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.teal,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
