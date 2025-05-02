import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/data/models/camera_model.dart';

class SearchFilterRow extends StatelessWidget {
  final List<CameraModel> cameras;
  const SearchFilterRow({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    final List<String> floors = [];
    for (final camera in cameras) {
      if (floors.contains(camera.floor)) continue;
      floors.add(camera.floor);
    }

    return SizedBox(
      height: 40.sp,
      child: Row(
        children: [
          SizedBox(width: 20.sp),
          _buildSearchButton(context),
          SizedBox(width: 10.sp),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: floors.length,
              itemBuilder: (context, index) {
                return _buildFloorFilterItem(context);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloorFilterItem(BuildContext context) {
    return Container(
      height: 28.sp,
      margin: EdgeInsetsDirectional.only(end: 10.sp),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.sp),
            blurRadius: 4.r,
            color: Theme.of(
              context,
            ).colorScheme.onPrimaryContainer.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: () {
          // TODO
        },
        elevation: 0,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        color: Theme.of(context).colorScheme.primaryContainer,
        child:
            Text(
              "${AppStrings.floor} 1",
              style: AppStyles.f12w800.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ).tr(),
      ),
    );
  }

  IconButton _buildSearchButton(BuildContext context) {
    return IconButton(
      onPressed: () {
        // TODO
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
}
