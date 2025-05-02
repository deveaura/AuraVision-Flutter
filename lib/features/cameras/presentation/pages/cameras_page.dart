import 'package:auravision/core/utilities/globals.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/cameras_cubit.dart';
import '../widgets/camera_list_item.dart';
import '../widgets/search_filter_row.dart';

class CamerasPage extends StatefulWidget {
  const CamerasPage({super.key});

  @override
  State<CamerasPage> createState() => _CamerasPageState();
}

class _CamerasPageState extends State<CamerasPage> {
  @override
  void initState() {
    super.initState();
    context.read<CamerasCubit>().getCamerasByCampusApi(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CamerasCubit, CamerasState>(
      buildWhen:
          (_, current) => current.isAnyOf([
            (state) => state.status == CamerasStatus.loaded,
            (state) => state.status == CamerasStatus.loading,
            (state) => state.status == CamerasStatus.error,
          ]),
      builder: (context, state) {
        if (state.status == CamerasStatus.loading) {
          return LoadingDialog();
        } else if (state.status == CamerasStatus.loaded) {
          if (state.model!.cameras.isNotEmpty) {
            return _buildLoadedView(state);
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
    );
  }

  Widget _buildLoadedView(CamerasState state) {
    return Column(
      children: [
        SearchFilterRow(cameras: state.model!.cameras),
        20.verticalSpace,
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            child: ListView.builder(
              itemCount: state.model!.cameras.length,
              itemBuilder: (context, index) {
                return CameraListItem(camera: state.model!.cameras[index]);
              },
            ),
          ),
        ),
      ],
    );
  }
}
