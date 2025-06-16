import 'package:auravision/shared/presentation/widgets/image_viewer.dart';
import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:text_scroll/text_scroll.dart';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_locals.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../shared/presentation/widgets/custom_material_button.dart';
import '../../../../shared/presentation/widgets/custom_text_form_field.dart';
import '../../../../shared/presentation/widgets/fade_shader_mask.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../../shared/presentation/widgets/network_image_preview.dart';
import '../../../token_management/token_management.dart';
import '../../../violations/presentation/cubit/violations_cubit.dart';
import '../cubit/violation_details_cubit.dart';
import '../../../../shared/presentation/widgets/custom_app_bar.dart';

part '../widgets/carousel_item.dart';
part '../widgets/students_ids_carousel.dart';
part '../widgets/video_player.dart';
part '../widgets/violation_info_row.dart';

class ViolationDetailsPage extends StatefulWidget {
  const ViolationDetailsPage({super.key});

  @override
  State<ViolationDetailsPage> createState() => _ViolationDetailsPageState();
}

class _ViolationDetailsPageState extends State<ViolationDetailsPage> {
  late final ViolationDetailsCubit cubit;
  late final ViolationsCubit violationsCubit;
  @override
  void initState() {
    super.initState();
    violationsCubit = BlocProvider.of<ViolationsCubit>(context);
    cubit = BlocProvider.of<ViolationDetailsCubit>(context);
  }

