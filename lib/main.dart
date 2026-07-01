import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Tambahkan ini
import 'package:provider/provider.dart';
import 'mobile/splash_screen.dart';
import 'mobile/login_screen.dart';
import 'mobile/register_screen.dart';
import 'web/admin_dashboard.dart';
import 'web/guru_dashboard.dart';
import 'web/login_web.dart'; // Tambahkan ini
import 'services/theme_provider.dart';
import 'services/user_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'BK Pengaduan',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      // Tema Terang
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF3F51B5),
        scaffoldBackgroundColor: Colors.white,
      ),
      // Tema Gelap
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF3F51B5),
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1E1E1E)),
      ),
      initialRoute: '/splash_screen',
      routes: {
        '/splash_screen': (context) => const SplashScreen(),
        '/login': (context) => kIsWeb ? const LoginWeb() : const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/admin_dashboard': (context) => const AdminDashboard(),
        '/guru_dashboard': (context) => const GuruDashboard(),
      },
    );
  }
}
