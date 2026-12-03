import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../main/i18n/app_i18n.dart';
import '../../../../helpers/themes/themes.dart';
import 'document_proof_preview_page.dart';

enum ProofPickSource { camera, gallery, documents }

class ProofFilePicker {
  const ProofFilePicker._();

  static Future<List<DocumentProofPreviewResult>> pick(
    BuildContext context,
  ) async {
    final source = await _showSourceSheet(context);
    if (source == null || !context.mounted) return const [];
    switch (source) {
      case ProofPickSource.camera:
        return _fromCamera(context);
      case ProofPickSource.gallery:
        return _fromGallery(context);
      case ProofPickSource.documents:
        return _fromDocuments(context);
    }
  }

  static Future<ProofPickSource?> _showSourceSheet(BuildContext context) {
    final i18n = AppI18n.current;

    return showModalBottomSheet<ProofPickSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: PickSourceCard(
                        icon: AppIcons.cameraIcon,
                        label: i18n.documentProofTakePhoto,
                        onTap: () =>
                            Navigator.of(ctx).pop(ProofPickSource.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PickSourceCard(
                        icon: AppIcons.imageIcon,
                        label: i18n.documentProofSelectImage,
                        onTap: () =>
                            Navigator.of(ctx).pop(ProofPickSource.gallery),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PickSourceCard(
                        icon: AppIcons.pdfFileIcon,
                        label: i18n.documentProofSelectDocument,
                        onTap: () =>
                            Navigator.of(ctx).pop(ProofPickSource.documents),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<List<DocumentProofPreviewResult>> _fromCamera(
    BuildContext context,
  ) async {
    final status = await Permission.camera.request();
    if (!status.isGranted || !context.mounted) return const [];
    try {
      final pictures = await _withLoader(
          context, () => CunningDocumentScanner.getPictures());
      if (pictures == null) return const [];
      return [
        for (final p in pictures)
          DocumentProofPreviewResult(fileName: p.split('/').last, filePath: p),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<List<DocumentProofPreviewResult>> _fromGallery(
    BuildContext context,
  ) async {
    final result = await _withLoader(
      context,
      () => FilePicker.pickFiles(type: FileType.image, allowMultiple: true),
    );
    if (result == null) return const [];
    return [
      for (final f in result.files)
        DocumentProofPreviewResult(fileName: f.name, filePath: f.path),
    ];
  }

  static Future<List<DocumentProofPreviewResult>> _fromDocuments(
    BuildContext context,
  ) async {
    final result = await _withLoader(
      context,
      () => FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        allowMultiple: true,
      ),
    );
    if (result == null) return const [];
    return [
      for (final f in result.files)
        DocumentProofPreviewResult(fileName: f.name, filePath: f.path),
    ];
  }

  static Future<T> _withLoader<T>(
    BuildContext context,
    Future<T> Function() action,
  ) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
    try {
      return await action();
    } finally {
      navigator.pop();
    }
  }
}

// MOVER para cá a classe `_PickSourceCard` que está no fim do
// document_group_detail_page.dart, renomeando para `PickSourceCard`.

class PickSourceCard extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const PickSourceCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AppColors.primaryOutline,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                icon,
                width: 24,
                height: 24,
                color: AppColors.onSurface,
              ),
              const SizedBox(height: 20),
              Text(
                label,
                textAlign: TextAlign.left,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
