// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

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

class InvoiceAdapter extends TypeAdapter<_$InvoiceImpl> {
  @override
  final int typeId = 0;

  @override
  _$InvoiceImpl read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return _$InvoiceImpl(
      id: fields[0] as String,
      invoiceNumber: fields[1] as String,
      contractorName: fields[2] as String,
      netAmount: fields[3] as double,
      vatRate: fields[4] as VatRate,
      grossAmount: fields[5] as double,
      attachmentPath: fields[6] as String?,
      createdAt: fields[7] as DateTime,
      updatedAt: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, _$InvoiceImpl obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.invoiceNumber)
      ..writeByte(2)
      ..write(obj.contractorName)
      ..writeByte(3)
      ..write(obj.netAmount)
      ..writeByte(4)
      ..write(obj.vatRate)
      ..writeByte(5)
      ..write(obj.grossAmount)
      ..writeByte(6)
      ..write(obj.attachmentPath)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt);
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

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$InvoiceImpl _$$InvoiceImplFromJson(Map<String, dynamic> json) =>
    _$InvoiceImpl(
      id: json['id'] as String,
      invoiceNumber: json['invoiceNumber'] as String,
      contractorName: json['contractorName'] as String,
      netAmount: (json['netAmount'] as num).toDouble(),
      vatRate: $enumDecode(_$VatRateEnumMap, json['vatRate']),
      grossAmount: (json['grossAmount'] as num).toDouble(),
      attachmentPath: json['attachmentPath'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$InvoiceImplToJson(_$InvoiceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'contractorName': instance.contractorName,
      'netAmount': instance.netAmount,
      'vatRate': _$VatRateEnumMap[instance.vatRate]!,
      'grossAmount': instance.grossAmount,
      'attachmentPath': instance.attachmentPath,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

const _$VatRateEnumMap = {
  VatRate.zero: 'zero',
  VatRate.seven: 'seven',
  VatRate.twentyThree: 'twentyThree',
};
