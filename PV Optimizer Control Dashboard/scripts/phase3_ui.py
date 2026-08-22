#!/usr/bin/env python3
"""Phase 3 – Control Centre UI files writer."""
import os

BASE = '/Users/adityajadhav/Downloads/solar_intelligence_flutter'

FILES = {}

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/core/theme/app_colors.dart'] = r"""
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Slate ─────────────────────────────────────────────────────────────────
  static const Color slate50  = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // ── Dark surface palette (Control Centre) ────────────────────────────────
  static const Color dark900  = Color(0xFF0A0F1A);  // page background
  static const Color dark800  = Color(0xFF0F1826);  // card background
  static const Color dark700  = Color(0xFF162034);  // elevated card
  static const Color dark600  = Color(0xFF1C2A42);  // border / divider
  static const Color dark500  = Color(0xFF243350);  // hover / subtle

  // ── Green (Primary / Active Power) ────────────────────────────────────────
  static const Color green50  = Color(0xFFF0FDF4);
  static const Color green100 = Color(0xFFDCFCE7);
  static const Color green200 = Color(0xFFBBF7D0);
  static const Color green300 = Color(0xFF86EFAC);
  static const Color green400 = Color(0xFF4ADE80);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);
  static const Color green700 = Color(0xFF15803D);
  static const Color green800 = Color(0xFF166534);
  static const Color green900 = Color(0xFF14532D);
  // Neon accent for dark UI
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color neonGreenDim = Color(0xFF00CC6A);

  // ── Blue (Info) ────────────────────────────────────────────────────────────
  static const Color blue50  = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue200 = Color(0xFFBFDBFE);
  static const Color blue300 = Color(0xFF93C5FD);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue900 = Color(0xFF1E3A5F);

  // ── Yellow / Amber (Warning) ───────────────────────────────────────────────
  static const Color yellow50  = Color(0xFFFEFCE8);
  static const Color yellow100 = Color(0xFFFEF9C3);
  static const Color yellow200 = Color(0xFFFEF08A);
  static const Color yellow300 = Color(0xFFFDE047);
  static const Color yellow400 = Color(0xFFFACC15);
  static const Color yellow500 = Color(0xFFEAB308);
  static const Color yellow600 = Color(0xFFCA8A04);
  static const Color yellow700 = Color(0xFFA16207);
  static const Color yellow800 = Color(0xFF854D0E);
  static const Color yellow900 = Color(0xFF713F12);
  static const Color amber     = Color(0xFFFFA500);

  // ── Red (Error / Fault) ────────────────────────────────────────────────────
  static const Color red50  = Color(0xFFFEF2F2);
  static const Color red100 = Color(0xFFFEE2E2);
  static const Color red200 = Color(0xFFFECACA);
  static const Color red300 = Color(0xFFFCA5A5);
  static const Color red400 = Color(0xFFF87171);
  static const Color red500 = Color(0xFFEF4444);
  static const Color red600 = Color(0xFFDC2626);
  static const Color red700 = Color(0xFFB91C1C);
  static const Color red800 = Color(0xFF991B1B);
  static const Color red900 = Color(0xFF7F1D1D);

  // ── Orange ────────────────────────────────────────────────────────────────
  static const Color orange50  = Color(0xFFFFF7ED);
  static const Color orange200 = Color(0xFFFED7AA);
  static const Color orange600 = Color(0xFFEA580C);
  static const Color orange700 = Color(0xFFC2410C);
  static const Color orange900 = Color(0xFF7C2D12);

  // ── Purple ────────────────────────────────────────────────────────────────
  static const Color purple50  = Color(0xFFFAF5FF);
  static const Color purple100 = Color(0xFFF3E8FF);
  static const Color purple200 = Color(0xFFE9D5FF);
  static const Color purple600 = Color(0xFF9333EA);
  static const Color purple700 = Color(0xFF7E22CE);
  static const Color purple800 = Color(0xFF6B21A8);
  static const Color purple900 = Color(0xFF581C87);

  // ── Cyan ──────────────────────────────────────────────────────────────────
  static const Color cyan400 = Color(0xFF22D3EE);
  static const Color cyan500 = Color(0xFF06B6D4);
  static const Color cyan600 = Color(0xFF0891B2);

  // ── Semantic aliases ──────────────────────────────────────────────────────
  static const Color primaryColor = green600;
  static const Color successColor = green500;
  static const Color warningColor = yellow500;
  static const Color errorColor   = red500;
  static const Color infoColor    = blue500;
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/core/theme/app_theme.dart'] = r"""
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ── Light theme (legacy screens) ──────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.slate50,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryColor,
        surface: Colors.white,
        error: AppColors.errorColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.slate900,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.slate200),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 48, fontWeight: FontWeight.bold,  color: AppColors.slate900),
        headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.bold,  color: AppColors.slate900),
        headlineMedium:TextStyle(fontSize: 24, fontWeight: FontWeight.w600,  color: AppColors.slate900),
        headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,  color: AppColors.slate900),
        titleLarge:    TextStyle(fontSize: 18, fontWeight: FontWeight.w600,  color: AppColors.slate900),
        titleMedium:   TextStyle(fontSize: 16, fontWeight: FontWeight.w600,  color: AppColors.slate900),
        titleSmall:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500,  color: AppColors.slate900),
        bodyLarge:     TextStyle(fontSize: 16, color: AppColors.slate700),
        bodyMedium:    TextStyle(fontSize: 14, color: AppColors.slate600),
        bodySmall:     TextStyle(fontSize: 12, color: AppColors.slate500),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500,  color: AppColors.slate700),
        labelMedium:   TextStyle(fontSize: 12, fontWeight: FontWeight.w500,  color: AppColors.slate600),
        labelSmall:    TextStyle(fontSize: 11, fontWeight: FontWeight.w500,  color: AppColors.slate500),
      ),
    );
  }

  // ── Dark theme — Control Centre ───────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.dark900,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.neonGreenDim,
        brightness: Brightness.dark,
        surface: AppColors.dark800,
        error: AppColors.red500,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.dark800,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.dark800,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.dark600),
        ),
      ),
      dividerColor: AppColors.dark600,
      textTheme: const TextTheme(
        displayLarge:  TextStyle(fontSize: 48, fontWeight: FontWeight.bold,  color: Colors.white),
        headlineLarge: TextStyle(fontSize: 30, fontWeight: FontWeight.bold,  color: Colors.white),
        headlineMedium:TextStyle(fontSize: 24, fontWeight: FontWeight.w600,  color: Colors.white),
        headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,  color: Colors.white),
        titleLarge:    TextStyle(fontSize: 18, fontWeight: FontWeight.w600,  color: Colors.white),
        titleMedium:   TextStyle(fontSize: 16, fontWeight: FontWeight.w500,  color: Colors.white),
        titleSmall:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500,  color: AppColors.slate300),
        bodyLarge:     TextStyle(fontSize: 16, color: AppColors.slate300),
        bodyMedium:    TextStyle(fontSize: 14, color: AppColors.slate400),
        bodySmall:     TextStyle(fontSize: 12, color: AppColors.slate500),
        labelLarge:    TextStyle(fontSize: 14, fontWeight: FontWeight.w500,  color: AppColors.slate300),
        labelMedium:   TextStyle(fontSize: 12, fontWeight: FontWeight.w500,  color: AppColors.slate400),
        labelSmall:    TextStyle(fontSize: 11, fontWeight: FontWeight.w500,  color: AppColors.slate500),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.neonGreen;
          return AppColors.slate600;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.neonGreenDim.withValues(alpha: 0.35);
          return AppColors.dark500;
        }),
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/status_banner.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';

