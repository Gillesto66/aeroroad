import 'package:flutter/material.dart';
import '../models/location_point.dart';
import '../services/geocoding_service.dart';

class SearchBarWidget extends StatefulWidget {
  final void Function(LocationPoint) onSelected;
  SearchBarWidget({required this.onSelected});

  @override
  _SearchBarWidgetState createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final _controller = TextEditingController();
  final _geo = GeocodingService();
  List<LocationPoint> _results = [];

  void _search(String q) async {
    if (q.isEmpty) return;
    final res = await _geo.search(q);
    setState(() => _results = res);
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: 'Où allons-nous ?',
          prefixIcon: Icon(Icons.search, color: Colors.blueAccent),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 15),
        ),
        onSubmitted: _search,
      ),
      if (_results.isNotEmpty)
        Container(height: 120, child: ListView.builder(itemCount: _results.length, itemBuilder: (c, i) {
          final r = _results[i];
          return ListTile(title: Text(r.label ?? '${r.lat},${r.lng}'), onTap: () { widget.onSelected(r); setState(() => _results = []); });
        }))
    ]);
  }
}
