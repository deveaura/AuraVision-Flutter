part of 'home_cubit.dart';

@immutable
sealed class HomeState extends BaseCubitState {
  final int selectedPage;

  const HomeState({this.selectedPage = 0});

  HomeState copyWith();

  @override
  List<Object?> get props => [selectedPage];
}

final class HomeInitial extends HomeState {
  const HomeInitial();

  @override
  HomeState copyWith() {
    return HomeInitial();
  }
}

final class PageChanged extends HomeState {
  const PageChanged({super.selectedPage});

  @override
  HomeState copyWith({int? selectedPage}) {
    return PageChanged(selectedPage: selectedPage ?? this.selectedPage);
  }
}
