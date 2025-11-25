import 'dart:developer';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class FileService {
  Future<String> copyToAppDirectory(String sourcePath) async {
    // Get app documents directory (permanent storage)
    final appDir = await getApplicationDocumentsDirectory();

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final originalName = path.basename(sourcePath);
    final newFileName = '${timestamp}_$originalName';

    // Target path in invoices subdirectory
    final targetPath = path.join(appDir.path, 'invoices', newFileName);

    // Create invoices directory if it doesn't exist
    final targetDir = Directory(path.dirname(targetPath));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    // Copy file to permanent location
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Source file does not exist', sourcePath);
    }

    await sourceFile.copy(targetPath);

    return targetPath;
  }

  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      log('Error deleting file at $filePath: $e');
    }
  }

  Future<bool> fileExists(String filePath) async {
    try {
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }

  String getFileName(String filePath) {
    return path.basename(filePath);
  }

  Future<String> getAppDirectoryPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }
}
