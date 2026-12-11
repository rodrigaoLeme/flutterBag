import 'package:flutter/material.dart';

import '../../../../domain/entities/announcement_enums.dart';
import '../../../../domain/entities/process_enums.dart';
import '../../../../domain/entities/scholarship_entity.dart';
import '../../../../main/factories/pages/new_scholarship/new_scholarship_page_factory.dart';
import '../../../../main/factories/pages/renewal/renewal_scholarship_page_factory.dart';
import '../../../../main/i18n/app_i18n.dart';
import '../../../components/components.dart';
import '../../../helpers/themes/app_colors.dart';
import '../../new_request/new_scholarship_request_page.dart';
import '../../resend/resend_documents_page.dart';
import '../components/cards/processes_cards_current.dart';
import '../process_detail_page.dart';

class ProcessesCurrentPage extends StatelessWidget {
  final int yearSelected;
  final List<ScholarshipEntity> scholarships;
  final VoidCallback? onRefresh;

  const ProcessesCurrentPage({
    super.key,
    required this.yearSelected,
    required this.scholarships,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final appStrings = AppI18n.current;

    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 20, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(appStrings.homeTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            '${appStrings.homeSubtitleProcessInProgress} $yearSelected',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 40),
          ...scholarships.map((scholarship) {
            final isResend = _isResend(scholarship);

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ProcessCardCurrent(
                administrativeRegion: scholarship.administrativeAcronym ?? '-',
                notice: scholarship.announcementTitle ?? '-',
                level: scholarship.educationLevel?.label ?? '-',
                scholarshipType: scholarship.scholarshipType?.label ?? '-',
                processType: scholarship.processType == ProcessType.renewal
                    ? ProcessesType.renewProcess
                    : ProcessesType.newProcess,
                step: scholarship.status!,
                candidates: scholarship.students ?? [],
                processesBanner: _bannerFor(scholarship),
                warningMessage: _bannerMessage(scholarship),
                bannerTitle: _bannerTitle(scholarship),
                bannerActionLabel: isResend ? appStrings.resendAction : null,
                onContinue: isResend
                    ? () => _onResend(context, scholarship)
                    : () => _onContinue(context, scholarship),
                onDetail: () => Navigator.of(context)
                    .push(
                  MaterialPageRoute(
                    builder: (_) => ProcessDetailPage(
                      scholarship: scholarship,
                      period: scholarship.processPeriod,
                      step: _mapStep(scholarship.completedStep),
                      onContinue: () => _onContinue(context, scholarship),
                    ),
                  ),
                )
                    .then((result) {
                  if (result == 'home' || result == 'cancelled') {
                    onRefresh?.call(); // ← chama o callback
                  }
                }),
              ),
            );
          }),
          const SizedBox(height: 24),
          // Botões de nova solicitação e renovação
          Row(
            children: [
              Expanded(
                child: EbolsaButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          makeNewScholarshipPage(lockedYear: yearSelected),
                    ),
                  ),
                  label: appStrings.homeNewScholarshipButton,
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: EbolsaButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          makeRenewalScholarshipPage(year: yearSelected),
                    ),
                  ),
                  label: appStrings.homeRenewScholarshipButton,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          EbolsaImportantBanner(
            title: appStrings.homeImportantTitle,
            message: appStrings.homeImportantMessage,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  bool _isCanceled(ScholarshipEntity s) =>
      (s.status?.isCanceled ?? false) || s.canceledOnUtc != null;

  ProcessesBanner _bannerFor(ScholarshipEntity s) {
    if (_isCanceled(s)) return ProcessesBanner.error;
    if (_isResend(s)) return ProcessesBanner.warning;
    if (_canContinueRegistration(s)) return ProcessesBanner.warning;
    return ProcessesBanner.none;
  }

  String _bannerMessage(ScholarshipEntity s) {
    final i18n = AppI18n.current;

    if (_isCanceled(s)) {
      final date = s.canceledOnUtc;
      return date == null
          ? i18n.processCardCanceled
          : i18n.processCardCanceledOn(_formatDate(date.toLocal()));
    }

    if (_isResend(s)) {
      return s.bannerDeadline != null
          ? 'Até ${_formatDate(s.bannerDeadline!)}'
          : s.status!.sublabel;
    }

    return s.bannerDeadline != null
        ? 'Até ${_formatDate(s.bannerDeadline!)}'
        : '-';
  }

  bool _isResend(ScholarshipEntity s) =>
      s.status == ApplicantScholarshipStatus.pendingDocuments;

  String? _bannerTitle(ScholarshipEntity s) {
    if (!_isResend(s)) return null;

    final i18n = AppI18n.current;
    final count = s.pendingDocumentsCount;
    return count == null || count <= 0
        ? i18n.processCardBannerResendTitle
        : i18n.processCardBannerResendCount(count);
  }

  bool _canContinueRegistration(ScholarshipEntity s) {
    if (!s.canContinue) return false;

    switch (s.status) {
      case ApplicantScholarshipStatus.registrationInProgress:
      case ApplicantScholarshipStatus.sendingDocuments:
      case ApplicantScholarshipStatus.registrationCompleted:
        // case ApplicantScholarshipStatus.registrationCompleted: // validar
        return true;
      default:
        return false;
    }
  }

  void _onContinue(BuildContext context, ScholarshipEntity scholarship) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => NewScholarshipRequestPage(
              processPeriodId: scholarship.effectiveProcessPeriodId ?? '',
              scholarshipId: scholarship.id,
              submissionDeadline: scholarship.bannerDeadline,
              processYear: scholarship.academicYear,
              announcementId: scholarship.announcementId ??
                  scholarship.processPeriod?.announcementId,
              educationLevel: scholarship.educationLevel,
              scholarshipType: scholarship.scholarshipType,
            ),
          ),
        )
        .then((_) => onRefresh?.call());
  }

  void _onResend(BuildContext context, ScholarshipEntity scholarship) {
    final stage = scholarship.relevantStage;
    if (stage != null && !stage.canPerform) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(stage.blockMessage ?? AppI18n.current.errorUnexpected),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => ResendDocumentsPage(scholarshipId: scholarship.id),
          ),
        )
        .then((_) => onRefresh?.call());
  }

  ProcessSteps _mapStep(int? completedStep) {
    switch (completedStep) {
      case 1:
        return ProcessSteps.initial;
      case 2:
        return ProcessSteps.register;
      case 3:
        return ProcessSteps.documentation;
      case 4:
        return ProcessSteps.verification;
      case 5:
        return ProcessSteps.analysis;
      case 6:
        return ProcessSteps.completed;
      default:
        return ProcessSteps.initial;
    }
  }
}
