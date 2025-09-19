import 'package:dart_frog/dart_frog.dart';
import '../services/jwt_service.dart';

Middleware authMiddleware() {
  return (handler) {
    return (context) {
      final authHeader = context.request.headers['authorization'];
      String? token;

      if (authHeader != null && authHeader.startsWith('Bearer ')) {
        token = authHeader.substring(7);
      }

      if (token == null) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Authorization token required'},
        );
      }

      final jwtService = JwtService();
      final payload = jwtService.verifyToken(token);

      if (payload == null) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Invalid or expired token'},
        );
      }

      context = context.provide<Map<String, dynamic>>(() => payload);
      return handler(context);
    };
  };
}