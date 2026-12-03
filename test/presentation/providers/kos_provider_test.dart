import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/kos_provider.dart';

// Fake KosRepository untuk menguji KosProvider tanpa dependensi package mocking tambahan
class FakeKosRepository implements KosRepository {
  List<KosModel>? result;
  Exception? errorToThrow;
  int callCount = 0;

  @override
  Future<List<KosModel>> getKosList() async {
    callCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return result ?? [];
  }

  @override
  Future<List<KosModel>> getOwnerKosList(String ownerId) async {
    callCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return (result ?? []).where((kos) => kos.ownerId == ownerId).toList();
  }

  @override
  Future<KosModel> createKos({
    required String ownerId,
    required String name,
    String? description,
    required double pricePerMonth,
    required String location,
    required String facilities,
  }) async {
    callCount++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final now = DateTime.now();
    final created = KosModel(
      id: 'created-uuid-${(result?.length ?? 0) + 1}',
      ownerId: ownerId,
      name: name,
      description: description,
      pricePerMonth: pricePerMonth,
      location: location,
      facilities: facilities,
      createdAt: now,
      updatedAt: now,
    );
    result = [created, ...(result ?? [])];
    return created;
  }
}

void main() {
  group('KosProvider Unit Test', () {
    late FakeKosRepository fakeRepository;
    late KosProvider provider;

    final dummyKos1 = KosModel(
      id: 'uuid-1',
      ownerId: 'owner-1',
      name: 'Kos Bunga Melati',
      description: 'Bersih dan nyaman',
      pricePerMonth: 600000.0,
      location: 'Singaraja Pusat',
      facilities: 'WiFi, Kasur',
      createdAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
      updatedAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
    );

    final dummyKos2 = KosModel(
      id: 'uuid-2',
      ownerId: 'owner-2',
      name: 'Kos Mahasiswa Graha',
      description: 'Dekat kampus',
      pricePerMonth: 1200000.0,
      location: 'Banyuasri Singaraja',
      facilities: 'AC, WiFi',
      createdAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
      updatedAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
    );

    final dummyKos3 = KosModel(
      id: 'uuid-3',
      ownerId: 'owner-3',
      name: 'Kos Eksklusif Melati',
      description: 'Kamar mandi dalam',
      pricePerMonth: 2000000.0,
      location: 'Denpasar',
      facilities: 'AC, WiFi, Water Heater',
      createdAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
      updatedAt: DateTime.parse('2026-11-28T10:00:00.000Z'),
    );

    setUp(() {
      fakeRepository = FakeKosRepository();
      provider = KosProvider(repository: fakeRepository);
    });

    test('Initial state harus sesuai spesifikasi awal', () {
      expect(provider.state, KosState.initial);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, isFalse);
      expect(provider.hasData, isFalse);
      expect(provider.isEmpty, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.searchQuery, isEmpty);
      expect(provider.minPrice, isNull);
      expect(provider.maxPrice, isNull);
      expect(provider.isPriceFilterActive, isFalse);
    });

    test('Berhasil mengambil data kos (hasData)', () async {
      fakeRepository.result = [dummyKos1];

      final states = <KosState>[];
      provider.addListener(() {
        states.add(provider.state);
      });

      await provider.fetchKosList();

      expect(states, [KosState.loading, KosState.loaded]);
      expect(provider.state, KosState.loaded);
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Bunga Melati');
      expect(provider.hasData, isTrue);
      expect(provider.isEmpty, isFalse);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('Pencarian berdasarkan nama kos (case-insensitive)', () async {
      fakeRepository.result = [dummyKos1, dummyKos2];
      await provider.fetchKosList();

      provider.setSearchQuery('bunga');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Bunga Melati');

      provider.setSearchQuery('MELATI');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Bunga Melati');
    });

    test('Pencarian berdasarkan lokasi (case-insensitive)', () async {
      fakeRepository.result = [dummyKos1, dummyKos2];
      await provider.fetchKosList();

      provider.setSearchQuery('banyuasri');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Mahasiswa Graha');

      provider.setSearchQuery('Singaraja');
      expect(provider.kosList.length, 2);
    });

    test('Filter berdasarkan rentang harga (min & max)', () async {
      fakeRepository.result = [dummyKos1, dummyKos2, dummyKos3];
      await provider.fetchKosList();

      // Rentang Rp500.000 - Rp1.500.000 (hanya dummyKos1 & dummyKos2)
      provider.setPriceFilter(min: 500000, max: 1500000);
      expect(provider.isPriceFilterActive, isTrue);
      expect(provider.kosList.length, 2);
      expect(provider.kosList.map((k) => k.id), containsAll(['uuid-1', 'uuid-2']));

      // Rentang tanpa hasil (Rp3.000.000+)
      provider.setPriceFilter(min: 3000000);
      expect(provider.kosList, isEmpty);
      expect(provider.isFilterResultEmpty, isTrue);

      // Reset filter harga
      provider.clearPriceFilter();
      expect(provider.isPriceFilterActive, isFalse);
      expect(provider.kosList.length, 3);
    });

    test('Kombinasi pencarian teks dan filter rentang harga secara bersamaan', () async {
      fakeRepository.result = [dummyKos1, dummyKos2, dummyKos3];
      await provider.fetchKosList();

      // Cari "Melati" -> ada dummyKos1 (600rb) dan dummyKos3 (2jt)
      provider.setSearchQuery('Melati');
      expect(provider.kosList.length, 2);

      // Tambahkan filter harga max 1.000.000 -> hanya dummyKos1 yang lolos
      provider.setPriceFilter(max: 1000000);
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.id, 'uuid-1');

      // Reset semua filter
      provider.resetAllFilters();
      expect(provider.searchQuery, isEmpty);
      expect(provider.isPriceFilterActive, isFalse);
      expect(provider.kosList.length, 3);
    });

    test('Pencarian tanpa hasil dan pengosongan kata kunci', () async {
      fakeRepository.result = [dummyKos1, dummyKos2];
      await provider.fetchKosList();

      provider.setSearchQuery('ZzzTidakAdaKos');
      expect(provider.kosList, isEmpty);
      expect(provider.isFilterResultEmpty, isTrue);

      provider.clearSearchQuery();
      expect(provider.kosList.length, 2);
      expect(provider.isFilterResultEmpty, isFalse);
    });

    test('Berhasil mengambil data tetapi katalog kosong (isEmpty)', () async {
      fakeRepository.result = [];

      final states = <KosState>[];
      provider.addListener(() {
        states.add(provider.state);
      });

      await provider.fetchKosList();

      expect(states, [KosState.loading, KosState.loaded]);
      expect(provider.state, KosState.loaded);
      expect(provider.kosList, isEmpty);
      expect(provider.isEmpty, isTrue);
      expect(provider.hasData, isFalse);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
    });

    test('Gagal mengambil data karena KosRepositoryException / Jaringan', () async {
      fakeRepository.errorToThrow = KosRepositoryException('Koneksi timeout');

      final states = <KosState>[];
      provider.addListener(() {
        states.add(provider.state);
      });

      await provider.fetchKosList();

      expect(states, [KosState.loading, KosState.error]);
      expect(provider.state, KosState.error);
      expect(provider.kosList, isEmpty);
      expect(provider.hasError, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, 'Koneksi timeout');
    });

    test('Gagal mengambil data karena exception umum', () async {
      fakeRepository.errorToThrow = Exception('Database unreachable');

      await provider.fetchKosList();

      expect(provider.state, KosState.error);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, contains('Database unreachable'));
    });
  });
}
