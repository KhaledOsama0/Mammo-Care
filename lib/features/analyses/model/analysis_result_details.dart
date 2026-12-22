import 'package:equatable/equatable.dart';
import 'analysis_status.dart';

enum ResultRiskTone {
  normal,
  lowConcern,
  needsAttention,
  rejected,
  failed,
}

/// Enriched presentation view parsed from the AI `result` JSONB payload.
///
/// Supports the live FastAPI contract (`predicted_birads`, `confidence`,
/// `reason`, `insufficient_evidence`, `model`, `disclaimer`) as well as
/// minimal `{"result": "..."}` payloads.
class AnalysisResultDetails extends Equatable {
  const AnalysisResultDetails({
    required this.rawLabel,
    required this.labelEn,
    required this.labelAr,
    required this.tone,
    required this.summaryEn,
    required this.summaryAr,
    required this.findingsEn,
    required this.findingsAr,
    required this.recommendationsEn,
    required this.recommendationsAr,
    this.biradsCategory,
    this.confidence,
    this.confidenceLabelEn,
    this.confidenceLabelAr,
    this.apiDisclaimer,
  });

  final String rawLabel;
  final String labelEn;
  final String labelAr;
  final ResultRiskTone tone;
  final String summaryEn;
  final String summaryAr;
  final List<String> findingsEn;
  final List<String> findingsAr;
  final List<String> recommendationsEn;
  final List<String> recommendationsAr;
  final String? biradsCategory;
  final double? confidence;
  final String? confidenceLabelEn;
  final String? confidenceLabelAr;
  final String? apiDisclaimer;

  String label(bool isArabic) => isArabic ? labelAr : labelEn;
  String summary(bool isArabic) => isArabic ? summaryAr : summaryEn;
  List<String> findings(bool isArabic) => isArabic ? findingsAr : findingsEn;
  List<String> recommendations(bool isArabic) =>
      isArabic ? recommendationsAr : recommendationsEn;

  String? confidenceText(bool isArabic) {
    if (isArabic && confidenceLabelAr != null) return confidenceLabelAr;
    if (!isArabic && confidenceLabelEn != null) return confidenceLabelEn;
    if (confidence != null) return '${(confidence! * 100).round()}%';
    return null;
  }

  bool get requiresFollowUp =>
      tone == ResultRiskTone.needsAttention || tone == ResultRiskTone.rejected;

