import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/data/models/kos_model.dart';
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:kosfinder/presentation/providers/kos_provider.dart';
import 'package:kosfinder/presentation/screens/about/about_screen.dart';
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
}

void main() {
  final sampleKos = KosModel(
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
      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos];

      await tester.pumpWidget(createHomeScreenWithProvider(repository: fakeRepo));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Jl. Udayana No. 11'), findsOneWidget);
      expect(find.text('WiFi, AC, Kasur'), findsOneWidget);
      expect(find.text('Rp850.000 / bulan'), findsOneWidget);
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
      fakeRepo.mockResult = [sampleKos];

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Kos Sejahtera Singaraja'), findsOneWidget);
      expect(find.text('Gagal Memuat Data'), findsNothing);
    });

    testWidgets('Navigasi ke AboutScreen dan verifikasi informasi pengembang', (tester) async {
      final fakeRepo = FakeKosRepository()..mockResult = [sampleKos];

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
