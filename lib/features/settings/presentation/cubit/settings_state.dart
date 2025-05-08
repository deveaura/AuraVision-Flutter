part of 'settings_cubit.dart';

enum SettingsStatus { initial, loading, success, error }

final class SettingsState extends Equatable {
  final SettingsStatus status;
  final NotificationSound currentSound;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.currentSound = NotificationSound.defaultSound,
    this.errorMessage,
  });

  SettingsState copyWith({
    SettingsStatus? status,
    NotificationSound? currentSound,
    String? errorMessage,
  }) {
    return SettingsState(
      status: status ?? this.status,
      currentSound: currentSound ?? this.currentSound,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, currentSound, errorMessage];
}
