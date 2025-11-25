import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:invoicing_app/core/theme/app_colors.dart';
import 'package:invoicing_app/core/theme/app_text_styles.dart';
import 'package:invoicing_app/core/utils/validators.dart';
import 'package:invoicing_app/core/utils/formatters.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/session_invoices_provider.dart';

class InvoiceFormPage extends ConsumerStatefulWidget {
  final String? id;

  const InvoiceFormPage({super.key, this.id});

  @override
  ConsumerState<InvoiceFormPage> createState() => _InvoiceFormPageState();
}

class _InvoiceFormPageState extends ConsumerState<InvoiceFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _invoiceNumberController;
  late final TextEditingController _contractorController;
  late final TextEditingController _netAmountController;
  late final TextEditingController _grossAmountController;
  VatRate _selectedVatRate = VatRate.twentyThree;
  String? _pickedFilePath;
  String? _currentFileName;
  bool _isLoading = false;
  Invoice? _existingInvoice;
  bool _deleteAttachment = false;

  @override
  void initState() {
    super.initState();
    _invoiceNumberController = TextEditingController();
    _contractorController = TextEditingController();
    _netAmountController = TextEditingController();
    _grossAmountController = TextEditingController();
    if (widget.id != null) {
      _loadInvoice();
    }
    _netAmountController.addListener(_updateGrossAmount);
  }

  @override
  void dispose() {
    _invoiceNumberController.dispose();
    _contractorController.dispose();
    _netAmountController.dispose();
    _grossAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadInvoice() async {
    setState(() => _isLoading = true);
    try {
      final invoice = await ref
          .read(invoiceProvider.notifier)
          .getInvoice(widget.id!);
      if (invoice != null) {
        setState(() {
          _existingInvoice = invoice;
          _invoiceNumberController.text = invoice.invoiceNumber;
          _contractorController.text = invoice.contractorName;
          _netAmountController.text = invoice.netAmount.toStringAsFixed(2);
          _selectedVatRate = invoice.vatRate;
          _grossAmountController.text = invoice.grossAmount.toStringAsFixed(2);
          _currentFileName = invoice.attachmentPath?.split('/').last;
        });
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _updateGrossAmount() {
    final netText = _netAmountController.text;
    if (netText.isEmpty) {
      _grossAmountController.text = '';
      return;
    }
    final net = Formatters.parseAmount(netText);
    if (net != null && net > 0) {
      final gross = Invoice.calculateGross(net, _selectedVatRate);
      _grossAmountController.text = gross.toStringAsFixed(2);
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        setState(() {
          _pickedFilePath = result.files.single.path;
          _currentFileName = result.files.single.name;
          _deleteAttachment = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd wyboru pliku: $e')),
        );
      }
    }
  }

  void _removeAttachment() {
    setState(() {
      _pickedFilePath = null;
      _currentFileName = null;
      _deleteAttachment = true;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);
    try {
      final net = Formatters.parseAmount(_netAmountController.text)!;
      final gross = Invoice.calculateGross(net, _selectedVatRate);
      if (widget.id == null) {
        final invoiceId = const Uuid().v4();
        final invoice = Invoice(
          id: invoiceId,
          invoiceNumber: _invoiceNumberController.text.trim(),
          contractorName: _contractorController.text.trim(),
          netAmount: net,
          vatRate: _selectedVatRate,
          grossAmount: gross,
          attachmentPath: null,
          createdAt: DateTime.now(),
        );
        await ref
            .read(invoiceProvider.notifier)
            .addInvoice(invoice, _pickedFilePath);
        ref.read(sessionInvoicesProvider.notifier).addInvoice(invoiceId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Faktura została dodana')),
          );
          context.go('/invoices');
        }
      } else {
        final updatedInvoice = _existingInvoice!.copyWith(
          invoiceNumber: _invoiceNumberController.text.trim(),
          contractorName: _contractorController.text.trim(),
          netAmount: net,
          vatRate: _selectedVatRate,
          grossAmount: gross,
          updatedAt: DateTime.now(),
        );
        await ref
            .read(invoiceProvider.notifier)
            .updateInvoice(
              updatedInvoice,
              newFilePath: _pickedFilePath,
              deleteAttachment: _deleteAttachment,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Faktura została zaktualizowana')),
          );
          context.go('/invoices');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd zapisu: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.id != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/invoices'),
        ),
        title: Text(
          isEditMode ? 'Edytuj fakturę' : 'Dodaj fakturę',
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.textOnPrimary,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Basic Information Section
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informacje podstawowe',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Invoice Number
                            TextFormField(
                              controller: _invoiceNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Numer faktury',
                                hintText: 'np. FV/2025/001',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.numbers),
                              ),
                              validator: Validators.invoiceNumber,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            // Contractor Name
                            TextFormField(
                              controller: _contractorController,
                              decoration: const InputDecoration(
                                labelText: 'Nazwa kontrahenta',
                                hintText: 'np. ABC Sp. z o.o.',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.business),
                              ),
                              validator: Validators.contractorName,
                              textInputAction: TextInputAction.next,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Financial Details Section
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Szczegóły finansowe',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Net Amount
                            TextFormField(
                              controller: _netAmountController,
                              decoration: const InputDecoration(
                                labelText: 'Kwota netto',
                                hintText: '1000.00',
                                border: OutlineInputBorder(),
                                suffixText: 'zł',
                                prefixIcon: Icon(Icons.payments),
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: (value) => Validators.positiveNumber(
                                value,
                                fieldName: 'Kwota netto',
                              ),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 16),
                            // VAT Rate
                            DropdownButtonFormField<VatRate>(
                              initialValue: _selectedVatRate,
                              decoration: const InputDecoration(
                                labelText: 'Stawka VAT',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.percent),
                              ),
                              items: VatRate.values.map((rate) {
                                return DropdownMenuItem(
                                  value: rate,
                                  child: Text(rate.label),
                                );
                              }).toList(),
                              onChanged: (rate) {
                                if (rate != null) {
                                  setState(() {
                                    _selectedVatRate = rate;
                                    _updateGrossAmount();
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            // Gross Amount (read-only, calculated)
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant.withValues(
                                  alpha: 0.3,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: TextFormField(
                                controller: _grossAmountController,
                                decoration: const InputDecoration(
                                  labelText: 'Kwota brutto',
                                  border: OutlineInputBorder(),
                                  suffixText: 'zł',
                                  prefixIcon: Icon(Icons.calculate),
                                ),
                                enabled: false,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Attachment Section
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Załącznik',
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _pickFile,
                              icon: const Icon(Icons.attach_file),
                              label: const Text(
                                'Wybierz załącznik (PDF/obraz)',
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                              ),
                            ),
                            if (_currentFileName != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.insert_drive_file,
                                      color: AppColors.primary,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Wybrany plik:',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _currentFileName!,
                                            style: AppTextStyles.bodyMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _removeAttachment,
                                      icon: const Icon(Icons.close),
                                      color: AppColors.error,
                                      tooltip: 'Usuń załącznik',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Save Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 4,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isEditMode ? Icons.save : Icons.add, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            isEditMode ? 'Zapisz zmiany' : 'Dodaj fakturę',
                            style: AppTextStyles.button,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }
}
