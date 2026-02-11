class LoginState {
  final String username;
  final String password;
  final bool isLoading;
  final bool isSuccess;
  final String errorMessage;

  LoginState({
    this.username = '',
    this.password = '',
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage = '',
  });

  LoginState copyWith({
    String? username,
    String? password,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return LoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
