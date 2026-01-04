// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtEntryAdapter extends TypeAdapter<DebtEntry> {
  @override
  final int typeId = 1;

  @override
  DebtEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtEntry(
      id: fields[0] as int,
      name: fields[1] as String,
      amount: fields[2] as double,
      note: fields[3] as String?,
      date: fields[4] as DateTime,
      paid: fields[5] as bool,
      payments: (fields[6] as List?)?.cast<dynamic>(),
      originalAmount: fields[7] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, DebtEntry obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.note)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.paid)
      ..writeByte(6)
      ..write(obj.payments)
      ..writeByte(7)
      ..write(obj.originalAmount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
