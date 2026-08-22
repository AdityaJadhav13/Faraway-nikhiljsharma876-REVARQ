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
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.slate500,
                    ),
                  ),
              ],
            ),
          ),

          // Mode / uptime / connection badges — wrapped for narrow screens
          Flexible(
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: [
                _Chip(
                  label: mode,
                  color: mode == AppConstants.modeAuto
                      ? AppColors.cyan400
                      : AppColors.amber,
                ),
                _Chip(
                  label: _formatUptime(uptime),
                  color: AppColors.slate400,
                  icon: Icons.timer_outlined,
                ),
                _Chip(
                  label: isConnected ? 'Live' : 'Offline',
                  color: isConnected ? AppColors.neonGreen : AppColors.slate500,
                  icon: isConnected ? Icons.wifi : Icons.wifi_off,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _BannerConfig _config() {
    if (!isConnected) {
      return _BannerConfig(
        AppColors.dark700,
        AppColors.dark600,
        AppColors.slate400,
        AppColors.slate300,
      );
    }
    switch (systemStatus) {
      case AppConstants.systemHealthy:
      case AppConstants.systemOptimizing:
        return _BannerConfig(
          const Color(0xFF0D2318),
          const Color(0xFF14532D),
          AppColors.neonGreen,
          Colors.white,
        );
      case AppConstants.systemWarning:
        return _BannerConfig(
          const Color(0xFF1F1800),
          const Color(0xFF854D0E),
          AppColors.amber,
          AppColors.yellow200,
        );
      case AppConstants.systemFault:
        return _BannerConfig(
          const Color(0xFF200E0E),
          AppColors.red800,
          AppColors.red400,
          AppColors.red200,
        );
      default:
        return _BannerConfig(
          AppColors.dark700,
          AppColors.dark600,
          AppColors.slate400,
          AppColors.slate300,
        );
    }
  }

  static String _prettify(String s) {
    if (s.isEmpty) return s;
    return '${s[0]}${s.substring(1).toLowerCase()}';
  }

  static String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 5) return 'just now';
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
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.5,
            ),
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

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _anim = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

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
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.5 * _anim.value),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}
