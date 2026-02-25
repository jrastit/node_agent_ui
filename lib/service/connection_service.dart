import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum ConnectionStatus { notLoggedIn, ok, error }

class SupabaseConnectionService with ChangeNotifier {
  ConnectionStatus _status = ConnectionStatus.notLoggedIn;
  String _url = '';
  Timer? _timer;
  bool _hasConnectedSuccessfully = false;
  StreamSubscription<AuthState>? _authSubscription;

  ConnectionStatus get status => _status;
  String get url => _url;

  SupabaseConnectionService() {
    _url = 'http://localhost:8000';
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      _,
    ) {
      _checkConnection();
    });
    _startChecking();
    _checkConnection();
  }

  void _startChecking() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _checkConnection(),
    );
  }

  Future<void> _checkConnection() async {
    final client = Supabase.instance.client;
    ConnectionStatus newStatus = _status;

    try {
      final session = client.auth.currentSession;
      if (session == null) {
        _hasConnectedSuccessfully = false;
        newStatus = ConnectionStatus.notLoggedIn;
      } else {
        await client.auth.getUser();
        _hasConnectedSuccessfully = true;
        newStatus = ConnectionStatus.ok;
      }
    } catch (_) {
      newStatus = _hasConnectedSuccessfully
          ? ConnectionStatus.error
          : ConnectionStatus.notLoggedIn;
    }

    if (newStatus != _status) {
      _status = newStatus;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
