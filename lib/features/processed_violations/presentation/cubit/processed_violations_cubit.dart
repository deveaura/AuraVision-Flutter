import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/data/models/time_filter_types_enum.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../data/models/processed_violations_model.dart';
import '../../data/repositories/processed_violations_repository.dart';

part 'processed_violations_state.dart';

class ProcessedViolationsCubit extends Cubit<ProcessedViolationsState> {
  ProcessedViolationsCubit() : super(ProcessedViolationsState.initial());

  final _repository = ProcessedViolationsRepository();

  /// Unified load method: if [loadMore] is false, resets to page 1; otherwise appends.
  Future<void> load(BuildContext context, {bool loadMore = false}) async {
    if (loadMore && state.model?.nextPageUrl == null) return;

    if (loadMore) debugPrint(state.model?.toMap().toString());
    emit(
      state.copyWith(
        status:
            loadMore
                ? ProcessedViolationsStatus.loadingMore
                : ProcessedViolationsStatus.loading,
        activeTypeFilter: state.activeTypeFilter,
        activeTimeFilter: state.activeTimeFilter,
      ),
    );

    // choose URL
    final nextUrl = loadMore ? state.model!.nextPageUrl : null;
    final result =
        await _repository
            .getProcessedViolations(
              nextUrl: nextUrl,
              time: state.activeTimeFilter?.value,
              violationTypeId: state.activeTypeFilter?.id,
            )
            .run();

    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.error,
            errorMessage: failure.toString(),
            activeTypeFilter: state.activeTypeFilter,
            activeTimeFilter: state.activeTimeFilter,
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (model) {
        final combinedModel =
            loadMore && state.model != null
                ? model.copyWith(
                  violations: [...state.model!.violations, ...model.violations],
                )
                : model;

        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.loaded,
            model: combinedModel,
            activeTypeFilter: state.activeTypeFilter,
            activeTimeFilter: state.activeTimeFilter,
          ),
        );
      },
    );
  }

  /// Call this on page init:
  void initialize(BuildContext context) => load(context, loadMore: false);

  /// Push new filters and reload from scratch
  Future<void> applyFilters(
    BuildContext context, {
    ViolationTypes? type,
    TimeFilterTypes? time,
  }) async {
    // if no change, do nothing
    if (type == state.activeTypeFilter && time == state.activeTimeFilter) {
      return;
    }
    emit(state.copyWith(activeTypeFilter: type, activeTimeFilter: time));
    await load(context, loadMore: false);
  }
}
