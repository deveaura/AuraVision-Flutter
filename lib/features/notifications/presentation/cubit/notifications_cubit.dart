import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/pusher_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../data/models/notifications_model.dart';
import '../../data/repositories/notifications_repository.dart';

part 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final String violationsChannelName, personalChannelName;

  NotificationsCubit()
    : violationsChannelName =
          'private-campusArea.${getIt<ChannelsCredentialsModel>().campusAreaId}',
      personalChannelName =
          'private-user.${getIt<ChannelsCredentialsModel>().userId}',
      super(NotificationsState());

  final scrollController = ScrollController();

  final _repository = NotificationsRepository();
  final _pusherService = getIt.get<PusherService>();

  @override
  Future<void> close() {
    scrollController.dispose();
    return super.close();
  }

  void setViewMode({
    required NotificationsViewMode mode,
    required CurrentHomePage currentHomePage,
  }) async {
    if (state.viewMode == mode) return;
    emit(
      state.copyWith(
        status: NotificationsStatus.viewModeChanged,
        viewMode: mode,
      ),
    );

    if (mode == NotificationsViewMode.campus) {
      // If the user was at the pending violations screen before coming this page we will
      // resubscribe them to the violations channel to apply the new [onEvent] method
      if (currentHomePage == CurrentHomePage.pendingViolations) {
        await unsubscribeFromChannel(violationsChannelName);
      }
      await subscribeToChannel(violationsChannelName);
      await unsubscribeFromChannel(personalChannelName);
    } else {
      await subscribeToChannel(personalChannelName);
      await unsubscribeFromChannel(violationsChannelName);
    }
  }

  Future<bool> unsubscribeFromChannel(String channelName) async {
    return await _pusherService.unsubscribeFromChannel(channelName);
  }

  Future<bool> subscribeToChannel(String channelName) async {
    try {
      // subscribe to the private channel & bind your event callback
      await _pusherService.subscribeToChannel(
        channelName,
        onEvent: _onNotificationCreated,
      );
      return true;
    } catch (e) {
      debugPrint(e.toString());
      emit(
        state.copyWith(
          status: NotificationsStatus.error,
          errorMessage: e.toString(),
        ),
      );
      return false;
    }
  }

  dynamic _onNotificationCreated(dynamic event) {
    if (event.data == null || event.data.isEmpty) return;
    if (event.eventName == "violation.created") return;

    try {
      // event.data comes in as the raw JSON string payload
      final notification = NotificationModel.fromJson(event.data as String);
      final updatedList = state.model!.notifications..insert(0, notification);
      emit(
        state.copyWith(
          status: NotificationsStatus.pusherNotification,
          model: state.model!.copyWith(notifications: updatedList),
        ),
      );
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    } catch (e) {
      debugPrint(e.toString());
      emit(
        state.copyWith(
          status: NotificationsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> getNotificationsApi(BuildContext context) async {
    emit(state.copyWith(status: NotificationsStatus.loading));
    final result =
        (state.viewMode == NotificationsViewMode.personal)
            ? await _repository.getPersonalNotification().run()
            : await _repository.getCampusNotification().run();

    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: NotificationsStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        emit(
          state.copyWith(
            status: NotificationsStatus.loaded,
            model: model,
            hasMoreData: model.nextPageUrl != null,
          ),
        );
      },
    );
  }

  Future<void> loadMoreNotifications(BuildContext context) async {
    // Check if already loading or no more pages
    if (state.status == NotificationsStatus.loadingMore || !state.hasMoreData) {
      return;
    }

    // Save current products to combine with new ones
    final currentModel = state.model!;

    emit(state.copyWith(status: NotificationsStatus.loadingMore));
    await Future.delayed(const Duration(milliseconds: 300));
    final result =
        (state.viewMode == NotificationsViewMode.personal)
            ? await _repository
                .getPersonalNotification(nextUrl: currentModel.nextPageUrl!)
                .run()
            : await _repository
                .getCampusNotification(nextUrl: currentModel.nextPageUrl!)
                .run();

    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: NotificationsStatus.error,
            errorMessage: failure.toString(),
            model: currentModel, // Keep existing model on error
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        // Combine existing violations with new ones
        emit(
          state.copyWith(
            status: NotificationsStatus.loaded,
            model: model.copyWith(
              notifications: [
                ...currentModel.notifications,
                ...model.notifications,
              ],
            ),
            hasMoreData: model.nextPageUrl != null,
          ),
        );
      },
    );
  }

  // Setup scroll controller to detect when we need to load more
  void setupScrollListener(BuildContext context) {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        if (state.status == NotificationsStatus.loadingMore) return;
        loadMoreNotifications(context);
      }
    });
  }

  Future<void> markAsReadApi(BuildContext context, {required int index}) async {
    final updatedNotification = state.model!.notifications[index].copyWith(
      isRead: true,
    );
    state.model!.notifications[index] = updatedNotification;
    emit(
      state.copyWith(
        status: NotificationsStatus.loaded,
        model: state.model!.copyWith(
          notifications: List.from(state.model!.notifications),
        ),
      ),
    );

    final result =
        await _repository
            .markNotificationAsRead(id: state.model!.notifications[index].id)
            .run();

    result.fold(
      (failure) async => await failure.resolveUnauthorizedFailure(context),
      (notification) {},
    );
  }
}
