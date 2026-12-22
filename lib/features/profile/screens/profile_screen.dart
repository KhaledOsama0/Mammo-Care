import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/app_error_formatter.dart';
import '../../../../core/utils/context_ext.dart';
import '../../../../core/utils/locale_revalidation_mixin.dart';
import '../../../../core/widgets/custom_elevated_button.dart';
import '../../../../core/widgets/main_shell_scaffold.dart';
import '../../auth/view_model/auth_cubit.dart';
import '../../home/presentation/widgets/home_app_bar.dart';
import '../../home/presentation/widgets/sign_out_button.dart';
import '../model/profile_model.dart';
import '../view_model/profile_cubit.dart';
import '../view_model/profile_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with LocaleRevalidationMixin {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _selectedDob;
  String? _hydratedProfileId;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ProfileCubit>();
    if (cubit.state.status == ProfileStatus.initial) {
      cubit.loadProfile(isArabic: context.read<LocaleCubit>().isArabic);
    } else if (cubit.state.profile != null) {
      _hydrateFields(cubit.state.profile!);
    }
  }

  void _hydrateFields(ProfileModel profile) {
    if (_hydratedProfileId == profile.id &&
        _firstNameController.text.isNotEmpty) {
      return;
    }
    _hydratedProfileId = profile.id;
    _firstNameController.text = profile.firstName ?? '';
    _lastNameController.text = profile.lastName ?? '';
    _phoneController.text = profile.phone ?? '';
    _selectedDob = profile.dateOfBirth;
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(now.year - 30, 1, 1),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _save() async {
    if (!validateForm()) return;

    final cubit = context.read<ProfileCubit>();
    final authCubit = context.read<AuthCubit>();
    final l10n = context.l10n;

    final ok = await cubit.saveProfile(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phone: _phoneController.text,
      dateOfBirth: _selectedDob,
      isArabic: context.isRtl,
    );

    if (!mounted) return;
    if (ok) {
      authCubit.refreshUser();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileSaved)),
      );
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final styles = AppTextStyles.of(context);
    final l10n = context.l10n;
    final isArabic = context.isRtl;
    final hasTopNav = MainShellScope.hasTopNav(context);
    final isWide = context.screenWidth >= 600;

    return Scaffold(
      backgroundColor: isWide ? colors.surfaceVariant : colors.background,
      appBar: hasTopNav ? null : const HomeAppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: BlocConsumer<ProfileCubit, ProfileState>(
            listener: (context, state) {
              if (state.profile != null) {
                _hydrateFields(state.profile!);
              }
              if (state.status == ProfileStatus.error &&
                  state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppErrorFormatter.format(
                        state.errorMessage!,
                        isArabic: isArabic,
                      ),
                    ),
                    backgroundColor: colors.error,
                  ),
                );
              }
            },
            builder: (context, state) {
              final profile = state.profile;
              final isLoading =
                  state.status == ProfileStatus.loading && profile == null;
              final isSaving = state.status == ProfileStatus.saving;

              final displayName = profile?.displayName ??
                  context.read<AuthCubit>().currentUser?.displayName ??
                  l10n.profileTitle;
              final email = profile?.email ??
                  context.read<AuthCubit>().currentUser?.email ??
                  '';
              final shortId = (profile?.id ?? '').length >= 8
                  ? profile!.id.substring(0, 8).toUpperCase()
                  : '—';

              return RefreshIndicator(
                onRefresh: () => context
                    .read<ProfileCubit>()
                    .loadProfile(isArabic: isArabic),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 32 : 20,
                    vertical: 20,
                  ),
                  children: [
                    Text(
                      l10n.profileTitle,
                      style: styles.heading1.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: 16),

                    // Profile Header Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: colors.primary,
                            child: Text(
                              displayName.isNotEmpty
                                  ? displayName[0].toUpperCase()
                                  : 'M',
                              style: styles.heading1.copyWith(
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: styles.heading3
                                      .copyWith(color: colors.textPrimary),
                                ),
                                if (email.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    email,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: styles.bodySmall
                                        .copyWith(color: colors.textSecondary),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.badgeNormal,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        l10n.verified,
                                        style: styles.badgeText.copyWith(
                                          color: colors.badgeNormalText,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.surfaceVariant,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        '${l10n.patientId}: $shortId',
                                        style: styles.badgeText.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Personal Details Form
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.border),
                      ),
                      child: isLoading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : Form(
                              key: formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.personalDetails,
                                    style: styles.heading4
                                        .copyWith(color: colors.textPrimary),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          controller: _firstNameController,
                                          decoration: InputDecoration(
                                            labelText: l10n.firstName,
                                            hintText: l10n.firstNameHint,
                                          ),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty)
                                                  ? l10n.requiredField
                                                  : null,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _lastNameController,
                                          decoration: InputDecoration(
                                            labelText: l10n.lastName,
                                            hintText: l10n.lastNameHint,
                                          ),
                                          validator: (v) =>
                                              (v == null || v.trim().isEmpty)
                                                  ? l10n.requiredField
                                                  : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      labelText: l10n.phoneNumber,
                                      hintText: l10n.phoneHint,
                                      prefixIcon:
                                          const Icon(Icons.phone_outlined),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  InkWell(
                                    onTap: _pickDob,
                                    borderRadius: BorderRadius.circular(13),
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: l10n.dateOfBirth,
                                        prefixIcon: const Icon(
                                          Icons.cake_outlined,
                                        ),
                                        suffixIcon: const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 18,
                                        ),
                                      ),
                                      child: Text(
                                        _selectedDob == null
                                            ? l10n.selectDateOfBirth
                                            : DateFormat.yMMMd(
                                                isArabic ? 'ar' : 'en',
                                              ).format(_selectedDob!),
                                        style: _selectedDob == null
                                            ? styles.inputHint
                                            : styles.inputText,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  CustomElevatedButton(
                                    label: l10n.save,
                                    buttonClr: colors.primary,
                                    labelClr: colors.onPrimary,
                                    isLoading: isSaving,
                                    onpressed: _save,
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Preferences Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              l10n.careAndPreferences,
                              style: styles.sectionHeader,
                            ),
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.language_rounded,
                              color: colors.primary,
                            ),
                            title: Text(l10n.language),
                            trailing: TextButton(
                              onPressed: () =>
                                  context.read<LocaleCubit>().toggleLocale(),
                              child: Text(isArabic ? 'English' : 'العربية'),
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(
                              context.isDark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: colors.primary,
                            ),
                            title: Text(l10n.themeTitle),
                            trailing: Switch(
                              value: context.isDark,
                              onChanged: (_) =>
                                  context.read<ThemeCubit>().toggleTheme(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    const SignOutButton(),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        l10n.appVersion(AppConstants.appVersion),
                        style: styles.caption.copyWith(color: colors.textHint),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
