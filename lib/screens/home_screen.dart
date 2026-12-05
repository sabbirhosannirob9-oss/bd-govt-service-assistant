import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/service_model.dart';
import '../services/supabase_service.dart';
import '../widgets/voice_guide_button.dart';
import 'service_detail_screen.dart';
import 'tracking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GovtDataService _dataService = GovtDataService();
  List<GovtService> _services = [];
  String _selectedCategory = 'all';
  bool _isLoading = true;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _dataService.fetchServices();
    setState(() {
      _services = result.services;
      _isOffline = result.isOffline;
      _isLoading = false;
    });
  }

  Future<void> _oneTapDial333() async {
    final uri = Uri.parse('tel:333');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  IconData _mapIcon(String iconName) {
    switch (iconName) {
      case 'child_care':
        return Icons.child_care_rounded;
      case 'badge':
        return Icons.badge_rounded;
      case 'flight_takeoff':
        return Icons.flight_takeoff_rounded;
      case 'landscape':
        return Icons.landscape_rounded;
      case 'elderly':
        return Icons.elderly_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    const bdGreen = Color(0xFF006A4E);
    const bdRed = Color(0xFFF42A41);

    final visibleServices = _selectedCategory == 'all'
        ? _services
        : _services.where((s) => s.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: bdGreen,
        foregroundColor: Colors.white,
        toolbarHeight: 74,
        title: const Row(
          children: [
            Icon(Icons.account_balance_rounded, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'সরকারি সেবা সহায়ক',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _oneTapDial333,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: bdGreen,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.call_rounded, size: 24),
              label: const Text(
                '৩৩৩ কল',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (_isOffline)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB703), width: 2),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.wifi_off_rounded,
                            color: Color(0xFF7A4F01), size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'আপনি অফলাইনে আছেন। সংরক্ষিত তথ্য ও কাগজপত্রের তালিকা দেখা যাচ্ছে।',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF533600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const VoiceGuideButton(
                  textToRead:
                      'সরকারি সেবা সহায়ক অ্যাপে স্বাগতম। কোন অফিস বা মন্ত্রণালয়ের নাম মনে রাখার দরকার নেই। আপনি কী করতে চান তা নিচ থেকে বেছে নিন, অথবা আবেদনের অবস্থা জানতে ট্র্যাকিং বাটনে চাপ দিন।',
                  label: 'কীভাবে ব্যবহার করবেন শুনুন',
                ),
                const SizedBox(height: 18),

                const Text(
                  'আপনি কী করতে চান?',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A2E24),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'দপ্তরের নাম মনে রাখতে হবে না—নিচের যেকোনো একটি বেছে নিন:',
                  style: TextStyle(fontSize: 18, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 14),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _intentTile(
                      title: 'জন্ম সনদ, NID বা পাসপোর্ট',
                      icon: Icons.badge_rounded,
                      selected: _selectedCategory == 'identity',
                      onTap: () => setState(() {
                        _selectedCategory =
                            _selectedCategory == 'identity' ? 'all' : 'identity';
                      }),
                    ),
                    _intentTile(
                      title: 'জমি নামজারি বা রেকর্ড',
                      icon: Icons.landscape_rounded,
                      selected: _selectedCategory == 'land_business',
                      onTap: () => setState(() {
                        _selectedCategory =
                            _selectedCategory == 'land_business'
                                ? 'all'
                                : 'land_business';
                      }),
                    ),
                    _intentTile(
                      title: 'বয়স্ক বা বিধবা ভাতা',
                      icon: Icons.elderly_rounded,
                      selected: _selectedCategory == 'allowance',
                      onTap: () => setState(() {
                        _selectedCategory = _selectedCategory == 'allowance'
                            ? 'all'
                            : 'allowance';
                      }),
                    ),
                    _intentTile(
                      title: 'আবেদনের অবস্থা জানুন',
                      icon: Icons.track_changes_rounded,
                      selected: false,
                      accentRed: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const TrackingScreen()),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                Text(
                  _selectedCategory == 'all'
                      ? 'সব সরকারি সেবা (${visibleServices.length}টি)'
                      : 'বাছাইকৃত সেবা (${visibleServices.length}টি)',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A2E24),
                  ),
                ),
                const SizedBox(height: 10),

                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(color: bdGreen),
                    ),
                  )
                else
                  ...visibleServices.map(
                    (service) => Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      color: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                            color: Color(0xFFB7D5CC), width: 1.6),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ServiceDetailScreen(service: service),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2ED),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  _mapIcon(service.iconName),
                                  size: 36,
                                  color: bdGreen,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      service.intentLabel,
                                      style: const TextStyle(
                                        fontSize: 21,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF111111),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      service.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: bdGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: bdGreen,
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _intentTile({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    bool accentRed = false,
  }) {
    const bdGreen = Color(0xFF006A4E);
    const bdRed = Color(0xFFF42A41);
    final borderColor = accentRed
        ? bdRed
        : (selected ? bdGreen : const Color(0xFFB7D5CC));
    final bgColor = selected
        ? const Color(0xFFD9EFE8)
        : (accentRed ? const Color(0xFFFFF4F5) : Colors.white);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: selected ? 2.5 : 1.8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 34, color: accentRed ? bdRed : bdGreen),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111111),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
