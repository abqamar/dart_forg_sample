import 'package:dart_frog/dart_frog.dart';
import '../../../../../lib/repositories/user_repository.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final userRepository = context.read<UserRepository>();
  final authData = context.read<Map<String, dynamic>>();

  final requestingUserId = authData['sub'];
  if (requestingUserId != id) {
    return Response.json(
      statusCode: 403,
      body: {'error': 'Forbidden - You can only access your own data'},
    );
  }

  switch (context.request.method) {
    case HttpMethod.get:
      return _getUser(userRepository, id);
    case HttpMethod.put:
    case HttpMethod.patch:
      return _updateUser(context, userRepository, id);
    case HttpMethod.delete:
      return _deleteUser(userRepository, id);
    default:
      return Response.json(
        statusCode: 405,
        body: {'error': 'Method not allowed'},
      );
  }
}

Future<Response> _getUser(UserRepository userRepository, String id) async {
  try {
    final user = await userRepository.getUserById(id);
    if (user == null) {
      return Response.json(
        statusCode: 404,
        body: {'error': 'User not found'},
      );
    }

    return Response.json(body: {
      'user': {
        'id': user.id,
        'fullName': user.fullName,
        'email': user.email,
        'username': user.username,
        'phoneNumber': user.phoneNumber,
        'createdAt': user.createdAt.toIso8601String(),
        'updatedAt': user.updatedAt.toIso8601String(),
      },
    });
  } catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid user ID: $e'},
    );
  }
}

Future<Response> _updateUser(
    RequestContext context,
    UserRepository userRepository,
    String id,
    ) async {
  try {
    final json = await context.request.json() as Map<String, dynamic>;

    json.remove('password');
    json.remove('id');
    json.remove('createdAt');

    final updatedUser = await userRepository.updateUser(id, json);
    if (updatedUser == null) {
      return Response.json(
        statusCode: 404,
        body: {'error': 'User not found'},
      );
    }

    return Response.json(body: {
      'message': 'User updated successfully',
      'user': {
        'id': updatedUser.id,
        'fullName': updatedUser.fullName,
        'email': updatedUser.email,
        'username': updatedUser.username,
        'phoneNumber': updatedUser.phoneNumber,
        'updatedAt': updatedUser.updatedAt.toIso8601String(),
      },
    });
  } catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid request: $e'},
    );
  }
}

Future<Response> _deleteUser(UserRepository userRepository, String id) async {
  try {
    final success = await userRepository.deleteUser(id);
    if (!success) {
      return Response.json(
        statusCode: 404,
        body: {'error': 'User not found'},
      );
    }

    return Response.json(
      statusCode: 200,
      body: {'message': 'User deleted successfully'},
    );
  } catch (e) {
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid user ID: $e'},
    );
  }
}