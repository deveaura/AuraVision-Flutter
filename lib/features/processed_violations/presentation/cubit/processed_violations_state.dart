part of 'processed_violations_cubit.dart';

enum ProcessedViolationsStatus {
  initial,
  loading,
  loaded,
  error,
  typeFiltersChange,
  timeFiltersChange,
  loadingMore,
}

final class ProcessedViolationsState extends Equatable {
  final ProcessedViolationsStatus status;
  final ProcessedViolationsModel? model;
  final bool hasMoreData;
  final ViolationTypes? activeTypeFilter;
  final TimeFilterTypes? activeTimeFilter;
  final String? errorMessage;

  const ProcessedViolationsState({
    required this.status,
    required this.model,
    required this.hasMoreData,
    required this.activeTypeFilter,
    required this.activeTimeFilter,
    required this.errorMessage,
  });

  factory ProcessedViolationsState.initial() {
    return ProcessedViolationsState(
      status: ProcessedViolationsStatus.initial,
      model: null,
      hasMoreData: false,
      activeTypeFilter: null,
      activeTimeFilter: null,
      errorMessage: null,
    );
  }

  ProcessedViolationsState copyWith({
    ProcessedViolationsStatus? status,
    ProcessedViolationsModel? model,
    bool? hasMoreData,
    ViolationTypes? activeTypeFilter,
    TimeFilterTypes? activeTimeFilter,
    String? errorMessage,
  }) {
    if (activeTypeFilter != null) {
      if (activeTypeFilter == this.activeTypeFilter) {
        activeTypeFilter = null;
      }
      return ProcessedViolationsState(
        status: status ?? this.status,
        model: model ?? this.model,
        hasMoreData: hasMoreData ?? this.hasMoreData,
        activeTypeFilter: activeTypeFilter,
        activeTimeFilter: activeTimeFilter ?? this.activeTimeFilter,
        errorMessage: errorMessage ?? this.errorMessage,
      );
    }
    if (activeTimeFilter != null) {
      if (activeTimeFilter == this.activeTimeFilter) {
        activeTimeFilter = null;
      }
      return ProcessedViolationsState(
        status: status ?? this.status,
        model: model ?? this.model,
        hasMoreData: hasMoreData ?? this.hasMoreData,
        activeTypeFilter: activeTypeFilter ?? this.activeTypeFilter,
        activeTimeFilter: activeTimeFilter,
        errorMessage: errorMessage ?? this.errorMessage,
      );
    }
    return ProcessedViolationsState(
      status: status ?? this.status,
      model: model ?? this.model,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      activeTypeFilter: activeTypeFilter ?? this.activeTypeFilter,
      activeTimeFilter: activeTimeFilter ?? this.activeTimeFilter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    model,
    hasMoreData,
    activeTypeFilter,
    activeTimeFilter,
    errorMessage,
  ];
}
