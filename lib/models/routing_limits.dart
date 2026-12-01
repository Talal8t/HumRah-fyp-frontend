class RoutingLimits {
  final double defaultDriverDetourKm;
  final double maximumDriverDetourKm;

  final double riderLocationFlexibilityMeters;
  final double maximumRiderLocationFlexibilityMeters;

  final double stopoverCorridorKm;
  final double maximumStopoverCorridorKm;

  final double maximumPlannedExtraPercent;
  final double maximumPlannedExtraKm;

  const RoutingLimits({
    required this.defaultDriverDetourKm,
    required this.maximumDriverDetourKm,
    required this.riderLocationFlexibilityMeters,
    required this.maximumRiderLocationFlexibilityMeters,
    required this.stopoverCorridorKm,
    required this.maximumStopoverCorridorKm,
    required this.maximumPlannedExtraPercent,
    required this.maximumPlannedExtraKm,
  });

  // Backend JSON ko Dart model mein convert karo
  factory RoutingLimits.fromJson(Map<String, dynamic> json) {
    return RoutingLimits(
      defaultDriverDetourKm: (json['defaultDriverDetourKm'] as num).toDouble(),

      maximumDriverDetourKm: (json['maximumDriverDetourKm'] as num).toDouble(),

      riderLocationFlexibilityMeters:
          (json['riderLocationFlexibilityMeters'] as num).toDouble(),

      maximumRiderLocationFlexibilityMeters:
          (json['maximumRiderLocationFlexibilityMeters'] as num).toDouble(),

      stopoverCorridorKm: (json['stopoverCorridorKm'] as num).toDouble(),

      maximumStopoverCorridorKm: (json['maximumStopoverCorridorKm'] as num)
          .toDouble(),

      maximumPlannedExtraPercent: (json['maximumPlannedExtraPercent'] as num)
          .toDouble(),

      maximumPlannedExtraKm: (json['maximumPlannedExtraKm'] as num).toDouble(),
    );
  }
}
