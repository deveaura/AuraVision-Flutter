import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/notifications_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/user_credentials_model.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/presentation/widgets/error_dialog.dart';
import '../../data/repositories/token_management_repository.dart';

part 'token_management_state.dart';

class TokenManagementCubit extends Cubit<TokenManagementState> {
  TokenManagementCubit() : super(InitialState());

  final _repository = TokenManagementRepository();
  final _localAuth = LocalAuthentication();
  final _storage = getIt.get<FlutterSecureStorage>();

  /// Start calling the first method required for setting up the app
  void initialize() => checkServerConnection();

  Future<void> checkServerConnection() async {
    // Check if device can connect with the backend server
    final result = await _repository.serverUp().run();

    result.fold(
      (failure) {
        emit(NoServerConnection());
      },
      (model) {
        emit(ServerConnected(timestamp: model.data.timestamp));
      },
    );
  }

  Future<void> checkAuthorizationStatus({
    required DateTime serverTimestamp,
  }) async {
    // Check if UserModel and TokensModel are saved
    final isTokensDataSaved = await _storage.containsKey(
      key: EncryptedPreferences.tokens,
    );
    final isCredentialsDataSaved = await _storage.containsKey(
      key: EncryptedPreferences.userCredentials,
    );
    if (!isTokensDataSaved || !isCredentialsDataSaved) {
      await destroySession();
      emit(LoginRequired());
      return;
    }

    final tokensModel = TokensModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.tokens))!,
    );

    // Check if access token didn't expire
    final isAccessExpired = _checkIsTokenExpired(
      tokensModel.accessTokenExpiresAt,
      serverTimestamp,
    );

    if (!isAccessExpired) {
      await _registerSingletons(tokensModel);
      emit(Authenticated());
      return;
    }

    if (!tokensModel.doesRefreshTokenExist()) {
      await destroySession();
      emit(TokenRefreshFailed(AppStrings.sessionExpired.tr()));
      return;
    }

    // Check if refresh token didn't expire
    final isRefreshExpired = _checkIsTokenExpired(
      tokensModel.refreshTokenExpiresAt!,
      serverTimestamp,
    );

    if (isRefreshExpired) {
      await destroySession();
      emit(TokenRefreshFailed(AppStrings.sessionExpired.tr()));
    } else {
      emit(
        TokenRefreshRequired(currentRefreshToken: tokensModel.refreshToken!),
      );
    }
  }

  bool _checkIsTokenExpired(DateTime expiryDate, DateTime serverTimestamp) {
    bool isExpired = true;
    try {
      isExpired = expiryDate.isBefore(serverTimestamp);
    } on FormatException catch (e) {
      debugPrint('checkAuthorizationStatus: $e');
      emit(FormatError(e.toString()));
    }
    return isExpired;
  }

  Future<void> refreshTokensApi({required String currentRefreshToken}) async {
    final result =
        await _repository
            .refreshTokens(currentRefreshToken: currentRefreshToken)
            .run();
    result.fold(
      (failure) async {
        await destroySession();
        emit(TokenRefreshFailed(failure.toString()));
      },
      (model) async {
        await _registerSingletons(model.data);
        emit(Authenticated());
      },
    );
  }

  /// Register TokensModel and ChannelsCredentialsModel singletons for quick access to its data
  /// and store values on `flutter_secure_storage`.
  Future<void> _registerSingletons(TokensModel tokensModel) async {
    // Store newly fetch tokens data and register a singleton from them
    await _storage.write(
      key: EncryptedPreferences.tokens,
      value: tokensModel.toJson(),
    );

    if (getIt.isRegistered<TokensModel>()) {
      getIt.unregister<TokensModel>();
    }
    getIt.registerSingleton(tokensModel);

    // Fetch stored channels info and register a singleton from them
    final credentialsModel = UserCredentialsModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.userCredentials))!,
    );

    if (!getIt.isRegistered<UserCredentialsModel>()) {
      getIt.registerSingleton(credentialsModel);
    }
  }

  Future<void> destroySession() async {
    final notifications = await getIt.getAsync<NotificationsService>();

    if (getIt.isRegistered<TokensModel>()) {
      await getIt.unregister<TokensModel>();
    }
    if (getIt.isRegistered<UserCredentialsModel>()) {
      final campusAreaId = getIt.get<UserCredentialsModel>().campusAreaId;
      await notifications.messaging.unsubscribeFromTopic(
        "campusArea$campusAreaId",
      );
      await getIt.unregister<UserCredentialsModel>();
    }
    await _storage.deleteAll();
    await notifications.messaging.deleteToken();
  }

  Future<void> checkIfDeviceLockIsConfigured() async {
    final localAuth = LocalAuthentication();
    // Check if device has any security (biometrics or device credentials)
    final bool canAuthenticate = await localAuth.isDeviceSupported();
    if (!canAuthenticate) {
      // No security set up on device
      emit(DeviceLockNeeded());
    } else {
      emit(DeviceLockFound());
    }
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
          localizedReason: localizedReason,
          options: const AuthenticationOptions(biometricOnly: true),
        );
      } else {
        // Fallback to device credentials (PIN, pattern, password)
        authenticated = await _localAuth.authenticate(
          localizedReason: localizedReason,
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
