import 'package:flutter/material.dart';

import '../../../../../main/i18n/app_i18n.dart';
import '../../../../components/components.dart';
import '../../../../helpers/themes/themes.dart';

final appStrings = AppI18n.current;

class ProcessCardsTermsAndNotices extends StatelessWidget {
  final String announcementTitle;
  final String announcementDate;
  final String announcementLevel;
  final String announcementFileId;
  final bool isEdital;
  final VoidCallback? onViewNotice;

  const ProcessCardsTermsAndNotices({
    super.key,
    required this.announcementTitle,
    required this.announcementDate,
    required this.announcementLevel,
    required this.announcementFileId,
    this.isEdital = true,
    this.onViewNotice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryOutline,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Text(
              announcementTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.dividerLight,
            endIndent: 16,
            indent: 16,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  label: appStrings.noticesTermsPublishedAtLabel,
                  value: announcementDate,
                ),
                const SizedBox(height: 16),
                _InfoRow(
                  label: appStrings.noticesTermsLevelLabel,
                  value: announcementLevel,
                ),
              ],
            ),
          ),
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.dividerLight,
            endIndent: 16,
            indent: 16,
          ),
          Center(
            child: EbolsaTextButton(
              onPressed: onViewNotice,
              label: isEdital
                  ? appStrings.noticesTermsViewNoticeAction
                  : appStrings.noticesTermsViewAdditiveTermAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceHigh,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
