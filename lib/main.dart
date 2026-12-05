import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'screens/home_screen.dart';
import 'services/tts_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  } catch (_) {
    // অফলাইন মোডে বিল্ট-ইন ক্যাশ দিয়ে চলবে
  }

  await BanglaTtsService().init();

  runApp(const GovtServiceAssistantApp());
}

class GovtServiceAssistantApp extends StatelessWidget {
  const GovtServiceAssistantApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bdGreen = Color(0xFF006A4E);

    return MaterialApp(
      title: 'সরকারি সেবা সহায়ক',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bdGreen,
          primary: bdGreen,
          secondary: const Color(0xFFF42A41),
          surface: const Color(0xFFF5F8F6),
        ),
        textTheme: GoogleFonts.hindSiliguriTextTheme().copyWith(
          bodyLarge: GoogleFonts.hindSiliguri(fontSize: 20, color: Colors.black),
          bodyMedium: GoogleFonts.hindSiliguri(fontSize: 18, color: Colors.black),
          titleLarge: GoogleFonts.hindSiliguri(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
