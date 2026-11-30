import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class DailyReminderSection extends StatelessWidget {
  final bool reminderEnabled;
  final String reminderTime;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;
  final VoidCallback onTestNotification;

  const DailyReminderSection({
    super.key,
    required this.reminderEnabled,
    required this.reminderTime,
    required this.onToggle,
    required this.onPickTime,
    required this.onTestNotification,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onToggle(!reminderEnabled),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        reminderEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Codzienne przypomnienie',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          reminderEnabled
                              ? 'Aktywne codziennie o $reminderTime'
                              : 'Powiadomienia wyłączone',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                Switch(
                  value: reminderEnabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  onChanged: onToggle,
                ),
              ],
            ),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Godzina przypomnienia',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.onSurface,
                  side: const BorderSide(color: AppColors.outlineVariant),
                ),
                onPressed: onPickTime,
                icon: const Icon(
                  Icons.schedule_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: Text(reminderTime),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Kliknij godzinę, aby zmienić porę przypomnienia (domyślnie 08:00).',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              onPressed: onTestNotification,
              icon: const Icon(Icons.notifications_none_rounded, size: 18),
              label: const Text('Wyślij testowe powiadomienie teraz'),
            ),
          ),
        ],
      ),
    );
  }
}
