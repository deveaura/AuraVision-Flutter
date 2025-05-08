part of '../pages/processed_violations_page.dart';

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet();
  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(40.r)),
      ),
      isScrollControlled: true,
      builder: (context) => const _FilterBottomSheet(),
    );
  }

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  ViolationTypes? _tempType;
  TimeFilterTypes? _tempTime;

  @override
  void initState() {
    super.initState();
    final st = context.read<ProcessedViolationsCubit>().state;
    _tempType = st.activeTypeFilter;
    _tempTime = st.activeTimeFilter;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProcessedViolationsCubit>();
    return Container(
      padding: MediaQuery.of(context).viewInsets,
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          20.verticalSpace,
          Text(
            AppStrings.filtering,
            style: AppStyles.f25w700.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).tr(),
          30.verticalSpace,

          // --- Type grid ---
          _buildTitleRow(
            context,
            asset: ScalableAsset.banned,
            title: AppStrings.violationType.tr(),
          ),
          15.verticalSpace,
          Expanded(
            flex: 5,
            child: FadeShaderMask(
              child: _optionsGrid(
                context,
                children:
                    ViolationTypes.values.map((type) {
                      final isSelected = type == _tempType;
                      return _FilterButton(
                        label: type.name,
                        isSelected: isSelected,
                        onPressed:
                            () => setState(
                              () => _tempType = isSelected ? null : type,
                            ),
                        asset: type.asset,
                      );
                    }).toList(),
              ),
            ),
          ),

          25.verticalSpace,

          // --- Time grid ---
          _buildTitleRow(
            context,
            asset: ScalableAsset.calender,
            title: AppStrings.time.tr(),
          ),
          15.verticalSpace,
          Expanded(
            flex: 3,
            child: FadeShaderMask(
              child: _optionsGrid(
                context,
                children:
                    TimeFilterTypes.values.map((time) {
                      final isSelected = time == _tempTime;
                      return _FilterButton(
                        label: time.name,
                        isSelected: isSelected,
                        onPressed:
                            () => setState(
                              () => _tempTime = isSelected ? null : time,
                            ),
                      );
                    }).toList(),
              ),
            ),
          ),

          10.verticalSpace,

          // --- Apply button ---
          _buildApplyButton(cubit, context),
        ],
      ),
    );
  }

  Widget _buildApplyButton(
    ProcessedViolationsCubit cubit,
    BuildContext context,
  ) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      builder: (context, state) {
        final isDisabled =
            state.status == ProcessedViolationsStatus.loading ||
            state.status == ProcessedViolationsStatus.loadingMore;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 30.h),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
                  (isDisabled)
                      ? null
                      : () {
                        cubit.applyFilters(
                          context,
                          type: _tempType,
                          time: _tempTime,
                        );
                        Navigator.pop(context);
                      },
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  Theme.of(context).colorScheme.onSurface,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20.sp),
                child:
                    Text(
                      AppStrings.applyChanges,
                      style: AppStyles.f18w700.copyWith(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ).tr(),
              ),
            ),
          ),
        );
      },
    );
  }

  Row _buildTitleRow(
    BuildContext context, {
    required String title,
    required String asset,
  }) {
    return Row(
      children: [
        SizedBox(width: 17.sp),
        Padding(
          padding: EdgeInsets.only(top: 2.5.sp),
          child: SvgPicture.asset(
            asset,
            height: 15.sp,
            width: 15.sp,
            colorFilter: ColorFilter.mode(
              Theme.of(context).colorScheme.primary,
              BlendMode.srcIn,
            ),
          ),
        ),
        SizedBox(width: 5.sp),
        Text(
          "$title :",
          style: AppStyles.f18w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _optionsGrid(BuildContext context, {required List<Widget> children}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.sp),
      child: GridView.extent(
        maxCrossAxisExtent: 200.sp,
        crossAxisSpacing: 12.sp,
        mainAxisSpacing: 15.sp,
        childAspectRatio: 4.5,
        padding: EdgeInsets.only(top: 10.sp),
        children: children,
      ),
    );
  }
}
