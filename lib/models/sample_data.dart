/// Deterministic sample objects for previews, tests and offline demonstrations.
/// All figures are illustrative, not real market data.
library;

import 'benchmark_result.dart';
import 'company_size.dart';
import 'experience_range.dart';
import 'job_role.dart';
import 'location.dart';
import 'negotiation_tip.dart';
import 'salary_entry.dart';
import 'salary_range.dart';

final DateTime sampleGeneratedAt = DateTime.utc(2026, 12, 29);

const JobRole sampleFlutterRole = JobRole(
  id: 'role-flutter',
  title: 'Flutter Developer',
  family: 'Engineering',
  level: 'Mid',
  description: 'Builds cross-platform mobile apps with Dart and Flutter.',
);

const JobRole sampleBackendRole = JobRole(
  id: 'role-backend',
  title: 'Senior Backend Engineer',
  family: 'Engineering',
  level: 'Senior',
  description: 'Designs and operates APIs, data stores and distributed services.',
);

const JobRole sampleDesignerRole = JobRole(
  id: 'role-designer',
  title: 'Product Designer',
  family: 'Design',
  level: 'Mid',
  description: 'Owns user research, interaction design and design systems.',
);

const List<JobRole> sampleJobRoles = <JobRole>[
  sampleFlutterRole,
  sampleBackendRole,
  sampleDesignerRole,
];

const Location sampleBengaluru = Location(
  id: 'loc-bengaluru',
  city: 'Bengaluru',
  country: 'India',
  region: 'Asia-Pacific',
  costOfLivingIndex: 0.62,
  remoteFriendly: true,
);

const Location sampleLondon = Location(
  id: 'loc-london',
  city: 'London',
  country: 'United Kingdom',
  region: 'Europe',
  costOfLivingIndex: 1.45,
  remoteFriendly: true,
);

const Location sampleRemoteGlobal = Location(
  id: 'loc-remote',
  city: 'Remote',
  country: 'Global',
  region: 'Global',
  costOfLivingIndex: 1.0,
  remoteFriendly: true,
);

const List<Location> sampleLocations = <Location>[
  sampleBengaluru,
  sampleLondon,
  sampleRemoteGlobal,
];

const ExperienceRange sampleEntryExperience =
    ExperienceRange(minYears: 0, maxYears: 2, label: '0–2 years');
const ExperienceRange sampleMidExperience =
    ExperienceRange(minYears: 3, maxYears: 5, label: '3–5 years');
const ExperienceRange sampleSeniorExperience =
    ExperienceRange(minYears: 6, maxYears: 10, label: '6–10 years');
const ExperienceRange sampleLeadExperience =
    ExperienceRange(minYears: 11, maxYears: 30, label: '11+ years');

const List<ExperienceRange> sampleExperienceRanges = <ExperienceRange>[
  sampleEntryExperience,
  sampleMidExperience,
  sampleSeniorExperience,
  sampleLeadExperience,
];

const CompanySize sampleStartup = CompanySize(
  id: 'size-startup',
  label: 'Startup (1–50)',
  minEmployees: 1,
  maxEmployees: 50,
);
const CompanySize sampleMidSize = CompanySize(
  id: 'size-mid',
  label: 'Mid-size (51–500)',
  minEmployees: 51,
  maxEmployees: 500,
);
const CompanySize sampleLarge = CompanySize(
  id: 'size-large',
  label: 'Large (501–5,000)',
  minEmployees: 501,
  maxEmployees: 5000,
);
const CompanySize sampleEnterprise = CompanySize(
  id: 'size-enterprise',
  label: 'Enterprise (5,000+)',
  minEmployees: 5001,
  maxEmployees: 1000000,
);

const List<CompanySize> sampleCompanySizes = <CompanySize>[
  sampleStartup,
  sampleMidSize,
  sampleLarge,
  sampleEnterprise,
];

const SalaryRange sampleInrRange = SalaryRange(
  min: 1200000.0,
  max: 2200000.0,
  median: 1650000.0,
  currency: 'INR',
  period: SalaryPeriod.yearly,
  sampleSize: 148,
);

const SalaryRange sampleUsdRange = SalaryRange(
  min: 115000.0,
  max: 185000.0,
  median: 148000.0,
  currency: 'USD',
  period: SalaryPeriod.yearly,
  sampleSize: 84,
);

const List<SalaryRange> sampleSalaryRanges = <SalaryRange>[
  sampleInrRange,
  sampleUsdRange,
];

const SalaryEntry sampleFlutterEntry = SalaryEntry(
  id: 'entry-001',
  role: sampleFlutterRole,
  location: sampleBengaluru,
  experience: sampleMidExperience,
  companySize: sampleLarge,
  baseSalary: 1520000.0,
  bonus: 120000.0,
  equity: 0.0,
  currency: 'INR',
  period: SalaryPeriod.yearly,
  notes: 'Annual base plus performance bonus.',
);

const SalaryEntry sampleBackendEntry = SalaryEntry(
  id: 'entry-002',
  role: sampleBackendRole,
  location: sampleRemoteGlobal,
  experience: sampleSeniorExperience,
  companySize: sampleEnterprise,
  baseSalary: 160000.0,
  bonus: 18000.0,
  equity: 25000.0,
  currency: 'USD',
  period: SalaryPeriod.yearly,
  notes: 'Includes annual equity grant.',
);

const List<SalaryEntry> sampleSalaryEntries = <SalaryEntry>[
  sampleFlutterEntry,
  sampleBackendEntry,
];

const NegotiationTip sampleMarketDataTip = NegotiationTip(
  id: 'tip-market-data',
  title: 'Anchor on the market median',
  description:
      'Use the benchmark range for your role, location and experience as the starting point for the conversation.',
  category: 'research',
  priority: 5,
  suggestedScript:
      'Based on current market data for this role, the median is around the figure I have in mind.',
  applicableRoles: <String>['Engineer', 'Developer', 'Designer'],
);

const NegotiationTip sampleTotalCompTip = NegotiationTip(
  id: 'tip-total-comp',
  title: 'Discuss total compensation',
  description:
      'If base pay is capped, explore bonus, equity, learning budget or flexible work arrangements.',
  category: 'compensation',
  priority: 4,
  suggestedScript:
      'If base is fixed, can we look at the bonus target or an equity refresh?',
  applicableRoles: <String>[],
);

const NegotiationTip sampleTimingTip = NegotiationTip(
  id: 'tip-timing',
  title: 'Time the ask around a milestone',
  description:
      'Raise compensation after a measurable win, a promotion scope change, or during a scheduled review cycle.',
  category: 'timing',
  priority: 3,
  suggestedScript:
      'Now that I have shipped the milestone, could we review my compensation band?',
  applicableRoles: <String>[],
);

const List<NegotiationTip> sampleNegotiationTips = <NegotiationTip>[
  sampleMarketDataTip,
  sampleTotalCompTip,
  sampleTimingTip,
];

BenchmarkResult buildSampleBenchmarkResult() {
  return BenchmarkResult(
    entry: sampleFlutterEntry.copyWith(recordedAt: sampleGeneratedAt),
    range: sampleInrRange.copyWith(updatedAt: sampleGeneratedAt),
    percentile: 38.0,
    sampleSize: 148,
    generatedAt: sampleGeneratedAt,
    tips: sampleNegotiationTips,
  );
}

final BenchmarkResult sampleBenchmarkResult = buildSampleBenchmarkResult();
