import 'package:edurank/features/academic/data/models/student_entity.dart';
import 'package:edurank/features/academic/data/models/subject_entity.dart';
import 'package:edurank/objectbox.g.dart';
import '../models/section_entity.dart';

class AcademicsLocalDataSource {
  final Store store;

  late final Box<Section> sectionBox;
  late final Box<Subject> subjectBox;
  late final Box<Student> studentBox;

  AcademicsLocalDataSource(this.store) {
    sectionBox = store.box<Section>();
    subjectBox = store.box<Subject>();
    studentBox = store.box<Student>();
  }

  // for subjects
  // ================= SUBJECT CRUD =================

  Future<int> addSubject(String name, int sectionId) async {
    final subject = Subject(name: name);

    subject.section.targetId = sectionId;

    return subjectBox.put(subject);
  }

  Future<void> updateSubject(int id, String name) async {
    final subject = subjectBox.get(id);
    if (subject == null) return;

    subject.name = name;

    subjectBox.put(subject);
  }

  Future<void> deleteSubject(int id) async {
    subjectBox.remove(id);
  }

  Stream<List<Subject>> watchSubjectsBySection(int sectionId) {
    return subjectBox
        .query(Subject_.section.equals(sectionId))
        .watch(triggerImmediately: true)
        .map((query) => query.find());
  }

  List<Subject> getSubjectsBySection(int sectionId) {
    final query = subjectBox.query(Subject_.section.equals(sectionId)).build();

    return query.find();
  }

  Future<int> addSection(String name, String teacher) async {
    final section = Section(name: name, teacherName: teacher);

    return sectionBox.put(section);
  }

  Section? getSectionById(int id) {
    return sectionBox.get(id);
  }

  List<Section> getAllSections() {
    return sectionBox.getAll();
  }

  Stream<List<Section>> watchSections() {
    final builder = sectionBox.query();
    final query = builder.build();

    return sectionBox
        .query()
        .watch(triggerImmediately: true)
        .map((query) => query.find());
  }

  Future<void> updateSection(int id, String name, String teacher) async {
    final section = sectionBox.get(id);

    if (section == null) return;

    section.name = name;
    section.teacherName = teacher;

    sectionBox.put(section);
  }

  Future<void> deleteSection(int id) async {
    sectionBox.remove(id);
  }

  Future<void> deleteAllSections() async {
    sectionBox.removeAll();
  }

  List<Section> searchSections(String queryText) {
    final query = sectionBox
        .query(
          Section_.name.contains(queryText, caseSensitive: false) |
              Section_.teacherName.contains(queryText, caseSensitive: false),
        )
        .order(Section_.name)
        .build();

    return query.find();
  }

  Future<void> addMultipleSections(List<Section> sections) async {
    store.runInTransaction(TxMode.write, () {
      sectionBox.putMany(sections);
    });
  }

  // for students

  Future<int> addStudent(
    String name,
    String registrationId,
    int points,
    int subjectId,
  ) async {
    final student = Student(
      name: name,
      registrationId: registrationId,
      points: points,
    );

    student.subject.targetId = subjectId;

    return studentBox.put(student);
  }

  Future<void> updateStudent(
    int id,
    String name,
    String registrationId,
    int points,
  ) async {
    final student = studentBox.get(id);
    if (student == null) return;

    student.name = name;
    student.registrationId = registrationId;
    student.points = points;

    studentBox.put(student);
  }

  Future<void> deleteStudent(int id) async {
    studentBox.remove(id);
  }

  Future<void> deleteAllStudentsBySubject(int subjectId) async {
    final query = studentBox.query(Student_.subject.equals(subjectId)).build();

    final students = query.find();
    final ids = students.map((e) => e.id).toList();

    studentBox.removeMany(ids);
  }

  Stream<List<Student>> watchStudentsBySubject(int subjectId) {
    return studentBox
        .query(Student_.subject.equals(subjectId))
        .order(Student_.name)
        .watch(triggerImmediately: true)
        .map((query) => query.find());
  }

  List<Student> getStudentsBySubject(int subjectId) {
    final query = studentBox.query(Student_.subject.equals(subjectId)).build();

    return query.find();
  }

  Stream<List<Student>> watchAllStudents() {
    return store
        .box<Student>()
        .query()
        .watch(triggerImmediately: true)
        .map((q) => q.find());
  }

  Stream<List<Subject>> watchAllSubjects() {
    return store
        .box<Subject>()
        .query()
        .watch(triggerImmediately: true)
        .map((query) => query.find());
  }
}
