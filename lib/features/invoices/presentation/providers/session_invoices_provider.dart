import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';
import 'package:invoicing_app/features/invoices/presentation/providers/invoice_provider.dart';

class SessionInvoicesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];

  void addInvoice(String id) {
    if (!state.contains(id)) {
      state = [...state, id];
    }
  }

  void clear() {
    state = [];
  }

  void removeInvoice(String id) {
    state = state.where((invoiceId) => invoiceId != id).toList();
  }
}

final sessionInvoicesProvider =
    NotifierProvider<SessionInvoicesNotifier, List<String>>(() {
      return SessionInvoicesNotifier();
    });

final sessionInvoicesListProvider = Provider<List<Invoice>>((ref) {
  final invoicesAsync = ref.watch(invoiceProvider);
  final sessionIds = ref.watch(sessionInvoicesProvider);
  final allInvoices = invoicesAsync.value ?? [];
  return allInvoices
      .where((invoice) => sessionIds.contains(invoice.id))
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
});
