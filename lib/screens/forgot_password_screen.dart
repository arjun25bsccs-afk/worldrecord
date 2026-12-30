import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/auth_validators.dart';
import '../widgets/widgets.dart';

/// Responsive, frontend-only forgot-password screen for Salary Scope.
///
/// Collects an email address with shared [AuthValidators.email] validation using
/// [AppTextField], simulates a short request latency and then switches in place
/// to a frontend-only confirmation state showing the submitted address.
///
/// **No emails or server calls**: this screen never uses `url_launcher`,
/// `mailto:` links, HTTP clients or any backend plugin. It only updates local
/// widget state.
///
/// Navigation:
/// - Back (top bar arrow) pops the route or calls [onBack] if supplied.
/// - `Sign in` link and confirmation's `Back to sign in` button call [onSignIn]
///   if supplied, otherwise pop the route.
/// - Confirmation's `Edit email` returns to the editable form with the
///   previous email preserved.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail,
    this.onBack,
    this.onSignIn,
    this.onResetRequested,
    this.authDelay = const Duration(milliseconds: 600),
  });

  /// Optional initial email pre-filled into the input (e.g. from login).
  final String? initialEmail;

  /// Overrides back navigation (defaults to `Navigator.maybePop`).
  final VoidCallback? onBack;

  /// Overrides `Sign in` / `Back to sign in` actions (defaults to pop).
  final VoidCallback? onSignIn;

  /// Optional notification hook called with the trimmed email after the
  /// simulated request finishes. The in-place confirmation state is shown
  /// regardless of whether this callback is supplied.
  final ValueChanged<String>? onResetRequested;

  /// Simulated request latency so the loading state is visible in the demo.
  final Duration authDelay;

  static const String demoEmail = 'demo@salaryscope.app';

  /// Pure email validator shared with login and registration.
  static String? validateEmail(String? value) => AuthValidators.email(value);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const double _wideBreakpoint = 840;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final FocusNode _emailFocusNode = FocusNode();

  bool _isSubmitting = false;
  String? _submittedEmail;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  bool get _canGoBack =>
      widget.onBack != null || (ModalRoute.of(context)?.canPop ?? false);

  bool get _isConfirmationVisible => _submittedEmail != null;

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _handleSignIn() {
    if (_isSubmitting) return;
    if (widget.onSignIn != null) {
      widget.onSignIn!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _fillDemoEmail() {
    if (_isSubmitting) return;
    _emailController.text = ForgotPasswordScreen.demoEmail;
    _formKey.currentState?.validate();
    _emailFocusNode.unfocus();
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    // Frontend-only simulation: local delay only, never sends email or HTTP.
    await Future<void>.delayed(widget.authDelay);

    if (!mounted) return;

    final String email = _emailController.text.trim();
    setState(() {
      _isSubmitting = false;
      _submittedEmail = email;
    });

    widget.onResetRequested?.call(email);
  }

  void _handleUseDifferentEmail() {
    if (_isSubmitting) return;
    setState(() => _submittedEmail = null);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= _wideBreakpoint;
        return AuthScreenLayout(
          appBarTitle: 'Reset password',
          canGoBack: _canGoBack,
          onBack: _handleBack,
          heroHeadline: 'Stay in control.\nRecover with ease.',
          heroSubtitle:
              'A calm, private recovery flow designed around Salary Scope\'s '
              'offline-first principles.',
          heroBenefits: const <AuthHeroBenefit>[
            AuthHeroBenefit(
              icon: Icons.lock_reset_rounded,
              title: 'Straightforward recovery',
              subtitle: 'One field, clear feedback and instant demo preview.',
            ),
            AuthHeroBenefit(
              icon: Icons.shield_outlined,
              title: 'Private by default',
              subtitle: 'No personal identity attached to salary benchmarks.',
            ),
            AuthHeroBenefit(
              icon: Icons.wifi_off_outlined,
              title: 'Works offline-first',
              subtitle: 'Your saved pay insights stay on your device.',
            ),
          ],
          child: _buildContent(context, isWide: isWide),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, {required bool isWide}) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return Column(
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
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _isConfirmationVisible
              ? _buildConfirmation(
                  context,
                  key: const ValueKey<String>('forgot-confirmation-state'),
                  email: _submittedEmail!,
                  isDark: isDark,
                  titleColor: titleColor,
                  bodyColor: bodyColor,
                )
              : _buildForm(
                  key: const ValueKey<String>('forgot-form-state'),
                  isDark: isDark,
                  titleColor: titleColor,
                  bodyColor: bodyColor,
                ),
        ),
      ],
    );
  }

  Widget _buildForm({
    required Key key,
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
  }) {
    return AutofillGroup(
      key: key,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Forgot password?',
              style: AppTypography.headlineLarge.copyWith(
                color: titleColor,
                fontSize: 26,
              ),
            ),
            AppSpacing.vGapXs,
            Text(
              'Enter your account email address to simulate a password reset '
              'request and preview the confirmation step.',
              style: AppTypography.bodyMedium.copyWith(
                color: bodyColor,
                height: 1.5,
              ),
            ),
            AppSpacing.vGapLg,
            AppTextField(
              key: const Key('forgot-email-field'),
              controller: _emailController,
              focusNode: _emailFocusNode,
              enabled: !_isSubmitting,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.alternate_email_rounded,
              showClearButton: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.email],
              onSubmitted: (_) => _handleSubmit(),
              validator: AuthValidators.email,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.text(
                key: const Key('forgot-use-demo-email-button'),
                label: 'Use demo email',
                icon: Icons.auto_fix_high_rounded,
                isCompact: true,
                onPressed: _isSubmitting ? null : _fillDemoEmail,
              ),
            ),
            AppSpacing.vGapSm,
            AppButton.primary(
              key: const Key('forgot-submit-button'),
              label: 'Get reset link',
              trailingIcon: Icons.arrow_forward_rounded,
              isExpanded: true,
              isLoading: _isSubmitting,
              loadingLabel: 'Please wait',
              onPressed: _handleSubmit,
            ),
            AppSpacing.vGapLg,
            _DemoNoticeCard(
              message:
                  'Demo only — no email is sent and no server is contacted. '
                  'A valid email shows a simulated confirmation.',
              isDark: isDark,
            ),
            AppSpacing.vGapMd,
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              children: <Widget>[
                Text(
                  'Remember your password?',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: bodyColor,
                  ),
                ),
                AppButton.text(
                  key: const Key('forgot-sign-in-link-button'),
                  label: 'Sign in',
                  isCompact: true,
                  onPressed: _isSubmitting ? null : _handleSignIn,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmation(
    BuildContext context, {
    required Key key,
    required String email,
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
  }) {
    final Color accentIconColor =
        isDark ? AppColors.tealLight : AppColors.tealDark;

    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          liveRegion: true,
          label: 'Password reset confirmation',
          child: AppCard(
            padding: AppSpacing.cardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.14),
                      borderRadius: AppRadii.radiusPill,
                      border: Border.all(
                        color: AppColors.teal.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined,
                      size: 32,
                      color: accentIconColor,
                    ),
                  ),
                ),
                AppSpacing.vGapMd,
                Text(
                  'Reset link ready (demo)',
                  textAlign: TextAlign.center,
                  style: AppTypography.headlineSmall.copyWith(
                    color: titleColor,
                  ),
                ),
                AppSpacing.vGapXs,
                Text(
                  'A live app would prepare a password reset link for this '
                  'address. For this demo, here is the confirmed input:',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: bodyColor,
                    height: 1.5,
                  ),
                ),
                AppSpacing.vGapMd,
                Container(
                  padding: AppSpacing.cardPaddingCompact,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.08),
                    borderRadius: AppRadii.radiusMd,
                    border: Border.all(
                      color: AppColors.teal.withValues(alpha: 0.2),
                    ),
                  ),
                  child: SelectableText(
                    email,
                    key: const Key('forgot-confirmation-email'),
                    textAlign: TextAlign.center,
                    style: AppTypography.titleSmall.copyWith(
                      color: accentIconColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AppSpacing.vGapMd,
        _DemoNoticeCard(
          message: 'Confirmation shown locally — no email was sent and no '
              'network request was made.',
          isDark: isDark,
        ),
        AppSpacing.vGapLg,
        AppButton.primary(
          key: const Key('forgot-back-to-sign-in-button'),
          label: 'Back to sign in',
          isExpanded: true,
          onPressed: _handleSignIn,
        ),
        AppSpacing.vGapSm,
        AppButton.outlined(
          key: const Key('forgot-edit-email-button'),
          label: 'Edit email',
          icon: Icons.edit_outlined,
          isExpanded: true,
          onPressed: _isSubmitting ? null : _handleUseDifferentEmail,
        ),
      ],
    );
  }
}

/// Shared accent info card for demo-only notices on both form and confirmation.
class _DemoNoticeCard extends StatelessWidget {
  const _DemoNoticeCard({
    required this.message,
    required this.isDark,
  });

  final String message;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return AppCard.accent(
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: isDark ? AppColors.tealLight : AppColors.tealDark,
          ),
          AppSpacing.hGapSm,
          Expanded(
            child: Text(
              message,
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
