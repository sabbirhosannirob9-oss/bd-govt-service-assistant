import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  } catch (_) {}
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
        colorScheme: ColorScheme.fromSeed(seedColor: bdGreen, primary: bdGreen),
        textTheme: GoogleFonts.hindSiliguriTextTheme(),
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'সরকারি সেবা সহায়ক',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
