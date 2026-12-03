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
}
