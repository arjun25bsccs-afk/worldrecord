import 'package:material_ui/material_ui.dart';

/// Which vector illustration accompanies an onboarding page.
enum OnboardingVisual {
  overview,
  benchmark,
  privacy,
  features,
}

/// Compact icon/title/detail highlight shown on an onboarding page.
class OnboardingHighlight {
  const OnboardingHighlight({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;
}

/// Immutable content model for one onboarding page, avoiding near-duplicate
/// screen classes per page.
class OnboardingPageData {
  const OnboardingPageData({
    required this.id,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.visual,
    required this.highlights,
  });

  /// Stable identifier (useful for analytics or keys).
  final String id;
  final String eyebrow;
  final String title;
  final String description;
  final OnboardingVisual visual;
  final List<OnboardingHighlight> highlights;
}

/// Canonical onboarding content sequence for Salary Scope.
abstract final class OnboardingPages {
  static const List<OnboardingPageData> all = <OnboardingPageData>[
    // 1. Introduce Salary Scope.
    OnboardingPageData(
      id: 'welcome',
      eyebrow: 'WELCOME TO SALARY SCOPE',
      title: 'Know your worth before you negotiate',
      description:
          'Salary Scope is your offline companion for understanding pay, '
          'comparing offers and planning confident salary conversations.',
      visual: OnboardingVisual.overview,
      highlights: <OnboardingHighlight>[
        OnboardingHighlight(
          icon: Icons.bolt_outlined,
          title: 'Clear answers, not guesswork',
          detail: 'See realistic pay bands instead of vague industry averages.',
        ),
        OnboardingHighlight(
          icon: Icons.wifi_off_outlined,
          title: 'Built offline-first',
          detail:
              'Benchmarks and saved insights work without an internet link.',
        ),
      ],
    ),

    // 2. Explain salary benchmarking.
    OnboardingPageData(
      id: 'benchmarking',
      eyebrow: 'SALARY BENCHMARKING',
      title: 'Compare pay for the exact role you do',
      description:
          'Filter salary data by job title, location, experience range and '
          'company size to see where an offer really sits in the market.',
      visual: OnboardingVisual.benchmark,
      highlights: <OnboardingHighlight>[
        OnboardingHighlight(
          icon: Icons.bar_chart,
          title: 'Percentile ranges (P25, P50, P75)',
          detail:
              'Understand the bottom quartile, median and top-quartile pay.',
        ),
        OnboardingHighlight(
          icon: Icons.tune_rounded,
          title: 'Comparable roles, fair filters',
          detail: 'Compare like-for-like roles by city, experience and scale.',
        ),
      ],
    ),

    // 3. Explain anonymous salary sharing.
    OnboardingPageData(
      id: 'anonymous-sharing',
      eyebrow: 'ANONYMOUS SALARY SHARING',
      title: 'Share pay data without sharing who you are',
      description:
          'Community contributions make benchmarks smarter. Share your salary '
          'anonymously — no name, email or employer identity is attached.',
      visual: OnboardingVisual.privacy,
      highlights: <OnboardingHighlight>[
        OnboardingHighlight(
          icon: Icons.privacy_tip_outlined,
          title: 'No personal identity collected',
          detail:
              'Entries carry only role, pay band and optional city/experience.',
        ),
        OnboardingHighlight(
          icon: Icons.lock_outline,
          title: 'Aggregated into ranges only',
          detail: 'Individual entries are combined so nobody is singled out.',
        ),
      ],
    ),

    // 4. Main features.
    OnboardingPageData(
      id: 'features',
      eyebrow: 'MAIN FEATURES',
      title: 'One toolkit for smarter salary decisions',
      description:
          'Explore benchmarks, evaluate offers and prepare your negotiation '
          'with tools that respect your privacy.',
      visual: OnboardingVisual.features,
      highlights: <OnboardingHighlight>[
        OnboardingHighlight(
          icon: Icons.explore_outlined,
          title: 'Benchmark explorer',
          detail: 'Search salary bands by role, city and experience.',
        ),
        OnboardingHighlight(
          icon: Icons.compare_arrows_rounded,
          title: 'Offer comparison',
          detail: 'Weigh base pay, benefits and growth side by side.',
        ),
        OnboardingHighlight(
          icon: Icons.forum_outlined,
          title: 'Negotiation insights',
          detail: 'Actionable tips and talking points for tough conversations.',
        ),
        OnboardingHighlight(
          icon: Icons.bookmark_border,
          title: 'Saved benchmarks',
          detail: 'Bookmark ranges and revisit them anytime, offline.',
        ),
      ],
    ),
  ];
}
