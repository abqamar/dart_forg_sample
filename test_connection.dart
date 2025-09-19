import 'package:mongo_dart/mongo_dart.dart';

/*void main() async {
  // Test different connection strings
  final testUris = [
    // MongoDB Atlas (Cloud) - replace with your actual credentials
    'mongodb+srv://root:123@cluster0.sbenw.mongodb.net/dfrog_db?retryWrites=true&w=majority',

    // Local MongoDB without authentication
    'mongodb://localhost:27017/testdb',

    // Local MongoDB with authentication
    'mongodb://atlas-sql-67e18ab42cfa8c7f346ca424-sbenw.a.query.mongodb.net/dfrog_db?ssl=true&authSource=admin',
  ];

  for (final uri in testUris) {
    await testMongoConnection(uri);
    print(''); // Empty line for separation
  }
}*/

void main() async {
  await testBasicConnection();
}

Future<void> testBasicConnection() async {
  // Try these in order until one works
  final urisToTry = [
    // MongoDB Atlas (Cloud) - replace with your actual credentials
    'mongodb+srv://root:123@cluster0.sbenw.mongodb.net/dfrog_db?retryWrites=true&w=majority',

    // Local MongoDB without authentication
    'mongodb://localhost:27017/testdb',

    // Local MongoDB with authentication
    'mongodb://atlas-sql-67e18ab42cfa8c7f346ca424-sbenw.a.query.mongodb.net/dfrog_db?ssl=true&authSource=admin',
  ];

  for (final uri in urisToTry) {
    print('Trying: $uri');
    try {
      final db = await Db.create(uri);
      await db.open().timeout(Duration(seconds: 5));
      print('✅ SUCCESS with: $uri');
      print('Database: ${db.databaseName}');
      await db.close();
      return; // Stop after first successful connection
    } catch (e) {
      print('❌ FAILED with: $uri - $e');
    }
    print(''); // Empty line
  }

  print('All connection attempts failed. Please check if MongoDB is running.');
}

/*
void main() async {
  try {
    // Replace with your actual connection string
    const uri = 'mongodb+srv://root:123@cluster0.sbenw.mongodb.net/dfrog_db?retryWrites=true&w=majority';
    //var uri = mURI.toString();

    print('Testing connection to: $uri');

    final db = Db(uri);
    await db.open().timeout(Duration(seconds: 10));

    print('Connection successful!');
    print('Database name: ${db.databaseName}');
    print('Collections: ${await db.getCollectionNames()}');

    await db.close();
  } catch (e) {
    print('Connection failed: $e');
  }
}

String _obfuscateUri(String uri) {
  final regex = RegExp(r':([^@]+)@');
  return uri.replaceAllMapped(regex, (match) => ':****@');
}*/
