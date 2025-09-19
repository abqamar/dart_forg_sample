import 'package:dart_frog/dart_frog.dart';
import '../../../../lib/models/user_model.dart';
import '../../../../lib/repositories/user_repository.dart';
import '../../../../lib/utils/password_utils.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  final userRepository = context.read<UserRepository>();

  try {
    final json = await context.request.json() as Map<String, dynamic>;

    final requiredFields = ['fullName', 'email', 'username', 'password', 'phoneNumber'];
    for (final field in requiredFields) {
      if (!json.containsKey(field) || json[field]?.toString().isEmpty == true) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Missing required field: $field'},
        );
      }
    }

    final existingUser = await userRepository.userExists(
      json['email'] as String,
      json['username'] as String,
    );

    if (existingUser) {
      return Response.json(
        statusCode: 409,
        body: {'error': 'User with this email or username already exists'},
      );
    }

    final hashedPassword = PasswordUtils.hashPassword(json['password'] as String);

    final user = User(
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      password: hashedPassword,
      phoneNumber: json['phoneNumber'] as String,
    );

    final createdUser = await userRepository.createUser(user);

    if (createdUser == null) {
      return Response.json(
        statusCode: 500,
        body: {'error': 'Failed to create user'},
      );
    }

    return Response.json(
      statusCode: 201,
      body: {
        'message': 'User created successfully',
        'user': {
          'id': createdUser.id,
          'fullName': createdUser.fullName,
          'email': createdUser.email,
          'username': createdUser.username,
          'phoneNumber': createdUser.phoneNumber,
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