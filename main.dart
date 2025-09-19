import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import './lib/config/env_config.dart';
import './lib/services/database_service.dart';

Future<HttpServer> run(Handler handler, InternetAddress ip, int port) async {
  // Load environment variables
  EnvConfig().load();

  // Connect to database
  await DatabaseService().connect();

  // Add CORS and logging middleware
  final handlerWithMiddleware = const Pipeline()
      .addMiddleware(_corsMiddleware())
      .addMiddleware(_logRequests())
      .addHandler(handler);

  print('Server running on port $port');
  return serve(handlerWithMiddleware, ip, port);
}

Middleware _corsMiddleware() {
  return (handler) {
    return (context) async {
      if (context.request.method == HttpMethod.options) {
        return Response(
          statusCode: HttpStatus.noContent,
          headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type, Authorization',
          },
        );
      }

      final response = await handler(context);
      return response.copyWith(
        headers: {
          ...response.headers,
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Content-Type, Authorization',
        },
      );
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