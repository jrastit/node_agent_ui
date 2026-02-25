import 'package:supabase_flutter/supabase_flutter.dart';

class PublicTablesScanException implements Exception {
  final String message;
  const PublicTablesScanException(this.message);

  @override
  String toString() => message;
}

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
    final data = await client
        .from(table)
        .select()
        .limit(100)
        .then((value) => value as List<dynamic>);
    if (data.isEmpty) {
      return [];
    }
    return List<Map<String, dynamic>>.from(data);
  }

  Future<List<String>> getPublicTableNames() async {
    try {
      final response = await client.rpc('list_public_tables');
      final rows = response as List<dynamic>;
      final names =
          rows
              .map((item) {
                if (item is String) {
                  return item;
                }
                if (item is Map<String, dynamic>) {
                  return item['table_name']?.toString();
                }
                if (item is Map) {
                  return item['table_name']?.toString();
                }
                return null;
              })
              .whereType<String>()
              .toList()
            ..sort();

      return names;
    } on PostgrestException catch (error) {
      throw PublicTablesScanException(
        'Scan des tables public indisponible. Crée la fonction SQL list_public_tables côté Supabase. Détail: ${error.message}',
      );
    }
  }
}
