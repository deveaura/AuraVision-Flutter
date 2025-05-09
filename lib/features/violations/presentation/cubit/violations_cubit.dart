// violations_cubit.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/pusher_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../../data/repositories/violations_repository.dart';

part 'violations_state.dart';

class ViolationsCubit extends Cubit<ViolationsState> {
  ViolationsCubit() : super(const ViolationsState());

  final scrollController = ScrollController();

  final _pusherService = getIt.get<PusherService>();
  final _repository = ViolationsRepository();

  late String _channelName;

  Future<void> unsubscribeFromViolationsChannel() async {
    await _pusherService.unsubscribeFromChannel(_channelName);
  }

  Future<void> subscribeToViolationsChannel() async {
    try {
      // get campus area id
      final campusAreaId = getIt<ChannelsCredentialsModel>().campusAreaId;
      _channelName = 'private-campusArea.$campusAreaId';

      // subscribe to the private channel & bind your event callback
      await _pusherService.subscribeToChannel(
        _channelName,
        onEvent: _onViolationCreated,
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

  dynamic _onViolationCreated(dynamic event) {
    if (event.data == null || event.data.isEmpty) return;
    if (event.eventName == "notification.created") return;

    try {
      // event.data comes in as the raw JSON string payload
      final violation = ViolationModel.fromJson(event.data as String);
      violation.isPusherGenerated = true;
      final updated = List<ViolationModel>.from(state.violations)
        ..insert(0, violation);
      emit(
        state.copyWith(status: ViolationsStatus.loaded, violations: updated),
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
            errorMessage: failure.toString().tr(),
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
