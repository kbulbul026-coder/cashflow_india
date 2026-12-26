enum RatRaceSpaceType {
  opportunity,
  paycheck,
  doodad,
  market,
  charity,
  baby,
  downsized,
}

enum FastTrackSpaceType {
  cashFlowDay,
  business,
  dream,
  taxAudit,
  lawsuit,
  divorce,
}

class FastTrackSpace {
  const FastTrackSpace({
    required this.type,
    this.dreamId,
  });

  final FastTrackSpaceType type;
  final String? dreamId;
}

class BoardLayouts {
  const BoardLayouts._();

  static const int ratRaceLength = 24;
  static const int fastTrackLength = 24;

  static const List<RatRaceSpaceType> ratRaceSpaces = <RatRaceSpaceType>[
    RatRaceSpaceType.opportunity, // 0
    RatRaceSpaceType.doodad, // 1
    RatRaceSpaceType.opportunity, // 2
    RatRaceSpaceType.charity, // 3
    RatRaceSpaceType.opportunity, // 4
    RatRaceSpaceType.paycheck, // 5
    RatRaceSpaceType.opportunity, // 6
    RatRaceSpaceType.market, // 7
    RatRaceSpaceType.opportunity, // 8
    RatRaceSpaceType.doodad, // 9
    RatRaceSpaceType.opportunity, // 10
    RatRaceSpaceType.baby, // 11
    RatRaceSpaceType.opportunity, // 12
    RatRaceSpaceType.paycheck, // 13
    RatRaceSpaceType.opportunity, // 14
    RatRaceSpaceType.market, // 15
    RatRaceSpaceType.opportunity, // 16
    RatRaceSpaceType.doodad, // 17
    RatRaceSpaceType.opportunity, // 18
    RatRaceSpaceType.downsized, // 19
    RatRaceSpaceType.opportunity, // 20
    RatRaceSpaceType.paycheck, // 21
    RatRaceSpaceType.opportunity, // 22
    RatRaceSpaceType.market, // 23
  ];

  static const List<int> ratRacePaycheckIndices = <int>[5, 13, 21];

  static const List<FastTrackSpace> fastTrackSpaces = <FastTrackSpace>[
    FastTrackSpace(type: FastTrackSpaceType.cashFlowDay), // 0
    FastTrackSpace(type: FastTrackSpaceType.business), // 1
    FastTrackSpace(type: FastTrackSpaceType.dream, dreamId: 'goa_villa'), // 2
    FastTrackSpace(type: FastTrackSpaceType.business), // 3
    FastTrackSpace(type: FastTrackSpaceType.taxAudit), // 4
    FastTrackSpace(type: FastTrackSpaceType.business), // 5
    FastTrackSpace(
      type: FastTrackSpaceType.dream,
      dreamId: 'himalayan_resort',
    ), // 6
    FastTrackSpace(type: FastTrackSpaceType.business), // 7
    FastTrackSpace(type: FastTrackSpaceType.cashFlowDay), // 8
    FastTrackSpace(type: FastTrackSpaceType.business), // 9
    FastTrackSpace(
      type: FastTrackSpaceType.dream,
      dreamId: 'startup_incubator',
    ), // 10
    FastTrackSpace(type: FastTrackSpaceType.business), // 11
    FastTrackSpace(type: FastTrackSpaceType.lawsuit), // 12
    FastTrackSpace(type: FastTrackSpaceType.business), // 13
    FastTrackSpace(
      type: FastTrackSpaceType.dream,
      dreamId: 'cricket_academy',
    ), // 14
    FastTrackSpace(type: FastTrackSpaceType.business), // 15
    FastTrackSpace(type: FastTrackSpaceType.cashFlowDay), // 16
    FastTrackSpace(type: FastTrackSpaceType.business), // 17
    FastTrackSpace(
      type: FastTrackSpaceType.dream,
      dreamId: 'world_yacht',
    ), // 18
    FastTrackSpace(type: FastTrackSpaceType.business), // 19
    FastTrackSpace(type: FastTrackSpaceType.divorce), // 20
    FastTrackSpace(type: FastTrackSpaceType.business), // 21
    FastTrackSpace(
      type: FastTrackSpaceType.dream,
      dreamId: 'education_foundation',
    ), // 22
    FastTrackSpace(type: FastTrackSpaceType.business), // 23
  ];

  static const List<int> fastTrackCashFlowDayIndices = <int>[0, 8, 16];
}
