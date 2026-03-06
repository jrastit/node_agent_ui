import 'package:supabase_flutter/supabase_flutter.dart';

Future<AuthResponse> loginUser(String email, String password) async {
  final client = Supabase.instance.client;
  final response = await client.auth.signInWithPassword(
    email: email,
    password: password,
  );
  return response;
}

Future<void> logoutUser() async {
  final client = Supabase.instance.client;
  await client.auth.signOut();
}
