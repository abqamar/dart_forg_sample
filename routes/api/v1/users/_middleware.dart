import 'package:dart_frog/dart_frog.dart';
import '../../../../lib/repositories/user_repository.dart';

Handler middleware(Handler handler) {
  return handler.use(provider<UserRepository>((_) => UserRepository()));
}