/// Persistent top banner — shows system condition, mode, connection, uptime.
/// Color-coded for instant situational awareness (green/amber/red/grey).
class StatusBanner extends StatelessWidget {
  final String systemStatus;
  final bool isConnected;
  final String mode;
  final Duration uptime;
  final DateTime? lastUpdated;

  const StatusBanner({
    super.key,
    required this.systemStatus,
    required this.isConnected,
    required this.mode,
    required this.uptime,
    this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final cfg = _config();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cfg.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cfg.border, width: 1),
      ),
      child: Row(
        children: [
          // Animated pulse dot
          _PulseDot(color: cfg.dot),
          const SizedBox(width: 10),

          // Status label + last-updated
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isConnected
                      ? 'System ${_prettify(systemStatus)}'
                      : 'Hardware Disconnected',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: cfg.text,
                    letterSpacing: 0.3,
                  ),
                ),
                if (lastUpdated != null)
                  Text(
                    'Updated ${_relativeTime(lastUpdated!)}',
                    style: const TextStyle(fontSize: 10, color: AppColors.slate500),
                  ),
              ],
            ),
          ),

          // Mode badge
          _Chip(
            label: mode,
            color: mode == AppConstants.modeAuto ? AppColors.cyan400 : AppColors.amber,
          ),
          const SizedBox(width: 8),

          // Uptime badge
          _Chip(
            label: _formatUptime(uptime),
            color: AppColors.slate400,
            icon: Icons.timer_outlined,
          ),
          const SizedBox(width: 8),

          // Connection badge
          _Chip(
            label: isConnected ? 'Live' : 'Offline',
            color: isConnected ? AppColors.neonGreen : AppColors.slate500,
            icon: isConnected ? Icons.wifi : Icons.wifi_off,
          ),
        ],
      ),
    );
  }

  _BannerConfig _config() {
    if (!isConnected) {
      return _BannerConfig(
        AppColors.dark700, AppColors.dark600,
        AppColors.slate400, AppColors.slate300,
      );
    }
    switch (systemStatus) {
      case AppConstants.systemHealthy:
      case AppConstants.systemOptimizing:
        return _BannerConfig(
          const Color(0xFF0D2318), const Color(0xFF14532D),
          AppColors.neonGreen, Colors.white,
        );
      case AppConstants.systemWarning:
        return _BannerConfig(
          const Color(0xFF1F1800), const Color(0xFF854D0E),
          AppColors.amber, AppColors.yellow200,
        );
      case AppConstants.systemFault:
        return _BannerConfig(
          const Color(0xFF200E0E), AppColors.red800,
          AppColors.red400, AppColors.red200,
        );
      default:
        return _BannerConfig(
          AppColors.dark700, AppColors.dark600,
          AppColors.slate400, AppColors.slate300,
        );
    }
  }

  static String _prettify(String s) {
    if (s.isEmpty) return s;
    return '${s[0]}${s.substring(1).toLowerCase()}';
  }

  static String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 5)  return 'just now';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }

  static String _formatUptime(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m';
    return '${d.inSeconds}s';
  }
}

