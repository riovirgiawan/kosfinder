import 'package:flutter/foundation.dart';
import '../../data/models/kos_model.dart';
import '../../data/repositories/kos_repository.dart';

enum KosState {
  initial,
  loading,
  loaded,
  error,
}

class KosProvider extends ChangeNotifier {
  final KosRepository repository;

  KosProvider({required this.repository});

  KosState _state = KosState.initial;
  List<KosModel> _kosList = [];
  String? _errorMessage;
  String _searchQuery = '';

  KosState get state => _state;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  bool get isLoading => _state == KosState.loading;
  bool get isEmpty => _state == KosState.loaded && _kosList.isEmpty;
  bool get hasData => _state == KosState.loaded && _kosList.isNotEmpty;
  bool get hasError => _state == KosState.error;

  /// Mengembalikan daftar kos setelah diterapkan filter pencarian nama atau lokasi (case-insensitive)
  List<KosModel> get kosList {
    if (_searchQuery.trim().isEmpty) {
      return _kosList;
    }
    final query = _searchQuery.toLowerCase().trim();
    return _kosList.where((kos) {
      final matchesName = kos.name.toLowerCase().contains(query);
      final matchesLocation = kos.location.toLowerCase().contains(query);
      return matchesName || matchesLocation;
    }).toList();
  }

  /// Mengecek apakah hasil pencarian kosong meskipun katalog memiliki data
  bool get isSearchResultEmpty =>
      hasData && _searchQuery.trim().isNotEmpty && kosList.isEmpty;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearchQuery() {
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> fetchKosList() async {
    _state = KosState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _kosList = await repository.getKosList();
      _state = KosState.loaded;
    } on KosRepositoryException catch (e) {
      _errorMessage = e.message;
      _state = KosState.error;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan tidak terduga: $e';
      _state = KosState.error;
    } finally {
      notifyListeners();
    }
  }
}
