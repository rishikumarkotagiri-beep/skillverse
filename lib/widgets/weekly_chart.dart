import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class WeeklyActivityChart extends StatelessWidget {
  final List<int> minutes;
  final int goalMinutes;

  const WeeklyActivityChart({
    super.key,
    required this.minutes,
    required this.goalMinutes,
  });

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final maxVal = math.max(
      goalMinutes,
      minutes.isEmpty ? 30 : minutes.reduce(math.max),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: _BarColumn(
              label: _labels[i],
              value: i < minutes.length ? minutes[i] : 0,
              maxVal: maxVal,
              goal: goalMinutes,
              isToday: i == 6,
            ),
          ),
      ],
    );
  }
}

class _BarColumn extends StatelessWidget {
  final String label;
  final int value;
  final int maxVal;
  final int goal;
  final bool isToday;

  const _BarColumn({
    required this.label,
    required this.value,
    required this.maxVal,
    required this.goal,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final pct = maxVal == 0 ? 0.0 : (value / maxVal).clamp(0.08, 1.0);
    final metGoal = value >= goal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${value}m',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday ? AppColors.accent : context.textMuted,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 68,
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 18,
            height: 68 * pct,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: isToday
                  ? AppColors.brandGradient
                  : (metGoal
                      ? AppColors.emeraldCyanGradient
                      : null),
              color: (!isToday && !metGoal)
                  ? context.borderColor.withValues(alpha: 0.9)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            color: isToday ? context.textPrimary : context.textMuted,
          ),
        ),
      ],
    );
  }
}
