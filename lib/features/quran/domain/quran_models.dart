class Surah {
  const Surah({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.ayahCount,
    required this.revelationPlace,
  });

  final int id;
  final String nameAr;
  final String nameEn;
  final int ayahCount;
  final String revelationPlace;

  factory Surah.fromMap(Map<String, Object?> map) => Surah(
        id: map['id'] as int,
        nameAr: map['name_ar'] as String,
        nameEn: map['name_en'] as String,
        ayahCount: map['ayah_count'] as int,
        revelationPlace: map['revelation_place'] as String,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name_ar': nameAr,
        'name_en': nameEn,
        'ayah_count': ayahCount,
        'revelation_place': revelationPlace,
      };
}

class Ayah {
  const Ayah({
    this.id,
    required this.surahId,
    required this.ayahNumber,
    required this.textAr,
    this.page,
    this.juz,
  });

  final int? id;
  final int surahId;
  final int ayahNumber;
  final String textAr;
  final int? page;
  final int? juz;

  factory Ayah.fromMap(Map<String, Object?> map) => Ayah(
        id: map['id'] as int?,
        surahId: map['surah_id'] as int,
        ayahNumber: map['ayah_number'] as int,
        textAr: map['text_ar'] as String,
        page: map['page'] as int?,
        juz: map['juz'] as int?,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'surah_id': surahId,
        'ayah_number': ayahNumber,
        'text_ar': textAr,
        'page': page,
        'juz': juz,
      };

  String get reference => 'آية $ayahNumber';
}

class LastRead {
  const LastRead({required this.surahId, required this.ayahNumber, required this.updatedAt});

  final int surahId;
  final int ayahNumber;
  final DateTime updatedAt;

  factory LastRead.fromMap(Map<String, Object?> map) => LastRead(
        surahId: map['surah_id'] as int,
        ayahNumber: map['ayah_number'] as int,
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
}
