import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class EmptyDeckCard extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onResetFilter;

  const EmptyDeckCard({
    super.key,
    required this.isFiltered,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.style_outlined, size: 42, color: AppColors.outline),
          const SizedBox(height: 12),
          Text(
            isFiltered
                ? 'Brak fiszek w wybranej kategorii'
                : 'Brak fiszek do nauki',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Dodaj nową fiszkę ręcznie lub zaimportuj plik .txt w zakładce „Dodaj / TXT”.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (isFiltered) ...[
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onResetFilter,
              child: const Text('Pokaż wszystkie kategorie'),
            ),
          ],
        ],
      ),
    );
  }
}
