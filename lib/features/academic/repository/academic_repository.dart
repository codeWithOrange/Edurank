import 'package:edurank/features/academic/data/models/section_entity.dart';
import 'package:edurank/features/academic/data/models/student_entity.dart';
import 'package:edurank/features/academic/data/models/subject_entity.dart';

abstract class AcademicRepository {
  Stream<List<Section>> watchSections();

  Future<void> addSection(String name, String teacher);

  Future<void> updateSection(int id, String name, String teacher);

  Future<void> deleteSection(int id);

  Future<void> deleteAllSections();

  Section? getSectionById(int id);

  List<Section> getAllSections();

  List<Section> searchSections(String queryText);

  Future<int> addSubject(String name, int sectionId);

  Future<void> updateSubject(int id, String name);

  Future<void> deleteSubject(int id);

  Stream<List<Subject>> watchSubjectsBySection(int sectionId);

  // for students
  Future<int> addStudent(
    String name,
    String registrationId,
    int points,
    int subjectId,
  );

  Future<void> updateStudent(
    int id,
    String name,
    String registrationId,
    int points,
  );

  Future<void> deleteStudent(int id);

  Future<void> deleteAllStudentsBySubject(int subjectId);

  Stream<List<Student>> watchStudentsBySubject(int subjectId);

  List<Student> getStudentsBySubject(int subjectId);
  List<Subject> getSubjectsBySection(int sectionId);
  Stream<List<Student>> watchAllStudents();
  Stream<List<Subject>> watchAllSubjects();
}
