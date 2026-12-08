import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../data/http/http_client.dart';
import '../../../domain/entities/announcement_enums.dart';
import '../../../domain/entities/available_announcement_entity.dart';
import '../../../domain/entities/scholarship_entity.dart';
import '../../../domain/usecases/notices/load_available_announcements.dart';
import '../../../main/factories/pages/notices_terms/notice_document_page_factory.dart';
import '../../../main/factories/usecases/notices/load_available_announcements_factory.dart';
import '../../../main/i18n/app_i18n.dart';
import '../../helpers/themes/themes.dart';
import '../notices_terms/notice_document_page.dart';
import 'components/cards/processes_cards_terms_and_notices.dart';

class ProcessTermsPage extends StatefulWidget {
  final ScholarshipEntity scholarship;

  const ProcessTermsPage({super.key, required this.scholarship});

  @override
  State<ProcessTermsPage> createState() => _ProcessTermsPageState();
}

class _ProcessTermsPageState extends State<ProcessTermsPage> {
  final _loadAnnouncements = makeRemoteLoadAvailableAnnouncements();

  List<_NoticeItem> _notices = const [];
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
      final announcements = await _loadRelated();
      if (!mounted) return;
      setState(() {
        _notices = _itemsFrom(announcements);
        _isLoading = false;
      });
    } on LoadAvailableAnnouncementsException catch (error) {
      if (!mounted) return;
      setState(() {
        _notices = _fallbackItems();
        _error = _notices.isEmpty ? error.message : null;
        _isLoading = false;
      });
    } on HttpError catch (error) {
      if (!mounted) return;
      setState(() {
        _notices = _fallbackItems();
        _error = _notices.isEmpty
            ? (error == HttpError.noConnectivity
                ? AppI18n.current.errorNoInternet
                : AppI18n.current.errorUnexpected)
            : null;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _notices = _fallbackItems();
        _error = _notices.isEmpty
            ? (error.title.isNotEmpty
                ? error.title
                : AppI18n.current.errorUnexpected)
            : null;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notices = _fallbackItems();
        _error = _notices.isEmpty ? AppI18n.current.errorUnexpected : null;
        _isLoading = false;
      });
    }
  }

  Future<List<AvailableAnnouncementEntity>> _loadRelated() async {
    final year = widget.scholarship.academicYear.toString();
    final preferred = widget.scholarship.processType;
    final types = preferred == null
        ? ProcessType.values
        : [
            preferred,
            ...ProcessType.values.where((type) => type != preferred),
          ];

    final byId = <String, AvailableAnnouncementEntity>{};
    for (final type in types) {
      final page = await _loadAnnouncements.load(
        LoadAvailableAnnouncementsParams(year: year, processType: type),
      );
      for (final announcement in page) {
        byId[announcement.id] = announcement;
      }
    }

    final announcementId = widget.scholarship.announcementId ??
        widget.scholarship.processPeriod?.announcementId;
    if (announcementId == null || announcementId.isEmpty) return const [];

    final related = byId.values.where((announcement) {
      return announcement.id == announcementId ||
          announcement.parentAnnouncementId == announcementId;
    }).toList();

    final parentIds = related
        .map((announcement) => announcement.parentAnnouncementId)
        .whereType<String>()
        .toSet();
    final withParents = [
      ...byId.values
          .where((announcement) => parentIds.contains(announcement.id)),
      ...related,
    ];

    final unique = <String, AvailableAnnouncementEntity>{};
    for (final announcement in withParents) {
      unique[announcement.id] = announcement;
    }
    return unique.values.toList();
  }

  List<_NoticeItem> _itemsFrom(
      List<AvailableAnnouncementEntity> announcements) {
    final byId = {
      for (final announcement in announcements) announcement.id: announcement
    };
    final items = announcements
        .map(
          (announcement) => _NoticeItem(
            id: announcement.id,
            title: _cardTitle(announcement, byId),
            date: announcement.editalReleaseDate,
            level: announcement.educationLevel?.shortLabel ?? '-',
            isEdital:
                announcement.announcementType != AnnouncementType.additiveTerm,
          ),
        )
        .toList();

    if (items.isEmpty) return _fallbackItems();

    items.sort((a, b) {
      if (a.isEdital != b.isEdital) return a.isEdital ? -1 : 1;
      return (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0));
    });
    return items;
  }

  List<_NoticeItem> _fallbackItems() {
    final id = widget.scholarship.announcementId ??
        widget.scholarship.processPeriod?.announcementId;
    if (id == null || id.isEmpty) return const [];

    return [
      _NoticeItem(
        id: id,
        title: _fallbackTitle(
          widget.scholarship.announcementTitle ??
              widget.scholarship.processPeriod?.announcementTitle,
        ),
        date: null,
        level: widget.scholarship.educationLevel?.shortLabel ??
            widget.scholarship.processPeriod?.educationLevel?.shortLabel ??
            '-',
        isEdital: true,
      ),
    ];
  }

  String _cardTitle(
    AvailableAnnouncementEntity announcement,
    Map<String, AvailableAnnouncementEntity> byId,
  ) {
    final strings = AppI18n.current;
    final number = announcement.editalNumber?.trim() ?? '';
    final isAdditive =
        announcement.announcementType == AnnouncementType.additiveTerm;

    if (!isAdditive) {
      if (number.isNotEmpty) return '${strings.noticeLabel} Nº $number';
      return _fallbackTitle(announcement.title);
    }

    final title = announcement.title?.trim() ?? '';
    final termLine = number.isNotEmpty
        ? '${strings.processCardAddendumSentence} Nº $number'
        : (title.isNotEmpty ? title : strings.processCardAddendumSentence);
    final parentId = announcement.parentAnnouncementId;
    final parentNumber =
        parentId == null ? '' : (byId[parentId]?.editalNumber?.trim() ?? '');
    if (parentNumber.isEmpty) return termLine;
    return '$termLine\nao ${strings.noticeLabel} Nº $parentNumber';
  }

  String _fallbackTitle(String? title) {
    final name = title?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return AppI18n.current.noticeLabel;
  }

  void _openNotice(_NoticeItem notice) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NoticeDocumentPage(
          presenter: makeNoticeDocumentPresenter(),
          announcementId: notice.id,
          title: notice.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appStrings = AppI18n.current;
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(appStrings.processDetailNoticesAndTerms),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appStrings.processTermsAndNoticesTitle,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appStrings.processTermsAndNoticesSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null)
                    _Message(
                      message: _error!,
                      actionLabel: appStrings.tryAgain,
                      onAction: _load,
                    )
                  else if (_notices.isEmpty)
                    Text(
                      appStrings.processTermsAndNoticesEmpty,
                      style: Theme.of(context).textTheme.bodyLarge,
                    )
                  else
                    ..._notices.map(
                      (notice) => ProcessCardsTermsAndNotices(
                        announcementTitle: notice.title,
                        announcementDate: notice.date == null
                            ? '-'
                            : dateFormat.format(notice.date!),
                        announcementLevel: notice.level,
                        announcementFileId: notice.id,
                        isEdital: notice.isEdital,
                        onViewNotice: () => _openNotice(notice),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _NoticeItem {
  final String id;
  final String title;
  final DateTime? date;
  final String level;
  final bool isEdital;

  const _NoticeItem({
    required this.id,
    required this.title,
    required this.date,
    required this.level,
    required this.isEdital,
  });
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
