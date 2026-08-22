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
          color: masterOn
              ? AppColors.neonGreen.withValues(alpha: 0.3)
              : AppColors.dark600,
        ),
        boxShadow: masterOn
            ? [
                BoxShadow(
                  color: AppColors.neonGreen.withValues(alpha: 0.04),
                  blurRadius: 16,
                ),
              ]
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
              Text(
                'CONTROL CENTRE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate500,
                  letterSpacing: 1.2,
                ),
              ),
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
                    const Text(
                      'System Power',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      masterOn ? 'ALL CIRCUITS ENERGISED' : 'SYSTEM OFFLINE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: masterOn
                            ? AppColors.neonGreenDim
                            : AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: masterOn,
                onChanged: controlsEnabled ? (_) => onMasterToggle() : null,
                activeThumbColor: AppColors.neonGreen,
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
                  padding: EdgeInsets.only(
                    right: m == AppConstants.systemModes.last ? 0 : 8,
                  ),
                  child: _ModeChip(
                    label: m,
                    isActive: isActive,
                    activeColor: m == AppConstants.modeAuto
                        ? AppColors.cyan400
                        : AppColors.amber,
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
                  padding: EdgeInsets.only(
                    right: t == AppConstants.topologyModes.last ? 0 : 8,
                  ),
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
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.slate500,
        letterSpacing: 1.2,
      ),
    );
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
        title: const Text(
          'Emergency Shutdown',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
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
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppColors.slate400, letterSpacing: 0.8),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.power_off, size: 16),
            label: const Text(
              'SHUT DOWN',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.8),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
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
  const _ModeChip({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 38,
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.15)
              : AppColors.dark700,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? activeColor : AppColors.dark600,
            width: 1.5,
          ),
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
