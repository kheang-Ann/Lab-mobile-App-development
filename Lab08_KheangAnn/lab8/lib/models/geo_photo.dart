// lib/models/geo_photo.dart
import 'package:hive/hive.dart';

part 'geo_photo.g.dart';

/// Hive model for a geo-tagged photo (Exercise 5)
@HiveType(typeId: 0)
class GeoPhoto extends HiveObject {
  @HiveField(0)
  final String imagePath;

  @HiveField(1)
  final double latitude;

  @HiveField(2)
  final double longitude;

  @HiveField(3)
  final DateTime capturedAt;

  GeoPhoto({
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
  });
}
