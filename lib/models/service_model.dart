class RejectionFix {
  final String reason;
  final String fix;

  RejectionFix({required this.reason, required this.fix});

  factory RejectionFix.fromJson(Map<String, dynamic> json) {
    return RejectionFix(
      reason: json['reason'] ?? '',
      fix: json['fix'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'reason': reason, 'fix': fix};
}

class GovtService {
  final String id;
  final String category;
  final String intentLabel;
  final String name;
  final String description;
  final List<String> requiredDocuments;
  final String governmentFee;
  final String feeWarning;
  final String processingTime;
  final String officeAddress;
  final String assistanceCenter;
  final List<String> commonMistakes;
  final List<RejectionFix> rejectionFixes;
  final String iconName;
  final List<ServiceStep> steps;

  GovtService({
    required this.id,
    required this.category,
    required this.intentLabel,
    required this.name,
    required this.description,
    required this.requiredDocuments,
    required this.governmentFee,
    required this.feeWarning,
    required this.processingTime,
    required this.officeAddress,
    required this.assistanceCenter,
    required this.commonMistakes,
    required this.rejectionFixes,
    required this.iconName,
    this.steps = const [],
  });

  factory GovtService.fromJson(Map<String, dynamic> json) {
    var stepsList = <ServiceStep>[];
    if (json['service_steps'] != null) {
      stepsList = (json['service_steps'] as List)
          .map((e) => ServiceStep.fromJson(e))
          .toList()
        ..sort((a, b) => a.stepOrder.compareTo(b.stepOrder));
    }

    var fixesList = <RejectionFix>[];
    if (json['rejection_fixes'] != null) {
      fixesList = (json['rejection_fixes'] as List)
          .map((e) => RejectionFix.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return GovtService(
      id: json['id'] ?? '',
      category: json['category'] ?? 'identity',
      intentLabel: json['intent_label'] ?? json['name'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      requiredDocuments: List<String>.from(json['required_documents'] ?? []),
      governmentFee: json['government_fee'] ?? '',
      feeWarning: json['fee_warning'] ??
          'সরকারি নির্ধারিত ফির বাইরে কোনো অতিরিক্ত টাকা বা স্পিড মানি দেবেন না।',
      processingTime: json['processing_time'] ?? '',
      officeAddress: json['office_address'] ?? '',
      assistanceCenter: json['assistance_center'] ??
          'নিজে করতে না পারলে নিকটস্থ ইউনিয়ন ডিজিটাল সেন্টারে যান অথবা ৩৩৩ নম্বরে কল করুন।',
      commonMistakes: List<String>.from(json['common_mistakes'] ?? []),
      rejectionFixes: fixesList,
      iconName: json['icon_name'] ?? 'description',
      steps: stepsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'intent_label': intentLabel,
      'name': name,
      'description': description,
      'required_documents': requiredDocuments,
      'government_fee': governmentFee,
      'fee_warning': feeWarning,
      'processing_time': processingTime,
      'office_address': officeAddress,
      'assistance_center': assistanceCenter,
      'common_mistakes': commonMistakes,
      'rejection_fixes': rejectionFixes.map((e) => e.toJson()).toList(),
      'icon_name': iconName,
      'service_steps': steps.map((e) => e.toJson()).toList(),
    };
  }
}

class ServiceStep {
  final String id;
  final String serviceId;
  final int stepOrder;
  final String stepTitle;
  final String stepDescription;

  ServiceStep({
    required this.id,
    required this.serviceId,
    required this.stepOrder,
    required this.stepTitle,
    required this.stepDescription,
  });

  factory ServiceStep.fromJson(Map<String, dynamic> json) {
    return ServiceStep(
      id: json['id'] ?? '',
      serviceId: json['service_id'] ?? '',
      stepOrder: json['step_order'] ?? 1,
      stepTitle: json['step_title'] ?? '',
      stepDescription: json['step_description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service_id': serviceId,
      'step_order': stepOrder,
      'step_title': stepTitle,
      'step_description': stepDescription,
    };
  }
}

class TrackingProgress {
  final String trackingNumber;
  final String serviceName;
  final int currentStep;
  final int totalSteps;
  final String currentStepName;
  final String plainExplanation;
  final String status;
  final DateTime lastUpdated;

  TrackingProgress({
    required this.trackingNumber,
    required this.serviceName,
    required this.currentStep,
    required this.totalSteps,
    required this.currentStepName,
    required this.plainExplanation,
    required this.status,
    required this.lastUpdated,
  });

  factory TrackingProgress.fromJson(Map<String, dynamic> json) {
    return TrackingProgress(
      trackingNumber: json['tracking_number'] ?? '',
      serviceName: json['service_name'] ?? 'সরকারি সেবা',
      currentStep: json['current_step'] ?? 1,
      totalSteps: json['total_steps'] ?? 4,
      currentStepName: json['current_step_name'] ?? '',
      plainExplanation: json['plain_explanation'] ??
          'আপনার আবেদনটি প্রক্রিয়াধীন আছে। নির্ধারিত সময়ে পরবর্তী নির্দেশনা জানানো হবে।',
      status: json['status'] ?? 'pending',
      lastUpdated: DateTime.tryParse(json['last_updated'] ?? '') ?? DateTime.now(),
    );
  }
}
