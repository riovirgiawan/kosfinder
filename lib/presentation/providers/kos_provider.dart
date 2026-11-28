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
  double? _minPrice;
  double? _maxPrice;

  KosState get state => _state;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;

  bool get isLoading => _state == KosState.loading;
  bool get isEmpty => _state == KosState.loaded && _kosList.isEmpty;
  bool get hasData => _state == KosState.loaded && _kosList.isNotEmpty;
  bool get hasError => _state == KosState.error;
  bool get isPriceFilterActive => _minPrice != null || _maxPrice != null;

  /// Mengembalikan daftar kos setelah diterapkan filter pencarian nama/lokasi (case-insensitive)
  /// dan rentang harga (minPrice & maxPrice) secara in-memory
  List<KosModel> get kosList {
    return _kosList.where((kos) {
      // 1. Filter pencarian
      final query = _searchQuery.toLowerCase().trim();
      final matchesSearch = query.isEmpty ||
          kos.name.toLowerCase().contains(query) ||
          kos.location.toLowerCase().contains(query);

      // 2. Filter rentang harga
      final matchesMin = _minPrice == null || kos.pricePerMonth >= _minPrice!;
      final matchesMax = _maxPrice == null || kos.pricePerMonth <= _maxPrice!;

      return matchesSearch && matchesMin && matchesMax;
    }).toList();
  }

  /// Mengecek apakah hasil filter/pencarian kosong meskipun katalog aslinya memiliki data
  bool get isFilterResultEmpty =>
      hasData &&
      (_searchQuery.trim().isNotEmpty || isPriceFilterActive) &&
      kosList.isEmpty;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearchQuery() {
    _searchQuery = '';
    notifyListeners();
  }

  void setPriceFilter({double? min, double? max}) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void clearPriceFilter() {
    _minPrice = null;
    _maxPrice = null;
    notifyListeners();
  }

  void resetAllFilters() {
    _searchQuery = '';
    _minPrice = null;
    _maxPrice = null;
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
