import 'package:flutter/material.dart';
import '../service/connection_service.dart';

class ConnectionStatusWidget extends StatelessWidget {
  final SupabaseConnectionService service;
  const ConnectionStatusWidget({Key? key, required this.service})
    : super(key: key);

  Color _getColor(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.ok:
        return Colors.green;
      case ConnectionStatus.error:
        return Colors.red;
      case ConnectionStatus.notLoggedIn:
        return Colors.orange;
    }
  }

  String _getText(ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.ok:
        return 'Connecté';
      case ConnectionStatus.error:
        return 'Erreur';
      case ConnectionStatus.notLoggedIn:
        return 'En attente';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _getColor(service.status),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 12, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              _getText(service.status),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(width: 8),
            Text(
              service.url,
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
