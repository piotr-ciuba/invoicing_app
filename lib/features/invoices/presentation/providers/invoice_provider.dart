import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';
import 'package:invoicing_app/features/invoices/data/services/storage_service.dart';
import 'package:invoicing_app/features/invoices/data/services/file_service.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/service_providers.dart';

class InvoiceNotifier extends AsyncNotifier<List<Invoice>> {
  late StorageService _storage;
  late FileService _fileService;

  @override
  Future<List<Invoice>> build() async {
    _storage = ref.watch(storageServiceProvider);
    _fileService = ref.watch(fileServiceProvider);
    return await _storage.getAllInvoices();
  }

  Future<void> loadInvoices() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> addInvoice(Invoice invoice, String? pickedFilePath) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      Invoice invoiceToSave;

      if (pickedFilePath != null) {
        final permanentPath = await _fileService.copyToAppDirectory(
          pickedFilePath,
        );
        invoiceToSave = invoice.copyWith(attachmentPath: permanentPath);
      } else {
        invoiceToSave = invoice;
      }

      await _storage.saveInvoice(invoiceToSave);
      return await _storage.getAllInvoices();
    });
  }

  Future<void> updateInvoice(
    Invoice invoice, {
    String? newFilePath,
    bool deleteAttachment = false,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      Invoice invoiceToSave = invoice;

      if (deleteAttachment && newFilePath == null) {
        final oldPath = invoice.attachmentPath;
        if (oldPath != null) {
          await _fileService.deleteFile(oldPath);
        }
        invoiceToSave = invoice.copyWith(
          attachmentPath: null,
          updatedAt: DateTime.now(),
        );
      } else if (newFilePath != null) {
        final oldPath = invoice.attachmentPath;
        if (oldPath != null) {
          await _fileService.deleteFile(oldPath);
        }
        final permanentPath = await _fileService.copyToAppDirectory(
          newFilePath,
        );
        invoiceToSave = invoice.copyWith(
          attachmentPath: permanentPath,
          updatedAt: DateTime.now(),
        );
      } else {
        invoiceToSave = invoice.copyWith(updatedAt: DateTime.now());
      }

      await _storage.updateInvoice(invoiceToSave);
      return await _storage.getAllInvoices();
    });
  }

  Future<void> deleteInvoice(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final invoice = await _storage.getInvoice(id);
      if (invoice != null) {
        final filePath = invoice.attachmentPath;
        if (filePath != null) {
          await _fileService.deleteFile(filePath);
        }
        await _storage.deleteInvoice(id);
      }
      return await _storage.getAllInvoices();
    });
  }

  Future<Invoice?> getInvoice(String id) async {
    return await _storage.getInvoice(id);
  }
}

final invoiceProvider = AsyncNotifierProvider<InvoiceNotifier, List<Invoice>>(
  () {
    return InvoiceNotifier();
  },
);
