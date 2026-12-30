import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../navigation/app_routes.dart';
import '../theme/theme.dart';
import '../utils/auth_validators.dart';
import '../widgets/widgets.dart';

/// Responsive, frontend-only account registration screen for Salary Scope.
///
/// Collects full name, email, password and confirm password using shared
/// [AppTextField] inputs (including built-in password visibility toggles on both
/// password fields) and shared [AuthValidators] rules.
///
/// **No real authentication**: submitting validates inputs, shows a brief
/// simulated loading state and then invokes [onRegistered] / [nextScreenBuilder]
/// (or a confirmation snackbar). Nothing is sent over the network or persisted
/// as a real account.
///
/// Navigation:
/// - Back pops the route (or calls [onBack] if supplied).
/// - `Sign in` footer invokes [onSignIn] or pops back to the login screen.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.nextScreenBuilder,
    this.onRegistered,
    this.onBack,
    this.onSignIn,
    this.authDelay = const Duration(milliseconds: 500),
  });

  /// Builds the post-registration destination when [onRegistered] is null.
  final WidgetBuilder? nextScreenBuilder;

  /// Custom handler invoked with the trimmed email on demo registration.
  /// Takes precedence over [nextScreenBuilder].
  final ValueChanged<String>? onRegistered;

  /// Overrides back navigation (defaults to `Navigator.maybePop`).
  final VoidCallback? onBack;

  /// Overrides the `Sign in` footer action (defaults to popping this route).
  final VoidCallback? onSignIn;

  /// Simulated latency so the loading state is visible in the demo.
  final Duration authDelay;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const double _wideBreakpoint = 840;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  bool _isSubmitting = false;
  bool _confirmInteracted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  bool get _canGoBack =>
      widget.onBack != null || (ModalRoute.of(context)?.canPop ?? false);

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleSignInTap() {
    if (_isSubmitting) return;
    if (widget.onSignIn != null) {
      widget.onSignIn!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handlePasswordChanged(String value) {
    // Keep confirm-password mismatch feedback live without forcing errors on
    // untouched name/email fields.
    if (_confirmInteracted || _confirmPasswordController.text.isNotEmpty) {
      _formKey.currentState?.validate();
    }
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    // Frontend-only demo: brief simulated latency, no real authentication.
    await Future<void>.delayed(widget.authDelay);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final String email = _emailController.text.trim();
    final ValueChanged<String>? onRegistered = widget.onRegistered;
    if (onRegistered != null) {
      onRegistered(email);
      return;
    }

    final WidgetBuilder? next = widget.nextScreenBuilder;
    if (next != null) {
      Navigator.of(context).pushReplacement<void, void>(
        AppPageRoutes.fade<void>(
          builder: next,
          settings: const RouteSettings(name: '/post-register'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created (demo) for $email'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= _wideBreakpoint;
        return AuthScreenLayout(
          appBarTitle: 'Create account',
          canGoBack: _canGoBack,
          onBack: _handleBack,
          heroHeadline: 'Start with clarity.\nGrow your pay.',
          child: _buildFormContent(context, isWide: isWide),
        );
      },
    );
  }

  Widget _buildFormContent(BuildContext context, {required bool isWide}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (!isWide) ...<Widget>[
              const Align(
                alignment: Alignment.centerLeft,
                child: AppLogoMark(size: 44, elevated: false),
              ),
              AppSpacing.vGapMd,
            ],
            Text(
              'Create your account',
              style: AppTypography.headlineLarge.copyWith(
                color: titleColor,
                fontSize: 26,
              ),
            ),
            AppSpacing.vGapXs,
            Text(
              'Set up your profile to personalize salary insights and '
              'saved benchmarks.',
              style: AppTypography.bodyMedium.copyWith(
                color: bodyColor,
                height: 1.5,
              ),
            ),
            AppSpacing.vGapLg,
            AppTextField(
              key: const Key('register-name-field'),
              controller: _nameController,
              focusNode: _nameFocusNode,
              enabled: !_isSubmitting,
              label: 'Full name',
              hint: 'Alex Sharma',
              prefixIcon: Icons.person_outline_rounded,
              showClearButton: true,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              onSubmitted: (_) => _emailFocusNode.requestFocus(),
              validator: AuthValidators.fullName,
            ),
            AppSpacing.vGapMd,
            AppTextField(
              key: const Key('register-email-field'),
              controller: _emailController,
              focusNode: _emailFocusNode,
              enabled: !_isSubmitting,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.alternate_email_rounded,
              showClearButton: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              onSubmitted: (_) => _passwordFocusNode.requestFocus(),
              validator: AuthValidators.email,
            ),
            AppSpacing.vGapMd,
            AppTextField(
              key: const Key('register-password-field'),
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              enabled: !_isSubmitting,
              label: 'Password',
              hint: 'Create a password',
              helperText:
                  'At least ${AuthValidators.minPasswordLength} characters',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.newPassword],
              onChanged: _handlePasswordChanged,
              onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
              validator: AuthValidators.password,
            ),
            AppSpacing.vGapSm,
            AppTextField(
              key: const Key('register-confirm-password-field'),
              controller: _confirmPasswordController,
              focusNode: _confirmPasswordFocusNode,
              enabled: !_isSubmitting,
              label: 'Confirm password',
              hint: 'Re-enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.newPassword],
              onChanged: (_) => _confirmInteracted = true,
              onSubmitted: (_) => _handleSubmit(),
              validator: (String? value) => AuthValidators.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            AppSpacing.vGapMd,
            AppButton.primary(
              key: const Key('register-submit-button'),
              label: 'Create account',
              trailingIcon: Icons.arrow_forward_rounded,
              isExpanded: true,
              isLoading: _isSubmitting,
              loadingLabel: 'Creating account...',
              onPressed: _handleSubmit,
            ),
            AppSpacing.vGapLg,
            _DemoRegistrationNotice(isDark: isDark),
            AppSpacing.vGapMd,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  'Already have an account?',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: bodyColor,
                  ),
                ),
                AppButton.text(
                  key: const Key('register-sign-in-button'),
                  label: 'Sign in',
                  isCompact: true,
                  onPressed: _isSubmitting ? null : _handleSignInTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DemoRegistrationNotice extends StatelessWidget {
  const _DemoRegistrationNotice({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AppCard.accent(
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.privacy_tip_outlined,
            size: 20,
            color: isDark ? AppColors.tealLight : AppColors.tealDark,
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Text(
              'Demo only — your details are validated on this screen and never '
              'sent to a server or registered as a real account.',
              style: AppTypography.bodySmall.copyWith(
                color: isDark ? AppColors.white : AppColors.navy,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
