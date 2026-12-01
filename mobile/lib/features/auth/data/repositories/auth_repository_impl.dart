import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_ds.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, this._storage);

  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;

  Future<T> _guard<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on DioException catch (e) {
      final err = e.error;
      throw err is ApiException
          ? err
          : ApiException('Something went wrong. Please try again.');
    }
  }

  Future<AppUser> _saveSession(Map<String, dynamic> data) async {
    await _storage.save(data['accessToken'] as String, data['refreshToken'] as String);
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<AppUser> register(String name, String email, String password) async =>
      _saveSession(await _guard(() => _remote.register(name, email, password)));

  @override
  Future<AppUser> login(String email, String password) async =>
      _saveSession(await _guard(() => _remote.login(email, password)));

  @override
  Future<AppUser?> restoreSession() async {
    if (await _storage.accessToken == null) return null;
    try {
      return UserModel.fromJson(await _remote.me());
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) await _storage.clear();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    final refresh = await _storage.refreshToken;
    if (refresh != null) {
      try {
        await _remote.logout(refresh);
      } catch (_) {}
    }
    await _storage.clear();
  }
}