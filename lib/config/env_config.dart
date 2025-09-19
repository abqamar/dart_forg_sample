import 'package:dotenv/dotenv.dart';

class EnvConfig {
  static final EnvConfig _instance = EnvConfig._internal();
  late DotEnv _env;

  factory EnvConfig() {
    return _instance;
  }

  EnvConfig._internal();

  void load([String path = '.env']) {
    _env = DotEnv(includePlatformEnvironment: true)..load([path]);
  }

  String get mongoDbUri => _env['MONGODB_URI'] ?? '';
  String get jwtSecret => _env['JWT_SECRET'] ?? '';
  String get jwtIssuer => _env['JWT_ISSUER'] ?? '';
  int get port => int.tryParse(_env['PORT'] ?? '8080') ?? 8080;
}