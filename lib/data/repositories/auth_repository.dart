import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> checkUserCredentials(String username, String password) async {
    final response = await _supabase
        .from('user')
        .select()
        .eq('username', username)
        .eq('password', password)  
        .maybeSingle();

    return response;
  }

  Future<Map<String, dynamic>?> fetchResidentData(int residentId) async {
    final response = await _supabase
        .from('resident')
        .select()
        .eq('resident_id', residentId)
        .maybeSingle();

    return response;
  }
}