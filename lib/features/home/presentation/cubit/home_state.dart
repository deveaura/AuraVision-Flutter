part of 'home_cubit.dart';

enum HomeStatus { initial, pageChanged, connecting, connected, error }

final class HomeState extends Equatable {
  final HomeStatus status;
  final int selectedPage;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.selectedPage = 0,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    int? selectedPage,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      selectedPage: selectedPage ?? this.selectedPage,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, selectedPage, errorMessage];
}
