import 'package:go_router/go_router.dart';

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
        builder: (context, state) {
          // TODO: Import InvoiceListPage when created
          throw UnimplementedError('InvoiceListPage not yet implemented');
        },
      ),
      GoRoute(
        path: '/invoices/add',
        name: 'add-invoice',
        builder: (context, state) {
          // TODO: Import InvoiceFormPage when created
          throw UnimplementedError('InvoiceFormPage (add) not yet implemented');
        },
      ),
      GoRoute(
        path: '/invoices/:id/edit',
        name: 'edit-invoice',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // TODO: Import InvoiceFormPage and pass id when created
          throw UnimplementedError(
            'InvoiceFormPage (edit) not yet implemented',
          );
        },
      ),
      GoRoute(
        path: '/invoices/:id/pdf',
        name: 'view-pdf',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          // TODO: Import PdfViewerPage and pass id when created
          throw UnimplementedError('PdfViewerPage not yet implemented');
        },
      ),
    ],
    errorBuilder: (context, state) {
      // TODO: Create proper error page
      throw UnimplementedError('Error page not yet implemented');
    },
  );
}
