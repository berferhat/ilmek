/// Alışkanlık periyot türlerini tanımlar.
enum PeriodType {
  /// Saatlik tekrar (örn. "2 saatte bir su iç")
  hourly,

  /// Günlük tekrar (örn. "Her gün kitap oku")
  daily,

  /// Haftalık tekrar (örn. "Haftada 3 gün spor yap")
  weekly,
}

extension PeriodTypeExtension on PeriodType {
  String get label {
    switch (this) {
      case PeriodType.hourly:
        return 'Saatlik';
      case PeriodType.daily:
        return 'Günlük';
      case PeriodType.weekly:
        return 'Haftalık';
    }
  }

  String get description {
    switch (this) {
      case PeriodType.hourly:
        return 'Belirli saat aralıklarında';
      case PeriodType.daily:
        return 'Her gün';
      case PeriodType.weekly:
        return 'Haftada belirli günlerde';
    }
  }
}
