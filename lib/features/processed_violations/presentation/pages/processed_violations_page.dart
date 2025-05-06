import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/time_filter_types_enum.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/processed_violations_cubit.dart';

part '../widgets/list_item.dart';
part '../widgets/filter_bottom_sheet.dart';
part '../widgets/filter_button.dart';
part '../widgets/violations_filter.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  @override
  void initState() {
    super.initState();
    final cubit = BlocProvider.of<ProcessedViolationsCubit>(context);
    cubit.getProcessedViolationsApi();
    cubit.setupScrollListener();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProcessedViolationsCubit, ProcessedViolationsState>(
      buildWhen:
          (_, current) => current.isAnyOf([
            (state) => state.status == ProcessedViolationsStatus.loading,
            (state) => state.status == ProcessedViolationsStatus.loadingMore,
            (state) => state.status == ProcessedViolationsStatus.loaded,
            (state) => state.status == ProcessedViolationsStatus.error,
          ]),
      builder: (context, state) {
        if (state.status == ProcessedViolationsStatus.loading) {
          return LoadingDialog();
        } else if (state.status == ProcessedViolationsStatus.error) {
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
          if (state.model!.violations.isEmpty) {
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
        }
      },
    );
  }
}

Widget _buildPageContent(BuildContext context, ProcessedViolationsState state) {
  return Column(
    children: [
      _ViolationsFilter(),
      Expanded(
        child: FadeShaderMask(
          tileMode: TileMode.mirror,
          child: CustomScrollView(
            controller: context.select(
              (ProcessedViolationsCubit cubit) => cubit.scrollController,
            ),
            slivers: [
              SliverToBoxAdapter(child: 20.verticalSpace),
              SliverList.builder(
                addAutomaticKeepAlives: false,
                itemCount: state.model!.violations.length,
                itemBuilder: (context, index) {
                  return _ListItem(violation: state.model!.violations[index]);
                },
              ),
              if (state.status == ProcessedViolationsStatus.loadingMore)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: LoadingDialog(size: 30.r),
                  ),
                ),
              SliverToBoxAdapter(child: 30.verticalSpace),
            ],
          ),
        ),
      ),
    ],
  );
}
