part of '../pages/home_page.dart';

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar();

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
              onPressed: () => context.goNamed(AppRoutes.notifications),
              asset: ScalableAsset.notification,
            ),
            Expanded(
              child:
                  Text(
                    AppStrings.auraVision,
                    textAlign: TextAlign.center,
                    style: AppStyles.appBarLogoStyle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
            ),
            _buildCustomIconButton(
              context,
              onPressed: () => context.goNamed(AppRoutes.settings),
              asset: ScalableAsset.settings,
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
