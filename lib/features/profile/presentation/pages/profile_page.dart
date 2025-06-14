import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../token_management/token_management.dart';
import '../cubit/profile_cubit.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<ProfileCubit>(context);
    cubit.getUserProfileApi(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, tokenState) {
        if (tokenState is Authenticated &&
            cubit.state.status == ProfileStatus.error) {
          cubit.getUserProfileApi(context);
        }
      },
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          if (state.status == ProfileStatus.loading) {
            return LoadingDialog();
          } else if (state.status == ProfileStatus.loaded) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    30.verticalSpace,
                    Container(
                      width: 200.r,
                      height: 200.r,
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.primaryContainer,
                      ),
                      child: NetworkImagePreview(
                        fit: BoxFit.cover,
                        imageUrl:
                            "${ApiUrls.baseApiUrl}${state.model!.profile.image.url}",
                      ),
                    ),
                    15.verticalSpace,
                    Text(
                      "${state.model!.profile.firstName} ${state.model!.profile.lastName}",
                      style: AppStyles.f25w700.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    2.verticalSpace,
                    Text(
                      state.model!.username,
                      style: AppStyles.f18w400.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    55.verticalSpace,
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: 2.5.sp),
                      child: _buildInfoRow(
                        context,
                        icon: ScalableAsset.universityBuilding,
                        title: "${AppStrings.workPlace.tr()}:",
                        value: state.model!.campusArea.description,
                      ),
                    ),
                    35.verticalSpace,
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: 2.5.sp),
                      child: _buildInfoRow(
                        context,
                        icon: ScalableAsset.exam,
                        title: "${AppStrings.jobTitle.tr()}:",
                        value: state.model!.profile.jobTitle,
                      ),
                    ),
                    35.verticalSpace,
                    _buildInfoRow(
                      context,
                      icon: Icons.home,
                      title: "${AppStrings.homeAddress.tr()}:",
                      value: state.model!.profile.address,
                    ),
                    35.verticalSpace,
                    _buildInfoRow(
                      context,
                      icon: Icons.phone,
                      title: "${AppStrings.phoneNumber.tr()}:",
                      value: state.model!.profile.phoneNumber,
                    ),
                  ],
                ),
              ),
            );
          } else {
            return Center(
              child:
                  Text(
                    AppStrings.somethingWentWrong,
                    style: AppStyles.f20w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
            );
          }
        },
      ),
    );
  }

  ///
  /// [icon] parameter should either be of type [String] or [IconData], otherwise
  /// a default error icon will be displayed!
  Widget _buildInfoRow(
    BuildContext context, {
    required dynamic icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            (icon is String)
                ? SvgPicture.asset(
                  icon,
                  height: 30.sp,
                  width: 30.sp,
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.primary,
                    BlendMode.srcIn,
                  ),
                )
                : Icon(
                  (icon is IconData) ? icon : Icons.error,
                  size: 35.sp,
                  color: Theme.of(context).colorScheme.primary,
                ),
            SizedBox(width: 5.sp),
            Text(
              title,
              textAlign: TextAlign.start,
              style: AppStyles.f18w700.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppStyles.f18w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
