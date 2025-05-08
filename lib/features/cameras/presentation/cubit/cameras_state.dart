part of 'cameras_cubit.dart';

enum CamerasStatus { initial, loading, loaded, loadingMore, error }

final class CamerasState extends Equatable {
  final CamerasStatus status;
  final CamerasByCampusModel? model;
  final bool isSearchEnabled;
  final String? activeSearch;
  final int? activeFloorFilter;
  final String? errorMessage;

  const CamerasState({
    required this.status,
    required this.model,
    required this.isSearchEnabled,
    required this.activeSearch,
    required this.activeFloorFilter,
    required this.errorMessage,
  });

  factory CamerasState.initial() => CamerasState(
    status: CamerasStatus.initial,
    model: null,
    isSearchEnabled: false,
    activeSearch: null,
    activeFloorFilter: null,
    errorMessage: null,
  );

  CamerasState copyWith({
    CamerasStatus? status,
    CamerasByCampusModel? model,
    bool? isSearchEnabled,
    required String? activeSearch,
    required int? activeFloorFilter,
    String? errorMessage,
  }) {
    return CamerasState(
      status: status ?? this.status,
      model: model ?? this.model,
      isSearchEnabled: isSearchEnabled ?? this.isSearchEnabled,
      activeSearch: activeSearch,
      activeFloorFilter: activeFloorFilter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    model,
    isSearchEnabled,
    activeSearch,
    activeFloorFilter,
    errorMessage,
  ];
}
