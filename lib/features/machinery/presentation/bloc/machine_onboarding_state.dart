import 'package:equatable/equatable.dart';
import 'package:sarjan_construction/features/machinery/domain/models/machine_api_models.dart';

class MachineOnboardingState extends Equatable {
  final bool isLoadingLookups;
  final bool isLoadingDetail;
  final bool isSaving;
  final bool isUploadingEvidence;
  final bool isSubmitting;
  final bool isQrBusy;
  final List<MachineOptionItem> sites;
  final List<MachineOptionItem> departments;
  final List<MachineOptionItem> categories;
  final List<MachineryProviderItem> providers;
  final List<MachineOptionItem> contractors;
  final List<MachineOptionItem> documentTypes;
  final MachineRecord? machine;
  final MachineQrCard? qrCard;
  final List<MachineSubmission> submissions;
  final List<MachineLifecycleEvent> events;
  final String? successMessage;
  final String? errorMessage;
  final int? errorStatusCode;

  const MachineOnboardingState({
    this.isLoadingLookups = false,
    this.isLoadingDetail = false,
    this.isSaving = false,
    this.isUploadingEvidence = false,
    this.isSubmitting = false,
    this.isQrBusy = false,
    this.sites = const [],
    this.departments = const [],
    this.categories = const [],
    this.providers = const [],
    this.contractors = const [],
    this.documentTypes = const [],
    this.machine,
    this.qrCard,
    this.submissions = const [],
    this.events = const [],
    this.successMessage,
    this.errorMessage,
    this.errorStatusCode,
  });

  MachineOnboardingState copyWith({
    bool? isLoadingLookups,
    bool? isLoadingDetail,
    bool? isSaving,
    bool? isUploadingEvidence,
    bool? isSubmitting,
    bool? isQrBusy,
    List<MachineOptionItem>? sites,
    List<MachineOptionItem>? departments,
    List<MachineOptionItem>? categories,
    List<MachineryProviderItem>? providers,
    List<MachineOptionItem>? contractors,
    List<MachineOptionItem>? documentTypes,
    MachineRecord? machine,
    MachineQrCard? qrCard,
    bool clearQrCard = false,
    List<MachineSubmission>? submissions,
    List<MachineLifecycleEvent>? events,
    String? successMessage,
    bool clearSuccess = false,
    String? errorMessage,
    bool clearError = false,
    int? errorStatusCode,
  }) {
    return MachineOnboardingState(
      isLoadingLookups: isLoadingLookups ?? this.isLoadingLookups,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      isSaving: isSaving ?? this.isSaving,
      isUploadingEvidence: isUploadingEvidence ?? this.isUploadingEvidence,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isQrBusy: isQrBusy ?? this.isQrBusy,
      sites: sites ?? this.sites,
      departments: departments ?? this.departments,
      categories: categories ?? this.categories,
      providers: providers ?? this.providers,
      contractors: contractors ?? this.contractors,
      documentTypes: documentTypes ?? this.documentTypes,
      machine: machine ?? this.machine,
      qrCard: clearQrCard ? null : (qrCard ?? this.qrCard),
      submissions: submissions ?? this.submissions,
      events: events ?? this.events,
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorStatusCode:
          clearError ? null : (errorStatusCode ?? this.errorStatusCode),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingLookups,
        isLoadingDetail,
        isSaving,
        isUploadingEvidence,
        isSubmitting,
        isQrBusy,
        sites,
        departments,
        categories,
        providers,
        contractors,
        documentTypes,
        machine,
        qrCard,
        submissions,
        events,
        successMessage,
        errorMessage,
        errorStatusCode,
      ];
}