class _BannerConfig {
  final Color bg, border, dot, text;
  const _BannerConfig(this.bg, this.border, this.dot, this.text);
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Chip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _anim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: _anim.value),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.5 * _anim.value), blurRadius: 6)],
        ),
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/panel_card.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../models/panel_model.dart';

/// Industrial panel card — displays live telemetry for a single PV panel.
/// Disables toggle in AUTO mode or when [controlsEnabled] is false.
class PanelCard extends StatelessWidget {
  final PanelModel panel;
  final bool controlsEnabled;  // false in AUTO mode or disconnected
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
    final sc = _statusConfig(panel.healthStatus, panel.isOn);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sc.borderColor, width: 1.5),
        boxShadow: panel.isOn && panel.healthStatus == AppConstants.statusHealthy
            ? [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.06), blurRadius: 12, spreadRadius: 1)]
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
            Text(panel.name,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
            Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                color: sc.dotColor,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: sc.dotColor.withValues(alpha: 0.6), blurRadius: 4)],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          panel.isOn ? '${panel.power.toStringAsFixed(0)} W' : 'OFF',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: sc.valueColor),
        ),
        Text(
          sc.label,
          style: TextStyle(fontSize: 9, color: sc.dotColor, fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
      ],
    );
  }

  // ── Full layout (Control Centre panel grid) ───────────────────────────────

  Widget _fullLayout(_StatusConfig sc) {
    final canToggle = controlsEnabled && panel.healthStatus != AppConstants.statusOffline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header ──────────────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: sc.dotColor,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: sc.dotColor.withValues(alpha: 0.7), blurRadius: 5)],
                  ),
                ),
                const SizedBox(width: 8),
                Text(panel.name,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: sc.badgeBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: sc.borderColor),
              ),
              child: Text(sc.label,
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700,
                      color: sc.dotColor, letterSpacing: 0.8)),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // ── Big power readout ────────────────────────────────────────────────
        Center(
          child: Column(
            children: [
              Text(
                panel.isOn ? '${panel.power.toStringAsFixed(0)}' : '—',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: sc.valueColor,
                  letterSpacing: -1,
                ),
              ),
              Text('Watts', style: TextStyle(fontSize: 11, color: AppColors.slate500, letterSpacing: 0.5)),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Efficiency bar ───────────────────────────────────────────────────
        _EfficiencyBar(efficiency: panel.efficiency, color: sc.dotColor),

        const SizedBox(height: 12),

        // ── Telemetry rows ───────────────────────────────────────────────────
        _TelRow(Icons.electric_bolt_outlined, 'Voltage',  '${panel.voltage.toStringAsFixed(1)} V'),
        _TelRow(Icons.compress,               'Current',  '${panel.current.toStringAsFixed(2)} A'),
        _TelRow(Icons.thermostat_outlined,    'Temp',     '${panel.temperature.toStringAsFixed(0)} °C',
            valueColor: panel.temperature > 70 ? AppColors.red400 : null),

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
                Text('AUTO mode — manual control locked',
                    style: TextStyle(fontSize: 9, color: AppColors.slate600, letterSpacing: 0.3)),
              ],
            ),
          ),
      ],
    );
  }

  static _StatusConfig _statusConfig(String status, bool isOn) {
    if (!isOn) {
      return _StatusConfig('OFFLINE', AppColors.dark600, AppColors.slate600,
          AppColors.slate700, AppColors.slate500, AppColors.dark700);
    }
    switch (status) {
      case AppConstants.statusHealthy:
        return _StatusConfig('HEALTHY', AppColors.neonGreen.withValues(alpha: 0.4),
            AppColors.neonGreen, AppColors.neonGreen,
            AppColors.neonGreenDim, AppColors.neonGreen.withValues(alpha: 0.08));
      case AppConstants.statusWarning:
        return _StatusConfig('WARNING', AppColors.amber.withValues(alpha: 0.35),
            AppColors.amber, AppColors.amber,
            AppColors.yellow300, AppColors.amber.withValues(alpha: 0.08));
      case AppConstants.statusDegraded:
        return _StatusConfig('DEGRADED', AppColors.orange600.withValues(alpha: 0.35),
            AppColors.orange600, AppColors.yellow400,
            AppColors.yellow400, AppColors.orange600.withValues(alpha: 0.08));
      case AppConstants.statusFault:
        return _StatusConfig('FAULT', AppColors.red500.withValues(alpha: 0.4),
            AppColors.red500, AppColors.red400,
            AppColors.red300, AppColors.red500.withValues(alpha: 0.08));
      default:
        return _StatusConfig('OFFLINE', AppColors.dark600, AppColors.slate600,
            AppColors.slate700, AppColors.slate500, AppColors.dark700);
    }
  }
}

