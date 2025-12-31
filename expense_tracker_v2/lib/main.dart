import 'package:expense_tracker_v2/providers/analytics_provider.dart';
import 'package:expense_tracker_v2/providers/contact_provider.dart';
import 'package:expense_tracker_v2/providers/notification_provider.dart';
import 'package:expense_tracker_v2/providers/settings_provider.dart';
import 'package:expense_tracker_v2/providers/theme_provider.dart';
import 'package:expense_tracker_v2/providers/transfer_provider.dart';
import 'package:expense_tracker_v2/screens/analytics_screen.dart';
import 'package:expense_tracker_v2/screens/dashboard_screen.dart';
import 'package:expense_tracker_v2/screens/login_screen.dart';
import 'package:expense_tracker_v2/screens/notification_screen.dart';
import 'package:expense_tracker_v2/screens/profile_screen.dart';
import 'package:expense_tracker_v2/screens/settings_screen.dart';
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:expense_tracker_v2/services/sound_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/transaction_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Independent services
        Provider<SoundService>(create: (_) => SoundService()),
        Provider<NotificationService>(create: (_) => NotificationService()),

        // AuthProvider is the root of user state
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),

        // Other independent providers
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),

        // Dependent providers that react to AuthProvider changes
        ChangeNotifierProxyProvider<AuthProvider, TransactionProvider>(
          create: (_) => TransactionProvider(),
          update: (_, auth, previous) => previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ContactProvider>(
          create: (_) => ContactProvider(),
          update: (_, auth, previous) => previous!..updateUser(auth.currentUser),
        ),
        ChangeNotifierProxyProvider<AuthProvider, TransferProvider>(
          create: (_) => TransferProvider(),
          update: (_, auth, previous) => previous!..updateUser(auth.currentUser?.id),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (context) =>
              NotificationProvider(context.read<NotificationService>(), context.read<SoundService>()),
          update: (_, auth, previous) => previous!..updateUser(auth.currentUser?.id),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Expense Tracker',
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            themeMode: themeProvider.themeMode,
            home: Consumer<AuthProvider>(
              builder: (context, auth, _) {
                if (auth.isLoading) {
                  return const Scaffold(body: Center(child: CircularProgressIndicator()));
                }
                return auth.isAuthenticated ? const DashboardScreen() : const LoginScreen();
              },
            ),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/notifications': (context) => const NotificationScreen(),
              '/analytics': (context) => const AnalyticsScreen(),
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    var baseTheme = ThemeData(brightness: brightness, useMaterial3: true);
    var colorScheme =
        ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: brightness);

    return baseTheme.copyWith(
      colorScheme: colorScheme,
      textTheme: GoogleFonts.poppinsTextTheme(baseTheme.textTheme),
      scaffoldBackgroundColor: colorScheme.background,
      cardTheme: CardThemeData(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
