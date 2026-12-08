import 'package:flutter/material.dart';

import '../../../main/i18n/app_i18n.dart';
import '../../components/components.dart';
import '../../helpers/themes/themes.dart';
import '../new_request/steps/documents/document_group_item.dart';
import 'helpers/resend_group.dart';

class ResendGroupPage extends StatefulWidget {
  final String groupId;
  final ResendGroup? Function(String groupId) findGroup;
  final Future<void> Function(ResendItem item) onOpenItem;

  const ResendGroupPage({
    super.key,
    required this.groupId,
    required this.findGroup,
    required this.onOpenItem,
  });

  @override
  State<ResendGroupPage> createState() => _ResendGroupPageState();
}

class _ResendGroupPageState extends State<ResendGroupPage> {
  Future<void> _open(ResendItem item) async {
    await widget.onOpenItem(item);
    if (mounted) setState(() {});
  }

  String _appBarTitle(AppI18n i18n, ResendGroup group) {
    return switch (group.type) {
      DocumentGroupType.candidate => i18n.candidateStepTitle,
      DocumentGroupType.member => i18n.kinshipLabel,
      DocumentGroupType.family => group.title,
    };
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final group = widget.findGroup(widget.groupId);

    if (group == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitle(i18n, group)),
        centerTitle: true,
        leading: const BackButton(color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 24),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(group.title, style: AppTextStyles.titleLarge),
                        const SizedBox(height: 8),
                        Text(i18n.resendGroupSubtitle,
                            style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  for (final item in group.items) ...[
                    _ResendItemRow(item: item, onTap: () => _open(item)),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Color(0xFFCAC4D0),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: EbolsaButton(
                onPressed: () => Navigator.of(context).pop(),
                label: i18n.documentsBackToDocumentsAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResendItemRow extends StatelessWidget {
  final ResendItem item;
  final VoidCallback onTap;

  const _ResendItemRow({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n.current;
    final onlyNew =
        item.pendingSlots.length == 1 && !item.pendingSlots.first.hasFile;

    return InkWell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Row(
          children: [
            EbolsaCheckProofsIcons(
              needsReview: !item.isResent,
              isComplete: item.isResent,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(item.title, style: AppTextStyles.bodyLarge)),
            //if (!item.isResent) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                minimumSize: Size.zero,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: AppColors.onSurface,
                side: const BorderSide(color: AppColors.outline),
                shape: const StadiumBorder(),
              ),
              child: Text(
                item.isResent
                    ? i18n.documentEditAction
                    : onlyNew
                        ? i18n.documentSendAction
                        : i18n.resendAction,
                style: AppTextStyles.labelLarge,
              ),
            ),
            //],
          ],
        ),
      ),
    );
  }
}
