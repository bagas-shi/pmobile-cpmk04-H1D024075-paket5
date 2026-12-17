import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Muat variabel lingkungan dari file .env
  await dotenv.load(fileName: '.env');

  // 2. Inisialisasi Supabase (hanya menggunakan URL & Anon Key)
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    publishableKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Auto-login: cek apakah sesi Supabase masih aktif
    final hasSession = Supabase.instance.client.auth.currentSession != null;

    return GetMaterialApp(
      title: 'Pencatat Kesehatan Harian',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      initialRoute: hasSession ? AppRoutes.home : AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}
