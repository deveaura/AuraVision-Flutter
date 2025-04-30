part of 'profile_cubit.dart';

enum ProfileStatus { initial, loading, loaded, error }

final class ProfileState extends Equatable {
  final ProfileStatus status;
  final ProfileModel? model;
  final String? errorMessage;
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.model,
    this.errorMessage,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileModel? model,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      model: model ?? this.model,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, model, errorMessage];
}
