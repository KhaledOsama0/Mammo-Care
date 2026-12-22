/// Formats technical runtime/network/backend errors cleanly for EN and AR UI.
abstract final class AppErrorFormatter {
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
          ? 'تعذر الوصول إلى خادم الذكاء الاصطناعي من المتصفح (تأكد من تشغيل الخادم وتفعيل CORS على FastAPI).'
          : 'Could not reach AI API from Web browser (check that the server is running and CORS is enabled on FastAPI).';
    }

    if (lower.contains('timed out') || lower.contains('timeout')) {
      return isArabic
          ? 'انتهت مهلة الاتصال بخادم الذكاء الاصطناعي. يرجى المحاولة مرة أخرى.'
          : 'AI server request timed out. Please try again.';
    }

    if (lower.contains('network error reaching ai api')) {
      return isArabic
          ? 'تعذر الاتصال بخادم الذكاء الاصطناعي. تحقق من اتصال الإنترنت أو تشغيل الخادم.'
          : raw;
    }

    if (lower.contains('please sign in')) {
      return isArabic
          ? 'يرجى تسجيل الدخول لحفظ وعرض سجلاتك.'
          : 'Please sign in to save and view your records.';
    }

    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('clientexception')) {
      return isArabic
          ? 'خطأ في الشبكة. يرجى التحقق من اتصالك بالإنترنت.'
          : 'Network error. Please check your connection.';
    }

    return raw;
  }
}
