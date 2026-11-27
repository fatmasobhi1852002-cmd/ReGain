class DropOffPointModel {
  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewsCount;
  final String openUntil;
  final bool isOpen;
  final bool is24h;
  final List<String> acceptedMaterials;
  final double lat;
  final double lng;
  final int bonusPoints;

  const DropOffPointModel({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewsCount,
    required this.openUntil,
    this.isOpen = true,
    this.is24h = false,
    this.acceptedMaterials = const [],
    required this.lat,
    required this.lng,
    this.bonusPoints = 0,
  });
}
