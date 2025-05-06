part of 'custom_navigation_bar.dart';

class CustomNavigationItem {
  final String title, asset;

  CustomNavigationItem({required this.title, required this.asset});
}

class _NavigationBarItem extends StatelessWidget {
  final int index;
  final String title;
  final String asset;
  const _NavigationBarItem({
    required this.index,
    required this.title,
    required this.asset,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: () {
        context.read<HomeCubit>().pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      },
      elevation: 0,
      shape: StadiumBorder(),
      padding: EdgeInsets.zero,
      child: BlocBuilder<HomeCubit, HomeState>(
        buildWhen: (_, current) => current.status == HomeStatus.pageChanged,
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child:
                (state.currentPage.index == index)
                    ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child:
                              Text(
                                title,
                                style: AppStyles.f18w800.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ).tr(),
                        ),
                        Container(
                          height: 8.sp,
                          width: 34.sp,
                          margin: EdgeInsets.only(top: 5.sp),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(30.r),
                            boxShadow: [
                              BoxShadow(
                                offset: Offset(0, 4.h),
                                blurRadius: 4.r,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.25),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                    : SvgPicture.asset(
                      asset,
                      width: 35.sp,
                      height: 35.sp,
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).colorScheme.onSurface,
                        BlendMode.srcIn,
                      ),
                    ),
          );
        },
      ),
    );
  }
}
