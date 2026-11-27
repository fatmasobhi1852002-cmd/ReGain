import '../models/drop_off_point_model.dart';
import '../models/item_model.dart';
import '../models/user_model.dart';

class MockData {
  MockData._();

  
  static const int pointsPerDollar = 100;

  static const user = UserModel(
    id: 'u1',
    name: 'Mario Romany',
    email: 'mario.eco@example.com',
    phone: '+1 (555) 019-2834',
    city: 'San Francisco, CA',
    points: 1250,
    level: 5,
    levelTitle: 'Forest Guardian',
    tier: 2,
    itemsRecycled: 428,
    dropOffs: 14,
    streakDays: 5,
  );

  static const petBottle = ItemModel(
    id: 'i1',
    name: 'Plastic Water Bottle',
    category: 'Plastics & Polymers',
    material: 'PET (Polyethylene Terephthalate)',
    resinCode: '01',
    points: 25,
    co2OffsetKg: 0.18,
    prepSteps: ['Rinse empty container', 'Remove cap & compress'],
  );

  static const hdpeJug = ItemModel(
    id: 'i2',
    name: 'HDPE Milk Jug',
    category: 'Plastics & Polymers',
    material: 'HDPE (High-Density Polyethylene)',
    resinCode: '02',
    points: 30,
    co2OffsetKg: 0.25,
  );

  static const items = [petBottle, hdpeJug];

  static const greenHubCentral = DropOffPointModel(
    id: 'h1',
    name: 'Green Hub Central',
    address: '14 Oak Street, Metro Eco District',
    distanceKm: 2.5,
    rating: 4.9,
    reviewsCount: 128,
    openUntil: '7:00 PM',
    acceptedMaterials: ['Plastic', 'Glass', 'Paper', 'Electronics'],
    lat: 37.7749,
    lng: -122.4194,
    bonusPoints: 180,
  );

  static const eastRiverEcoPoint = DropOffPointModel(
    id: 'h2',
    name: 'East River Eco-Point',
    address: '88 Waterway Blvd',
    distanceKm: 3.8,
    rating: 4.6,
    reviewsCount: 64,
    openUntil: '24/7',
    is24h: true,
    acceptedMaterials: ['Plastic', 'Metal'],
    lat: 37.7849,
    lng: -122.4094,
    bonusPoints: 15,
  );

  static const hubs = [greenHubCentral, eastRiverEcoPoint];
}
