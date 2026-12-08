import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../../domain/entities/process_enums.dart';
import '../../../../../main/i18n/app_i18n.dart';
import '../../../../components/components.dart';
import '../../../../helpers/themes/themes.dart';

final appStrings = AppI18n.current;

class ProcessCardResult extends StatelessWidget {
  final String studentName;
  final String schoolUnit;
  final String course;
  final String? processCode;
  final ResultStatus? result;
  final RegistrationStatus? enrollmentStatus;
  final DateTime? enrollmentDeadline;
  final ConcessionTermStatus? concessionTerm;
  final VoidCallback? onViewProcess;
  final VoidCallback? onViewConcessionTerm;

  const ProcessCardResult({
    super.key,
    required this.studentName,
    required this.schoolUnit,
    required this.course,
    this.processCode,
    this.result,
    this.enrollmentStatus,
    this.enrollmentDeadline,
    this.concessionTerm,
    this.onViewProcess,
    this.onViewConcessionTerm,
  });

  bool get _showEnrollmentDeadline {
    if (enrollmentDeadline == null) return false;
    final approved =
        result == ResultStatus.approved50 || result == ResultStatus.approved100;
    return approved && enrollmentStatus == RegistrationStatus.noRegistration;
  }

  bool get _showConcessionTerm {
    if (concessionTerm == null) return false;
    return enrollmentStatus == RegistrationStatus.registered ||
        enrollmentStatus == RegistrationStatus.completed;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Center(
              child: Text(
                studentName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
          const Divider(
            height: 1,
            endIndent: 16,
            indent: 16,
          ),
          if (_showEnrollmentDeadline) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _EnrollmentDeadlineBanner(date: enrollmentDeadline!),
            ),
          ],
          Padding(
            padding: const EdgeInsets.only(left: 32, right: 32, top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(
                  label: appStrings.schoolUnit,
                  value: schoolUnit,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  label: appStrings.course,
                  value: course,
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appStrings.processCode,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        processCode ?? '-',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: EbolsaIconButton(
                    onPressed: onViewProcess,
                    label: appStrings.viewButton,
                    iconPath: AppIcons.pdfFileIcon,
                    isOutlined: true,
                  ),
                )
              ],
            ),
          ),
          const Divider(
            height: 1,
            endIndent: 16,
            indent: 16,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16, top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Flexible(
                  fit: FlexFit.loose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        appStrings.result,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                      ),
                      const SizedBox(height: 8),
                      if (result != null)
                        _ResultBadge(result: result!)
                      else
                        Text(
                          '-',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                    ],
                  ),
                ),
                Flexible(
                  fit: FlexFit.loose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        appStrings.enrollmentStatus,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                      ),
                      const SizedBox(height: 8),
                      if (enrollmentStatus != null)
                        _EnrollmentBadge(status: enrollmentStatus!)
                      else
                        Text(
                          '-',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_showConcessionTerm) ...[
            const Divider(
              height: 1,
              endIndent: 16,
              indent: 16,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: _ConcessionTermRow(
                status: concessionTerm!,
                onPressed: onViewConcessionTerm,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EnrollmentDeadlineBanner extends StatelessWidget {
  final DateTime date;

  const _EnrollmentDeadlineBanner({required this.date});

  @override
  Widget build(BuildContext context) {
    final formatted = DateFormat('dd/MM/yyyy').format(date);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4CC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: Color(0xFF8D6E00),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              appStrings.candidateEnrollmentDeadline(formatted),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceHigh,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConcessionTermRow extends StatelessWidget {
  final ConcessionTermStatus status;
  final VoidCallback? onPressed;

  const _ConcessionTermRow({
    required this.status,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Text(
          appStrings.candidateConcessionTermLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceHigh,
                fontWeight: FontWeight.w500,
              ),
        ),
        _action(context),
      ],
    );
  }

  Widget _action(BuildContext context) {
    switch (status) {
      case ConcessionTermStatus.pending:
        return _TermButton(
          label: appStrings.candidateConcessionTermSign,
          background: const Color(0xFF6E56CF),
          foreground: Colors.white,
          icon: Icons.draw_outlined,
          onPressed: onPressed,
        );
      case ConcessionTermStatus.signed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SignedBadge(),
            const SizedBox(width: 8),
            _TermButton(
              label: appStrings.viewButton,
              background: Colors.transparent,
              foreground: AppColors.primary,
              borderColor: AppColors.primaryOutline,
              onPressed: onPressed,
            ),
          ],
        );
      case ConcessionTermStatus.available:
        return _TermButton(
          label: appStrings.viewButton,
          background: AppColors.primary,
          foreground: Colors.white,
          onPressed: onPressed,
        );
    }
  }
}

class _SignedBadge extends StatelessWidget {
  const _SignedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF7DD6A1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            AppIcons.checkIcon,
            width: 14,
            color: AppColors.onSurfaceHigh,
          ),
          const SizedBox(width: 4),
          Text(
            appStrings.candidateConcessionTermSigned,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.onSurfaceHigh,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _TermButton extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final IconData? icon;
  final VoidCallback? onPressed;

  const _TermButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.borderColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final transparent = background == Colors.transparent;
    return Material(
      type: transparent ? MaterialType.transparency : MaterialType.canvas,
      color: transparent ? null : background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: borderColor ?? Colors.transparent),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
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
                color: AppColors.textSecondaryLight,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _ResultBadge extends StatelessWidget {
  final ResultStatus result;

  const _ResultBadge({required this.result});

  @override
  Widget build(BuildContext context) {
    final Color colorText = (result.value == 4)
        ? Theme.of(context).colorScheme.surface
        : Theme.of(context).colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: result.color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        result.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorText,
            ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _EnrollmentBadge extends StatelessWidget {
  final RegistrationStatus status;

  const _EnrollmentBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final String statusIcon = _getIcon(status);
    final Color colorText = (status.value < 5)
        ? Theme.of(context).colorScheme.onSurface
        : Theme.of(context).colorScheme.surface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: status.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: SvgPicture.asset(
              statusIcon,
              color: colorText,
              width: 14,
            ),
          ),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorText,
                  fontWeight: FontWeight.w500,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _getIcon(RegistrationStatus status) {
    switch (status) {
      case RegistrationStatus.noRegistration:
        return AppIcons.noneIcon;
      case RegistrationStatus.reserveSpot:
        return AppIcons.exclamationIcon;
      case RegistrationStatus.completed:
      case RegistrationStatus.registered:
        return AppIcons.checkIcon;
      case RegistrationStatus.locked:
      case RegistrationStatus.withdrawal:
      case RegistrationStatus.canceled:
        return AppIcons.blockedIcon;
      case RegistrationStatus.awaitingApproval:
        return AppIcons.hourGlassIcon;
      case RegistrationStatus.transferred:
        return AppIcons.transferIcon;
    }
  }
}
