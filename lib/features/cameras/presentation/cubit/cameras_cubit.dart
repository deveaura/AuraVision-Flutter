import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cameras_by_campus_model.dart';
import '../../data/repositories/cameras_repositories.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(CamerasState());

  final _repository = CamerasRepository();

  Future<void> getCamerasByCampusApi(BuildContext context) async {
    emit(state.copyWith(status: CamerasStatus.loading));
    final result = await _repository.getCamerasByCampus().run();
    return result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: CamerasStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        emit(state.copyWith(status: CamerasStatus.loaded, model: model));
      },
    );
  }
}
