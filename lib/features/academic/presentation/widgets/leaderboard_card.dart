import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/student_entity.dart';

class LeaderboardCard extends StatelessWidget {
  final Student student;
  final int index;
  final VoidCallback? onTap;

  const LeaderboardCard({
    super.key,
    required this.student,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final position = index + 1;

    Color medalColor;
    IconData? medalIcon;

    if (position == 1) {
      medalColor = Colors.amber;
      medalIcon = Icons.emoji_events;
    } else if (position == 2) {
      medalColor = Colors.grey;
      medalIcon = Icons.emoji_events;
    } else if (position == 3) {
      medalColor = Colors.brown;
      medalIcon = Icons.emoji_events;
    } else {
      medalColor = AppColors.primary.withOpacity(0.1);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: position <= 3 ? medalColor.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: position <= 3
                ? medalColor.withOpacity(0.4)
                : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            /// LEFT SIDE
            Row(
              children: [
                /// Position Badge
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: position <= 3
                        ? medalColor
                        : AppColors.primary.withOpacity(0.1),
                  ),
                  child: Center(
                    child: position <= 3
                        ? Icon(medalIcon, color: Colors.white, size: 22)
                        : Text(
                            position.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                ),

                const SizedBox(width: 14),

                /// Name + Reg
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Reg: ${student.registrationId}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            /// RIGHT SIDE (Points)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${student.points} pts",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
