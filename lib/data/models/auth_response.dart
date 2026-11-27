import 'user.dart';

/// Response of `POST /api/v1/auth/login`.
class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.tokenType,
    required this.expiresIn,
    required this.user,
  });

  final String token;
  final String tokenType;
  final int expiresIn;
  final User user;

  bool get isBearer => tokenType.toLowerCase() == 'bearer';

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: '${json['token'] ?? ''}',
      tokenType: '${json['tokenType'] ?? 'Bearer'}',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 0,
      user: User.fromJson(
        Map<String, dynamic>.from(
          (json['user'] as Map?) ?? const <String, dynamic>{},
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'tokenType': tokenType,
        'expiresIn': expiresIn,
        'user': user.toJson(),
      };
}
