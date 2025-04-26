import 'package:auravision/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../cameras/presentation/pages/cameras_page.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../records/presentation/pages/records_page.dart';
import '../../../violations/presentation/pages/violations_page.dart';
import '../cubit/home_cubit.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_navigation_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = BlocProvider.of<HomeCubit>(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(),
            Expanded(
              child: PageView(
                controller: cubit.pageController,
                onPageChanged: (newIndex) {
                  cubit.triggerPageChangeState(newIndex);
                },
                children: [
                  ViolationsPage(),
                  CamerasPage(),
                  RecordsPage(),
                  ProfilePage(),
                ],
              ),
            ),
            CustomNavigationBar(
              items: [
                CustomNavigationItem(
                  title: AppStrings.violations,
                  asset: AppAssets.scalable.banned,
                ),
                CustomNavigationItem(
                  title: AppStrings.cameras,
                  asset: AppAssets.scalable.surveillanceCamera,
                ),
                CustomNavigationItem(
                  title: AppStrings.records,
                  asset: AppAssets.scalable.tasks,
                ),
                CustomNavigationItem(
                  title: AppStrings.myAccount,
                  asset: AppAssets.scalable.person,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
