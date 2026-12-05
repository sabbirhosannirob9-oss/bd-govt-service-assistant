import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://tmqmpqkbgwileouiglpi.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_73k9ir1Kss7rTRAJytDEWA_GYrhqMas',
  );
}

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
      home: const HomeScreen(),
    );
  }
}

class ServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String fee;
  final String duration;
  final String portalUrl;
  final String voiceGuide;
  final List<String> documents;

  const ServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.fee,
    required this.duration,
    required this.portalUrl,
    required this.voiceGuide,
    required this.documents,
  });
}

const List<ServiceItem> kServices = [
  ServiceItem(
    title: 'নতুন এনআইডি (NID) আবেদন',
    subtitle: 'ভোটার নিবন্ধন ও জাতীয় পরিচয়পত্র সেবা',
    icon: Icons.badge_outlined,
    fee: 'বিনামূল্যে (নতুন নিবন্ধন)',
    duration: '১৫ – ৩০ কার্যদিবস',
    portalUrl: 'https://services.nidw.gov.bd',
    voiceGuide:
        'নতুন এনআইডি আবেদনের জন্য জন্ম নিবন্ধন সনদ, পিতা-মাতার এনআইডি কপি এবং নাগরিকত্ব সনদ সাথে রাখুন।',
    documents: [
      'অনলাইন জন্ম নিবন্ধন সনদ (১৭ ডিজিট)',
      'পিতা ও মাতার এনআইডি কার্ডের ফটোকপি',
      'শিক্ষাগত যোগ্যতার সনদ (প্রযোজ্য ক্ষেত্রে)',
      'চেয়ারম্যান/কাউন্সিলর কর্তৃক নাগরিকত্ব সনদ',
      'বিদ্যুৎ বা গ্যাস বিলের কপি (ঠিকানা যাচাই)',
    ],
  ),
  ServiceItem(
    title: 'ই-পাসপোর্ট (e-Passport) আবেদন',
    subtitle: 'নতুন পাসপোর্ট ও নবায়ন নির্দেশিকা',
    icon: Icons.menu_book_outlined,
    fee: '৪,০২৫ – ১৩,৮০০ টাকা (পৃষ্ঠা ও মেয়াদভেদে)',
    duration: '৭ – ২১ কার্যদিবস',
    portalUrl: 'https://www.epassport.gov.bd',
    voiceGuide:
        'ই-পাসপোর্ট আবেদনের আগে এনআইডি বা জন্ম নিবন্ধনের তথ্যের সাথে নামের বানান মিলিয়ে নিন।',
    documents: [
      'জাতীয় পরিচয়পত্র (NID) অথবা অনলাইন জন্ম নিবন্ধন',
      'অনলাইন আবেদন কপি (Summary) ও অ্যাপয়েন্টমেন্ট স্লিপ',
      'সরকারি ফি জমার রসিদ (A-Challan)',
      'পূর্ববর্তী পাসপোর্ট (নবায়নের ক্ষেত্রে)',
    ],
  ),
  ServiceItem(
    title: 'জন্ম ও মৃত্যু নিবন্ধন (BDRIS)',
    subtitle: 'নতুন জন্ম সনদ ও তথ্য সংশোধন',
    icon: Icons.child_care_outlined,
    fee: '৫০ – ১০০ টাকা',
    duration: '৩ – ৭ কার্যদিবস',
    portalUrl: 'https://bdris.gov.bd',
    voiceGuide:
        'জন্ম নিবন্ধনের জন্য ইপিআই টিকা কার্ড বা হাসপাতালের ছাড়পত্র এবং পিতা-মাতার নিবন্ধিত জন্ম সনদ প্রয়োজন।',
    documents: [
      'ইপিআই টিকা কার্ড বা হাসপাতালের জন্ম সনদ',
      'পিতা ও মাতার অনলাইন জন্ম নিবন্ধন ও এনআইডি',
      'হোল্ডিং ট্যাক্স পরিশোধের রসিদ',
    ],
  ),
  ServiceItem(
    title: 'জমির নামজারি ও খতিয়ান (e-Mutation)',
    subtitle: 'অনলাইন নামজারি, খতিয়ান ও ভূমি উন্নয়ন কর',
    icon: Icons.landscape_outlined,
    fee: '১,১৭০ টাকা (সরকার নির্ধারিত)',
    duration: '২৮ কার্যদিবস',
    portalUrl: 'https://mutation.land.gov.bd',
    voiceGuide:
        'নামজারি আবেদনের জন্য মূল দলিল, সর্বশেষ খতিয়ান এবং দাখিলা বা খাজনা রসিদ স্ক্যান করে প্রস্তুত রাখুন।',
    documents: [
      'ক্রয় বা বণ্টন দলিলের স্ক্যান কপি',
      'সর্বশেষ জরিপ খতিয়ান (এসএ/আরএস/বিএস)',
      'হালনাগাদ ভূমি উন্নয়ন কর (খাজনা) রসিদ',
      'আবেদনকারীর এনআইডি ও পাসপোর্ট সাইজ ছবি',
    ],
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _trackController = TextEditingController();
  String _searchQuery = '';
  String? _trackingResult;

  Future<void> _speak(String text) async {
    await _tts.setLanguage('bn-BD');
    await _tts.setSpeechRate(0.45);
    await _tts.speak(text);
  }

  void _checkTracking() {
    final code = _trackController.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() {
      if (code == 'BDR-2026-1001') {
        _trackingResult = 'আবেদন নম্বর $code: অনুমোদিত ও সনদ প্রস্তুত আছে।';
      } else {
        _trackingResult =
            'আবেদন নম্বর $code: যাচাইকরণ প্রক্রিয়াধীন (সংশ্লিষ্ট দপ্তরে প্রেরিত)।';
      }
    });
  }

  @override
  void dispose() {
    _tts.stop();
    _trackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = kServices
        .where((s) =>
            s.title.contains(_searchQuery) || s.subtitle.contains(_searchQuery))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        title: const Text('সরকারি সেবা সহায়ক'),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            tooltip: 'ভয়েস নির্দেশিকা',
            onPressed: () => _speak(
              'সরকারি সেবা সহায়কে স্বাগতম। নিচের তালিকা থেকে আপনার প্রয়োজনীয় সেবা নির্বাচন করুন।',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF006A4E),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'আপনি কী করতে চান?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'প্রয়োজনীয় কাগজপত্র, সরকারি ফি ও আবেদনের ধাপ সহজে জানুন',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v.trim()),
            decoration: InputDecoration(
              hintText: 'সেবা খুঁজুন (যেমন: এনআইডি, পাসপোর্ট, নামজারি)...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...filtered.map(
            (service) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE6F2EE),
                  child: Icon(service.icon, color: const Color(0xFF006A4E)),
                ),
                title: Text(
                  service.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(service.subtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailScreen(
                      service: service,
                      onSpeak: _speak,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'আবেদনের অবস্থা যাচাই (Tracking)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _trackController,
                          decoration: const InputDecoration(
                            hintText: 'যেমন: BDR-2026-1001',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _checkTracking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF006A4E),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('খুঁজুন'),
                      ),
                    ],
                  ),
                  if (_trackingResult != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _trackingResult!,
                      style: const TextStyle(
                        color: Color(0xFF006A4E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceDetailScreen extends StatefulWidget {
  final ServiceItem service;
  final Future<void> Function(String) onSpeak;

  const ServiceDetailScreen({
    super.key,
    required this.service,
    required this.onSpeak,
  });

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final Set<int> _checked = {};

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF006A4E),
        foregroundColor: Colors.white,
        title: Text(s.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => widget.onSpeak(s.voiceGuide),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined, color: Color(0xFF006A4E)),
              title: const Text('নির্ধারিত ফি ও সময়সীমা'),
              subtitle: Text('ফি: ${s.fee}\nসময়: ${s.duration}'),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'প্রয়োজনীয় কাগজপত্রের চেকলিস্ট',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...List.generate(s.documents.length, (i) {
            return CheckboxListTile(
              value: _checked.contains(i),
              activeColor: const Color(0xFF006A4E),
              title: Text(s.documents[i]),
              onChanged: (val) {
                setState(() {
                  if (val == true) {
                    _checked.add(i);
                  } else {
                    _checked.remove(i);
                  }
                });
              },
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final uri = Uri.parse(s.portalUrl);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006A4E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.open_in_new),
            label: const Text('সরকারি পোর্টালে আবেদন করুন'),
          ),
        ],
      ),
    );
  }
}
