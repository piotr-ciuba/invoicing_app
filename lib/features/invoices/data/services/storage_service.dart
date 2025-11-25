import 'package:hive/hive.dart';
import '../models/invoice.dart';

class StorageService {
  static const String _boxName = 'invoices';
  Box<Invoice>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<Invoice>(_boxName);
  }

  Box<Invoice> get _invoicesBox {
    if (_box == null || !_box!.isOpen) {
      throw StateError('StorageService not initialized. Call init() first.');
    }
    return _box!;
  }

  Future<List<Invoice>> getAllInvoices() async {
    final invoices = _invoicesBox.values.toList();
    invoices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return invoices;
  }

  Future<Invoice?> getInvoice(String id) async {
    return _invoicesBox.get(id);
  }

  Future<void> saveInvoice(Invoice invoice) async {
    await _invoicesBox.put(invoice.id, invoice);
  }

  Future<void> updateInvoice(Invoice invoice) async {
    if (!_invoicesBox.containsKey(invoice.id)) {
      throw ArgumentError('Invoice with id ${invoice.id} does not exist');
    }

    await _invoicesBox.put(invoice.id, invoice);
  }

  Future<void> deleteInvoice(String id) async {
    await _invoicesBox.delete(id);
  }

  bool invoiceExists(String id) {
    return _invoicesBox.containsKey(id);
  }

  int get invoiceCount => _invoicesBox.length;

  Future<void> clearAll() async {
    await _invoicesBox.clear();
  }

  Future<void> close() async {
    await _box?.close();
  }
}