class _StatusConfig {
  final String label;
  final Color borderColor, dotColor, valueColor, badgeBg;
  final Color _badgeBgField;
  const _StatusConfig(this.label, this.borderColor, this.dotColor,
      this.valueColor, this._badgeBgField, this.badgeBg);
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
          Expanded(child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.slate500))),
          Text(
            value,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.slate300),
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
            const Text('Efficiency', style: TextStyle(fontSize: 10, color: AppColors.slate500)),
            Text('${efficiency.toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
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
  const _PanelToggleButton({required this.isOn, required this.enabled, required this.onToggle});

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
            color: enabled ? (isOn ? AppColors.neonGreen : AppColors.slate600) : AppColors.dark600,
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
            Text(
              isOn ? 'ONLINE  —  TAP TO DISABLE' : 'OFFLINE  —  TAP TO ENABLE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: enabled
                    ? (isOn ? AppColors.neonGreen : AppColors.slate400)
                    : AppColors.slate700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/master_control_card.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';

/// Master power switch + mode selector + topology + emergency shutdown.
/// Emergency shutdown shows a confirmation dialog before executing.
class MasterControlCard extends StatelessWidget {
  final bool masterOn;
  final String mode;
  final String topology;
  final bool controlsEnabled;
  final VoidCallback onMasterToggle;
  final ValueChanged<String> onModeChange;
  final ValueChanged<String> onTopologyChange;
  final VoidCallback onEmergencyShutdown;

  const MasterControlCard({
    super.key,
    required this.masterOn,
    required this.mode,
    required this.topology,
    required this.onMasterToggle,
    required this.onModeChange,
    required this.onTopologyChange,
    required this.onEmergencyShutdown,
    this.controlsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: masterOn ? AppColors.neonGreen.withValues(alpha: 0.3) : AppColors.dark600,
        ),
        boxShadow: masterOn
            ? [BoxShadow(color: AppColors.neonGreen.withValues(alpha: 0.04), blurRadius: 16)]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section header ───────────────────────────────────────────────
          const Row(
            children: [
              Icon(Icons.tune, size: 16, color: AppColors.slate500),
              SizedBox(width: 8),
              Text('CONTROL CENTRE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                      color: AppColors.slate500, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 16),

          // ── Master power toggle ──────────────────────────────────────────
          Row(
            children: [
              // Power icon circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: masterOn
                      ? AppColors.neonGreen.withValues(alpha: 0.12)
                      : AppColors.dark700,
                  border: Border.all(
                    color: masterOn ? AppColors.neonGreen : AppColors.slate700,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.power_settings_new,
                  size: 24,
                  color: masterOn ? AppColors.neonGreen : AppColors.slate600,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('System Power',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(
                      masterOn ? 'ALL CIRCUITS ENERGISED' : 'SYSTEM OFFLINE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: masterOn ? AppColors.neonGreenDim : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: masterOn,
                onChanged: controlsEnabled ? (_) => onMasterToggle() : null,
                activeColor: AppColors.neonGreen,
              ),
            ],
          ),

          const SizedBox(height: 20),
          _divider(),
          const SizedBox(height: 16),

          // ── Mode selector ────────────────────────────────────────────────
          _sectionLabel('OPERATION MODE'),
          const SizedBox(height: 10),
          Row(
            children: AppConstants.systemModes.map((m) {
              final isActive = mode == m;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: m == AppConstants.systemModes.last ? 0 : 8),
                  child: _ModeChip(
                    label: m,
                    isActive: isActive,
                    activeColor: m == AppConstants.modeAuto ? AppColors.cyan400 : AppColors.amber,
                    onTap: () => onModeChange(m),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // ── Topology selector ────────────────────────────────────────────
          _sectionLabel('ARRAY TOPOLOGY'),
          const SizedBox(height: 10),
          Row(
            children: AppConstants.topologyModes.map((t) {
              final isActive = topology == t;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: t == AppConstants.topologyModes.last ? 0 : 8),
                  child: _ModeChip(
                    label: '${t[0].toUpperCase()}${t.substring(1)}',
                    isActive: isActive,
                    activeColor: AppColors.purple600,
                    onTap: () => onTopologyChange(t),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          _divider(),
          const SizedBox(height: 16),

          // ── Emergency shutdown ───────────────────────────────────────────
          GestureDetector(
            onTap: () => _confirmEmergencyShutdown(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: masterOn
                    ? AppColors.red800.withValues(alpha: 0.25)
                    : AppColors.dark700,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: masterOn ? AppColors.red600 : AppColors.dark600,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.emergency,
                    size: 16,
                    color: masterOn ? AppColors.red400 : AppColors.slate600,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'EMERGENCY SHUTDOWN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: masterOn ? AppColors.red400 : AppColors.slate600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(height: 1, color: AppColors.dark600);

  static Widget _sectionLabel(String text) {
    return Text(text,
        style: const TextStyle(
            fontSize: 10, fontWeight: FontWeight.w700,
            color: AppColors.slate500, letterSpacing: 1.2));
  }

  Future<void> _confirmEmergencyShutdown(BuildContext context) async {
    if (!masterOn) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.dark800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.red700, width: 1.5),
        ),
        icon: const Icon(Icons.emergency, color: AppColors.red400, size: 40),
        title: const Text('Emergency Shutdown',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: const Text(
          'This will immediately de-energise all circuits and lock the system.\n\n'
          'Are you sure? This action cannot be undone remotely.',
          style: TextStyle(color: AppColors.slate300, fontSize: 13),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL', style: TextStyle(color: AppColors.slate400, letterSpacing: 0.8)),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.power_off, size: 16),
            label: const Text('SHUT DOWN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) onEmergencyShutdown();
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;
  const _ModeChip({required this.label, required this.isActive, required this.activeColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 38,
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.15) : AppColors.dark700,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? activeColor : AppColors.dark600, width: 1.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: isActive ? activeColor : AppColors.slate500,
            ),
          ),
        ),
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/power_flow_widget.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../models/system_model.dart';

/// Animated power flow diagram.
/// Vertical layout: PV panels → MPPT → Battery → Load
class PowerFlowWidget extends StatefulWidget {
  final SystemModel system;
  const PowerFlowWidget({super.key, required this.system});

  @override
  State<PowerFlowWidget> createState() => _PowerFlowWidgetState();
}

class _PowerFlowWidgetState extends State<PowerFlowWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat();
    _pulse = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = widget.system;
    final isWide = MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final isFlowing = s.masterOn && s.totalPvPower > 0;

    return Container(
      padding: EdgeInsets.all(isWide ? 20 : 14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(children: [
                Icon(Icons.account_tree_outlined, size: 14, color: AppColors.slate500),
                SizedBox(width: 6),
                Text('POWER FLOW',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                        color: AppColors.slate500, letterSpacing: 1.2)),
              ]),
              Text('${s.totalPvPower.toStringAsFixed(2)} kW',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                      color: AppColors.neonGreen)),
            ],
          ),
          const SizedBox(height: 16),

          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) {
              return isWide
                  ? _buildHorizontal(s, isFlowing)
                  : _buildVertical(s, isFlowing);
            },
          ),

          const SizedBox(height: 14),
          _buildSummaryRow(s),
        ],
      ),
    );
  }

  // ── Horizontal layout (tablet / desktop) ──────────────────────────────────

  Widget _buildHorizontal(SystemModel s, bool flowing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // PV panels column
        Column(
          children: s.panels.map((p) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: _PvChip(panel: p),
          )).toList(),
        ),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
        _FlowNode(Icons.memory, 'MPPT',
            '${s.mpptOutputPower.toStringAsFixed(2)} kW', AppColors.cyan400),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
        _FlowNode(Icons.battery_charging_full_outlined, 'Battery',
            '${s.batterySOC.toStringAsFixed(0)}%', AppColors.green400,
            sub: '${s.batteryVoltage.toStringAsFixed(1)} V'),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
        _FlowNode(Icons.electrical_services_outlined, 'Load',
            '${s.loadPower.toStringAsFixed(2)} kW', AppColors.amber),
      ],
    );
  }

  // ── Vertical layout (mobile) ──────────────────────────────────────────────

  Widget _buildVertical(SystemModel s, bool flowing) {
    return Column(
      children: [
        // PV row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: s.panels.map((p) => _PvChip(panel: p)).toList(),
        ),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(Icons.memory, 'MPPT',
            '${s.mpptOutputPower.toStringAsFixed(2)} kW', AppColors.cyan400),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(Icons.battery_charging_full_outlined, 'Battery',
            '${s.batterySOC.toStringAsFixed(0)}%', AppColors.green400,
            sub: '${s.batteryVoltage.toStringAsFixed(1)} V'),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(Icons.electrical_services_outlined, 'Load',
            '${s.loadPower.toStringAsFixed(2)} kW', AppColors.amber),
      ],
    );
  }

  // ── Summary stat row ──────────────────────────────────────────────────────

  Widget _buildSummaryRow(SystemModel s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.dark700,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SumStat('Active', '${s.activePanelCount}/${s.panels.length}', AppColors.neonGreen),
          _vDivider(),
          _SumStat('Warning', '${s.warningPanelCount}', AppColors.amber),
          _vDivider(),
          _SumStat('Fault', '${s.faultPanelCount}', AppColors.red400),
          _vDivider(),
          _SumStat('SOC', '${s.batterySOC.toStringAsFixed(0)}%', AppColors.cyan400),
          _vDivider(),
          _SumStat('η', '${s.systemEfficiency.toStringAsFixed(0)}%', AppColors.purple600),
        ],
      ),
    );
  }
}

Widget _vDivider() => Container(width: 1, height: 24, color: AppColors.dark600);

class _SumStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _SumStat(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 9, color: AppColors.slate500, letterSpacing: 0.5)),
      ],
    );
  }
}

