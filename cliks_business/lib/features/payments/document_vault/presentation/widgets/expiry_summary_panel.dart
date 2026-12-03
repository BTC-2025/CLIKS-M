import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../models/document_category.dart';
import '../../models/document_filter.dart';
import '../../models/financial_document.dart';
import 'vault_theme.dart';

/// Dedicated **Expiry & Document Reminders** dashboard panel and planning preferences.
class ExpirySummaryPanel extends StatelessWidget {
  final List<FinancialDocument> documents;
  final Map<String, DocumentCategory> categoriesById;
  final Set<int> reminderLeadDays;
  final DateTime? referenceNow;
  final ValueChanged<FinancialDocument> onViewDocument;
  final Future<void> Function(FinancialDocument doc) onEditExpiryDate;
  final ValueChanged<FinancialDocument> onRemoveExpiryDate;
  final ValueChanged<ExpiryFilterOption> onFilterByExpiry;
  final ValueChanged<int> onToggleReminderDay;

  const ExpirySummaryPanel({
    super.key,
    required this.documents,
    required this.categoriesById,
    required this.reminderLeadDays,
    required this.onViewDocument,
    required this.onEditExpiryDate,
    required this.onRemoveExpiryDate,
    required this.onFilterByExpiry,
    required this.onToggleReminderDay,
    this.referenceNow,
  });

  @override
  Widget build(BuildContext context) {
    final summary = DocumentExpiryCalculator.computeExpiryBreakdown(
      documents,
      now: referenceNow,
    );
    final attentionDocs = DocumentExpiryCalculator.buildExpiryAttentionList(
      documents,
      includeActiveLater: true,
      now: referenceNow,
    );
    final urgentCount =
        summary.expiredCount + summary.expiringWithin30DaysCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: VaultTheme.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    LucideIcons.calendarClock,
                    size: 18,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Expiry & Document Reminders',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: VaultTheme.textPrimary(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Track documents approaching renewal or past their expiry date based on current local calendar dates.',
                style: TextStyle(
                  fontSize: 12,
                  color: VaultTheme.textSecondary(context),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _statPill(
                    context,
                    label: 'Expired Documents',
                    value: '${summary.expiredCount}',
                    color: const Color(0xFFDC2626),
                    onTap: () => onFilterByExpiry(ExpiryFilterOption.expired),
                  ),
                  _statPill(
                    context,
                    label: 'Expiring Within 7 Days',
                    value: '${summary.expiringWithin7DaysCount}',
                    color: const Color(0xFFD97706),
                    onTap: () =>
                        onFilterByExpiry(ExpiryFilterOption.expiringSoon),
                  ),
                  _statPill(
                    context,
                    label: 'Expiring Within 30 Days',
                    value: '${summary.expiringWithin30DaysCount}',
                    color: const Color(0xFFB45309),
                    onTap: () =>
                        onFilterByExpiry(ExpiryFilterOption.expiringSoon),
                  ),
                  _statPill(
                    context,
                    label: 'Expiring Later',
                    value: '${summary.expiringLaterCount}',
                    color: const Color(0xFF15803D),
                    onTap: () => onFilterByExpiry(ExpiryFilterOption.active),
                  ),
                  _statPill(
                    context,
                    label: 'Without Expiry Dates',
                    value: '${summary.withoutExpiryCount}',
                    color: const Color(0xFF475569),
                    onTap: () => onFilterByExpiry(ExpiryFilterOption.noExpiry),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (urgentCount == 0 && attentionDocs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: VaultTheme.subtleBg(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: VaultTheme.borderColor(context)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        LucideIcons.checkCircle2,
                        size: 30,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "You're all caught up",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: VaultTheme.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No documents require expiry attention right now.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: VaultTheme.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (urgentCount == 0)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          LucideIcons.checkCircle2,
                          size: 16,
                          color: Color(0xFF15803D),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "You're all caught up — No documents require expiry attention right now.",
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  'Ordered by Nearest Expiry Date',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: VaultTheme.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 10),
                ...attentionDocs.map((doc) {
                  final catName =
                      categoriesById[doc.categoryId]?.name ?? 'Document';
                  final status = DocumentExpiryCalculator.evaluateStatus(
                    doc.expiryDate,
                    now: referenceNow,
                  );
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VaultTheme.subtleBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: VaultTheme.borderColor(context),
                      ),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.title,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: VaultTheme.textPrimary(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$catName · ${DocumentExpiryCalculator.formatShortDate(doc.expiryDate)} · ${DocumentExpiryCalculator.relativeExpiryText(doc.expiryDate, now: referenceNow)}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: VaultTheme.textSecondary(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            VaultTheme.buildStatusBadge(status),
                            OutlinedButton(
                              onPressed: () => onViewDocument(doc),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'View Document',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () => onEditExpiryDate(doc),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Edit Expiry',
                                style: TextStyle(fontSize: 11.5),
                              ),
                            ),
                            TextButton(
                              onPressed: () => onRemoveExpiryDate(doc),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Remove Expiry',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFFDC2626),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Planning-only reminder preferences
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: VaultTheme.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    LucideIcons.bellRing,
                    size: 16,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reminder Preferences (Planning Preview)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: VaultTheme.textPrimary(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Reminder preferences are displayed for planning. Actual notifications are not enabled in this UI-only version.',
                style: TextStyle(
                  fontSize: 12,
                  color: VaultTheme.textSecondary(context),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [7, 15, 30].map((days) {
                  final selected = reminderLeadDays.contains(days);
                  return FilterChip(
                    selected: selected,
                    label: Text('$days days before expiry'),
                    selectedColor: AppColors.primaryGreen.withValues(
                      alpha: 0.14,
                    ),
                    checkmarkColor: AppColors.primaryGreen,
                    onSelected: (_) => onToggleReminderDay(days),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statPill(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: VaultTheme.textPrimary(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
