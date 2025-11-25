import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:invoicing_app/features/invoices/presentation/pages/invoice_form_page.dart';
import 'package:invoicing_app/features/invoices/presentation/pages/invoice_list_page.dart';
import 'package:invoicing_app/features/invoices/presentation/pages/pdf_viewer_page.dart';

/// App routing configuration using go_router
///
/// Routes:
/// - / -> redirects to /invoices
/// - /invoices -> Invoice list page
/// - /invoices/add -> Add new invoice form
/// - /invoices/:id/edit -> Edit invoice form
/// - /invoices/:id/pdf -> PDF viewer page
class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/invoices'),
      GoRoute(
        path: '/invoices',
        name: 'invoices',
        builder: (context, state) => const InvoiceListPage(),
      ),
      GoRoute(
        path: '/invoices/add',
        name: 'add-invoice',
        builder: (context, state) => const InvoiceFormPage(),
      ),
      GoRoute(
        path: '/invoices/:id/edit',
        name: 'edit-invoice',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return InvoiceFormPage(id: id);
        },
      ),
      GoRoute(
        path: '/invoices/:id/pdf',
        name: 'view-pdf',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return PdfViewerPage(invoiceId: id);
        },
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        appBar: AppBar(title: const Text('Błąd')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Nie znaleziono strony: ${state.uri}'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/invoices'),
                child: const Text('Powrót do listy faktur'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