class _PvChip extends StatelessWidget {
  final dynamic panel; // PanelModel
  const _PvChip({required this.panel});

  Color get _color {
    if (!panel.isOn) return AppColors.slate600;
    switch (panel.healthStatus as String) {
      case 'healthy': return AppColors.neonGreen;
      case 'warning': return AppColors.amber;
      case 'fault':   return AppColors.red400;
      default:        return AppColors.slate500;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withValues(alpha: 0.4), width: 1),
      ),
      child: Column(
        children: [
          Icon(Icons.solar_power, size: 16, color: _color),
          const SizedBox(height: 2),
          Text(panel.name as String,
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _color)),
          Text('${(panel.power as double).toStringAsFixed(0)} W',
              style: TextStyle(fontSize: 8, color: _color.withValues(alpha: 0.7))),
        ],
      ),
    );
  }
}

class _FlowNode extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  final String? sub;
  const _FlowNode(this.icon, this.label, this.value, this.color, {this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.slate500, letterSpacing: 0.5)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          if (sub != null)
            Text(sub!, style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.6))),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  final bool flowing, horizontal;
  final double pulse;
  const _Arrow({required this.flowing, required this.horizontal, required this.pulse});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: horizontal
          ? const EdgeInsets.symmetric(horizontal: 4)
          : const EdgeInsets.symmetric(vertical: 4),
      child: Opacity(
        opacity: flowing ? (0.3 + 0.7 * pulse) : 0.15,
        child: Icon(
          horizontal ? Icons.arrow_forward_ios : Icons.arrow_downward,
          size: 14,
          color: flowing ? AppColors.neonGreen : AppColors.slate600,
        ),
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/system_summary_card.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/system_model.dart';

/// Compact power + energy summary card for the Control Centre.
class SystemSummaryCard extends StatelessWidget {
  final SystemModel system;
  const SystemSummaryCard({super.key, required this.system});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;

    return Container(
      padding: EdgeInsets.all(isWide ? 20 : 14),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.insights, size: 14, color: AppColors.slate500),
            SizedBox(width: 6),
            Text('SYSTEM SUMMARY',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppColors.slate500, letterSpacing: 1.2)),
          ]),
          const SizedBox(height: 14),

          // Efficiency ring + metrics side-by-side on wide
          isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _EfficiencyRing(efficiency: system.systemEfficiency),
                    const SizedBox(width: 20),
                    Expanded(child: _metricGrid(context)),
                  ],
                )
              : Column(children: [
                  _EfficiencyRing(efficiency: system.systemEfficiency),
                  const SizedBox(height: 14),
                  _metricGrid(context),
                ]),
        ],
      ),
    );
  }

  Widget _metricGrid(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 768;
    final cols = isWide ? 3 : 2;
    final metrics = [
      _M('PV Output',   '${system.totalPvPower.toStringAsFixed(2)} kW', AppColors.neonGreen),
      _M('MPPT Out',    '${system.mpptOutputPower.toStringAsFixed(2)} kW', AppColors.cyan400),
      _M('Battery',     '${system.batteryVoltage.toStringAsFixed(1)} V', AppColors.blue300),
      _M('Battery SOC', '${system.batterySOC.toStringAsFixed(0)} %', AppColors.green400),
      _M('Today',       '${system.todayEnergyKWh.toStringAsFixed(2)} kWh', AppColors.amber),
      _M('Lifetime',    '${system.totalLifetimeEnergyKWh.toStringAsFixed(0)} kWh', AppColors.purple600),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < metrics.length; i += cols) {
      final rowWidgets = <Widget>[];
      for (var j = 0; j < cols && i + j < metrics.length; j++) {
        if (j > 0) rowWidgets.add(const SizedBox(width: 10));
        rowWidgets.add(Expanded(child: _MetricTile(metrics[i + j])));
      }
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(Row(children: rowWidgets));
    }
    return Column(children: rows);
  }
}

