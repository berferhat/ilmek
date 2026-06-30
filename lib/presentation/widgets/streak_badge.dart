import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Seri (streak) sayısını ve durumunu görsel olarak gösteren rozet.
///
/// [isBroken] true ise kırık zincir rengi (uyarı turuncu) kullanılır.
/// [isCompleted] true ise tamamlanmış renk (yeşil) gösterilir.
class StreakBadge extends StatelessWidget {
  const StreakBadge({
    super.key,
    required this.streakCount,
    this.isBroken = false,
    this.isCompleted = false,
    this.size = 72,
  });

  final int streakCount;
  final bool isBroken;
  final bool isCompleted;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    final Color accentColor;
    final IconData icon;

    if (streakCount == 0) {
      accentColor = isDark ? AppColors.darkTextHint : AppColors.lightTextHint;
      icon = Icons.link_rounded;
    } else if (isBroken) {
      accentColor = isDark ? AppColors.darkWarning : AppColors.warning;
      icon = Icons.link_off_rounded;
    } else if (isCompleted) {
      accentColor = AppColors.success;
      icon = Icons.check_circle_rounded;
    } else {
      accentColor = cs.primary;
      icon = Icons.whatshot_rounded;
    }

    final bgColor = accentColor.withAlpha(22);
    final fontSize = size * 0.38;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: accentColor.withAlpha(60), width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: size * 0.26, color: accentColor),
          const SizedBox(height: 2),
          Text(
            '$streakCount',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: accentColor,
              height: 1.0,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }
}
