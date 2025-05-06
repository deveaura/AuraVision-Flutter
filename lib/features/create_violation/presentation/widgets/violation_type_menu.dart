part of '../pages/create_violation_page.dart';

class _ViolationTypeMenu extends StatelessWidget {
  const _ViolationTypeMenu();

  @override
  Widget build(BuildContext context) {
    return _buildWidget(context);
  }

  Widget _buildWidget(BuildContext context) {
    return BlocBuilder<CreateViolationCubit, CreateViolationState>(
      buildWhen:
          (_, current) =>
              current.status == CreateViolationStatus.changeViolation,
      builder: (context, state) {
        return DropdownMenu<ViolationTypes>(
          requestFocusOnTap: false,
          enableFilter: false,
          enableSearch: false,
          width: double.infinity,
          menuHeight: 0.4.sh,
          hintText: AppStrings.violationType.tr(),
          menuStyle: MenuStyle(
            alignment: Alignment.bottomCenter,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
          inputDecorationTheme: AppInputDecoration.theme(context).copyWith(
            prefixIconConstraints: BoxConstraints.tight(Size.square(50.sp)),
          ),
          leadingIcon: _buildLeadingListItemIcon(
            context,
            asset: state.violationType?.asset ?? ScalableAsset.banned,
          ),
          dropdownMenuEntries: List.generate(ViolationTypes.values.length, (
            index,
          ) {
            final violation = ViolationTypes.values[index];
            return DropdownMenuEntry(
              value: violation,
              label: violation.name.tr(),
              leadingIcon: _buildLeadingListItemIcon(
                context,
                asset: violation.asset,
              ),
            );
          }),
          onSelected:
              (value) => context
                  .read<CreateViolationCubit>()
                  .changeViolationType(value),
        );
      },
    );
  }

  Widget _buildLeadingListItemIcon(
    BuildContext context, {
    required String asset,
  }) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 2.5.sp, start: 24.sp, end: 5.sp),
      child: SvgPicture.asset(
        asset,
        width: 20.sp,
        height: 20.sp,
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.primary,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
