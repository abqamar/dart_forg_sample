import 'package:dart_frog_sample/config/env_config.dart';
import 'package:mongo_dart/mongo_dart.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  Db? _db;
  bool _isConnecting = false;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<void> connect() async {
    if (_db != null && _db!.isConnected) {
      return;
    }

    if (_isConnecting) {
      // Wait for ongoing connection attempt
      await Future.delayed(const Duration(seconds: 1));
      if (_db != null && _db!.isConnected) {
        return;
      }
    }

    _isConnecting = true;

    try {
      final uri = EnvConfig().mongoDbUri;
      if (uri.isEmpty) {
        throw Exception('MongoDB URI is not configured in .env file');
      }

      print('Connecting to MongoDB...');
      _db = await Db.create(uri);

      // Set connection timeout
      await _db!.open().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('MongoDB connection timeout');
        },
      );

      print('Successfully connected to MongoDB');
      _isConnecting = false;

    } catch (e) {
      _isConnecting = false;
      print('Failed to connect to MongoDB: $e');
      rethrow;
    }
  }

  Future<void> disconnect() async {
    if (_db != null && _db!.isConnected) {
      await _db!.close();
      print('Disconnected from MongoDB');
    }
  }

  Db get db {
    if (_db == null || !_db!.isConnected) {
      throw Exception('Database not connected. Call connect() first.');
    }
    return _db!;
  }

  bool get isConnected => _db?.isConnected ?? false;
}