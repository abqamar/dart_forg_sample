import 'package:dart_frog/dart_frog.dart';
import '../../../../lib/repositories/user_repository.dart';
import '../../../../lib/utils/password_utils.dart';
import '../../../../lib/services/jwt_service.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  final userRepository = context.read<UserRepository>();
  final jwtService = JwtService();

  try {
    final json = await context.request.json() as Map<String, dynamic>;

    if (!json.containsKey('identifier') || !json.containsKey('password')) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing identifier or password'},
      );
    }

    final identifier = json['identifier'] as String;
    final password = json['password'] as String;

    final user = await userRepository.getUserByEmailOrUsername(identifier);

    if (user == null) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Invalid credentials'},
      );
    }

    final isValidPassword = PasswordUtils.verifyPassword(password, user.password);

    if (!isValidPassword) {
      return Response.json(
        statusCode: 401,
        body: {'error': 'Invalid credentials'},
      );
    }

    final token = jwtService.generateToken(user.id!, user.username);

    return Response.json(
      statusCode: 200,
      body: {
        'message': 'Login successful',
        'token': token,
        'user': {
          'id': user.id,
          'fullName': user.fullName,
          'email': user.email,
          'username': user.username,
          'phoneNumber': user.phoneNumber,
        },
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid request: $e'},
    );
  }
}