  @override
  void dispose() {
    violationsCubit.init(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoUrl = cubit.state.violation.videoUrl;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            BlocListener<ViolationDetailsCubit, ViolationDetailsState>(
              listener: (context, state) {
                if (state.status == ViolationDetailsStatus.submitting) {
                  LoadingDialog.show(context);
                } else if (state.status == ViolationDetailsStatus.submitted) {
                  context.read<ViolationsCubit>().getDetectedViolationsApi(
                    context,
                  );
                  context.pop(); // Dismiss LoadingDialog
                  context.pop(); // Close this page
                } else if (state.status == ViolationDetailsStatus.error) {
                  if (state.errorMessage!.isEmpty) return;
                  AppToast.show(
                    context: context,
                    type: AppToastType.error,
                    description: state.errorMessage!,
                  );
                }
              },
            ),
            BlocListener<TokenManagementCubit, TokenManagementState>(
              listener: (context, tokenState) {
                if (tokenState is Authenticated &&
                    cubit.state.status == ViolationDetailsStatus.error) {
                  context.pop();
                  AppToast.show(
                    context: context,
                    type: AppToastType.error,
                    description: AppStrings.tryAgain.tr(),
                  );
                }
              },
            ),
          ],
          child: Column(
            children: [
              CustomAppBar(title: AppStrings.violationDetails),
              5.verticalSpace,
              if (videoUrl != null)
                _VideoPlayer(url: "${ApiUrls.baseApiUrl}$videoUrl"),
              10.verticalSpace,
              Expanded(child: _buildDetailsScrollView()),
              if (cubit.isViolationPending())
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 50.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildConfirmButton(context),
                      20.horizontalSpace,
                      _buildDenyButton(context),
                    ],
                  ),
                ),
              20.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context) {
    final cubit = BlocProvider.of<ViolationDetailsCubit>(context);
    return BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
      builder: (context, state) {
        final isLoading = state.status == ViolationDetailsStatus.submitting;
        return CustomMaterialButton(
          onPressed:
              (isLoading)
                  ? null
                  : () async {
                    bool authenticated = await context
                        .read<TokenManagementCubit>()
                        .checkLocalAuthentication(
                          context,
                          localizedReason:
                              AppStrings.confirmationLocalAuth.tr(),
                        );

                    if (!authenticated) return;

                    final success = cubit.validateNotesField();
                    if (!success || !context.mounted) return;

                    cubit.updateViolationStatusApi(context, isConfirmed: true);
                  },
          height: 50.sp,
          label: AppStrings.confirm,
          labelStyle: AppStyles.f18w800.copyWith(
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        );
      },
    );
  }

  Widget _buildDenyButton(BuildContext context) {
    final cubit = BlocProvider.of<ViolationDetailsCubit>(context);
    return BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
      builder: (context, state) {
        final isLoading = state.status == ViolationDetailsStatus.submitting;
        return CustomMaterialButton(
          onPressed:
              (isLoading)
                  ? null
                  : () async {
                    bool authenticated = await context
                        .read<TokenManagementCubit>()
                        .checkLocalAuthentication(
                          context,
                          localizedReason: AppStrings.denyingLocalAuth.tr(),
                        );

                    if (!authenticated) return;

                    final success = cubit.validateNotesField();
                    if (!success || !context.mounted) return;

                    cubit.updateViolationStatusApi(context, isConfirmed: false);
                  },
          height: 50.sp,
          label: AppStrings.deny,
          labelStyle: AppStyles.f18w800.copyWith(
            color: Theme.of(context).colorScheme.surface,
          ),
          fillColor: Theme.of(context).colorScheme.onSurface,
        );
      },
    );
  }

  Widget _buildDetailsScrollView() {
    return FadeShaderMask(
      child: BlocBuilder<ViolationDetailsCubit, ViolationDetailsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 38.w, end: 5.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ViolationInfoRow(
                        title: "${AppStrings.violation.tr()}:",
                        value:
                            ViolationTypes.values
                                .firstWhere(
                                  (element) =>
                                      element.id ==
                                      state.violation.violationTypeId,
                                )
                                .name
                                .tr(),
                        asset: ScalableAsset.banned,
                      ),
                      _ViolationInfoRow(
                        title: "${AppStrings.priority.tr()}:",
                        value:
                            ViolationTypes.values
                                .firstWhere(
                                  (element) =>
                                      element.id ==
                                      state.violation.violationTypeId,
                                )
                                .priority
                                .name
                                .tr(),
                        asset: ScalableAsset.priority,
                      ),
                      _ViolationInfoRow(
                        title: "${AppStrings.date.tr()}:",
                        value: formatDate(state.violation.createdAt),
                        asset: ScalableAsset.calender,
                      ),
                      if (state.violation.camera != null) ...[
                        _ViolationInfoRow(
                          title: "${AppStrings.location.tr()}:",
                          value: state.violation.camera!.description,
                          asset: ScalableAsset.location,
                        ),
                        _ViolationInfoRow(
                          title: "${AppStrings.camera.tr()}:",
                          value: state.violation.camera!.name,
                          asset: ScalableAsset.surveillanceCamera,
                          onValuePressed: () {
                            final cameraUrl =
                                'rtsp://${state.violation.camera!.ip}:${state.violation.camera!.port}/h264_ulaw.sdp';
                            context.pushNamed(
                              AppRoutes.cameraFeed,
                              queryParameters: {'camera_url': cameraUrl},
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                _buildNotesField(context, state),
                15.verticalSpace,

                if (cubit.isViolationPending())
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 38.w),
                    child: _buildStudentInfoInputOptions(context, state),
                  ),
                _StudentsIdsCarousel(),
                40.verticalSpace,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotesField(BuildContext context, ViolationDetailsState state) {
    if (cubit.isViolationPending()) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 38.w),
        child: FormBuilder(
          key: cubit.formKey,
          child: CustomTextFormField(label: AppStrings.notes),
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 38.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "${AppStrings.notes.tr()}:",
              style: AppStyles.f20w400.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: Theme.of(context).colorScheme.primary,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Text(
              state.violation.notes ?? AppStrings.noNotes.tr(),
              style: AppStyles.f16w400.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildStudentInfoInputOptions(
    BuildContext context,
    ViolationDetailsState state,
  ) {
    return Container(
      height: 47.h,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          width: 0.5.sp,
          color: Theme.of(context).colorScheme.outline,
        ),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4.sp),
            blurRadius: 4.r,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildInputButton(
              context,
              title: AppStrings.scanUniversityId,
              asset: ScalableAsset.scanner,
              onPressed: () async {
                // Get available cameras
                final cameras = await availableCameras();
                if (cameras.isEmpty) {
                  if (context.mounted) {
                    AppToast.show(
                      context: context,
                      type: AppToastType.error,
                      description: AppStrings.noCamerasToUser,
                    );
                  }
                  return;
                }
                if (!context.mounted) return;

                final code = await context.pushNamed<String>(
                  AppRoutes.barcodeScanner,
                  extra: {
                    'cameras': cameras,
                    'students_info': state.violation.studentsInfo,
                  },
                );
                if (code != null && context.mounted) {
                  cubit.addStudentInfo(code);
                }
              },
            ),
          ),
          VerticalDivider(
            width: 2.sp,
            color: Theme.of(context).colorScheme.outline,
          ),
          Expanded(
            child: _buildInputButton(
              context,
              title: AppStrings.captureIdCard,
              asset: ScalableAsset.camera,
              onPressed: () async {
                await context
                    .read<ViolationDetailsCubit>()
                    .getImageFromCamera();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputButton(
    BuildContext context, {
    required String title,
    required String asset,
    required VoidCallback onPressed,
  }) {
    return MaterialButton(
      onPressed: onPressed,
      height: 47.h,
      padding: EdgeInsets.symmetric(horizontal: 5.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child:
                  Text(
                    title,
                    style: AppStyles.f14w600.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).tr(),
            ),
          ),
          SizedBox(width: 5.sp),
          Container(
            padding: EdgeInsets.all(2.5.sp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.3),
            ),
            child: SvgPicture.asset(
              asset,
              height: 35.sp,
              width: 35.sp,
              colorFilter: ColorFilter.mode(
                Theme.of(context).colorScheme.onSurface,
                BlendMode.srcIn,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
