// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/crime_prediction.dart';
import '../services/crime_predictor_service.dart';
import '../widgets/location_selector.dart';
import '../widgets/date_selector.dart';
import '../widgets/prediction_chart.dart';
import '../widgets/crime_card.dart';

class HomeScreen extends StatefulWidget {
  final CrimePredictorService predictor;

  const HomeScreen({super.key, required this.predictor});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _selectedLocation;
  late String _selectedMonth;
  int _selectedYear = DateTime.now().year;

  LocationPrediction? _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.predictor.locations.first;
    _selectedMonth = CrimePredictorService.months[DateTime.now().month - 1];
    // Auto-predict on open
    WidgetsBinding.instance.addPostFrameCallback((_) => _predict());
  }

  Future<void> _predict() async {
    if (!widget.predictor.isReady) return;
    setState(() => _loading = true);

    // Run on isolate-friendly way (just await to let frame render)
    await Future.delayed(const Duration(milliseconds: 50));

    final result = widget.predictor.predict(
      location: _selectedLocation,
      month: _selectedMonth,
      year: _selectedYear,
    );

    setState(() {
      _result = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: const Color(0xFF0D1117),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Crime Predictor',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Bangladesh ML Analysis',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white38,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A2340), Color(0xFF0D1117)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Selector Card ────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B27),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      children: [
                        LocationSelector(
                          locations: widget.predictor.locations,
                          selected: _selectedLocation,
                          onChanged: (v) =>
                              setState(() => _selectedLocation = v),
                        ),
                        const SizedBox(height: 16),
                        DateSelector(
                          months: CrimePredictorService.months,
                          selectedMonth: _selectedMonth,
                          selectedYear: _selectedYear,
                          onMonthChanged: (v) =>
                              setState(() => _selectedMonth = v),
                          onYearChanged: (v) =>
                              setState(() => _selectedYear = v),
                        ),
                        const SizedBox(height: 20),
                        // Predict button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3A7BD5),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _loading ? null : _predict,
                            child: _loading
                                ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Text(
                              'Predict Crime Distribution',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Results ──────────────────────
                  if (_result != null) ...[
                    const SizedBox(height: 24),

                    // Summary header
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_result!.location} · ${_result!.month} ${_result!.year}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Highest: ${_result!.topCrime.crimeType}',
                                style: TextStyle(
                                  color: Color(colorForCrime(
                                      _result!.topCrime.crimeType)),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(colorForCrime(
                                _result!.topCrime.crimeType))
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_result!.topCrime.percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: Color(colorForCrime(
                                  _result!.topCrime.crimeType)),
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Pie chart
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B27),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.08)),
                      ),
                      child: PredictionChart(
                          predictions: _result!.predictions),
                    ),

                    const SizedBox(height: 20),

                    // Crime cards
                    const Text(
                      'BREAKDOWN',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: Colors.white38,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._result!.predictions.asMap().entries.map(
                          (e) => CrimeCard(
                        prediction: e.value,
                        rank: e.key + 1,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Model info footer
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline,
                              color: Colors.white24, size: 16),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'RandomForest → TFLite model  •  R² 0.918  •  MAE 4.66%',
                              style: TextStyle(
                                color: Colors.white24,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}