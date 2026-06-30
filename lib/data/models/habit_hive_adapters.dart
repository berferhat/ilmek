import 'package:hive/hive.dart';
import 'period_type.dart';

/// Hive'ın [PeriodType] enum'ını serialize/deserialize edebilmesi için adapter.
/// TypeId: 1  (Habit → 0, PeriodType → 1)
class PeriodTypeAdapter extends TypeAdapter<PeriodType> {
  @override
  final int typeId = 1;

  @override
  PeriodType read(BinaryReader reader) {
    return PeriodType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, PeriodType obj) {
    writer.writeByte(obj.index);
  }
}
