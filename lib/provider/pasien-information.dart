// pasien_information_provider.dart
import 'package:flutter/foundation.dart';
import 'package:pranikah/dto/pasien-information.dart';
import 'package:pranikah/services/api_service.dart';

class PasienInformationProvider extends ChangeNotifier {
  PasienInformationProvider({ApiService? api})
    : apiService = api ?? ApiService();

  final ApiService apiService;

  bool isLoading = false;
  final List<PatientInfoDTO> _items = [];
  List<PatientInfoDTO> get items => List.unmodifiable(_items);

  PatientInfoDTO? lastCreated;

  /// Create patient info menggunakan DTO & enum Gender.
  /// Body yang dikirim hanya field input (tanpa id & timestamp).
  Future<PatientInfoDTO> createPatientInfo({
    required String name,
    required Gender gender,
    required String address,
    required String phone,
    required bool siapMerencanakanKehamilan,
    required int rencanaDalamBerapaBulan,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      // siapkan body sesuai format API
      final Map<String, dynamic> body = {
        'name': name,
        'gender': gender.apiValue, // "LAKI_LAKI" / "PEREMPUAN"
        'address': address,
        'phone': phone,
        'siapMerencanakanKehamilan': siapMerencanakanKehamilan,
        'rencanaDalamBerapaBulan': rencanaDalamBerapaBulan,
      };

      // POST ke endpoint kamu (ubah bila berbeda)
      final res = await apiService.postData('pasien-information', body);

      // parse result -> PatientInfoDTO
      final dto = PatientInfoDTO.fromMap(
        Map<String, dynamic>.from(res['result']),
      );

      // simpan ke cache lokal provider
      final i = _items.indexWhere((x) => x.id == dto.id);
      if (i >= 0) {
        _items[i] = dto;
      } else {
        _items.add(dto);
      }
      lastCreated = dto;

      notifyListeners();
      return dto;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// (Opsional) ambil by id bila diperlukan
  Future<PatientInfoDTO> getById(String id) async {
    isLoading = true;
    notifyListeners();
    try {
      final res = await apiService.fetchData('patient-info/$id');
      final dto = PatientInfoDTO.fromMap(
        Map<String, dynamic>.from(res['result']),
      );
      final i = _items.indexWhere((x) => x.id == dto.id);
      if (i >= 0) {
        _items[i] = dto;
      } else {
        _items.add(dto);
      }
      return dto;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
