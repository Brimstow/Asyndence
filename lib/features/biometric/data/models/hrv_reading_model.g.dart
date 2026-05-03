// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hrv_reading_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HrvReadingModelAdapter extends TypeAdapter<HrvReadingModel> {
  @override
  final typeId = 0;

  @override
  HrvReadingModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HrvReadingModel(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      rmssd: (fields[2] as num?)?.toDouble(),
      sdnn: (fields[3] as num?)?.toDouble(),
      pnn50: (fields[4] as num?)?.toDouble(),
      meanHr: (fields[5] as num?)?.toDouble(),
      lfPower: (fields[6] as num?)?.toDouble(),
      hfPower: (fields[7] as num?)?.toDouble(),
      lfHfRatio: (fields[8] as num?)?.toDouble(),
      totalPower: (fields[9] as num?)?.toDouble(),
      rrCount: (fields[10] as num?)?.toInt(),
      calculatedAt: fields[11] as DateTime,
      sessionId: fields[12] as String?,
      deviceId: fields[13] as String?,
      synced: fields[14] as bool,
      createdAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime,
      dataSource: fields[17] == null ? 'unknown' : fields[17] as String,
      serverUpdatedAt: fields[18] as DateTime?,
      syncedAt: fields[19] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, HrvReadingModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.rmssd)
      ..writeByte(3)
      ..write(obj.sdnn)
      ..writeByte(4)
      ..write(obj.pnn50)
      ..writeByte(5)
      ..write(obj.meanHr)
      ..writeByte(6)
      ..write(obj.lfPower)
      ..writeByte(7)
      ..write(obj.hfPower)
      ..writeByte(8)
      ..write(obj.lfHfRatio)
      ..writeByte(9)
      ..write(obj.totalPower)
      ..writeByte(10)
      ..write(obj.rrCount)
      ..writeByte(11)
      ..write(obj.calculatedAt)
      ..writeByte(12)
      ..write(obj.sessionId)
      ..writeByte(13)
      ..write(obj.deviceId)
      ..writeByte(14)
      ..write(obj.synced)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.updatedAt)
      ..writeByte(17)
      ..write(obj.dataSource)
      ..writeByte(18)
      ..write(obj.serverUpdatedAt)
      ..writeByte(19)
      ..write(obj.syncedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HrvReadingModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
