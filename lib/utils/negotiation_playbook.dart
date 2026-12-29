import 'dart:math' as math;

import '../models/models.dart';
import '../models/parsing.dart';
import 'benchmark_form_validators.dart';
import 'currency_formatter.dart';
import 'market_benchmark.dart';
import 'salary_comparison.dart';

/// Pure-Dart preparation checklist item shown on the negotiation guide (M16).
///
/// Immutable value object with zero Flutter imports and no user-specific PII.
class NegotiationPreparationItem {
  const NegotiationPreparationItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.prompt,
    required this.tag,
  });

  factory NegotiationPreparationItem.fromJson(Map<String, dynamic>? json) {
    final Map<String, dynamic> data = parseMap(json);
    return NegotiationPreparationItem(
      id: parseString(data['id']),
      title: parseString(data['title']),
      detail: parseString(data['detail']),
      prompt: parseString(data['prompt']),
      tag: parseString(data['tag'], 'evidence'),
    );
  }

  final String id;
  final String title;

  /// Short explanation of what to prepare and why it helps.
  final String detail;

  /// Rehearsal question or opening line to practise aloud.
  final String prompt;

  /// Short category tag (e.g. `evidence`, `range`, `script`).
  final String tag;

  bool get isEmpty => id.isEmpty && title.isEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'detail': detail,
        'prompt': prompt,
        'tag': tag,
      };

  NegotiationPreparationItem copyWith({
    String? id,
    String? title,
    String? detail,
    String? prompt,
    String? tag,
  }) {
    return NegotiationPreparationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      prompt: prompt ?? this.prompt,
      tag: tag ?? this.tag,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NegotiationPreparationItem &&
          id == other.id &&
          title == other.title &&
          detail == other.detail &&
          prompt == other.prompt &&
          tag == other.tag;

  @override
  int get hashCode => Object.hash(id, title, detail, prompt, tag);

  @override
  String toString() => 'NegotiationPreparationItem($id, $title)';
}

/// Bundled offline preparation guidance for salary conversations (M16).
///
/// Illustrative guidance only — never fetched from a server and never tied to
/// any personal salary history stored elsewhere in the app.
const List<NegotiationPreparationItem> sampleNegotiationPreparation =
    <NegotiationPreparationItem>[
  NegotiationPreparationItem(
    id: 'prep-evidence',
    title: 'List three measurable wins',
    detail:
        'Write down shipped outcomes with numbers — revenue lifted, costs cut, '
        'release speed or reliability gains — and the scope you personally owned.',
    prompt:
        'Which two metrics best prove the impact I have delivered since my last review?',
    tag: 'evidence',
  ),
  NegotiationPreparationItem(
    id: 'prep-range',
    title: 'Set a target, median and floor',
    detail:
        'Use the sample market band to pick an ambitious but credible target, '
        'the segment median as your reference point, and a private minimum package.',
    prompt:
        'My target ask, the market median and my walk-away floor are three different numbers — do I know each one?',
    tag: 'range',
  ),
  NegotiationPreparationItem(
    id: 'prep-script',
    title: 'Rehearse a calm 30-second opener',
    detail:
        'Lead with your impact, state the market range briefly, name your ask once, '
        'and then pause instead of filling the silence with justifications.',
    prompt:
        'Based on market data for this role and my recent impact, I am targeting the upper part of the band. How does that sound?',
    tag: 'script',
  ),
  NegotiationPreparationItem(
    id: 'prep-total-comp',
    title: 'Prepare fallback levers beyond base',
    detail:
        'If base salary is capped by a band, list trade-offs you value: bonus target, '
        'equity refresh, sign-on bonus, learning budget or an earlier review date.',
    prompt:
        'If base is fixed, can we look at the bonus target, an equity refresh or a six-month review?',
    tag: 'total-comp',
  ),
  NegotiationPreparationItem(
    id: 'prep-timing',
    title: 'Choose the moment and format',
    detail:
        'Book a dedicated 1:1 after a visible milestone or before review budgets '
        'close. Avoid surprising your manager in a group meeting or corridor chat.',
    prompt:
        'Could we book 30 minutes this week to review my compensation against my expanded scope?',
    tag: 'timing',
  ),
  NegotiationPreparationItem(
    id: 'prep-followup',
    title: 'Close with a written next step',
    detail:
        'Agree on who decides, what evidence is still needed and the exact review '
        'date. Summarise the outcome in a polite follow-up message afterwards.',
    prompt:
        'What is the approval process and timeline from here, and when should we check back?',
    tag: 'follow-up',
  ),
];

