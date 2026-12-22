import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_error_formatter.dart';
import '../model/user_model.dart';

class AuthRepository {
  final SupabaseClient? _client;

  AuthRepository({SupabaseClient? client}) : _client = client;

  SupabaseClient get client {
    if (_client != null) return _client;
    return SupabaseConfig.client;
  }

  User? get currentSupabaseUser {
    try {
      return client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  Session? get currentSession {
    try {
      return client.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  bool get isAuthenticated {
    try {
      return currentSession != null;
    } catch (_) {
      return false;
    }
  }

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  UserModel? get currentUser {
    final user = currentSupabaseUser;
    if (user == null) return null;
    return UserModel.fromSupabaseUser(user);
  }

  /// Sign In with Email and Password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException('User could not be found.');
      }

      await _persistAuthPreferences(user.email ?? email.trim());
      return UserModel.fromSupabaseUser(user);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign Up with Email, Password, and User Metadata (First & Last Name)
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      final fullName = '$firstName $lastName'.trim();

      final response = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'full_name': fullName,
        },
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException('Could not complete registration.');
      }

      // Try creating or syncing the profile in public.profiles table if it exists
      try {
        await client.from(AppConstants.profilesTable).upsert({
          'id': user.id,
          'email': user.email,
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'full_name': fullName,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {
        // Silently ignore if profiles table schema differs or has triggers
      }

      await _persistAuthPreferences(user.email ?? email.trim());
      return UserModel.fromSupabaseUser(user);
    } catch (e) {
      rethrow;
    }
  }

  /// Send Password Reset Email / Code
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await client.auth.resetPasswordForEmail(
        email.trim(),
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Update Password (when logged in or authenticated via reset token)
  Future<UserModel> updatePassword({required String newPassword}) async {
    try {
      final response = await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      final user = response.user;
      if (user == null) {
        throw const AuthException('Failed to update password.');
      }

      return UserModel.fromSupabaseUser(user);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Reads the last authenticated email cached in SharedPreferences.
  Future<String?> getSavedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.lastEmailKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistAuthPreferences(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.onboardingKey, true);
      final normalized = email.trim();
      if (normalized.isNotEmpty) {
        await prefs.setString(AppConstants.lastEmailKey, normalized);
      }
    } catch (_) {
      // Non-fatal: auth succeeds even if local preferences storage is unavailable.
    }
  }

  /// Helper to convert Supabase auth exceptions to user-friendly messages
  static String formatErrorMessage(dynamic error, {bool isArabic = false}) {
    if (error is AuthException) {
      final message = error.message.toLowerCase();
      if (message.contains('invalid login credentials') ||
          message.contains('invalid_grant')) {
        return isArabic
            ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.'
            : 'Invalid email or password.';
      }
      if (message.contains('user already registered') ||
          message.contains('already exists')) {
        return isArabic
            ? 'يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل.'
            : 'An account with this email already exists.';
      }
      if (message.contains('60 second') || message.contains('once every')) {
        return isArabic
            ? 'لأسباب أمنية، يرجى الانتظار دقيقة واحدة (60 ثانية) قبل المحاولة مجدداً.'
            : 'For security purposes, please wait 60 seconds before trying again.';
      }
      if (message.contains('rate limit') ||
          message.contains('over_email_send_rate_limit')) {
        return isArabic
            ? 'تم تجاوز الحد الأقصى لإرسال الإيميلات (3-4 إيميلات في الساعة لخدمة Supabase المجانية). يرجى الانتظار أو تفعيل Custom SMTP في Supabase.'
            : 'Email rate limit exceeded (Supabase free limit is 3-4 emails/hour). Please wait or enable Custom SMTP in Supabase.';
      }
      if (message.contains('email not confirmed')) {
        return isArabic
            ? 'يرجى تأكيد بريدك الإلكتروني أولاً من خلال الرابط المرسل إليك.'
            : 'Please confirm your email address before signing in.';
      }
      if (message.contains('new password should be different')) {
        return isArabic
            ? 'يجب أن تكون كلمة المرور الجديدة مختلفة عن كلمة المرور الحالية.'
            : 'New password must be different from your current password.';
      }
      if (message.contains('password should be at least') ||
          message.contains('weak_password')) {
        return isArabic
            ? 'يجب ألا تقل كلمة المرور عن 6 أحرف.'
            : 'Password must be at least 6 characters.';
      }
      if (message.contains('unable to validate email') ||
          message.contains('invalid email')) {
        return isArabic
            ? 'يرجى إدخال بريد إلكتروني صحيح.'
            : 'Please enter a valid email address.';
      }
      if (message.contains('user could not be found') ||
          message.contains('user not found')) {
        return isArabic
            ? 'تعذر العثور على هذا الحساب.'
            : 'User could not be found.';
      }
      if (message.contains('could not complete registration')) {
        return isArabic
            ? 'تعذر إتمام إنشاء الحساب. يرجى المحاولة مرة أخرى.'
            : 'Could not complete registration.';
      }
      if (message.contains('failed to update password')) {
        return isArabic
            ? 'تعذر تحديث كلمة المرور. يرجى المحاولة مرة أخرى.'
            : 'Failed to update password.';
      }
      if (message.contains('auth session missing') ||
          message.contains('session_not_found') ||
          message.contains('token has expired') ||
          message.contains('jwt')) {
        return isArabic
            ? 'انتهت جلسة تسجيل الدخول. يرجى تسجيل الدخول مرة أخرى.'
            : 'Your session has expired. Please sign in again.';
      }
      if (message.contains('network') || message.contains('socket')) {
        return isArabic
            ? 'تعذر الاتصال بالخادم، يرجى التأكد من اتصال الإنترنت.'
            : 'Network error. Please check your internet connection.';
      }
      if (isArabic &&
          !AppErrorFormatter.containsArabic(error.message) &&
          RegExp(r'[A-Za-z]').hasMatch(error.message)) {
        return 'حدث خطأ أثناء المصادقة. يرجى التحقق من بياناتك والمحاولة مرة أخرى.';
      }
      return error.message;
    }

    if (error is StateError) {
      return AppErrorFormatter.format(error, isArabic: isArabic);
    }

    return isArabic
        ? 'حدث خطأ غير متوقع، يرجى المحاولة لاحقاً.'
        : 'An unexpected error occurred. Please try again.';
  }
}
