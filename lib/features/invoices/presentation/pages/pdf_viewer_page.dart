import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:go_router/go_router.dart';
import 'package:invoicing_app/core/theme/app_colors.dart';
import 'package:invoicing_app/core/theme/app_text_styles.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/service_providers.dart';

class PdfViewerPage extends ConsumerStatefulWidget {
  final String invoiceId;

  const PdfViewerPage({super.key, required this.invoiceId});

  @override
  ConsumerState<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends ConsumerState<PdfViewerPage> {
  String? _filePath;
  String? _fileName;
  bool _isLoading = true;
  String? _errorMessage;
  int? _totalPages;
  int _currentPage = 0;
  bool _isImage = false;

  @override
  void initState() {
    super.initState();
    _loadInvoiceFile();
  }

  Future<void> _loadInvoiceFile() async {
    try {
      // Get invoice
      final invoice = await ref
          .read(invoiceProvider.notifier)
          .getInvoice(widget.invoiceId);

      if (invoice == null) {
        setState(() {
          _errorMessage = 'Faktura nie została znaleziona';
          _isLoading = false;
        });
        return;
      }

      // Check if invoice has attachment
      if (invoice.attachmentPath == null) {
        setState(() {
          _errorMessage = 'Ta faktura nie ma załącznika';
          _isLoading = false;
        });
        return;
      }

      // Check if file exists
      final fileService = ref.read(fileServiceProvider);
      final exists = await fileService.fileExists(invoice.attachmentPath!);

      if (!exists) {
        setState(() {
          _errorMessage = 'Plik załącznika nie istnieje';
          _isLoading = false;
        });
        return;
      }

      // Check if file is an image
      final fileName = fileService.getFileName(invoice.attachmentPath!);
      final isImageFile =
          fileName.toLowerCase().endsWith('.png') ||
          fileName.toLowerCase().endsWith('.jpg') ||
          fileName.toLowerCase().endsWith('.jpeg');

      setState(() {
        _filePath = invoice.attachmentPath;
        _fileName = fileName;
        _isImage = isImageFile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Błąd ładowania pliku: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _fileName ?? (_isImage ? 'Podgląd obrazu' : 'Podgląd PDF'),
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.textOnPrimary,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
      ),
      body: _buildBody(),
      bottomNavigationBar: _totalPages != null
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: AppColors.surfaceVariant,
              child: Text(
                'Strona ${_currentPage + 1} z $_totalPages',
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Ładowanie PDF...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              const Text('Błąd', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Powrót'),
              ),
            ],
          ),
        ),
      );
    }

    if (_filePath == null) {
      return const Center(child: Text('Brak pliku do wyświetlenia'));
    }

    // Display image files
    if (_isImage) {
      return InteractiveViewer(
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Image.file(
            File(_filePath!),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 64, color: AppColors.error),
                    SizedBox(height: 16),
                    Text(
                      'Błąd ładowania obrazu',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    }

    // Display PDF files
    return PDFView(
      filePath: _filePath,
      enableSwipe: true,
      swipeHorizontal: false,
      autoSpacing: true,
      pageFling: true,
      pageSnap: true,
      defaultPage: 0,
      fitPolicy: FitPolicy.WIDTH,
      onRender: (pages) {
        setState(() {
          _totalPages = pages;
        });
      },
      onError: (error) {
        setState(() {
          _errorMessage = 'Błąd wyświetlania PDF: $error';
        });
      },
      onPageError: (page, error) {
        setState(() {
          _errorMessage = 'Błąd strony $page: $error';
        });
      },
      onPageChanged: (page, total) {
        setState(() {
          _currentPage = page ?? 0;
        });
      },
    );
  }
}
