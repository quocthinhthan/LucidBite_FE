import 'package:flutter/material.dart';
import 'package:lucidbite_fe/app/theme/app_colors.dart';

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color ?? AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor ?? AppColors.borderSoft,
            width: 1,
          ),
          boxShadow: AppColors.softShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: AppColors.primarySoft.withValues(alpha: 0.5),
            highlightColor: AppColors.primarySoft.withValues(alpha: 0.2),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(18),
              child: child,
            ),
          ),
        ),
      );
}

