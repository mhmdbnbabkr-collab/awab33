class UserSummary {
  const UserSummary({
    required this.id,
    required this.username,
    required this.displayName,
    this.email,
    this.phone,
  });

  final String id;
  final String username;
  final String displayName;
  final String? email;
  final String? phone;

  factory UserSummary.fromJson(Map<String, dynamic> json) => UserSummary(
        id: json['id'] as String,
        username: json['username'] as String,
        displayName: json['displayName'] as String,
        email: json['email'] as String?,
        phone: json['phone'] as String?,
      );
}

class DeviceSummary {
  const DeviceSummary({
    required this.id,
    required this.deviceName,
    required this.platform,
    required this.hasIdentityKey,
  });

  final String id;
  final String deviceName;
  final String platform;
  final bool hasIdentityKey;

  factory DeviceSummary.fromJson(Map<String, dynamic> json) => DeviceSummary(
        id: json['id'] as String,
        deviceName: json['deviceName'] as String,
        platform: json['platform'] as String,
        hasIdentityKey: json['hasIdentityKey'] as bool? ?? false,
      );
}

class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.refreshExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final DateTime refreshExpiresAt;

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
        expiresIn: json['expiresIn'] as int,
        refreshExpiresAt: DateTime.parse(json['refreshExpiresAt'] as String),
      );
}

class AuthSession {
  const AuthSession({
    required this.user,
    required this.device,
    required this.tokens,
  });

  final UserSummary user;
  final DeviceSummary device;
  final AuthTokens tokens;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        user: UserSummary.fromJson(json['user'] as Map<String, dynamic>),
        device: DeviceSummary.fromJson(json['device'] as Map<String, dynamic>),
        tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
      );
}
