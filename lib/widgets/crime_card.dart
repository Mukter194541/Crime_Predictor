// lib/widgets/crime_card.dart

import 'package:flutter/material.dart';
import '../models/crime_prediction.dart';

class CrimeCard extends StatelessWidget {
  final CrimePrediction prediction;
  final int rank;

  const CrimeCard({
    super.key,
    required this.prediction,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(colorForCrime(prediction.crimeType));
    final pct = prediction.percentage;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Rank badge
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Crime icon + name
              Icon(_iconForCrime(prediction.crimeType),
                  color: color, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  prediction.crimeType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              // Percentage
              Text(
                '${pct.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100.0,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForCrime(String crime) {
    switch (crime) {
      case 'Assault':    return Icons.sports_martial_arts;
      case 'Kidnapping': return Icons.person_off;
      case 'Murder':     return Icons.warning_amber_rounded;
      case 'Rape':       return Icons.block;
      case 'Robbery':    return Icons.money_off;
      default:           return Icons.gavel;
    }
  }
}