/// Pure-Dart helpers powering `NegotiationTipsScreen` (M16).
///
/// Every value comes from bundled sample data, `MarketBenchmark` deterministic
/// ranges and fixed offline FX rates. Nothing here touches network or storage.
abstract final class NegotiationPlaybook {
  static const String allCategory = 'all';
  static const String savedCategory = 'saved';

  /// Category filter values derived from `sampleNegotiationTips` categories.
  static List<String> get categories {
    final List<String> result = <String>[allCategory];
    for (final NegotiationTip tip in sampleNegotiationTips) {
      if (tip.category.isNotEmpty && !result.contains(tip.category)) {
        result.add(tip.category);
      }
    }
    return List<String>.unmodifiable(result);
  }

  /// Human-readable label for a category filter value.
  static String categoryLabel(String category) {
    switch (category.trim().toLowerCase()) {
      case allCategory:
        return 'All tips';
      case savedCategory:
        return 'Saved';
      case 'research':
        return 'Research';
      case 'compensation':
        return 'Compensation';
      case 'timing':
        return 'Timing';
      case '':
        return 'General';
      default:
        final String trimmed = category.trim();
        return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
    }
  }

  /// Filters sample tips by category, role relevance and session bookmarks.
  ///
  /// Results are ordered by `priority` descending (ties keep their original
  /// order from [source]). Never mutates [source] or `sampleNegotiationTips`.
  static List<NegotiationTip> filterTips({
    List<NegotiationTip>? source,
    String category = allCategory,
    bool relevantOnly = false,
    String roleTitle = '',
    Set<String> savedIds = const <String>{},
  }) {
    final List<NegotiationTip> items = source ?? sampleNegotiationTips;
    final String normalizedCategory = category.trim().toLowerCase();
    final List<(int, NegotiationTip)> matches = <(int, NegotiationTip)>[];

    for (int i = 0; i < items.length; i++) {
      final NegotiationTip tip = items[i];
      if (tip.isEmpty) continue;

      final bool categoryMatches = switch (normalizedCategory) {
        allCategory => true,
        savedCategory => savedIds.contains(tip.id),
        _ => tip.category == normalizedCategory,
      };
      if (!categoryMatches) continue;
      if (relevantOnly && !tip.appliesTo(roleTitle)) continue;

      matches.add((i, tip));
    }

    matches.sort(((int, NegotiationTip) a, (int, NegotiationTip) b) {
      final int byPriority = b.$2.priority.compareTo(a.$2.priority);
      return byPriority != 0 ? byPriority : a.$1.compareTo(b.$1);
    });

    return List<NegotiationTip>.unmodifiable(
      matches.map(((int, NegotiationTip) entry) => entry.$2),
    );
  }

  /// Validates a target/current salary input in its selected currency using
  /// the shared benchmark validation rules.
  static String? validateSalary(String? raw) =>
      BenchmarkFormValidators.currentSalary(raw);

  /// Returns [raw] parsed and rounded when valid, otherwise `null`.
  static double? parseValidSalary(String? raw) {
    if (validateSalary(raw) != null) return null;
    return BenchmarkFormValidators.parseSalary(raw)?.roundToDouble();
  }

  /// Converts a [SalaryRange] into [toCurrency] using fixed offline FX rates
  /// while preserving `min <= median <= max` and sample metadata.
  static SalaryRange convertRange(SalaryRange range, String toCurrency) {
    final String source = range.currency.toUpperCase();
    final String target =
        toCurrency.trim().isEmpty ? source : toCurrency.trim().toUpperCase();
    if (target == source) {
      return range.copyWith(currency: source);
    }

    final double min =
        MarketBenchmark.convert(range.min, source, target).roundToDouble();
    final double max =
        MarketBenchmark.convert(range.max, source, target).roundToDouble();
    final double median =
        MarketBenchmark.convert(range.median, source, target).roundToDouble();

    final double safeMin = math.max(0, min);
    final double safeMax = math.max(safeMin, max);
    final double safeMedian = median.clamp(safeMin, safeMax).toDouble();

    return SalaryRange(
      min: safeMin,
      max: safeMax,
      median: safeMedian,
      currency: target,
      period: range.period,
      sampleSize: range.sampleSize,
      updatedAt: range.updatedAt,
    );
  }

