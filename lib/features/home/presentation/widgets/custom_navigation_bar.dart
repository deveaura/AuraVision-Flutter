import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/theme/app_styles.dart';
import '../cubit/home_cubit.dart';

part 'custom_navigation_item.dart';

class CustomNavigationBar extends StatelessWidget {
  final List<CustomNavigationItem> items;
  const CustomNavigationBar({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70.sp,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              width: 1.sp,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.sp),
          child: Row(
            children: List<Widget>.generate(
              items.length,
              (index) => Expanded(
                child: _NavigationBarItem(
                  index: index,
                  title: items[index].title,
                  asset: items[index].asset,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
