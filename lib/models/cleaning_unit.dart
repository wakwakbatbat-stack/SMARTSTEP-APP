/// يطابق استجابة GET /api/cleaning/units فعليًا (تم التأكد منها على السيرفر الحقيقي).
class CleaningUnit {
  final int id;
  final String unitNumber;
  final String? buildingName;
  final DateTime? cleaningStartDate;
  final int hoursSinceCleaning;
  final bool isDelayed;
  final int photosCount;
  final int requiredPhotos;
  final String? claimedBy;

  CleaningUnit({
    required this.id,
    required this.unitNumber,
    this.buildingName,
    this.cleaningStartDate,
    required this.hoursSinceCleaning,
    required this.isDelayed,
    required this.photosCount,
    required this.requiredPhotos,
    this.claimedBy,
  });

  factory CleaningUnit.fromJson(Map<String, dynamic> json) {
    final building = json['building'] as Map?;
    return CleaningUnit(
      id: json['id'] as int,
      unitNumber: json['unit_number']?.toString() ?? '—',
      buildingName: building?['name']?.toString(),
      cleaningStartDate: DateTime.tryParse(json['cleaning_start_date']?.toString() ?? ''),
      hoursSinceCleaning: (json['hours_since_cleaning'] as num?)?.toInt() ?? 0,
      isDelayed: json['is_delayed'] == true,
      photosCount: (json['photos_count'] as num?)?.toInt() ?? 0,
      requiredPhotos: (json['required_photos'] as num?)?.toInt() ?? 0,
      claimedBy: json['claimed_by']?.toString(),
    );
  }

  bool get photosComplete => photosCount >= requiredPhotos;
}
