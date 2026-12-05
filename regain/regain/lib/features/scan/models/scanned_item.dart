class ScannedItem {
  final String name;
  final String plasticType;
  final String resinCode;
  final double confidence;
  final int greenPoints;
  final double co2Offset;
  final String funFact;
  final List<String> prepSteps;
  final String nearbyPoint;
  final String nearbyDistance;
  final bool isRecyclable;
  final String detectedLabel;

  const ScannedItem({
    required this.name,
    required this.plasticType,
    required this.resinCode,
    required this.confidence,
    required this.greenPoints,
    required this.co2Offset,
    required this.funFact,
    required this.prepSteps,
    required this.nearbyPoint,
    required this.nearbyDistance,
    this.isRecyclable = true,
    this.detectedLabel = '',
  });
}
