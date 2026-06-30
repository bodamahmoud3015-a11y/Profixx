class LoginRequestTechincal {
  final String userName;
  final String password;

  LoginRequestTechincal({required this.userName, required this.password});

  Map<String, dynamic> toJson() => {'userName': userName, 'password': password};
}

class LoginResponse {
  final int status;
  final String message;
  final AuthData data;

  LoginResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    status: json['status'],
    message: json['message'],
    data: AuthData.fromJson(json['data']),
  );
}

class AuthData {
  final String token;
  final String refreshToken;

  AuthData({required this.token, required this.refreshToken});

  factory AuthData.fromJson(Map<String, dynamic> json) =>
      AuthData(token: json['token'], refreshToken: json['refreshToken']);
}

class RefreshTokenRequest {
  final String token;
  final String refreshToken;

  RefreshTokenRequest({required this.token, required this.refreshToken});

  Map<String, dynamic> toJson() => {
    'token': token,
    'refreshToken': refreshToken,
  };
}

class RefreshTokenResponse {
  final int status;
  final String message;
  final AuthData data;

  RefreshTokenResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory RefreshTokenResponse.fromJson(Map<String, dynamic> json) =>
      RefreshTokenResponse(
        status: json['status'],
        message: json['message'],
        data: AuthData.fromJson(json['data']),
      );
}
