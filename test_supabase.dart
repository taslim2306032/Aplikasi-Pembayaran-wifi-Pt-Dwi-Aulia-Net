import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

void main() async {
  print("Initializing Supabase...");
  final supabaseUrl = 'https://ealvxitkzjmkqnixonak.supabase.co';
  final supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhbHZ4aXRrempta3FuaXhvbmFrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIyOTc2MTYsImV4cCI6MjA5Nzg3MzYxNn0.AWiGvE-neblBwRefn9PPW1d9Pf718jd-T5eygaCVT1w';

  final supabase = SupabaseClient(supabaseUrl, supabaseAnonKey);

  print("Invoking send-notification...");
  try {
    final response = await supabase.functions.invoke(
      'send-notification',
      body: {
        'targetExternalId': 'admin',
        'title': 'Test Title',
        'message': 'Test Message',
      },
    );

    print('Status Code: ${response.status}');
    print('Response Data: ${response.data}');
  } catch (e) {
    print('Error: $e');
  }
}
