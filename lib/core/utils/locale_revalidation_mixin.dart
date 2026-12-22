import 'package:flutter/widgets.dart';

/// Re-runs active [Form] validation automatically whenever the app [Locale]
/// changes after the user has already triggered validation once.
mixin LocaleRevalidationMixin<T extends StatefulWidget> on State<T> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool _hasValidatedOnce = false;
  String? _lastLanguageCode;

  /// Validates the form and records that validation errors (if any) should
  /// refresh in the active language if the locale is toggled later.
  bool validateForm() {
    _hasValidatedOnce = true;
    return formKey.currentState?.validate() ?? false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    final prev = _lastLanguageCode;
    _lastLanguageCode = lang;

    if (prev != null && prev != lang && _hasValidatedOnce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          formKey.currentState?.validate();
        }
      });
    }
  }
}
