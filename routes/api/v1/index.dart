import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(body: {
    'message': 'User API v1',
    'endpoints': {
      'POST /api/v1/users': 'Register new user',
      'POST /api/v1/users/login': 'User login',
      'GET /api/v1/users/{id}': 'Get user by ID',
      'PUT /api/v1/users/{id}': 'Update user',
      'DELETE /api/v1/users/{id}': 'Delete user',
    },
  });
}