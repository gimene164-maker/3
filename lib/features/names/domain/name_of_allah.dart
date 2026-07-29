class NameOfAllah {
  const NameOfAllah({
    required this.id,
    required this.nameAr,
    required this.meaningAr,
    required this.explanationAr,
    required this.evidenceAr,
    required this.benefitsAr,
  });

  final int id;
  final String nameAr;
  final String meaningAr;
  final String explanationAr;
  final String evidenceAr;
  final String benefitsAr;

  factory NameOfAllah.fromMap(Map<String, Object?> map) => NameOfAllah(
        id: map['id'] as int,
        nameAr: map['name_ar'] as String,
        meaningAr: map['meaning_ar'] as String,
        explanationAr: map['explanation_ar'] as String,
        evidenceAr: map['evidence_ar'] as String,
        benefitsAr: map['benefits_ar'] as String,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name_ar': nameAr,
        'meaning_ar': meaningAr,
        'explanation_ar': explanationAr,
        'evidence_ar': evidenceAr,
        'benefits_ar': benefitsAr,
      };
}
