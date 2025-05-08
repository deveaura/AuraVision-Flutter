part of '../pages/processed_violations_page.dart';

class _FilterButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isSelected;
  final bool isBottomSheetMode;
  final String? asset;

  const _FilterButton({
    required this.label,
    required this.onPressed,
    this.isSelected = false,
    this.isBottomSheetMode = true,
    this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color:
            (isBottomSheetMode)
                ? (isSelected)
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHigh
                : (onPressed != null)
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.sp),
            blurRadius: 4.r,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: MaterialButton(
        onPressed: onPressed,
        height: 30.sp,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        color: Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 15.sp),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (asset != null && isBottomSheetMode)
              SvgPicture.asset(
                asset!,
                height: 20.sp,
                width: 20.sp,
                colorFilter: ColorFilter.mode(
                  (isSelected)
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.primary,
                  BlendMode.srcIn,
                ),
              ),
            if (!isBottomSheetMode)
              Padding(
                padding: EdgeInsetsDirectional.only(top: 2.5.sp, end: 5.sp),
                child: Icon(
                  Icons.close,
                  size: 15.sp,
                  color: Theme.of(context).colorScheme.surface,
                ),
              ),
            Expanded(
              flex: (isBottomSheetMode) ? 1 : 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child:
                    Text(
                      label,
                      style: AppStyles.f14w400.copyWith(
                        color:
                            (isBottomSheetMode)
                                ? (isSelected)
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).colorScheme.surface,
                      ),
                    ).tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
