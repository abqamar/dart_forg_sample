import 'package:dart_frog/dart_frog.dart';
import 'package:dart_frog_sample/services/database_service.dart';

Middleware _databaseMiddleware() {
  return (handler) {
    return (context) async {
      final db = DatabaseService();
      if (!db.db.isConnected) {
        await db.connect();
      }
      return handler(context);
    };
  };
}

Handler middleware(Handler handler) {
  return handler.use(_databaseMiddleware());
}