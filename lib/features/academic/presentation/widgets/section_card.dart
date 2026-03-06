import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../data/models/section_entity.dart';
import '../../providers/academics_providers.dart';

class SectionCard extends ConsumerStatefulWidget {
  final Section section;
  final VoidCallback? onTap;

  const SectionCard({super.key, required this.section, this.onTap});

  @override
  ConsumerState<SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends ConsumerState<SectionCard> {
  bool isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovering = true),
      onExit: (_) => setState(() => isHovering = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: isHovering ? 1.02 : 1,
        child: Dismissible(
          key: ValueKey(widget.section.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),

          /// 🔥 Confirmation Before Swipe Delete
          confirmDismiss: (_) async {
            final confirmed = await _showDeleteConfirmation();

            if (confirmed) {
              await ref
                  .read(academicsRepositoryProvider)
                  .deleteSection(widget.section.id);
            }

            return confirmed;
          },

          child: GestureDetector(
            onTap: widget.onTap,
            child: GlassContainer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  /// LEFT SIDE
                  Row(
                    children: [
                      _buildAvatarBadge(),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.section.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Teacher: ${widget.section.teacherName}",
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  /// ACTION BUTTONS
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: _showEditDialog,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: _handleDeleteButton,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// =========================
  /// AVATAR BADGE
  /// =========================
  Widget _buildAvatarBadge() {
    final initials = widget.section.name
        .split(" ")
        .map((e) => e[0])
        .take(2)
        .join();

    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.primary.withOpacity(0.1),
      child: Text(
        initials.toUpperCase(),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  /// =========================
  /// HANDLE DELETE BUTTON
  /// =========================
  void _handleDeleteButton() async {
    final confirmed = await _showDeleteConfirmation();

    if (confirmed) {
      await ref
          .read(academicsRepositoryProvider)
          .deleteSection(widget.section.id);
    }
  }

  /// =========================
  /// DELETE CONFIRMATION
  /// =========================
  Future<bool> _showDeleteConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Delete Section?",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          "Are you sure you want to delete '${widget.section.name}'? This action cannot be undone.",
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// =========================
  /// EDIT DIALOG
  /// =========================
  void _showEditDialog() {
    final nameController = TextEditingController(text: widget.section.name);
    final teacherController = TextEditingController(
      text: widget.section.teacherName,
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Section"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController),
            const SizedBox(height: 12),
            TextField(controller: teacherController),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(academicsRepositoryProvider)
                  .updateSection(
                    widget.section.id,
                    nameController.text.trim(),
                    teacherController.text.trim(),
                  );

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
