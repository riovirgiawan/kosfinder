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
      pricePerMonth: 750000.0,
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
      pricePerMonth: 900000.0,
      location: 'Banyuasri Singaraja',
      facilities: 'AC, WiFi',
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

      // Cari 'bunga' huruf kecil
      provider.setSearchQuery('bunga');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Bunga Melati');

      // Cari 'MELATI' huruf besar
      provider.setSearchQuery('MELATI');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Bunga Melati');
    });

    test('Pencarian berdasarkan lokasi (case-insensitive)', () async {
      fakeRepository.result = [dummyKos1, dummyKos2];
      await provider.fetchKosList();

      // Cari lokasi 'banyuasri'
      provider.setSearchQuery('banyuasri');
      expect(provider.kosList.length, 1);
      expect(provider.kosList.first.name, 'Kos Mahasiswa Graha');

      // Cari lokasi umum 'Singaraja' cocok untuk kedua kos
      provider.setSearchQuery('Singaraja');
      expect(provider.kosList.length, 2);
    });

    test('Pencarian tanpa hasil dan pengosongan kata kunci', () async {
      fakeRepository.result = [dummyKos1, dummyKos2];
      await provider.fetchKosList();

      // Kata kunci yang tidak cocok
      provider.setSearchQuery('ZzzTidakAdaKos');
      expect(provider.kosList, isEmpty);
      expect(provider.isSearchResultEmpty, isTrue);

      // Kosongkan pencarian
      provider.clearSearchQuery();
      expect(provider.kosList.length, 2);
      expect(provider.isSearchResultEmpty, isFalse);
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
