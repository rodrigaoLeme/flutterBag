import 'package:flutter/material.dart';

import '../../../../../domain/entities/announcement_enums.dart';
import '../../../../../domain/entities/process_enums.dart';
import '../../../../../domain/entities/students_entity.dart';
import '../../../../../main/i18n/app_i18n.dart';
import '../../../../components/ebolsa_text_button.dart';
import '../../../../helpers/themes/themes.dart';
import '../../helpers/info_table_view_helper.dart';
import '../banners/processes_banner_error.dart';
import '../banners/processes_banner_pending_documents_warning.dart';
import '../banners/processes_banner_warning.dart';

final appStrings = AppI18n.current;

class ProcessCardCurrent extends StatelessWidget {
  final String administrativeRegion;
  final String notice;
  final String level;
  final String scholarshipType;
  final ProcessesType processType;
  final ScholarshipStatus? scholarshipStatus;
  final ApplicantScholarshipStatus? step;
  final List<StudentsEntity> candidates;
  final ProcessesBanner? processesBanner;
  final String warningMessage;
  final String? bannerTitle;
  final String? bannerActionLabel;
  final VoidCallback? onDetail;
  final VoidCallback? onContinue;

  const ProcessCardCurrent({
    super.key,
    required this.administrativeRegion,
    required this.notice,
    required this.level,
    required this.scholarshipType,
    required this.processType,
    this.scholarshipStatus,
    this.step,
    required this.candidates,
    this.processesBanner,
    required this.warningMessage,
    this.bannerTitle,
    this.bannerActionLabel,
    this.onDetail,
    this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (processesBanner == ProcessesBanner.warning)
            ProcessesBannerWarning(
              title: bannerTitle,
              actionLabel: bannerActionLabel,
              message: warningMessage,
              onContinue: onContinue,
            ),
          if (processesBanner == ProcessesBanner.pending)
            ProcessesBannerPendingDocumentsWarning(message: warningMessage),
          if (processesBanner == ProcessesBanner.error)
            ProcessesBannerError(message: warningMessage),

          // Região administrativa + Edital
          InfoRow2Col(
            label1: appStrings.administrativeRegion,
            value1: administrativeRegion,
            label2: appStrings.processCardNotice,
            value2: notice,
          ),
          const SizedBox(height: 12),

          // Nível + Tipo de bolsa
          InfoRow2Col(
            label1: appStrings.processCardLevel,
            value1: level,
            label2: appStrings.processCardScholarshipType,
            value2: scholarshipType,
          ),
          const SizedBox(height: 12),

          // Tipo de inscrição + status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InfoCol(
                  label: appStrings.processCardProcessType,
                  child: Text(
                    processType.label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCol(
                  label: appStrings.processDetailStatus,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _statusLabel,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: _statusLabelColor,
                                ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Candidatos
          if (candidates.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      appStrings.processDetailCandidatesLabel,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondaryLight,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (candidates.isEmpty)
                    Center(
                      child: Text(
                        '-',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                      ),
                    )
                  else
                    ...candidates.map(
                      (student) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Center(
                          child: Text(
                            student.name,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: AppColors.textSecondaryLight,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Botão de Detalhes
          const SizedBox(height: 16),
          Center(
            child: EbolsaTextButton(
              onPressed: onDetail,
              label: appStrings.processCardDetaiButton,
            ),
          ),
        ],
      ),
    );
  }

  String get _statusLabel => scholarshipStatus?.label ?? step?.label ?? '-';

  Color get _statusLabelColor =>
      scholarshipStatus?.color ?? step?.fontColor ?? AppColors.secondary;

  Color get _statusColor =>
      scholarshipStatus?.color ?? step?.color ?? AppColors.secondary;
}
