class Flashcard {
  const Flashcard({
    this.id,
    required this.question,
    required this.answer,
    required this.category,
    this.isKnown = false,
    this.createdAt,
  });

  final int? id;
  final String question;
  final String answer;
  final String category;
  final bool isKnown;
  final DateTime? createdAt;

  Flashcard copyWith({
    int? id,
    String? question,
    String? answer,
    String? category,
    bool? isKnown,
    DateTime? createdAt,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      category: category ?? this.category,
      isKnown: isKnown ?? this.isKnown,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'question': question,
        'answer': answer,
        'category': category,
        'is_known': isKnown ? 1 : 0,
        'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
      };

  factory Flashcard.fromMap(Map<String, Object?> map) => Flashcard(
        id: map['id'] as int?,
        question: map['question'] as String,
        answer: map['answer'] as String,
        category: map['category'] as String,
        isKnown: (map['is_known'] as int? ?? 0) == 1,
        createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
      );
}
