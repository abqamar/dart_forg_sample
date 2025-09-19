import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(body: {
    'message': 'User API',
    'version': '1.0.0',
    'endpoints': {
      '/api/v1': 'API version 1',
    },
  });
}