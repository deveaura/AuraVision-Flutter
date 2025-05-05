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
          IconButton(
            onPressed: () {
              _FilterBottomSheet.show(context).then((_) {
                if (cubit.state.status ==
                        ProcessedViolationsStatus.timeFiltersChange ||
                    cubit.state.status ==
                        ProcessedViolationsStatus.typeFiltersChange) {
                  cubit.getProcessedViolationsApi();
                }
              });
            },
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
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _FilterBottomSheet.isSheetOpen,
              builder: (context, isOpen, _) {
                return BlocBuilder<
                  ProcessedViolationsCubit,
                  ProcessedViolationsState
                >(
                  buildWhen: (_, current) => !isOpen,
                  builder:
                      (context, state) => Row(
                        children: [
                          15.horizontalSpace,
                          if (state.activeTypeFilter != null)
                            _FilterButton(
                              onPressed: () {
                                cubit.updateViolationTypesFilter(
                                  filter: state.activeTypeFilter!,
                                );
                              },
                              isBottomSheetMode: false,
                              label: state.activeTypeFilter!.name,
                            ),
                          10.horizontalSpace,
                          if (state.activeTimeFilter != null)
                            _FilterButton(
                              // TODO: logic is bad and needs some work
                              onPressed: () {
                                cubit.updateTimeFilter(
                                  filter: state.activeTimeFilter!,
                                );
                              },
                              isBottomSheetMode: false,
                              label: state.activeTimeFilter!.name,
                            ),
                        ],
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
