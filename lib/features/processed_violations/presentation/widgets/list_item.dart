part of '../pages/processed_violations_page.dart';

class _ListItem extends StatelessWidget {
  final ViolationModel violation;
  const _ListItem({required this.violation});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary,
          strokeAlign: BorderSide.strokeAlignOutside,
          width: 1.sp,
        ),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.sp),
            blurRadius: 4.r,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: () {
          // Navigate to violation details page
          context.goNamed(AppRoutes.violationDetails, extra: violation);
        },
        height: 90.sp,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        padding: EdgeInsetsDirectional.only(start: 8.sp, end: 12.sp),
        child: Row(
          children: [
            SvgPicture.asset(
              ScalableAsset.tasks,
              height: 35.sp,
              width: 35.sp,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
            SizedBox(width: 8.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ViolationTypes.values
                            .firstWhere(
                              (e) => e.id == violation.violationTypeId,
                            )
                            .name,
                        style: AppStyles.f18w700.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ).tr(),
                      Builder(
                        builder: (context) {
                          return Text(
                            violation.humanizedTime,
                            textDirection: ui.TextDirection.ltr,
                            style: AppStyles.f18w700.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  TextScroll(
                    violation.notes ?? AppStrings.noNotes.tr(),
                    style: AppStyles.f18w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    textDirection: Directionality.of(context),
                    pauseBetween: const Duration(seconds: 2),
                    velocity: Velocity(pixelsPerSecond: Offset(45.sp, 0)),
                    intervalSpaces: 20,
                    fadedBorder: false,
                    fadedBorderWidth: 0.25,
                    fadeBorderSide:
                        context.locale == AppLocals.arabicLocal
                            ? FadeBorderSide.left
                            : FadeBorderSide.right,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
