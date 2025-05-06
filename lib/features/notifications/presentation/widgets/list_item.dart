part of '../pages/notifications_page.dart';

class _ListItem extends StatelessWidget {
  final NotificationModel notification;

  const _ListItem({required this.notification});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        // TODO: need to figure out the functionality here
      },
      title: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                notification.title,
                style: AppStyles.f23w700.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          15.horizontalSpace,
          Text(
            notification.humanizedTime,
            textDirection: ui.TextDirection.ltr,
            style: AppStyles.f16w400.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      subtitle: TextScroll(
        notification.message,
        style: AppStyles.f18w400.copyWith(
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
    );
  }
}
