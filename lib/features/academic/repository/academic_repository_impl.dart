import 'package:edurank/features/academic/data/datasource/academic_local_datasource.dart';
import 'package:edurank/features/academic/data/models/section_entity.dart';
import 'package:edurank/features/academic/data/models/student_entity.dart';
import 'package:edurank/features/academic/data/models/subject_entity.dart';
import 'package:edurank/features/academic/repository/academic_repository.dart';

class AcademicsRepositoryImpl implements AcademicRepository {
  final AcademicsLocalDataSource local;

  AcademicsRepositoryImpl(this.local);

  @override
  Stream<List<Section>> watchSections() => local.watchSections();

  @override
  Future<void> addSection(String name, String teacher) =>
      local.addSection(name, teacher);

  @override
  Future<void> updateSection(int id, String name, String teacher) =>
      local.updateSection(id, name, teacher);

  @override
  Future<void> deleteSection(int id) => local.deleteSection(id);

  @override
  Future<void> deleteAllSections() => local.deleteAllSections();

  @override
  Section? getSectionById(int id) => local.getSectionById(id);

  @override
  List<Section> getAllSections() => local.getAllSections();

  @override
  List<Section> searchSections(String queryText) =>
      local.searchSections(queryText);

  @override
  Future<int> addSubject(String name, int sectionId) =>
      local.addSubject(name, sectionId);

  @override
  Future<void> updateSubject(int id, String name) =>
      local.updateSubject(id, name);

  @override
  Future<void> deleteSubject(int id) => local.deleteSubject(id);

  @override
  Stream<List<Subject>> watchSubjectsBySection(int sectionId) =>
      local.watchSubjectsBySection(sectionId);

  @override
  Future<int> addStudent(
    String name,
    String registrationId,
    int points,
    int subjectId,
  ) => local.addStudent(name, registrationId, points, subjectId);

  @override
  Future<void> updateStudent(
    int id,
    String name,
    String registrationId,
    int points,
  ) => local.updateStudent(id, name, registrationId, points);

  @override
  Future<void> deleteStudent(int id) => local.deleteStudent(id);

  @override
  Future<void> deleteAllStudentsBySubject(int subjectId) =>
      local.deleteAllStudentsBySubject(subjectId);

  @override
  Stream<List<Student>> watchStudentsBySubject(int subjectId) =>
      local.watchStudentsBySubject(subjectId);

  @override
  List<Student> getStudentsBySubject(int subjectId) =>
      local.getStudentsBySubject(subjectId);
  @override
  List<Subject> getSubjectsBySection(int sectionId) {
    return local.getSubjectsBySection(sectionId);
  }

  Stream<List<Student>> watchAllStudents() {
    return local.watchAllStudents();
  }

  @override
  Stream<List<Subject>> watchAllSubjects() {
    return local.watchAllSubjects();
  }
}
