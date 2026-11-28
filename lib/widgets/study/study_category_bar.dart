import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../common/category_chip.dart';

class StudyCategoryBar extends StatelessWidget {
  final List<CategoryItem> categories;
  final int? selectedCategoryId;
  final int totalCount;
  final ValueChanged<int?> onSelected;

  const StudyCategoryBar({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.totalCount,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CategoryChip(
            label: 'Wszystkie ($totalCount)',
            selected: selectedCategoryId == null,
            onTap: () => onSelected(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            CategoryChip(
              label: '${category.name} (${category.flashcardCount})',
              selected: selectedCategoryId == category.id,
              onTap: () => onSelected(category.id),
            ),
          ],
        ],
      ),
    );
  }
}
