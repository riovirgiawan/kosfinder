import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';

void main() {
  group('KosModel Unit Test', () {
    final now = DateTime.parse('2026-11-28T12:00:00.000Z');

    test('fromMap should construct KosModel correctly with all fields populated', () {
      final map = {
        'id': 'kos-uuid-1234',
        'owner_id': 'user-uuid-5678',
        'name': 'Kos Putri Melati',
        'description': 'Kos nyaman, bersih, dekat kampus',
        'price_per_month': 850000.0,
        'location': 'Jl. Singaraja No. 10',
        'facilities': 'WiFi, Kamar Mandi Dalam, Kasur, Lemari',
        'created_at': '2026-11-28T12:00:00.000Z',
        'updated_at': '2026-11-28T12:00:00.000Z',
      };

      final kos = KosModel.fromMap(map);

      expect(kos.id, 'kos-uuid-1234');
      expect(kos.ownerId, 'user-uuid-5678');
      expect(kos.name, 'Kos Putri Melati');
      expect(kos.description, 'Kos nyaman, bersih, dekat kampus');
      expect(kos.pricePerMonth, 850000.0);
      expect(kos.location, 'Jl. Singaraja No. 10');
      expect(kos.facilities, 'WiFi, Kamar Mandi Dalam, Kasur, Lemari');
      expect(kos.createdAt, now);
      expect(kos.updatedAt, now);
    });

    test('fromMap should handle nullable description and integer price_per_month', () {
      final map = {
        'id': 'kos-uuid-9999',
        'owner_id': 'user-uuid-8888',
        'name': 'Kos Mahasiswa Mandiri',
        'description': null,
        'price_per_month': 500000, // integer from JSON/numeric
        'location': 'Jl. Ahmad Yani No. 5',
        'facilities': 'Kamar Mandi Luar, Kasur',
        'created_at': '2026-11-28T12:00:00.000Z',
        'updated_at': '2026-11-28T12:00:00.000Z',
      };

      final kos = KosModel.fromMap(map);

      expect(kos.id, 'kos-uuid-9999');
      expect(kos.ownerId, 'user-uuid-8888');
      expect(kos.name, 'Kos Mahasiswa Mandiri');
      expect(kos.description, isNull);
      expect(kos.pricePerMonth, 500000.0);
      expect(kos.location, 'Jl. Ahmad Yani No. 5');
      expect(kos.facilities, 'Kamar Mandi Luar, Kasur');
      expect(kos.createdAt, now);
      expect(kos.updatedAt, now);
    });

    test('toMap should convert KosModel to valid Map', () {
      final kos = KosModel(
        id: 'kos-uuid-1234',
        ownerId: 'user-uuid-5678',
        name: 'Kos Putri Melati',
        description: 'Kos nyaman, bersih, dekat kampus',
        pricePerMonth: 850000.0,
        location: 'Jl. Singaraja No. 10',
        facilities: 'WiFi, Kamar Mandi Dalam, Kasur, Lemari',
        createdAt: now,
        updatedAt: now,
      );

      final map = kos.toMap();

      expect(map['id'], 'kos-uuid-1234');
      expect(map['owner_id'], 'user-uuid-5678');
      expect(map['name'], 'Kos Putri Melati');
      expect(map['description'], 'Kos nyaman, bersih, dekat kampus');
      expect(map['price_per_month'], 850000.0);
      expect(map['location'], 'Jl. Singaraja No. 10');
      expect(map['facilities'], 'WiFi, Kamar Mandi Dalam, Kasur, Lemari');
      expect(map['created_at'], '2026-11-28T12:00:00.000Z');
      expect(map['updated_at'], '2026-11-28T12:00:00.000Z');
    });

    test('toMap and fromMap should be reversible', () {
      final originalKos = KosModel(
        id: 'kos-1',
        ownerId: 'owner-1',
        name: 'Kos Reversible',
        description: null,
        pricePerMonth: 1200000.0,
        location: 'Denpasar',
        facilities: 'AC, WiFi',
        createdAt: now,
        updatedAt: now,
      );

      final map = originalKos.toMap();
      final reconstitutedKos = KosModel.fromMap(map);

      expect(reconstitutedKos, equals(originalKos));
    });
  });
}
