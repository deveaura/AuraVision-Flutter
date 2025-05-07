import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/quit_on_double_back.dart';
import '../../../cameras/presentation/pages/cameras_page.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../processed_violations/presentation/pages/processed_violations_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../violations/presentation/pages/violations_page.dart';
import '../cubit/home_cubit.dart';
import '../widgets/custom_navigation_bar.dart';

part '../widgets/home_app_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().connectTopicAndPusher();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<HomeCubit>(context);
    return QuitOnDoubleBack(
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            buildWhen:
                (_, current) => current.isAnyOf([
                  (state) => state.status == HomeStatus.connecting,
                  (state) => state.status == HomeStatus.connected,
                  (state) => state.status == HomeStatus.error,
                ]),
            builder: (context, state) {
              if (state.status == HomeStatus.connecting) {
                return LoadingDialog();
              } else if (state.status == HomeStatus.connected) {
                return Column(
                  children: [
                    _HomeAppBar(),
                    Expanded(
                      child: PageView(
                        controller: cubit.pageController,
                        onPageChanged: (newIndex) {
                          cubit.changePage(CurrentHomePage.values[newIndex]);
                        },
                        children: [
                          ViolationsPage(),
                          CamerasPage(),
                          ProcessedViolationsPage(),
                          ProfilePage(),
                        ],
                      ),
                    ),
                    CustomNavigationBar(
                      items: [
                        CustomNavigationItem(
                          title: AppStrings.violations,
                          asset: ScalableAsset.banned,
                        ),
                        CustomNavigationItem(
                          title: AppStrings.cameras,
                          asset: ScalableAsset.surveillanceCamera,
                        ),
                        CustomNavigationItem(
                          title: AppStrings.records,
                          asset: ScalableAsset.tasks,
                        ),
                        CustomNavigationItem(
                          title: AppStrings.myAccount,
                          asset: ScalableAsset.person,
                        ),
                      ],
                    ),
                  ],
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
        ),
      ),
    );
  }
}
