// lib/dto/answer-session.dart

/* ---------------- Enums & helpers ---------------- */

enum Gender { lakiLaki, perempuan, unknown }

Gender _genderFromString(String? s) {
  switch ((s ?? '').toUpperCase()) {
    case 'LAKI_LAKI':
    case 'LAKI-LAKI':
      return Gender.lakiLaki;
    case 'PEREMPUAN':
      return Gender.perempuan;
    default:
      return Gender.unknown;
  }
}

String _genderToString(Gender g) {
  switch (g) {
    case Gender.lakiLaki:
      return 'LAKI_LAKI';
    case Gender.perempuan:
      return 'PEREMPUAN';
    case Gender.unknown:
    default:
      return 'UNKNOWN';
  }
}

/* ---------------- CREATE payloads (client -> server) ---------------- */

class AnswerCreateItem {
  final String questionId;
  final String selectedOptionId;

  const AnswerCreateItem({
    required this.questionId,
    required this.selectedOptionId,
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'selectedOptionId': selectedOptionId,
  };
}

class AnswerSessionCreateDTO {
  final String pasienId;
  final String userId; // kirim sebagai 'user_id' ke backend
  final String? startedAt;
  final String? submittedAt;
  final String? summary;
  final int? percentage;
  final List<AnswerCreateItem>? answers;

  const AnswerSessionCreateDTO({
    required this.pasienId,
    required this.userId,
    this.startedAt,
    this.submittedAt,
    this.summary,
    this.percentage,
    this.answers,
  });

  Map<String, dynamic> toJson() => {
    'pasienId': pasienId,
    'user_id': userId, // <- key sesuai schema backend
    if (startedAt != null) 'startedAt': startedAt,
    if (submittedAt != null) 'submittedAt': submittedAt,
    if (summary != null) 'summary': summary,
    if (percentage != null) 'percentage': percentage,
    if (answers != null && answers!.isNotEmpty)
      // Prisma nested create expects: { create: [...] }
      'answers': {'create': answers!.map((e) => e.toJson()).toList()},
  };
}

/* ---------------- READ models (server -> client) ---------------- */

class QuestionRefDTO {
  final String id;
  final String question;
  final String? createdAt;
  final String? updatedAt;

  const QuestionRefDTO({
    required this.id,
    required this.question,
    this.createdAt,
    this.updatedAt,
  });

  factory QuestionRefDTO.fromJson(Map<String, dynamic> json) => QuestionRefDTO(
    id: json['id'] as String,
    question: json['question'] as String,
    createdAt: json['createdAt'] as String?,
    updatedAt: json['updatedAt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    if (createdAt != null) 'createdAt': createdAt,
    if (updatedAt != null) 'updatedAt': updatedAt,
  };
}

class AnswerDTO {
  final String id;
  final String sessionId;
  final String questionId;
  final String selectedOptionId;
  final QuestionRefDTO? question; // bisa null jika tidak di-include

  const AnswerDTO({
    required this.id,
    required this.sessionId,
    required this.questionId,
    required this.selectedOptionId,
    this.question,
  });

  factory AnswerDTO.fromJson(Map<String, dynamic> json) => AnswerDTO(
    id: json['id'] as String,
    sessionId: json['sessionId'] as String,
    questionId: json['questionId'] as String,
    selectedOptionId: json['selectedOptionId'] as String,
    question: (json['question'] is Map)
        ? QuestionRefDTO.fromJson(
            Map<String, dynamic>.from(json['question'] as Map),
          )
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'sessionId': sessionId,
    'questionId': questionId,
    'selectedOptionId': selectedOptionId,
    if (question != null) 'question': question!.toJson(),
  };
}

class PasienMiniDTO {
  final String id;
  final String name;
  final Gender gender;
  final String address;
  final String phone;
  final bool siapMerencanakanKehamilan;
  final int rencanaDalamBerapaBulan;
  final String? createdAt;
  final String? updatedAt;

  const PasienMiniDTO({
    required this.id,
    required this.name,
    required this.gender,
    required this.address,
    required this.phone,
    required this.siapMerencanakanKehamilan,
    required this.rencanaDalamBerapaBulan,
    this.createdAt,
    this.updatedAt,
  });

  factory PasienMiniDTO.fromJson(Map<String, dynamic> json) => PasienMiniDTO(
    id: json['id'] as String,
    name: json['name'] as String,
    gender: _genderFromString(json['gender'] as String?),
    address: json['address'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    siapMerencanakanKehamilan:
        (json['siapMerencanakanKehamilan'] as bool?) ?? false,
    rencanaDalamBerapaBulan:
        (json['rencanaDalamBerapaBulan'] as num?)?.toInt() ?? 0,
    createdAt: json['createdAt'] as String?,
    updatedAt: json['updatedAt'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'gender': _genderToString(gender),
    'address': address,
    'phone': phone,
    'siapMerencanakanKehamilan': siapMerencanakanKehamilan,
    'rencanaDalamBerapaBulan': rencanaDalamBerapaBulan,
    if (createdAt != null) 'createdAt': createdAt,
    if (updatedAt != null) 'updatedAt': updatedAt,
  };
}

class AnswerSessionDTO {
  final String id;
  final String pasienId;
  final String userId; // server kirim 'user_id'
  final String startedAt;
  final String? submittedAt;
  final String? summary;
  final int? percentage;

  final List<AnswerDTO> answers; // bisa kosong
  final PasienMiniDTO? pasien; // optional include

  const AnswerSessionDTO({
    required this.id,
    required this.pasienId,
    required this.userId,
    required this.startedAt,
    this.submittedAt,
    this.summary,
    this.percentage,
    this.answers = const <AnswerDTO>[],
    this.pasien,
  });

  factory AnswerSessionDTO.fromJson(Map<String, dynamic> json) {
    final ans = <AnswerDTO>[];
    final rawAnswers = json['answers'];
    if (rawAnswers is List) {
      for (final e in rawAnswers) {
        if (e is Map) {
          ans.add(AnswerDTO.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    return AnswerSessionDTO(
      id: json['id'] as String,
      pasienId: json['pasienId'] as String,
      userId: (json['user_id'] ?? json['userId']) as String,
      startedAt: json['startedAt'] as String,
      submittedAt: json['submittedAt'] as String?,
      summary: json['summary'] as String?,
      percentage: (json['percentage'] as num?)?.toInt(),
      answers: ans,
      pasien: (json['pasien'] is Map)
          ? PasienMiniDTO.fromJson(Map<String, dynamic>.from(json['pasien']))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'pasienId': pasienId,
    'user_id': userId,
    'startedAt': startedAt,
    'submittedAt': submittedAt,
    'summary': summary,
    'percentage': percentage,
    'answers': answers.map((e) => e.toJson()).toList(),
    if (pasien != null) 'pasien': pasien!.toJson(),
  };
}
