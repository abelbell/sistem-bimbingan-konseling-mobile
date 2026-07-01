import 'package:flutter/material.dart';
import '../mobile/login_screen.dart';
import '../mobile/register_screen.dart';
import '../mobile/dashboard_screen.dart';
import '../mobile/add_pengaduan_screen.dart';
import '../mobile/detail_konseling_screen.dart';
import '../models/user.dart';
import '../models/konseling.dart';

class MobileRoutes {
  // Fungsi untuk generate route dengan arguments
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => RegisterScreen());
      case '/dashboard':
        final user = settings.arguments as User?;
        if (user != null) {
          return MaterialPageRoute(builder: (_) => DashboardScreen(user: user));
        }
        return null;
      case '/add_pengaduan':
        final idSiswa = settings.arguments as int?;
        if (idSiswa != null) {
          return MaterialPageRoute(builder: (_) => AddPengaduanScreen(idSiswa: idSiswa));
        }
        return null;
      case '/detail_konseling':
        final konselingList = settings.arguments as List<Konseling>?;
        if (konselingList != null) {
          return MaterialPageRoute(builder: (_) => DetailKonselingScreen(konselingList: konselingList));
        }
        return null;
      default:
        return null;
    }
  }

  // Fungsi helper untuk navigasi dengan arguments
  static void navigate(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static void replace(BuildContext context, String routeName, {Object? arguments}) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }
}