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

  // --- State katalog publik (HomeScreen) ---
  KosState _state = KosState.initial;
  List<KosModel> _kosList = [];
  String? _errorMessage;
  String _searchQuery = '';
  double? _minPrice;
  double? _maxPrice;

  // --- State dashboard pemilik (OwnerDashboardScreen) ---
  KosState _ownerState = KosState.initial;
  List<KosModel> _ownerKosList = [];
  String? _ownerErrorMessage;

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

  // --- Getter state dashboard pemilik ---
  KosState get ownerState => _ownerState;
  List<KosModel> get ownerKosList => List.unmodifiable(_ownerKosList);
  String? get ownerErrorMessage => _ownerErrorMessage;
  bool get isOwnerLoading => _ownerState == KosState.loading;
  bool get isOwnerEmpty =>
      _ownerState == KosState.loaded && _ownerKosList.isEmpty;
  bool get hasOwnerData =>
      _ownerState == KosState.loaded && _ownerKosList.isNotEmpty;
  bool get ownerHasError => _ownerState == KosState.error;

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

  Future<void> fetchOwnerKosList(String ownerId) async {
    if (ownerId.trim().isEmpty) {
      _ownerKosList = [];
      _ownerErrorMessage =
          'Identitas pemilik tidak valid. Silakan login kembali.';
      _ownerState = KosState.error;
      notifyListeners();
      return;
    }

    _ownerState = KosState.loading;
    _ownerErrorMessage = null;
    notifyListeners();

    try {
      _ownerKosList = await repository.getOwnerKosList(ownerId);
      _ownerState = KosState.loaded;
    } on KosRepositoryException catch (e) {
      _ownerErrorMessage = e.message;
      _ownerState = KosState.error;
    } catch (e) {
      _ownerErrorMessage = 'Terjadi kesalahan tidak terduga: $e';
      _ownerState = KosState.error;
    } finally {
      notifyListeners();
    }
  }

  void clearOwnerKosList() {
    _ownerState = KosState.initial;
    _ownerKosList = [];
    _ownerErrorMessage = null;
    notifyListeners();
  }
}
