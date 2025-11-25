import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invoicing_app/features/invoices/data/services/file_service.dart';
import 'package:invoicing_app/features/invoices/data/services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final fileServiceProvider = Provider<FileService>((ref) {
  return FileService();
});
