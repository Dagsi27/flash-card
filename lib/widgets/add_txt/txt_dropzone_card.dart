import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class TxtDropzoneCard extends StatelessWidget {
  final String? selectedFileName;
  final VoidCallback onPickFile;

  const TxtDropzoneCard({
    super.key,
    required this.selectedFileName,
    required this.onPickFile,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onPickFile,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.outlineVariant,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                size: 30,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              selectedFileName ?? 'Wybierz plik .txt',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Aplikacja automatycznie rozpozna Temat, Pytania i Odpowiedzi.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.onSurface,
                side: const BorderSide(color: AppColors.outlineVariant),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onPickFile,
              child: const Text('Przeglądaj pliki'),
            ),
          ],
        ),
      ),
    );
  }
}
