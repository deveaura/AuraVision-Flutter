// violations_state.dart
part of 'violations_cubit.dart';

enum ViolationsStatus { initial, loading, loaded, error }

final class ViolationsState extends Equatable {
  final ViolationsStatus status;
  final List<ViolationModel> violations;
  final String? errorMessage;

  const ViolationsState({
    this.status = ViolationsStatus.initial,
    this.violations = const [],
    this.errorMessage,
  });

  ViolationsState copyWith({
    ViolationsStatus? status,
    List<ViolationModel>? violations,
    String? errorMessage,
  }) {
    return ViolationsState(
      status: status ?? this.status,
      violations: violations ?? this.violations,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, violations, errorMessage];
}
