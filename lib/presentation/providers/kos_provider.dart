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

  KosState get state => _state;
  List<KosModel> get kosList => _kosList;
  String? get errorMessage => _errorMessage;

  bool get isLoading => _state == KosState.loading;
  bool get isEmpty => _state == KosState.loaded && _kosList.isEmpty;
  bool get hasData => _state == KosState.loaded && _kosList.isNotEmpty;
  bool get hasError => _state == KosState.error;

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
