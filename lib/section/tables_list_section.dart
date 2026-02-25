import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../service/supabase_helper.dart';

class TablesListSection extends StatefulWidget {
  final ValueChanged<String>? onTableSelected;
  const TablesListSection({super.key, this.onTableSelected});

  @override
  State<TablesListSection> createState() => _TablesListSectionState();
}

class _TablesListSectionState extends State<TablesListSection> {
  late Future<List<String>> _tablesFuture;
  StreamSubscription<AuthState>? _authSubscription;

  Future<List<String>> _loadTables() {
    return SupabaseHelper().getPublicTableNames();
  }

  @override
  void initState() {
    super.initState();
    _tablesFuture = _loadTables();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      _,
    ) {
      if (!mounted) return;
      setState(() {
        _tablesFuture = _loadTables();
      });
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    final nextFuture = _loadTables();
    setState(() {
      _tablesFuture = nextFuture;
    });
    await nextFuture;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _tablesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: SelectableText('Erreur: ${snapshot.error}'),
          );
        }

        final tables = snapshot.data ?? <String>[];

        if (tables.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              children: const [
                SizedBox(height: 240),
                Center(child: Text('Aucune table trouvée.')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.separated(
            itemCount: tables.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final tableName = tables[index];
              return ListTile(
                leading: const Icon(Icons.table_chart_outlined),
                title: Text(tableName),
                onTap: () => widget.onTableSelected?.call(tableName),
              );
            },
          ),
        );
      },
    );
  }
}
