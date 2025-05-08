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
          10.horizontalSpace,
          Expanded(child: _buildFiltersRow(cubit)),
        ],
      ),
    );
  }

  Widget _buildFilterButton(
    BuildContext context,
    ProcessedViolationsCubit cubit,
  ) {
    return IconButton(
      onPressed: () => _FilterBottomSheet.show(context),
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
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
  }

  Widget _buildFiltersRow(ProcessedViolationsCubit cubit) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      buildWhen:
          (prev, curr) =>
              prev.activeTypeFilter != curr.activeTypeFilter ||
              prev.activeTimeFilter != curr.activeTimeFilter ||
              prev.status != curr.status,
      builder: (context, state) {
        final isDisabled =
            state.status == ProcessedViolationsStatus.loading ||
            state.status == ProcessedViolationsStatus.loadingMore;
        return Row(
          spacing: 10.sp,
          children: [
            if (state.activeTypeFilter != null)
              _FilterButton(
                label: state.activeTypeFilter!.name,
                onPressed:
                    (isDisabled)
                        ? null
                        : () => cubit.applyFilters(
                          context,
                          type: null,
                          time: state.activeTimeFilter,
                        ),
                isBottomSheetMode: false,
              ),
            if (state.activeTimeFilter != null)
              _FilterButton(
                label: state.activeTimeFilter!.name,
                onPressed:
                    (isDisabled)
                        ? null
                        : () => cubit.applyFilters(
                          context,
                          type: state.activeTypeFilter,
                          time: null,
                        ),
                isBottomSheetMode: false,
              ),
          ],
        );
      },
    );
  }
}
