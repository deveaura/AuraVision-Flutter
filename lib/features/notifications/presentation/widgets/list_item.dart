part of '../pages/notifications_page.dart';

class _ListItem extends StatefulWidget {
  final NotificationModel notification;
  final NotificationsViewMode viewMode;

  const _ListItem({required this.notification, required this.viewMode});

  @override
  State<_ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<_ListItem> {
  late NotificationModel notification;

  @override
  void initState() {
    super.initState();
    notification = widget.notification;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        return AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: ListTile(
            onTap:
                (notification.isRead ||
                        widget.viewMode == NotificationsViewMode.campus)
                    ? null
                    : () {
                      context.read<NotificationsCubit>().markAsReadApi(
                        context,
                        notificationId: notification.id,
                      );
                      setState(
                        () =>
                            notification = notification.copyWith(isRead: true),
                      );
                    },
            minLeadingWidth: 0,
            leading:
                (notification.isRead ||
                        widget.viewMode == NotificationsViewMode.campus)
                    ? null
                    : Padding(
                      padding: EdgeInsets.only(top: 2.5.sp),
                      child: CircleAvatar(
                        radius: 5.sp,
                        backgroundColor: Colors.green.shade600,
                      ),
                    ),
            title: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      widget.notification.title,
                      style: AppStyles.f23w700.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                15.horizontalSpace,
                Text(
                  widget.notification.humanizedTime,
                  textDirection: ui.TextDirection.ltr,
                  style: AppStyles.f16w700.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            subtitle:
                !(notification.isRead ||
                        widget.viewMode == NotificationsViewMode.campus)
                    ? null
                    : TextScroll(
                      widget.notification.message,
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
          ),
        );
      },
    );
  }
}
