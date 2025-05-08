import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/notification_sound_enum.dart';
import '../../data/repositories/settings_repository.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsState());

  final _repository = SettingsRepository();
  final _pref = getIt.get<SharedPreferencesWithCache>();

  Future<void> logoutApi(BuildContext context) async {
    emit(state.copyWith(status: SettingsStatus.loading));
    final result = await _repository.logout().run();
    result.fold(
      (failure) async {
        emit(
          SettingsState(
            status: SettingsStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (_) {
        emit(state.copyWith(status: SettingsStatus.success));
      },
    );
  }

  Future<void> initializeSoundSettings() async {
    final soundString = _pref.getString(AppPreferences.notificationSound);
    final soundType = NotificationSound.values.firstWhere(
      (element) => element.value == soundString,
      orElse: () => NotificationSound.defaultSound,
    );
    emit(state.copyWith(currentSound: soundType));
  }

  void setNotificationSound(NotificationSound newSound) async {
    await _pref.setString(AppPreferences.notificationSound, newSound.value);
    emit(state.copyWith(currentSound: newSound));
  }
}
