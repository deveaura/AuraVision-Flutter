import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../token_management/token_management.dart';
import '../cubit/violations_cubit.dart';

part '../widgets/violation_list_item.dart';

class ViolationsPage extends StatefulWidget {
  const ViolationsPage({super.key});

  @override
  State<ViolationsPage> createState() => _ViolationsPageState();
}

class _ViolationsPageState extends State<ViolationsPage> {
  late final ViolationsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ViolationsCubit>();
    _cubit.subscribeToViolationsChannel();
    _cubit.init(context);
  }

  @override
  void dispose() {
    _cubit.unsubscribeFromViolationsChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated &&
            _cubit.state.status == ViolationsStatus.error) {
          _cubit.init(context);
        }
      },
      child: Stack(
        alignment: AlignmentDirectional.bottomEnd,
        children: [
          _buildPageContent(),
          PositionedDirectional(
            end: 15.w,
            bottom: 20.h,
            child: _buildCreateViolationButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent() {
    return BlocBuilder<ViolationsCubit, ViolationsState>(
      builder: (context, state) {
        if (state.status == ViolationsStatus.loading) {
          return LoadingDialog();
        } else if (state.status == ViolationsStatus.error) {
          return Center(
            child:
                Text(
                  AppStrings.somethingWentWrong,
                  style: AppStyles.f20w400.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).tr(),
          );
        } else {
          if (state.violations.isNotEmpty) {
            return FadeShaderMask(
              tileMode: TileMode.mirror,
              child: ListView.builder(
                controller: _cubit.scrollController,
                itemCount: state.violations.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(top: (index == 0) ? 50.h : 0),
                    child: _ViolationListItem(
                      violation: state.violations[index],
                    ),
                  );
                },
              ),
            );
          } else {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    ScalableAsset.securityChecked,
                    height: 70.sp,
                    width: 70.sp,
                    colorFilter: ColorFilter.mode(
                      Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                      BlendMode.srcIn,
                    ),
                  ),
                  30.verticalSpace,
                  Text(
                    AppStrings.noDetectedViolation,
                    style: AppStyles.f18w400.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
                ],
              ),
            );
          }
        }
      },
    );
  }

  Widget _buildCreateViolationButton(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => context.goNamed(AppRoutes.createViolation),
      backgroundColor: Theme.of(context).colorScheme.onSurface,
      shape: CircleBorder(),
      child: Icon(
        Icons.add,
        size: 50.sp,
        color: Theme.of(context).colorScheme.surface,
      ),
    );
  }
}
