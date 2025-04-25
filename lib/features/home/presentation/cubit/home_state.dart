part of 'home_cubit.dart';

@immutable
sealed class HomeState extends BaseCubitState {
  final int selectedIndex;
  final bool hasMoreData;

  const HomeState({this.selectedIndex = -1, this.hasMoreData = false});

  HomeState copyWith();

  @override
  List<Object?> get props => [selectedIndex, hasMoreData];
}

final class HomeInitial extends HomeState {
  const HomeInitial({super.selectedIndex, super.hasMoreData});

  @override
  HomeState copyWith({int? selectedIndex, bool? hasMoreData}) {
    return HomeInitial(
      selectedIndex: selectedIndex ?? this.selectedIndex,
      hasMoreData: hasMoreData ?? this.hasMoreData,
    );
  }
}
