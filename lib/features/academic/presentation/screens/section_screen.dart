import 'package:edurank/features/academic/presentation/screens/subject_screen.dart';
import 'package:edurank/features/academic/presentation/widgets/section_card.dart';
import 'package:edurank/features/academic/presentation/widgets/section_search_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../providers/academics_providers.dart';

class SectionScreen extends ConsumerStatefulWidget {
  const SectionScreen({super.key});

  @override
  ConsumerState<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends ConsumerState<SectionScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(filteredSectionsProvider);

    final searchQuery = ref.watch(sectionSearchQueryProvider);

    /// Sync controller text with provider
    if (_searchController.text != searchQuery) {
      _searchController.value = _searchController.value.copyWith(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.gradientStart, AppColors.gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Sections",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      onPressed: () => _showCreateSectionDialog(context, ref),
                      label: const Text("New Section"),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// SEARCH BAR (FIXED)
                SectionSearchBar(),

                const SizedBox(height: 20),

                /// LIST
                Expanded(
                  child: sectionsAsync.when(
                    data: (sections) {
                      if (sections.isEmpty) {
                        return const Center(
                          child: Text(
                            "No sections available.",
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.only(top: 4),
                        itemCount: sections.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final section = sections[index];

                          return SectionCard(
                            section: section,
                            onTap: () => Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (_) => SubjectScreen(
                                  sectionId: section.id,
                                  sectionName: section.name,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                    error: (e, _) => Center(child: Text(e.toString())),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showCreateSectionDialog(BuildContext context, WidgetRef ref) {
  final nameController = TextEditingController();
  final teacherController = TextEditingController();

  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.2),
    builder: (_) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: GlassContainer(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Create New Section",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  hintText: "Section Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: teacherController,
                decoration: const InputDecoration(
                  hintText: "Teacher Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty ||
                        teacherController.text.trim().isEmpty) {
                      return;
                    }

                    await ref
                        .read(academicsRepositoryProvider)
                        .addSection(
                          nameController.text.trim(),
                          teacherController.text.trim(),
                        );

                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Create",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
