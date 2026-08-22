import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/status_banner.dart';
import '../widgets/power_flow_widget.dart';
import '../widgets/master_control_card.dart';
import '../widgets/metric_card.dart';

/// Primary monitoring & control screen.
/// Zero business logic — all state comes from SystemProvider.
class MonitoringScreen extends StatelessWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final provider = context.watch<SystemProvider>();
    final system = provider.system;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Status banner
          StatusBanner(
            systemStatus: system.status,
            isConnected: system.isConnected,
            mode: system.mode,
            uptime: system.uptime,
            lastUpdated: system.lastUpdated,
          ),
          const SizedBox(height: 16),

          // Key metrics
          _ResponsiveGrid(
            cols: isWide ? 4 : 2,
            spacing: 12,
            children: [
              MetricCard(
                icon: Icons.bolt,
                label: 'PV Output',
                value: system.totalPvPower.toStringAsFixed(2),
                unit: 'kW',
                iconColor: AppColors.green600,
                iconBg: AppColors.green50,
              ),
              MetricCard(
                icon: Icons.check_circle_outline,
                label: 'Active Panels',
                value: '${system.activePanelCount}',
                unit: '/ ${system.panels.length}',
                iconColor: AppColors.blue600,
                iconBg: AppColors.blue50,
              ),
              MetricCard(
                icon: Icons.warning_amber_outlined,
                label: 'Warnings',
                value: '${system.warningPanelCount}',
                iconColor: AppColors.yellow600,
                iconBg: AppColors.yellow50,
              ),
              MetricCard(
                icon: Icons.hub_outlined,
                label: 'Topology',
                value: _cap(system.topology),
                badge: system.mode,
                iconColor: AppColors.purple600,
                iconBg: AppColors.purple50,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Power flow
          PowerFlowWidget(system: system),
          const SizedBox(height: 16),

          // Master control + error display
          if (provider.lastError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ErrorBanner(
                message: provider.lastError!,
                onDismiss: provider.clearError,
              ),
            ),

          MasterControlCard(
            masterOn: system.masterOn,
            mode: system.mode,
            topology: system.topology,
            controlsEnabled:
                system.isConnected &&
                system.status != AppConstants.systemFault,
            onMasterToggle: provider.toggleMaster,
            onModeChange: provider.setMode,
            onTopologyChange: provider.setTopology,
            onEmergencyShutdown: provider.emergencyShutdown,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _ErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.red400.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.red400.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.red400, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.red300),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 15, color: AppColors.red400),
            onPressed: onDismiss,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

/// Lightweight responsive grid helper used within this screen.
class _ResponsiveGrid extends StatelessWidget {
  final int cols;
  final double spacing;
  final List<Widget> children;

  const _ResponsiveGrid({
    required this.cols,
    required this.spacing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += cols) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < cols && i + j < children.length; j++) {
        if (j > 0) rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(Expanded(child: children[i + j]));
      }
      final remaining = cols - (children.length - i).clamp(0, cols);
      for (var j = 0; j < remaining; j++) {
        rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(const Expanded(child: SizedBox()));
      }
      if (i > 0) rows.add(SizedBox(height: spacing));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
    }
    return Column(children: rows);
  }
}
