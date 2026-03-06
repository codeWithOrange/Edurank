import 'package:objectbox/objectbox.dart';
import 'section_entity.dart';
import 'student_entity.dart';

@Entity()
class Subject {
  @Id()
  int id;

  String name;

  final section = ToOne<Section>();
  final students = ToMany<Student>();

  Subject({this.id = 0, required this.name});
}
