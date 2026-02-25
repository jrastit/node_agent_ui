import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../service/supabase_helper.dart';

class TableDisplaySection extends StatefulWidget {
  final String tableName;
  const TableDisplaySection({Key? key, required this.tableName})
    : super(key: key);

  @override
  State<TableDisplaySection> createState() => _TableDisplaySectionState();
}

class _TableDisplaySectionState extends State<TableDisplaySection> {
  late Future<List<Map<String, dynamic>>> _tableDataFuture;
  StreamSubscription<AuthState>? _authSubscription;

  Future<List<Map<String, dynamic>>> _loadData() {
    return SupabaseHelper().getData(widget.tableName);
  }

  @override
  void initState() {
    super.initState();
    _tableDataFuture = _loadData();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      _,
    ) {
      if (!mounted) return;
      setState(() {
        _tableDataFuture = _loadData();
      });
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TableDisplaySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tableName != widget.tableName) {
      setState(() {
        _tableDataFuture = _loadData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _tableDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Aucune donnée trouvée.'));
        }
        final data = snapshot.data!;
        final columns = data.first.keys.toList();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: columns
                .map((col) => DataColumn(label: Text(col)))
                .toList(),
            rows: data
                .map(
                  (row) => DataRow(
                    cells: columns
                        .map(
                          (col) => DataCell(Text(row[col]?.toString() ?? '')),
                        )
                        .toList(),
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
