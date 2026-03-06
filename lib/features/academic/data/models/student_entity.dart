import 'package:objectbox/objectbox.dart';
import 'subject_entity.dart';

@Entity()
class Student {
  @Id()
  int id;

  String registrationId;
  String name;
  int points;

  final subject = ToOne<Subject>();

  Student({
    this.id = 0,
    required this.name,
    required this.points,
    required this.registrationId,
  });
}
