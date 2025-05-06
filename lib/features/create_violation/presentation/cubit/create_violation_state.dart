part of 'create_violation_cubit.dart';

enum CreateViolationStatus {
  initial,
  updateCarousel,
  changeViolation,
  submitting,
  submitted,
  error,
}

final class CreateViolationState extends Equatable {
  final CreateViolationStatus status;
  final ViolationTypes? violationType;
  final List<Uint8List> images;
  final List<String> studentIds;
  final String? errorMessage;
  const CreateViolationState({
    this.status = CreateViolationStatus.initial,
    this.violationType,
    this.images = const [],
    this.studentIds = const [],
    this.errorMessage,
  });

  CreateViolationState copyWith({
    CreateViolationStatus? status,
    ViolationTypes? violationType,
    List<Uint8List>? images,
    List<String>? studentIds,
    String? errorMessage,
  }) {
    return CreateViolationState(
      status: status ?? this.status,
      violationType: violationType ?? this.violationType,
      images: images ?? this.images,
      studentIds: studentIds ?? this.studentIds,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    violationType,
    images,
    studentIds,
    errorMessage,
  ];
}
