// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'echo.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EchoAdapter extends TypeAdapter<Echo> {
  @override
  final typeId = 2;

  @override
  Echo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Echo(
      id: fields[0] as String,
      name: fields[1] as String,
      isAnon: fields[2] as bool,
      title: fields[3] as String,
      mood: fields[4] as Mood,
      durationSeconds: (fields[5] as num).toInt(),
      timeAgo: fields[8] as String,
      relatableCount: fields[9] == null ? 0 : (fields[9] as num).toInt(),
      audioPath: fields[6] as String?,
      waveformBars: (fields[7] as List?)?.cast<double>(),
      isMine: fields[10] == null ? false : fields[10] as bool,
      isReacted: fields[11] == null ? false : fields[11] as bool,
      isSaved: fields[12] == null ? false : fields[12] as bool,
      isBlocked: fields[13] == null ? false : fields[13] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Echo obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isAnon)
      ..writeByte(3)
      ..write(obj.title)
      ..writeByte(4)
      ..write(obj.mood)
      ..writeByte(5)
      ..write(obj.durationSeconds)
      ..writeByte(6)
      ..write(obj.audioPath)
      ..writeByte(7)
      ..write(obj.waveformBars)
      ..writeByte(8)
      ..write(obj.timeAgo)
      ..writeByte(9)
      ..write(obj.relatableCount)
      ..writeByte(10)
      ..write(obj.isMine)
      ..writeByte(11)
      ..write(obj.isReacted)
      ..writeByte(12)
      ..write(obj.isSaved)
      ..writeByte(13)
      ..write(obj.isBlocked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EchoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
