part of '../pages/create_violation_page.dart';

class _StudentInputOptions extends StatelessWidget {
  const _StudentInputOptions();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: _buildWidget(context),
    );
  }

  Widget _buildWidget(BuildContext context) {
    return BlocBuilder<CreateViolationCubit, CreateViolationState>(
      builder: (context, state) {
        return Container(
          height: 47.h,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              width: 0.5.sp,
              color: Theme.of(context).colorScheme.outline,
            ),
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 4.sp),
                blurRadius: 4.r,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildInputButton(
                  context,
                  title: AppStrings.scanUniversityId,
                  asset: ScalableAsset.scanner,
                  onPressed: () async {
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
                      extra: {
                        'cameras': cameras,
                        'students_info': state.studentIds,
                      },
                    );
                    if (code != null && context.mounted) {
                      context.read<CreateViolationCubit>().addStudentId(code);
                    }
                  },
                ),
              ),
              VerticalDivider(
                width: 2.sp,
                color: Theme.of(context).colorScheme.outline,
              ),
              Expanded(
                child: _buildInputButton(
                  context,
                  title: AppStrings.captureIdCard,
                  asset: ScalableAsset.camera,
                  onPressed: () async {
                    await context
                        .read<CreateViolationCubit>()
                        .getImageFromCamera();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputButton(
    BuildContext context, {
    required String title,
    required String asset,
    required VoidCallback onPressed,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      height: 47.h,
      padding: EdgeInsets.symmetric(horizontal: 5.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child:
                  Text(
                    title,
                    style: AppStyles.f14w600.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
            ),
          ),
          SizedBox(width: 5.sp),
          Container(
            padding: EdgeInsets.all(2.5.sp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.3),
            ),
            child: SvgPicture.asset(
              asset,
              height: 35.sp,
              width: 35.sp,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
