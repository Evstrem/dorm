import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> initSupabase() async {
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseKey = dotenv.env['SUPABASE_KEY'];

  if (supabaseUrl == null || supabaseUrl.isEmpty) {
    throw Exception('SUPABASE_URL не найден в .env');
  }

  if (supabaseKey == null || supabaseKey.isEmpty) {
    throw Exception('SUPABASE_KEY не найден в .env');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseKey,
    debug: false,
  );
}