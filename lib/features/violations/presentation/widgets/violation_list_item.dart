import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../../../../shared/data/models/violation_types_enum.dart';

class ViolationListItem extends StatelessWidget {
  final ViolationModel violation;
  const ViolationListItem({super.key, required this.violation});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300.w,
      height: 225.h,
      margin: EdgeInsets.symmetric(vertical: 15.h, horizontal: 40.w),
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
        color: Theme.of(context).colorScheme.surface,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildSvgIcon(context),
            _buildTypeRow(context),
            _buildPriorityRow(context),
            _buildCameraInfoRow(context),
            5.verticalSpace,
          ],
        ),
      ),
    );
  }

  SvgPicture _buildSvgIcon(BuildContext context) {
    return SvgPicture.asset(
      ViolationTypes.values
          .firstWhere((element) => element.id == violation.violationTypeId)
          .asset,
      height: 30.sp,
      width: 30.sp,
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.primary,
        BlendMode.srcIn,
      ),
    );
  }

  Row _buildTypeRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "${AppStrings.violationType.tr()}:",
          style: AppStyles.f18w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        10.horizontalSpace,
        Text(
          ViolationTypes.values
              .firstWhere((element) => element.id == violation.violationTypeId)
              .name,
          style: AppStyles.f18w400.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Row _buildPriorityRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "${AppStrings.priority.tr()}:",
          style: AppStyles.f18w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        40.horizontalSpace,
        Text(
          ViolationTypes.values
              .firstWhere((element) => element.id == violation.violationTypeId)
              .priority
              .name,
          style: AppStyles.f18w400.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ).tr(),
      ],
    );
  }

  Row _buildCameraInfoRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          violation.camera!.name,
          style: AppStyles.f18w400.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
