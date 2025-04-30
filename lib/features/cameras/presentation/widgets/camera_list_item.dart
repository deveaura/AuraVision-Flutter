import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/app_locals.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/models/camera_model.dart';
import '../../../../shared/widgets/network_image_preview.dart';

class CameraListItem extends StatelessWidget {
  final CameraModel camera;
  const CameraListItem({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335.w,
      height: 235.h,
      margin: EdgeInsets.symmetric(vertical: 15.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 10.h),
            blurRadius: 10.r,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: () {
          final ipCameraUrl =
              "http://${camera.ip}:${camera.port}/h264_ulaw.sdp";
          // TODO: Logic for openning IP camera URL in landscape fullscreen mode
        },
        elevation: 0,
        color: Theme.of(context).colorScheme.surface,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.center,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,

                  borderRadius: BorderRadius.circular(20.r),
                ),
                child:
                    (camera.imageUrl == null)
                        ? Icon(
                          Icons.broken_image_outlined,
                          size: 40.sp,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        )
                        : NetworkImagePreview(
                          imageUrl: camera.imageUrl!,
                          fit: BoxFit.cover,
                        ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14.sp),
              child: Row(
                children: [
                  SizedBox(width: 14.sp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          camera.name,
                          style: AppStyles.f18w700.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        TextScroll(
                          camera.description,
                          style: AppStyles.f16w400.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          textDirection: Directionality.of(context),
                          pauseBetween: const Duration(seconds: 2),
                          velocity: Velocity(pixelsPerSecond: Offset(45.sp, 0)),
                          intervalSpaces: 20,
                          fadedBorder: true,
                          fadedBorderWidth: 0.025,
                          fadeBorderSide:
                              context.locale == AppLocals.arabicLocal
                                  ? FadeBorderSide.left
                                  : FadeBorderSide.right,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.fullscreen_rounded,
                    size: 35.sp,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  SizedBox(width: 20.sp),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
