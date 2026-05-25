import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/app_colors.dart';

// ─────────────────────────────────────────────
//  Blood Group Color Helpers
// ─────────────────────────────────────────────
Color bloodGroupColor(String group) {
  const map = {
    'A+': AppColors.bloodAPositive,
    'A-': AppColors.bloodANegative,
    'B+': AppColors.bloodBPositive,
    'B-': AppColors.bloodBNegative,
    'O+': AppColors.bloodOPositive,
    'O-': AppColors.bloodONegative,
    'AB+': AppColors.bloodABPositive,
    'AB-': AppColors.bloodABNegative,
  };
  return map[group] ?? AppColors.primary;
}

// ─────────────────────────────────────────────
//  Blood Group Card (for selection grids)
// ─────────────────────────────────────────────
class BloodGroupCard extends StatefulWidget {
  const BloodGroupCard({
    super.key,
    required this.bloodGroup,
    required this.onTap,
    this.isSelected = false,
    this.donorCount,
  });

  final String bloodGroup;
  final VoidCallback onTap;
  final bool isSelected;
  final int? donorCount;

  @override
  State<BloodGroupCard> createState() => _BloodGroupCardState();
}

class _BloodGroupCardState extends State<BloodGroupCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 1.06,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    if (widget.isSelected) _ctrl.forward();
  }

  @override
  void didUpdateWidget(BloodGroupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _ctrl.forward();
      } else {
        _ctrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = bloodGroupColor(widget.bloodGroup);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) =>
            Transform.scale(scale: _scaleAnim.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: widget.isSelected
                ? LinearGradient(
                    colors: [color, color.withValues(alpha: 0.75)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: widget.isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isSelected ? color : AppColors.border,
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.40),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.bloodGroup,
                style: TextStyle(
                  color: widget.isSelected ? Colors.white : color,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
              ),
              if (widget.donorCount != null) ...[
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? Colors.white.withValues(alpha: 0.25)
                        : color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${widget.donorCount}',
                    style: TextStyle(
                      color: widget.isSelected ? Colors.white : color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Blood Group Grid Selector
// ─────────────────────────────────────────────
class BloodGroupGrid extends StatelessWidget {
  const BloodGroupGrid({
    super.key,
    required this.selected,
    required this.onChanged,
    this.donorCounts,
  });

  final String? selected;
  final ValueChanged<String> onChanged;
  final Map<String, int>? donorCounts;

  static const _groups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: _groups.length,
      itemBuilder: (_, i) {
        final group = _groups[i];
        return BloodGroupCard(
          bloodGroup: group,
          isSelected: selected == group,
          donorCount: donorCounts?[group],
          onTap: () => onChanged(group),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  Compact blood group pill (display only)
// ─────────────────────────────────────────────
class BloodGroupPill extends StatelessWidget {
  const BloodGroupPill({
    super.key,
    required this.bloodGroup,
    this.size = 'normal',
  });

  final String bloodGroup;
  final String size;

  @override
  Widget build(BuildContext context) {
    final color = bloodGroupColor(bloodGroup);
    final isSmall = size == 'small';
    final isLarge = size == 'large';

    final double containerSize = isLarge ? 64 : (isSmall ? 36 : 48);
    final double fontSize = isLarge ? 20 : (isSmall ? 12 : 15);

    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: isLarge ? 0.45 : 0.3),
            blurRadius: isLarge ? 18 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          bloodGroup,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
            height: 1,
          ),
        ),
      ),
    );
  }
}
