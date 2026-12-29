import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../navigation/app_routes.dart';
import '../theme/theme.dart';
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

  /// Simulated sign-in latency so the loading state is visible in the demo.
  final Duration authDelay;

  static const String demoEmail = 'demo@salaryscope.app';
  static const String demoPassword = 'demo1234';
  static const int minPasswordLength = 6;

  static final RegExp _emailPattern = RegExp(
    r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$',
  );

  /// Pure email validator (exposed for unit testing and reuse).
  static String? validateEmail(String? value) {
    final String trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your email address';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Pure password validator (exposed for unit testing and reuse).
  static String? validatePassword(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Enter your password';
    }
    if (text.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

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

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Expanded(flex: 5, child: _BrandHeroPanel()),
                  Expanded(
                    flex: 6,
                    child: _FormPane(
                      isWide: true,
                      canGoBack: _canGoBack,
                      onBack: _handleBack,
                      child: _buildFormContent(context, isWide: true),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppTopBar(
            title: 'Sign in',
            automaticallyImplyLeading: false,
            leading: _canGoBack
                ? AppIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: _handleBack,
                  )
                : null,
          ),
          body: _FormPane(
            isWide: false,
            canGoBack: _canGoBack,
            onBack: _handleBack,
            child: _buildFormContent(context, isWide: false),
          ),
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
          ],
        ),
      ),
    );
  }
}

/// Scrollable pane hosting the login form, constrained to a readable width on
/// tablets/desktops and padded horizontally on compact phones.
class _FormPane extends StatelessWidget {
  const _FormPane({
    required this.isWide,
    required this.canGoBack,
    required this.onBack,
    required this.child,
  });

  final bool isWide;
  final bool canGoBack;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double verticalPadding = isWide ? AppSpacing.xl : AppSpacing.lg;

    return SafeArea(
      top: !isWide,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? AppSpacing.xl : AppSpacing.md,
              vertical: verticalPadding,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - verticalPadding * 2)
                    .clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (isWide && canGoBack) ...<Widget>[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: onBack,
                      ),
                    ),
                    AppSpacing.vGapSm,
                  ],
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Left navy brand panel shown on tablet/desktop widths (>= 840 logical px).
class _BrandHeroPanel extends StatelessWidget {
  const _BrandHeroPanel();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.navyLight,
            AppColors.navy,
            AppColors.navyDark,
          ],
          stops: <double>[0.0, 0.58, 1.0],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.xxxl * 2)
                      .clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const AppLogo.horizontal(markSize: 52, onDark: true),
                    AppSpacing.vGapXxl,
                    Text(
                      'Benchmark smarter.\nNegotiate stronger.',
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.white,
                        height: 1.2,
                      ),
                    ),
                    AppSpacing.vGapSm,
                    Text(
                      'Your private, offline-first salary companion for pay '
                      'research, offer comparison and confident negotiation.',
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textSecondaryOnDark,
                      ),
                    ),
                    AppSpacing.vGapXxl,
                    const _HeroBenefitRow(
                      icon: Icons.bar_chart_rounded,
                      title: 'P25, P50 and P75 salary ranges',
                      subtitle: 'Compare pay for matching roles and locations.',
                    ),
                    AppSpacing.vGapMd,
                    const _HeroBenefitRow(
                      icon: Icons.shield_outlined,
                      title: 'Anonymous by design',
                      subtitle: 'No personal identity attached to pay data.',
                    ),
                    AppSpacing.vGapMd,
                    const _HeroBenefitRow(
                      icon: Icons.wifi_off_outlined,
                      title: 'Works offline-first',
                      subtitle: 'Your benchmarks stay on your device.',
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeroBenefitRow extends StatelessWidget {
  const _HeroBenefitRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: 0.2),
            borderRadius: AppRadii.radiusSm,
            border: Border.all(
              color: AppColors.tealLight.withValues(alpha: 0.3),
            ),
          ),
          child: Icon(icon, color: AppColors.tealLight, size: 20),
        ),
        AppSpacing.hGapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondaryOnDark,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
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
