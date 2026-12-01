import '../entities/user.dart';

abstract class AuthRepository {
  Future<AppUser> register(String name, String email, String password);
  Future<AppUser> login(String email, String password);
  Future<AppUser?> restoreSession();
  Future<void> logout();
}