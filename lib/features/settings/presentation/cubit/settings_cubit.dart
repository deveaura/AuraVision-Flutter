import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/settings_repository.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(SettingsState());

  final _repository = SettingsRepository();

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
}
