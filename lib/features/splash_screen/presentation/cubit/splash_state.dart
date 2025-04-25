part of 'splash_cubit.dart';

@immutable
sealed class SplashState extends Equatable {
  @override
  List<Object> get props => [];
}

final class SplashInitial extends SplashState {}

final class NoInternetAccess extends SplashState {}

final class InternetConnected extends SplashState {}

final class NoServerConnection extends SplashState {}

final class ServerConnected extends SplashState {
  final DateTime timestamp;

  ServerConnected({required this.timestamp});

  @override
  List<Object> get props => [timestamp, ...super.props];
}

final class TokensValid extends SplashState {}

/// Token is expired or non-existent
final class TokensExpired extends SplashState {}

final class RefreshToken extends SplashState {}

final class RefreshTokenFailed extends SplashState {
  final String message;

  RefreshTokenFailed(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}

final class LoginRequired extends SplashState {}

final class FormatError extends SplashState {
  final String message;

  FormatError(this.message);

  @override
  List<Object> get props => [message, ...super.props];
}
