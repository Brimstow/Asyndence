// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TimerSessionModelAdapter extends TypeAdapter<TimerSessionModel> {
  @override
  final typeId = 2;

  @override
  TimerSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimerSessionModel(
      id: fields[0] as String,
      startTime: fields[1] as DateTime,
      endTime: fields[2] as DateTime?,
      focusDurationSeconds: (fields[3] as num).toInt(),
      breakDurationSeconds: (fields[4] as num).toInt(),
      completedCycles: (fields[5] as num).toInt(),
      outcome: fields[6] as String,
      deviceId: fields[7] as String?,
      synced: fields[8] as bool,
      createdAt: fields[9] as DateTime,
      updatedAt: fields[10] as DateTime,
      serverUpdatedAt: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TimerSessionModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.focusDurationSeconds)
      ..writeByte(4)
      ..write(obj.breakDurationSeconds)
      ..writeByte(5)
      ..write(obj.completedCycles)
      ..writeByte(6)
      ..write(obj.outcome)
      ..writeByte(7)
      ..write(obj.deviceId)
      ..writeByte(8)
      ..write(obj.synced)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.updatedAt)
      ..writeByte(11)
      ..write(obj.serverUpdatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimerSessionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
