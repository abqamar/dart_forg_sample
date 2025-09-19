# User API with Dart Frog and MongoDB

A robust CRUD API built with Dart Frog and MongoDB for user management with JWT authentication.

## Features

✅ User Registration with password hashing

✅ User Login with JWT token generation

✅ Get User Details by ID

✅ Update User Information

✅ Delete Users

✅ MongoDB Integration

✅ JWT Authentication

✅ Environment Configuration

✅ CORS Support

✅ Request Logging


## Tech Stack
- Framework: Dart Frog

- Database: MongoDB with mongo_dart

- Authentication: JWT with dart_jsonwebtoken

- Password Hashing: bcrypt

- Environment Management: dotenv

- JSON Serialization: json_annotation & json_serializable

## Prerequisites
- Dart SDK 3.0.0 or higher

- MongoDB (local or MongoDB Atlas)

- Git

## Installation

1. Clone the repository

```bash
git clone <your-repo-url>
cd user_api
```

2. Clone the repository

```bash
dart pub get
```

3. Clone the repository

```bash
cp .env.example .env
```

Edit .env with your configuration:
```env
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/user_db
JWT_SECRET=your_super_secret_jwt_key_here
JWT_ISSUER=user_api
PORT=8080
```

4. Generate JSON serialization
```bash
dart run build_runner build
```

# API Endpoints
## Base URL: http://localhost:8080

### 1. Register User
POST /api/v1/users

Request Body:

```json
{
  "fullName": "John Doe",
  "email": "john@example.com",
  "username": "johndoe",
  "password": "password123",
  "phoneNumber": "+1234567890"
}
```
Response:

```json
{
  "message": "User created successfully",
  "user": {
    "id": "657a1b2c3d4e5f6a7b8c9d0e",
    "fullName": "John Doe",
    "email": "john@example.com",
    "username": "johndoe",
    "phoneNumber": "+1234567890"
  }
}
```

### 2. Login User
POST /api/v1/users/login

Request Body:

```json
{
  "identifier": "john@example.com",
  "password": "password123"
}
```

Response:

```json
{
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "657a1b2c3d4e5f6a7b8c9d0e",
    "fullName": "John Doe",
    "email": "john@example.com",
    "username": "johndoe",
    "phoneNumber": "+1234567890"
  }
}
```

### 3. Get User by ID
GET /api/v1/users/{id}

Headers:

```text
Authorization: Bearer <your_jwt_token>
```

Response:

```json
{
  "user": {
    "id": "657a1b2c3d4e5f6a7b8c9d0e",
    "fullName": "John Doe",
    "email": "john@example.com",
    "username": "johndoe",
    "phoneNumber": "+1234567890",
    "createdAt": "2023-12-13T10:30:00.000Z",
    "updatedAt": "2023-12-13T10:30:00.000Z"
  }
}
```

### 4. Update User
PUT /api/v1/users/{id}

Headers:

```text
Authorization: Bearer <your_jwt_token>
Content-Type: application/json
```

Request Body:

```json
{
  "fullName": "John Updated",
  "phoneNumber": "+0987654321"
}
```

Response:

```json
{
  "message": "User updated successfully",
  "user": {
    "id": "657a1b2c3d4e5f6a7b8c9d0e",
    "fullName": "John Updated",
    "email": "john@example.com",
    "username": "johndoe",
    "phoneNumber": "+0987654321",
    "updatedAt": "2023-12-13T11:30:00.000Z"
  }
}
```

### 5. Delete User
DELETE /api/v1/users/{id}

Headers:

```text
Authorization: Bearer <your_jwt_token>
```

Response:

```json
{
  "message": "User deleted successfully"
}
```

### Running the Application
Start the server

```bash
dart run bin/server.dart
```

For development with auto-reload

```bash
dart_frog dev
```

Build for production

```bash
dart_frog build
dart build/bin/server.dart
```

## MongoDB Setup
### Option 1: MongoDB Atlas (Cloud)
- Create account at [MongoDB Atlas](mongodb.com/atlas)

- Create a cluster and database

- Get connection string from Atlas dashboard

- Update MONGODB_URI in .env file

### Option 2: Local MongoDB
- Install MongoDB locally

- Start MongoDB service

- Use connection string: mongodb://localhost:27017/user_db

- Update MONGODB_URI in .env file

### Error Handling
The API returns appropriate HTTP status codes:

- 200 - Success

- 201 - Created

- 400 - Bad Request

- 401 - Unauthorized

- 404 - Not Found

- 409 - Conflict (User already exists)

- 500 - Internal Server Error

### Security Features
- Password hashing with bcrypt

- JWT token authentication

- Environment variables for sensitive data

- CORS configuration

- Input validation

## Testing
Use curl or Postman to test the endpoints:

```bash
# Register a user
curl -X POST http://localhost:8080/api/v1/users \
  -H "Content-Type: application/json" \
  -d '{
    "fullName": "Test User",
    "email": "test@example.com",
    "username": "testuser",
    "password": "testpass",
    "phoneNumber": "+1234567890"
  }'

# Login
curl -X POST http://localhost:8080/api/v1/users/login \
  -H "Content-Type: application/json" \
  -d '{
    "identifier": "test@example.com",
    "password": "testpass"
  }'
```

## Contributing
1. Fork the repository

2. Create a feature branch

3. Make your changes

4. Add tests if applicable

5. Submit a pull request

## License
This project is licensed under the MIT License.

## Support
For support or questions, please open an issue in the GitHub repository or contact the development team.