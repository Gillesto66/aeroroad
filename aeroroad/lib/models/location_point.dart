class LocationPoint {
  final double lat;
  final double lng;
  final String? label;

  LocationPoint({required this.lat, required this.lng, this.label});

  factory LocationPoint.fromJson(Map<String, dynamic> json) => LocationPoint(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      label: json['label']);

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng, 'label': label};
}
