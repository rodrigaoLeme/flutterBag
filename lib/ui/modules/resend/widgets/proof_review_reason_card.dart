import 'package:flutter/material.dart';

import '../../../../domain/entities/proof_document_review_entity.dart';
import '../../../../main/i18n/app_i18n.dart';
import '../../../helpers/themes/themes.dart';

class ProofReviewReasonCard extends StatefulWidget {
  final ProofDocumentReviewEntity review;

  const ProofReviewReasonCard({super.key, required this.review});

  @override
  State<ProofReviewReasonCard> createState() => _ProofReviewReasonCardState();
}

class _ProofReviewReasonCardState extends State<ProofReviewReasonCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final reason = widget.review.invalidReason;
    final observation = widget.review.observation?.trim() ?? '';

    if (reason == null && observation.isEmpty) return const SizedBox.shrink();

    final textStyle = AppTextStyles.bodyMedium;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.outlineVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '${reason?.label ?? i18n.resendReasonFallbackTitle}:',
            textAlign: TextAlign.center,
            style: textStyle.copyWith(fontWeight: FontWeight.w600),
          ),
          if (observation.isNotEmpty) ...[
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final painter = TextPainter(
                  text: TextSpan(text: observation, style: textStyle),
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                )..layout(maxWidth: constraints.maxWidth);
                final overflows = painter.didExceedMaxLines;

                return Column(
                  children: [
                    Text(
                      observation,
                      textAlign: TextAlign.center,
                      style: textStyle,
                      maxLines: _expanded ? null : 1,
                      overflow: _expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                    if (overflows)
                      GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            _expanded
                                ? i18n.resendReasonReadLess
                                : i18n.resendReasonReadMore,
                            style: textStyle.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
