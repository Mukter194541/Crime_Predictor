// lib/services/crime_predictor_service.dart

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/crime_prediction.dart';

class CrimePredictorService {
  Interpreter? _interpreter;
  Map<String, dynamic>? _labelEncoders;
  Map<String, dynamic>? _scalerParams;

  bool get isReady =>
      _interpreter != null &&
          _labelEncoders != null &&
          _scalerParams != null;

  // ─── INIT ────────────────────────────────────────────────

  Future<void> initialize() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/crime_model.tflite',
    );

    final encJson =
    await rootBundle.loadString('assets/label_encoders.json');
    _labelEncoders = jsonDecode(encJson);

    final scalerJson =
    await rootBundle.loadString('assets/scaler_params.json');
    _scalerParams = jsonDecode(scalerJson);
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }

  // ─── LOOKUPS ─────────────────────────────────────────────

  List<String> get locations {
    if (_labelEncoders == null) return [];
    return (_labelEncoders!['location'] as Map<String, dynamic>)
        .keys
        .toList()
      ..sort();
  }

  List<String> get crimeTypes {
    if (_labelEncoders == null) return [];
    return (_labelEncoders!['crimetype'] as Map<String, dynamic>)
        .keys
        .toList()
      ..sort();
  }

  static const List<String> months = [
    'January', 'February', 'March', 'April',
    'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December',
  ];

  // ─── INTERNAL HELPERS ────────────────────────────────────

  double _scale(double value, int featureIndex) {
    final List mins = _scalerParams!['feature_min'];
    final List maxs = _scalerParams!['feature_max'];
    final double min = (mins[featureIndex] as num).toDouble();
    final double max = (maxs[featureIndex] as num).toDouble();
    if (max == min) return 0.0;
    return (value - min) / (max - min);
  }

  int _encodeLocation(String location) {
    final map = _labelEncoders!['location'] as Map<String, dynamic>;
    return (map[location] as num?)?.toInt() ?? 0;
  }

  int _encodeCrimeType(String crimeType) {
    final map = _labelEncoders!['crimetype'] as Map<String, dynamic>;
    return (map[crimeType] as num?)?.toInt() ?? 0;
  }

  int _monthNumber(String month) {
    final map = _labelEncoders!['month'] as Map<String, dynamic>;
    return (map[month] as num?)?.toInt() ?? 1;
  }

  // ─── SINGLE INFERENCE ────────────────────────────────────

  double _predictSingle({
    required String location,
    required String crimeType,
    required String month,
    required int year,
    double prevCount = 0,
    double prevPct = 0,
    double rollingAvg3 = 0,
  }) {
    final rawFeatures = [
      _encodeLocation(location).toDouble(),
      _encodeCrimeType(crimeType).toDouble(),
      _monthNumber(month).toDouble(),
      year.toDouble(),
      prevCount,
      prevPct,
      rollingAvg3,
    ];

    final scaled = List.generate(
      rawFeatures.length,
          (i) => _scale(rawFeatures[i], i),
    );

    final input = [scaled.map((e) => e.toDouble()).toList()];
    final output = List.generate(1, (_) => List.filled(1, 0.0));

    _interpreter!.run(input, output);
    return (output[0][0] as double).clamp(0.0, 100.0);
  }

  // ─── PUBLIC API ──────────────────────────────────────────

  /// Predict crime breakdown for location + month + year.
  /// Returns percentages re-normalised to sum ≈ 100%.
  LocationPrediction predict({
    required String location,
    required String month,
    required int year,
    Map<String, double>? prevCounts,
    Map<String, double>? prevPcts,
    Map<String, double>? rollingAvgs,
  }) {
    assert(isReady, 'Call initialize() before predict()');

    final rawPredictions = <String, double>{};

    for (final crime in crimeTypes) {
      rawPredictions[crime] = _predictSingle(
        location: location,
        crimeType: crime,
        month: month,
        year: year,
        prevCount: prevCounts?[crime] ?? 0,
        prevPct: prevPcts?[crime] ?? 0,
        rollingAvg3: rollingAvgs?[crime] ?? 0,
      );
    }

    final total = rawPredictions.values.fold(0.0, (a, b) => a + b);
    final normalized = <CrimePrediction>[];

    if (total > 0) {
      rawPredictions.forEach((crime, raw) {
        normalized.add(CrimePrediction(
          crimeType: crime,
          percentage: (raw / total) * 100.0,
        ));
      });
    } else {
      final eq = 100.0 / crimeTypes.length;
      for (final crime in crimeTypes) {
        normalized.add(CrimePrediction(crimeType: crime, percentage: eq));
      }
    }

    normalized.sort((a, b) => b.percentage.compareTo(a.percentage));

    return LocationPrediction(
      location: location,
      month: month,
      year: year,
      predictions: normalized,
    );
  }
}