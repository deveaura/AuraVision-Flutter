import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/violations_cubit.dart';
import '../widgets/violation_list_item.dart';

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
    _cubit.getDetectedViolationsApi(context);
  }

  @override
  void dispose() {
    _cubit.unsubscribeFromViolationsChannel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ViolationsCubit, ViolationsState>(
      builder: (context, state) {
        if (state.status == ViolationsStatus.loading) {
          return LoadingDialog();
        } else if (state.status == ViolationsStatus.loaded &&
            state.violations.isNotEmpty) {
          return ListView.builder(
            itemCount: state.violations.length,
            itemBuilder: (context, index) {
              return ViolationListItem(violation: state.violations[index]);
            },
          );
        } else if (state.status == ViolationsStatus.loaded &&
            state.violations.isEmpty) {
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
}
