part of 'settings_cubit.dart';

enum SettingsStatus { initial, loading, success, error }

final class SettingsState extends Equatable {
  final SettingsStatus status;
  final String? errorMessage;
  final String notificationSound;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.errorMessage,
    this.notificationSound = 'default',
  });

  SettingsState copyWith({
    SettingsStatus? status,
    String? errorMessage,
    String? notificationSound,
  }) {
    return SettingsState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      notificationSound: notificationSound ?? this.notificationSound,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, notificationSound];
}
