import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';

/// Industrial panel card — displays live telemetry for a single PV panel.
/// Disables toggle in AUTO mode or when [controlsEnabled] is false.
class PanelCard extends StatelessWidget {
  final PanelModel panel;
  final bool controlsEnabled; // false in AUTO mode or disconnected
  final VoidCallback? onToggle;
  final bool compact;

  const PanelCard({
    super.key,
    required this.panel,
    this.controlsEnabled = true,
    this.onToggle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final sc = _statusConfig(
      panel.healthStatus,
      panel.isOn,
      operationalStatus: panel.operationalStatus,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sc.borderColor, width: 1.5),
        boxShadow:
            panel.isOn && panel.healthStatus == AppConstants.statusHealthy
            ? [
                BoxShadow(
                  color: AppColors.neonGreen.withValues(alpha: 0.06),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: compact ? _compactLayout(sc) : _fullLayout(sc),
    );
  }

  // ── Compact (used in AI anomaly grid) ────────────────────────────────────

  Widget _compactLayout(_StatusConfig sc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              panel.name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: sc.dotColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: sc.dotColor.withValues(alpha: 0.6),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          panel.isOn ? '${panel.voltage.toStringAsFixed(2)} V' : 'OFF',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: sc.valueColor,
          ),
        ),
        Text(
          panel.operationalStatus,
          style: TextStyle(
            fontSize: 9,
            color: sc.dotColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ── Full layout (Control Centre panel grid) ───────────────────────────────

  Widget _fullLayout(_StatusConfig sc) {
    final canToggle =
        controlsEnabled && panel.healthStatus != AppConstants.statusOffline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: sc.dotColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: sc.dotColor.withValues(alpha: 0.7),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      panel.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: sc.badgeBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: sc.borderColor),
              ),
              child: Text(
                sc.label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: sc.dotColor,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ── Big voltage readout (primary ESP32 metric) ────────────────────────────
        Center(
          child: Column(
            children: [
              Text(
                panel.isOn ? panel.voltage.toStringAsFixed(2) : '—',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: sc.valueColor,
                  letterSpacing: -1,
                ),
              ),
              Text(
                'Volts',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.slate500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Efficiency bar ───────────────────────────────────────────────────
        _EfficiencyBar(efficiency: panel.efficiency, color: sc.dotColor),

        const SizedBox(height: 12),

        // ── Telemetry rows (only show data the ESP32 actually provides) ───
        _TelRow(
          Icons.electric_bolt_outlined,
          'Voltage',
          '${panel.voltage.toStringAsFixed(2)} V',
        ),
        _TelRow(
          Icons.speed_outlined,
          'Status',
          panel.operationalStatus,
          valueColor: sc.dotColor,
        ),
        if (panel.current > 0)
          _TelRow(
            Icons.compress,
            'Current',
            '${panel.current.toStringAsFixed(2)} A',
          ),
        if (panel.temperature > 0)
          _TelRow(
            Icons.thermostat_outlined,
            'Temp',
            '${panel.temperature.toStringAsFixed(0)} °C',
            valueColor: panel.temperature > 70 ? AppColors.red400 : null,
          ),

        const SizedBox(height: 12),

        // ── Toggle ───────────────────────────────────────────────────────────
        if (onToggle != null)
          SizedBox(
            width: double.infinity,
            child: _PanelToggleButton(
              isOn: panel.isOn,
              enabled: canToggle,
              onToggle: onToggle!,
            ),
          ),

        // ── AUTO mode hint ───────────────────────────────────────────────────
        if (!controlsEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 10, color: AppColors.slate600),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    'AUTO mode — manual control locked',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: AppColors.slate600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static _StatusConfig _statusConfig(
    String status,
    bool isOn, {
    String? operationalStatus,
  }) {
    final op =
        operationalStatus ??
        (isOn ? AppConstants.panelActive : AppConstants.panelOff);
    if (!isOn) {
      return _StatusConfig(
        op == AppConstants.panelBypassed ? 'BYPASSED' : 'OFFLINE',
        AppColors.dark600,
        AppColors.slate600,
        AppColors.slate700,
        AppColors.slate500,
        AppColors.dark700,
      );
    }
    if (op == AppConstants.panelShaded) {
      return _StatusConfig(
        'SHADED',
        AppColors.amber.withValues(alpha: 0.35),
        AppColors.amber,
        AppColors.amber,
        AppColors.yellow300,
        AppColors.amber.withValues(alpha: 0.08),
      );
    }
    if (op == AppConstants.panelFault) {
      return _StatusConfig(
        'FAULT',
        AppColors.red500.withValues(alpha: 0.4),
        AppColors.red500,
        AppColors.red400,
        AppColors.red300,
        AppColors.red500.withValues(alpha: 0.08),
      );
    }
    switch (status) {
      case AppConstants.statusHealthy:
        return _StatusConfig(
          'HEALTHY',
          AppColors.neonGreen.withValues(alpha: 0.4),
          AppColors.neonGreen,
          AppColors.neonGreen,
          AppColors.neonGreenDim,
          AppColors.neonGreen.withValues(alpha: 0.08),
        );
      case AppConstants.statusWarning:
        return _StatusConfig(
          'WARNING',
          AppColors.amber.withValues(alpha: 0.35),
          AppColors.amber,
          AppColors.amber,
          AppColors.yellow300,
          AppColors.amber.withValues(alpha: 0.08),
        );
      case AppConstants.statusDegraded:
        return _StatusConfig(
          'DEGRADED',
          AppColors.orange600.withValues(alpha: 0.35),
          AppColors.orange600,
          AppColors.yellow400,
          AppColors.yellow400,
          AppColors.orange600.withValues(alpha: 0.08),
        );
      case AppConstants.statusFault:
        return _StatusConfig(
          'FAULT',
          AppColors.red500.withValues(alpha: 0.4),
          AppColors.red500,
          AppColors.red400,
          AppColors.red300,
          AppColors.red500.withValues(alpha: 0.08),
        );
      default:
        return _StatusConfig(
          'OFFLINE',
          AppColors.dark600,
          AppColors.slate600,
          AppColors.slate700,
          AppColors.slate500,
          AppColors.dark700,
        );
    }
  }
}

class _StatusConfig {
  final String label;
  final Color borderColor, dotColor, valueColor, badgeBg;
  const _StatusConfig(
    this.label,
    this.borderColor,
    this.dotColor,
    this.valueColor,
    Color ignored,
    this.badgeBg,
  );
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TelRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color? valueColor;
  const _TelRow(this.icon, this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(icon, size: 12, color: AppColors.slate500),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.slate500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.slate300,
            ),
          ),
        ],
      ),
    );
  }
}

class _EfficiencyBar extends StatelessWidget {
  final double efficiency;
  final Color color;
  const _EfficiencyBar({required this.efficiency, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Efficiency',
              style: TextStyle(fontSize: 10, color: AppColors.slate500),
            ),
            Text(
              '${efficiency.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (efficiency / 100).clamp(0.0, 1.0),
            minHeight: 4,
            backgroundColor: AppColors.dark600,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _PanelToggleButton extends StatelessWidget {
  final bool isOn, enabled;
  final VoidCallback onToggle;
  const _PanelToggleButton({
    required this.isOn,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onToggle : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 34,
        decoration: BoxDecoration(
          color: enabled
              ? (isOn
                    ? AppColors.neonGreen.withValues(alpha: 0.12)
                    : AppColors.dark600)
              : AppColors.dark700,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? (isOn ? AppColors.neonGreen : AppColors.slate600)
                : AppColors.dark600,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isOn ? Icons.power_settings_new : Icons.power_off_outlined,
              size: 14,
              color: enabled
                  ? (isOn ? AppColors.neonGreen : AppColors.slate400)
                  : AppColors.slate700,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                isOn
                    ? 'ONLINE  —  TAP TO DISABLE'
                    : 'OFFLINE  —  TAP TO ENABLE',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: enabled
                      ? (isOn ? AppColors.neonGreen : AppColors.slate400)
                      : AppColors.slate700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
