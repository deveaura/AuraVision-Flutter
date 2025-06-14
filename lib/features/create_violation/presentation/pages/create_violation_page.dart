import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_input_decoration.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/image_viewer.dart';
import '../../../token_management/token_management.dart';
import '../cubit/create_violation_cubit.dart';

part '../widgets/carousel_item.dart';
part '../widgets/student_input_options.dart';
part '../widgets/students_ids_carousel.dart';
part '../widgets/violation_type_menu.dart';

class CreateViolationPage extends StatefulWidget {
  const CreateViolationPage({super.key});

  @override
  State<CreateViolationPage> createState() => _CreateViolationPageState();
}

class _CreateViolationPageState extends State<CreateViolationPage> {
  late final CreateViolationCubit cubit;

  @override
  void initState() {
    super.initState();
    cubit = BlocProvider.of<CreateViolationCubit>(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(title: AppStrings.addViolation),
            Expanded(
              child: FadeShaderMask(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      20.verticalSpace,
                      _ViolationTypeMenu(),
                      10.verticalSpace,
                      _buildNotesField(context),
                      40.verticalSpace,
                      _StudentInputOptions(),
                      20.verticalSpace,
                      _StudentsIdsCarousel(),
                    ],
                  ),
                ),
              ),
            ),
            _buildConfirmButton(context),
            40.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField(BuildContext context) {
    return FormBuilder(
      key: cubit.formKey,
      child: CustomTextFormField(
        label: AppStrings.notes,
        prefixIcon: ScalableAsset.description,
        prefixIconColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, tokenState) {
        if (tokenState is Authenticated &&
            cubit.state.status == CreateViolationStatus.error) {
          cubit.createViolationApi(context);
        }
      },
      child: BlocConsumer<CreateViolationCubit, CreateViolationState>(
        builder: (context, state) {
          return CustomMaterialButton(
            onPressed: () async {
              final result = cubit.validateInput();
              if (result == null) {
                final authenticated = await context
                    .read<TokenManagementCubit>()
                    .checkLocalAuthentication(
                      context,
                      localizedReason: AppStrings.confirmationLocalAuth.tr(),
                    );
                if (!authenticated || !context.mounted) return;
                cubit.createViolationApi(context);
              } else if (result.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: result.tr(),
                );
                return;
              }
            },
            height: 70.sp,
            minWidth: 250.sp,
            fillColor: Theme.of(context).colorScheme.onSurface,
            label: AppStrings.confirm,
            labelStyle: AppStyles.f23w700.copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            isLoading: state.status == CreateViolationStatus.submitting,
          );
        },
        listenWhen:
            (_, current) => current.status == CreateViolationStatus.submitted,
        listener: (context, state) {
          if (state.status == CreateViolationStatus.submitted) context.pop();
        },
      ),
    );
  }
}
