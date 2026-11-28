import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../theme/app_theme.dart';

class CategorySelectorField extends StatelessWidget {
  final String label;
  final List<CategoryItem> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onChanged;
  final VoidCallback onCreateNew;

  const CategorySelectorField({
    super.key,
    required this.label,
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
    required this.onCreateNew,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onCreateNew,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
              label: const Text('+ Nowa kategoria'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          value: selectedCategoryId,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceContainerLow,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.outlineVariant),
            ),
          ),
          items: [
            for (final category in categories)
              DropdownMenuItem<int>(
                value: category.id,
                child: Text('${category.name} (${category.flashcardCount})'),
              ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
