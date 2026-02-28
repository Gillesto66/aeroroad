import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/location_point.dart';

class MapWidget extends StatefulWidget {
  final LocationPoint? pointA;
  final LocationPoint? pointB;
  final LocationPoint? userLocation;
  final Function(LocationPoint) onTap;

  MapWidget(
      {Key? key,
      this.pointA,
      this.pointB,
      this.userLocation,
      required this.onTap})
      : super(key: key);

  @override
  MapWidgetState createState() => MapWidgetState();
}

class MapWidgetState extends State<MapWidget> {
  final MapController _mapCtrl = MapController();

  @override
  void didUpdateWidget(covariant MapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si la position utilisateur est fournie, centrer dessus
    if (widget.userLocation != null &&
        (oldWidget.userLocation == null ||
            oldWidget.userLocation!.lat != widget.userLocation!.lat ||
            oldWidget.userLocation!.lng != widget.userLocation!.lng)) {
      _mapCtrl.move(
          LatLng(widget.userLocation!.lat, widget.userLocation!.lng), 14.0);
    }
  }

  // Méthode publique pour recentrer la carte depuis l'extérieur
  void centerOn(LocationPoint lp, {double zoom = 14.0}) {
    _mapCtrl.move(LatLng(lp.lat, lp.lng), zoom);
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.pointA != null
        ? LatLng(widget.pointA!.lat, widget.pointA!.lng)
        : (widget.userLocation != null
            ? LatLng(widget.userLocation!.lat, widget.userLocation!.lng)
            : LatLng(48.8566, 2.3522));
    return FlutterMap(
      mapController: _mapCtrl,
      options: MapOptions(
        // Utiliser `initialCenter` et `initialZoom` (non dépréciés depuis flutter_map v6)
        initialCenter: center,
        initialZoom: 13.0,
        onTap: (tapPos, latlng) {
          widget.onTap(LocationPoint(
              lat: latlng.latitude,
              lng: latlng.longitude,
              label: 'Point sélectionné'));
        },
      ),
      children: [
        // Use single OSM host (avoid subdomains) and provide a User-Agent header
        // to comply with OSM tile usage policy; for heavy usage use a proper
        // tile provider (MapTiler/Mapbox) or your own tile server.
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          tileProvider: NetworkTileProvider(
            headers: {'User-Agent': 'AeroRoad/1.0 (medenougilles@gmail.com)'})),
        if (widget.userLocation != null)
          MarkerLayer(markers: [
            Marker(
                point:
                    LatLng(widget.userLocation!.lat, widget.userLocation!.lng),
                width: 28,
                height: 28,
                child: Icon(Icons.my_location, color: Colors.teal))
          ]),
        if (widget.pointA != null)
          MarkerLayer(markers: [
            Marker(
                point: LatLng(widget.pointA!.lat, widget.pointA!.lng),
                width: 40,
                height: 40, // note: `child` utilisé avec flutter_map v6
                child: Icon(Icons.location_on, color: Colors.blue))
          ]),
        if (widget.pointB != null)
          MarkerLayer(markers: [
            Marker(
                point: LatLng(widget.pointB!.lat, widget.pointB!.lng),
                width: 40,
                height: 40,
                child: Icon(Icons.place, color: Colors.red))
          ]),
      ],
    );
  }
}
