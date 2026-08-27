import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'providers/auth_provider.dart';
import 'ui/auth/auth_wrapper.dart';
import 'ui/auth/login_page.dart';
import 'ui/cliente/cliente_dashboard.dart';
import 'ui/entrenador/entrenador_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('es_ES', null);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BodyXtream',
      debugShowCheckedModeBanner: false,
      // Añadimos soporte de localización
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('es', 'ES'),
      ],
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF39FF14), // Verde Neón
          primary: const Color(0xFF39FF14),
          surface: const Color(0xFF0C1609),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0C1609),
          elevation: 0,
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/cliente': (context) => const ClienteDashboard(),
        '/entrenador': (context) => const EntrenadorDashboard(),
      },
    );
  }
}
