import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:invoicing_app/core/theme/app_colors.dart';
import 'package:invoicing_app/core/theme/app_text_styles.dart';
import 'package:invoicing_app/core/utils/formatters.dart';
import 'package:invoicing_app/features/invoices/data/models/invoice.dart';

class InvoiceListItem extends StatelessWidget {
  final Invoice invoice;

  const InvoiceListItem({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () => context.go('/invoices/${invoice.id}/edit'),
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
                  ...[
                    const SizedBox(height: 8),
                    // PDF button (only if attachment exists)
                    IconButton(
                      onPressed: () =>
                          context.go('/invoices/${invoice.id}/pdf'),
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
