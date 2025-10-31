import '../../core/api.dart';
import '../../core/storage.dart';
import '../../models/user_model.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<User> login(String email, String password) async {
    try {
      final authResponse = await _apiService.login(email, password);
      await _storageService.saveTokens(
        accessToken: authResponse.accessToken,
        refreshToken: authResponse.refreshToken,
      );
      final user = await _apiService.getUserProfile(authResponse.accessToken);
      await _storageService.saveUser(user);
      return user;
    } catch (e) {
      rethrow;
    }
  }

  // Get valid access token, refreshing if needed
  Future<String?> getValidAccessToken() async {
    String? accessToken = await _storageService.getToken();
    String? refreshToken = await _storageService.getRefreshToken();

    // Implement expiry check here if you store expiry—otherwise, handle 401 in ApiService
    if (accessToken == null && refreshToken != null) {
      try {
        final authResponse = await _apiService.refreshToken(refreshToken);
        await _storageService.saveTokens(
          accessToken: authResponse.accessToken,
          refreshToken: authResponse.refreshToken,
        );
        return authResponse.accessToken;
      } catch (_) {
        await logout();
        return null;
      }
    }
    return accessToken;
  }

  Future<User?> getCurrentUser() async {
    return await _storageService.getUser();
  }

  Future logout() async {
    await _storageService.clearAll();
  }

  Future<bool> isLoggedIn() async {
    return await _storageService.isLoggedIn();
  }

  // Registration unchanged...


  Future<User> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? enrollmentNumber,
  }) async {
    try {
      return await _apiService.register(
        email: email,
        password: password,
        fullName: fullName,
        role: role,
        enrollmentNumber: enrollmentNumber,
      );
    } catch (e) {
      rethrow;
    }
  }

}
