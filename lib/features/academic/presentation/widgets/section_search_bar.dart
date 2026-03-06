import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/academics_providers.dart';
// 👆 Make sure yahin se sectionSearchQueryProvider import ho

class SectionSearchBar extends ConsumerStatefulWidget {
  const SectionSearchBar({super.key});

  @override
  ConsumerState<SectionSearchBar> createState() => _SectionSearchBarState();
}

class _SectionSearchBarState extends ConsumerState<SectionSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(sectionSearchQueryProvider);

    /// Sync controller with provider safely
    if (_controller.text != query) {
      _controller.value = _controller.value.copyWith(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: "Search sections...",
          hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.8)),
          prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),

          /// Clear Button
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () {
                    _controller.clear();
                    ref.read(sectionSearchQueryProvider.notifier).state = "";
                  },
                )
              : null,

          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (value) {
          ref.read(sectionSearchQueryProvider.notifier).state = value;
        },
      ),
    );
  }
}
