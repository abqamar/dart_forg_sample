import 'package:mongo_dart/mongo_dart.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class UserRepository {
  final DbCollection _usersCollection;

  UserRepository()
      : _usersCollection = DatabaseService().db.collection('users');

  Future<User?> createUser(User user) async {
    try {
      final userMap = user.toJson();
      userMap.remove('id');

      final result = await _usersCollection.insertOne(userMap);
      if (result.isSuccess) {
        return user.copyWith(id: result.id?.toString());
      }
      return null;
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<User?> getUserById(String id) async {
    try {
      final user = await _usersCollection.findOne(where.id(ObjectId.parse(id)));
      return user != null ? User.fromJson(user) : null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<User?> getUserByEmailOrUsername(String identifier) async {
    try {

      SelectorBuilder? selectorBuilder;
      if(identifier.contains("@")){
        selectorBuilder = where.eq('email', identifier);
      }else{
        selectorBuilder = where.eq('username', identifier);
      }

      final userData = await _usersCollection.findOne(selectorBuilder);
      if (userData == null) return null;

      // Manually convert ObjectId to string
      if (userData['_id'] is ObjectId) {
        userData['_id'] = userData['_id'].toHexString();
      }

      return User.fromJson(userData);
    } catch (e) {
      print('Failed to get user by email/username: $e');
      return null;
    }
  }

  Future<User?> updateUser(String id, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now();

      final result = await _usersCollection.updateOne(
        where.id(ObjectId.parse(id)),
        modify.set('updatedAt', DateTime.now()),
      );

      if (result.isSuccess) {
        return await getUserById(id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<bool> deleteUser(String id) async {
    try {
      final result = await _usersCollection.deleteOne(where.id(ObjectId.parse(id)));
      return result.isSuccess;
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  Future<bool> userExists(String email, String username) async {
    try {
      final existingUser = await _usersCollection.findOne(where.eq('email', email).eq('username', username));
      return existingUser != null;
    } catch (e) {
      throw Exception('Failed to check user existence: $e');
    }
  }
}