part of '../pages/processed_violations_page.dart';

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet();

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40.r),
          topRight: Radius.circular(40.r),
        ),
      ),
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints.loose(Size.fromHeight(650.h)),
      builder: (context) => _FilterBottomSheet(),
    );
  }

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late final ProcessedViolationsCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ProcessedViolationsCubit>(context);
  }

  @override
  void dispose() {
    cubit.getProcessedViolationsApi();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        20.verticalSpace,
        Text(
          AppStrings.filtering,
          style: AppStyles.f25w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ).tr(),
        Expanded(
          child: FadeShaderMask(
            tileMode: TileMode.mirror,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: 30.verticalSpace),
                SliverToBoxAdapter(
                  child: _buildTitleRow(
                    context,
                    asset: ScalableAsset.banned,
                    title: AppStrings.violationType.tr(),
                  ),
                ),
                SliverToBoxAdapter(child: 15.verticalSpace),
                _buildViolationTypesGrid(context),
                SliverToBoxAdapter(child: 25.verticalSpace),
                SliverToBoxAdapter(
                  child: _buildTitleRow(
                    context,
                    asset: ScalableAsset.calender,
                    title: AppStrings.time.tr(),
                  ),
                ),
                SliverToBoxAdapter(child: 15.verticalSpace),
                _buildTimeOptionsFilter(context),
                SliverToBoxAdapter(child: 35.verticalSpace),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViolationTypesGrid(BuildContext context) {
    return _optionsGrid(
      context,
      children: List<Widget>.generate(
        ViolationTypes.values.length,
        (index) =>
            BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
              buildWhen:
                  (_, current) =>
                      current.status == ProcessedViolationsStatus.filterChange,
              builder: (context, state) {
                return _FilterButton(
                  onPressed: () {
                    cubit.updateViolationTypesFilter(
                      filter: ViolationTypes.values[index],
                      isSheetOpen: true,
                    );
                  },
                  isSelected:
                      state.activeTypeFilter == ViolationTypes.values[index],
                  label: ViolationTypes.values[index].name,
                  asset: ViolationTypes.values[index].asset,
                );
              },
            ),
      ),
    );
  }

  Widget _buildTimeOptionsFilter(BuildContext context) {
    return _optionsGrid(
      context,
      children: List<Widget>.generate(
        TimeFilterTypes.values.length,
        (index) =>
            BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
              buildWhen:
                  (_, current) =>
                      current.status == ProcessedViolationsStatus.filterChange,
              builder: (context, state) {
                return _FilterButton(
                  onPressed: () {
                    cubit.updateTimeFilter(
                      filter: TimeFilterTypes.values[index],
                      isSheetOpen: true,
                    );
                  },
                  isSelected:
                      state.activeTimeFilter == TimeFilterTypes.values[index],
                  label: TimeFilterTypes.values[index].name,
                );
              },
            ),
      ),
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
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 15.sp),
      sliver: SliverGrid.extent(
        maxCrossAxisExtent: 200.sp,
        crossAxisSpacing: 12.sp,
        mainAxisSpacing: 15.sp,
        childAspectRatio: 4.5,
        children: children,
      ),
    );
  }
}
