import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_error_formatter.dart';
import '../repository/profile_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({ProfileRepository? repository})
      : _repository = repository ?? ProfileRepository(),
        super(const ProfileState());

  final ProfileRepository _repository;

  void reset() {
    emit(const ProfileState());
  }

  Future<void> loadProfile({bool isArabic = false}) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final profile = await _repository.getProfile();
      emit(state.copyWith(status: ProfileStatus.loaded, profile: profile));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: AppErrorFormatter.format(e, isArabic: isArabic),
        ),
      );
    }
  }

  Future<bool> saveProfile({
    required String firstName,
    required String lastName,
    String? phone,
    DateTime? dateOfBirth,
    bool isArabic = false,
  }) async {
    emit(state.copyWith(status: ProfileStatus.saving, clearError: true));
    try {
      final updated = await _repository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        dateOfBirth: dateOfBirth,
      );
      emit(state.copyWith(status: ProfileStatus.saved, profile: updated));
      return true;
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: AppErrorFormatter.format(e, isArabic: isArabic),
        ),
      );
      return false;
    }
  }
}
