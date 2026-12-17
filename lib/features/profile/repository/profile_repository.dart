import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/model/user_model.dart';
import '../model/profile_model.dart';

/// Repository for reading and updating the signed-in patient's `public.profiles` row.
class ProfileRepository {
  ProfileRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get client => _client ?? SupabaseConfig.client;

  Future<ProfileModel> getProfile() async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Please sign in to view your profile.');
    }

    final row = await client
        .from(AppConstants.profilesTable)
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (row != null) {
      return ProfileModel.fromJson(Map<String, dynamic>.from(row));
    }

    // Backfill row via upsert if missing (e.g. legacy user without profile row).
    final fallback = ProfileModel.fromUserModel(UserModel.fromSupabaseUser(user));
    final inserted = await client
        .from(AppConstants.profilesTable)
        .upsert({
          'id': user.id,
          'email': user.email,
          'first_name': fallback.firstName,
          'last_name': fallback.lastName,
          'full_name': fallback.fullName,
        })
        .select()
        .single();

    return ProfileModel.fromJson(Map<String, dynamic>.from(inserted));
  }

  Future<ProfileModel> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
    DateTime? dateOfBirth,
  }) async {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Please sign in to update your profile.');
    }

    final trimmedFirst = firstName.trim();
    final trimmedLast = lastName.trim();
    final fullName = [trimmedFirst, trimmedLast]
        .where((part) => part.isNotEmpty)
        .join(' ');
    final trimmedPhone = phone?.trim();
    final dobFormatted = dateOfBirth != null
        ? '${dateOfBirth.year.toString().padLeft(4, '0')}-'
            '${dateOfBirth.month.toString().padLeft(2, '0')}-'
            '${dateOfBirth.day.toString().padLeft(2, '0')}'
        : null;

    final updated = await client
        .from(AppConstants.profilesTable)
        .update({
          'first_name': trimmedFirst.isEmpty ? null : trimmedFirst,
          'last_name': trimmedLast.isEmpty ? null : trimmedLast,
          'full_name': fullName,
          'phone': (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
          'date_of_birth': dobFormatted,
        })
        .eq('id', user.id)
        .select()
        .single();

    // Keep auth metadata in sync so WelcomeUserCard updates immediately.
    try {
      await client.auth.updateUser(
        UserAttributes(
          data: {
            'first_name': trimmedFirst,
            'last_name': trimmedLast,
            'full_name': fullName,
          },
        ),
      );
    } catch (_) {
      // Non-fatal: DB profile row is already updated.
    }

    return ProfileModel.fromJson(Map<String, dynamic>.from(updated));
  }
}
