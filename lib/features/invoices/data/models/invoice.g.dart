// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvoiceAdapter extends TypeAdapter<Invoice> {
  @override
  final int typeId = 0;

  @override
  Invoice read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Invoice();
  }

  @override
  void write(BinaryWriter writer, Invoice obj) {
    writer.writeByte(0);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class VatRateAdapter extends TypeAdapter<VatRate> {
  @override
  final int typeId = 1;

  @override
  VatRate read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return VatRate.zero;
      case 1:
        return VatRate.seven;
      case 2:
        return VatRate.twentyThree;
      default:
        return VatRate.zero;
    }
  }

  @override
  void write(BinaryWriter writer, VatRate obj) {
    switch (obj) {
      case VatRate.zero:
        writer.writeByte(0);
        break;
      case VatRate.seven:
        writer.writeByte(1);
        break;
      case VatRate.twentyThree:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VatRateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
