import '../../../../domain/usecases/candidate/delete_candidate_usecase.dart';
import '../../../../domain/usecases/candidate/load_academic_courses_usecase.dart';
import '../../../../domain/usecases/candidate/load_process_period_schools_usecase.dart';
import '../../../../domain/usecases/candidate/save_candidate_usecase.dart';
import '../../../../domain/usecases/documents/complete_resubmission_usecase.dart';
import '../../../../domain/usecases/documents/load_declaration_template_file_usecase.dart';
import '../../../../domain/usecases/documents/load_declaration_templates_usecase.dart';
import '../../../../domain/usecases/documents/load_proof_document_file_url_usecase.dart';
import '../../../../domain/usecases/documents/load_proof_document_review_usecase.dart';
import '../../../../domain/usecases/documents/load_proofs_usecase.dart';
import '../../../../domain/usecases/documents/upload_proof_document_usecase.dart';
import '../../../../domain/usecases/enrollment/cancel_scholarship_usecase.dart';
import '../../../../domain/usecases/enrollment/delete_family_member_usecase.dart';
import '../../../../domain/usecases/enrollment/load_asset_types_usecase.dart';
import '../../../../domain/usecases/enrollment/load_cancellation_types_usecase.dart';
import '../../../../domain/usecases/enrollment/load_extra_income_types_usecase.dart';
import '../../../../domain/usecases/enrollment/load_nationalities_usecase.dart';
import '../../../../domain/usecases/enrollment/load_occupation_types_usecase.dart';
import '../../../../domain/usecases/enrollment/load_scholarship_form_usecase.dart';
import '../../../../domain/usecases/enrollment/load_special_needs_usecase.dart';
import '../../../../domain/usecases/enrollment/lookup_person_usecase.dart';
import '../../../../domain/usecases/enrollment/lookup_zip_code_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_1_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_2_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_3_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_4_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_5_usecase.dart';
import '../../../../domain/usecases/enrollment/save_step_6_usecase.dart';
import '../../../../domain/usecases/enrollment/set_scholarship_step_usecase.dart';
import '../../../../infra/repositories/candidate/remote_delete_candidate_usecase.dart';
import '../../../../infra/repositories/candidate/remote_load_academic_courses_usecase.dart';
import '../../../../infra/repositories/candidate/remote_load_process_period_schools_usecase.dart';
import '../../../../infra/repositories/candidate/remote_save_candidate_usecase.dart';
import '../../../../infra/repositories/documents/remote_complete_resubmission_usecase.dart';
import '../../../../infra/repositories/documents/remote_load_declaration_template_file_usecase.dart';
import '../../../../infra/repositories/documents/remote_load_declaration_templates_usecase.dart';
import '../../../../infra/repositories/documents/remote_load_proof_document_file_url_usecase.dart';
import '../../../../infra/repositories/documents/remote_load_proof_document_review_usecase.dart';
import '../../../../infra/repositories/documents/remote_load_proofs_usecase.dart';
import '../../../../infra/repositories/documents/remote_upload_proof_document_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_cancel_scholarship_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_delete_family_member_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_asset_types_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_cancellation_types_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_extra_income_types_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_nationalities_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_occupation_types_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_scholarship_form_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_load_special_needs_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_lookup_person_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_lookup_zip_code_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_family_member_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_1_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_2_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_3_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_4_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_5_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_save_step_6_usecase.dart';
import '../../../../infra/repositories/enrollment/remote_set_scholarship_step_usecase.dart';
import '../../http/http_factories.dart';

SaveStep1Usecase makeRemoteSaveStep1() => RemoteSaveStep1Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadScholarshipFormUsecase makeRemoteLoadScholarshipForm() =>
    RemoteLoadScholarshipFormUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LookupZipCodeUsecase makeRemoteLookupZipCode() => RemoteLookupZipCodeUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

RemoteSaveFamilyMemberUsecase makeRemoteSaveFamilyMember() =>
    RemoteSaveFamilyMemberUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

DeleteFamilyMemberUsecase makeRemoteDeleteFamilyMember() =>
    RemoteDeleteFamilyMemberUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LookupPersonUsecase makeRemoteLookupPerson() => RemoteLookupPersonUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadSpecialNeedsUsecase makeRemoteLoadSpecialNeeds() =>
    RemoteLoadSpecialNeedsUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadOccupationTypesUsecase makeRemoteLoadOccupationTypes() =>
    RemoteLoadOccupationTypesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadNationalitiesUsecase makeRemoteLoadNationalities() =>
    RemoteLoadNationalitiesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadExtraIncomeTypesUsecase makeRemoteLoadExtraIncomeTypes() =>
    RemoteLoadExtraIncomeTypesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveStep2Usecase makeRemoteSaveStep2() => RemoteSaveStep2Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadAssetTypesUsecase makeRemoteLoadAssetTypes() => RemoteLoadAssetTypesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveStep3Usecase makeRemoteSaveStep3() => RemoteSaveStep3Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveStep4Usecase makeRemoteSaveStep4() => RemoteSaveStep4Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SetScholarshipStepUsecase makeRemoteSetScholarshipStep() =>
    RemoteSetScholarshipStepUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadCancellationTypesUsecase makeRemoteLoadCancellationTypes() =>
    RemoteLoadCancellationTypesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

CancelScholarshipUsecase makeRemoteCancelScholarship() =>
    RemoteCancelScholarshipUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadProcessPeriodSchoolsUsecase makeRemoteLoadProcessPeriodSchools() =>
    RemoteLoadProcessPeriodSchoolsUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadAcademicCoursesUsecase makeRemoteLoadAcademicCourses() =>
    RemoteLoadAcademicCoursesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveCandidateUsecase makeRemoteSaveCandidate() => RemoteSaveCandidateUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

DeleteCandidateUsecase makeRemoteDeleteCandidate() =>
    RemoteDeleteCandidateUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadProofsUsecase makeRemoteLoadProofs() => RemoteLoadProofsUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

UploadProofDocumentUsecase makeRemoteUploadProofDocument() =>
    RemoteUploadProofDocumentUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadDeclarationTemplateFileUsecase makeRemoteLoadDeclarationTemplateFile() =>
    RemoteLoadDeclarationTemplateFileUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadDeclarationTemplatesUsecase makeRemoteLoadDeclarationTemplates() =>
    RemoteLoadDeclarationTemplatesUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadProofDocumentFileUrlUsecase makeRemoteLoadProofDocumentFileUrl() =>
    RemoteLoadProofDocumentFileUrlUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveStep5Usecase makeRemoteSaveStep5() => RemoteSaveStep5Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

SaveStep6Usecase makeRemoteSaveStep6() => RemoteSaveStep6Usecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

LoadProofDocumentReviewUsecase makeRemoteLoadProofDocumentReview() =>
    RemoteLoadProofDocumentReviewUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );

CompleteResubmissionUsecase makeRemoteCompleteResubmission() =>
    RemoteCompleteResubmissionUsecase(
      httpClient: makeAuthorizeHttpClientDecorator(),
    );
