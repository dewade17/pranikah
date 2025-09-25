import 'package:flutter/foundation.dart';

class ScreeningFormProvider extends ChangeNotifier {
  // ========= Step 1 =========
  DateTime? _birthDate;

  DateTime? get birthDate => _birthDate;
  void setBirthDate(DateTime? d) {
    _birthDate = d;
    notifyListeners();
  }

  // ========= Step 2 =========
  String? _fullName;
  String? _gender; // 'Laki-laki' / 'Perempuan'
  String? _address;
  String? _phone;
  String? _readyPlan; // 'Ya' / 'Tidak'
  String? _planTimeline; // contoh '3–6 bulan'

  String? get fullName => _fullName;
  String? get gender => _gender;
  String? get address => _address;
  String? get phone => _phone;
  String? get readyPlan => _readyPlan;
  String? get planTimeline => _planTimeline;

  void setStep2Data({
    String? fullName,
    String? gender,
    String? address,
    String? phone,
    String? readyPlan,
    String? planTimeline,
    bool notify = true,
  }) {
    _fullName = fullName ?? _fullName;
    _gender = gender ?? _gender;
    _address = address ?? _address;
    _phone = phone ?? _phone;
    _readyPlan = readyPlan ?? _readyPlan;
    _planTimeline = planTimeline ?? _planTimeline;
    if (notify) notifyListeners();
  }

  /// (opsional) hapus semua data
  void reset() {
    _birthDate = null;
    _fullName = _gender = _address = _phone = _readyPlan = _planTimeline = null;
    notifyListeners();
  }

  /// Siap dipakai submit di Step 3
  Map<String, dynamic> toJson() {
    return {
      'birthDate': _birthDate?.toIso8601String(),
      'fullName': _fullName,
      'gender': _gender,
      'address': _address,
      'phone': _phone,
      'readyPlan': _readyPlan,
      'planTimeline': _planTimeline,
    };
  }
}
