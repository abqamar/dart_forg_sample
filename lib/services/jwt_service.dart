import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import '../config/env_config.dart';

class JwtService {
  final String _secret;
  final String _issuer;

  JwtService()
      : _secret = EnvConfig().jwtSecret,
        _issuer = EnvConfig().jwtIssuer;

  String generateToken(String userId, String username) {
    final jwt = JWT(
      {
        'sub': userId,
        'username': username,
        'iat': DateTime.now().millisecondsSinceEpoch,
      },
      issuer: _issuer,
    );

    return jwt.sign(SecretKey(_secret));
  }

  Map<String, dynamic>? verifyToken(String token) {
    try {
      final jwt = JWT.verify(token, SecretKey(_secret));
      var payload = jwt.payload as Map<String, dynamic>;
      return payload;
    } catch (e) {
      return null;
    }
  }
}