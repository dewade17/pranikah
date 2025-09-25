class QuestionDTO {
  final String id;
  final String question;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<QuestionOptionDTO> options;

  const QuestionDTO({
    required this.id,
    required this.question,
    required this.createdAt,
    required this.updatedAt,
    required this.options,
  });

  /// Factory dari Map (camelCase seperti pada JSON kamu)
  factory QuestionDTO.fromJson(Map<String, dynamic> json) {
    return QuestionDTO(
      id: json['id'] as String,
      question: json['question'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      options: (json['options'] as List<dynamic>? ?? const [])
          .map(
            (e) =>
                QuestionOptionDTO.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'question': question,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'options': options.map((e) => e.toJson()).toList(),
  };

  QuestionDTO copyWith({
    String? id,
    String? question,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<QuestionOptionDTO>? options,
  }) {
    return QuestionDTO(
      id: id ?? this.id,
      question: question ?? this.question,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      options: options ?? this.options,
    );
  }

  /// Helper: parse List dari JSON `result` (array)
  static List<QuestionDTO> listFromJson(List<dynamic> jsonList) {
    return jsonList
        .map((e) => QuestionDTO.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

class QuestionOptionDTO {
  final String id;
  final String questionId;
  final String value;
  final DateTime createdAt;
  final DateTime updatedAt;

  const QuestionOptionDTO({
    required this.id,
    required this.questionId,
    required this.value,
    required this.createdAt,
    required this.updatedAt,
  });

  factory QuestionOptionDTO.fromJson(Map<String, dynamic> json) {
    return QuestionOptionDTO(
      id: json['id'] as String,
      questionId: json['questionId'] as String,
      value: json['value'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'questionId': questionId,
    'value': value,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  QuestionOptionDTO copyWith({
    String? id,
    String? questionId,
    String? value,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return QuestionOptionDTO(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// (Opsional) DTO untuk response wrapper { success, message, result: [...] }
class QuestionListResponseDTO {
  final bool success;
  final String message;
  final List<QuestionDTO> result;

  const QuestionListResponseDTO({
    required this.success,
    required this.message,
    required this.result,
  });

  factory QuestionListResponseDTO.fromJson(Map<String, dynamic> json) {
    return QuestionListResponseDTO(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      result: QuestionDTO.listFromJson(json['result'] as List<dynamic>? ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'result': result.map((e) => e.toJson()).toList(),
  };
}
