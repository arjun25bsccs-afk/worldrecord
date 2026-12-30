import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../navigation/app_routes.dart';
import '../theme/theme.dart';
import '../utils/auth_validators.dart';
import '../widgets/widgets.dart';

/// Responsive, frontend-only login screen for Salary Scope.
///
/// Reuses [AppTextField] (including its built-in password visibility toggle),
/// [AppButton], [AppCard], [AppLogo] and [AppTopBar] rather than defining
/// parallel form controls.
///
/// Demo behavior (no network or backend):
/// - Any syntactically valid email plus a password of 6+ characters signs in.
/// - Optionally tap `Use demo account` to prefill [demoEmail] / [demoPassword].
///
/// Navigation:
/// - Back pops the route (or calls [onBack] if supplied).
/// - On success, calls [onSignedIn] if given; otherwise replaces the current
///   route with [nextScreenBuilder] via a cross-fade; if neither is supplied,
///   shows a confirmation snackbar so standalone embedding still works.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.nextScreenBuilder,
    this.onSignedIn,
    this.onBack,
    this.onForgotPassword,
    this.onCreateAccount,
    this.authDelay = const Duration(milliseconds: 500),
  });

  /// Builds the post-login destination when [onSignedIn] is null.
  final WidgetBuilder? nextScreenBuilder;

  /// Custom navigation handler called with the trimmed email on demo sign-in.
  /// Takes precedence over [nextScreenBuilder].
  final ValueChanged<String>? onSignedIn;

  /// Overrides back navigation (defaults to `Navigator.maybePop`).
  final VoidCallback? onBack;

  /// Optional handler for `Forgot password?`. When null, shows a demo hint
  /// snackbar.
  final VoidCallback? onForgotPassword;

  /// Optional handler for the `Create account` link. The footer row is shown
  /// only when this callback is provided.
  final VoidCallback? onCreateAccount;

  /// Simulated sign-in latency so the loading state is visible in the demo.
  final Duration authDelay;

  static const String demoEmail = 'demo@salaryscope.app';
  static const String demoPassword = 'demo1234';
  static const int minPasswordLength = AuthValidators.minPasswordLength;

  /// Pure email validator (delegates to shared [AuthValidators.email]).
  static String? validateEmail(String? value) => AuthValidators.email(value);

  /// Pure password validator (delegates to [AuthValidators.password]).
  static String? validatePassword(String? value) =>
      AuthValidators.password(value);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const double _wideBreakpoint = 840;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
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

  void _fillDemoCredentials() {
    if (_isSubmitting) return;
    setState(() {
      _emailController.text = LoginScreen.demoEmail;
      _passwordController.text = LoginScreen.demoPassword;
    });
    _formKey.currentState?.validate();
    _emailFocusNode.unfocus();
    _passwordFocusNode.unfocus();
  }

  void _handleForgotPassword() {
    if (widget.onForgotPassword != null) {
      widget.onForgotPassword!();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Demo mode: use the demo account or any password with 6+ characters.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    // Frontend-only demonstration sign-in: brief simulated latency, no network.
    await Future<void>.delayed(widget.authDelay);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final String email = _emailController.text.trim();
    final ValueChanged<String>? onSignedIn = widget.onSignedIn;
    if (onSignedIn != null) {
      onSignedIn(email);
      return;
    }

    final WidgetBuilder? next = widget.nextScreenBuilder;
    if (next != null) {
      Navigator.of(context).pushReplacement<void, void>(
        AppPageRoutes.fade<void>(
          builder: next,
          settings: const RouteSettings(name: '/post-login'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Signed in as $email (demo)'),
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
          appBarTitle: 'Sign in',
          canGoBack: _canGoBack,
          onBack: _handleBack,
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
              'Welcome back',
              style: AppTypography.headlineLarge.copyWith(
                color: titleColor,
                fontSize: 26,
              ),
            ),
            AppSpacing.vGapXs,
            Text(
              'Sign in to explore salary benchmarks and negotiation insights.',
              style: AppTypography.bodyMedium.copyWith(
                color: bodyColor,
                height: 1.5,
              ),
            ),
            AppSpacing.vGapLg,
            AppTextField(
              key: const Key('login-email-field'),
              controller: _emailController,
              focusNode: _emailFocusNode,
              enabled: !_isSubmitting,
              label: 'Email address',
              hint: 'you@example.com',
              prefixIcon: Icons.alternate_email_rounded,
              showClearButton: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.username],
              onSubmitted: (_) => _passwordFocusNode.requestFocus(),
              validator: LoginScreen.validateEmail,
            ),
            AppSpacing.vGapMd,
            AppTextField(
              key: const Key('login-password-field'),
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              enabled: !_isSubmitting,
              label: 'Password',
              hint: 'At least 6 characters',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              onSubmitted: (_) => _handleSubmit(),
              validator: LoginScreen.validatePassword,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.text(
                key: const Key('login-forgot-password-button'),
                label: 'Forgot password?',
                isCompact: true,
                onPressed: _isSubmitting ? null : _handleForgotPassword,
              ),
            ),
            AppSpacing.vGapXs,
            AppButton.primary(
              key: const Key('login-submit-button'),
              label: 'Sign in',
              trailingIcon: Icons.arrow_forward_rounded,
              isExpanded: true,
              isLoading: _isSubmitting,
              loadingLabel: 'Signing in...',
              onPressed: _handleSubmit,
            ),
            AppSpacing.vGapLg,
            _DemoCredentialsCard(
              isDark: isDark,
              isEnabled: !_isSubmitting,
              onUseDemoAccount: _fillDemoCredentials,
            ),
            AppSpacing.vGapMd,
            Text(
              'Frontend-only demo · No network request or real account is used',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: bodyColor,
                fontSize: 11,
              ),
            ),
            if (widget.onCreateAccount != null) ...<Widget>[
              AppSpacing.vGapSm,
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xxs,
                runSpacing: AppSpacing.xxs,
                children: <Widget>[
                  Text(
                    'New to Salary Scope?',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: bodyColor,
                    ),
                  ),
                  AppButton.text(
                    key: const Key('login-create-account-button'),
                    label: 'Create account',
                    isCompact: true,
                    onPressed: _isSubmitting ? null : widget.onCreateAccount,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Helper card explaining demo behavior and offering one-tap demo credentials.
class _DemoCredentialsCard extends StatelessWidget {
  const _DemoCredentialsCard({
    required this.isDark,
    required this.isEnabled,
    required this.onUseDemoAccount,
  });

  final bool isDark;
  final bool isEnabled;
  final VoidCallback onUseDemoAccount;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard.accent(
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: isDark ? AppColors.tealLight : AppColors.tealDark,
              ),
              AppSpacing.hGapXs,
              Expanded(
                child: Text(
                  'Demo account (optional)',
                  style: AppTypography.labelLarge.copyWith(color: titleColor),
                ),
              ),
            ],
          ),
          AppSpacing.vGapXs,
          SelectableText(
            'Email: ${LoginScreen.demoEmail}\nPassword: ${LoginScreen.demoPassword}',
            style: AppTypography.bodySmall.copyWith(
              color: titleColor,
              height: 1.5,
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            'Or enter any valid email and a password of 6+ characters.',
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
          AppSpacing.vGapXs,
          AppButton.outlined(
            key: const Key('login-fill-demo-button'),
            label: 'Use demo account',
            isCompact: true,
            isExpanded: true,
            onDark: isDark,
            onPressed: isEnabled ? onUseDemoAccount : null,
          ),
        ],
      ),
    );
  }
}
