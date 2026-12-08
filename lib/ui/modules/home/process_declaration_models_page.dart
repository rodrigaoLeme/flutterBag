import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../data/http/http_client.dart';
import '../../../domain/entities/declaration_template_entity.dart';
import '../../../domain/usecases/documents/load_declaration_templates_usecase.dart';
import '../../../main/factories/usecases/enrollment/enrollment_usecase_factories.dart';
import '../../../main/i18n/app_i18n.dart';
import '../../helpers/themes/themes.dart';
import '../new_request/steps/documents/declaration_template_page.dart';

class ProcessDeclarationModelsPage extends StatefulWidget {
  final String scholarshipId;

  const ProcessDeclarationModelsPage({
    super.key,
    required this.scholarshipId,
  });

  @override
  State<ProcessDeclarationModelsPage> createState() =>
      _ProcessDeclarationModelsPageState();
}

class _ProcessDeclarationModelsPageState
    extends State<ProcessDeclarationModelsPage> {
  final _loadTemplates = makeRemoteLoadDeclarationTemplates();

  List<DeclarationTemplateEntity> _models = const [];
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final templates = await _loadTemplates.load(widget.scholarshipId);
      if (!mounted) return;
      setState(() {
        _models = templates;
        _isLoading = false;
      });
    } on LoadDeclarationTemplatesException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _isLoading = false;
      });
    } on HttpError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error == HttpError.noConnectivity
            ? AppI18n.current.errorNoInternet
            : AppI18n.current.errorUnexpected;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.title.isNotEmpty
            ? error.title
            : AppI18n.current.errorUnexpected;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = AppI18n.current.errorUnexpected;
        _isLoading = false;
      });
    }
  }

  void _openModel(DeclarationTemplateEntity model) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DeclarationTemplatePage(
          scholarshipId: widget.scholarshipId,
          declarationTemplateId: model.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appStrings = AppI18n.current;

    return Scaffold(
      appBar: AppBar(
        title: Text(appStrings.processDetailDeclarationModels),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appStrings.processDeclarationModelsTitle,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appStrings.processDeclarationModelsSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  if (_error != null)
                    _Message(
                      message: _error!,
                      actionLabel: appStrings.tryAgain,
                      onAction: _load,
                    )
                  else if (_models.isEmpty)
                    Text(
                      appStrings.processDeclarationModelsEmpty,
                      style: Theme.of(context).textTheme.bodyLarge,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _models.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.dividerLight,
                      ),
                      itemBuilder: (context, index) {
                        final model = _models[index];
                        return _DeclarationModelItem(
                          model: model,
                          onDownload: () => _openModel(model),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}

class _DeclarationModelItem extends StatelessWidget {
  final DeclarationTemplateEntity model;
  final VoidCallback onDownload;

  const _DeclarationModelItem({
    required this.model,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final name = model.name.isEmpty
        ? AppI18n.current.documentTemplateAppBarTitle
        : model.name;

    return InkWell(
      onTap: onDownload,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(
              AppIcons.pdfFileIcon,
              width: 24,
              height: 24,
              color: AppColors.onSurface,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.onSurface,
                      height: 1.5,
                    ),
              ),
            ),
            const SizedBox(width: 12),
            SvgPicture.asset(
              AppIcons.downloadIcon,
              width: 24,
              height: 24,
              color: AppColors.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _Message({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 12),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
