part of '../pages/processed_violations_page.dart';

class _ViolationsFilter extends StatelessWidget {
  const _ViolationsFilter();

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<ProcessedViolationsCubit>(context);
    return Container(
      height: 35.sp,
      padding: EdgeInsetsDirectional.only(start: 25.w),
      child: Row(
        children: [
          _buildFilterButton(context, cubit),
          Expanded(child: _buildFiltersRow(cubit)),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    ProcessedViolationsCubit cubit,
  ) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      builder: (context, state) {
        return IconButton(
          onPressed:
              isDisabled(state) ? null : () => _FilterBottomSheet.show(context),
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.zero),
            visualDensity: VisualDensity.compact,
          ),
          icon: SvgPicture.asset(
            ScalableAsset.filter,
            height: 30.sp,
            width: 30.sp,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.onSurface,
              BlendMode.srcIn,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFiltersRow(ProcessedViolationsCubit cubit) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      buildWhen:
          (prev, curr) =>
              (prev.status == ProcessedViolationsStatus.filterChange) &&
              (curr.status == ProcessedViolationsStatus.loading),
      builder:
          (context, state) => Row(
            children: [
              15.horizontalSpace,
              if (state.activeTypeFilter != null) _buildTypeFilter(cubit),
              10.horizontalSpace,
              if (state.activeTimeFilter != null) _buildTimeFilter(cubit),
            ],
          ),
    );
  }

  Widget _buildTypeFilter(ProcessedViolationsCubit cubit) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      buildWhen:
          (_, current) =>
              !(current.status == ProcessedViolationsStatus.filterChange &&
                  current.isSheetOpen),
      builder: (context, state) {
        return _FilterButton(
          onPressed:
              isDisabled(state)
                  ? null
                  : () async {
                    cubit.updateViolationTypesFilter(
                      filter: state.activeTypeFilter!,
                      isSheetOpen: false,
                    );
                    await cubit.getProcessedViolationsApi();
                  },
          isBottomSheetMode: false,
          label: state.activeTypeFilter!.name,
        );
      },
    );
  }

  Widget _buildTimeFilter(ProcessedViolationsCubit cubit) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      buildWhen:
          (_, current) =>
              !(current.status == ProcessedViolationsStatus.filterChange &&
                  current.isSheetOpen),
      builder: (context, state) {
        return _FilterButton(
          onPressed:
              isDisabled(state)
                  ? null
                  : () async {
                    cubit.updateTimeFilter(
                      filter: state.activeTimeFilter!,
                      isSheetOpen: false,
                    );
                    await cubit.getProcessedViolationsApi();
                  },
          isBottomSheetMode: false,
          label: state.activeTimeFilter!.name,
        );
      },
    );
  }

  bool isDisabled(ProcessedViolationsState state) =>
      (state.status == ProcessedViolationsStatus.loading ||
          state.status == ProcessedViolationsStatus.loadingMore);
}
