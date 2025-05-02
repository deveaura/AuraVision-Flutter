import 'package:camera/camera.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_styles.dart';
import '../../../../shared/presentation/widgets/loading_dialog.dart';
import '../cubit/barcode_scanner_cubit.dart';

class BarcodeScannerPage extends StatelessWidget {
  const BarcodeScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<BarcodeScannerCubit, BarcodeScannerState>(
      listener: (context, state) {
        if (state.status == BarcodeScannerStatus.found &&
            state.scannedValue != null) {
          context.pop(state.scannedValue!);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              BlocBuilder<BarcodeScannerCubit, BarcodeScannerState>(
                builder: (context, state) {
                  if (state.status == BarcodeScannerStatus.error) {
                    return Center(child: Text('Error: ${state.errorMessage}'));
                  }
                  if (state.status == BarcodeScannerStatus.initializing) {
                    return LoadingDialog();
                  }
                  return CameraPreview(
                    context.read<BarcodeScannerCubit>().controller,
                  );
                },
              ),
              Center(
                child: Container(
                  width: 250,
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: _buildBackButton(context),
              ),

              // Instructions at the bottom
              Positioned(bottom: 160.h, child: _buildInstructionsText()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(10.sp),
      child: IconButton(
        onPressed: () => context.pop(),
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(5.sp)),
          backgroundColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.surface,
          ),
        ),
        icon: Icon(
          Icons.arrow_back_ios_new,
          size: 35.sp,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildInstructionsText() {
    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child:
          Text(
            AppStrings.alignBarcodeInFrame,
            style: AppStyles.f16w400.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ).tr(),
    );
  }
}