  static AnalysisResultDetails fromJson(
    Map<String, dynamic>? json, {
    AnalysisStatus status = AnalysisStatus.completed,
    String? errorMessage,
  }) {
    final map = json ?? const <String, dynamic>{};
    final apiDisclaimer = _extractString(map, ['disclaimer']);
    final apiReason = _extractString(
      map,
      ['reason', 'rejection_reason', 'message'],
    );
    final rawBirads = _extractBiradsNumber(
      map['predicted_birads'] ?? map['birads'] ?? map['bi_rads'],
    );
    final formattedBirads = rawBirads != null ? 'BI-RADS $rawBirads' : null;
    final conf = _extractConfidence(map['confidence'] ?? map['score']);
    final insufficientEvidence = map['insufficient_evidence'] == true;

    if (status == AnalysisStatus.failed) {
      final rawErr = errorMessage?.trim();
      final msg =
          (rawErr != null && rawErr.isNotEmpty) ? rawErr : 'Could not complete analysis.';
      final arMsg = (rawErr != null && rawErr.isNotEmpty && _hasArabic(rawErr))
          ? rawErr
          : 'تعذر إتمام التحليل. يرجى المحاولة مرة أخرى.';
      return AnalysisResultDetails(
        rawLabel: 'Failed',
        labelEn: 'Analysis Failed',
        labelAr: 'فشل التحليل',
        tone: ResultRiskTone.failed,
        summaryEn: msg,
        summaryAr: arMsg,
        findingsEn: const [
          'The submitted files could not be processed by the screening engine.',
        ],
        findingsAr: const [
          'لم يتمكن محرك الفحص من معالجة الملفات المرفوعة.',
        ],
        recommendationsEn: const [
          'Check your connection and retry uploading your scan.',
        ],
        recommendationsAr: const [
          'تحقق من اتصال الإنترنت وأعد محاولة رفع الفحص.',
        ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    if (status == AnalysisStatus.rejected || insufficientEvidence) {
      final reason = apiReason ??
          errorMessage ??
          'The uploaded images did not contain sufficient breast tissue or diagnostic detail.';
      final reasonAr = _hasArabic(apiReason)
          ? apiReason!
          : _hasArabic(errorMessage)
              ? errorMessage!
              : 'لم تحتوي الصور المرفوعة على أنسجة ثدي أو تفاصيل تشخيصية كافية لإتمام التحليل بدقة.';
      return AnalysisResultDetails(
        rawLabel: 'Insufficient Evidence',
        labelEn: insufficientEvidence
            ? 'Insufficient Diagnostic Evidence'
            : 'Scan Needs Review',
        labelAr: insufficientEvidence
            ? 'أدلة تشخيصية غير كافية'
            : 'الصورة تحتاج مراجعة',
        tone: ResultRiskTone.rejected,
        biradsCategory: formattedBirads,
        confidence: conf.value,
        confidenceLabelEn: conf.labelEn,
        confidenceLabelAr: conf.labelAr,
        summaryEn: reason,
        summaryAr: reasonAr,
        findingsEn: [
          reason,
          'Clear CC and MLO mammogram views are required for reliable evaluation.',
        ],
        findingsAr: [
          reasonAr,
          'مطلوب صور ماموجرام واضحة بزاويتي CC و MLO للحصول على تقييم دقيق.',
        ],
        recommendationsEn: const [
          'Re-upload clear, properly exposed CC and MLO mammogram images.',
          'Consult a radiologist if image quality remains unclear.',
        ],
        recommendationsAr: const [
          'أعد رفع صور ماموجرام واضحة بزاويتي CC و MLO.',
          'راجع أخصائي الأشعة إذا استمرت مشكلة وضوح الصورة.',
        ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    final customSummaryEn =
        apiReason ?? _extractString(map, ['summary_en', 'summary']);
    final explicitSummaryAr = _extractString(map, ['summary_ar']);
    final customSummaryAr =
        explicitSummaryAr ?? (_hasArabic(apiReason) ? apiReason : null);
    final customFindingsEn =
        _extractStringList(map['findings_en'] ?? map['findings']);
    final customFindingsAr = _extractStringList(map['findings_ar']);
    final customRecsEn =
        _extractStringList(map['recommendations_en'] ?? map['recommendations']);
    final customRecsAr = _extractStringList(map['recommendations_ar']);

    // Check BI-RADS from real API first, then fallback to text result labels
    if (rawBirads != null) {
      return _fromBirads(
        birads: rawBirads,
        formattedBirads: formattedBirads!,
        confidence: conf.value,
        confidenceLabelEn: conf.labelEn,
        confidenceLabelAr: conf.labelAr,
        summaryEn: customSummaryEn,
        summaryAr: customSummaryAr,
        findingsEn: customFindingsEn,
        findingsAr: customFindingsAr,
        recommendationsEn: customRecsEn,
        recommendationsAr: customRecsAr,
        apiDisclaimer: apiDisclaimer,
      );
    }

    final rawValue = _extractString(map, [
          'result',
          'prediction',
          'classification',
          'label',
          'diagnosis',
          'outcome',
        ]) ??
        'Benign';

    final normalized = rawValue.toLowerCase();

    if (_containsAny(
      normalized,
      ['malignant', 'suspicious', 'positive', 'high', 'cancer', 'abnormal'],
    )) {
      return AnalysisResultDetails(
        rawLabel: rawValue,
        labelEn:
            rawValue == 'Suspicious Finding' ? 'Suspicious Finding' : rawValue,
        labelAr: normalized.contains('malignant')
            ? 'نتيجة تستدعي فحصاً عاجلاً'
            : 'نتيجة تستدعي المتابعة الطبية',
        tone: ResultRiskTone.needsAttention,
        biradsCategory: formattedBirads ?? 'BI-RADS 4',
        confidence: conf.value ?? 0.89,
        confidenceLabelEn: conf.labelEn,
        confidenceLabelAr: conf.labelAr,
        summaryEn: customSummaryEn ??
            'The AI screening model detected patterns that require prompt specialist evaluation and diagnostic follow-up.',
        summaryAr: customSummaryAr ??
            'رصد نموذج الذكاء الاصطناعي مؤشرات تستدعي مراجعة طبيب متخصص في أقرب وقت لإجراء الفحص التأكيدي.',
        findingsEn: customFindingsEn ??
            const [
              'Localized density or structural asymmetry flagged for clinical review.',
              'Additional targeted imaging or clinical correlation is advised.',
            ],
        findingsAr: customFindingsAr ??
            const [
              'تم رصد كثافة موضعية أو عدم تماثل نسيجي يحتاج تقييماً سريرياً.',
              'يُوصى بمراجعة الأشعة التخصصية أو عمل فحص تكميلي مع الطبيب.',
            ],
        recommendationsEn: customRecsEn ??
            const [
              'Schedule an appointment with a breast specialist or oncologist promptly.',
              'Bring your original scan files and previous medical history to the visit.',
              'Do not rely solely on automated screening for diagnosis.',
            ],
        recommendationsAr: customRecsAr ??
            const [
              'احجزي موعداً مع طبيب متخصص في جراحة أو أورام الثدي في أقرب وقت.',
              'اصطحبي ملفات الأشعة الأصلية وتقاريرك السابقة أثناء الزيارة.',
              'هذا التقييم استرشادي ولا يُعد تشخيصاً طبياً نهائياً.',
            ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    if (_containsAny(normalized, ['normal', 'negative', 'clear', 'healthy'])) {
      return AnalysisResultDetails(
        rawLabel: rawValue,
        labelEn: 'Normal · No Abnormalities',
        labelAr: 'نتيجة طبيعية · لا توجد مؤشرات مقلقة',
        tone: ResultRiskTone.normal,
        biradsCategory: formattedBirads ?? 'BI-RADS 1',
        confidence: conf.value ?? 0.96,
        confidenceLabelEn: conf.labelEn,
        confidenceLabelAr: conf.labelAr,
        summaryEn: customSummaryEn ??
            'No suspicious masses or abnormal calcifications were detected in the analyzed screening files.',
        summaryAr: customSummaryAr ??
            'لم يرصد التحليل أي كتل مشتبه بها أو تكلسات غير طبيعية في الملفات المفحوصة.',
        findingsEn: customFindingsEn ??
            const [
              'Symmetric breast tissue appearance within normal screening expectations.',
              'No suspicious lesions or architectural distortion identified.',
            ],
        findingsAr: customFindingsAr ??
            const [
              'توزيع نسيجي متماثل وضمن النطاق الطبيعي للفحص.',
              'لم يتم رصد بؤر مشتبه بها أو تغيرات بنيوية غير معتادة.',
            ],
        recommendationsEn: customRecsEn ??
            const [
              'Continue your routine annual or physician-recommended screening schedule.',
              'Share this report with your healthcare provider during your regular check-up.',
            ],
        recommendationsAr: customRecsAr ??
            const [
              'استمري في جدول الفحص الدوري السنوي حسب توجيهات طبيبك.',
              'شاركي هذا التقرير مع طبيبك في المتابعة الدورية المعتادة.',
            ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    return AnalysisResultDetails(
      rawLabel: rawValue,
      labelEn: normalized.contains('benign') ? 'Benign · Low Concern' : rawValue,
      labelAr: normalized.contains('benign')
          ? 'تغيرات حميدة · خطورة منخفضة'
          : (_hasArabic(rawValue) ? rawValue : 'نتيجة الفحص'),
      tone: ResultRiskTone.lowConcern,
      biradsCategory: formattedBirads ?? 'BI-RADS 2',
      confidence: conf.value ?? 0.93,
      confidenceLabelEn: conf.labelEn,
      confidenceLabelAr: conf.labelAr,
      summaryEn: customSummaryEn ??
          'Findings appear consistent with benign tissue characteristics and low clinical concern.',
      summaryAr: customSummaryAr ??
          'تشير النتائج إلى خصائص نسيجية حميدة ذات مستوى خطورة منخفض، ويُفضل عرضها على طبيبك للمتابعة الروتينية.',
      findingsEn: customFindingsEn ??
          const [
            'Well-circumscribed benign-appearing features without suspicious margins.',
            'No high-risk malignant markers detected in this screening.',
          ],
      findingsAr: customFindingsAr ??
          const [
            'مؤشرات ذات حدود منتظمة تميل للطبيعة الحميدة دون علامات خطورة مرتفعة.',
            'لا توجد دلائل تشير إلى تغيرات خبيثة في هذا الفحص.',
          ],
      recommendationsEn: customRecsEn ??
          const [
            'Discuss the findings with your doctor during your next scheduled check-up.',
            'Keep this record saved in Mammo Care for future scan comparisons.',
          ],
      recommendationsAr: customRecsAr ??
          const [
            'اعرضي النتيجة على طبيبك في موعد المتابعة القادم لتأكيد الخطة الروتينية.',
            'احتفظي بهذا التقرير في سجلك للمقارنة مع الفحوصات المستقبلية.',
          ],
      apiDisclaimer: apiDisclaimer,
    );
  }

  static AnalysisResultDetails _fromBirads({
    required String birads,
    required String formattedBirads,
    required double? confidence,
    required String? confidenceLabelEn,
    required String? confidenceLabelAr,
    required String? summaryEn,
    required String? summaryAr,
    required List<String>? findingsEn,
    required List<String>? findingsAr,
    required List<String>? recommendationsEn,
    required List<String>? recommendationsAr,
    required String? apiDisclaimer,
  }) {
    if (birads == '1') {
      return AnalysisResultDetails(
        rawLabel: formattedBirads,
        labelEn: 'Normal · $formattedBirads',
        labelAr: 'نتيجة طبيعية · $formattedBirads',
        tone: ResultRiskTone.normal,
        biradsCategory: formattedBirads,
        confidence: confidence,
        confidenceLabelEn: confidenceLabelEn,
        confidenceLabelAr: confidenceLabelAr,
        summaryEn: summaryEn ??
            'Negative screening result with no suspicious abnormalities detected.',
        summaryAr: summaryAr ??
            'نتيجة فحص سلبية وطبيعية دون أي مؤشرات مشتبه بها.',
        findingsEn: findingsEn ??
            [
              if (summaryEn != null) summaryEn,
              'BI-RADS Category 1 indicates normal symmetrical breast tissue.',
            ],
        findingsAr: findingsAr ??
            [
              if (summaryAr != null) summaryAr,
              'تصنيف BI-RADS 1 يشير إلى نسيج طبيعي ومتماثل.',
            ],
        recommendationsEn: recommendationsEn ??
            const [
              'Continue your routine annual screening schedule.',
              'Share this report with your physician during your regular visit.',
            ],
        recommendationsAr: recommendationsAr ??
            const [
              'استمري في الفحص الدوري السنوي حسب توجيهات طبيبك.',
              'شاركي هذا التقرير مع طبيبك في المتابعة المعتادة.',
            ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    if (birads == '2' || birads == '3') {
      final isCat3 = birads == '3';
      return AnalysisResultDetails(
        rawLabel: formattedBirads,
        labelEn: isCat3
            ? 'Probably Benign · $formattedBirads'
            : 'Benign · $formattedBirads',
        labelAr: isCat3
            ? 'حميد غالباً (يحتاج متابعة) · $formattedBirads'
            : 'تغيرات حميدة · $formattedBirads',
        tone: ResultRiskTone.lowConcern,
        biradsCategory: formattedBirads,
        confidence: confidence,
        confidenceLabelEn: confidenceLabelEn,
        confidenceLabelAr: confidenceLabelAr,
        summaryEn: summaryEn ??
            (isCat3
                ? 'Findings appear probably benign; short-interval follow-up imaging is recommended.'
                : 'Findings appear consistent with benign features and low clinical concern.'),
        summaryAr: summaryAr ??
            (isCat3
                ? 'المؤشرات تميل للطبيعة الحميدة مع التوصية بمتابعة دورية قريبة للتأكد.'
                : 'تشير النتائج إلى تغيرات حميدة ذات خطورة منخفضة.'),
        findingsEn: findingsEn ??
            [
              if (summaryEn != null) summaryEn,
              'Assessed as $formattedBirads based on CC and MLO views.',
            ],
        findingsAr: findingsAr ??
            [
              if (summaryAr != null) summaryAr,
              'تم التقييم كـ $formattedBirads بناءً على صورتي CC و MLO.',
            ],
        recommendationsEn: recommendationsEn ??
            [
              isCat3
                  ? 'Schedule a short-interval follow-up scan (typically 6 months) with your doctor.'
                  : 'Discuss these benign findings at your next routine appointment.',
              'Keep this report saved for longitudinal comparison.',
            ],
        recommendationsAr: recommendationsAr ??
            [
              isCat3
                  ? 'حددي موعد متابعة قريب مع طبيبك (غالباً خلال 6 أشهر) للاطمئنان.'
                  : 'ناقشي هذه النتائج الحميدة مع طبيبك في موعد المتابعة الروتيني.',
              'احتفظي بهذا التقرير في سجلك للمقارنة المستقبلية.',
            ],
        apiDisclaimer: apiDisclaimer,
      );
    }

    // BI-RADS 0, 4, 5, 6 -> Needs specialist attention
    return AnalysisResultDetails(
      rawLabel: formattedBirads,
      labelEn: birads == '0'
          ? 'Incomplete · Additional Imaging Needed'
          : 'Needs Clinical Evaluation · $formattedBirads',
      labelAr: birads == '0'
          ? 'تقييم غير مكتمل · يحتاج أشعة إضافية'
          : 'يحتاج تقييماً طبياً عاجلاً · $formattedBirads',
      tone: ResultRiskTone.needsAttention,
      biradsCategory: formattedBirads,
      confidence: confidence,
      confidenceLabelEn: confidenceLabelEn,
      confidenceLabelAr: confidenceLabelAr,
      summaryEn: summaryEn ??
          'The AI screening model detected findings requiring specialist evaluation and diagnostic workup.',
      summaryAr: summaryAr ??
          'رصد نموذج الذكاء الاصطناعي مؤشرات تتطلب مراجعة طبيب متخصص وإجراء فحوصات تأكيدية.',
      findingsEn: findingsEn ??
          [
            if (summaryEn != null) summaryEn,
            'Assessed as $formattedBirads requiring clinical correlation.',
          ],
      findingsAr: findingsAr ??
          [
            if (summaryAr != null) summaryAr,
            'تم التصنيف كـ $formattedBirads مما يستوجب العرض على طبيب متخصص.',
          ],
      recommendationsEn: recommendationsEn ??
          const [
            'Schedule a consultation with a breast specialist or radiologist promptly.',
            'Bring the original CC and MLO scan files to your appointment.',
          ],
      recommendationsAr: recommendationsAr ??
          const [
            'احجزي استشارة مع طبيب متخصص أو أخصائي أشعة في أقرب وقت.',
            'اصطحبي صور الأشعة الأصلية (CC و MLO) معك أثناء الكشف.',
          ],
      apiDisclaimer: apiDisclaimer,
    );
  }

  static bool _containsAny(String source, List<String> terms) =>
      terms.any(source.contains);

  static bool _hasArabic(String? text) =>
      text != null && RegExp(r'[\u0600-\u06FF]').hasMatch(text);

  static String? _extractString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final val = map[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    return null;
  }

  static String? _extractBiradsNumber(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    final match = RegExp(r'([0-6])').firstMatch(text);
    return match?.group(1);
  }

  static ({double? value, String? labelEn, String? labelAr}) _extractConfidence(
    dynamic raw,
  ) {
    if (raw is num) {
      final v = raw.toDouble();
      final norm = v > 1.0 ? (v / 100.0).clamp(0.0, 1.0) : v.clamp(0.0, 1.0);
      return (value: norm, labelEn: null, labelAr: null);
    }
    if (raw is String) {
      final trimmed = raw.trim().toLowerCase();
      if (trimmed == 'high') {
        return (value: 0.90, labelEn: 'High', labelAr: 'عالية');
      }
      if (trimmed == 'medium' || trimmed == 'moderate') {
        return (value: 0.65, labelEn: 'Medium', labelAr: 'متوسطة');
      }
      if (trimmed == 'low') {
        return (value: 0.35, labelEn: 'Low', labelAr: 'منخفضة');
      }
      final parsed = double.tryParse(trimmed.replaceAll('%', '').trim());
      if (parsed != null) {
        final norm = parsed > 1.0
            ? (parsed / 100.0).clamp(0.0, 1.0)
            : parsed.clamp(0.0, 1.0);
        return (value: norm, labelEn: null, labelAr: null);
      }
    }
    return (value: null, labelEn: null, labelAr: null);
  }

  static List<String>? _extractStringList(dynamic value) {
    if (value is List) {
      final items = value
          .where((e) => e != null && e.toString().trim().isNotEmpty)
          .map((e) => e.toString().trim())
          .toList();
      return items.isEmpty ? null : items;
    }
    return null;
  }

  @override
  List<Object?> get props => [
        rawLabel,
        labelEn,
        labelAr,
        tone,
        biradsCategory,
        confidence,
        confidenceLabelEn,
        confidenceLabelAr,
        apiDisclaimer,
        summaryEn,
        summaryAr,
        findingsEn,
        findingsAr,
        recommendationsEn,
        recommendationsAr,
      ];
}
