import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/service_model.dart';

class GovtDataService {
  static const String _cacheKey = 'cached_govt_services_v3';
  static const String _checklistPrefix = 'doc_checklist_v3_';
  final SupabaseClient _client = Supabase.instance.client;

  Future<({List<GovtService> services, bool isOffline})> fetchServices() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final response = await _client
          .from('services')
          .select('*, service_steps(*)')
          .order('created_at', ascending: true);

      final List<dynamic> data = response as List<dynamic>;
      final services = data.map((item) => GovtService.fromJson(item)).toList();

      if (services.isNotEmpty) {
        await prefs.setString(_cacheKey, jsonEncode(data));
        return (services: services, isOffline: false);
      }
      return (services: _builtInFullServices(), isOffline: false);
    } catch (_) {
      final cachedJson = prefs.getString(_cacheKey);
      if (cachedJson != null) {
        final List<dynamic> decoded = jsonDecode(cachedJson);
        final cachedServices =
            decoded.map((item) => GovtService.fromJson(item)).toList();
        return (services: cachedServices, isOffline: true);
      }
      return (services: _builtInFullServices(), isOffline: true);
    }
  }

  Future<Set<int>> loadCheckedDocs(String serviceId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_checklistPrefix$serviceId') ?? [];
    return list.map((e) => int.tryParse(e) ?? -1).where((e) => e >= 0).toSet();
  }

  Future<void> saveCheckedDocs(String serviceId, Set<int> checkedIndices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      '$_checklistPrefix$serviceId',
      checkedIndices.map((e) => e.toString()).toList(),
    );
  }

  Future<TrackingProgress?> trackApplication(String trackingNumber) async {
    final trimmed = trackingNumber.trim().toUpperCase();
    try {
      final response = await _client.rpc(
        'get_progress_by_tracking',
        params: {'p_tracking_number': trimmed},
      );
      final List<dynamic> list = response as List<dynamic>;
      if (list.isNotEmpty) {
        return TrackingProgress.fromJson(list.first);
      }
    } catch (_) {
      final demoMap = _demoTrackingRecords();
      if (demoMap.containsKey(trimmed)) {
        return demoMap[trimmed];
      }
    }
    return null;
  }

  Map<String, TrackingProgress> _demoTrackingRecords() {
    return {
      'BDR-2026-1001': TrackingProgress(
        trackingNumber: 'BDR-2026-1001',
        serviceName: 'নতুন জন্ম নিবন্ধন সনদ',
        currentStep: 3,
        totalSteps: 4,
        currentStepName: 'অফিসে কাগজপত্র যাচাই চলছে',
        plainExplanation:
            'কর্মকর্তা আপনার জমা দেওয়া কাগজপত্র মিলিয়ে দেখছেন। সাধারণত ৩ থেকে ৫ দিন সময় লাগে, দুশ্চিন্তার কিছু নেই।',
        status: 'pending',
        lastUpdated: DateTime.now(),
      ),
      'NID-2026-5050': TrackingProgress(
        trackingNumber: 'NID-2026-5050',
        serviceName: 'জাতীয় পরিচয়পত্র (NID) তথ্য সংশোধন',
        currentStep: 4,
        totalSteps: 4,
        currentStepName: 'সংশোধন অনুমোদিত হয়েছে',
        plainExplanation:
            'আপনার এনআইডি সংশোধন সফলভাবে অনুমোদন হয়েছে। এখন আপনি অনলাইন থেকে নতুন কার্ড ডাউনলোড করতে পারবেন।',
        status: 'approved',
        lastUpdated: DateTime.now(),
      ),
      'NID-2026-9999': TrackingProgress(
        trackingNumber: 'NID-2026-9999',
        serviceName: 'জাতীয় পরিচয়পত্র (NID) তথ্য সংশোধন',
        currentStep: 2,
        totalSteps: 4,
        currentStepName: 'অতিরিক্ত কাগজপত্র প্রয়োজন',
        plainExplanation:
            'আপনার আবেদন বাতিল হয়নি। শুধু এসএসসি সনদ বা জন্ম নিবন্ধনের আরও পরিষ্কার ছবি পুনরায় জমা দিতে হবে।',
        status: 'additional_docs_required',
        lastUpdated: DateTime.now(),
      ),
    };
  }

  List<GovtService> _builtInFullServices() {
    return [
      GovtService(
        id: '11111111-1111-1111-1111-111111111111',
        category: 'identity',
        intentLabel: 'নতুন জন্ম নিবন্ধন করতে চাই',
        name: 'নতুন জন্ম নিবন্ধন সনদ',
        description:
            'শিশু বা যেকোনো বয়সের নাগরিকের নতুন জন্ম নিবন্ধন সনদের আবেদন ও সনদ সংগ্রহের সহজ নিয়ম।',
        requiredDocuments: [
          'ইপিআই (টিকা) কার্ড বা হাসপাতালের জন্ম সনদ',
          'পিতা ও মাতার অনলাইন জন্ম নিবন্ধন সনদের কপি',
          'পিতা ও মাতার জাতীয় পরিচয়পত্রের (NID) ফটোকপি',
          'হোল্ডিং ট্যাক্স পরিশোধের রশিদ',
          'সচল মোবাইল নম্বর',
        ],
        governmentFee: '০-৪৫ দিন: ফ্রি | ৪৫ দিন-৫ বছর: ২৫ টাকা | ৫ বছরের বেশি: ৫০ টাকা',
        feeWarning:
            'সরকারি ফি সর্বোচ্চ ৫০ টাকা। জরুরি করে দেওয়ার নামে কেউ ৫০০ বা ১,২০০ টাকা চাইলে দেবেন না—এটি অনানুষ্ঠানিক টাকা।',
        processingTime: '৭ থেকে ১৫ কার্যদিবস',
        officeAddress: 'নিকটস্থ ইউনিয়ন পরিষদ, পৌরসভা বা সিটি কর্পোরেশন অফিস (bdris.gov.bd)',
        assistanceCenter:
            'নিজে অনলাইনে ফরম পূরণ করতে না পারলে নিকটস্থ ইউনিয়ন ডিজিটাল সেন্টার (UDC) বা পৌর ডিজিটাল সেন্টারে যান। সহায়তার জন্য ৩৩৩ নম্বরে কল করুন।',
        commonMistakes: [
          'পিতা-মাতার অনলাইন জন্ম নিবন্ধন না করেই সন্তানের আবেদন করা',
          'ইংরেজি ও বাংলা বানানে পিতা-মাতার নামের অমিল রাখা',
        ],
        rejectionFixes: [
          RejectionFix(
            reason: 'পিতা-মাতার জন্ম নিবন্ধন অনলাইনে পাওয়া যাচ্ছে না',
            fix: 'আগে পিতা-মাতার ১৭ ডিজিটের অনলাইন জন্ম নিবন্ধন যাচাই বা নতুন করে নিবন্ধন করে নিন।',
          ),
        ],
        iconName: 'child_care',
        steps: [
          ServiceStep(
            id: '1',
            serviceId: '1',
            stepOrder: 1,
            stepTitle: 'কাগজপত্র সংগ্রহ করুন',
            stepDescription: 'টিকা কার্ড ও পিতা-মাতার এনআইডি ও অনলাইন জন্ম সনদ একত্র করুন।',
          ),
          ServiceStep(
            id: '2',
            serviceId: '1',
            stepOrder: 2,
            stepTitle: 'অনলাইনে আবেদন ফরম পূরণ',
            stepDescription: 'bdris.gov.bd ওয়েবসাইটে সঠিক বাংলা ও ইংরেজি বানানে ফরম পূরণ করে প্রিন্ট নিন।',
          ),
        ],
      ),
      GovtService(
        id: '22222222-2222-2222-2222-222222222222',
        category: 'identity',
        intentLabel: 'ভোটার আইডি (NID) কার্ডের ভুল ঠিক করতে চাই',
        name: 'জাতীয় পরিচয়পত্র (NID) তথ্য সংশোধন',
        description:
            'ভোটার আইডি কার্ডের নিজের নাম, পিতা-মাতার নাম, জন্ম তারিখ বা ঠিকানা ভুল থাকলে তা সংশোধনের সহজ প্রক্রিয়া।',
        requiredDocuments: [
          'এসএসসি বা সমমানের পরীক্ষার সনদপত্র (শিক্ষাগত যোগ্যতা থাকলে)',
          'অনলাইন জন্ম নিবন্ধন সনদের কপি',
          'পিতা-মাতার এনআইডি কার্ডের ফটোকপি',
          'সংশোধন ফি জমার রশিদ (বিকাশ/রকেট/সোনালী ব্যাংক)',
        ],
        governmentFee: 'সাধারণ তথ্য সংশোধন: ২৩০ টাকা (ভ্যাটসহ) | জরুরি: ৩৪৫ টাকা',
        feeWarning:
            'সরকারি ফি মাত্র ২৩০ টাকা। কোনো মধ্যস্বত্বভোগীকে হাজার হাজার টাকা দেবেন না; অনলাইনে বা নির্বাচন অফিসে নিজেই আবেদন করা যায়।',
        processingTime: '১৫ থেকে ৩০ কার্যদিবস',
        officeAddress: 'উপজেলা বা থানা নির্বাচন অফিস এবং অনলাইনে services.nidw.gov.bd',
        assistanceCenter:
            'নিজে করতে না পারলে নিকটস্থ ডিজিটাল সেন্টার বা সরাসরি উপজেলা নির্বাচন অফিসের হেল্পডেস্কে যান। অথবা ১০৫ / ৩৩৩ নম্বরে কল করুন।',
        commonMistakes: [
          'ফি জমা দেওয়ার পর আবেদন সাবমিট না করে বের হয়ে আসা',
          'মূল সনদের স্ক্যান কপি ঝাপসা বা অস্পষ্টভাবে আপলোড করা',
        ],
        rejectionFixes: [
          RejectionFix(
            reason: 'আপলোড করা কাগজ অস্পষ্ট বা অসম্পূর্ণ',
            fix: 'আবেদন বাতিল হয়নি—মূল সনদের পরিষ্কার ছবি তুলে আবার আপলোড করুন।',
          ),
        ],
        iconName: 'badge',
        steps: [
          ServiceStep(
            id: '4',
            serviceId: '2',
            stepOrder: 1,
            stepTitle: 'অনলাইনে অ্যাকাউন্ট খুলুন',
            stepDescription: 'services.nidw.gov.bd পোর্টালে এনআইডি নম্বর ও জন্ম তারিখ দিয়ে রেজিস্ট্রেশন করুন।',
          ),
          ServiceStep(
            id: '5',
            serviceId: '2',
            stepOrder: 2,
            stepTitle: '২৩০ টাকা ফি পরিশোধ ও সাবমিট',
            stepDescription: 'ফি জমা দিয়ে মূল সনদের স্পষ্ট ছবি আপলোড করে আবেদন সাবমিট করুন।',
          ),
        ],
      ),
    ];
  }
}
