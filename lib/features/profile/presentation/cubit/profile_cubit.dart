import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/profile_model.dart';
import '../../data/repositories/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState());

  final _repository = ProfileRepository();

  Future<void> getUserProfileApi(BuildContext context) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await _repository.getUserProfile().run();
    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ProfileStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        emit(state.copyWith(status: ProfileStatus.loaded, model: model));
      },
    );
  }
}
