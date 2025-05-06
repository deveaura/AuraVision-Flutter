part of 'home_cubit.dart';

enum HomeStatus { initial, pageChanged, connecting, connected, error }

enum CurrentHomePage {
  pendingViolations,
  cameras,
  processedViolations,
  profile,
}

final class HomeState extends Equatable {
  final HomeStatus status;
  final CurrentHomePage currentPage;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.currentPage = CurrentHomePage.pendingViolations,
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    CurrentHomePage? currentPage,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      currentPage: currentPage ?? this.currentPage,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, currentPage, errorMessage];
}
