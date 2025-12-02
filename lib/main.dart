import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/signup_screen.dart';
import 'services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = AuthService();
  runApp(ExpenseTrackerApp(authService: authService));
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key, required this.authService});

  final AuthService authService;

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  late final Future<bool> _bootstrapFuture;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _bootstrapSession();
  }

  Future<bool> _bootstrapSession() async {
    try {
      final loggedIn = await widget.authService.isLoggedIn();
      if (loggedIn) {
        return true;
      }
      return await widget.authService.refreshToken();
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF007AFF),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontFamily: 'Helvetica'),
          bodyMedium: TextStyle(fontFamily: 'Helvetica'),
          bodyLarge: TextStyle(fontFamily: 'Helvetica'),
        ),
      ),
      routes: {
        '/login': (context) => LoginScreen(authService: widget.authService),
        '/signup': (context) => SignupScreen(authService: widget.authService),
        '/home': (context) => HomeScreen(authService: widget.authService),
        '/profile': (context) => ProfileScreen(),
      },
      home: FutureBuilder<bool>(
        future: _bootstrapFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final isLoggedIn = snapshot.data ?? false;
          return isLoggedIn
              ? HomeScreen(authService: widget.authService)
              : LoginScreen(authService: widget.authService);
        },
      ),
    );
  }
}
