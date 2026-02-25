import '../models/guard_model.dart';
import 'supabase_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  Future<SecurityGuard?> login(String guardId, String password) async {
    return await SupabaseService().guardLogin(guardId, password);
  }

  Future<void> logout() async {
    // Clear any local storage if needed
  }
}