class _M {
  final String label, value;
  final Color color;
  const _M(this.label, this.value, this.color);
}

class _MetricTile extends StatelessWidget {
  final _M m;
  const _MetricTile(this.m);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: m.color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: m.color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(m.label, style: const TextStyle(fontSize: 9, color: AppColors.slate500, letterSpacing: 0.3)),
          const SizedBox(height: 3),
          Text(m.value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: m.color)),
        ],
      ),
    );
  }
}

class _EfficiencyRing extends StatelessWidget {
  final double efficiency;
  const _EfficiencyRing({required this.efficiency});

  @override
  Widget build(BuildContext context) {
    final pct = (efficiency / 100).clamp(0.0, 1.0);
    final color = efficiency >= 90
        ? AppColors.neonGreen
        : efficiency >= 70
            ? AppColors.amber
            : AppColors.red400;

    return SizedBox(
      width: 90,
      height: 90,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 90,
            height: 90,
            child: CircularProgressIndicator(
              value: pct,
              strokeWidth: 8,
              backgroundColor: AppColors.dark600,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${efficiency.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              const Text('%', style: TextStyle(fontSize: 10, color: AppColors.slate500)),
              const Text('η', style: TextStyle(fontSize: 9, color: AppColors.slate600)),
            ],
          ),
        ],
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/widgets/alerts_card.dart'] = r"""
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/system_model.dart';
import '../core/constants/app_constants.dart';

/// Collapsible alerts & event log preview — shows last 5 system events.
/// Events are derived from the current SystemModel state.
class AlertsCard extends StatefulWidget {
  final SystemModel system;
  const AlertsCard({super.key, required this.system});

  @override
  State<AlertsCard> createState() => _AlertsCardState();
}

class _AlertsCardState extends State<AlertsCard> {
  bool _expanded = false;
  final List<_LogEvent> _events = [];

  @override
  void didUpdateWidget(AlertsCard old) {
    super.didUpdateWidget(old);
    _syncEvents();
  }

  @override
  void initState() {
    super.initState();
    _syncEvents();
  }

  void _syncEvents() {
    final s = widget.system;
    final newEvents = <_LogEvent>[];

    if (!s.isConnected) {
      newEvents.add(_LogEvent(Icons.wifi_off, 'Hardware disconnected',
          AppColors.red400, s.lastUpdated));
    }
    if (s.status == AppConstants.systemFault) {
      newEvents.add(_LogEvent(Icons.emergency, 'FAULT condition detected',
          AppColors.red400, s.lastUpdated));
    }
    if (s.status == AppConstants.systemWarning) {
      newEvents.add(_LogEvent(Icons.warning_amber_outlined, 'System warning active',
          AppColors.amber, s.lastUpdated));
    }
    for (final p in s.panels) {
      if (p.healthStatus == AppConstants.statusFault) {
        newEvents.add(_LogEvent(Icons.bolt_outlined,
            '${p.name}: Fault detected', AppColors.red400, p.lastUpdated));
      } else if (p.healthStatus == AppConstants.statusWarning ||
          p.healthStatus == AppConstants.statusDegraded) {
        newEvents.add(_LogEvent(Icons.thermostat_outlined,
            '${p.name}: ${p.healthStatus.toUpperCase()}  (T: ${p.temperature.toStringAsFixed(0)}°C)',
            AppColors.amber, p.lastUpdated));
      }
    }
    if (!s.masterOn) {
      newEvents.add(_LogEvent(Icons.power_off_outlined, 'Master relay OFFLINE',
          AppColors.slate400, s.lastUpdated));
    }
    if (newEvents.isEmpty) {
      newEvents.add(_LogEvent(Icons.check_circle_outline, 'All systems nominal',
          AppColors.neonGreen, s.lastUpdated));
    }

    // Keep at most 5
    final limited = newEvents.take(5).toList();
    if (mounted) setState(() { _events
      ..clear()
      ..addAll(limited); });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.dark600),
      ),
      child: Column(
        children: [
          // Header / toggle
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.notifications_outlined, size: 14, color: AppColors.slate500),
                  const SizedBox(width: 8),
                  const Text('ALERTS & EVENTS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                          color: AppColors.slate500, letterSpacing: 1.2)),
                  const Spacer(),
                  if (_events.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: _events.first.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text('${_events.length}',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                              color: _events.first.color)),
                    ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down,
                        size: 18, color: AppColors.slate500),
                  ),
                ],
              ),
            ),
          ),

          // Event list
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Column(
                children: _events.map((e) => _EventRow(event: e)).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogEvent {
  final IconData icon;
  final String message;
  final Color color;
  final DateTime time;
  const _LogEvent(this.icon, this.message, this.color, this.time);
}

class _EventRow extends StatelessWidget {
  final _LogEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final diff = DateTime.now().difference(event.time);
    final ts = diff.inSeconds < 60
        ? '${diff.inSeconds}s ago'
        : diff.inMinutes < 60
            ? '${diff.inMinutes}m ago'
            : '${diff.inHours}h ago';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(event.icon, size: 13, color: event.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(event.message,
                style: const TextStyle(fontSize: 12, color: AppColors.slate300)),
          ),
          Text(ts, style: const TextStyle(fontSize: 10, color: AppColors.slate600)),
        ],
      ),
    );
  }
}
"""

# ─────────────────────────────────────────────────────────────────────────────
FILES['lib/screens/home_screen.dart'] = r"""
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';
import '../widgets/status_banner.dart';
import '../widgets/master_control_card.dart';
import '../widgets/power_flow_widget.dart';
import '../widgets/panel_card.dart';
import '../widgets/system_summary_card.dart';
import '../widgets/alerts_card.dart';

