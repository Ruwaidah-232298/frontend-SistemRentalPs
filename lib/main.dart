import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ps_rental/providers/auth_provider.dart';
import 'package:ps_rental/providers/playstation_provider.dart';
import 'package:ps_rental/providers/rental_provider.dart';
import 'package:ps_rental/providers/customer_provider.dart';
import 'package:ps_rental/screens/splash_screen.dart';
import 'package:ps_rental/screens/login_screen.dart';
import 'package:ps_rental/screens/playstation_dashboard.dart';
import 'package:ps_rental/screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const PSRentalApp());
}

class PSRentalApp extends StatelessWidget {
  const PSRentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PlaystationProvider()),
        ChangeNotifierProvider(create: (_) => RentalProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
      ],
      child: MaterialApp(
        title: 'PS Rental System',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isLoading) {
              return const SplashScreen();
            }
            
            if (authProvider.isAuthenticated) {
              return const PlaystationDashboard();
            } else {
              return const LoginScreen();
            }
          },
        ),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const PlaystationDashboard(),
        },
      ),
    );
  }
}
