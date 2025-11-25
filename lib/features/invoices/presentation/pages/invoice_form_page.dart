import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:invoicing_app/core/theme/app_colors.dart';
import 'package:invoicing_app/core/theme/app_text_styles.dart';
import 'package:invoicing_app/core/utils/formatters.dart';
import 'package:invoicing_app/core/utils/validators.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';
import 'package:uuid/uuid.dart';

class InvoiceFormPage extends ConsumerStatefulWidget {
  final String? id; // null for add mode, invoice ID for edit mode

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
          _currentFileName = invoice.attachmentPath.split('/').last;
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
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Błąd wyboru pliku: $e')));
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.id == null && _pickedFilePath == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wybierz załącznik')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final net = Formatters.parseAmount(_netAmountController.text)!;
      final gross = Invoice.calculateGross(net, _selectedVatRate);

      if (widget.id == null) {
        // Add mode
        final invoice = Invoice(
          id: const Uuid().v4(),
          invoiceNumber: _invoiceNumberController.text.trim(),
          contractorName: _contractorController.text.trim(),
          netAmount: net,
          vatRate: _selectedVatRate,
          grossAmount: gross,
          attachmentPath: '',
          createdAt: DateTime.now(),
        );

        await ref
            .read(invoiceProvider.notifier)
            .addInvoice(invoice, _pickedFilePath!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Faktura została dodana')),
          );
          context.go('/invoices');
        }
      } else {
        // Edit mode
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
            .updateInvoice(updatedInvoice, newFilePath: _pickedFilePath);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Faktura została zaktualizowana')),
          );
          context.go('/invoices');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Błąd zapisu: $e')));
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
                    // Invoice Number
                    TextFormField(
                      controller: _invoiceNumberController,
                      decoration: const InputDecoration(
                        labelText: 'Numer faktury',
                        hintText: 'np. FV/2025/001',
                        border: OutlineInputBorder(),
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
                      ),
                      validator: Validators.contractorName,
                      textInputAction: TextInputAction.next,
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
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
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
                    TextFormField(
                      controller: _grossAmountController,
                      decoration: const InputDecoration(
                        labelText: 'Kwota brutto',
                        border: OutlineInputBorder(),
                        suffixText: 'zł',
                      ),
                      enabled: false,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // File Picker
                    OutlinedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Wybierz załącznik (PDF/obraz)'),
                    ),
                    if (_currentFileName != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.insert_drive_file,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _currentFileName!,
                                style: AppTextStyles.bodyMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),

                    // Save Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textOnPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        isEditMode ? 'Zapisz zmiany' : 'Dodaj fakturę',
                        style: AppTextStyles.button,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
