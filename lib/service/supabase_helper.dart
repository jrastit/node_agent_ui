
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseHelper {
  static final SupabaseHelper _instance = SupabaseHelper._internal();
  late final SupabaseClient client;

  factory SupabaseHelper() {
    return _instance;
  }

  SupabaseHelper._internal() {
    client = Supabase.instance.client;
  }

  // Exemple de méthode pour récupérer des données
  Future<List<Map<String, dynamic>>> getData(String table) async {
    final data = await client.from(table).select().limit(100).then((value) => value as List<dynamic>);
    if (data.isEmpty) {
      return [];
    }
    return List<Map<String, dynamic>>.from(data);
  }
}
