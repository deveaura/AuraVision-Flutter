part of 'processed_violations_cubit.dart';

enum ProcessedViolationsStatus { initial, loading, loaded, loadingMore, error }

final class ProcessedViolationsState extends Equatable {
  final ProcessedViolationsStatus status;
  final ProcessedViolationsModel? model;
  final ViolationTypes? activeTypeFilter;
  final TimeFilterTypes? activeTimeFilter;
  final String? errorMessage;

  const ProcessedViolationsState({
    required this.status,
    required this.model,
    required this.activeTypeFilter,
    required this.activeTimeFilter,
    required this.errorMessage,
  });

  factory ProcessedViolationsState.initial() => ProcessedViolationsState(
    status: ProcessedViolationsStatus.initial,
    model: null,
    activeTypeFilter: null,
    activeTimeFilter: null,
    errorMessage: null,
  );

  ProcessedViolationsState copyWith({
    ProcessedViolationsStatus? status,
    ProcessedViolationsModel? model,
    required ViolationTypes? activeTypeFilter,
    required TimeFilterTypes? activeTimeFilter,
    String? errorMessage,
  }) {
    return ProcessedViolationsState(
      status: status ?? this.status,
      model: model ?? this.model,
      activeTypeFilter: activeTypeFilter,
      activeTimeFilter: activeTimeFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    model,
    activeTypeFilter,
    activeTimeFilter,
    errorMessage,
  ];
}
