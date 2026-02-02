import 'dart:typed_data';
import 'package:flutter/material.dart';

class MapMarkerData {
  final String id;
  final double latitude;
  final double longitude;
  final String title;
  final Uint8List? iconBytes;

  const MapMarkerData({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.title = '',
    this.iconBytes,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapMarkerData &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => id.hashCode ^ latitude.hashCode ^ longitude.hashCode;
}

class MapPolylineData {
  final String id;
  final List<List<double>> points; // [[lat, lng], ...]
  final Color color;
  final int width;

  const MapPolylineData({
    required this.id,
    required this.points,
    this.color = Colors.blue,
    this.width = 5,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapPolylineData &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
