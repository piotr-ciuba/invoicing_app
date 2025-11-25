import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) {
    state = query;
  }

  void clear() {
    state = '';
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

final filteredInvoicesProvider = Provider<List<Invoice>>((ref) {
  final invoicesAsync = ref.watch(invoiceProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();

  final invoices = invoicesAsync.value ?? [];

  if (query.isEmpty) {
    return invoices;
  }

  return invoices.where((invoice) {
    final invoiceNumber = invoice.invoiceNumber.toLowerCase();
    final contractorName = invoice.contractorName.toLowerCase();
    final netAmount = invoice.netAmount.toStringAsFixed(2);
    final grossAmount = invoice.grossAmount.toStringAsFixed(2);
    final vatRate = '${(invoice.vatRate.value * 100).toInt()}%';
    final date =
        '${invoice.createdAt.day.toString().padLeft(2, '0')}.${invoice.createdAt.month.toString().padLeft(2, '0')}.${invoice.createdAt.year}';

    return invoiceNumber.contains(query) ||
        contractorName.contains(query) ||
        netAmount.contains(query) ||
        grossAmount.contains(query) ||
        vatRate.toLowerCase().contains(query) ||
        date.contains(query);
  }).toList();
});

final searchResultsCountProvider = Provider<int>((ref) {
  final filtered = ref.watch(filteredInvoicesProvider);
  return filtered.length;
});
