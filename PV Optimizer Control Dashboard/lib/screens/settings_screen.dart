import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../providers/system_provider.dart';

/// Settings screen — system configuration, demo mode failsafe.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SystemProvider>();
    final system = provider.system;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate200,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'System configuration & preferences',
                  style: TextStyle(fontSize: 13, color: AppColors.slate500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Demo Mode Failsafe ────────────────────────────────────────────
          _card(
            borderColor: provider.isDemoMode
                ? AppColors.amber.withValues(alpha: 0.5)
                : AppColors.dark600,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 16,
                      color: provider.isDemoMode
                          ? AppColors.amber
                          : AppColors.slate500,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'DEMO MODE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate500,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.isDemoMode
                                ? 'Active — using simulated hardware'
                                : 'Force Demo Mode',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: provider.isDemoMode
                                  ? AppColors.amber
                                  : AppColors.slate300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'If ESP32 is unavailable, enable this to keep '
                            'the demo running with simulated data.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: provider.isDemoMode,
                      onChanged: (_) {
                        if (provider.isDemoMode) {
                          provider.disableDemoMode();
                        } else {
                          provider.enableDemoMode();
                        }
                      },
                      activeThumbColor: AppColors.amber,
                      activeTrackColor: AppColors.amber.withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Hardware Connection ───────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.settings_remote,
                  label: 'Hardware Connection',
                ),
                const SizedBox(height: 12),
                _InfoRow('API Endpoint', AppConstants.apiBaseUrl),
                const SizedBox(height: 6),
                _InfoRow('Port', '${AppConstants.apiPort}'),
                const SizedBox(height: 6),
                _InfoRow('Timeout', '${AppConstants.httpTimeoutSeconds}s'),
                const SizedBox(height: 6),
                _InfoRow(
                  'Refresh Interval',
                  '${AppConstants.refreshIntervalSeconds}s',
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Connection Status',
                      style: TextStyle(fontSize: 13, color: AppColors.slate500),
                    ),
                    Row(
                      children: [
                        if (provider.isFetching)
                          const SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: AppColors.neonGreen,
                            ),
                          ),
                        if (provider.isFetching) const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: system.isConnected
                                ? AppColors.neonGreen.withValues(alpha: 0.12)
                                : AppColors.red400.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            system.isConnected ? 'Connected' : 'Disconnected',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: system.isConnected
                                  ? AppColors.neonGreen
                                  : AppColors.red400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: provider.isFetching ? null : provider.refresh,
                    icon: provider.isFetching
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(
                      provider.isFetching ? 'Refreshing…' : 'Refresh Now',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.neonGreenDim,
                      foregroundColor: Colors.black87,
                      disabledBackgroundColor: AppColors.dark600,
                      disabledForegroundColor: AppColors.slate500,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── System Info ───────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(
                  icon: Icons.info_outline,
                  label: 'System Info',
                ),
                const SizedBox(height: 12),
                _InfoRow('App Version', '1.0.0'),
                const SizedBox(height: 6),
                _InfoRow('AI Model', AppConstants.modelVersion),
                const SizedBox(height: 6),
                _InfoRow('Total Panels', '${AppConstants.totalPanels}'),
                const SizedBox(height: 6),
                _InfoRow('Current Mode', system.mode),
                const SizedBox(height: 6),
                _InfoRow('Topology', _cap(system.topology)),
                const SizedBox(height: 6),
                _InfoRow(
                  'Demo Mode',
                  provider.isDemoMode ? 'ENABLED' : 'Disabled',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── About ─────────────────────────────────────────────────────────
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(icon: Icons.solar_power, label: 'About'),
                const SizedBox(height: 12),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate200,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppConstants.appSubtitle,
                  style: TextStyle(fontSize: 13, color: AppColors.slate500),
                ),
                const SizedBox(height: 8),
                const Text(
                  'ESP32-based dynamic topology solar control system.\n'
                  'Clean architecture · Flutter Web & Mobile · Phase 7 Hardened.',
                  style: TextStyle(fontSize: 12, color: AppColors.slate500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  static Widget _card({required Widget child, Color? borderColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.dark800,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor ?? AppColors.dark600),
      ),
      child: child,
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.slate500),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.slate500,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.slate500),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.slate300,
          ),
        ),
      ],
    );
  }
}
