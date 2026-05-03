// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_record.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SyncRecordAdapter extends TypeAdapter<SyncRecord> {
  @override
  final typeId = 3;

  @override
  SyncRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncRecord(
      id: fields[0] as String,
      tableName: fields[1] as String,
      recordId: fields[2] as String,
      payload: fields[3] as String,
      status: fields[4] == null ? 'pending' : fields[4] as String,
      retryCount: fields[5] == null ? 0 : (fields[5] as num).toInt(),
      lastAttempt: fields[6] as DateTime?,
      createdAt: fields[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SyncRecord obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.tableName)
      ..writeByte(2)
      ..write(obj.recordId)
      ..writeByte(3)
      ..write(obj.payload)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.retryCount)
      ..writeByte(6)
      ..write(obj.lastAttempt)
      ..writeByte(7)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
