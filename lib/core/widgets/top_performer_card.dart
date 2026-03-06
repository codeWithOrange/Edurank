import 'package:edurank/core/theme/app_colors.dart';
import 'package:edurank/features/academic/data/models/student_entity.dart';
import 'package:edurank/features/academic/data/models/subject_entity.dart';
import 'package:edurank/features/academic/presentation/screens/student_profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TopPerformerCard extends StatelessWidget {
  final String section;
  final Subject subject;
  final Student student;

  const TopPerformerCard({
    super.key,
    required this.section,
    required this.subject,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) =>
              StudentProfile(subjectId: subject.id, studentId: student.id),
        ),
      ),

      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary.withOpacity(0.8), AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Text(
                student.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Reg: ${student.registrationId}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$section • ${subject.name}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber, size: 30),
                const SizedBox(height: 6),
                Text(
                  "${student.points}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
