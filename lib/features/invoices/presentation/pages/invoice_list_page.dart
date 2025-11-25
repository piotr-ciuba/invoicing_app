import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:invoicing_app/core/theme/app_colors.dart';
import 'package:invoicing_app/core/theme/app_text_styles.dart';
import 'package:invoicing_app/core/widgets/empty_state.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/search_provider.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/session_invoices_provider.dart';
import 'package:invoicing_app/features/invoices/presentation/widgets/invoice_list_item.dart';
import 'package:invoicing_app/features/invoices/presentation/widgets/session_invoices_dialog.dart';

class InvoiceListPage extends ConsumerWidget {
  const InvoiceListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoiceProvider);
    final filteredInvoices = ref.watch(filteredInvoicesProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Faktury'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        actions: [
          // Session invoices button
          Consumer(
            builder: (context, ref, child) {
              final sessionCount = ref.watch(sessionInvoicesProvider).length;
              return Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const SessionInvoicesDialog(),
                      );
                    },
                    icon: const Icon(Icons.history),
                    tooltip: 'Faktury z tej sesji',
                  ),
                  if (sessionCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          sessionCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).update(value);
              },
              decoration: InputDecoration(
                hintText: 'Szukaj faktury...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          ref.read(searchQueryProvider.notifier).clear();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ),
      ),
      body: invoicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppColors.error,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Błąd ładowania faktur',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(invoiceProvider.notifier).loadInvoices();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Spróbuj ponownie'),
                ),
              ],
            ),
          ),
        ),
        data: (invoices) {
          if (invoices.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long,
              title: 'Brak faktur',
              subtitle: 'Dodaj pierwszą fakturę klikając przycisk poniżej',
              actionLabel: 'Dodaj fakturę',
              onActionPressed: () => context.push('/invoices/add'),
            );
          }
          if (searchQuery.isNotEmpty && filteredInvoices.isEmpty) {
            return EmptyState(
              icon: Icons.search_off,
              title: 'Brak wyników',
              subtitle: 'Nie znaleziono faktur pasujących do "$searchQuery"',
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              await ref.read(invoiceProvider.notifier).loadInvoices();
            },
            child: Column(
              children: [
                if (searchQuery.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: AppColors.surfaceVariant,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Znaleziono: ${filteredInvoices.length} ${_invoiceCountLabel(filteredInvoices.length)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: filteredInvoices.length,
                    itemBuilder: (context, index) {
                      final invoice = filteredInvoices[index];
                      return InvoiceListItem(invoice: invoice);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/invoices/add'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Dodaj fakturę'),
      ),
    );
  }

  String _invoiceCountLabel(int count) {
    if (count == 1) return 'faktura';
    if (count >= 2 && count <= 4) return 'faktury';
    return 'faktur';
  }
}
