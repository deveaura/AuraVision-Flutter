import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../../../../core/constants/app_preferences.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/models/tokens_model.dart';
import '../../../../shared/models/user_model.dart';
import '../../data/repositories/splash_repository.dart';

part 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial());

  final _repository = SplashRepository();
  final _storage = getIt.get<FlutterSecureStorage>();

  Future<void> checkConnectivity() async {
    final connection = InternetConnection();

    // Check if device has internes access
    final hasAccess = await connection.hasInternetAccess;
    if (!hasAccess) {
      emit(NoInternetAccess());
    } else {
      emit(InternetConnected());
    }
  }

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
    final isUserDataSaved = await _storage.containsKey(
      key: EncryptedPreferences.user,
    );
    if (!isTokensDataSaved || !isUserDataSaved) {
      emit(LoginRequired());
      return;
    }

    final tokensModel = TokensModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.tokens))!,
    );

    // Check if access token didn't expire
    try {
      final expiryDate = tokensModel.accessTokenExpiresAt;
      final isExpired = expiryDate.isBefore(serverTimestamp);
      if (isExpired) throw Exception("Access Token Expired");
    } on FormatException catch (e) {
      debugPrint('checkAuthorizationStatus: $e');
      emit(FormatError(e.toString()));
      return;
    } catch (_) {
      emit(RefreshToken());
      return;
    }

    // Check if refresh token didn't expire
    try {
      final expiryDate = tokensModel.refreshTokenExpiresAt;
      final isExpired = expiryDate?.isBefore(serverTimestamp) ?? true;
      if (isExpired) throw Exception("Refresh Token Expired");
    } on FormatException catch (e) {
      emit(FormatError(e.toString()));
      return;
    } catch (_) {
      emit(LoginRequired());
      return;
    }

    // Register TokensModel and UserModel singletons for quick access to its data
    final userModel = UserModel.fromJson(
      (await _storage.read(key: EncryptedPreferences.user))!,
    );
    await _registerSingletons(tokensModel, userModel);

    emit(TokensValid());
  }

  Future<void> _registerSingletons(
    TokensModel tokensModel,
    UserModel userModel,
  ) async {
    if (!getIt.isRegistered<UserModel>()) {
      getIt.registerSingleton(userModel);
    }
    if (!getIt.isRegistered<TokensModel>()) {
      getIt.registerSingleton(tokensModel);
    }
  }

  Future<void> refreshTokensApi() async {
    final result = await _repository.refreshTokens().run();
    result.fold(
      (failure) {
        emit(RefreshTokenFailed(failure.toString()));
      },
      (model) async {
        await _storage.write(
          key: EncryptedPreferences.tokens,
          value: model.data.toJson(),
        );
        emit(state);
      },
    );
  }
}
