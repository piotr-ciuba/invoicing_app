import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'invoice.freezed.dart';
part 'invoice.g.dart';

@HiveType(typeId: 1)
enum VatRate {
  @HiveField(0)
  zero(0.0, '0%'),

  @HiveField(1)
  seven(0.07, '7%'),

  @HiveField(2)
  twentyThree(0.23, '23%');

  const VatRate(this.value, this.label);

  final double value;
  final String label;
}

@freezed
class Invoice with _$Invoice {
  const Invoice._(); // Required for custom methods

  @HiveType(typeId: 0, adapterName: 'InvoiceAdapter')
  const factory Invoice({
    @HiveField(0) required String id,
    @HiveField(1) required String invoiceNumber,
    @HiveField(2) required String contractorName,
    @HiveField(3) required double netAmount,
    @HiveField(4) required VatRate vatRate,
    @HiveField(5) required double grossAmount,
    @HiveField(6) required String attachmentPath,
    @HiveField(7) required DateTime createdAt,
    @HiveField(8) DateTime? updatedAt,
  }) = _Invoice;

  factory Invoice.fromJson(Map<String, dynamic> json) => _$InvoiceFromJson(json);

  static double calculateGross(double net, VatRate vat) {
    return net + (net * vat.value);
  }

  String get displayTitle => '$invoiceNumber - $contractorName';

  bool get wasUpdated => updatedAt != null;
}
