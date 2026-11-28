// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MoodAdapter extends TypeAdapter<Mood> {
  @override
  final typeId = 0;

  @override
  Mood read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return Mood.happy;
      case 1:
        return Mood.calm;
      case 2:
        return Mood.okay;
      case 3:
        return Mood.anxious;
      case 4:
        return Mood.sad;
      case 5:
        return Mood.overwhelmed;
      default:
        return Mood.happy;
    }
  }

  @override
  void write(BinaryWriter writer, Mood obj) {
    switch (obj) {
      case Mood.happy:
        writer.writeByte(0);
      case Mood.calm:
        writer.writeByte(1);
      case Mood.okay:
        writer.writeByte(2);
      case Mood.anxious:
        writer.writeByte(3);
      case Mood.sad:
        writer.writeByte(4);
      case Mood.overwhelmed:
        writer.writeByte(5);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoodAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
