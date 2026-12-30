import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/widgets.dart';
import 'onboarding/onboarding_illustrations.dart';
import 'onboarding/onboarding_page_data.dart';

/// Salary Scope onboarding flow (4 pages):
/// 1. Introduce Salary Scope
/// 2. Explain salary benchmarking
/// 3. Explain anonymous salary sharing
/// 4. Present the application's main features
///
/// Supports forward (`Next`) and backward (top-bar back arrow or swipe)
/// navigation, `Skip` to finish early, tappable page indicators, and a final
/// `Get started` CTA that invokes [onFinished].
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
    this.initialPage = 0,
    this.pages = OnboardingPages.all,
  }) : assert(initialPage >= 0);

  /// Called once the user taps `Get started` on the last page or `Skip`.
  final VoidCallback onFinished;

  /// Page to start on (0-based). Defaults to the first onboarding page.
  final int initialPage;

  /// Content pages shown in order. Defaults to [OnboardingPages.all].
  final List<OnboardingPageData> pages;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  List<OnboardingPageData> get _pages => widget.pages;

  @override
  void initState() {
    super.initState();
    assert(
        widget.pages.isNotEmpty, 'OnboardingScreen needs at least one page.');
    _currentIndex = widget.pages.isEmpty
        ? 0
        : widget.initialPage.clamp(0, widget.pages.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _pages.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleNext() {
    if (_currentIndex < _pages.length - 1) {
      _goToPage(_currentIndex + 1);
    } else {
      widget.onFinished();
    }
  }

  void _handleBack() {
    if (_currentIndex > 0) {
      _goToPage(_currentIndex - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLast = _currentIndex == _pages.length - 1;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppTopBar(
        title: 'Salary Scope',
        automaticallyImplyLeading: false,
        leading: _currentIndex > 0
            ? AppIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Previous page',
                onPressed: _handleBack,
              )
            : null,
        actions: !isLast
            ? <Widget>[
                AppButton.text(
                  key: const Key('onboarding-skip-button'),
                  label: 'Skip',
                  isCompact: true,
                  onPressed: widget.onFinished,
                ),
              ]
            : null,
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (int index) {
                setState(() => _currentIndex = index);
              },
              itemCount: _pages.length,
              itemBuilder: (BuildContext context, int index) {
                return OnboardingPage(
                  key: ValueKey<String>(_pages[index].id),
                  data: _pages[index],
                );
              },
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? AppColors.navy : AppColors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AppPageIndicator(
                      count: _pages.length,
                      currentIndex: _currentIndex,
                      onPageSelected: _goToPage,
                      activeColor:
                          isDark ? AppColors.tealLight : AppColors.tealDark,
                      inactiveColor: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderStrong,
                    ),
                    AppSpacing.vGapSm,
                    if (isLast)
                      AppButton.accent(
                        key: const Key('onboarding-get-started-button'),
                        label: 'Get started',
                        icon: Icons.rocket_launch_outlined,
                        isExpanded: true,
                        onPressed: widget.onFinished,
                      )
                    else
                      AppButton.primary(
                        key: const Key('onboarding-next-button'),
                        label: 'Next',
                        trailingIcon: Icons.arrow_forward_rounded,
                        isExpanded: true,
                        onPressed: _handleNext,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Layout for a single [OnboardingPageData] page. Wraps content in a scroll view
/// so smaller phones and landscape sizes never overflow vertically.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.data,
  });

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isFeatures = data.visual == OnboardingVisual.features;

    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 36).clamp(0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (!isFeatures) ...<Widget>[
                  OnboardingIllustration(visual: data.visual),
                  AppSpacing.vGapLg,
                ],
                _EyebrowBadge(label: data.eyebrow, isDark: isDark),
                AppSpacing.vGapMd,
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineLarge.copyWith(
                      color: titleColor,
                      fontSize: 23,
                    ),
                  ),
                ),
                AppSpacing.vGapSm,
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium.copyWith(
                      color: bodyColor,
                      height: 1.5,
                    ),
                  ),
                ),
                AppSpacing.vGapLg,
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isFeatures ? 520 : 460,
                  ),
                  child: isFeatures
                      ? _FeatureGrid(items: data.highlights)
                      : _HighlightRows(
                          items: data.highlights,
                          isDark: isDark,
                          titleColor: titleColor,
                          bodyColor: bodyColor,
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EyebrowBadge extends StatelessWidget {
  const _EyebrowBadge({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.tealSoft,
        borderRadius: AppRadii.radiusPill,
        border: Border.all(
          color: AppColors.teal.withValues(alpha: 0.28),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppTypography.labelSmall.copyWith(
          color: isDark ? AppColors.tealLight : AppColors.tealDark,
        ),
      ),
    );
  }
}

class _HighlightRows extends StatelessWidget {
  const _HighlightRows({
    required this.items,
    required this.isDark,
    required this.titleColor,
    required this.bodyColor,
  });

  final List<OnboardingHighlight> items;
  final bool isDark;
  final Color titleColor;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) AppSpacing.vGapMd,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.tealSoft,
                  borderRadius: AppRadii.radiusSm,
                ),
                child: Icon(
                  items[i].icon,
                  size: 22,
                  color: isDark ? AppColors.tealLight : AppColors.tealDark,
                ),
              ),
              AppSpacing.hGapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      items[i].title,
                      style: AppTypography.titleSmall.copyWith(
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items[i].detail,
                      style: AppTypography.bodySmall.copyWith(
                        color: bodyColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  const _FeatureGrid({required this.items});

  final List<OnboardingHighlight> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < items.length; i += 2) ...<Widget>[
          if (i > 0) AppSpacing.vGapSm,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: _FeatureTile(item: items[i])),
                AppSpacing.hGapSm,
                if (i + 1 < items.length)
                  Expanded(child: _FeatureTile(item: items[i + 1]))
                else
                  const Expanded(child: SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.item});

  final OnboardingHighlight item;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor = isDark ? AppColors.white : AppColors.navy;
    final Color bodyColor =
        isDark ? AppColors.textSecondaryOnDark : AppColors.textSecondary;

    return AppCard.outlined(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceHigh : AppColors.tealSoft,
              borderRadius: AppRadii.radiusSm,
            ),
            child: Icon(
              item.icon,
              size: 18,
              color: isDark ? AppColors.tealLight : AppColors.tealDark,
            ),
          ),
          AppSpacing.vGapXs,
          Text(
            item.title,
            style: AppTypography.labelLarge.copyWith(color: titleColor),
          ),
          const SizedBox(height: 2),
          Text(
            item.detail,
            style: AppTypography.bodySmall.copyWith(color: bodyColor),
          ),
        ],
      ),
    );
  }
}
