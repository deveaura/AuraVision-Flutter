import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 65.h,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 25.w),
        child: Row(
          children: [
            _buildCustomIconButton(
              context,
              onPressed: () {},
              asset: AppAssets.scalable.notification,
            ),
            Expanded(
              child: Text(
                AppStrings.auraVision,
                textAlign: TextAlign.center,
                style: AppStyles.appBarLogoStyle.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            _buildCustomIconButton(
              context,
              onPressed: () {},
              asset: AppAssets.scalable.settings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomIconButton(
    BuildContext context, {
    required String asset,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      icon: SvgPicture.asset(
        asset,
        height: 35.sp,
        width: 35.sp,
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.onSurface,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