  /// Indicator band (`Below market`, `Market range`, `Above market`) for
  /// [salary] compared against [range]'s bounds.
  static MarketSalaryIndicator indicatorFor(
    double salary,
    SalaryRange range,
  ) =>
      MarketSalaryIndicator.fromSalary(salary, range);

  /// Difference versus median as a signed percentage string, e.g. `+5.2% vs median`.
  static String vsMedianLabel(double salary, SalaryRange range) {
    final double percent =
        range.median > 0 ? ((salary - range.median) / range.median) * 100 : 0.0;
    final String sign = percent > 0 ? '+' : '';
    return '$sign${percent.toStringAsFixed(1)}% vs median';
  }

  /// Ordinal label for an estimated percentile (e.g. `45` -> `'45th'`).
  static String ordinal(int value) {
    final int mod100 = value % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${value}th';
    switch (value % 10) {
      case 1:
        return '${value}st';
      case 2:
        return '${value}nd';
      case 3:
        return '${value}rd';
      default:
        return '${value}th';
    }
  }

  /// Short, deterministic coaching note tying the user's marker on the sample
  /// range to a concrete negotiation posture.
  static String anchorAdvice({
    required SalaryRange range,
    required double salary,
  }) {
    final MarketSalaryIndicator indicator = indicatorFor(salary, range);
    final String medianFull = CurrencyFormatter.full(
      range.median,
      range.currency,
    );
    switch (indicator) {
      case MarketSalaryIndicator.belowMarket:
        return 'Your figure is below the sample minimum of '
            '${CurrencyFormatter.compact(range.min, range.currency)}. '
            'Use the sample median ($medianFull) as your evidence-based ask.';
      case MarketSalaryIndicator.marketRange:
        return 'Your figure sits inside the sample band. Anchor toward the '
            'upper half with specific impact examples ($medianFull median) '
            'and keep total compensation in view.';
      case MarketSalaryIndicator.aboveMarket:
        return 'Your figure is above the sample maximum of '
            '${CurrencyFormatter.compact(range.max, range.currency)}. '
            'Base pay is strong — confirm level expectations and negotiate '
            'bonus, equity and review timing.';
    }
  }

  /// Context-specific coaching note linking a sample [tip] to a segment range.
  static String contextNoteForTip({
    required NegotiationTip tip,
    required JobRole role,
    required Location location,
    required SalaryRange nativeRange,
  }) {
    final String medianFull = CurrencyFormatter.full(
      nativeRange.median,
      nativeRange.currency,
    );
    final String band =
        '${CurrencyFormatter.compact(nativeRange.min, nativeRange.currency)}'
        ' – ${CurrencyFormatter.compact(nativeRange.max, nativeRange.currency)}';
    switch (tip.id) {
      case 'tip-market-data':
        return 'For ${role.title} in ${location.city}, the sample median is '
            '$medianFull (band $band per year).';
      case 'tip-total-comp':
        return 'Benchmark bonus, equity and benefits separately from base; '
            'the sample range above describes yearly base market pay.';
      case 'tip-timing':
        return 'Bundle your evidence and the ${location.city} sample band into '
            'one agenda before requesting a review meeting.';
      default:
        return 'Sample reference: ${role.title} in ${location.city} has a '
            'median of $medianFull per year.';
    }
  }

  /// Builds a per-segment [BenchmarkResult] without any network or storage IO.
  static BenchmarkResult segmentBenchmark({
    required JobRole role,
    required Location location,
    required ExperienceRange experience,
    required CompanySize companySize,
    required double pay,
  }) =>
      MarketBenchmark.resultFor(
        role: role,
        location: location,
        experience: experience,
        companySize: companySize,
        pay: pay,
      );
}
