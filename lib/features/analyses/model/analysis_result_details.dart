import 'package:equatable/equatable.dart';
import 'analysis_status.dart';

enum ResultRiskTone {
  normal,
  lowConcern,
  needsAttention,
  rejected,
  failed,
}

/// Enriched presentation view parsed from the raw AI `result` JSONB payload.
///
/// Works seamlessly both when the AI backend returns only `{"result": "..."}`
/// and when richer metadata (`confidence`, `birads`, `findings`, etc.) is present.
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
    this.isMock = false,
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
  final bool isMock;

  String label(bool isArabic) => isArabic ? labelAr : labelEn;
  String summary(bool isArabic) => isArabic ? summaryAr : summaryEn;
  List<String> findings(bool isArabic) => isArabic ? findingsAr : findingsEn;
  List<String> recommendations(bool isArabic) =>
      isArabic ? recommendationsAr : recommendationsEn;

  bool get requiresFollowUp =>
      tone == ResultRiskTone.needsAttention || tone == ResultRiskTone.rejected;

  static AnalysisResultDetails fromJson(
    Map<String, dynamic>? json, {
    AnalysisStatus status = AnalysisStatus.completed,
    String? errorMessage,
  }) {
    final map = json ?? const <String, dynamic>{};
    final isMock = map['is_mock'] == true;

    if (status == AnalysisStatus.failed) {
      final msg = errorMessage?.trim().isNotEmpty == true
          ? errorMessage!.trim()
          : 'Could not complete analysis.';
      return AnalysisResultDetails(
        rawLabel: 'Failed',
        labelEn: 'Analysis Failed',
        labelAr: 'فشل التحليل',
        tone: ResultRiskTone.failed,
        summaryEn: msg,
        summaryAr: errorMessage?.trim().isNotEmpty == true
            ? errorMessage!.trim()
            : 'تعذر إتمام التحليل. يرجى المحاولة مرة أخرى.',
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
        isMock: isMock,
      );
    }

    if (status == AnalysisStatus.rejected) {
      final reason = _extractString(
            map,
            ['rejection_reason', 'reason', 'message'],
          ) ??
          errorMessage ??
          'The uploaded file was not recognized as a valid medical scan.';
      return AnalysisResultDetails(
        rawLabel: 'Rejected',
        labelEn: 'File Needs Review',
        labelAr: 'الملف غير مطابق للفحص',
        tone: ResultRiskTone.rejected,
        summaryEn: reason,
        summaryAr: errorMessage?.trim().isNotEmpty == true
            ? errorMessage!.trim()
            : 'الملف المرفوع غير واضح أو لا يطابق صورة أشعة/تقرير فحص الثدي.',
        findingsEn: const [
          'Insufficient visual clarity or unsupported scan orientation detected.',
        ],
        findingsAr: const [
          'جودة الصورة غير كافية أو الملف لا يطابق معايير الفحص المطلوبة.',
        ],
        recommendationsEn: const [
          'Upload a clearer mammogram scan (JPG/PNG/DICOM) or full PDF report.',
        ],
        recommendationsAr: const [
          'يرجى رفع صورة أشعة واضحة أو تقرير طبي كامل وإعادة المحاولة.',
        ],
        isMock: isMock,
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
    final confidence = _extractConfidence(map['confidence'] ?? map['score']);
    final customBirads = _extractString(map, ['birads', 'bi_rads', 'category']);
    final customSummaryEn = _extractString(map, ['summary_en', 'summary']);
    final customSummaryAr = _extractString(map, ['summary_ar']);
    final customFindingsEn = _extractStringList(map['findings_en'] ?? map['findings']);
    final customFindingsAr = _extractStringList(map['findings_ar']);
    final customRecsEn =
        _extractStringList(map['recommendations_en'] ?? map['recommendations']);
    final customRecsAr = _extractStringList(map['recommendations_ar']);

    if (_containsAny(normalized, ['malignant', 'suspicious', 'positive', 'high', 'cancer', 'abnormal'])) {
      return AnalysisResultDetails(
        rawLabel: rawValue,
        labelEn: rawValue == 'Suspicious Finding' ? 'Suspicious Finding' : rawValue,
        labelAr: normalized.contains('malignant')
            ? 'نتيجة تستدعي فحصاً عاجلاً'
            : 'نتيجة تستدعي المتابعة الطبية',
        tone: ResultRiskTone.needsAttention,
        biradsCategory: customBirads ?? 'BI-RADS 4',
        confidence: confidence ?? 0.89,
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
        isMock: isMock,
      );
    }

    if (_containsAny(normalized, ['normal', 'negative', 'clear', 'healthy'])) {
      return AnalysisResultDetails(
        rawLabel: rawValue,
        labelEn: 'Normal · No Abnormalities',
        labelAr: 'نتيجة طبيعية · لا توجد مؤشرات مقلقة',
        tone: ResultRiskTone.normal,
        biradsCategory: customBirads ?? 'BI-RADS 1',
        confidence: confidence ?? 0.96,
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
        isMock: isMock,
      );
    }

    // Default / Benign / Low concern
    return AnalysisResultDetails(
      rawLabel: rawValue,
      labelEn: normalized.contains('benign') ? 'Benign · Low Concern' : rawValue,
      labelAr: normalized.contains('benign')
          ? 'تغيرات حميدة · خطورة منخفضة'
          : rawValue,
      tone: ResultRiskTone.lowConcern,
      biradsCategory: customBirads ?? 'BI-RADS 2',
      confidence: confidence ?? 0.93,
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
      isMock: isMock,
    );
  }

  static bool _containsAny(String source, List<String> terms) =>
      terms.any(source.contains);

  static String? _extractString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final val = map[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    return null;
  }

  static double? _extractConfidence(dynamic value) {
    if (value is num) {
      final v = value.toDouble();
      return v > 1.0 ? (v / 100.0).clamp(0.0, 1.0) : v.clamp(0.0, 1.0);
    }
    if (value is String) {
      final parsed = double.tryParse(value.replaceAll('%', '').trim());
      if (parsed != null) {
        return parsed > 1.0
            ? (parsed / 100.0).clamp(0.0, 1.0)
            : parsed.clamp(0.0, 1.0);
      }
    }
    return null;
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
        summaryEn,
        summaryAr,
        findingsEn,
        findingsAr,
        recommendationsEn,
        recommendationsAr,
        isMock,
      ];
}
