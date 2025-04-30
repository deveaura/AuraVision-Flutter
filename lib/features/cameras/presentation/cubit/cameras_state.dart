part of 'cameras_cubit.dart';

enum CamerasStatus { initial, loading, loaded, error }

final class CamerasState extends Equatable {
  final CamerasStatus status;
  final CamerasByCampusModel? model;
  final String? errorMessage;

  const CamerasState({
    this.status = CamerasStatus.initial,
    this.model,
    this.errorMessage,
  });

  CamerasState copyWith({
    CamerasStatus? status,
    CamerasByCampusModel? model,
    String? errorMessage,
  }) {
    return CamerasState(
      status: status ?? this.status,
      model: model ?? this.model,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, model, errorMessage];
}
