import 'location_point.dart';

class HistoryEntry {
  final String id;
  final String userId;
  final String? label;
  final LocationPoint a;
  final LocationPoint b;
  final double distLinearKm;
  final double distRoadKm;
  final DateTime createdAt;

  HistoryEntry({
    required this.id,
    required this.userId,
    this.label,
    required this.a,
    required this.b,
    required this.distLinearKm,
    required this.distRoadKm,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'label': label,
        'lat_a': a.lat,
        'lng_a': a.lng,
        'lat_b': b.lat,
        'lng_b': b.lng,
        'dist_linear': distLinearKm,
        'dist_road': distRoadKm,
        'created_at': createdAt.toIso8601String(),
      };
}
