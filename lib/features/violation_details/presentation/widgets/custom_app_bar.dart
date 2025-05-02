part of '../pages/violation_details_page.dart';

class _CustomAppBar extends StatelessWidget {
  const _CustomAppBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60.sp,
      child: Row(
        children: [
          Expanded(
            child: Container(
              alignment: AlignmentDirectional.centerStart,
              margin: EdgeInsetsDirectional.only(start: 10.sp),
              child: IconButton(
                onPressed: () => context.pop(),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 30.sp,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              AppStrings.violationDetails,
              textAlign: TextAlign.center,
              style: AppStyles.f25w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Spacer(),
        ],
      ),
    );
  }
}
