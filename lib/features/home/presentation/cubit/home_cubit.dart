import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/cubit/base/base_cubit_state.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeInitial());

  final pageController = PageController();

  void triggerPageChangeState(int newIndex) {
    emit(PageChanged(selectedPage: newIndex));
  }
}
