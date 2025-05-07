part of 'cameras_cubit.dart';

enum CamerasStatus { initial, loading, loaded, loadingMore, error }

final class CamerasState extends Equatable {
  final CamerasStatus status;
  final CamerasByCampusModel? model;
  final String? activeSearch;
  final int? activeFloorFilter;
  final String? errorMessage;

  const CamerasState({
    required this.status,
    required this.model,
    required this.activeSearch,
    required this.activeFloorFilter,
    required this.errorMessage,
  });

  factory CamerasState.initial() => CamerasState(
    status: CamerasStatus.initial,
    model: null,
    activeSearch: null,
    activeFloorFilter: null,
    errorMessage: null,
  );

  CamerasState copyWith({
    CamerasStatus? status,
    CamerasByCampusModel? model,
    required String? activeSearch,
    required int? activeFloorFilter,
    String? errorMessage,
  }) {
    return CamerasState(
      status: status ?? this.status,
      model: model ?? this.model,
      activeSearch: activeSearch,
      activeFloorFilter: activeFloorFilter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    model,
    activeSearch,
    activeFloorFilter,
    errorMessage,
  ];
}
