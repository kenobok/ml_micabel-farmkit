import 'package:hive/hive.dart';

part 'saved_crop.g.dart';

@HiveType(typeId: 1)
class SavedCrop extends HiveObject {
  @HiveField(0)
  String cropId;

  @HiveField(1)
  String region;

  @HiveField(2)
  int plantingMonth; // 1–12

  @HiveField(3)
  int plantingYear;

  @HiveField(4)
  DateTime savedAt;

  SavedCrop({
    required this.cropId,
    required this.region,
    required this.plantingMonth,
    required this.plantingYear,
    required this.savedAt,
  });

  /// Returns the estimated planting date (1st of chosen month/year).
  DateTime get plantingDate => DateTime(plantingYear, plantingMonth, 1);
}
