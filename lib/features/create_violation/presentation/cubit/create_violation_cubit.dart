import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../shared/data/models/violation_types_enum.dart';
import '../../../../shared/presentation/widgets/error_dialog.dart';
import '../../data/repositories/create_violation_repository.dart';

part 'create_violation_state.dart';

class CreateViolationCubit extends Cubit<CreateViolationState> {
  CreateViolationCubit() : super(CreateViolationState());

  final formKey = GlobalKey<FormBuilderState>();

  final _localAuth = LocalAuthentication();
  final _imagePicker = ImagePicker();
  final _repository = CreateViolationRepository();

  void changeViolationType(ViolationTypes? type) {
    if (state.violationType == type) return;
    emit(
      state.copyWith(
        status: CreateViolationStatus.changeViolation,
        violationType: type,
      ),
    );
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
          status: CreateViolationStatus.updateCarousel,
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
        status: CreateViolationStatus.updateCarousel,
        images: imageList,
      ),
    );
    return true;
  }

  void addStudentId(String id, [int? index]) {
    final newStudents = List<String>.from(state.studentIds);
    if (index != null) {
      newStudents[index] = id;
    } else {
      newStudents.add(id);
    }
    emit(
      state.copyWith(
        studentIds: newStudents,
        status: CreateViolationStatus.updateCarousel,
      ),
    );
  }

  void deleteStudentId(int index) {
    final newStudents = List<String>.from(state.studentIds)..removeAt(index);
    emit(
      state.copyWith(
        studentIds: newStudents,
        status: CreateViolationStatus.updateCarousel,
      ),
    );
  }

  /// Returns empty string if form fields that are tied with [formKey] have issues.
  /// Returns null if there are not issues, and if any problem was found, an [errorMessage]
  /// is returned
  String? validateInput() {
    formKey.currentState?.save();
    if (state.violationType == null) {
      return AppStrings.errorSelectAType;
    } else if (state.images.isEmpty && state.studentIds.isEmpty) {
      return AppStrings.errorInputAnyInfo;
    } else {
      return null;
    }
  }

  Future<void> createViolationApi(BuildContext context) async {
    emit(state.copyWith(status: CreateViolationStatus.submitting));
    final result =
        await _repository
            .createViolation(
              violationTypeId: state.violationType!.id,
              notes: formKey.currentState?.value[AppStrings.notes],
              studentIds: state.studentIds,
              images: state.images,
            )
            .run();
    result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: CreateViolationStatus.error,
            errorMessage: failure.toString(),
          ),
        );
        await failure.resolveUnauthorizedFailure(context);
      },
      (_) {
        emit(state.copyWith(status: CreateViolationStatus.submitted));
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
