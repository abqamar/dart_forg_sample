import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import '../lib/config/env_config.dart';
import '../lib/services/database_service.dart';
import '../lib/repositories/user_repository.dart';
import '../lib/utils/password_utils.dart';
import '../lib/services/jwt_service.dart';
import '../lib/models/user_model.dart';

void main() async {
  try {
    // Load environment variables
    EnvConfig().load();
    print('Environment variables loaded');

    // Connect to database with error handling
    try {
      await DatabaseService().connect();
    } catch (e) {
      print('Warning: Could not connect to MongoDB: $e');
      print('Server will start without database connection');
    }

    // Create the handler
    final handler = const Pipeline()
        .addMiddleware(_corsMiddleware())
        .addMiddleware(_logRequests())
        .addHandler(_createHandler());

    // Start the server
    final port = EnvConfig().port;
    final server = await serve(handler, InternetAddress.anyIPv4, port);
    print('Server running on port ${server.port}');
  } catch (e) {
    print('Failed to start server: $e');
    exit(1);
  }
}

Handler _createHandler() {
  return (context) async {
    try {
      // Handle preflight requests
      if (context.request.method == HttpMethod.options) {
        return Response(
          statusCode: HttpStatus.noContent,
          headers: _corsHeaders(),
        );
      }

      // Route the request based on the path
      final path = context.request.url.path;

      if (path.isEmpty) {
        return Response.json(body: {
          'message': 'User API',
          'version': '1.0.0',
          'endpoints': {'/api/v1': 'API version 1'},
        });
      }

      final segments = path.split('/').where((s) => s.isNotEmpty).toList();

      if (segments[0] == 'api') {
        if (segments.length == 1 || (segments.length == 2 && segments[1] == 'v1')) {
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

        if (segments.length >= 3 && segments[1] == 'v1' && segments[2] == 'users') {
          if (segments.length == 3) {
            return _handleUsers(context);
          } else if (segments.length == 4 && segments[3] == 'login') {
            return _handleLogin(context);
          } else if (segments.length == 4) {
            return _handleUserById(context, segments[3]);
          }
        }
      }

      return Response.json(
        statusCode: 404,
        body: {'error': 'Endpoint not found'},
      );
    } catch (e) {
      print('Error handling request: $e');
      return Response.json(
        statusCode: 500,
        body: {'error': 'Internal server error'},
      );
    }
  };
}

Future<Response> _handleUsers(RequestContext context) async {
  if (context.request.method == HttpMethod.post) {
    return _handleUserRegistration(context);
  }
  return Response.json(
    statusCode: 405,
    body: {'error': 'Method not allowed'},
  );
}

Future<Response> _handleUserRegistration(RequestContext context) async {
  try {
    // Check database connection
    if (!DatabaseService().isConnected) {
      return Response.json(
        statusCode: 503,
        body: {'error': 'Database not available'},
      );
    }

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

    final userRepository = UserRepository();

    // Check if user already exists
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

    // Hash password and create user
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
    print('Registration error: $e');
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid request: ${e.toString()}'},
    );
  }
}

Future<Response> _handleLogin(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    // Check database connection
    if (!DatabaseService().isConnected) {
      return Response.json(
        statusCode: 503,
        body: {'error': 'Database not available'},
      );
    }

    final json = await context.request.json() as Map<String, dynamic>;

    if (!json.containsKey('identifier') || !json.containsKey('password')) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing identifier or password'},
      );
    }

    final identifier = json['identifier'] as String;
    final password = json['password'] as String;

    final userRepository = UserRepository();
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

    final jwtService = JwtService();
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
    print('Login error: $e');
    return Response.json(
      statusCode: 400,
      body: {'error': 'Invalid request: ${e.toString()}'},
    );
  }
}

Future<Response> _handleUserById(RequestContext context, String id) async {
  // Check database connection first
  if (!DatabaseService().isConnected) {
    return Response.json(
      statusCode: 503,
      body: {'error': 'Database not available'},
    );
  }

  final userRepository = UserRepository();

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
      body: {'error': 'Invalid user ID: ${e.toString()}'},
    );
  }
}

Future<Response> _updateUser(RequestContext context, UserRepository userRepository, String id) async {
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
      body: {'error': 'Invalid request: ${e.toString()}'},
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
      body: {'error': 'Invalid user ID: ${e.toString()}'},
    );
  }
}

Map<String, String> _corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  };
}

Middleware _corsMiddleware() {
  return (handler) {
    return (context) async {
      final response = await handler(context);
      return response.copyWith(headers: {...response.headers, ..._corsHeaders()});
    };
  };
}

Middleware _logRequests() {
  return (handler) {
    return (context) async {
      print('${DateTime.now()} - ${context.request.method.name} ${context.request.uri.path}');
      final response = await handler(context);
      print('${DateTime.now()} - Response: ${response.statusCode}');
      return response;
    };
  };
}