import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/service_model.dart';
import '../services/supabase_service.dart';
import '../services/tts_service.dart';
import '../widgets/voice_guide_button.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final TextEditingController _controller = TextEditingController();
  final GovtDataService _dataService = GovtDataService();
  final BanglaTtsService _tts = BanglaTtsService();

  TrackingProgress? _result;
  bool _loading = false;
  String? _errorMsg;

  Future<void> _searchStatus([String? presetCode]) async {
    if (presetCode != null) {
      _controller.text = presetCode;
    }
    final code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _errorMsg = 'অনুগ্রহ করে আপনার ট্র্যাকিং নম্বরটি লিখুন।');
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
      _result = null;
    });

    try {
      final data = await _dataService.trackApplication(code);
      setState(() {
        _loading = false;
        if (data == null) {
          _errorMsg =
              'এই ট্র্যাকিং নম্বরে কোনো তথ্য পাওয়া যায়নি। নম্বরটি সঠিক কি না যাচাই করুন।';
        } else {
          _result = data;
          _tts.speak(
              'আপনার ${data.serviceName} আবেদনের বর্তমান অবস্থা: ${data.currentStepName}। ${data.plainExplanation}');
        }
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _errorMsg = 'ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';
      });
    }
  }

  (String label, Color color) _statusBadge(String status) {
    switch (status) {
      case 'approved':
        return ('অনুমোদিত (Approved)', const Color(0xFF006A4E));
      case 'rejected':
        return ('বাতিল হয়েছে (Rejected)', const Color(0xFFB00020));
      case 'additional_docs_required':
        return ('অতিরিক্ত কাগজ প্রয়োজন', const Color(0xFFB25E00));
      default:
        return ('প্রক্রিয়াধীন (Pending)', const Color(0xFF0D47A1));
    }
  }

  @override
  Widget build(BuildContext context) {
    const bdGreen = Color(0xFF006A4E);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: bdGreen,
        foregroundColor: Colors.white,
        toolbarHeight: 70,
        title: const Text(
          'আবেদনের অবস্থা যাচাই',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const VoiceGuideButton(
                textToRead:
                    'আপনার আবেদনের রশিদে থাকা ট্র্যাকিং নম্বরটি নিচের ঘরে লিখুন এবং খুঁজুন বাটনে চাপ দিন।',
                label: 'কীভাবে যাচাই করবেন শুনুন',
              ),
              const SizedBox(height: 18),

              const Text(
                'ট্র্যাকিং নম্বর লিখুন:',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 8),

              TextField(
                controller: _controller,
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'যেমন: BDR-2026-1001',
                  hintStyle: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.normal),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: bdGreen, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('টেস্ট: BDR-2026-1001',
                        style: TextStyle(fontSize: 16)),
                    onPressed: () => _searchStatus('BDR-2026-1001'),
                  ),
                  ActionChip(
                    label: const Text('টেস্ট: NID-2026-5050',
                        style: TextStyle(fontSize: 16)),
                    onPressed: () => _searchStatus('NID-2026-5050'),
                  ),
                  ActionChip(
                    label: const Text('টেস্ট: NID-2026-9999',
                        style: TextStyle(fontSize: 16)),
                    onPressed: () => _searchStatus('NID-2026-9999'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              ElevatedButton.icon(
                onPressed: _loading ? null : () => _searchStatus(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: bdGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.search_rounded, size: 30),
                label: const Text(
                  'আবেদনের অবস্থা খুঁজুন',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),

              if (_loading)
                const Center(child: CircularProgressIndicator(color: bdGreen)),

              if (_errorMsg != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.red, width: 1.8),
                  ),
                  child: Text(
                    _errorMsg!,
                    style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB00020)),
                  ),
                ),

              if (_result != null)
                Builder(
                  builder: (context) {
                    final badge = _statusBadge(_result!.status);
                    final formattedDate = DateFormat('dd MMM yyyy, hh:mm a')
                        .format(_result!.lastUpdated);
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: badge.$2, width: 2.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: badge.$2,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badge.$1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _result!.serviceName,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111111),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'বর্তমান ধাপ: ${_result!.currentStep} / ${_result!.totalSteps} (${_result!.currentStepName})',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: bdGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF4F1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.lightbulb_rounded,
                                    color: bdGreen, size: 28),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _result!.plainExplanation,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      color: Color(0xFF111111),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          LinearProgressIndicator(
                            value: _result!.currentStep / _result!.totalSteps,
                            minHeight: 12,
                            backgroundColor: const Color(0xFFE0E0E0),
                            color: badge.$2,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'সর্বশেষ হালনাগাদ: $formattedDate',
                            style: const TextStyle(
                                fontSize: 17, color: Color(0xFF444444)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
