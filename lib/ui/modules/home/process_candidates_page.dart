import 'package:flutter/material.dart';

import '../../../data/http/http_client.dart';
import '../../../domain/entities/candidate_entity.dart';
import '../../../domain/entities/process_enums.dart';
import '../../../domain/entities/scholarship_entity.dart';
import '../../../domain/entities/students_entity.dart';
import '../../../main/factories/usecases/enrollment/enrollment_usecase_factories.dart';
import '../../../main/i18n/app_i18n.dart';
import '../../helpers/themes/themes.dart';
import 'components/cards/processes_cards_result.dart';

class ProcessCandidatesPage extends StatefulWidget {
  final ScholarshipEntity scholarship;

  const ProcessCandidatesPage({super.key, required this.scholarship});

  @override
  State<ProcessCandidatesPage> createState() => _ProcessCandidatesPageState();
}

class _ProcessCandidatesPageState extends State<ProcessCandidatesPage> {
  final _loadForm = makeRemoteLoadScholarshipForm();

  List<_CandidateCard> _candidates = const [];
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
      final form = await _loadForm.load(widget.scholarship.id);
      if (!mounted) return;
      setState(() {
        _candidates = _cardsFrom(
          form?.candidates ?? const [],
          widget.scholarship.students ?? const [],
        );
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

  List<_CandidateCard> _cardsFrom(
    List<CandidateEntity> candidates,
    List<StudentsEntity> students,
  ) {
    if (candidates.isNotEmpty) {
      return candidates
          .map(
            (candidate) => _CandidateCard(
              name: _text(candidate.name),
              school: _text(candidate.schoolName),
              course: _text(candidate.gradeName),
              processCode: _text(
                candidate.processCode ??
                    widget.scholarship.registrationSequence?.toString(),
              ),
              result: _resultStatus(candidate.resultStatus),
              enrollmentStatus:
                  _registrationStatus(candidate.registrationStatus),
              enrollmentDeadline: candidate.enrollmentDeadline,
              concessionTerm: candidate.concessionTerm,
            ),
          )
          .toList();
    }

    return students
        .map(
          (student) => _CandidateCard(
            name: _text(student.name),
            school: '-',
            course: '-',
            processCode: _text(
              widget.scholarship.registrationSequence?.toString(),
            ),
            result: null,
            enrollmentStatus: _registrationStatus(student.status),
          ),
        )
        .toList();
  }

  String _text(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? '-' : text;
  }

  ResultStatus? _resultStatus(int? value) {
    if (value == null) return null;
    for (final status in ResultStatus.values) {
      if (status.value == value) return status;
    }
    return null;
  }

  RegistrationStatus? _registrationStatus(int? value) {
    if (value == null) return null;
    for (final status in RegistrationStatus.values) {
      if (status.value == value) return status;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final appStrings = AppI18n.current;

    return Scaffold(
      appBar: AppBar(
        title: Text(appStrings.processDetailCandidates),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appStrings.processCandidatesTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    appStrings.processCandidatesSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null)
                    _Message(
                      message: _error!,
                      actionLabel: appStrings.tryAgain,
                      onAction: _load,
                    )
                  else if (_candidates.isEmpty)
                    Text(
                      appStrings.processCandidatesEmpty,
                      style: Theme.of(context).textTheme.bodyLarge,
                    )
                  else
                    ..._candidates.map(
                      (candidate) => ProcessCardResult(
                        studentName: candidate.name,
                        schoolUnit: candidate.school,
                        course: candidate.course,
                        processCode: candidate.processCode,
                        result: candidate.result,
                        enrollmentStatus: candidate.enrollmentStatus,
                        enrollmentDeadline: candidate.enrollmentDeadline,
                        concessionTerm: candidate.concessionTerm,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _CandidateCard {
  final String name;
  final String school;
  final String course;
  final String processCode;
  final ResultStatus? result;
  final RegistrationStatus? enrollmentStatus;
  final DateTime? enrollmentDeadline;
  final ConcessionTermStatus? concessionTerm;

  const _CandidateCard({
    required this.name,
    required this.school,
    required this.course,
    required this.processCode,
    required this.result,
    required this.enrollmentStatus,
    this.enrollmentDeadline,
    this.concessionTerm,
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
