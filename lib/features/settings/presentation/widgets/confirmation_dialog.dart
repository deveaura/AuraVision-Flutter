import 'package:auravision/shared/presentation/widgets/custom_material_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../cubit/settings_cubit.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final VoidCallback onConfirmPressed, onDenyPressed;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.onConfirmPressed,
    required this.onDenyPressed,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required VoidCallback onConfirmPressed,
    required VoidCallback onDenyPressed,
  }) async {
    await showDialog(
      context: context,
      builder:
          (_) => BlocProvider.value(
            value: BlocProvider.of<SettingsCubit>(context),
            child: ConfirmationDialog(
              title: title,
              onConfirmPressed: onConfirmPressed,
              onDenyPressed: onDenyPressed,
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(60.sp),
          content: Text(
            title,
            textAlign: TextAlign.center,
            style: AppStyles.f18w400.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            CustomMaterialButton(
              onPressed: onConfirmPressed,
              label: AppStrings.yes,
              isLoading: state.status == SettingsStatus.loading,
              textColor: Theme.of(context).colorScheme.surface,
              fillColor: Theme.of(context).colorScheme.onSurface,
            ),
            CustomMaterialButton(
              onPressed: onConfirmPressed,
              label: AppStrings.no,
              textColor: Theme.of(context).colorScheme.surface,
              fillColor: Theme.of(context).colorScheme.onSurface,
            ),
          ],
        );
      },
    );
  }
}
