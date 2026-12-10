// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  @override
  Habit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      name: fields[1] as String,
      periodType: fields[2] as PeriodType,
      intervalHours: fields[3] as int?,
      weeklyDays: (fields[4] as List).cast<int>(),
      startDate: fields[5] as DateTime,
      reminderTime: fields[6] as DateTime?,
      streakCount: fields[7] as int,
      bestStreak: fields[8] as int,
      completionDates: (fields[9] as List).cast<DateTime>(),
      isActive: fields[10] as bool,
      deletedAt: fields[11] as DateTime?,
      smartReminderEnabled: fields[12] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.periodType)
      ..writeByte(3)
      ..write(obj.intervalHours)
      ..writeByte(4)
      ..write(obj.weeklyDays)
      ..writeByte(5)
      ..write(obj.startDate)
      ..writeByte(6)
      ..write(obj.reminderTime)
      ..writeByte(7)
      ..write(obj.streakCount)
      ..writeByte(8)
      ..write(obj.bestStreak)
      ..writeByte(9)
      ..write(obj.completionDates)
      ..writeByte(10)
      ..write(obj.isActive)
      ..writeByte(11)
      ..write(obj.deletedAt)
      ..writeByte(12)
      ..write(obj.smartReminderEnabled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
