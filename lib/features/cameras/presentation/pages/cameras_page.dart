import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../token_management/token_management.dart';
import '../cubit/cameras_cubit.dart';
import '../widgets/camera_list_item.dart';

part '../widgets/search_filter.dart';

class CamerasPage extends StatefulWidget {
  const CamerasPage({super.key});

  @override
  State<CamerasPage> createState() => _CamerasPageState();
}

class _CamerasPageState extends State<CamerasPage> {
  final scrollController = ScrollController();
  late final CamerasCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<CamerasCubit>(context);
    cubit.initialize(context);
    setupScrollListener();
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  // Setup scroll controller to detect when we need to load more
  void setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 100) {
        if (cubit.state.status == CamerasStatus.loading ||
            cubit.state.status == CamerasStatus.loadingMore) {
          return;
        }
        cubit.load(context, loadMore: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, tokenState) {
        if (tokenState is Authenticated &&
            cubit.state.status == CamerasStatus.error) {
          cubit.initialize(context);
        }
      },
      child: Column(
        children: [
          _SearchFilter(),
          Expanded(
            child: BlocBuilder<CamerasCubit, CamerasState>(
              buildWhen:
                  (previous, current) => previous.status != current.status,
              builder: (context, state) {
                if (state.status == CamerasStatus.loading) {
                  return LoadingDialog();
                } else if (state.status == CamerasStatus.error) {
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
                  if (state.model!.cameras.isNotEmpty) {
                    return _buildPageContent(state);
                  } else {
                    return Center(
                      child:
                          Text(
                            AppStrings.nothingToShow,
                            style: AppStyles.f20w400.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ).tr(),
                    );
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageContent(CamerasState state) {
    return FadeShaderMask(
      tileMode: TileMode.mirror,
      child: CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverToBoxAdapter(child: 20.verticalSpace),
          SliverList.builder(
            addAutomaticKeepAlives: false,
            itemCount: state.model!.cameras.length,
            itemBuilder: (context, index) {
              return CameraListItem(camera: state.model!.cameras[index]);
            },
          ),
          if (state.status == CamerasStatus.loadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: LoadingDialog(size: 30.r),
              ),
            ),
          SliverToBoxAdapter(child: 30.verticalSpace),
        ],
      ),
    );
  }
}
