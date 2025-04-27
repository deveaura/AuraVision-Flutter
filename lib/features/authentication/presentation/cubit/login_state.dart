part of 'login_cubit.dart';

enum LoginStateType {
  initial,
  toggleRememberMe,
  sendingLoginRequest,
  loginSuccess,
  sendingFcmToken,
  fcmTokenSent,
  error,
}

final class LoginState extends BaseCubitState {
  final LoginStateType type;
  final bool rememberMe;
  final String? message;
  const LoginState(this.type, {this.rememberMe = false, this.message});

  LoginState copyWith({
    LoginStateType? type,
    bool? rememberMe,
    String? message,
  }) {
    return LoginState(
      type ?? this.type,
      rememberMe: rememberMe ?? this.rememberMe,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [type, rememberMe, message];
}
