import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/expense_provider.dart';
import 'screens/firebase_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/expense_service.dart';
import 'services/firebase_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseReady = await FirebaseService.instance.initialize();

  runApp(
    PersonalExpenseTrackerApp(
      firebaseReady: firebaseReady,
      firebaseError: FirebaseService.instance.initializationError,
    ),
  );
}

class PersonalExpenseTrackerApp extends StatelessWidget {
  const PersonalExpenseTrackerApp({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
    this.authService,
    this.expenseService,
  });

  final bool firebaseReady;
  final String? firebaseError;
  final AuthService? authService;
  final ExpenseService? expenseService;

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      return MaterialApp(
        title: 'Personal Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: FirebaseSetupScreen(errorMessage: firebaseError),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) =>
              AuthProvider(authService: authService ?? AuthService()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ExpenseProvider>(
          create: (_) => ExpenseProvider(
            expenseService: expenseService ?? ExpenseService(),
          ),
          update: (_, auth, expenses) {
            final provider =
                expenses ??
                ExpenseProvider(
                  expenseService: expenseService ?? ExpenseService(),
                );
            provider.bindToUser(auth.user?.uid);
            return provider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Personal Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    switch (auth.status) {
      case AuthStatus.initializing:
        return const SplashScreen();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
      case AuthStatus.authenticated:
        return const HomeScreen();
    }
  }
}
