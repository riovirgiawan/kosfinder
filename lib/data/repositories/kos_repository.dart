import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kos_model.dart';

class KosRepositoryException implements Exception {
  final String message;
  final dynamic originalError;

  KosRepositoryException(this.message, [this.originalError]);

  @override
  String toString() => 'KosRepositoryException: $message';
}

class KosRepository {
  final SupabaseClient _client;

  KosRepository({required this._client});

  Future<List<KosModel>> getKosList() async {
    try {
      final response = await _client
          .from('kos')
          .select()
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => KosModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw KosRepositoryException('Gagal mengambil data katalog kos: $e', e);
    }
  }

  /// Mengambil daftar kos milik pemilik tertentu berdasarkan [ownerId].
  /// Memanfaatkan RLS Supabase: query ini hanya berhasil untuk baris
  /// di mana owner_id = auth.uid() (pemilik yang sedang login).
  Future<List<KosModel>> getOwnerKosList(String ownerId) async {
    try {
      final response = await _client
          .from('kos')
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((item) => KosModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw KosRepositoryException(
          'Gagal mengambil data kos pemilik: $e', e);
    }
  }

  /// Menambahkan data kos baru ke tabel `kos`.
  /// Nilai [ownerId] diambil dari pengguna yang sedang login dan
  /// dilindungi oleh RLS Supabase (`auth.uid() = owner_id`).
  Future<KosModel> createKos({
    required String ownerId,
    required String name,
    String? description,
    required double pricePerMonth,
    required String location,
    required String facilities,
  }) async {
    try {
      final trimmedDescription = description?.trim();
      final payload = <String, dynamic>{
        'owner_id': ownerId,
        'name': name.trim(),
        'description':
            (trimmedDescription == null || trimmedDescription.isEmpty)
                ? null
                : trimmedDescription,
        'price_per_month': pricePerMonth,
        'location': location.trim(),
        'facilities': facilities.trim(),
      };

      final response =
          await _client.from('kos').insert(payload).select().single();

      return KosModel.fromMap(response);
    } on PostgrestException catch (e) {
      throw KosRepositoryException(
        'Gagal menambahkan data kos: ${e.message}',
        e,
      );
    } catch (e) {
      throw KosRepositoryException('Gagal menambahkan data kos: $e', e);
    }
  }
}
