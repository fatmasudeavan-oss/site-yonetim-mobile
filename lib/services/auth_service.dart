import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
    String username,
    String password,
    String loginType,
  ) async {
    return await ApiService.login(username, password, loginType);
  }

  static Future<Map<String, dynamic>> register(
    String username,
    String email,
    String password,
    bool isManager,
    String siteName,
  ) async {
    return await ApiService.register(
      username,
      email,
      password,
      isManager,
      siteName,
    );
  }
}
