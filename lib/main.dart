import 'package:flutter/material.dart';
import 'section/login_section.dart';
import 'section/table_display_section.dart';
import 'section/tables_list_section.dart';
import 'section/connection_status_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// ...existing code...
import 'service/connection_service.dart';
import 'service/supabase.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'http://localhost:8000',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiIsImlzcyI6InN1cGFiYXNlLWRlbW8iLCJpYXQiOjE3NjI5ODMxMTUsImV4cCI6MTc5NDUxOTExNX0.WVD3R-sndfmKooBwWNf8krW1MLxVjKz5O-puFTiuliw',
  );
  final connectionService = SupabaseConnectionService();
  runApp(MyAppWithConnection(service: connectionService));
}

class MyAppWithConnection extends StatelessWidget {
  final SupabaseConnectionService service;
  const MyAppWithConnection({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: Colors.deepPurple);
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: colorScheme,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: colorScheme.surface,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onSurfaceVariant,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          type: BottomNavigationBarType.fixed,
        ),
      ),
      home: MainMenu(service: service),
    );
  }
}

class MainMenu extends StatefulWidget {
  final SupabaseConnectionService service;
  const MainMenu({super.key, required this.service});

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> {
  int _selectedIndex = 0;
  String _selectedTableName = 'server';
  bool _isLoggingOut = false;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onTableSelected(String tableName) {
    setState(() {
      _selectedTableName = tableName;
      _selectedIndex = 3;
    });
  }

  Future<void> _logout() async {
    setState(() {
      _isLoggingOut = true;
    });

    try {
      await logoutUser();
      if (!mounted) return;
      setState(() {
        _selectedIndex = 1;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Deconnexion reussie.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la deconnexion: $error')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoggingOut = false;
      });
    }
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return const Center(
          child: Text('Accueil', style: TextStyle(fontSize: 24)),
        );
      case 1:
        return LoginSection();
      case 2:
        return TablesListSection(onTableSelected: _onTableSelected);
      case 3:
        return TableDisplaySection(tableName: _selectedTableName);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Node Agent UI'),
        actions: [
          AnimatedBuilder(
            animation: widget.service,
            builder: (context, _) {
              final isConnected = widget.service.status == ConnectionStatus.ok;
              if (!isConnected) {
                return const SizedBox.shrink();
              }

              return TextButton.icon(
                onPressed: _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: Text(_isLoggingOut ? 'Deconnexion...' : 'Deconnexion'),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ConnectionStatusWidget(service: widget.service),
          ),
        ],
      ),
      body: _buildCurrentPage(),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.login), label: 'Connexion'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Tables'),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_chart),
            label: 'Table',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
