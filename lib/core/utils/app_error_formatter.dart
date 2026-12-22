/// Formats technical runtime/network/backend errors cleanly for EN and AR UI.
abstract final class AppErrorFormatter {
  static final RegExp _arabicChars = RegExp(r'[\u0600-\u06FF]');

  static bool containsArabic(String text) => _arabicChars.hasMatch(text);

  static String format(
    Object error, {
    bool isArabic = false,
    String? fallback,
  }) {
    final raw = error
        .toString()
        .replaceFirst(RegExp(r'^(Exception|StateError|AuthException):\s*'), '')
        .trim();

    if (raw.isEmpty) {
      return fallback ??
          (isArabic
              ? 'حدث خطأ ما. يرجى المحاولة مرة أخرى.'
              : 'Something went wrong. Please try again.');
    }

    final lower = raw.toLowerCase();

    if (lower.contains('supabase is not initialized') ||
        lower.contains('--dart-define-from-file') ||
        lower.contains('ai_api_url is not configured')) {
      return isArabic
          ? 'إعدادات الاتصال بالخادم غير مفعّلة. يرجى تمرير ملف .env.json (متضمناً AI_API_URL وبيانات Supabase).'
          : 'Backend or AI API configuration is missing. Run the app with --dart-define-from-file=.env.json.';
    }

    if (lower.contains('cors') || lower.contains('from web browser')) {
      return isArabic
          ? 'تعذر الوصول إلى خادم الذكاء الاصطناعي من المتصفح (تأكد من تشغيل الخادم وتفعيل CORS).'
          : 'Could not reach AI API from Web browser (check that the server is running and CORS is enabled on FastAPI).';
    }

    if (lower.contains('timed out') || lower.contains('timeout')) {
      return isArabic
          ? 'انتهت مهلة الاتصال بخادم الذكاء الاصطناعي. يرجى المحاولة مرة أخرى.'
          : 'AI server request timed out. Please try again.';
    }

    if (lower.contains('both cc view') ||
        (lower.contains('cc_image') && lower.contains('mlo_image'))) {
      return isArabic
          ? 'يرجى رفع صورتي CC و MLO معاً لبدء التحليل.'
          : 'Both CC view (cc_image) and MLO view (mlo_image) files are required.';
    }

    if (lower.contains('at least one file')) {
      return isArabic
          ? 'يرجى اختيار ملف واحد على الأقل للتحليل.'
          : 'Select at least one file to analyze.';
    }

    if (lower.contains('request was cancelled')) {
      return isArabic ? 'تم إلغاء طلب التحليل.' : 'AI request was cancelled.';
    }

    if (lower.contains('ai prediction failed')) {
      return isArabic
          ? 'فشل التحليل بالذكاء الاصطناعي. يرجى المحاولة مرة أخرى.'
          : 'AI prediction failed.';
    }

    if (lower.contains('insufficient diagnostic evidence')) {
      return isArabic
          ? 'الأدلة التشخيصية في الصور المرفوعة غير كافية.'
          : 'Insufficient diagnostic evidence in the uploaded scans.';
    }

    if (lower.contains('ai api returned http')) {
      final codeMatch = RegExp(r'(\d{3})').firstMatch(raw);
      final code = codeMatch?.group(1);
      return isArabic
          ? 'تعذر معالجة الطلب من خادم الذكاء الاصطناعي${code != null ? ' (رمز الخطأ $code)' : ''}.'
          : raw;
    }

    if (lower.contains('network error reaching ai api')) {
      return isArabic
          ? 'تعذر الاتصال بخادم الذكاء الاصطناعي. تحقق من اتصال الإنترنت أو تشغيل الخادم.'
          : raw;
    }

    if (lower.contains('please sign in') ||
        lower.contains('jwt expired') ||
        lower.contains('invalid jwt') ||
        lower.contains('auth session missing')) {
      return isArabic
          ? 'يرجى تسجيل الدخول لحفظ وعرض سجلاتك.'
          : 'Please sign in to save and view your records.';
    }

    if (lower.contains('row-level security') || lower.contains('permission denied')) {
      return isArabic
          ? 'ليست لديك صلاحية تنفيذ هذا الإجراء.'
          : 'You do not have permission to perform this action.';
    }

    if (lower.contains('file size exceeded') || lower.contains('payload too large')) {
      return isArabic
          ? 'حجم الملف أكبر من الحد المسموح به (50 ميجابايت).'
          : 'File exceeds the 50 MB size limit.';
    }

    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception')) {
      return isArabic
          ? 'خطأ في الشبكة. يرجى التحقق من اتصالك بالإنترنت.'
          : 'Network error. Please check your connection.';
    }

    // If UI is in Arabic and error text is pure internal English, avoid raw leaks
    // unless caller specifically expects verbatim text in English mode.
    if (isArabic && !containsArabic(raw) && RegExp(r'[A-Za-z]').hasMatch(raw)) {
      return fallback ?? 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';
    }

    return raw;
  }
}
