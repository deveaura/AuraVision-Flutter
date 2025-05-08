part of '../pages/violation_details_page.dart';

class _StudentsIdsCarousel extends StatefulWidget {
  const _StudentsIdsCarousel();

  @override
  State<_StudentsIdsCarousel> createState() => _StudentsIdsCarouselState();
}

class _StudentsIdsCarouselState extends State<_StudentsIdsCarousel> {
  late final ViolationDetailsCubit cubit;
  final carouselController = CarouselController();

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ViolationDetailsCubit>(context);
  }

  @override
  void dispose() {
    carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
      builder: (context, state) {
        final List<Widget> carouselItems = [];

        for (var i = 0; i < (state.violation.studentsInfo.length); i++) {
          carouselItems.add(_buildUniversityId(context, state, index: i));
        }

        if (cubit.isViolationPending()) {
          for (var i = 0; i < state.images.length; i++) {
            carouselItems.add(
              _buildPersonalIdImage(
                context,
                state,
                isNetworkImage: false,
                index: i,
              ),
            );
          }
        } else {
          for (var i = 0; i < state.violation.images.length; i++) {
            carouselItems.add(
              _buildPersonalIdImage(
                context,
                state,
                isNetworkImage: true,
                index: i,
              ),
            );
          }
        }

        return SizedBox(
          height: 190.h,
          child:
              (carouselItems.isEmpty)
                  ? _buildWidgetForEmptyItems(context)
                  : (carouselItems.length == 1)
                  ? _buildWidgetForOneItem(context, child: carouselItems.first)
                  : BlocListener<ViolationDetailsCubit, ViolationDetailsState>(
                    listenWhen:
                        (_, current) =>
                            current.status ==
                            ViolationDetailsStatus.updateCarousel,
                    listener: (context, state) {
                      carouselController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    },
                    child: CarouselView(
                      elevation: 10,
                      itemExtent: 300.w,
                      shrinkExtent: 300.w,
                      enableSplash: false,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 20.h,
                      ),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                          width: 1.sp,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      controller: carouselController,
                      children: carouselItems.reversed.toList(),
                    ),
                  ),
        );
      },
    );
  }

  Widget _buildUniversityId(
    BuildContext context,
    ViolationDetailsState state, {
    required int index,
  }) {
    return _CarouselItem(
      index: index,
      onRetakePressed: () async {
        // Get available cameras
        final cameras = await availableCameras();
        if (cameras.isEmpty) {
          if (context.mounted) {
            AppToast.show(
              context: context,
              type: AppToastType.error,
              description: AppStrings.noCamerasToUser,
            );
          }
          return;
        }
        if (!context.mounted) return;

        final code = await context.pushNamed<String>(
          AppRoutes.barcodeScanner,
          extra: cameras,
        );
        if (code != null && context.mounted) {
          final isListed = state.violation.studentsInfo.contains(code);
          if (isListed) {
            AppToast.show(
              context: context,
              type: AppToastType.error,
              description: AppStrings.studentAlreadyAdded,
            );
          } else {
            cubit.addStudentInfo(code, index);
          }
        }
      },
      onDeletePressed: () {
        cubit.deleteStudentId(index);
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(5.sp),
        color: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.universityIdNumber,
              style: AppStyles.f18w700.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
            ).tr(),
            30.verticalSpace,
            Text(
              state.violation.studentsInfo[index],
              style: AppStyles.f18w400.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalIdImage(
    BuildContext context,
    ViolationDetailsState state, {
    required bool isNetworkImage,
    required int index,
  }) {
    return _CarouselItem(
      index: index,
      forceShowControls: true,
      onRetakePressed: () async {
        final success = await context
            .read<ViolationDetailsCubit>()
            .getImageFromCamera(index);

        if (!success && context.mounted) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            description: AppStrings.unexpectedError,
          );
        }
      },
      onDeletePressed: () async {
        final success = await cubit.deleteImage(index);
        if (!success && context.mounted) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            description: AppStrings.unexpectedError,
          );
        }
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(5.sp),
        color: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
        child:
            (isNetworkImage)
                ? _buildNetworkImage(context, state, index)
                : _buildMemoryImage(context, state, index),
      ),
    );
  }

  Widget _buildMemoryImage(
    BuildContext context,
    ViolationDetailsState state,
    int index,
  ) {
    final imageData = state.images[index];
    return GestureDetector(
      onTap:
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ImageViewer(imageData: imageData),
            ),
          ),
      child: Hero(
        tag: imageData.hashCode,
        child: Image.memory(
          imageData,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }

  Widget _buildNetworkImage(
    BuildContext context,
    ViolationDetailsState state,
    int index,
  ) {
    final imageUrl =
        "${ApiUrls.baseApiUrl}${state.violation.images[index].url}";
    return GestureDetector(
      onTap:
          () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ImageViewer(imageUrl: imageUrl),
            ),
          ),
      child: Hero(
        tag: imageUrl,
        child: NetworkImagePreview(
          imageUrl: imageUrl,
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
    );
  }

  Widget _buildWidgetForOneItem(BuildContext context, {required Widget child}) {
    return Container(
      width: 300.w,
      height: 190.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 20.h),
      child: Material(
        elevation: 10,
        clipBehavior: Clip.hardEdge,
        color: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 1.sp,
            color: Theme.of(context).colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          child: child,
        ),
      ),
    );
  }

  Container _buildWidgetForEmptyItems(BuildContext context) {
    return Container(
      width: 300.w,
      alignment: Alignment.center,
      margin: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        border: Border.all(
          width: 1.sp,
          color: Theme.of(context).colorScheme.outline,
        ),
        borderRadius: BorderRadius.circular(20.r),
        color: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.4),
      ),
      child:
          Text(
            AppStrings.noStudentsAddedYet,
            style: AppStyles.f18w400.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ).tr(),
    );
  }
}
