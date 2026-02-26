import 'package:flutter/material.dart';

class DistanceCard extends StatelessWidget {
  final String title;
  final double distanceKm;
  final IconData icon;

  DistanceCard(
      {required this.title,
      required this.distanceKm,
      this.icon = Icons.straighten});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
              backgroundColor: Color(0xFF1A237E).withOpacity(0.1),
              child: Icon(icon, color: Color(0xFF1A237E))),
          SizedBox(width: 15),
          Expanded(
              child: Text(title,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]))),
          Text('${distanceKm.toStringAsFixed(2)}',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E))),
          Text(' km', style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
