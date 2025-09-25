import 'package:flutter/foundation.dart';
import 'package:pranikah/dto/answer-session.dart';
import 'package:pranikah/services/api_service.dart';

class AnswerSessionProvider extends ChangeNotifier {
  AnswerSessionProvider({ApiService? api}) : apiService = api ?? ApiService();

  final ApiService apiService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<AnswerSessionDTO> _items = <AnswerSessionDTO>[];
  List<AnswerSessionDTO> get items => List.unmodifiable(_items);

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  Future<AnswerSessionDTO> createSession(AnswerSessionCreateDTO payload) async {
    _setLoading(true);
    try {
      final body = payload.toJson();
      // Adjust the endpoint string if your backend differs.
      final res = await apiService.postData('answer-session', body);

      final dto = AnswerSessionDTO.fromJson(
        Map<String, dynamic>.from(res['result'] as Map),
      );

      // Upsert into local cache
      final idx = _items.indexWhere((s) => s.id == dto.id);
      if (idx >= 0) {
        _items[idx] = dto;
      } else {
        _items = [..._items, dto];
      }
      notifyListeners();
      return dto;
    } finally {
      _setLoading(false);
    }
  }

  /// Get sessions for a user using `userId` as a query parameter.
  ///
  /// Example request: GET /answer-session?userId=<id>
  Future<List<AnswerSessionDTO>> getSessionsByUser(String userId) async {
    _setLoading(true);
    try {
      final res = await apiService.fetchData('answer-session?userId=$userId');

      final listJson = (res['result'] as List?) ?? const [];
      final list = listJson
          .map(
            (e) =>
                AnswerSessionDTO.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();

      _items = list;
      notifyListeners();
      return list;
    } finally {
      _setLoading(false);
    }
  }

  /// Optional: clear local cache (e.g., on logout).
  void reset() {
    _items = <AnswerSessionDTO>[];
    notifyListeners();
  }
}
