// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SaleEntryAdapter extends TypeAdapter<SaleEntry> {
  @override
  final int typeId = 0;

  @override
  SaleEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaleEntry(
      id: fields[0] as int,
      productName: fields[1] as String,
      quantity: fields[2] as double,
      sellingPrice: fields[3] as double,
      costPrice: fields[4] as double,
      date: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SaleEntry obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.sellingPrice)
      ..writeByte(4)
      ..write(obj.costPrice)
      ..writeByte(5)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
