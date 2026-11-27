class ItemModel {
  final String id;
  final String name;
  final String category;
  final String material;
  final String resinCode;
  final int points;
  final double co2OffsetKg;
  final bool recyclable;
  final String? imageUrl;
  final List<String> prepSteps;

  const ItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.material,
    required this.resinCode,
    required this.points,
    required this.co2OffsetKg,
    this.recyclable = true,
    this.imageUrl,
    this.prepSteps = const [],
  });
}
