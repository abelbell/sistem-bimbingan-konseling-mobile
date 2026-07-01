import 'package:flutter/material.dart';
import '../web/admin_dashboard.dart';
import '../web/guru_dashboard.dart';
import '../web/siswa_crud.dart';
import '../web/pengaduan_crud.dart';
import '../web/guru_crud.dart';
import '../web/jadwal_crud.dart';

class WebRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/admin_dashboard': (context) => AdminDashboard(),
    '/guru_dashboard': (context) => GuruDashboard(),
    '/siswa_crud': (context) => SiswaCrud(),
    '/pengaduan_crud': (context) => PengaduanCrudScreen(),
    '/guru_crud': (context) => GuruCrud(),
    '/jadwal_crud': (context) => JadwalCrud(),
  };

  static void navigate(BuildContext context, String routeName) {
    Navigator.pushNamed(context, routeName);
  }

  static void replace(BuildContext context, String routeName) {
    Navigator.pushReplacementNamed(context, routeName);
  }
}