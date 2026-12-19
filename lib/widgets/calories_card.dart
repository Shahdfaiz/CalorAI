import 'package:calor_ai/widgets/glass_card.dart';
import 'package:flutter/material.dart';
import 'package:calor_ai/theme/app_theme.dart';

class CaloriesCard extends StatelessWidget {
  final double consumedCalories;
  final double goalCalories;
  const CaloriesCard({
    super.key,
    required this.consumedCalories,
    required this.goalCalories,
  });

  @override
  Widget build(BuildContext context) {
    double remainCalories = goalCalories - consumedCalories;
    double progress = 0;
    if (goalCalories > 0) {
      progress = consumedCalories / goalCalories;
    }
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Calories",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                ),
              ),
              Icon(
                Icons.local_fire_department_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 23,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                consumedCalories.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Text(
                  "/ 2,000 kcal",
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Consumed: ${consumedCalories.toStringAsFixed(0)} kcal",
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                "Remaining: ${remainCalories.toStringAsFixed(0)} kcal",
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
