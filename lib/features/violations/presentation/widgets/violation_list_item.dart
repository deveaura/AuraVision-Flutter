part of '../pages/violations_page.dart';

class _ViolationListItem extends StatelessWidget {
  final ViolationModel violation;
  const _ViolationListItem({required this.violation});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160.h,
      margin: EdgeInsets.symmetric(vertical: 15.h, horizontal: 30.w),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.h),
            blurRadius: 10.r,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: () {
          // Navigate to violation details page
          context.goNamed(AppRoutes.violationDetails, extra: violation);
        },
        elevation: 0,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          children: [
            _buildUpperPart(context),
            Divider(
              height: 1.sp,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.15),
            ),
            Expanded(child: _buildBottomPart(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildUpperPart(BuildContext context) {
    return SizedBox(
      height: 45.h,
      child: Row(
        children: [
          // Violation type icon
          15.horizontalSpace,
          Padding(
            padding: EdgeInsets.only(top: 2.5.sp),
            child: SvgPicture.asset(
              ViolationTypes.values
                  .firstWhere(
                    (element) => element.id == violation.violationTypeId,
                  )
                  .asset,
              height: 20.sp,
              width: 20.sp,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),
          ),

          // Violation type name
          10.horizontalSpace,
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child:
                  Text(
                    ViolationTypes.values
                        .firstWhere(
                          (element) => element.id == violation.violationTypeId,
                        )
                        .name,
                    style: AppStyles.f18w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
            ),
          ),

          // Humanized creation time
          Text(
            violation.humanizedTime,
            style: AppStyles.f14w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textDirection: ui.TextDirection.ltr,
            textAlign: TextAlign.start,
          ),

          // New violations detected indicator
          5.horizontalSpace,
          Visibility(
            visible: violation.isPusherGenerated,
            child: Padding(
              padding: EdgeInsets.only(top: 2.5.sp),
              child: CircleAvatar(
                radius: 5.sp,
                backgroundColor: Colors.green.shade600,
              ),
            ),
          ),
          10.horizontalSpace,
        ],
      ),
    );
  }

  Widget _buildBottomPart(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
      child: Row(
        children: [
          Expanded(child: _buildHeadersColumn(context)),
          10.verticalSpace,
          Expanded(flex: 3, child: _buildValuesColumn(context)),
        ],
      ),
    );
  }

  Widget _buildHeadersColumn(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "${AppStrings.priority.tr()}:",
              softWrap: false,
              style: AppStyles.f18w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
        20.verticalSpace,
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "${AppStrings.camera.tr()}:",
              softWrap: false,
              style: AppStyles.f18w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildValuesColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child:
                Text(
                  ViolationTypes.values
                      .firstWhere(
                        (element) => element.id == violation.violationTypeId,
                      )
                      .priority
                      .name,
                  style: AppStyles.f18w400.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).tr(),
          ),
        ),
        20.verticalSpace,
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              violation.camera!.name,
              style: AppStyles.f18w400.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
