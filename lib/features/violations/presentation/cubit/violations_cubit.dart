// violations_cubit.dart
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

import '../../../../core/services/pusher_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/models/channels_credentials_model.dart';
import '../../data/models/violation_model.dart';
import '../../data/repositories/violations_repository.dart';

part 'violations_state.dart';

class ViolationsCubit extends Cubit<ViolationsState> {
  late final String _channelName;
  PusherChannel? _violationsChannel;

  ViolationsCubit() : super(const ViolationsState()) {
    _init();
  }

  final _pusherService = getIt.get<PusherService>();
  final _repository = ViolationsRepository();

  @override
  Future<void> close() async {
    if (_violationsChannel != null) {
      await _pusherService.pusher.unsubscribe(channelName: _channelName);
    }
    return super.close();
  }

  Future<void> _init() async {
    emit(state.copyWith(status: ViolationsStatus.loading));
    try {
      // get campus area id
      final campusAreaId = getIt<ChannelsCredentialsModel>().campusAreaId;
      _channelName = 'private-campusArea.$campusAreaId';

      // subscribe to the private channel & bind your event callback
      _violationsChannel = await _pusherService.pusher.subscribe(
        channelName: _channelName,
        onEvent: _onViolationCreated,
      );

      emit(state.copyWith(status: ViolationsStatus.loaded));
    } catch (e) {
      debugPrint(e.toString());
      emit(
        state.copyWith(
          status: ViolationsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  dynamic _onViolationCreated(dynamic event) {
    if (event.data == null || event.data.isEmpty) return;

    try {
      // event.data comes in as the raw JSON string payload
      final violation = ViolationModel.fromJson(event.data as String);
      final updated = List<ViolationModel>.from(state.violations)
        ..add(violation);
      emit(
        state.copyWith(status: ViolationsStatus.loaded, violations: updated),
      );
    } catch (e) {
      debugPrint(e.toString());
      emit(
        state.copyWith(
          status: ViolationsStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> getDetectedViolationsApi(BuildContext context) async {
    emit(state.copyWith(status: ViolationsStatus.loading));
    final result = await _repository.getDetectedViolations().run();
    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ViolationsStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        emit(
          state.copyWith(
            status: ViolationsStatus.loaded,
            violations: model.violations,
          ),
        );
      },
    );
  }
}
