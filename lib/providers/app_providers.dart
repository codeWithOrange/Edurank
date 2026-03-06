import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/objectbox.dart';
import '../main.dart';

final objectBoxProvider = Provider<ObjectBox>((ref) {
  return objectBox;
});
