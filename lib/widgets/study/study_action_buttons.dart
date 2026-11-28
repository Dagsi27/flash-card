import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class StudyActionButtons extends StatelessWidget {
  final VoidCallback? onRepeat;
  final VoidCallback? onKnown;

  const StudyActionButtons({
    super.key,
    required this.onRepeat,
    required this.onKnown,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.onSurface,
              side: const BorderSide(color: AppColors.outlineVariant),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onRepeat,
            icon: const Icon(
              Icons.restart_alt_rounded,
              size: 18,
              color: AppColors.warning,
            ),
            label: const Text('Jeszcze raz'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: onKnown,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
            label: const Text('Już pamiętam'),
          ),
        ),
      ],
    );
  }
}
