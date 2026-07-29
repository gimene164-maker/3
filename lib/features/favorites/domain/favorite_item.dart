/// The categories of content that can be favorited, per the spec:
/// Ayah, Hadith, Story, Tafsir, Audio, Name of Allah.
enum FavoriteType { ayah, hadith, story, tafsir, audio, name }

extension FavoriteTypeLabel on FavoriteType {
  String get labelAr {
    switch (this) {
      case FavoriteType.ayah:
        return 'آية';
      case FavoriteType.hadith:
        return 'حديث';
      case FavoriteType.story:
        return 'قصة';
      case FavoriteType.tafsir:
        return 'تفسير';
      case FavoriteType.audio:
        return 'تلاوة';
      case FavoriteType.name:
        return 'اسم من أسماء الله';
    }
  }

  static FavoriteType fromDbValue(String value) =>
      FavoriteType.values.firstWhere((e) => e.name == value);
}

class FavoriteItem {
  const FavoriteItem({
    this.id,
    required this.type,
    required this.itemId,
    required this.titleAr,
    this.snippetAr,
    required this.createdAt,
  });

  final int? id;
  final FavoriteType type;
  final String itemId;
  final String titleAr;
  final String? snippetAr;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'item_type': type.name,
        'item_id': itemId,
        'title_ar': titleAr,
        'snippet_ar': snippetAr,
        'created_at': createdAt.toIso8601String(),
      };

  factory FavoriteItem.fromMap(Map<String, Object?> map) => FavoriteItem(
        id: map['id'] as int?,
        type: FavoriteTypeLabel.fromDbValue(map['item_type'] as String),
        itemId: map['item_id'] as String,
        titleAr: map['title_ar'] as String,
        snippetAr: map['snippet_ar'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
