// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BiometricSessionModelAdapter extends TypeAdapter<BiometricSessionModel> {
  @override
  final typeId = 1;

  @override
  BiometricSessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BiometricSessionModel(
      id: fields[0] as String,
      timerSessionId: fields[1] as String,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime?,
      readingCount: (fields[4] as num).toInt(),
      deviceId: fields[5] as String?,
      synced: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      updatedAt: fields[8] as DateTime,
      avgRmssd: (fields[9] as num?)?.toDouble(),
      avgSdnn: (fields[10] as num?)?.toDouble(),
      avgPnn50: (fields[11] as num?)?.toDouble(),
      avgMeanHr: (fields[12] as num?)?.toDouble(),
      avgCalculatedAt: fields[13] as DateTime?,
      baselineRmssd: (fields[14] as num?)?.toDouble(),
      baselineSdnn: (fields[15] as num?)?.toDouble(),
      baselineCalculatedAt: fields[16] as DateTime?,
      finalRmssd: (fields[17] as num?)?.toDouble(),
      finalSdnn: (fields[18] as num?)?.toDouble(),
      finalCalculatedAt: fields[19] as DateTime?,
      intensityLevel: fields[20] as String?,
      serverUpdatedAt: fields[21] as DateTime?,
      syncedAt: fields[22] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, BiometricSessionModel obj) {
    writer
      ..writeByte(23)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timerSessionId)
      ..writeByte(2)
      ..write(obj.startTime)
      ..writeByte(3)
      ..write(obj.endTime)
      ..writeByte(4)
      ..write(obj.readingCount)
      ..writeByte(5)
      ..write(obj.deviceId)
      ..writeByte(6)
      ..write(obj.synced)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.avgRmssd)
      ..writeByte(10)
      ..write(obj.avgSdnn)
      ..writeByte(11)
      ..write(obj.avgPnn50)
      ..writeByte(12)
      ..write(obj.avgMeanHr)
      ..writeByte(13)
      ..write(obj.avgCalculatedAt)
      ..writeByte(14)
      ..write(obj.baselineRmssd)
      ..writeByte(15)
      ..write(obj.baselineSdnn)
      ..writeByte(16)
      ..write(obj.baselineCalculatedAt)
      ..writeByte(17)
      ..write(obj.finalRmssd)
      ..writeByte(18)
      ..write(obj.finalSdnn)
      ..writeByte(19)
      ..write(obj.finalCalculatedAt)
      ..writeByte(20)
      ..write(obj.intensityLevel)
      ..writeByte(21)
      ..write(obj.serverUpdatedAt)
      ..writeByte(22)
      ..write(obj.syncedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiometricSessionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
