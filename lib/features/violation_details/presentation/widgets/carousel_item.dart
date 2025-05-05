part of '../pages/violation_details_page.dart';

class _CarouselItem extends StatelessWidget {
  final Widget child;
  final int index;
  final bool forceShowControls;
  final VoidCallback onRetakePressed;
  final VoidCallback onDeletePressed;
  const _CarouselItem({
    required this.child,
    required this.index,
    required this.onRetakePressed,
    required this.onDeletePressed,
    this.forceShowControls = false,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<ViolationDetailsCubit>(context);
    return Stack(
      alignment: AlignmentDirectional.topEnd,
      children: [
        child,
        Offstage(
          offstage:
              (!cubit.isViolationPending())
                  ? true
                  : (forceShowControls)
                  ? false
                  : index + 1 <= cubit.originalStudentInfoLength,
          child: _buildControlsRow(context),
        ),
      ],
    );
  }

  Padding _buildControlsRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.sp),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(5.sp),
            child: SizedBox(
              width: 20.sp,
              height: 20.sp,
              child: IconButton(
                onPressed: onRetakePressed,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                icon: Icon(
                  Icons.refresh_rounded,
                  size: 20.sp,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(5.sp),
            child: SizedBox(
              width: 20.sp,
              height: 20.sp,
              child: IconButton(
                onPressed: onDeletePressed,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                icon: Icon(
                  Icons.close,
                  size: 20.sp,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
