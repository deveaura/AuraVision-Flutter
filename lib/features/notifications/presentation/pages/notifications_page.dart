import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../token_management/token_management.dart';
import '../../../violations/presentation/cubit/violations_cubit.dart';
import '../cubit/notifications_cubit.dart';

part '../widgets/list_item.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final CurrentHomePage currentHomePage;
  late final NotificationsCubit cubit;

  // For subscribing to violations channel on [dispose] call for this page
  // if the user was in the pending violations page
  late final ViolationsCubit violationsCubit;

  @override
  void initState() {
    super.initState();
    currentHomePage = BlocProvider.of<HomeCubit>(context).state.currentPage;
    violationsCubit = BlocProvider.of<ViolationsCubit>(context);
    cubit = BlocProvider.of<NotificationsCubit>(context);
    cubit.getNotificationsApi(context);
    cubit.setupScrollListener(context);
    cubit.subscribeToChannel(cubit.personalChannelName);
  }

  @override
  void dispose() {
    cubit.unsubscribeFromChannel(cubit.personalChannelName);
    cubit.unsubscribeFromChannel(cubit.violationsChannelName).then((_) {
      if (currentHomePage == CurrentHomePage.pendingViolations) {
        violationsCubit.subscribeToViolationsChannel();
      }
    });
    if (currentHomePage == CurrentHomePage.pendingViolations) {
      violationsCubit.getDetectedViolationsApi(context);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, tokenState) {
        if (tokenState is Authenticated &&
            cubit.state.status == NotificationsStatus.error) {
          cubit.getNotificationsApi(context);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              CustomAppBar(title: AppStrings.notifications),
              10.verticalSpace,
              _buildNotificationsFilterRow(context),
              Expanded(
                child: BlocBuilder<NotificationsCubit, NotificationsState>(
                  buildWhen:
                      (_, current) => current.isAnyOf([
                        (state) => state.status == NotificationsStatus.loading,
                        (state) => state.status == NotificationsStatus.loaded,
                        (state) => state.status == NotificationsStatus.error,
                        (state) =>
                            state.status == NotificationsStatus.loadingMore,
                      ]),
                  builder: (context, state) {
                    if (state.status == NotificationsStatus.loading) {
                      return LoadingDialog();
                    } else if (state.status == NotificationsStatus.error) {
                      return Center(
                        child:
                            Text(
                              AppStrings.somethingWentWrong,
                              style: AppStyles.f20w400.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ).tr(),
                      );
                    } else if (state.model!.notifications.isEmpty) {
                      return Center(
                        child:
                            Text(
                              AppStrings.nothingToShow,
                              style: AppStyles.f20w400.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ).tr(),
                      );
                    } else {
                      return _buildPageContent(context, state);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationsFilterRow(BuildContext context) {
    final cubit = BlocProvider.of<NotificationsCubit>(context);
    return BlocConsumer<NotificationsCubit, NotificationsState>(
      listenWhen:
          (_, current) => current.status == NotificationsStatus.viewModeChanged,
      listener: (context, state) {
        if (state.status == NotificationsStatus.viewModeChanged) {
          cubit.getNotificationsApi(context);
        }
      },
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Public notifications filter
            SizedBox(
              width: 110.sp,
              child: _buildMaterialButton(
                context,
                onPressed:
                    (state.status == NotificationsStatus.loading ||
                            state.status == NotificationsStatus.loadingMore)
                        ? null
                        : () {
                          cubit.setViewMode(
                            mode: NotificationsViewMode.campus,
                            currentHomePage: currentHomePage,
                          );
                        },
                label: AppStrings.public,
                isSelected: state.viewMode == NotificationsViewMode.campus,
              ),
            ),
            40.horizontalSpace,
            // Private notifications filter
            SizedBox(
              width: 110.sp,
              child: _buildMaterialButton(
                context,
                onPressed:
                    (state.status == NotificationsStatus.loading ||
                            state.status == NotificationsStatus.loadingMore)
                        ? null
                        : () {
                          cubit.setViewMode(
                            mode: NotificationsViewMode.personal,
                            currentHomePage: currentHomePage,
                          );
                        },
                label: AppStrings.private,
                isSelected: state.viewMode == NotificationsViewMode.personal,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMaterialButton(
    BuildContext context, {
    required VoidCallback? onPressed,
    required String label,
    required bool isSelected,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      elevation: 5,
      color:
          (isSelected)
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.surfaceContainerHigh,
      disabledColor:
          (isSelected)
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)
              : Theme.of(context).colorScheme.surfaceContainerHigh,
      padding: EdgeInsets.symmetric(vertical: 15.sp, horizontal: 25.sp),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      height: 40.sp,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child:
            Text(
              label,
              style: AppStyles.f18w800.copyWith(
                color:
                    (isSelected)
                        ? Theme.of(context).colorScheme.surface
                        : Theme.of(context).colorScheme.onSurface,
              ),
            ).tr(),
      ),
    );
  }

  Widget _buildPageContent(BuildContext context, NotificationsState state) {
    return FadeShaderMask(
      tileMode: TileMode.mirror,
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        buildWhen:
            (_, current) =>
                current.status == NotificationsStatus.pusherNotification,
        builder: (context, state) {
          return CustomScrollView(
            controller: context.select(
              (NotificationsCubit cubit) => cubit.scrollController,
            ),
            slivers: [
              SliverToBoxAdapter(child: 30.verticalSpace),
              SliverList.separated(
                addAutomaticKeepAlives: false,
                itemCount: state.model!.notifications.length,
                itemBuilder: (context, index) {
                  final notification = state.model!.notifications[index];
                  return _ListItem(
                    key: ValueKey(notification.id),
                    index: index,
                    viewMode: state.viewMode,
                  );
                },
                separatorBuilder:
                    (context, index) => Divider(
                      thickness: 1.sp,
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                    ),
              ),
              if (state.status == NotificationsStatus.loadingMore)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: LoadingDialog(size: 30.r),
                  ),
                ),
              SliverToBoxAdapter(child: 30.verticalSpace),
            ],
          );
        },
      ),
    );
  }
}
