import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/academics_providers.dart';
import '../../data/models/student_entity.dart';

class StudentProfile extends ConsumerWidget {
  final int subjectId;
  final int studentId;

  const StudentProfile({
    super.key,
    required this.subjectId,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentsStreamProvider(subjectId));

    return studentsAsync.when(
      data: (students) {
        if (students.isEmpty) {
          return const Scaffold(body: Center(child: Text("No Data")));
        }

        final sorted = [...students]
          ..sort((a, b) => b.points.compareTo(a.points));

        final student = sorted.firstWhere((s) => s.id == studentId);

        final rank = sorted.indexOf(student) + 1;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Student Profile",
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Column(
              children: [
                /// =========================
                /// PROFILE HEADER
                /// =========================
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: rank == 1
                          ? Colors.amber.withOpacity(0.15)
                          : AppColors.primary.withOpacity(0.1),
                      child: Text(
                        student.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: rank == 1
                              ? Colors.amber.shade700
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    if (rank == 1)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.amber,
                        ),
                        child: const Icon(
                          Icons.workspace_premium,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 18),

                Text(
                  student.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Reg: ${student.registrationId}",
                  style: const TextStyle(color: AppColors.textSecondary),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: rank == 1
                        ? Colors.amber.withOpacity(0.15)
                        : AppColors.primary.withOpacity(0.08),
                  ),
                  child: Text(
                    rank == 1 ? "🏆 Top Performer" : "Rank #$rank",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: rank == 1
                          ? Colors.amber.shade800
                          : AppColors.primary,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                /// =========================
                /// POINTS CARD
                /// =========================
                _pointsCard(ref, student, rank),

                const SizedBox(height: 40),

                /// =========================
                /// COMPARISON GRAPH
                /// =========================
                _comparisonGraph(student, sorted, rank),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text(e.toString()))),
    );
  }

  /// =========================
  /// POINTS CARD
  /// =========================
  Widget _pointsCard(WidgetRef ref, Student student, int rank) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: rank == 1 ? Colors.amber.withOpacity(0.5) : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          const Text(
            "Total Points",
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              "${student.points}",
              key: ValueKey(student.points),
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _circleButton(
                icon: Icons.remove,
                color: Colors.red,
                onTap: () async {
                  final newPoints = (student.points - 1).clamp(0, 999999);

                  await ref
                      .read(academicsRepositoryProvider)
                      .updateStudent(
                        student.id,
                        student.name,
                        student.registrationId,
                        newPoints,
                      );
                },
              ),
              const SizedBox(width: 30),
              _circleButton(
                icon: Icons.add,
                color: Colors.green,
                onTap: () async {
                  final newPoints = student.points + 1;

                  await ref
                      .read(academicsRepositoryProvider)
                      .updateStudent(
                        student.id,
                        student.name,
                        student.registrationId,
                        newPoints,
                      );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// =========================
  /// COMPARISON GRAPH
  /// =========================
  Widget _comparisonGraph(Student current, List<Student> students, int rank) {
    final maxPoints = students
        .map((e) => e.points)
        .reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Performance Comparison",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 16),

        ...students.map((student) {
          final percentage = maxPoints == 0 ? 0.0 : student.points / maxPoints;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: TextStyle(
                    fontWeight: student.id == current.id
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: percentage,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation(
                    student.id == current.id
                        ? (rank == 1 ? Colors.amber : AppColors.primary)
                        : Colors.grey.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _circleButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withOpacity(0.1),
        ),
        child: Icon(icon, color: color),
      ),
    );
  }
}
