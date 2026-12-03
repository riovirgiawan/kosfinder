import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/kos_provider.dart';
import 'package:kosfinder/presentation/screens/about/about_screen.dart';
import 'package:kosfinder/presentation/screens/detail/detail_kos_screen.dart';
import 'package:kosfinder/presentation/screens/home/home_screen.dart';
import 'package:provider/provider.dart';

class FakeKosRepository implements KosRepository {
  List<KosModel>? mockResult;
  Exception? errorToThrow;
  int fetchCallCount = 0;
  Duration delay = Duration.zero;

  @override
  Future<List<KosModel>> getKosList() async {
    fetchCallCount++;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return mockResult ?? [];
  }

  @override
  Future<List<KosModel>> getOwnerKosList(String ownerId) async {
    fetchCallCount++;
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return (mockResult ?? [])
        .where((kos) => kos.ownerId == ownerId)
        .toList();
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
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    final now = DateTime.now();
    final created = KosModel(
      id: 'created-kos-${(mockResult?.length ?? 0) + 1}',
      ownerId: ownerId,
      name: name,
      description: description,
      pricePerMonth: pricePerMonth,
      location: location,
      facilities: facilities,
      createdAt: now,
      updatedAt: now,
    );
    mockResult = [created, ...(mockResult ?? [])];
    return created;
  }
}

void main() {
  final sampleKos1 = KosModel(
    id: 'k1',
    ownerId: 'o1',
    name: 'Kos Sejahtera Singaraja',
    description: 'Dekat Undiksha, nyaman',
    pricePerMonth: 850000.0,
    location: 'Jl. Udayana No. 11',
    facilities: 'WiFi, AC, Kasur',
    createdAt: DateTime.parse('2026-11-28T00:00:00.000Z'),
    updatedAt: DateTime.parse('2026-11-28T00:00:00.000Z'),
  );

  final sampleKos2 = KosModel(
    id: 'k2',
    ownerId: 'o2',
    name: 'Kos Mawar Indah',
    description: 'Lingkungan asri',
    pricePerMonth: 1500000.0,
    location: 'Banyuasri',
    facilities: 'Kamar Mandi Dalam',
    createdAt: DateTime.parse('2026-11-28T00:00:00.000Z'),
    updatedAt: DateTime.parse('2026-11-28T00:00:00.000Z'),
  );

  Widget createHomeScreenWithProvider({
    required FakeKosRepository repository,
  }) {
    return MultiProvider(
      providers: [
        Provider<KosRepository>.value(value: repository),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(repository: repository),
        ),
      ],
      child: const MaterialApp(
        home: HomeScreen(),
      ),
    );
  }

  group('HomeScreen & AboutScreen Widget Tests', () {
    testWidgets('Tampilan loading saat data sedang diambil', (tester) async {
      final fakeRepo = FakeKosRepository()..delay = const Duration(milliseconds: 500);
      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));

      // Trigger post-frame callback
      await tester.pump();

      // Periksa indikator loading saat asynchronous fetch sedang berjalan
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Selesaikan sisa timer agar test tidak menggantung
      await tester.pumpAndSettle();
    });

    testWidgets('Tampilan katalog saat data kos tersedia', (tester) async {
      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos1];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Jl. Udayana No. 11'), findsOneWidget);
      expect(find.text('WiFi, AC, Kasur'), findsOneWidget);
      expect(find.text('Rp850.000 / bulan'), findsOneWidget);
    });

    testWidgets('Pencarian kos berdasarkan nama dan lokasi di HomeScreen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos1, sampleKos2];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      // Pastikan kedua kos tampil awalnya
      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsOneWidget);

      // Cari berdasarkan nama "Mawar"
      await tester.enterText(find.byType(TextField), 'Mawar');
      await tester.pumpAndSettle();

      expect(find.text('Kos Mawar Indah'), findsOneWidget);
      expect(find.text('Kos Sejahtera Singaraja'), findsNothing);

      // Cari berdasarkan lokasi "Banyuasri"
      await tester.enterText(find.byType(TextField), 'Banyuasri');
      await tester.pumpAndSettle();

      expect(find.text('Kos Mawar Indah'), findsOneWidget);
      expect(find.text('Kos Sejahtera Singaraja'), findsNothing);

      // Cari kata kunci yang tidak ada hasil
      await tester.enterText(find.byType(TextField), 'Zzz123TidakAda');
      await tester.pumpAndSettle();

      expect(find.text('Tidak Ada Kos yang Cocok'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsNothing);

      // Bersihkan teks pencarian
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsOneWidget);
    });

    testWidgets('Filter harga via dialog dan integrasi dengan pencarian di HomeScreen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos1, sampleKos2];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      // Ketuk tombol filter harga di sebelah search bar
      await tester.tap(find.byTooltip('Filter Harga'));
      await tester.pumpAndSettle();

      expect(find.text('Filter Rentang Harga'), findsOneWidget);

      // Masukkan rentang harga max Rp1.000.000 (hanya sampleKos1 850rb yang lolos)
      final textFields = find.byType(TextField);
      // textFields index 0: SearchBar (latar belakang), index 1: minPrice, index 2: maxPrice
      await tester.enterText(textFields.at(2), '1000000');
      await tester.tap(find.text('Terapkan'));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsNothing);
      expect(find.byType(Chip), findsOneWidget);

      // Reset filter harga melalui tombol delete pada Chip
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Kos Mawar Indah'), findsOneWidget);
    });

    testWidgets('Navigasi dari kartu kos ke DetailKosScreen', (tester) async {
      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos1];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      // Ketuk kartu kos
      await tester.tap(find.text('Kos Sejahtera Singaraja'));
      await tester.pumpAndSettle();

      // Periksa halaman DetailKosScreen
      expect(find.byType(DetailKosScreen), findsOneWidget);
      expect(find.text('Dekat Undiksha, nyaman'), findsOneWidget);
      expect(find.text('WiFi, AC, Kasur'), findsOneWidget);

      // Tekan tombol back
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(DetailKosScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Tampilan kosong apabila belum ada data kos', (tester) async {
      final fakeRepo = FakeKosRepository()..mockResult = [];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      expect(find.text('Belum Ada Data Kos'), findsOneWidget);
      expect(find.text('Saat ini belum ada data kos yang terdaftar.'), findsOneWidget);
    });

    testWidgets('Tampilan error dan fungsi tombol "Coba Lagi"', (tester) async {
      final fakeRepo = FakeKosRepository()
        ..errorToThrow = KosRepositoryException('Koneksi terputus');

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      expect(find.text('Koneksi terputus'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      // Reset error dan sediakan data
      fakeRepo.errorToThrow = null;
      fakeRepo.mockResult = [sampleKos1];

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Gagal Memuat Data'), findsNothing);
    });

    testWidgets('Navigasi ke AboutScreen dan verifikasi informasi pengembang', (tester) async {
      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos1];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      // Tap ikon info di AppBar
      final infoButton = find.byIcon(Icons.info_outline);
      expect(infoButton, findsOneWidget);
      await tester.tap(infoButton);
      await tester.pumpAndSettle();

      // Verifikasi layar AboutScreen dan identitas pengembang
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('Gede Rio Virgiawan Saputra'), findsOneWidget);
      expect(find.text('2415051015'), findsOneWidget);
      expect(find.text('Pendidikan Teknik Informatika'), findsOneWidget);
      expect(find.text('Universitas Pendidikan Ganesha'), findsOneWidget);
    });
  });
}