/// Solar Intelligence Control Centre — the primary operational screen.
///
/// Sections (top → bottom):
///   1. StatusBanner      — system condition + mode + uptime
///   2. ControlDisabledBanner — shown when fault / disconnected
///   3. MasterControlCard — power switch, mode, topology, emergency stop
///   4. PowerFlowWidget   — animated PV → MPPT → Battery → Load diagram
///   5. Panel Control Grid — individual PV cards with telemetry & toggle
///   6. SystemSummaryCard — energy & power metrics
///   7. AlertsCard        — collapsible event log
class HomeScreen extends StatelessWidget {
  final Function(String) setActiveScreen;
  const HomeScreen({super.key, required this.setActiveScreen});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final s = provider.system;
    final isWide = MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
    final isDesktop = MediaQuery.of(context).size.width >= AppConstants.desktopBreakpoint;

    // Controls are disabled in AUTO mode, when disconnected, or in FAULT
    final controlsEnabled = s.isConnected &&
        s.status != AppConstants.systemFault &&
        s.mode == AppConstants.modeManual;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 1. Status Banner ─────────────────────────────────────────────
          StatusBanner(
            systemStatus: s.status,
            isConnected: s.isConnected,
            mode: s.mode,
            uptime: s.uptime,
            lastUpdated: s.lastUpdated,
          ),
          const SizedBox(height: 12),

          // ── 2. Control-disabled warning ──────────────────────────────────
          if (!s.isConnected || s.status == AppConstants.systemFault)
            _ControlDisabledBanner(
              isDisconnected: !s.isConnected,
              isFault: s.status == AppConstants.systemFault,
            ),
          if (!s.isConnected || s.status == AppConstants.systemFault)
            const SizedBox(height: 12),

