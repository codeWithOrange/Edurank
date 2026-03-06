import 'package:edurank/features/academic/data/datasource/academic_local_datasource.dart';
import 'package:edurank/features/academic/data/models/student_entity.dart';
import 'package:edurank/features/academic/data/models/subject_entity.dart';
import 'package:edurank/features/academic/repository/academic_repository.dart';
import 'package:edurank/features/academic/repository/academic_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/app_providers.dart';
import '../data/models/section_entity.dart';
import 'package:rxdart/rxdart.dart' as rx;

/// 🔹 Local DataSource
final academicsLocalProvider = Provider<AcademicsLocalDataSource>((ref) {
  final store = ref.watch(objectBoxProvider).store;
  return AcademicsLocalDataSource(store);
});

/// 🔹 Repository
final academicsRepositoryProvider = Provider<AcademicRepository>((ref) {
  final local = ref.watch(academicsLocalProvider);
  return AcademicsRepositoryImpl(local);
});

final sectionsStreamProvider = StreamProvider<List<Section>>((ref) {
  final repo = ref.watch(academicsRepositoryProvider);
  return repo.watchSections();
});

final sectionSearchQueryProvider = StateProvider<String>((ref) => "");

final filteredSectionsProvider = Provider<AsyncValue<List<Section>>>((ref) {
  final sectionsAsync = ref.watch(sectionsStreamProvider);
  final query = ref.watch(sectionSearchQueryProvider);

  return sectionsAsync.whenData((sections) {
    if (query.isEmpty) return sections;

    final lowerQuery = query.toLowerCase();

    return sections.where((section) {
      return section.name.toLowerCase().contains(lowerQuery);
    }).toList();
  });
});

final subjectsStreamProvider = StreamProvider.family<List<Subject>, int>((
  ref,
  sectionId,
) {
  final repo = ref.watch(academicsRepositoryProvider);
  return repo.watchSubjectsBySection(sectionId);
});

final studentsStreamProvider = StreamProvider.family<List<Student>, int>((
  ref,
  subjectId,
) {
  final repo = ref.watch(academicsRepositoryProvider);
  return repo.watchStudentsBySubject(subjectId);
});
final studentSearchQueryProvider = StateProvider<String>((ref) => "");

final filteredStudentsProvider =
    Provider.family<AsyncValue<List<Student>>, int>((ref, subjectId) {
      final studentsAsync = ref.watch(studentsStreamProvider(subjectId));
      final query = ref.watch(studentSearchQueryProvider);

      return studentsAsync.whenData((students) {
        if (query.isEmpty) return students;

        final lower = query.toLowerCase();

        return students.where((student) {
          return student.name.toLowerCase().contains(lower) ||
              student.registrationId.toLowerCase().contains(lower);
        }).toList();
      });
    });

final subjectSearchQueryProvider = StateProvider.family<String, int>(
  (ref, sectionId) => "",
);

final filteredSubjectsProvider =
    Provider.family<AsyncValue<List<Subject>>, int>((ref, sectionId) {
      final subjectsAsync = ref.watch(subjectsStreamProvider(sectionId));

      final query = ref.watch(subjectSearchQueryProvider(sectionId));

      return subjectsAsync.whenData((subjects) {
        if (query.isEmpty) return subjects;

        return subjects.where((subject) {
          return subject.name.toLowerCase().contains(query.toLowerCase());
        }).toList();
      });
    });

final topPerformersProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final repo = ref.watch(academicsRepositoryProvider);

  final sectionsStream = repo.watchSections();
  final subjectsStream = repo.watchAllSubjects();
  final studentsStream = repo.watchAllStudents();

  return rx.Rx.combineLatest3(sectionsStream, subjectsStream, studentsStream, (
    List<Section> sections,
    List<Subject> subjects,
    List<Student> students,
  ) {
    final results = <Map<String, dynamic>>[];

    for (final section in sections) {
      final sectionSubjects = subjects.where(
        (s) => s.section.targetId == section.id,
      );

      for (final subject in sectionSubjects) {
        final subjectStudents = students
            .where((s) => s.subject.targetId == subject.id)
            .toList();

        if (subjectStudents.isEmpty) continue;

        subjectStudents.sort((a, b) => b.points.compareTo(a.points));

        results.add({
          "section": section.name,
          "subject": subject,
          "student": subjectStudents.first,
        });
      }
    }

    return results;
  });
});
