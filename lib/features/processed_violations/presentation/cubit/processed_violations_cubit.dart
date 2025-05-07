import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/data/models/time_filter_types_enum.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../data/models/processed_violations_model.dart';
import '../../data/repositories/processed_violations_repository.dart';

part 'processed_violations_state.dart';

class ProcessedViolationsCubit extends Cubit<ProcessedViolationsState> {
  ProcessedViolationsCubit() : super(ProcessedViolationsState.initial());

  final _repository = ProcessedViolationsRepository();

  void updateViolationTypesFilter({
    required ViolationTypes filter,
    required bool isSheetOpen,
  }) {
    emit(
      state.copyWith(
        status: ProcessedViolationsStatus.filterChange,
        activeTypeFilter: filter,
        isSheetOpen: isSheetOpen,
      ),
    );
  }

  void updateTimeFilter({
    required TimeFilterTypes filter,
    required bool isSheetOpen,
  }) {
    emit(
      state.copyWith(
        status: ProcessedViolationsStatus.filterChange,
        activeTimeFilter: filter,
        isSheetOpen: isSheetOpen,
      ),
    );
  }

  Future<void> getProcessedViolationsApi() async {
    emit(state.copyWith(status: ProcessedViolationsStatus.loading));
    final result =
        await _repository
            .getProcessedViolations(
              time: state.activeTimeFilter?.value,
              violationTypeId: state.activeTypeFilter?.id,
            )
            .run();

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.error,
            errorMessage: failure.toString(),
          ),
        );
      },
      (model) {
        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.loaded,
            model: model,
            hasMoreData: model.nextPageUrl != null,
          ),
        );
      },
    );
  }

  Future<void> loadMoreProducts() async {
    // Check if already loading or no more pages
    if (state.status == ProcessedViolationsStatus.loadingMore ||
        !state.hasMoreData) {
      return;
    }

    // Save current products to combine with new ones
    final currentModel = state.model!;

    emit(state.copyWith(status: ProcessedViolationsStatus.loadingMore));
    await Future.delayed(const Duration(milliseconds: 300));
    final result =
        await _repository
            .getProcessedViolations(
              nextUrl: currentModel.nextPageUrl!,
              time: state.activeTimeFilter?.value,
              violationTypeId: state.activeTypeFilter?.id,
            )
            .run();

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.error,
            errorMessage: failure.toString(),
            model: currentModel, // Keep existing model on error
          ),
        );
      },
      (model) {
        // Combine existing violations with new ones
        emit(
          state.copyWith(
            status: ProcessedViolationsStatus.loaded,
            model: model.copyWith(
              violations: [...currentModel.violations, ...model.violations],
            ),
            hasMoreData: model.nextPageUrl != null,
          ),
        );
      },
    );
  }
}
