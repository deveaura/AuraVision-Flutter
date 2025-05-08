import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../../../../shared/presentation/widgets/error_dialog.dart';
import '../../data/repositories/violation_details_repository.dart';

part 'violation_details_state.dart';

class ViolationDetailsCubit extends Cubit<ViolationDetailsState> {
  final int originalStudentInfoLength;

  ViolationDetailsCubit({required ViolationModel violation})
    : originalStudentInfoLength = violation.studentsInfo.length,
      super(ViolationDetailsState(violation: violation));

  final formKey = GlobalKey<FormBuilderState>();

  final _localAuth = LocalAuthentication();
  final _imagePicker = ImagePicker();
  final _repository = ViolationDetailsRepository();

  bool isViolationPending() {
    return state.violation.status == "pending";
  }

  /// Image Picker function to get image from camera, if [index] isn't null, image there will
  /// be replaced instead of adding a new one
  Future<bool> getImageFromCamera([int? index]) async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      final image = await pickedFile.readAsBytes();
      final imageList = List<Uint8List>.from(state.images);
      if (index != null) {
        imageList[index] = image;
      } else {
        imageList.add(image);
      }
      emit(
        state.copyWith(
          status: ViolationDetailsStatus.updateCarousel,
          images: imageList,
        ),
      );
      return true;
    }
    return false;
  }

  /// Delete an image at specific index
  Future<bool> deleteImage(int index) async {
    final imageList = List<Uint8List>.from(state.images);
    imageList.removeAt(index);
    emit(
      state.copyWith(
        status: ViolationDetailsStatus.updateCarousel,
        images: imageList,
      ),
    );
    return true;
  }

  void addStudentInfo(String id, [int? index]) {
    final newStudents = List<String>.from(state.violation.studentsInfo);
    if (index != null) {
      newStudents[index] = id;
    } else {
      newStudents.add(id);
    }
    final updatedViolation = state.violation.copyWith(
      studentsInfo: newStudents,
    );
    emit(
      state.copyWith(
        violation: updatedViolation,
        status: ViolationDetailsStatus.updateCarousel,
      ),
    );
  }

  void deleteStudentId(int index) {
    final newStudents = List<String>.from(state.violation.studentsInfo)
      ..removeAt(index);

    final updatedViolation = state.violation.copyWith(
      studentsInfo: newStudents,
    );
    emit(
      state.copyWith(
        violation: updatedViolation,
        status: ViolationDetailsStatus.updateCarousel,
      ),
    );
  }

  bool validateNotesField() {
    return formKey.currentState?.saveAndValidate() ?? false;
  }

  Future<void> updateViolationStatusApi(
    BuildContext context, {
    required bool isConfirmed,
  }) async {
    emit(state.copyWith(status: ViolationDetailsStatus.submitting));
    final result =
        await _repository
            .updateViolationStatus(
              isConfirmed: isConfirmed,
              notes: formKey.currentState?.value[AppStrings.notes],
              violation: state.violation,
              images: state.images,
            )
            .run();
    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: ViolationDetailsStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (_) {
        emit(state.copyWith(status: ViolationDetailsStatus.submitted));
      },
    );
  }

  Future<bool> checkLocalAuthentication(
    BuildContext context, {
    required String localizedReason,
  }) async {
    final bool canAuthenticate = await _localAuth.isDeviceSupported();
    if (!canAuthenticate && context.mounted) {
      // No security set up on device
      ErrorDialog.show(
        context,
        title: AppStrings.securityRequired,
        description: AppStrings.deviceLockRequired,
        actionButtonText: AppStrings.retry,
        onActionButtonPressed: () {
          checkLocalAuthentication(context, localizedReason: localizedReason);
        },
      );
      return false;
    }

    bool authenticated = false;
    try {
      // Determine available biometrics
      final available = await _localAuth.getAvailableBiometrics();
      if (available.isNotEmpty) {
        // Authenticate with biometrics
        authenticated = await _localAuth.authenticate(
          localizedReason: 'Please authenticate to deny the violation',
          options: const AuthenticationOptions(biometricOnly: true),
        );
      } else {
        // Fallback to device credentials (PIN, pattern, password)
        authenticated = await _localAuth.authenticate(
          localizedReason: 'Please authenticate to deny the violation',
          options: const AuthenticationOptions(biometricOnly: false),
        );
      }
    } catch (e) {
      // Log auth errors to console
      debugPrint('Authentication error: $e');
    }
    return authenticated;
  }
}
