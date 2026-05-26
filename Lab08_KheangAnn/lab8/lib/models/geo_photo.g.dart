// GENERATED CODE - DO NOT MODIFY BY HAND
// Manually written adapter (replaces build_runner output for lab purposes)

part of 'geo_photo.dart';

class GeoPhotoAdapter extends TypeAdapter<GeoPhoto> {
  @override
  final int typeId = 0;

  @override
  GeoPhoto read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GeoPhoto(
      imagePath: fields[0] as String,
      latitude: fields[1] as double,
      longitude: fields[2] as double,
      capturedAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, GeoPhoto obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.imagePath)
      ..writeByte(1)
      ..write(obj.latitude)
      ..writeByte(2)
      ..write(obj.longitude)
      ..writeByte(3)
      ..write(obj.capturedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GeoPhotoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
