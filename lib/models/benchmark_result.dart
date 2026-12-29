import 'negotiation_tip.dart';
import 'parsing.dart';
import 'salary_entry.dart';
import 'salary_range.dart';

/// Where an entry sits relative to the market median.
enum BenchmarkPosition {
  belowMarket,
  competitive,
  aboveMarket;

  static BenchmarkPosition fromDifferencePercent(double percent) {
    if (percent < -10) return BenchmarkPosition.belowMarket;
    if (percent > 10) return BenchmarkPosition.aboveMarket;
    return BenchmarkPosition.competitive;
  }

  String get label {
    switch (this) {
      case BenchmarkPosition.belowMarket:
        return 'Below market';
      case BenchmarkPosition.competitive:
        return 'Competitive';
      case BenchmarkPosition.aboveMarket:
        return 'Above market';
    }
  }
}

/// Outcome of comparing a [SalaryEntry] against a market [SalaryRange].
class BenchmarkResult {
  const BenchmarkResult({
    this.entry = const SalaryEntry.empty(),
    this.range = const SalaryRange.empty(),
    this.percentile = 50.0,
    this.sampleSize = 0,
    this.generatedAt,
    this.tips = const <NegotiationTip>[],
  });

  const factory BenchmarkResult.empty() = BenchmarkResult;

  factory BenchmarkResult.fromJson(Map<String, dynamic>? json) {
    final data = parseMap(json);
    final entry = SalaryEntry.fromJson(parseMap(data['entry']));
    final range = SalaryRange.fromJson(parseMap(data['range']));
    final percentile =
        parseDouble(data['percentile'], 50.0).clamp(0.0, 100.0).toDouble();
    final sampleSize =
        parseInt(data['sampleSize'], range.sampleSize).clamp(0, 100000000);
    final tips = parseMapList(data['tips'])
        .map(NegotiationTip.fromJson)
        .where((NegotiationTip tip) => !tip.isEmpty)
        .toList(growable: false);

    return BenchmarkResult(
      entry: entry,
      range: range,
      percentile: percentile,
      sampleSize: sampleSize,
      generatedAt: parseDateTime(data['generatedAt']),
      tips: tips,
    );
  }

  final SalaryEntry entry;
  final SalaryRange range;
  final double percentile;
  final int sampleSize;
  final DateTime? generatedAt;
  final List<NegotiationTip> tips;

  double get marketMedian => range.median;

  double get differenceFromMedian =>
      entry.totalCompensation - range.median;

  double get differencePercent => range.median > 0
      ? (differenceFromMedian / range.median) * 100
      : 0.0;

  BenchmarkPosition get position =>
      BenchmarkPosition.fromDifferencePercent(differencePercent);

  String get confidence {
    if (sampleSize >= 100) return 'high';
    if (sampleSize >= 25) return 'medium';
    return 'low';
  }

  List<NegotiationTip> tipsForRole() => tips
      .where((NegotiationTip tip) => tip.appliesTo(entry.role.title))
      .toList(growable: false)
    ..sort((NegotiationTip a, NegotiationTip b) => b.priority.compareTo(a.priority));

  Map<String, dynamic> toJson() => <String, dynamic>{
        'entry': entry.toJson(),
        'range': range.toJson(),
        'percentile': percentile,
        'sampleSize': sampleSize,
        'generatedAt': generatedAt?.toIso8601String(),
        'tips': tips.map((NegotiationTip tip) => tip.toJson()).toList(),
      };

  BenchmarkResult copyWith({
    SalaryEntry? entry,
    SalaryRange? range,
    double? percentile,
    int? sampleSize,
    DateTime? generatedAt,
    List<NegotiationTip>? tips,
    bool clearGeneratedAt = false,
  }) {
    return BenchmarkResult(
      entry: entry ?? this.entry,
      range: range ?? this.range,
      percentile: (percentile ?? this.percentile).clamp(0.0, 100.0).toDouble(),
      sampleSize: (sampleSize ?? this.sampleSize).clamp(0, 100000000),
      generatedAt: clearGeneratedAt ? null : (generatedAt ?? this.generatedAt),
      tips: tips ?? this.tips,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BenchmarkResult &&
          entry == other.entry &&
          range == other.range &&
          percentile == other.percentile &&
          sampleSize == other.sampleSize &&
          generatedAt == other.generatedAt &&
          _sameTips(tips, other.tips);

  @override
  int get hashCode => Object.hash(
        entry,
        range,
        percentile,
        sampleSize,
        generatedAt,
        Object.hashAll(tips),
      );

  @override
  String toString() =>
      'BenchmarkResult(${position.label}, percentile $percentile, $sampleSize samples)';

  static bool _sameTips(List<NegotiationTip> a, List<NegotiationTip> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
