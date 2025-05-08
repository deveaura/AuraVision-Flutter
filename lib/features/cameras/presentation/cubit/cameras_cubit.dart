import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cameras_by_campus_model.dart';
import '../../data/repositories/cameras_repositories.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit() : super(CamerasState.initial());

  final _repository = CamerasRepository();
  int? campusFloorCount;

  /// Unified load method: if [loadMore] is false, resets to page 1; otherwise appends.
  Future<void> load(BuildContext context, {bool loadMore = false}) async {
    if (loadMore && state.model?.nextPageUrl == null) return;

    if (loadMore) debugPrint(state.model?.toMap().toString());
    emit(
      state.copyWith(
        status: loadMore ? CamerasStatus.loadingMore : CamerasStatus.loading,
        activeFloorFilter: state.activeFloorFilter,
        activeSearch: state.activeSearch,
      ),
    );

    // choose URL
    final nextUrl = loadMore ? state.model!.nextPageUrl : null;
    final result =
        await _repository
            .getCamerasByCampus(
              nextUrl: nextUrl,
              search: state.activeSearch,
              floor: state.activeFloorFilter,
            )
            .run();

    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: CamerasStatus.error,
            errorMessage: failure.toString(),
            activeFloorFilter: state.activeFloorFilter,
            activeSearch: state.activeSearch,
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        final combinedModel =
            loadMore && state.model != null
                ? model.copyWith(
                  cameras: [...state.model!.cameras, ...model.cameras],
                )
                : model;
        emit(
          state.copyWith(
            status: CamerasStatus.loaded,
            model: combinedModel,
            activeFloorFilter: state.activeFloorFilter,
            activeSearch: state.activeSearch,
          ),
        );
        campusFloorCount ??= model.cameras.first.campusArea?.floors ?? 0;
      },
    );
  }

  void initialize(BuildContext context) => load(context, loadMore: false);

  Future<void> applyFloorFilter(
    BuildContext context, {
    int? selectedFloor,
  }) async {
    // if no change, do nothing
    if (selectedFloor == state.activeFloorFilter) {
      return;
    }
    emit(
      state.copyWith(
        activeFloorFilter: selectedFloor,
        activeSearch: state.activeSearch,
      ),
    );
    await load(context);
  }

  Future<void> searchFor(BuildContext context, String? search) async {
    // if no change, do nothing
    if (search == state.activeSearch) {
      return;
    }
    emit(
      state.copyWith(
        activeFloorFilter: state.activeFloorFilter,
        activeSearch: (search?.isEmpty ?? false) ? null : search,
      ),
    );
    await load(context);
  }

  void toggleSearch({bool? isSearchEnabled}) {
    emit(
      state.copyWith(
        isSearchEnabled: isSearchEnabled ?? !state.isSearchEnabled,
        activeSearch: state.activeSearch,
        activeFloorFilter: state.activeFloorFilter,
      ),
    );
  }
}
