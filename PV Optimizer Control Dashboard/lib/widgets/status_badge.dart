import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum BadgeStatus {
  healthy,
  warning,
  fault,
  offline,
  active,
  optimizing,
  predictive,
  stable,
  info,
  degraded,
  newPanel,
  calibrating,
}

class StatusBadge extends StatelessWidget {
  final BadgeStatus status;
  final String? label;
  final bool small;

  const StatusBadge({
    super.key,
    required this.status,
    this.label,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();
    final displayLabel = label ?? config.label;
    final hPad = small ? 8.0 : 12.0;
    final vPad = small ? 2.0 : 4.0;
    final fontSize = small ? 11.0 : 13.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        displayLabel,
        style: TextStyle(
          color: config.text,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  _BadgeConfig _getConfig() {
    switch (status) {
      case BadgeStatus.healthy:
        return _BadgeConfig(AppColors.green100, AppColors.green700, 'Healthy');
      case BadgeStatus.warning:
        return _BadgeConfig(AppColors.yellow100, AppColors.yellow700, 'Warning');
      case BadgeStatus.fault:
        return _BadgeConfig(AppColors.red100, AppColors.red700, 'Fault');
      case BadgeStatus.offline:
        return _BadgeConfig(AppColors.slate100, AppColors.slate600, 'Offline');
      case BadgeStatus.active:
        return _BadgeConfig(AppColors.green100, AppColors.green700, 'Active');
      case BadgeStatus.optimizing:
        return _BadgeConfig(AppColors.blue100, AppColors.blue700, 'Optimizing');
      case BadgeStatus.predictive:
        return _BadgeConfig(AppColors.purple100, AppColors.purple700, 'Predictive');
      case BadgeStatus.stable:
        return _BadgeConfig(AppColors.green100, AppColors.green700, 'Stable');
      case BadgeStatus.info:
        return _BadgeConfig(AppColors.blue100, AppColors.blue700, 'Info');
      case BadgeStatus.degraded:
        return _BadgeConfig(AppColors.red100, AppColors.red700, 'Degraded');
      case BadgeStatus.newPanel:
        return _BadgeConfig(AppColors.blue100, AppColors.blue700, 'New');
      case BadgeStatus.calibrating:
        return _BadgeConfig(AppColors.yellow100, AppColors.yellow700, 'Calibrating');
    }
  }
}

class _BadgeConfig {
  final Color bg;
  final Color text;
  final String label;
  _BadgeConfig(this.bg, this.text, this.label);
}
