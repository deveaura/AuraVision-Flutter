part of '../pages/cameras_page.dart';

class _SearchFilter extends StatefulWidget {
  const _SearchFilter();

  @override
  State<_SearchFilter> createState() => _SearchFilterState();
}

class _SearchFilterState extends State<_SearchFilter> {
  final textController = TextEditingController();
  final suggestionsController = SuggestionsController<String>();
  final focusNode = FocusNode();
  late final CamerasCubit cubit;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<CamerasCubit>(context);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    textController.dispose();
    suggestionsController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 60.sp,
          child: Row(
            children: [
              SizedBox(width: 20.sp),
              _buildSearchButton(context),
              Expanded(child: _buildFloorsListView()),
            ],
          ),
        ),
        _buildSearchField(),
      ],
    );
  }

  Widget _buildSearchButton(BuildContext context) {
    return IconButton(
      onPressed: () {
        if (!focusNode.hasPrimaryFocus) focusNode.requestFocus();
      },
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      icon: SvgPicture.asset(
        ScalableAsset.search,
        width: 32.sp,
        height: 32.sp,
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.onSurface,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return BlocBuilder<CamerasCubit, CamerasState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return ListenableBuilder(
          listenable: focusNode,
          builder: (context, _) {
            return ListenableBuilder(
              listenable: textController,
              builder: (context, _) {
                return Offstage(
                  offstage:
                      !focusNode.hasPrimaryFocus && textController.text.isEmpty,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                    ).copyWith(top: 15.h),
                    child: CustomTextFormField(
                      label: AppStrings.search,
                      labelMode: LabelMode.hintText,
                      controller: textController,
                      focusNode: focusNode,
                      onTapOutside: (_) => focusNode.unfocus(),
                      onChanged: (value) {
                        // if there's an existing pending timer, cancel it
                        if (_debounce?.isActive ?? false) _debounce!.cancel();

                        // start a new one
                        _debounce = Timer(const Duration(milliseconds: 500), () {
                          // only call searchFor when the user has paused typing for 500ms
                          // note: clear → empty string logic stays in your Cubit
                          cubit.searchFor(value);
                        });
                      },
                      inputDecoration: AppInputDecoration(context).copyWith(
                        suffixIcon:
                            (textController.text.isEmpty)
                                ? null
                                : Padding(
                                  padding: EdgeInsets.zero,
                                  child: IconButton(
                                    onPressed: () {
                                      textController.clear();
                                      cubit.searchFor(null);
                                    },
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      Icons.clear,
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                      size: 20.sp,
                                    ),
                                  ),
                                ),
                        filled: true,
                        fillColor:
                            Theme.of(context).colorScheme.surfaceContainer,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 5.sp,
                          horizontal: 10.sp,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildFloorsListView() {
    return BlocBuilder<CamerasCubit, CamerasState>(
      builder: (context, state) {
        return FadeShaderMask(
          tileMode: TileMode.mirror,
          scrollDirection: Axis.horizontal,
          child: CustomScrollView(
            scrollDirection: Axis.horizontal,
            slivers: [
              SliverToBoxAdapter(child: 25.horizontalSpace),
              SliverToBoxAdapter(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  itemCount: (cubit.campusFloorCount ?? 0) + 1,
                  itemBuilder: (context, index) {
                    return _buildFloorFilterItem(
                      context,
                      index,
                      isDisabled:
                          state.status == CamerasStatus.loading ||
                          state.status == CamerasStatus.loadingMore,
                      isSelected:
                          (state.activeFloorFilter == index) ||
                          (state.activeFloorFilter == null && index == 0),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(child: 20.horizontalSpace),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloorFilterItem(
    BuildContext context,
    int index, {
    required bool isDisabled,
    required bool isSelected,
  }) {
    final String buttonLabel;
    if (index == 0) {
      buttonLabel = AppStrings.all;
    } else {
      buttonLabel = "${AppStrings.floor.tr()} $index";
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 28.sp,
      margin: EdgeInsetsDirectional.symmetric(
        vertical: 10.sp,
      ).copyWith(end: 15.sp),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color:
            (isSelected)
                ? Theme.of(context).colorScheme.onSurface.withValues(
                  alpha: (isDisabled) ? 0.7 : 1,
                )
                : Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.sp),
            blurRadius: 4.r,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: (isDisabled) ? 0.1 : 0.3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed:
            (isDisabled)
                ? null
                : () => cubit.applyFloorFilter(
                  selectedFloor: (index == 0) ? null : index,
                ),
        elevation: 0,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        color: Colors.transparent,
        disabledColor: Colors.transparent,
        child: Text(
          buttonLabel,
          style: AppStyles.f12w800.copyWith(
            color:
                (isSelected)
                    ? Theme.of(context).colorScheme.surface
                    : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
