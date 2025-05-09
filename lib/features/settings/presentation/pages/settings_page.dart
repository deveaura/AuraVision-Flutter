import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/notifications_service.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../../../shared/data/models/notification_sound_enum.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/presentation/cubit/theme/theme_cubit.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/confirmation_dialog.dart';

part '../widgets/custom_radio_list_tile.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final SettingsCubit cubit;
  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<SettingsCubit>(context);
    cubit.initializeSoundSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(title: AppStrings.settings),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    //  Theme section
                    60.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildSectionHeader(
                        context,
                        title: AppStrings.theme.tr(),
                        icon: Icons.contrast,
                      ),
                    ),
                    20.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildThemeRadioButtons(),
                    ),
                    40.verticalSpace,
                    Divider(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                      thickness: 1.sp,
                    ),

                    //  Language section
                    20.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildSectionHeader(
                        context,
                        title: AppStrings.appLanguage.tr(),
                        icon: Icons.language,
                      ),
                    ),
                    20.verticalSpace,
                    _buildLanguageRadioButtons(context),
                    40.verticalSpace,
                    Divider(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                      thickness: 1.sp,
                    ),

                    //  Notification sound section
                    20.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: _buildSectionHeader(
                        context,
                        title: AppStrings.notificationSound.tr(),
                        icon: Icons.notifications,
                      ),
                    ),
                    20.verticalSpace,
                    _buildNotificationSoundRadioButtons(context),
                    40.verticalSpace,
                    Divider(
                      color: Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.5),
                      thickness: 1.sp,
                    ),

                    //  Logout button section
                    20.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.sp),
                      child: _buildLogoutButton(context),
                    ),
                    40.verticalSpace,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, size: 30.sp, color: Theme.of(context).colorScheme.onSurface),
        SizedBox(width: 10.sp),
        Text(
          "$title :",
          style: AppStyles.f25w700.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeRadioButtons() {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CustomRadioListTile<ThemeMode>(
              value: ThemeMode.light,
              groupValue: state.themeMode,
              title: AppStrings.lightTheme,
              onChanged:
                  (value) => context.read<ThemeCubit>().setThemeMode(false),
            ),
            _CustomRadioListTile<ThemeMode>(
              value: ThemeMode.dark,
              groupValue: state.themeMode,
              title: AppStrings.darkTheme,
              onChanged:
                  (value) => context.read<ThemeCubit>().setThemeMode(true),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageRadioButtons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CustomRadioListTile<Locale>(
          value: AppLocals.arabicLocal,
          groupValue: context.locale,
          title: AppStrings.arabic,
          onChanged:
              (value) async => await _changeLanguage(context, value: value!),
        ),
        _CustomRadioListTile<Locale>(
          value: AppLocals.englishLocal,
          groupValue: context.locale,
          title: AppStrings.english,
          onChanged:
              (value) async => await _changeLanguage(context, value: value!),
        ),
      ],
    );
  }

  Future<void> _changeLanguage(
    BuildContext context, {
    required Locale value,
  }) async {
    LoadingDialog.show(context, color: Theme.of(context).colorScheme.surface);
    await Future.delayed(const Duration(milliseconds: 500));
    if (context.mounted) {
      await context.setLocale(value);
    }
    if (context.mounted) {
      context.goNamed(AppRoutes.splashScreen);
    }
  }

  Widget _buildNotificationSoundRadioButtons(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return Column(
          children: [
            _CustomRadioListTile<NotificationSound>(
              value: NotificationSound.defaultSound,
              groupValue: state.currentSound,
              title: AppStrings.defaultSound,
              onChanged: (value) => cubit.setNotificationSound(value!),
            ),
            _CustomRadioListTile<NotificationSound>(
              value: NotificationSound.specialSound,
              groupValue: state.currentSound,
              title: AppStrings.specialSound,
              onChanged: (value) => cubit.setNotificationSound(value!),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) async {
        if (state.status == SettingsStatus.success) {
          final campusAreaId = getIt<ChannelsCredentialsModel>().campusAreaId;
          final notifications = getIt<NotificationsService>();
          await notifications.messaging.unsubscribeFromTopic(
            "campusArea$campusAreaId",
          );

          if (getIt.isRegistered<TokensModel>()) {
            await getIt.unregister<TokensModel>();
          }
          if (getIt.isRegistered<ChannelsCredentialsModel>()) {
            await getIt.unregister<ChannelsCredentialsModel>();
          }
          await getIt.get<FlutterSecureStorage>().deleteAll();
          if (context.mounted) context.goNamed(AppRoutes.splashScreen);
        } else if (state.status == SettingsStatus.error) {
          AppToast.show(
            context: context,
            type: AppToastType.error,
            description: AppStrings.somethingWentWrong.tr(),
          );
        }
      },
      child: ListTile(
        onTap: () {
          ConfirmationDialog.show(
            context,
            title: AppStrings.doYouWantLogout.tr(),
            onConfirmPressed: () async {
              await cubit.logoutApi(context);
            },
            onDenyPressed: () => context.pop(),
          );
        },
        leading: Padding(
          padding: EdgeInsets.only(top: 5.sp),
          child: Icon(
            Icons.logout,
            size: 30.sp,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        title: Row(
          children: [
            Text(
              AppStrings.logout,
              style: AppStyles.f25w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ).tr(),
          ],
        ),
      ),
    );
  }
}
