import 'package:objectbox/objectbox.dart';
import 'subject_entity.dart';

@Entity()
class Section {
  @Id()
  int id;

  String name;
  String teacherName;

  final subjects = ToMany<Subject>();

  Section({this.id = 0, required this.name, required this.teacherName});
}
