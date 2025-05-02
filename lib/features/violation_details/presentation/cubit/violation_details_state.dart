part of 'violation_details_cubit.dart';

enum ViolationDetailsStatus {
  initial,
  updateCarousel,
  submitting,
  error,
  submitted,
}

final class ViolationDetailsState extends Equatable {
  final ViolationDetailsStatus status;
  final ViolationModel violation;
  final List<Uint8List> images;
  final String? errorMessage;

  const ViolationDetailsState({
    this.status = ViolationDetailsStatus.initial,
    this.images = const [],
    this.errorMessage,
    required this.violation,
  });

  ViolationDetailsState copyWith({
    ViolationDetailsStatus? status,
    ViolationModel? violation,
    List<Uint8List>? images,
    String? errorMessage,
  }) {
    return ViolationDetailsState(
      status: status ?? this.status,
      images: images ?? this.images,
      violation: violation ?? this.violation,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, violation, images];
}
