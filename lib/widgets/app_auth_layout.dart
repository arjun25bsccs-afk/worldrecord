import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'app_icon_button.dart';
import 'app_logo.dart';
import 'app_top_bar.dart';

/// One icon/title/subtitle selling point shown on the wide navy brand panel.
class AuthHeroBenefit {
  const AuthHeroBenefit({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Default Salary Scope benefit highlights shared by login and registration.
  static const List<AuthHeroBenefit> defaults = <AuthHeroBenefit>[
    AuthHeroBenefit(
      icon: Icons.bar_chart_rounded,
      title: 'P25, P50 and P75 salary ranges',
      subtitle: 'Compare pay for matching roles and locations.',
    ),
    AuthHeroBenefit(
      icon: Icons.shield_outlined,
      title: 'Anonymous by design',
      subtitle: 'No personal identity attached to pay data.',
    ),
    AuthHeroBenefit(
      icon: Icons.wifi_off_outlined,
      title: 'Works offline-first',
      subtitle: 'Your benchmarks stay on your device.',
    ),
  ];
}

/// Canonical responsive layout for Salary Scope authentication screens
/// (login and account registration).
///
/// - Wide viewports (`maxWidth >= wideBreakpoint`, default 840px) render a navy
///   brand hero panel on the left and a centered, scrollable form on the right.
/// - Compact viewports render an [AppTopBar] (with back navigation when
///   [canGoBack] is true) above a scrollable form with a compact logo mark.
///
/// Uses [AppTopBar], [AppIconButton], [AppLogoMark] and [AppLogo] so branding and
/// chrome are never re-implemented per auth screen.
class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    super.key,
    required this.appBarTitle,
    required this.child,
    this.canGoBack = false,
    this.onBack,
    this.heroHeadline = 'Benchmark smarter.\nNegotiate stronger.',
    this.heroSubtitle =
        'Your private, offline-first salary companion for pay research, offer comparison and confident negotiation.',
    this.heroBenefits = AuthHeroBenefit.defaults,
    this.wideBreakpoint = 840,
  });

  /// Title shown in the compact top bar.
  final String appBarTitle;

  /// The form content placed inside the centered max-width container.
  final Widget child;

  /// Whether back navigation is available.
  final bool canGoBack;

  /// Invoked when the user taps the back icon (if [canGoBack] is true).
  final VoidCallback? onBack;

  final String heroHeadline;
  final String heroSubtitle;
  final List<AuthHeroBenefit> heroBenefits;
  final double wideBreakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= wideBreakpoint;
        final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
        final bool collapseForKeyboard =
            keyboardInset > 0 && constraints.maxHeight < 450;

        if (isWide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    flex: 5,
                    child: _BrandHeroPanel(
                      headline: heroHeadline,
                      subtitle: heroSubtitle,
                      benefits: heroBenefits,
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: _FormPane(
                      isWide: true,
                      canGoBack: canGoBack,
                      onBack: onBack,
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: collapseForKeyboard
              ? null
              : AppTopBar(
                  title: appBarTitle,
                  automaticallyImplyLeading: false,
                  leading: canGoBack
                      ? AppIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onPressed: onBack,
                        )
                      : null,
                ),
          body: _FormPane(
            isWide: false,
            canGoBack: canGoBack,
            onBack: onBack,
            child: child,
          ),
        );
      },
    );
  }
}

/// Scrollable pane hosting the auth form, constrained to a readable width on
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
  final VoidCallback? onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double verticalPadding = isWide ? AppSpacing.xl : AppSpacing.lg;

    return SafeArea(
      top: !isWide,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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

/// Left navy brand panel shown on tablet/desktop widths.
class _BrandHeroPanel extends StatelessWidget {
  const _BrandHeroPanel({
    required this.headline,
    required this.subtitle,
    required this.benefits,
  });

  final String headline;
  final String subtitle;
  final List<AuthHeroBenefit> benefits;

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
                      headline,
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.white,
                        height: 1.2,
                      ),
                    ),
                    AppSpacing.vGapSm,
                    Text(
                      subtitle,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textSecondaryOnDark,
                      ),
                    ),
                    AppSpacing.vGapXxl,
                    for (int i = 0; i < benefits.length; i++) ...<Widget>[
                      if (i > 0) AppSpacing.vGapMd,
                      _HeroBenefitRow(benefit: benefits[i]),
                    ],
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
  const _HeroBenefitRow({required this.benefit});

  final AuthHeroBenefit benefit;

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
          child: Icon(benefit.icon, color: AppColors.tealLight, size: 20),
        ),
        AppSpacing.hGapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                benefit.title,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.white,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                benefit.subtitle,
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
