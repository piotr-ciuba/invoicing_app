import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/invoice.dart';

/// List item widget for displaying invoice in list
///
/// Features:
/// - Shows invoice number, contractor, amount, date
/// - Tap to edit
/// - PDF icon button to view attachment
/// - Formatted currency and date display
class InvoiceListItem extends StatelessWidget {
  final Invoice invoice;

  const InvoiceListItem({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => context.push('/invoices/${invoice.id}/edit'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Invoice icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Invoice details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Invoice number
                    Text(
                      invoice.invoiceNumber,
                      style: AppTextStyles.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Contractor name
                    Text(
                      invoice.contractorName,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Date
                    Text(
                      Formatters.date(invoice.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),

              // Amount and PDF button
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Gross amount
                  Text(
                    Formatters.currency(invoice.grossAmount),
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  if (invoice.attachmentPath != null) ...[
                    const SizedBox(height: 8),
                    // PDF button (only if attachment exists)
                    IconButton(
                      onPressed: () =>
                          context.push('/invoices/${invoice.id}/pdf'),
                      icon: const Icon(Icons.picture_as_pdf),
                      color: AppColors.error,
                      tooltip: 'Podgląd PDF',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
