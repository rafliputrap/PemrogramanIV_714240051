// DIGUNAKAN UNTUK FORM LOGIN
class LoginInput {
  final String username;
  final String password;

  LoginInput({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
      };
}

// DIGUNAKAN UNTUK RESPONSE LOGIN
class LoginResponse {
  final String? token;
  final String message;
  final int status;

  LoginResponse({this.token, required this.message, required this.status});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        token: json['token'] as String?,
        message: json['message']?.toString() ?? 'Terjadi kesalahan',
        status: (json['status'] as num?)?.toInt() ?? 0,
      );
}
