import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../../domain/entities/enrollment_enums.dart';
import '../../../../../../main/i18n/app_i18n.dart';
import '../../../../../components/ebolsa_button.dart';
import '../../../../../components/ebolsa_info_bottom_sheet.dart';
import '../../../../../components/ebolsa_member_card.dart';
import '../../../../../components/ebolsa_step_header.dart';
import '../../../../../helpers/money_formatter.dart';
import '../../../../../helpers/themes/themes.dart';
import '../member_registration_sub_step_config.dart';
import '../member_registration_view_model.dart';

class MemberRegistrationFamilyMembersSubStep extends StatelessWidget {
  const MemberRegistrationFamilyMembersSubStep({
    super.key,
    required this.vm,
    required this.onAddMember,
    required this.onEditMember,
    required this.onDeleteMember,
  });

  final MemberRegistrationViewModel vm;
  final VoidCallback onAddMember;
  final void Function(int index) onEditMember;
  final void Function(int index) onDeleteMember;

  String? _memberTag(Map<String, dynamic> member) {
    final i18n = AppI18n.current;
    final tags = <String>[
      if (member['isResponsible'] == true) i18n.scholarshipResponsibleTag,
      if (member['isScholarshipCandidate'] == true)
        i18n.scholarshipCandidateTag,
    ];
    if (tags.isEmpty) return null;
    return tags.join(' · ');
  }

  String _calculateAge(String? dob) {
    if (dob == null || dob.isEmpty) return '-';
    try {
      final date = DateFormat('dd/MM/yyyy').parse(dob);
      final now = DateTime.now();
      int age = now.year - date.year;
      if (now.month < date.month ||
          (now.month == date.month && now.day < date.day)) {
        age--;
      }
      return '$age';
    } catch (_) {
      return '-';
    }
  }

  double _calculateIncome(Map<String, dynamic> member) {
    double total = 0;

    // Ocupações
    final occupations = member['occupations'];
    if (occupations is List) {
      for (final o in occupations) {
        total += MoneyFormatter.parse(
          o['monthlyIncome'] ?? o['headerTitle'] ?? '0',
        );
      }
    }

    final otherIncomes = member['otherIncomes'];
    if (otherIncomes is List) {
      total += vm.grossIncomeFromOtherIncomes(otherIncomes);
    }

    return total;
  }

  Widget _buildStepHeader(BuildContext context) {
    final config = memberRegistrationSubStepConfig(4);

    return EbolsaStepHeader(
      key: ValueKey('member-registration-header-4'),
      title: config.headerTitle,
      description: config.headerDescription,
      descriptionWidget: config.headerDescriptionWidget,
      trailing: config.showFamilyInfoIcon
          ? GestureDetector(
              onTap: () => EbolsaInfoBottomSheet.show(
                context,
                iconData: Icons.info_outline,
                iconColor: AppColors.warning,
                sections: [
                  EbolsaInfoSection(
                    title: AppI18n.current.familyInfoGroupTitle,
                    description: AppI18n.current.familyInfoGroupDescription,
                  ),
                  EbolsaInfoSection(
                    title: AppI18n.current.familyInfoIncomeTitle,
                    description: AppI18n.current.familyInfoIncomeDescription,
                  ),
                  EbolsaInfoSection(
                    title: AppI18n.current.familyInfoKinshipTitle,
                    description: AppI18n.current.familyInfoKinshipDescription,
                  ),
                ],
                closeLabel: AppI18n.current.noticesTermsCloseAction,
              ),
              child: const Icon(
                Icons.info_outline,
                color: AppColors.warning,
                size: 24,
              ),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildStepHeader(context),
        const SizedBox(height: 16),
        EbolsaButton(
          height: 48,
          borderRadius: 8,
          backgroundColor: AppColors.secondaryContainer,
          onPressed: onAddMember,
          label: '+ Adicionar membro familiar',
          textStyle: AppTextStyles.ebolsaTitleMedium.copyWith(
            color: AppColors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 16),
        if (vm.higherEducationFamilyHint != null) ...[
          Text(
            vm.higherEducationFamilyHint!,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.warningLight),
          ),
          const SizedBox(height: 16),
        ],
        if (vm.addedFamilyMembers.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Nenhum membro registrado ainda.',
                style: AppTextStyles.bodyMedium,
              ),
            ),
          )
        else
          for (var i = 0; i < vm.addedFamilyMembers.length; i++) ...[
            EbolsaMemberCard(
              isResponsible: vm.addedFamilyMembers[i]['isResponsible'],
              headerTitle: null,
              tag: _memberTag(vm.addedFamilyMembers[i]),
              title: vm.addedFamilyMembers[i]['name']?.toString() ?? '',
              subtitle:
                  null, //vm.addedFamilyMembers[i]['maritalStatus']?.toString(),
              content: [
                Text('CPF: ${vm.addedFamilyMembers[i]['cpf'] ?? ''}',
                    style: AppTextStyles.labelMedium),
                const SizedBox(height: 2),
                Text('Dt. Nascimento: ${vm.addedFamilyMembers[i]['dob'] ?? ''}',
                    style: AppTextStyles.labelMedium),
                const SizedBox(height: 2),
                Text('Idade: ${_calculateAge(vm.addedFamilyMembers[i]['dob'])}',
                    style: AppTextStyles.labelMedium),
                const SizedBox(height: 2),
                Text(
                    'Estado Civil: ${vm.addedFamilyMembers[i]['maritalStatus'] ?? ''}',
                    style: AppTextStyles.labelMedium),
                const SizedBox(height: 2),
                Text(
                  'Parentesco: ${vm.addedFamilyMembers[i]['isResponsible'] == true ? 'Responsável' : KinshipType.fromValue(vm.addedFamilyMembers[i]['kinshipType'] as int?)?.label ?? '-'}',
                  style: AppTextStyles.labelMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  'Renda Bruta: ${MoneyFormatter.format(_calculateIncome(vm.addedFamilyMembers[i]))}',
                  style: AppTextStyles.labelMedium,
                ),
              ],
              onEdit: () => onEditMember(i),
              onDelete: () => onDeleteMember(i),
            ),
          ],
      ],
    );
  }
}
