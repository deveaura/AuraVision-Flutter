part of 'notifications_cubit.dart';

enum NotificationsStatus {
  initial,
  viewModeChanged,
  loading,
  loaded,
  pusherNotification,
  error,
  loadingMore,
}

enum NotificationsViewMode { campus, personal }

final class NotificationsState extends Equatable {
  final NotificationsStatus status;
  final NotificationsViewMode viewMode;
  final NotificationsModel? model;
  final bool hasMoreData;
  final String? errorMessage;
  const NotificationsState({
    this.status = NotificationsStatus.initial,
    this.viewMode = NotificationsViewMode.personal,
    this.model,
    this.hasMoreData = false,
    this.errorMessage,
  });

  NotificationsState copyWith({
    NotificationsStatus? status,
    NotificationsViewMode? viewMode,
    NotificationsModel? model,
    bool? hasMoreData,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      viewMode: viewMode ?? this.viewMode,
      model: model ?? this.model,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    viewMode,
    model,
    hasMoreData,
    errorMessage,
  ];
}
