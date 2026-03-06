import 'package:edurank/features/academic/presentation/screens/student_profile.dart';
import 'package:edurank/features/academic/presentation/widgets/leaderboard_card.dart';
import 'package:edurank/features/academic/presentation/widgets/student_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/academics_providers.dart';
import '../../data/models/student_entity.dart';

class StudentScreen extends ConsumerWidget {
  final int subjectId;
  final String subjectName;

  const StudentScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,

        /// 🔹 APP BAR
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            subjectName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: "Students"),
              Tab(text: "Leaderboard"),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () => _showAddStudentDialog(context, ref),
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                label: const Text("Add", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),

        /// 🔹 BODY
        body: TabBarView(children: [_studentsTab(ref), _leaderboardTab(ref)]),
      ),
    );
  }

  Widget _studentsTab(WidgetRef ref) {
    final studentsAsync = ref.watch(filteredStudentsProvider(subjectId));

    return Column(
      children: [
        /// 🔍 SEARCH BAR
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              onChanged: (value) {
                ref.read(studentSearchQueryProvider.notifier).state = value;
              },
              decoration: const InputDecoration(
                hintText: "Search by name or registration...",
                hintStyle: TextStyle(color: AppColors.textSecondary),
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
                border: InputBorder.none,
              ),
            ),
          ),
        ),

        /// STUDENT LIST
        Expanded(
          child: studentsAsync.when(
            data: (students) {
              if (students.isEmpty) {
                return const Center(child: Text("No Students Found"));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: students.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final student = students[index];
                  return StudentCard(
                    student: student,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StudentProfile(
                          subjectId: subjectId,
                          studentId: student.id,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
          ),
        ),
      ],
    );
  }

  Widget _leaderboardTab(WidgetRef ref) {
    final studentsAsync = ref.watch(studentsStreamProvider(subjectId));

    return studentsAsync.when(
      data: (students) {
        if (students.isEmpty) {
          return const Center(child: Text("No Data"));
        }

        final sorted = [...students]
          ..sort((a, b) => b.points.compareTo(a.points));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sorted.length,
          itemBuilder: (context, index) {
            final student = sorted[index];
            return LeaderboardCard(
              index: index,
              student: student,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StudentProfile(
                    subjectId: subjectId,
                    studentId: student.id,
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
    );
  }

  void _showAddStudentDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final regController = TextEditingController();
    final pointsController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Student"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: regController,
              decoration: const InputDecoration(labelText: "Registration"),
            ),
            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Points"),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(academicsRepositoryProvider)
                  .addStudent(
                    nameController.text.trim(),
                    regController.text.trim(),
                    int.tryParse(pointsController.text) ?? 0,
                    subjectId,
                  );

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}
