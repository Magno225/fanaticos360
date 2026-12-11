import 'package:flutter/material.dart';

import '../domain/competition.dart';

class CompetitionScreen extends StatelessWidget {
  final Competition competition;

  const CompetitionScreen({super.key, required this.competition});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(competition.name)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(competition.symbol, style: const TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              Text(
                competition.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(competition.country),
              const SizedBox(height: 24),
              const Text(
                'Listado de partidos próximamente',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
