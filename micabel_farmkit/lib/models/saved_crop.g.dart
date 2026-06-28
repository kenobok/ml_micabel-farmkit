// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_crop.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedCropAdapter extends TypeAdapter<SavedCrop> {
  @override
  final int typeId = 1;

  @override
  SavedCrop read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedCrop(
      cropId: fields[0] as String,
      region: fields[1] as String,
      plantingMonth: fields[2] as int,
      plantingYear: fields[3] as int,
      savedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SavedCrop obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.cropId)
      ..writeByte(1)
      ..write(obj.region)
      ..writeByte(2)
      ..write(obj.plantingMonth)
      ..writeByte(3)
      ..write(obj.plantingYear)
      ..writeByte(4)
      ..write(obj.savedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedCropAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
