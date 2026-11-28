import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class DailyGoalSection extends StatelessWidget {
  final int dailyGoal;
  final ValueChanged<int> onSelectGoal;

  const DailyGoalSection({
    super.key,
    required this.dailyGoal,
    required this.onSelectGoal,
  });

  static const _goalOptions = [5, 10, 15, 20];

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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.track_changes_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Twój cel dzienny',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        'Liczba fiszek każdego dnia',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '$dailyGoal fiszek',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final goal in _goalOptions) ...[
                if (goal != _goalOptions.first) const SizedBox(width: 8),
                Expanded(
                  child: _GoalStepButton(
                    goal: goal,
                    selected: dailyGoal == goal,
                    onTap: () => onSelectGoal(goal),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalStepButton extends StatelessWidget {
  final int goal;
  final bool selected;
  final VoidCallback onTap;

  const _GoalStepButton({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outlineVariant,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$goal / dzień',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
              ),
        ),
      ),
    );
  }
}
