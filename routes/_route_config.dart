import 'package:dart_frog/dart_frog.dart';

class RouteConfig {
  const RouteConfig();

  Future<Response> handleRequest(RequestContext context) async {
    final request = context.request;
    final path = request.url.path;

    try {
      // Route to appropriate handlers
      if (path.isEmpty) {
        return Response.json(body: {
          'message': 'User API',
          'version': '1.0.0',
          'endpoints': {
            '/api/v1': 'API version 1',
          },
        });
      } else if (path == 'api' || path == 'api/') {
        return Response.json(body: {
          'message': 'API Root',
          'endpoints': {
            '/api/v1': 'API version 1',
          },
        });
      } else if (path == 'api/v1' || path == 'api/v1/') {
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

      // Handle specific routes
      if (path.startsWith('api/v1/users')) {
        return await _handleUserRoutes(context, path);
      }

      return Response.json(
        statusCode: 404,
        body: {'error': 'Endpoint not found'},
      );
    } catch (e) {
      return Response.json(
        statusCode: 500,
        body: {'error': 'Internal server error: $e'},
      );
    }
  }

  Future<Response> _handleUserRoutes(RequestContext context, String path) async {
    final segments = path.split('/').where((segment) => segment.isNotEmpty).toList();

    if (segments.length == 3 && segments[2] == 'login') {
      return await _handleLogin(context);
    } else if (segments.length == 3) {
      final userId = segments[2];
      return await _handleUserById(context, userId);
    } else if (segments.length == 2) {
      return await _handleUsers(context);
    }

    return Response.json(
      statusCode: 404,
      body: {'error': 'User endpoint not found'},
    );
  }

  Future<Response> _handleUsers(RequestContext context) async {
    if (context.request.method == HttpMethod.post) {
      return await _handleUserRegistration(context);
    }

    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  Future<Response> _handleUserRegistration(RequestContext context) async {
    // Implementation from previous users/index.dart
    final json = await context.request.json() as Map<String, dynamic>;

    // Validate required fields
    final requiredFields = ['fullName', 'email', 'username', 'password', 'phoneNumber'];
    for (final field in requiredFields) {
      if (!json.containsKey(field) || json[field]?.toString().isEmpty == true) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Missing required field: $field'},
        );
      }
    }

    // Add your user registration logic here
    return Response.json(
      statusCode: 201,
      body: {'message': 'User registration endpoint'},
    );
  }

  Future<Response> _handleLogin(RequestContext context) async {
    if (context.request.method == HttpMethod.post) {
      final json = await context.request.json() as Map<String, dynamic>;

      if (!json.containsKey('identifier') || !json.containsKey('password')) {
        return Response.json(
          statusCode: 400,
          body: {'error': 'Missing identifier or password'},
        );
      }

      // Add your login logic here
      return Response.json(
        statusCode: 200,
        body: {'message': 'Login endpoint'},
      );
    }

    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  Future<Response> _handleUserById(RequestContext context, String userId) async {
    switch (context.request.method) {
      case HttpMethod.get:
        return Response.json(body: {'message': 'Get user $userId'});
      case HttpMethod.put:
      case HttpMethod.patch:
        return Response.json(body: {'message': 'Update user $userId'});
      case HttpMethod.delete:
        return Response.json(body: {'message': 'Delete user $userId'});
      default:
        return Response.json(
          statusCode: 405,
          body: {'error': 'Method not allowed'},
        );
    }
  }
}