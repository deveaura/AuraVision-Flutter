import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/notifications_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/models/channels_credentials_model.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  final pageController = PageController();

  @override
  Future<void> close() {
    pageController.dispose();
    return super.close();
  }

  void changePage(int newIndex) {
    emit(
      state.copyWith(status: HomeStatus.pageChanged, selectedPage: newIndex),
    );
  }

  Future<void> connectToBroadcasts() async {
    emit(state.copyWith(status: HomeStatus.connecting));

    try {
      final campusAreaId = getIt<ChannelsCredentialsModel>().campusAreaId;
      final notifications = getIt<NotificationsService>();

      await notifications.messaging.subscribeToTopic(
        "campusArea.$campusAreaId",
      );

      emit(state.copyWith(status: HomeStatus.connected));
    } catch (e) {
      debugPrint("Error subscribing: $e");
      emit(
        state.copyWith(status: HomeStatus.error, errorMessage: e.toString()),
      );
    }
  }
}
