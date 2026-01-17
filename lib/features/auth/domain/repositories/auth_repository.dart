abstract class AuthRepository {
  Future<void> saveUserName(String name);
  Future<String?> getUserName();
  Future<String> getUserId(); // Generate or retrieve a consistent UUID
}
