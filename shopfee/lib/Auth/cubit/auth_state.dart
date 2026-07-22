part of 'auth_cubit.dart';

@immutable
sealed class AuthState {
  const AuthState();
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

// 🔹 Register
final class RegisterLoading extends AuthState {
  const RegisterLoading();
}

final class RegisterOtpSent extends AuthState {
  const RegisterOtpSent();
}

final class RegisterError extends AuthState {
  final String message;
  const RegisterError(this.message);
}

// 🔹 OTP
final class OtpLoading extends AuthState {
  const OtpLoading();
}

final class OtpSuccess extends AuthState {
  const OtpSuccess();
}

final class OtpError extends AuthState {
  final String message;
  const OtpError(this.message);
}

// 🔹 Login
final class LoginLoading extends AuthState {
  const LoginLoading();
}

final class LoginOtpSent extends AuthState {
  const LoginOtpSent();
}

final class LoginSuccess extends AuthState {
  const LoginSuccess();
}

final class LoginError extends AuthState {
  final String message;
  const LoginError(this.message);
}

// 🔹 PIN
final class PinLoading extends AuthState {
  const PinLoading();
}

final class PinCreated extends AuthState {
  const PinCreated();
}

final class PinError extends AuthState {
  final String message;
  const PinError(this.message);
}