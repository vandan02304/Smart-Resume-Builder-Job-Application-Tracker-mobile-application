import 'package:uuid/uuid.dart';

class IdGenerator {
  static const _uuid = Uuid();

  static String generateId() {
    return _uuid.v4();
  }

  static String generateApplicationId(int counter) {
    final year = DateTime.now().year;
    final paddedCounter = counter.toString().padLeft(4, '0');
    return 'APP-$year-$paddedCounter';
  }

  static String generateResumeId() {
    return 'RES-${_uuid.v4().substring(0, 8).toUpperCase()}';
  }
}
