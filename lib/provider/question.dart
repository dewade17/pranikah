// lib/provider/question_provider.dart
import 'package:flutter/foundation.dart';
import 'package:pranikah/dto/question.dart';
import 'package:pranikah/services/api_service.dart';


class QuestionProvider extends ChangeNotifier {
  QuestionProvider({ApiService? api}) : apiService = api ?? ApiService();

  final ApiService apiService;

  bool _isLoading = false;
  String? _error;
  List<QuestionDTO> _items = <QuestionDTO>[];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<QuestionDTO> get items => List.unmodifiable(_items);

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  /// Ambil daftar pertanyaan skrining dari API.
  /// - [endpoint] default 'question' → sesuaikan dengan backend kamu
  Future<List<QuestionDTO>> fetchQuestions({
    String endpoint = 'question',
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final res = await apiService.fetchData(endpoint);
      final list = QuestionDTO.listFromJson(
        (res['result'] as List<dynamic>? ?? const []),
      );
      _items = list;
      notifyListeners();
      return _items;
    } catch (e) {
      _error = e.toString();
      _items = <QuestionDTO>[];
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Convenience: refresh ulang data
  Future<void> refresh({String endpoint = 'question'}) async {
    await fetchQuestions(endpoint: endpoint);
  }

  /// Cari Question tertentu dari cache
  QuestionDTO? findById(String id) {
    for (final q in _items) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Bersihkan state (opsional)
  void clear() {
    _items = <QuestionDTO>[];
    _error = null;
    notifyListeners();
  }
}
