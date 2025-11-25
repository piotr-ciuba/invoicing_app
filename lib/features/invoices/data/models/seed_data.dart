import 'package:uuid/uuid.dart';
import '../models/invoice.dart';

/// Sample invoices for testing and demonstration
class SeedData {
  static const _uuid = Uuid();

  /// Get list of sample invoices
  static List<Invoice> getSampleInvoices() {
    final now = DateTime.now();

    return [
      Invoice(
        id: _uuid.v4(),
        invoiceNumber: 'FV/2025/001',
        contractorName: 'ABC Sp. z o.o.',
        netAmount: 1500.00,
        vatRate: VatRate.twentyThree,
        grossAmount: Invoice.calculateGross(1500.00, VatRate.twentyThree),
        attachmentPath: null,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Invoice(
        id: _uuid.v4(),
        invoiceNumber: 'FV/2025/002',
        contractorName: 'XYZ Software House',
        netAmount: 3200.50,
        vatRate: VatRate.twentyThree,
        grossAmount: Invoice.calculateGross(3200.50, VatRate.twentyThree),
        attachmentPath: null,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Invoice(
        id: _uuid.v4(),
        invoiceNumber: 'FV/2025/003',
        contractorName: 'Tech Solutions Polska',
        netAmount: 850.00,
        vatRate: VatRate.seven,
        grossAmount: Invoice.calculateGross(850.00, VatRate.seven),
        attachmentPath: null,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Invoice(
        id: _uuid.v4(),
        invoiceNumber: 'FV/2025/004',
        contractorName: 'Digital Marketing Agency',
        netAmount: 2100.00,
        vatRate: VatRate.twentyThree,
        grossAmount: Invoice.calculateGross(2100.00, VatRate.twentyThree),
        attachmentPath: null,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Invoice(
        id: _uuid.v4(),
        invoiceNumber: 'FV/2025/005',
        contractorName: 'Consulting Experts S.A.',
        netAmount: 5500.00,
        vatRate: VatRate.zero,
        grossAmount: Invoice.calculateGross(5500.00, VatRate.zero),
        attachmentPath: null,
        createdAt: now,
      ),
    ];
  }
}
