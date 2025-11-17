import 'package:flutter/material.dart';

class PointagesRealtimeScreen extends StatelessWidget {
  const PointagesRealtimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Pointages en temps réel - Ici vous pourrez consulter tous les pointages de vos employés en temps réel avec des filtres avancés.',
            style: TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

