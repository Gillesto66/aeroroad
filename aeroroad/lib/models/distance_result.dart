class DistanceResult {
  final double distLinearKm;
  final double distRoadKm;
  final double? durationMinutes;

  DistanceResult({required this.distLinearKm, required this.distRoadKm, this.durationMinutes});

  Map<String, dynamic> toJson() => {
        'distLinearKm': distLinearKm,
        'distRoadKm': distRoadKm,
        'durationMinutes': durationMinutes
      };
}
