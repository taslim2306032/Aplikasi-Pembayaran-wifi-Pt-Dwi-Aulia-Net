import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://ealvxitkzjmkqnixonak.supabase.co',
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVhbHZ4aXRrempta3FuaXhvbmFrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIyOTc2MTYsImV4cCI6MjA5Nzg3MzYxNn0.AWiGvE-neblBwRefn9PPW1d9Pf718jd-T5eygaCVT1w',
  );

  try {
    print('Testing packages insert...');
    final pkgRes = await client.from('packages').upsert([
      {
        'id': 1,
        'name': 'Dwi Aulia Net Paket Jaringan 10 Mbps',
        'speed': 10,
        'price': 150000.0,
      },
      {
        'id': 2,
        'name': 'Dwi Aulia Net Paket Keluarga 30 Mbps',
        'speed': 30,
        'price': 280000.0,
      },
      {
        'id': 3,
        'name': 'Dwi Aulia Net Paket Gamer 50 Mbps',
        'speed': 50,
        'price': 380000.0,
      },
      {
        'id': 4,
        'name': 'Dwi Aulia Net Paket Premium 100 Mbps',
        'speed': 100,
        'price': 550000.0,
      },
    ]).select();
    print('Packages Insert: $pkgRes');

    print('Testing users insert...');
    final userRes = await client.from('users').upsert([
      {
        'id': 1,
        'username': 'admin',
        'password': 'admin123',
        'name': 'Super Admin Dwi Aulia Net',
        'phone': '081122334455',
        'address': 'Kantor Pusat',
        'role': 'admin',
      },
      {
        'id': 2,
        'username': 'budi',
        'password': 'budi123',
        'name': 'Budi Santoso',
        'phone': '087712345678',
        'address': 'Jl. Melati No. 12',
        'role': 'pelanggan',
        'customer_number': '122456789012',
        'package_id': 2,
      },
      {
        'id': 3,
        'username': 'ani',
        'password': 'ani123',
        'name': 'Ani Wijaya',
        'phone': '085612345678',
        'address': 'Jl. Mawar No. 4',
        'role': 'pelanggan',
        'customer_number': '122456789013',
        'package_id': 3,
      },
    ]).select();
    print('Users Insert: $userRes');
  } catch (e) {
    print('Error: $e');
  }
}