          // ── Main layout: wide = 2-col, mobile = single col ───────────────
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column: master control + flow diagram
                SizedBox(
                  width: isDesktop ? 380 : 320,
                  child: Column(
                    children: [
                      // ── 3. Master Control ───────────────────────────────
                      MasterControlCard(
                        masterOn: s.masterOn,
                        mode: s.mode,
                        topology: s.topology,
                        controlsEnabled: s.isConnected && s.status != AppConstants.systemFault,
                        onMasterToggle: provider.toggleMaster,
                        onModeChange: provider.setMode,
                        onTopologyChange: provider.setTopology,
                        onEmergencyShutdown: provider.emergencyShutdown,
                      ),
                      const SizedBox(height: 12),
                      // ── 4. Power Flow ────────────────────────────────────
                      PowerFlowWidget(system: s),
                      const SizedBox(height: 12),
                      // ── 7. Alerts ────────────────────────────────────────
                      AlertsCard(system: s),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Right column: panel grid + summary
                Expanded(
                  child: Column(
                    children: [
                      // ── 5. Panel Grid ────────────────────────────────────
                      _PanelGrid(
                        provider: provider,
                        controlsEnabled: controlsEnabled,
                        cols: isDesktop ? 2 : 2,
                      ),
                      const SizedBox(height: 12),
                      // ── 6. System Summary ────────────────────────────────
                      SystemSummaryCard(system: s),
                    ],
                  ),
                ),
              ],
            )
          else
            // Mobile single column
            Column(
              children: [
                // ── 3. Master Control ────────────────────────────────────
                MasterControlCard(
                  masterOn: s.masterOn,
                  mode: s.mode,
                  topology: s.topology,
                  controlsEnabled: s.isConnected && s.status != AppConstants.systemFault,
                  onMasterToggle: provider.toggleMaster,
                  onModeChange: provider.setMode,
                  onTopologyChange: provider.setTopology,
                  onEmergencyShutdown: provider.emergencyShutdown,
                ),
                const SizedBox(height: 12),
                // ── 4. Power Flow ─────────────────────────────────────────
                PowerFlowWidget(system: s),
                const SizedBox(height: 12),
                // ── 5. Panel Grid ─────────────────────────────────────────
                _PanelGrid(provider: provider, controlsEnabled: controlsEnabled, cols: 2),
                const SizedBox(height: 12),
                // ── 6. System Summary ─────────────────────────────────────
                SystemSummaryCard(system: s),
                const SizedBox(height: 12),
                // ── 7. Alerts ─────────────────────────────────────────────
                AlertsCard(system: s),
              ],
            ),

          const SizedBox(height: 12),

          // ── Quick navigation row ─────────────────────────────────────────
          _QuickNav(setActiveScreen: setActiveScreen),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Control Disabled Banner ───────────────────────────────────────────────────

class _ControlDisabledBanner extends StatelessWidget {
  final bool isDisconnected, isFault;
  const _ControlDisabledBanner({required this.isDisconnected, required this.isFault});

  @override
  Widget build(BuildContext context) {
    final color = isFault ? AppColors.red500 : AppColors.amber;
    final msg = isFault
        ? 'FAULT DETECTED — All controls locked for safety'
        : 'HARDWARE DISCONNECTED — Control Disabled';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(isFault ? Icons.emergency : Icons.wifi_off, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                    color: color, letterSpacing: 0.3)),
          ),
        ],
      ),
    );
  }
}

// ── Panel Grid ────────────────────────────────────────────────────────────────

class _PanelGrid extends StatelessWidget {
  final SystemProvider provider;
  final bool controlsEnabled;
  final int cols;
  const _PanelGrid({required this.provider, required this.controlsEnabled, required this.cols});

  @override
  Widget build(BuildContext context) {
    final panels = provider.system.panels;
    if (panels.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.dark800,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.dark600),
        ),
        child: const Center(
          child: Text('No panels detected',
              style: TextStyle(color: AppColors.slate500, fontSize: 13)),
        ),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < panels.length; i += cols) {
      final rowCells = <Widget>[];
      for (var j = 0; j < cols && i + j < panels.length; j++) {
        if (j > 0) rowCells.add(const SizedBox(width: 10));
        final p = panels[i + j];
        rowCells.add(
          Expanded(
            child: PanelCard(
              panel: p,
              controlsEnabled: controlsEnabled,
              onToggle: () => provider.togglePanel(p.id),
            ),
          ),
        );
      }
      // Fill remaining cells if row is incomplete
      final remaining = (panels.length - i).clamp(0, cols);
      for (var k = remaining; k < cols; k++) {
        rowCells.add(const SizedBox(width: 10));
        rowCells.add(const Expanded(child: SizedBox()));
      }
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowCells));
    }

    return Column(children: rows);
  }
}

// ── Quick Nav row ─────────────────────────────────────────────────────────────

class _QuickNav extends StatelessWidget {
  final Function(String) setActiveScreen;
  const _QuickNav({required this.setActiveScreen});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QN('analytics',  Icons.bar_chart_outlined,    'Analytics'),
      _QN('ai',         Icons.psychology_outlined,   'AI Insights'),
      _QN('health',     Icons.monitor_heart_outlined,'Health'),
      _QN('settings',   Icons.settings_outlined,     'Settings'),
    ];
    return Row(
      children: items.map((item) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: item == items.last ? 0 : 8),
            child: GestureDetector(
              onTap: () => setActiveScreen(item.id),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.dark800,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.dark600),
                ),
                child: Column(
                  children: [
                    Icon(item.icon, size: 18, color: AppColors.slate400),
                    const SizedBox(height: 4),
                    Text(item.label,
                        style: const TextStyle(fontSize: 10, color: AppColors.slate500, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QN {
  final String id, label;
  final IconData icon;
  const _QN(this.id, this.icon, this.label);
}
"""

# ─────────────────────────────────────────────────────────────────────────────
# Write everything
# ─────────────────────────────────────────────────────────────────────────────
for rel_path, content in FILES.items():
    full = os.path.join(BASE, rel_path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, 'w') as f:
        f.write(content.lstrip('\n'))
    print(f'  written: {rel_path} ({len(content)} chars)')

print('\nAll Phase 3 files written.')
