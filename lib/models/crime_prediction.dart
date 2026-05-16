// lib/models/crime_prediction.dart

/// Holds the predicted percentage for a single crime type
class CrimePrediction {
  final String crimeType;
  final double percentage;

  const CrimePrediction({
    required this.crimeType,
    required this.percentage,
  });
}

/// Full prediction result for a location + month + year
class LocationPrediction {
  final String location;
  final String month;
  final int year;
  final List<CrimePrediction> predictions;

  const LocationPrediction({
    required this.location,
    required this.month,
    required this.year,
    required this.predictions,
  });

  /// Top crime type by percentage
  CrimePrediction get topCrime => predictions.first;

  /// Total just for sanity check (should be ≈ 100)
  double get total =>
      predictions.fold(0.0, (sum, p) => sum + p.percentage);
}

/// Maps crime types to display colors (hex strings)
const Map<String, int> crimeColors = {
  'Assault':    0xFFE53935, // red
  'Kidnapping': 0xFFFF6F00, // amber
  'Murder':     0xFF6A1B9A, // purple
  'Rape':       0xFF00838F, // teal
  'Robbery':    0xFF2E7D32, // green
};

/// Returns a color int for a crime type (fallback: grey)
int colorForCrime(String crime) =>
    crimeColors[crime] ?? 0xFF757575;