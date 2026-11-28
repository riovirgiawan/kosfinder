import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:kosfinder/data/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Implementasi `http.Client` palsu untuk menguji interaksi `SupabaseClient`
/// tanpa memerlukan library external tambahan seperti mockito atau mocktail.
class FakeHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;

  FakeHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}

void main() {
  group('KosRepository Direct Unit Tests', () {
    const supabaseUrl = 'https://fake-project.supabase.co';
    const supabaseAnonKey = 'fake-anon-key';

    test('getKosList berhasil mengambil dan memetakan data katalog kos', () async {
      final mockData = [
        {
          'id': 'kos-1',
          'owner_id': 'owner-1',
          'name': 'Kos Flamboyan',
          'description': 'Kos asri dan nyaman',
          'price_per_month': 850000,
          'location': 'Singaraja',
          'facilities': 'WiFi, Kasur',
          'created_at': '2026-11-28T10:00:00.000Z',
          'updated_at': '2026-11-28T10:00:00.000Z',
        }
      ];

      final fakeClient = FakeHttpClient((request) async {
        return http.Response(
          jsonEncode(mockData),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final supabaseClient = SupabaseClient(
        supabaseUrl,
        supabaseAnonKey,
        httpClient: fakeClient,
      );

      final repository = KosRepository(client: supabaseClient);
      final result = await repository.getKosList();

      expect(result.length, 1);
      expect(result.first.id, 'kos-1');
      expect(result.first.name, 'Kos Flamboyan');
      expect(result.first.pricePerMonth, 850000.0);
    });

    test('getKosList berhasil menangani respons data kosong ([])', () async {
      final fakeClient = FakeHttpClient((request) async {
        return http.Response(
          jsonEncode([]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final supabaseClient = SupabaseClient(
        supabaseUrl,
        supabaseAnonKey,
        httpClient: fakeClient,
      );

      final repository = KosRepository(client: supabaseClient);
      final result = await repository.getKosList();

      expect(result, isEmpty);
    });

    test('getKosList melempar KosRepositoryException saat query/server mengembalikan error HTTP', () async {
      final fakeClient = FakeHttpClient((request) async {
        return http.Response(
          jsonEncode({'message': 'Internal Server Error', 'code': '500'}),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final supabaseClient = SupabaseClient(
        supabaseUrl,
        supabaseAnonKey,
        httpClient: fakeClient,
      );

      final repository = KosRepository(client: supabaseClient);

      expect(
        () => repository.getKosList(),
        throwsA(isA<KosRepositoryException>()),
      );
    });

    test('getKosList melempar KosRepositoryException saat terjadi kegagalan koneksi/jaringan', () async {
      final fakeClient = FakeHttpClient((request) async {
        throw http.ClientException('Network is unreachable');
      });

      final supabaseClient = SupabaseClient(
        supabaseUrl,
        supabaseAnonKey,
        httpClient: fakeClient,
      );

      final repository = KosRepository(client: supabaseClient);

      expect(
        () => repository.getKosList(),
        throwsA(isA<KosRepositoryException>()),
      );
    });
  });
}
