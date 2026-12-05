import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/service_model.dart';
import '../services/cloudinary_service.dart';
import '../services/offline_card_service.dart';
import '../services/supabase_service.dart';
import '../widgets/voice_guide_button.dart';

class ServiceDetailScreen extends StatefulWidget {
  final GovtService service;

  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final GovtDataService _dataService = GovtDataService();
  final CloudinaryUploadService _cloudinary = CloudinaryUploadService();
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _offlineCardKey = GlobalKey();

  Set<int> _checkedDocs = {};
  final List<({String name, Uint8List bytes, String url})> _uploadedDocs = [];
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    final saved = await _dataService.loadCheckedDocs(widget.service.id);
    setState(() => _checkedDocs = saved);
  }

  Future<void> _toggleDoc(int index) async {
    setState(() {
      if (_checkedDocs.contains(index)) {
        _checkedDocs.remove(index);
      } else {
        _checkedDocs.add(index);
      }
    });
    await _dataService.saveCheckedDocs(widget.service.id, _checkedDocs);
  }

  void _showPreSubmissionVerification() {
    final total = widget.service.requiredDocuments.length;
    final readyCount = _checkedDocs.length;
    final allReady = readyCount == total;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Icon(
              allReady ? Icons.verified_rounded : Icons.info_outline_rounded,
              color: allReady ? const Color(0xFF006A4E) : Colors.orange[800],
              size: 32,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                allReady
                    ? 'অফিসে যাওয়ার চূড়ান্ত যাচাই'
                    : 'কিছু কাগজ এখনো বাকি আছে',
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                allReady
                    ? 'আপনি নিশ্চিত করেছেন যে নিচের সবগুলো কাগজ প্রস্তুত আছে। অফিসে যাওয়ার সময় মূল কপি ও ফটোকপি সাথে নেবেন:'
                    : 'আপনি $total টির মধ্যে $readyCount টি কাগজ টিক দিয়েছেন। বাকি কাগজগুলো জোগাড় করে অফিসে যান:',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 12),
              ...List.generate(total, (i) {
                final checked = _checkedDocs.contains(i);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        checked
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        color: checked ? const Color(0xFF006A4E) : Colors.red,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.service.requiredDocuments[i],
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF006A4E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('ঠিক আছে, বুঝেছি',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadDocument() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;

      setState(() => _uploading = true);
      final bytes = await file.readAsBytes();
      final url = await _cloudinary.uploadDocumentBytes(
        bytes: bytes,
        fileName: file.name,
      );

      setState(() {
        _uploadedDocs.add((name: file.name, bytes: bytes, url: url));
        _uploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'কাগজের ছবি Cloudinary-তে আপলোড হয়েছে!',
              style: TextStyle(fontSize: 18),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _uploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('আপলোড সমস্যা: $e',
                style: const TextStyle(fontSize: 18)),
          ),
        );
      }
    }
  }

  String _buildFullVoiceScript() {
    final s = widget.service;
    final docs = s.requiredDocuments.join('। ');
    final steps = s.steps
        .map((st) => 'ধাপ ${st.stepOrder}: ${st.stepTitle}। ${st.stepDescription}')
        .join('। ');
    return '${s.name}। সরকারি ফি: ${s.governmentFee}। সতর্কতা: ${s.feeWarning}। প্রয়োজনীয় কাগজপত্রগুলো হলো: $docs। আবেদনের ধাপসমূহ: $steps। সাহায্যের জন্য: ${s.assistanceCenter}';
  }

  Future<void> _oneTapDial(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bdGreen = Color(0xFF006A4E);
    const bdRed = Color(0xFFF42A41);
    final s = widget.service;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        backgroundColor: bdGreen,
        foregroundColor: Colors.white,
        toolbarHeight: 70,
        title: Text(
          s.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              VoiceGuideButton(
                textToRead: _buildFullVoiceScript(),
                label: 'সম্পূর্ণ নিয়মাবলি ভয়েসে শুনুন',
              ),
              const SizedBox(height: 18),

              RepaintBoundary(
                key: _offlineCardKey,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: bdGreen, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.payments_rounded,
                              color: bdGreen, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'সরকারি ফি ও অফিস (${s.name})',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: bdGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Text(
                        'সরকারি ফি: ${s.governmentFee}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111111),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: bdRed, width: 1.8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.gpp_maybe_rounded,
                                color: bdRed, size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.feeWarning,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB00020),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'সম্ভাব্য সময়: ${s.processingTime}',
                        style: const TextStyle(fontSize: 19),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'কোথায় যাবেন: ${s.officeAddress}',
                        style: const TextStyle(fontSize: 19),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              OutlinedButton.icon(
                onPressed: () => OfflineServiceCardExporter.exportCardAsImage(
                  boundaryKey: _offlineCardKey,
                  service: s,
                  context: context,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: bdGreen,
                  side: const BorderSide(color: bdGreen, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.download_for_offline_rounded, size: 28),
                label: const Text(
                  'অফলাইন সেবা কার্ড সংরক্ষণ / শেয়ার করুন',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 18),

              _infoCard(
                title:
                    'কী কী কাগজ লাগবে (টিক দিয়ে রাখুন: ${_checkedDocs.length}/${s.requiredDocuments.length})',
                icon: Icons.checklist_rtl_rounded,
                child: Column(
                  children: [
                    ...List.generate(s.requiredDocuments.length, (index) {
                      final checked = _checkedDocs.contains(index);
                      return InkWell(
                        onTap: () => _toggleDoc(index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                checked
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                color: checked ? bdGreen : Colors.grey[700],
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  s.requiredDocuments[index],
                                  style: TextStyle(
                                    fontSize: 19,
                                    decoration: checked
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: checked
                                        ? Colors.grey[700]
                                        : const Color(0xFF111111),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showPreSubmissionVerification,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bdGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.fact_check_rounded, size: 26),
                        label: const Text(
                          'অফিসে যাওয়ার আগে কাগজপত্র যাচাই করুন',
                          style: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _infoCard(
                title: 'কাগজপত্রের ছবি তুলে সংরক্ষণ করুন (Cloudinary)',
                icon: Icons.cloud_upload_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'অফিসে যাওয়ার আগে এনআইডি বা সনদের স্পষ্ট ছবি তুলে এখানে জমা রাখতে পারেন:',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _uploading ? null : _pickAndUploadDocument,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D47A1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 18),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: _uploading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Icon(Icons.add_a_photo_rounded, size: 26),
                      label: Text(
                        _uploading ? 'আপলোড হচ্ছে...' : 'কাগজের ছবি যোগ করুন',
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (_uploadedDocs.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _uploadedDocs
                            .map(
                              (doc) => Container(
                                width: 130,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  border: Border.all(color: bdGreen),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  children: [
                                    Image.memory(
                                      doc.bytes,
                                      height: 85,
                                      width: 115,
                                      fit: BoxFit.cover,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      doc.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 15),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              _infoCard(
                title: 'আবেদনের ধাপসমূহ',
                icon: Icons.format_list_numbered_rounded,
                child: Column(
                  children: s.steps
                      .map(
                        (step) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF4F1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ধাপ ${step.stepOrder}: ${step.stepTitle}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: bdGreen,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                step.stepDescription,
                                style: const TextStyle(
                                    fontSize: 18, color: Color(0xFF111111)),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),

              if (s.rejectionFixes.isNotEmpty) ...[
                _infoCard(
                  title: 'আবেদন আটকে গেলে বা ভুল হলে কী করবেন?',
                  icon: Icons.build_circle_rounded,
                  child: Column(
                    children: s.rejectionFixes
                        .map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: const Color(0xFFFFB300)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'সমস্যা: ${item.reason}',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF7A4F01),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'সমাধান: ${item.fix}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF111111),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              _infoCard(
                title: 'নিজে করতে না পারলে কোথায় সহায়তা নেবেন?',
                icon: Icons.support_agent_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.assistanceCenter,
                      style: const TextStyle(
                          fontSize: 19, color: Color(0xFF111111)),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _oneTapDial('333'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bdGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.call_rounded, size: 28),
                        label: const Text(
                          'এক চাপে কল করুন: ৩৩৩ (জাতীয় তথ্য সেবা)',
                          style: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFB7D5CC), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF006A4E), size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF006A4E),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, thickness: 1.2),
          child,
        ],
      ),
    );
  }
}
