import 'package:flutter/material.dart';
import 'section/login_section.dart';
import 'section/table_display_section.dart';
import 'section/connection_status_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// ...existing code...
import 'service/connection_service.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'http://localhost:8000',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiIsImlzcyI6InN1cGFiYXNlLWRlbW8iLCJpYXQiOjE3NjI5ODMxMTUsImV4cCI6MTc5NDUxOTExNX0.WVD3R-sndfmKooBwWNf8krW1MLxVjKz5O-puFTiuliw',
  );
  final connectionService = SupabaseConnectionService();
  runApp(MyAppWithConnection(service: connectionService));
}

class MyAppWithConnection extends StatelessWidget {
  final SupabaseConnectionService service;
  const MyAppWithConnection({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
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

  static final List<Widget> _pages = <Widget>[
    Center(child: Text('Accueil', style: TextStyle(fontSize: 24))),
    LoginSection(),
    TableDisplaySection(tableName: 'server'), // Remplacez par le nom de votre table
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Node Agent UI'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ConnectionStatusWidget(service: widget.service),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.login),
            label: 'Connexion',
          ),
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
